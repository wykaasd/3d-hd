"""Shared 17-bone Tangmen rig. Coordinates are in metres, +Z up, -Y forward."""

from collections import defaultdict
from math import isfinite

import bpy
from mathutils import Matrix, Vector


def _skeleton(joints):
    # Bone, start joint, end joint, parent bone. Only contiguous chains connect.
    layout = [
        ("root", "origin", "root_tip", None),
        ("pelvis", "pelvis", "chest", "root"),
        ("chest", "chest", "neck", "pelvis"),
        ("neck", "neck", "head", "chest"),
        ("head", "head", "crown", "neck"),
    ]
    for side in (".L", ".R"):
        layout.extend([
            ("upper_arm"+side, "shoulder"+side, "elbow"+side, "chest"),
            ("forearm"+side, "elbow"+side, "wrist"+side, "upper_arm"+side),
            ("hand"+side, "wrist"+side, "hand"+side, "forearm"+side),
            ("thigh"+side, "hip"+side, "knee"+side, "pelvis"),
            ("shin"+side, "knee"+side, "ankle"+side, "thigh"+side),
            ("foot"+side, "ankle"+side, "toe"+side, "shin"+side),
        ])
    points = dict(joints, origin=(0, 0, 0), root_tip=(0, 0, .10))
    bones = {}
    for bone, start, end, parent in layout:
        a, b = Vector(points[start]), Vector(points[end])
        if len(a) != 3 or len(b) != 3 or not all(map(isfinite, (*a, *b))) or (b-a).length < 1e-5:
            raise ValueError(f"Invalid rest pose of {bone}: {start} to {end}")
        bones[bone] = (a, b, parent)
    return bones


def _add_bones(rig, bones):
    bpy.ops.object.select_all(action="DESELECT")
    bpy.context.view_layer.objects.active = rig
    rig.select_set(True)
    bpy.ops.object.mode_set(mode="EDIT")
    try:
        edits = rig.data.edit_bones
        for name, (head, tail, parent) in bones.items():
            bone = edits.new(name)
            bone.head, bone.tail = head, tail
            if parent:
                bone.parent = edits[parent]
                bone.use_connect = (bone.parent.tail-head).length < 1e-6
            # Keep matching limb axes predictable when posing in local space.
            bone.align_roll((0, 0, 1) if name.startswith("foot.") else (0, -1, 0))
    finally:
        bpy.ops.object.mode_set(mode="OBJECT")
    rig.data.display_type = "STICK"
    rig.show_in_front = False


def _skin(obj, fallback, world, bones, weights):
    # Linked parts can look identical while belonging to different limbs.
    if obj.data.users > 1:
        obj.data = obj.data.copy()
    for group in list(obj.vertex_groups):
        if group.name in bones:
            obj.vertex_groups.remove(group)
    batches = defaultdict(list)
    if weights is None:
        batches[fallback, 1.0] = list(range(len(obj.data.vertices)))
    else:
        for vertex in obj.data.vertices:
            custom = weights(obj, world @ vertex.co, fallback)
            if custom is None:
                batches[fallback, 1.0].append(vertex.index)
                continue
            for key, weight in custom.items():
                if key not in bones or not isfinite(weight) or weight < 0:
                    raise ValueError(f"{obj.name} vertex {vertex.index}: invalid weight {key}={weight}")
            # Use the strongest four influences for Godot's standard skin format.
            active = sorted(custom.items(), key=lambda item: -item[1])[:4]
            total = sum(w for _, w in active)
            if total <= 0 or not isfinite(total):
                raise ValueError(f"{obj.name} vertex {vertex.index}: no valid influence")
            for key, weight in active:
                if weight > 0:
                    batches[key, weight/total].append(vertex.index)
    for (bone, weight), indices in batches.items():
        group = obj.vertex_groups.get(bone) or obj.vertex_groups.new(name=bone)
        group.add(indices, weight, "REPLACE")


def bind(name, groups, joints, weights=None):
    """Bind independent mesh objects to one rig at the world origin.

    groups maps default bone names to iterables of mesh objects. Joint locations
    use world coordinates with anatomical left at +X. An optional callback
    weights(obj, world_point, default_bone) returns a bone-to-weight mapping
    or None to assign that point entirely to its default bone. The returned
    armature and all its meshes are selected for use_selection GLB export.
    """
    bones = _skeleton(joints)
    if bpy.context.mode != "OBJECT":
        bpy.ops.object.mode_set(mode="OBJECT")
    bpy.context.view_layer.update()
    parts = {}
    for default, objects in groups.items():
        if default not in bones:
            raise ValueError(f"Unknown Tangmen bone: {default}")
        for obj in objects:
            if obj in parts or obj.type != "MESH" or any(m.type == "ARMATURE" for m in obj.modifiers):
                raise ValueError(f"Expected a distinct unbound mesh: {obj.name}")
            parts[obj] = (default, obj.matrix_world.copy())

    rig = bpy.data.objects.new(name, bpy.data.armatures.new(name))
    bpy.context.collection.objects.link(rig)
    _add_bones(rig, bones)
    for obj, (default, world) in parts.items():
        _skin(obj, default, world, bones, weights)
        obj.parent = rig
        obj.parent_type = "OBJECT"
        obj.matrix_parent_inverse = Matrix.Identity(4)
        obj.matrix_world = world
        obj.modifiers.new("Tangmen skin", "ARMATURE").object = rig
        obj.select_set(True)
    bpy.context.view_layer.update()
    return rig

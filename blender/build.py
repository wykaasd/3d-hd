import math
import os
from pathlib import Path

import bpy
from mathutils import Vector

ROOT = Path(__file__).resolve().parent.parent
GLB_PATH = ROOT / "models" / "wangshan_pavilion.glb"
BLEND_PATH = ROOT / "blender" / "wangshan_pavilion.blend"
PREVIEW_PATH = ROOT / "screenshots" / "blender_pavilion.png"
FONT_PATH = r"C:\Windows\Fonts\simkai.ttf"


bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene


def make_material(name, color, roughness=0.6, metallic=0.0, emission=None):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    nodes = mat.node_tree.nodes
    bsdf = nodes.get("Principled BSDF")
    if bsdf:
        bsdf.inputs["Base Color"].default_value = (*color, 1.0)
        bsdf.inputs["Roughness"].default_value = roughness
        bsdf.inputs["Metallic"].default_value = metallic
        if emission:
            for key in ("Emission Color", "Emission"):
                if key in bsdf.inputs:
                    bsdf.inputs[key].default_value = (*emission[0], 1.0)
                    break
            if "Emission Strength" in bsdf.inputs:
                bsdf.inputs["Emission Strength"].default_value = emission[1]
    mat.use_backface_culling = False
    return mat


MAT = {
    "stone": make_material("StoneBase", (0.23, 0.18, 0.14), 0.82),
    "stone_light": make_material("FloorStone", (0.29, 0.24, 0.18), 0.8),
    "red": make_material("VermilionPillar", (0.42, 0.07, 0.045), 0.45),
    "wood_dark": make_material("DarkWood", (0.10, 0.065, 0.04), 0.7),
    "wood": make_material("WarmWood", (0.34, 0.19, 0.095), 0.65),
    "tile": make_material("RoofTile", (0.023, 0.044, 0.064), 0.55),
    "tile_rib": make_material("RoofRib", (0.071, 0.094, 0.115), 0.5),
    "gold": make_material("Gold", (0.85, 0.58, 0.18), 0.58, 0.15, ((0.95,0.52,0.13),0.18)),
    "lantern": make_material("Lantern", (0.72, 0.07, 0.04), 0.4, 0.0, ((0.8, 0.12, 0.04), 0.25)),
}

PAVILION = []


def link(obj, material=None):
    bpy.context.collection.objects.link(obj)
    if material:
        obj.data.materials.append(material)
    PAVILION.append(obj)
    return obj


def add_box(name, size, location, material, rotation=(0, 0, 0)):
    bpy.ops.mesh.primitive_cube_add(size=1, location=location)
    obj = bpy.context.active_object
    obj.name = name
    obj.scale = size
    obj.rotation_euler = rotation
    obj.data.materials.append(material)
    PAVILION.append(obj)
    return obj


def add_cylinder(name, radius, depth, location, material, vertices=16, rotation=(0, 0, 0), radius_top=None):
    if radius_top is None:
        bpy.ops.mesh.primitive_cylinder_add(vertices=vertices, radius=radius, depth=depth, location=location)
    else:
        bpy.ops.mesh.primitive_cone_add(vertices=vertices, radius1=radius, radius2=radius_top, depth=depth, location=location)
    obj = bpy.context.active_object
    obj.name = name
    obj.rotation_euler = rotation
    obj.data.materials.append(material)
    PAVILION.append(obj)
    return obj


def add_sphere(name, radius, location, material, scale=(1, 1, 1)):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=16, ring_count=10, radius=radius, location=location)
    obj = bpy.context.active_object
    obj.name = name
    obj.scale = scale
    obj.data.materials.append(material)
    PAVILION.append(obj)
    return obj


def beam_between(name, p1, p2, radius, material, vertices=8):
    start, finish = Vector(p1), Vector(p2)
    delta = finish - start
    length = delta.length
    mid = (start + finish) * 0.5
    obj = add_cylinder(name, radius, length, mid, material, vertices=vertices)
    obj.rotation_euler = delta.to_track_quat("Z", "Y").to_euler()
    return obj



add_box("LowerStep", (6.3, 5.1, 0.16), (0, 0, 0.08), MAT["stone"])
add_box("UpperStep", (5.5, 4.4, 0.18), (0, 0, 0.24), MAT["stone"])
add_box("Platform", (5.1, 4.1, 0.22), (0, 0, 0.42), MAT["stone_light"])
add_box("Floor", (4.55, 3.55, 0.06), (0, 0, 0.55), MAT["stone"])


COLUMN_X, COLUMN_Y = 1.82, 1.32
FLOOR_TOP = 0.58
COLUMN_TOP = 3.6
for sx in (-1, 1):
    for sy in (-1, 1):
        across_pos, depth_pos = sx * COLUMN_X, sy * COLUMN_Y
        add_cylinder("ColumnPlinth", 0.26, 0.2, (across_pos, depth_pos, FLOOR_TOP + 0.1), MAT["stone"], vertices=16)
        add_cylinder("Column", 0.15, COLUMN_TOP - FLOOR_TOP - 0.2, (across_pos, depth_pos, (COLUMN_TOP + FLOOR_TOP + 0.2) * 0.5), MAT["red"], vertices=16)
        add_box("ColumnCapital", (0.42, 0.42, 0.16), (across_pos, depth_pos, COLUMN_TOP - 0.02), MAT["wood_dark"])
        add_box("CornerBracket", (0.5, 0.16, 0.14), (across_pos, depth_pos, COLUMN_TOP + 0.12), MAT["wood_dark"])
        add_box("CornerBracketCross", (0.16, 0.5, 0.14), (across_pos, depth_pos, COLUMN_TOP + 0.12), MAT["wood_dark"])


add_box("BeamFront", (4.1, 0.2, 0.22), (0, -COLUMN_Y, COLUMN_TOP + 0.02), MAT["red"])
add_box("BeamBack", (4.1, 0.2, 0.22), (0, COLUMN_Y, COLUMN_TOP + 0.02), MAT["red"])
add_box("BeamLeft", (0.2, 3.0, 0.22), (-COLUMN_X, 0, COLUMN_TOP + 0.02), MAT["red"])
add_box("BeamRight", (0.2, 3.0, 0.22), (COLUMN_X, 0, COLUMN_TOP + 0.02), MAT["red"])
add_box("UpperBeamFront", (4.35, 0.14, 0.14), (0, -COLUMN_Y, COLUMN_TOP + 0.26), MAT["wood_dark"])
add_box("UpperBeamBack", (4.35, 0.14, 0.14), (0, COLUMN_Y, COLUMN_TOP + 0.26), MAT["wood_dark"])
add_box("UpperBeamLeft", (0.14, 3.1, 0.14), (-COLUMN_X, 0, COLUMN_TOP + 0.26), MAT["wood_dark"])
add_box("UpperBeamRight", (0.14, 3.1, 0.14), (COLUMN_X, 0, COLUMN_TOP + 0.26), MAT["wood_dark"])
for row_index in range(-3, 4):
    add_box("EaveBracket", (0.12, 0.5, 0.12), (row_index * 0.55, -COLUMN_Y - 0.16, COLUMN_TOP + 0.36), MAT["wood_dark"])
    add_box("EaveBracket", (0.12, 0.5, 0.12), (row_index * 0.55, COLUMN_Y + 0.16, COLUMN_TOP + 0.36), MAT["wood_dark"])


for side in (-1, 1):

    for depth_pos in (-0.72, 0.0, 0.72):
        add_box("RailPost", (0.09, 0.09, 0.78), (side * COLUMN_X, depth_pos, FLOOR_TOP + 0.39), MAT["wood"])
    add_box("RailTop", (0.08, 2.7, 0.09), (side * COLUMN_X, 0, FLOOR_TOP + 0.76), MAT["wood_dark"])
    add_box("RailMid", (0.07, 2.7, 0.07), (side * COLUMN_X, 0, FLOOR_TOP + 0.42), MAT["wood"])
add_box("BackRailTop", (3.75, 0.08, 0.09), (0, COLUMN_Y, FLOOR_TOP + 0.76), MAT["wood_dark"])
for across_pos in (-1.2, -0.4, 0.4, 1.2):
    add_box("BackRailPost", (0.08, 0.08, 0.78), (across_pos, COLUMN_Y, FLOOR_TOP + 0.39), MAT["wood"])
add_box("BackRailMid", (3.75, 0.07, 0.07), (0, COLUMN_Y, FLOOR_TOP + 0.42), MAT["wood"])


add_box("BenchSeat", (2.6, 0.5, 0.1), (0, 0.86, FLOOR_TOP + 0.42), MAT["wood"])
for across_pos in (-1.05, 1.05):
    add_box("BenchLeg", (0.12, 0.4, 0.42), (across_pos, 0.86, FLOOR_TOP + 0.21), MAT["wood_dark"])
add_box("BenchBack", (2.6, 0.08, 0.34), (0, 1.1, FLOOR_TOP + 0.68), MAT["wood"])


EAVE_X, EAVE_Y = 3.68, 3.08
RIDGE_X = 1.62
Z_EAVE, Z_RIDGE = 4.03, 5.62
LIFT = 0.46
NU, NV = 10, 10


def roof_height(progress, across):
    """progress=0 eave, progress=1 ridge; across is v in [-1,1]."""
    return Z_EAVE + (Z_RIDGE - Z_EAVE) * (progress ** 1.72) + LIFT * (abs(across) ** 2.3) * ((1 - progress) ** 2)


verts = []
faces = []


def grid_faces(rows):
    for row_index in range(len(rows) - 1):
        for col_index in range(len(rows[0]) - 1):
            faces.append((rows[row_index][col_index], rows[row_index][col_index + 1], rows[row_index + 1][col_index + 1], rows[row_index + 1][col_index]))



for side in (-1, 1):
    rows = []
    for iu in range(NU + 1):
        progress = iu / NU
        xmax = EAVE_X + (RIDGE_X - EAVE_X) * progress
        row = []
        for iv in range(NV + 1):
            across = (iv / NV) * 2 - 1
            across_pos = across * xmax
            depth_pos = side * (1 - progress) * EAVE_Y
            height_pos = roof_height(progress, across)
            verts.append((across_pos, depth_pos, height_pos))
            row.append(len(verts) - 1)
        rows.append(row)
    grid_faces(rows)


for side in (-1, 1):
    rows = []
    for iu in range(NU + 1):
        progress = iu / NU
        xmax = EAVE_X + (RIDGE_X - EAVE_X) * progress
        row = []
        for iv in range(NV + 1):
            across = (iv / NV) * 2 - 1
            depth_pos = across * (1 - progress) * EAVE_Y
            height_pos = roof_height(progress, abs(across))
            across_pos = side * xmax
            verts.append((across_pos, depth_pos, height_pos))
            row.append(len(verts) - 1)
        rows.append(row)
    grid_faces(rows)

roof_mesh = bpy.data.meshes.new("RoofMesh")
roof_mesh.from_pydata(verts, [], faces)
roof_mesh.update()
roof = bpy.data.objects.new("HipRoof", roof_mesh)
bpy.context.collection.objects.link(roof)
roof.data.materials.append(MAT["tile"])
PAVILION.append(roof)

def sweep(name, points, radius, material):
    curve = bpy.data.curves.new(name, 'CURVE')
    curve.dimensions = '3D'
    curve.bevel_depth = radius
    curve.bevel_resolution = 1
    path = curve.splines.new('POLY')
    path.points.add(len(points)-1)
    for point, coord in zip(path.points, points):
        point.co = (*coord, 1)
    obj = bpy.data.objects.new(name, curve)
    link(obj, material)

for side in (-1, 1):
    for column in range(-18, 19):
        across = column / 18
        row = []
        for step in range(11):
            rise = step / 10
            width = EAVE_X + (RIDGE_X - EAVE_X) * rise
            row.append((width * across, side * (1-rise)*EAVE_Y, roof_height(rise, across)+0.022))
        sweep("GlazedTile", row, 0.082 if abs(column)==18 else 0.037, MAT["tile_rib"])
        if abs(column)==18:
            sweep("Swallow", [row[0], (across*3.95,side*3.36,4.81),(across*3.99,side*3.40,5.02)], .07, MAT["tile"])
        if column%2==0:
            row = [(side*(EAVE_X+(RIDGE_X-EAVE_X)*step/10),across*EAVE_Y*(1-step/10),roof_height(step/10,across)+.02) for step in range(11)]
            sweep("EndTile", row, .038, MAT["tile_rib"])
    for height, width, tone in [(-.11,.12,"wood_dark"),(-.18,.033,"gold"),(.01,.07,"tile")]:
        for end in (False,True):
            points=[]
            for index in range(-24,25):
                frac=index/24
                points.append((side*EAVE_X if end else frac*EAVE_X,frac*EAVE_Y if end else side*EAVE_Y,roof_height(0,frac)+height))
            sweep("Fascia",points,width,MAT[tone])
    for cross in (-1,1):
        beam_between("Bracket", (side*1.8,cross*1.32,2.76),(side*1.0,cross*1.32,3.55),.065,MAT["wood_dark"])
        for level in (.88,2.93,3.36):
            add_cylinder("Collar",.159,.055,(side*1.82,cross*1.32,level),MAT["gold"])
    for index in range(-5,6):
        add_box("Corbel",(.19,.98,.16),(index*.45,side*1.55,3.89),MAT["red"])
    add_box("Soffit",(5.7,.19,.16),(0,side*2.09,3.91),MAT["wood"])
    sweep("RidgeFinial",[(side*1.76,0,5.84),(side*2.05,0,6.05),(side*2.13,0,6.32)],.09,MAT["tile_rib"])


add_box("RoofRidge", (3.7, 0.2, 0.22), (0, 0, Z_RIDGE + 0.14), MAT["wood_dark"])
add_box("RoofRidgeCap", (3.5, 0.13, 0.07), (0, 0, Z_RIDGE + 0.28), MAT["tile_rib"])
for sx in (-1, 1):
    horn = Vector((sx * 0.6, 0, 1)).normalized()
    add_cylinder("RidgeHorn", 0.085, 0.62, Vector((sx * 1.8, 0, Z_RIDGE + 0.3)) + horn * 0.2, MAT["gold"], vertices=8, radius_top=0.015)
    add_box("RidgeEndCap", (0.2, 0.24, 0.3), (sx * 1.92, 0, Z_RIDGE + 0.24), MAT["gold"])


PLAQUE_Y = -COLUMN_Y - 0.14
add_box("PlaqueBoard", (1.72, 0.08, 0.56), (0, PLAQUE_Y, 3.3), MAT["wood_dark"])
add_box("PlaqueTop", (1.82, 0.1, 0.06), (0, PLAQUE_Y - 0.01, 3.6), MAT["gold"])
add_box("PlaqueBottom", (1.82, 0.1, 0.06), (0, PLAQUE_Y - 0.01, 3.0), MAT["gold"])
add_box("PlaqueLeft", (0.06, 0.1, 0.66), (-0.88, PLAQUE_Y - 0.01, 3.3), MAT["gold"])
add_box("PlaqueRight", (0.06, 0.1, 0.66), (0.88, PLAQUE_Y - 0.01, 3.3), MAT["gold"])
if os.path.exists(FONT_PATH):
    font = bpy.data.fonts.load(FONT_PATH)
    bpy.ops.object.text_add(location=(0, PLAQUE_Y - 0.06, 3.29))
    text_obj = bpy.context.active_object
    text_obj.name = "PlaqueText"
    text_obj.data.body = "望山亭"
    text_obj.data.size = 0.47
    text_obj.data.align_x = "CENTER"
    text_obj.data.align_y = "CENTER"
    text_obj.data.extrude = 0.008
    text_obj.data.font = font
    text_obj.rotation_euler = (math.radians(90), 0, 0)
    text_obj.data.materials.append(make_material("Calligraphy", (1,.8,.34), emission=((1,.67,.19),.84)))
    bpy.context.view_layer.objects.active = text_obj
    text_obj.select_set(True)
    bpy.ops.object.convert(target="MESH")
    PAVILION.append(bpy.context.active_object)


for sx in (-1, 1):
    lx, ly, lz = sx * 2.55, -EAVE_Y + 0.55, 3.22
    beam_between("LanternRod", (lx, ly, z_eave if (z_eave := roof_height(0, abs(lx / EAVE_X))) else 4.1), (lx, ly, lz + 0.3), 0.018, MAT["wood_dark"], vertices=6)
    add_sphere("LanternBody", 0.22, (lx, ly, lz), MAT["lantern"], scale=(1, 1, 1.35))
    add_cylinder("LanternCapTop", 0.11, 0.06, (lx, ly, lz + 0.31), MAT["gold"], vertices=12)
    add_cylinder("LanternCapBottom", 0.11, 0.06, (lx, ly, lz - 0.31), MAT["gold"], vertices=12)
    add_cylinder("LanternTassel", 0.022, 0.28, (lx, ly, lz - 0.48), MAT["gold"], vertices=6)


os.makedirs(GLB_PATH.parent, exist_ok=True)
bpy.ops.object.select_all(action='SELECT')
bpy.ops.object.convert(target='MESH')
bpy.ops.object.select_all(action='DESELECT')
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(BLEND_PATH))
bpy.ops.export_scene.gltf(filepath=str(GLB_PATH), export_format="GLB", export_apply=True)
print("EXPORTED", GLB_PATH)

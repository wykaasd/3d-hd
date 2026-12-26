extends RefCounted

# Small, rigid props share a single coloured surface per attachment.
var surface := SurfaceTool.new()

func _init() -> void:
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)

func _add(shape: PrimitiveMesh, at: Vector3, rot: Basis, dye: String) -> void:
	var arrays := shape.get_mesh_arrays()
	var color := Color(dye)
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	for i in arrays[Mesh.ARRAY_INDEX]:
		surface.set_color(color)
		surface.set_normal(rot * normals[i])
		surface.add_vertex(at + rot * points[i])

func block(at: Vector3, size: Vector3, dye: String, tilt := Vector3.ZERO) -> void:
	var part := BoxMesh.new()
	part.size = size
	_add(part,at,Basis.from_euler(tilt),dye)

func rod(start: Vector3, stop: Vector3, radius: float, dye: String, tip := -1.) -> void:
	var part := CylinderMesh.new()
	part.radial_segments = 14
	part.rings = 0
	part.height = start.distance_to(stop)
	part.bottom_radius = radius
	part.top_radius = radius if tip < 0. else tip
	_add(part,(start+stop)*.5,Basis(Quaternion(Vector3.UP,start.direction_to(stop))),dye)

func mount(parent: Node3D, label: String) -> MeshInstance3D:
	surface.index()
	var prop := MeshInstance3D.new()
	prop.name = label
	prop.mesh = surface.commit()
	var finish := StandardMaterial3D.new()
	finish.vertex_color_use_as_albedo = true
	finish.vertex_color_is_srgb = true
	finish.roughness = .72
	prop.material_override = finish
	parent.add_child(prop)
	return prop

# The Tangmen hand bone starts at the wrist. Move along the bone to the
# closed palm and return its position in the actor's unscaled coordinates.
static func grip(actor, side: String) -> Vector3:
	var rig: Skeleton3D = actor.rig
	var pose := rig.get_bone_global_pose(rig.find_bone("hand"+side))
	return actor.to_local(rig.to_global(pose*Vector3(0,.061,0)))

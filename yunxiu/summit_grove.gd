extends Node3D
## Pine silhouettes anchored to the shelf crowns cut by blender/yunxiu/massifs.py.
## Small spatial batches let Godot cull entire groups when walking on the valley floor.
const EVERGREEN=preload("res://yunxiu/conifers.gdshader")
const VARIANTS=[preload("res://yunxiu/grove/pine.png"),preload("res://yunxiu/grove/camphor.png")]
const CELL:=44.
var paints:Array[ShaderMaterial]=[]

func build()->void:
	var source:=FileAccess.get_file_as_string("res://yunxiu/shelves.json")
	var groups:={}
	for row in JSON.parse_string(source):
		var id:=Vector3i(floori(row[0]/CELL),int(row[5]),floori(row[2]/CELL))
		if not groups.has(id):groups[id]=[]
		groups[id].append(row)
	var quad:=QuadMesh.new()
	quad.subdivide_depth=3
	for tex in VARIANTS:
		var m:=ShaderMaterial.new()
		m.shader=EVERGREEN
		m.set_shader_parameter("needles",tex)
		paints.append(m)
	for key:Vector3i in groups:
		var rows:Array=groups[key]
		var mesh:=MultiMesh.new()
		mesh.transform_format=MultiMesh.TRANSFORM_3D
		mesh.use_custom_data=true
		mesh.mesh=quad
		mesh.instance_count=rows.size()
		for index in rows.size():
			var a:Array=rows[index]
			var point:=Vector3(a[0],a[1],a[2])
			var scale_m:=Vector3(a[3]*a[4],a[3],1.)
			mesh.set_instance_transform(index,Transform3D(Basis.from_scale(scale_m),point))
			mesh.set_instance_custom_data(index,Color(a[6],a[5],0.,1.))
		var cluster:=MultiMeshInstance3D.new()
		cluster.name="Grove_%d_%d_%d"%[key.x,key.y,key.z]
		cluster.multimesh=mesh
		cluster.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
		cluster.material_override=paints[key.y]
		cluster.extra_cull_margin=10.
		add_child(cluster)

func shade(season:Vector4)->void:
	for paint in paints:paint.set_shader_parameter("season",season)

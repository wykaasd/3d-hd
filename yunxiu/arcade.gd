extends RefCounted
## Preserve the original lot, threshold and pivots. Markets reuse individual
## meshes, the Tangmen ensemble keeps the independent animation transforms.
var parcels:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://yunxiu/parcels.json"))
var clay:=OS.get_environment("QX_MATERIALS")=="clay" and OS.has_feature("editor")
var flat:=OS.get_environment("QX_MATERIALS")=="flat"
var counts:Dictionary={}

func library(tag:String)->Node3D:
	if clay:
		var path:=OS.get_environment("LOCALAPPDATA_QX").path_join("中性模型/yunxiu_"+tag+".glb")
		var doc:=GLTFDocument.new()
		var state:=GLTFState.new()
		if doc.append_from_file(path,state)==OK:return doc.generate_scene(state)
	return load("res://models/yunxiu_"+tag+".glb").instantiate()

func placed(town,tag:String)->Node3D:
	var scene:=library(tag)
	var total:=0
	for node:MeshInstance3D in scene.find_children("*","MeshInstance3D",true,false):
		var mesh:ArrayMesh=node.mesh
		var paint:=ShaderMaterial.new()
		paint.shader=preload("res://yunxiu/streets.gdshader")
		if DisplayServer.get_name()!="headless":
			paint.set_shader_parameter("surfaces",preload("res://yunxiu/city_fabric.gd").pigments())
		paint.set_shader_parameter("clay",clay)
		paint.set_shader_parameter("flat_pass",flat)
		paint.set_shader_parameter("can_clear",true)
		for i in mesh.get_surface_count():mesh.surface_set_material(i,paint)
		if tag=="streets":
			paint.set_shader_parameter("shopfront",node.name.begins_with("House"))
			paint.set_shader_parameter("counters",node.name.begins_with("Inside_"))
		if tag=="tang":paint.set_shader_parameter("courtyard",true)
		if tag=="highcourt":paint.set_shader_parameter("terrace",true)
		if tag=="tang" or tag=="highcourt":paint.set_shader_parameter("town_palette",false)
		town.paints.append(paint)
		total+=1
	counts[tag]=total
	return scene

func add(town,tag:String)->void:
	var scene:=placed(town,tag)
	for node:MeshInstance3D in scene.find_children("*","MeshInstance3D",true,false):
		town.assets[str(node.name)]=node.mesh
	scene.free()

func bind(town)->void:
	add(town,"streets")
	add(town,"fair")
	add(town,"monuments")
	add(town,"crossings")
	assert(town.layout.houses.size()==parcels.houses.size())

func house(lot:int,row:Array)->String:
	var placed:Dictionary=parcels.houses[lot]
	assert(placed.title==row[4] and placed.style==row[3] and placed.turns==row[2])
	return placed.model

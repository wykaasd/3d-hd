extends SceneTree
## Freeze the actual Godot west market for the Blender route and camera tests.
## Headless. Exports geometry only. Includes today's terrain tessellation,
## grade displacement, rotated stall footprints, roof overhangs and shop trim.
var game
var whole:=Node3D.new()
var area:=AABB(Vector3(78.,-2.,-12.),Vector3(86.,16.,31.))
var count:=0
var faces:=0
var gate:=false
var placed:Dictionary={}

func _initialize()->void:
	_run.call_deferred()

func _run()->void:
	var path:=OS.get_environment("RESULTS")
	if path.is_empty() or not OS.has_feature("editor"):
		quit(2)
		return
	game=preload("res://main.tscn").instantiate()
	game.farewell_preview=true
	root.add_child(game)
	while game.preparing:await process_frame
	game.music.stop()
	game.set_process(false)
	game.set_process_input(false)
	game.hero.warp(Vector2(118.,3.))
	game.update_view(0.,true)
	whole.name="Qinghe"
	# The supports and sight blockers are actual runtime meshes. Tiny soft
	# foreground grass, billboard trees, people and water do not support a foot.
	for node in game.town.get_children():
		if not node is MeshInstance3D or node.mesh==null:continue
		if node.material_override==game.town.river_surface:continue
		if node.mesh is PlaneMesh and node!=game.town.western_grade:continue
		if node.name in ["坡石花木"] or node.mesh is QuadMesh:continue
		if node==game.town.orb:continue
		collect(node)
	for group in [game.stage.harvest,game.stage.banks]:
		for node in group.find_children("*","MeshInstance3D",true,false):collect(node)
	assert(gate and placed.has("WestArch") and placed.has("Path_Banks"))
	var doc:=GLTFDocument.new()
	var state:=GLTFState.new()
	var err:=doc.append_from_scene(whole,state)
	if err==OK:err=doc.write_to_filesystem(state,path.path_join("survey.glb"))
	print("Survey ",count," meshes, ",faces," triangles. Save result ",error_string(err))
	whole.free()
	game.queue_free()
	await process_frame
	await process_frame
	quit(0 if err==OK else 1)

func collect(node:MeshInstance3D)->void:
	var mesh:=node.mesh
	var t:=node.global_transform
	var bounds:=t*node.get_aabb()
	if not area.intersects(bounds.grow(.02)):return
	var part:=ArrayMesh.new()
	for i in mesh.get_surface_count():
		if mesh is ArrayMesh and mesh.surface_get_primitive_type(i)!=Mesh.PRIMITIVE_TRIANGLES:continue
		var a:=mesh.surface_get_arrays(i)
		var pos:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
		var ids:PackedInt32Array
		if a[Mesh.ARRAY_INDEX]!=null:ids=a[Mesh.ARRAY_INDEX]
		if ids.is_empty():
			for j in pos.size():ids.append(j)
		if node==game.town.western_grade:
			for j in pos.size():
				pos[j].y+=.19*smoothstep(80.,87.,(t*pos[j]).x)
		if maxf(bounds.size.x,bounds.size.z)>48.:
			var clipped:=PackedInt32Array()
			var near:=area.grow(1.)
			for j in range(0,ids.size(),3):
				if not (near.has_point(t*pos[ids[j]]) or near.has_point(t*pos[ids[j+1]]) or near.has_point(t*pos[ids[j+2]])):continue
				clipped.append(ids[j])
				clipped.append(ids[j+1])
				clipped.append(ids[j+2])
			ids=clipped
		if ids.is_empty():continue
		var out:=[]
		out.resize(Mesh.ARRAY_MAX)
		out[Mesh.ARRAY_VERTEX]=pos
		out[Mesh.ARRAY_INDEX]=ids
		part.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,out)
		faces+=ids.size()/3
	if not part.get_surface_count():return
	var n:=MeshInstance3D.new()
	var label:=str(node.name)
	if label.begins_with("WestGate_"):gate=true
	match label:
		"Path_Banks":placed[label]=true
		_:placed[label.get_slice("_",0)]=true
	if node==game.town.western_grade:label="WestGrade"
	elif node.material_override==game.town.pavement:label="Cobble"
	elif label.begins_with("@"):label="Ground"
	n.name=label+"_"+str(count)
	n.mesh=part
	n.transform=t
	whole.add_child(n)
	n.owner=whole
	count+=1

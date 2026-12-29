extends Node3D
## The imported mesh is visual only. Traversal uses the measured planes in
## Paths, and Luoxia's heightfield. Lamps, water and trees share main's clock.
const Paths=preload("res://trails/paths.gd")
const LIBRARY=preload("res://models/trails.glb")
const MOVED := [[36.86,-2.47,41.44,-9.4],[39.70,-4.20,29.20,-9.90]]
const LIGHTS := [[32.55,3.29,-7.31],[37.55,3.29,-7.31],[57.95,1.71,10.83],
	[171.58,2.85,77.64],[180.42,3.3,77.8],[183.59,3.3,77.8],[192.43,2.85,77.64],
	[179.24,2.1,81.49],[184.74,2.1,81.49],[201.,32.,-163.94]]
var finish:=ShaderMaterial.new()
var water:=ShaderMaterial.new()
var lamps:Array[OmniLight3D]=[]
var rotor:MeshInstance3D
var pieces:Dictionary={}
var thinned:=0
var shifted:=0
var phase:=0.

func bind(game) -> void:
	name="Byways"
	game.add_child(self)
	_field_edges(game)
	if DisplayServer.get_name()!="headless":_make_room(game.land.get_node("Village"))
	finish.shader=preload("res://trails/lacquer.gdshader")
	finish.set_shader_parameter("fibres",preload("res://art/qinghe_fibres.png"))
	finish.set_shader_parameter("lithic",preload("res://art/qinghe_stone.png"))
	water.shader=preload("res://trails/lotus.gdshader")
	water.set_shader_parameter("reflection",game.reflected.get_texture())
	var model:=LIBRARY.instantiate()
	add_child(model)
	for node:MeshInstance3D in model.find_children("*","MeshInstance3D",true,false):
		var id:=str(node.name)
		pieces[id]=node
		node.material_override=finish
		if id=="Wind_Rotor":rotor=node
		if id=="Lotus_Pool":
			node.layers=2
			node.material_override=water
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for site in LIGHTS:
		var lamp:=OmniLight3D.new()
		lamp.position=Vector3(site[0],site[1],site[2])
		lamp.light_color=Color("ffae54")
		lamp.omni_range=3.45
		lamp.omni_attenuation=1.36
		lamp.light_energy=0.
		lamp.visible=false
		lamps.append(lamp)
		add_child(lamp)

func _field_edges(game) -> void:
	# A low irregular screen of the same deciduous cards as the original map.
	# The gap above the rotor is intentional. Keep the mountains visible there.
	var token:=RandomNumberGenerator.new()
	token.seed=23057
	var trees:=[[],[],[],[]]
	for s in [-1.,1.]:
		for i in 37:
			var x:=token.randf_range(20.5,76.)
			var d:=token.randf_range(12.8,20.5) if s<0. else token.randf_range(16.4,23.4)
			var n:=token.randi_range(0,3)
			var h:=token.randf_range(2.9,6.3)
			if s<0. and x>29. and x<42.:h*=.48
			if s>0. and x>48. and x<68.:
				d=token.randf_range(17.25,19.35)
				h*=.63
			trees[n].append(Vector3(x,h,d*s))
	for item in [[0,27.2,4.9,-11.1],[1,44.4,3.62,-9.4],[3,48.,3.94,12.25],
			[1,63.65,3.63,15.18],[2,66.23,3.15,14.18],[3,54.37,1.81,15.7],
			[2,50.63,3.23,13.83],[1,25.7,3.2,-10.3]]:
		trees[item[0]].append(Vector3(item[1],item[2],item[3]))
	var sheets:=[preload("res://art/maple.webp"),preload("res://art/camphor.webp"),
		preload("res://art/willow.webp"),preload("res://art/bamboo.webp")]
	var quad:=QuadMesh.new()
	for n in trees.size():
		var grove:=MultiMeshInstance3D.new()
		var scatter:=MultiMesh.new()
		scatter.transform_format=MultiMesh.TRANSFORM_3D
		scatter.mesh=quad
		scatter.instance_count=trees[n].size()
		for i in trees[n].size():
			var b:Vector3=trees[n][i]
			var scale3:=Vector3(b.y if i%2 else -b.y,b.y,1.)
			var origin:=Vector3(b.x,b.y*.467+minf(.159,maxf(0.,absf(b.z)-14.)*.047),b.z)
			scatter.set_instance_transform(i,Transform3D(Basis.from_scale(scale3),origin))
		grove.multimesh=scatter
		grove.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		grove.extra_cull_margin=5.
		game.town.tree_groups[grove]=sheets[n]
		add_child(grove)

func _make_room(village:Node) -> void:
	var outline:=PackedVector2Array()
	for corner in Paths.fields.solids.back().outline:
		outline.append(Vector2(corner[0],corner[1]))
	for batch in village.get_children():
		var old:MultiMesh=batch.multimesh
		var mat:Material=batch.material_override
		var grain:bool=mat is ShaderMaterial and mat.shader==preload("res://wheat.gdshader")
		if grain:
			# Preserve tint and transform, compact the surviving row instances.
			var crop:MultiMesh=old.duplicate()
			var count:=0
			for i in old.instance_count:
				var tx:=old.get_instance_transform(i)
				var spot:=Vector2(tx.origin.x,tx.origin.z)
				if Paths.touches_crop(spot) or Geometry2D.is_point_in_polygon(spot,outline):
					thinned+=1
					continue
				if count!=i:
					crop.set_instance_transform(count,tx)
					if old.use_colors:crop.set_instance_color(count,old.get_instance_color(i))
					if old.use_custom_data:crop.set_instance_custom_data(count,old.get_instance_custom_data(i))
				count+=1
			crop.visible_instance_count=count
			batch.multimesh=crop
			continue
		# Move the trees and their separate contact shadows together. Do not
		# mutate geometry.scn's shared MultiMeshes on subsequent scene loads.
		if old.instance_count>100:continue
		for i in old.instance_count:
			var tf:=old.get_instance_transform(i)
			for tree in MOVED:
				if absf(tf.origin.x-tree[0])>.014 or absf(tf.origin.z-tree[1])>.014:continue
				if batch.multimesh==old:batch.multimesh=old.duplicate()
				tf.origin.x=tree[2]
				tf.origin.z=tree[3]
				batch.multimesh.set_instance_transform(i,tf)
				shifted+=1

func step(game,delta:float) -> void:
	var p:Vector3=game.hero.position
	visible=not game.shop.visible
	if not visible:return
	var weather=game.world_time
	var env:=Vector4(weather.snow,weather.wet,weather.darkness,maxf(weather.spring,weather.summer))
	finish.set_shader_parameter("climate",env)
	finish.set_shader_parameter("focus",p+Vector3.UP*.87)
	finish.set_shader_parameter("cutaway",not game.overview)
	finish.set_shader_parameter("breeze",1.+weather.air.z*.68)
	water.set_shader_parameter("climate",env)
	water.set_shader_parameter("mirrored",false)
	phase=fposmod(phase+delta*(.281+.15*weather.air.x+.11*weather.air.z),TAU)
	rotor.rotation.z=-phase
	for lamp in lamps:
		lamp.visible=weather.darkness>.015 and lamp.position.distance_squared_to(p)<37.*37.
		if lamp.visible:
			lamp.light_energy=weather.darkness*(1.19+.081*sin(4.6*game.clock+lamp.position.x))
	for id:String in pieces:
		var piece:MeshInstance3D=pieces[id]
		if id.begins_with("Port"):piece.visible=game.in_town and (game.overview or p.z>10.)
		elif id.begins_with("Cliff"):piece.visible=game.on_ridge
		elif id.begins_with("Mill"):piece.visible=p.x<32.
		else:piece.visible=p.x<109 and p.z> -29 and p.z<49 and not game.overview

func reflect(game) -> bool:
	# Use the existing half-resolution viewport only when the pond is visible.
	if game.hero.position.x<32. or game.hero.position.x>79.:return false
	for plane in game.camera.get_frustum():
		var extent:=7.14*absf(plane.normal.x)+3.92*absf(plane.normal.z)
		if plane.distance_to(Vector3(57.7,.137,10.))>extent+.14:return false
	var eye:Vector3=game.camera.position
	var target:Vector3=game.target
	game.reflected.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	water.set_shader_parameter("mirrored",true)
	water.set_shader_parameter("aspect",game.get_viewport().get_visible_rect().size.aspect()/Vector2(game.reflected.size).aspect())
	game.mirror.position=Vector3(eye.x,.274-eye.y,eye.z)
	game.mirror.look_at(Vector3(target.x,.274-target.y,target.z))
	return true

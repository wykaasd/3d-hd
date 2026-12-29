extends Node3D

# The north road and town share world coordinates. No extra viewport, player
# or save file is created for Luoxia.
var data = JSON.parse_string(FileAccess.get_file_as_string("res://luoxia.json"))
var districts = data.districts
var terrain = preload("res://luoxia/land.gd").new()
var forest = preload("res://luoxia/forest.gd").new()
var assets := {}
var scenery := []
var sight=preload("res://luoxia/cover.gd").new()
var paint := ShaderMaterial.new()
var lake_material: ShaderMaterial
var fall:=ShaderMaterial.new()
var clouds: Array[ShaderMaterial] = []
var font := SystemFont.new()
var looking := false
var reveal := 0.0
var time := 0.0
var lights := []
var school
var residents=preload("res://tangmen/cast.gd").new()
var earth:=ShaderMaterial.new()
var pools:Array[ShaderMaterial]=[]
const LOOKOUT := Vector2(161,-169)
const LODGE := Vector2(139,-193)

func elevation(point: Vector2) -> float:
	return terrain.elevation(point)

func surface(point: Vector2) -> float:
	return terrain.surface(point)

func autumn(y: float) -> float:
	return clampf((y-7.19)/(43.-7.19),0.,1.)

func plantable(point: Vector2, margin: float) -> bool:
	return terrain.plantable(point,margin)

# When orbiting on the uphill side, a cliff may sit between the camera
# and the player. Lift the boom enough to keep the entire sightline clear.
func camera_lift(focus: Vector3, eye: Vector3) -> float:
	var lift := 0.0
	var count := ceili(focus.distance_to(eye)/.55)
	for i in range(1,count+1):
		var fraction := float(i)/count
		var p := focus.lerp(eye,fraction)
		var clearance := lerpf(.27,1.3,fraction)
		var gap := surface(Vector2(p.x,p.z))+clearance-p.y
		lift=maxf(lift,gap/fraction)
	return lift

func _ready():
	font.font_names=PackedStringArray(["KaiTi","STKaiti","Microsoft YaHei"])
	terrain.build(data)
	earth.shader=preload("res://luoxia/earth.gdshader")
	earth.set_shader_parameter("lithic",preload("res://art/stone.webp"))
	# Exclude terrain below the water plane from the reflected camera.
	instance("Ground",terrain.mesh,earth).layers=2
	paint.shader=preload("res://luoxia/mineral.gdshader")
	paint.set_shader_parameter("fibres",preload("res://art/qinghe_fibres.png"))
	paint.set_shader_parameter("tiles",preload("res://art/qinghe_tiles.png"))
	paint.set_shader_parameter("lithic",preload("res://art/stone.webp"))
	paint.set_shader_parameter("court_origin",Vector2(data.school.center[0],data.school.center[1]))
	var library=preload("res://models/luoxia.glb").instantiate()
	for node in library.find_children("*","MeshInstance3D",true,false):
		assets[str(node.name)]=node.mesh
		node.mesh.surface_set_material(0,paint)
	library.free()
	architecture()
	school=preload("res://tangmen/school.gd").new()
	add_child(school)
	school.build(self)
	add_child(residents)
	residents.build(self)
	var medicine=preload("res://luoxia/medicine.gd").new()
	add_child(medicine)
	medicine.build(self)
	sight.prepare(scenery)
	var masonry=preload("res://luoxia/masonry.gd").new()
	instance("Footpaths",masonry.build(terrain,data),paint)
	water_and_clouds()
	add_child(forest)
	forest.build(self)
	visible=false

func instance(id:String,mesh: Mesh,material: Material=null) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name=id
	node.mesh=mesh
	node.material_override=material
	add_child(node)
	return node

func prop(id:String, p:Vector2, angle:=0., base:float=-1., size:=1.) -> MeshInstance3D:
	var h := surface(p) if base<0 else base
	var node := instance(id,assets[id])
	node.position=Vector3(p.x,h,p.y)
	node.rotation.y=angle
	node.scale=Vector3.ONE*size
	if id!="StoneLamp":
		scenery.append([node,(node.transform*node.get_aabb()).grow(.18)])
	return node

func sign_at(parent:Node3D,text:String,p:Vector3,pixel:float,tint:Color):
	var label:=Label3D.new()
	label.text=text
	label.font=font
	label.font_size=68
	label.pixel_size=pixel
	label.line_spacing=-8
	label.modulate=tint
	label.position=p
	label.outline_size=2
	label.outline_modulate=Color("462111")
	parent.add_child(label)

func lamp(p:Vector3,radius:=3.4):
	var light:=OmniLight3D.new()
	light.position=p
	light.light_color=Color("ffb359")
	light.omni_range=radius
	# Broad paper lanterns on the terrace throw a diffuse pool of light.
	if radius>5.:
		light.omni_attenuation=.76
		light.light_color=Color("ffcb8c")
	light.light_energy=1.04
	light.visible=false
	add_child(light)
	lights.append(light)

func architecture():
	# Leave the view through the ring open. The two feet are outside the fork.
	for x in [199.53,202.47]:terrain.reserve(Vector2(x,-164.48),.54,true)
	terrain.reserve(Vector2(201,-163.9),2.35)
	var rim_pine:=prop("OldPine",Vector2(196.25,-165.78),-.66,-1.,.87)
	terrain.reserve(Vector2(rim_pine.position.x,rim_pine.position.z),1.44)
	var stele:=prop("Tablet",Vector2(184.92,-79),-.32)
	sign_at(stele,"落\n霞\n岭",Vector3(0,1.2,.33),.0049,Color("942517"))
	terrain.reserve(Vector2(184.92,-79),1.,true)
	var lodge:=prop("MistLodge",LODGE,0,43.)
	sign_at(self,"桥 断 勿 行",Vector3(211.31,29.68,-160.788),.0031,Color("ffda92"))
	sign_at(lodge,"栖 云 楼",Vector3(0,2.95,2.408),.0056,Color("ffdc7b"))
	for x in [136.,142.]: lamp(Vector3(x,45.1,-190.05))
	for x in range(135,144): terrain.reserve(Vector2(x,-193),3.31,true)
	prop("MaplePavilion",Vector2(148,-99),0,9.5)
	lamp(Vector3(148,11.85,-99))
	for i in 6:
		var r:=TAU*i/6.
		terrain.reserve(Vector2(148,-99)+Vector2(cos(r),sin(r))*1.87,.32,true)
		if i%3!=1:
			terrain.reserve(Vector2(148,-99)+Vector2(cos(r+PI/6),sin(r+PI/6))*1.62,.49,true)
	terrain.reserve(Vector2(148,-99),3.)
	for i in 3:
		var p:=Vector2(191.5,-92-i*6)
		prop("TempleWall",p,-PI/2,8.8+i*.22)
		terrain.reserve(p,3.12)
	prop("StonePagoda",Vector2(189.55,-101))
	terrain.reserve(Vector2(189.55,-101),1.29,true)
	for item in [[156,-102,.71],[187,-110,.78],[130,-125,.9],[144,-141,1.13],
			[187,-157,.81],[131,-190,1.0],[215,-158,.79]]:
		var p := Vector2(item[0],item[1])
		prop("OldPine",p,item[0]*1.33,-1,item[2])
		terrain.reserve(p,1.84)
	for item in [[178.5,-77],[185.5,-77],[171.54,-90],[176.46,-90],[171.54,-108],[176.46,-108],
			[183.7,-97],[150.5,-95],[163,-117.6],[156,-113.6],[143,-123.2],[129,-119.7],
			[124,-131.1],[144.8,-135],[165,-139.4],[181,-149.5],[197.1,-145.0],
			[196.94,-159.91],[183.5,-160.35],[144,-164.4],[131,-175.3],
			[129.7,-182.4],[135.9,-185.2]]:
		var p:=Vector2(item[0],item[1])
		var post:=prop("StoneLamp",p)
		terrain.reserve(p,.55,true)
		lamp(post.position+Vector3.UP*1.22)

func water_and_clouds():
	for pool in data.pools:
		var plane:=PlaneMesh.new()
		plane.size=Vector2(pool[2],pool[3])*2.4
		var water:=ShaderMaterial.new()
		water.shader=preload("res://luoxia/lake.gdshader")
		water.set_shader_parameter("flow",preload("res://art/qinghe_fibres.png"))
		pools.append(water)
		if pool==data.pools[0]: lake_material=water
		water.set_shader_parameter("waterfall",pool==data.pools[1])
		var node:=instance("Pool",plane,water)
		node.position=Vector3(pool[0],pool[4],pool[1])
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.layers=2
	fall.shader=preload("res://luoxia/fall.gdshader")
	fall.set_shader_parameter("flow",preload("res://art/qinghe_fibres.png"))
	for strand in [[134.,-141.7,4.25,26.58],[132.28,-141.,1.18,26.18],[135.72,-141.5,.86,26.33]]:
		var st:=SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in 24:
			for corner in [[0,0],[1,0],[1,1],[0,0],[1,1],[0,1]]:
				var t:float=(i+corner[1])/24.
				var width:float=strand[2]*(1.0+.12*t+.03*cos(t*23.0))
				st.set_uv(Vector2(corner[0],t))
				st.add_vertex(Vector3(strand[0]+width*(corner[0]-.5),lerpf(strand[3],15.64,t*t),lerpf(strand[1],-138.,t)))
		var ribbon:=instance("Waterfall",st.commit(),fall)
		ribbon.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for item in [[134,16.9,-137,15,4,0],[167,9.15,-101,30,3.5,.53],[144,27,-149,15,4,0],
			[207,27,-170,32,10,.3],[174,33,-163,26,5,-.3],[147,33,-183,38,10,.7],
			[137,36,-176,28,9,-.6],[172,38,-195,50,11,0],[127,41,-202,53,10,-.3],
			[148,44,-183,34,18,.74],[146,45,-186,27,21,.56],[144,45,-187,33,20,.86]]:
		var quad:=QuadMesh.new()
		quad.size=Vector2(item[3],item[4])
		var mist:=ShaderMaterial.new()
		mist.shader=preload("res://luoxia/mist.gdshader")
		var node:=instance("ValleyMist",quad,mist)
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.position=Vector3(item[0],item[1],item[2])
		node.rotation.y=item[5]
		if item[1]>=44: clouds.append(mist)

func reflection(viewport:SubViewport, mirror: Camera3D, eye:Vector3, aim:Vector3, enabled:bool):
	var water_level:float=data.pools[0][4]
	lake_material.set_shader_parameter("mirrored",enabled)
	if not enabled: return
	viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	lake_material.set_shader_parameter("reflection",viewport.get_texture())
	mirror.position=Vector3(eye.x,2*water_level-eye.y,eye.z)
	mirror.look_at(Vector3(aim.x,2*water_level-aim.y,aim.z))

func step(eye:Vector3, feet:Vector3, wide:bool, delta:float, calendar, clean:bool):
	time+=delta
	visible=feet.x>95 and (feet.z< -21 or wide)
	if not visible: return
	school.parts["EastRotor"].rotation.z=time*.29
	var camera:=get_viewport().get_camera_3d()
	if wide and school.panorama and camera:
		eye=school.overlook(camera)
	if not wide:school.panorama=false
	if not wide and reveal==0. and "town_env" in get_parent():
		var estate:float=smoothstep(129.,143.,-feet.z)
		var env:Environment=get_parent().town_env
		env.fog_depth_end+=estate*60.
		env.fog_depth_begin+=estate*16.
		var adjusted:Vector3=school.frame(camera,feet,eye)
		if not adjusted.is_equal_approx(eye):
			eye=adjusted
			var lift:=camera_lift(feet+Vector3.UP*.78,eye)
			if lift>.001:
				var aim:=eye-camera.global_basis.z*eye.distance_to(feet)
				eye.y+=lift
				camera.global_position=eye
				camera.look_at(aim)
	residents.tick(eye,feet,wide,delta,clean)
	# Keep the early-autumn height gradient while sharing the town calendar.
	var climate:=Vector4(calendar.spring,smoothstep(.48,1.,calendar.summer),calendar.snow,calendar.darkness)
	forest.update_view(eye,feet,wide,delta,climate)
	earth.set_shader_parameter("climate",climate)
	earth.set_shader_parameter("wet",calendar.wet)
	paint.set_shader_parameter("snow",calendar.snow)
	paint.set_shader_parameter("night",calendar.darkness)
	paint.set_shader_parameter("wet",calendar.wet)
	fall.set_shader_parameter("night",calendar.darkness)
	for material in pools:
		material.set_shader_parameter("climate",climate)
	var cut:float=school.threshold(eye,feet,wide,delta)
	for entry in scenery:
		var front:bool=entry[0].name in school.FRONT
		sight.update(entry,eye,feet+Vector3.UP*.832,delta,wide,cut if front else 0.)
	var evening:=smoothstep(.035,.78,calendar.darkness)
	for light in lights:
		var falloff:=1.-smoothstep(205.,325.,light.position.distance_squared_to(feet))
		if wide and school.panorama:
			falloff=1. if light.position.z< -140. else 0.
		light.visible=(not wide or school.panorama) and evening*falloff>.001
		if light.visible: light.light_energy=(1.28+.05*sin(time*3.+light.position.x))*evening*falloff
	var opacity=smoothstep(11.,22.,Vector2(feet.x,feet.z).distance_to(LODGE))
	for cloud in clouds:
		var mist:=lerpf(.055,.39+.08*sin(time*.32),opacity*(1.-reveal))
		cloud.set_shader_parameter("density",mist*(.57 if wide else 1.))
		cloud.set_shader_parameter("mist_color",Color("f0e6db").lerp(Color("6c7994"),evening))

func action(point:Vector2) -> String:
	if looking: return "收回目光"
	return "静候云开" if point.distance_to(LOOKOUT)<=5.45 else ""

func toggle_lookout(hero):
	looking=not looking
	if looking: hero.heading=hero.here().direction_to(LODGE)

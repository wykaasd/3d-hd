extends Node3D

# The north road and town share world coordinates. No extra viewport, player
# or save file is created for Luoxia.
var data = JSON.parse_string(FileAccess.get_file_as_string("res://luoxia.json"))
var districts = data.districts
var terrain = preload("res://luoxia/land.gd").new()
var forest = preload("res://luoxia/forest.gd").new()
var assets := {}
var arcade=preload("res://yunxiu/arcade.gd").new()
var paints:Array[ShaderMaterial]=[]
var scenery := []
var canopy:MeshInstance3D
var roof_cut:=0.
var sight=preload("res://luoxia/cover.gd").new()
var lake_material: ShaderMaterial
var cascade=preload("res://yunxiu/cascade.gd").new()
var fall:=ShaderMaterial.new()
var clouds: Array[Array] = []
var font := SystemFont.new()
var looking := false
var dial_view:=0.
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
	var count := maxi(1,ceili(focus.distance_to(eye)/.29))
	for i in range(1,count+1):
		var fraction := float(i)/count
		var p := focus.lerp(eye,fraction)
		var clearance := lerpf(.27,1.3,fraction)
		var gap := surface(Vector2(p.x,p.z))+clearance-p.y
		lift=maxf(lift,gap/fraction)
	return lift

# The old vertical correction doubled the distance to the hero when turning
# uphill in the gully. Retract on the already cleared ray so the depth,
# player height in frame and response to the wheel stay consistent.
func clear_eye(focus:Vector3,eye:Vector3)->Vector3:
	var lift:=camera_lift(focus,eye)
	if lift<=.0001:return eye
	var radius:=focus.distance_to(eye)
	var ray:=eye+Vector3.UP*lift-focus
	return focus+ray.normalized()*radius

func _ready():
	font.font_names=PackedStringArray(["KaiTi","STKaiti","Microsoft YaHei"])
	terrain.build(data)
	earth.shader=preload("res://luoxia/earth.gdshader")
	earth.set_shader_parameter("lithic",preload("res://yunxiu/swatch/Fieldstone.png"))
	earth.set_shader_parameter("flags",preload("res://yunxiu/swatch/Ashlar.png"))
	earth.set_shader_parameter("grass",preload("res://yunxiu/swatch/Grass.png"))
	earth.set_shader_parameter("grit",preload("res://yunxiu/swatch/Earth.png"))
	earth.set_shader_parameter("slab",preload("res://yunxiu/swatch/Slab.png"))
	earth.set_shader_parameter("flat_pass",OS.get_environment("QX_MATERIALS")=="flat")
	earth.set_shader_parameter("clay",OS.get_environment("QX_MATERIALS")=="clay")
	# Exclude terrain below the water plane from the reflected camera.
	instance("Ground",terrain.mesh,earth).layers=2
	arcade.add(self,"sanctuary")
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
	# Stairs and bridge structure are drawn by Yunxiu Stage. The grid still
	# supplies height, collision, stair projection and route reservations.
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
	if id!="MapleCanopy":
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
	var rim_pine:=prop("OldPine",Vector2(196.25,-165.78),-.033,-1.,.87)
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
	canopy=prop("MapleCanopy",Vector2(148,-99),0,9.5)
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
		preload("res://yunxiu/waterways.gd").dress(water,4)
		pools.append(water)
		if pool==data.pools[0]: lake_material=water
		water.set_shader_parameter("waterfall",pool==data.pools[1])
		var node:=instance("Pool",plane,water)
		node.position=Vector3(pool[0],pool[4],pool[1])
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.layers=2
	cascade.build(self,fall)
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
		clouds.append([mist,float(item[1])])

func reflection(viewport:SubViewport, mirror: Camera3D, eye:Vector3, aim:Vector3, enabled:bool):
	var water_level:float=data.pools[0][4]
	lake_material.set_shader_parameter("mirrored",enabled)
	if not enabled: return
	viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	lake_material.set_shader_parameter("reflection",viewport.get_texture())
	lake_material.set_shader_parameter("aspect",get_viewport().get_visible_rect().size.aspect()/Vector2(viewport.size).aspect())
	mirror.position=Vector3(eye.x,2*water_level-eye.y,eye.z)
	mirror.look_at(Vector3(aim.x,2*water_level-aim.y,aim.z))

func step(eye:Vector3, feet:Vector3, wide:bool, delta:float, calendar, clean:bool):
	time+=delta
	visible=feet.x>95 and (feet.z< -21 or wide)
	if not visible: return
	school.parts["EastRotor"].rotation.z=time*.29
	school.firelight(feet,wide,time)
	var camera:=get_viewport().get_camera_3d()
	if wide and school.panorama and camera:
		eye=school.overlook(camera)
	if not wide:school.panorama=false
	if not wide and reveal==0. and "town_env" in get_parent():
		var adjusted:Vector3=school.frame(camera,feet,eye)
		if not adjusted.is_equal_approx(eye):
			eye=adjusted
			var safe_eye:=clear_eye(feet+Vector3.UP*.78,eye)
			if not eye.is_equal_approx(safe_eye):
				var aim:=eye-camera.global_basis.z*eye.distance_to(feet)
				eye=safe_eye
				camera.global_position=eye
				camera.look_at(aim)
	residents.tick(eye,feet,wide,delta,clean)
	# Keep the early-autumn height gradient while sharing the town calendar.
	var climate:=Vector4(calendar.spring,smoothstep(.48,1.,calendar.summer),calendar.snow,calendar.darkness)
	forest.update_view(eye,feet,wide,delta,climate)
	earth.set_shader_parameter("climate",climate)
	earth.set_shader_parameter("wet",calendar.wet)
	for swatch in paints:
		swatch.set_shader_parameter("snow",calendar.snow)
		swatch.set_shader_parameter("wet",calendar.wet)
		swatch.set_shader_parameter("night",calendar.darkness)
	fall.set_shader_parameter("night",calendar.darkness)
	cascade.step(feet,calendar.darkness,wide)
	for material in pools:
		material.set_shader_parameter("climate",climate)
	var span:=Vector2(feet.x,feet.z).distance_to(Vector2(148.,-99.))
	var opening:=0. if wide else 1.-smoothstep(2.07,3.11,span)
	if not wide and opening<1. and span<24.:
		var point:=feet+Vector3.UP*.866
		var distance_y:=eye.y-point.y
		if distance_y>1.:
			var line:=point.lerp(eye,clampf((12.98-point.y)/distance_y,0.,1.))
			var radius:=Vector2(line.x-148.,line.z+99.).length()
			opening=maxf(opening,1.-smoothstep(3.23,4.031,radius))
	roof_cut=opening if delta==0. or wide else move_toward(roof_cut,opening,delta*5.19)
	var lid:ShaderMaterial=canopy.mesh.surface_get_material(0)
	lid.set_shader_parameter("threshold_cut",roof_cut)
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
	for row in clouds:
		var cloud:=row[0] as ShaderMaterial
		var level:float=row[1]
		var mist:=.169+.036*sin(time*.49+level)
		if level>43.:mist=lerpf(.045,.364+.071*sin(time*.32),opacity*(1.-reveal))
		elif level>30.:mist*=1.38-.59*reveal
		elif is_equal_approx(level,27.):mist*=1.-.81*dial_view
		elif is_equal_approx(level,16.9):mist=.28
		cloud.set_shader_parameter("density",mist*(.57 if wide else 1.))
		cloud.set_shader_parameter("mist_color",Color("f0e6db").lerp(Color("6c7994"),evening))

func action(point:Vector2) -> String:
	if looking: return "收回目光"
	return "静候云开" if point.distance_to(LOOKOUT)<=5.45 else ""

func toggle_lookout(hero):
	looking=not looking
	if looking: hero.heading=hero.here().direction_to(LODGE)

extends Node3D

const QingheWater=preload("res://qinghe_water.gd")
const Figure=preload("res://people/figure.gd")
const Animal=preload("res://people/animal.gd")

var data = JSON.parse_string(FileAccess.get_file_as_string("res://journey.json"))
var hero = preload("res://hero.gd").new()
var trails = preload("res://trails/journey.gd").new()
var trail_demo = false
var scenery = preload("res://trails/scenery.gd").new()
@onready var land = $Landscape
@onready var town = $Qinghe
@onready var ridge = $Luoxia
@export var ridge_demo := false
@export var town_overview_start := false
var on_ridge := false
var ridge_checks = OS.get_cmdline_user_args().has("--check-ridge")
var in_town = false
var pharmacy=preload("res://pharmacy.gd").new()
var hospitality=preload("res://hospitality.gd").new()
var shop=pharmacy
var overview = false
var town_demo = OS.get_cmdline_user_args().has("--town")
var checked_in = false
var stream_surface=ShaderMaterial.new()
var sunlight
var fill_light
var world_time=preload("res://almanac.gd").new()
var economy=preload("res://living/economy.gd").new()
var people=preload("res://living/people/people.gd").new()
var community=preload("res://living/community.gd").new()
var life_speed=1
var flood_height=0.
var surfaces=preload("res://village_surfaces.gd").new()
var hearth=OmniLight3D.new()
var porch_lamp=OmniLight3D.new()
var autosave=0.0
var town_env
var focus_effect
var graphics=preload("res://quality/graphics.gd").new()
var reflected = SubViewport.new()
var mirror = Camera3D.new()
var motes = []
var camera = Camera3D.new()
var sky = TextureRect.new()
var music = AudioStreamPlayer.new()
var footsteps := AudioStreamPlayer.new()
var preparing := false
var ui
var meal
var pack
var actors = []
var dialogue = preload("res://conversation.gd").new()
var bridge_scene
var porch=preload("res://farewell/porch.gd").new()
var farewell
var bridge_preview=OS.get_cmdline_user_args().has("--bridge-preview")
var farewell_preview=OS.get_cmdline_user_args().has("--farewell-preview")
var clock = 0.0
var orbit = 0.0
var zoom = 1.0
var target = Vector3.ZERO
var yaw = 0.0
var inside = false
var roof_sight=preload("res://sight.gd").new()
var outside = false
var muted = false
var met = false
var run_preview = farewell_preview and OS.get_cmdline_user_args().has("--run-preview")
var panorama = 0.0
var info = ""
var until = 0.0
var toast = ""
var hide_at = 0.0
var press = null
var drag = false
var drag_button = 0
var was_overview = false
var checks = OS.get_cmdline_user_args().has("--check") or ridge_checks
var verifier
const OFFERS={
	"Forge":[["wood","桃木剑",5],["sword","青钢剑",12]],
	"Silk":[["jade","碧云长袍",8],["ember","赤枫劲装",12]],
	"Feast":[["food","带走清粥",2],["meal","堂食 · 山笋面",4]]
}
const TASKS={"Forge":"搬运木炭","Silk":"整理布匹","Feast":"帮厨洗碗"}
var profile = {"coins":0,"slots":[],"claimed":[],"stage":0,"seen":["home"],"gear":{"衣装":"","兵器":"","背饰":""},
	"mother_entrusted":false,"medicine_delivered":false,"thread_delivered":false}
const Journal=preload("res://dawn/journal.gd")
var save_path=""
var sensitivity=1.
var arriving=false
const TARGETS = [Vector2(-2.08,-2.57),Vector2(-2.32,0.39)]
const BRIDGE_CENTER = Rect2(3.14,2.2,.72,1.6)
const ACTIONS = ["喝粥","取篓"]
const TITLES = ["回屋吃粥","背上药篓","去清河镇回春堂送药"]
const VISITS = [["yard",-7.5,3.1,1.96],["mill",0.83,-1.68,2.12],["well",13.62,0.28,1.85],["bridge",3.5,3,2.2],["willow",8.44,-2.52,2.06],["paddy",10.69,5.74,2.56],["wagon",28.5,2.9,4.2],["harvest",46,3,5.5],["pavilion",73,2.4,4.2]]
const DISCOVERY = {"vista":"落霞岭","granny":"古竹林","boy":"白鹭滩","elder":"松风坳","aunt":"清河镇","farmer":"黑石山","girl":"东田","yard":"晒谷场","mill":"水车","well":"石井","paddy":"东田","willow":"柳树下","bridge":"溪桥","wagon":"牛车","harvest":"秋收田","pavilion":"望山亭"}

func _ready():
	trail_demo=get_tree().get_meta("hd2d_tour",false) or (OS.get_cmdline_user_args().has("--trails") and not get_tree().has_meta("hd2d_trails_started"))
	if trail_demo:get_tree().set_meta("hd2d_trails_started",true)
	get_tree().set_meta("hd2d_tour",false)
	hero.ridge=ridge
	profile.slots.resize(24)
	save_path="user://qinghe_tour.json" if town_overview_start else Journal.FILES[Journal.slot(get_tree())]
	if checks:
		# Headless farewell checks may run while the graphical suite is saving.
		save_path="user://ridge_check.json" if ridge_checks else "user://farewell_check.json" if OS.get_cmdline_user_args().has("--farewell") else "user://check.json"
	if not checks:
		sensitivity=Journal.preferences().get_value("menu","speed",100)*.01
		muted=AudioServer.is_bus_mute(0)
		if not bridge_preview and not farewell_preview and not trail_demo and FileAccess.file_exists(save_path):restore(save_path)
	economy.bind(profile,world_time)
	_setup_environment()
	_build_world()
	town.join_road(land)
	scenery.bind(self)
	world_time.bind_land(self)
	surfaces.bind_land(self)
	data.actors.append_array(JSON.parse_string(FileAccess.get_file_as_string("res://townsfolk.json")))
	data.maps.append(town.map_sheet())
	data.maps.append(preload("res://luoxia/atlas.gd").map_sheet())
	hero.blocks = data.blocks
	add_child(hero)
	camera.fov = 35
	camera.current = true
	add_child(camera)
	_spawn()
	add_child(porch)
	for interior in [pharmacy,hospitality]:
		add_child(interior)
		interior.place_staff(actors)
	reset(false)
	hero.dress(profile.gear)
	footsteps.stream=preload("res://audio/walk.wav")
	footsteps.volume_db=-6
	footsteps.max_polyphony=3
	add_child(footsteps)
	build_interface()
	graphics.bind(self)
	if not checks and DisplayServer.get_name()!="headless":
		preparing=true
		var card=preload("res://dawn/preparation.gd").new()
		add_child(card)
		await card.prepare(self)
		preparing=false
	people.setup(self)
	community.game=self
	add_child(community)
	update_people(0.)
	if not pending_farewell():start_location()
	add_child(music)
	music.stream = load("res://audio/village.wav")
	porch.hush=1. if pending_farewell() or (profile.stage<2 and hero.position.x<-.4) else 0.
	music.volume_db = porch.BASE_LEVEL-80.*porch.hush
	music.finished.connect(music.play)
	if ridge_checks or (checks and OS.get_cmdline_user_args().has("--farewell")):
		muted=true
	else:
		music.play()
	if not checks and not bridge_preview and not farewell_preview and not trail_demo and (get_tree().has_meta("dawn_slot") or pending_farewell()):
		resume_at_save()
	if not checks and get_tree().get_meta("dawn_new",false):
		get_tree().set_meta("dawn_new",false)
		if Journal.preferences().get_value("menu","cinema",true):
			arriving=true
			add_child(preload("res://dawn/arrival.gd").new())
		save_game()
	if not checks and OS.get_cmdline_user_args().has("--graphics"):
		open_graphics.call_deferred()
	if checks:
		verifier = load("res://luoxia/check_ridge.gd" if ridge_checks else "res://check.gd").new()
		verifier.run(self)

func start_location():
	if ridge_demo or OS.get_cmdline_user_args().has("--ridge"):
		hero.warp(Vector2(182,-74.7))
		hero.heading=Vector2.UP
		update_view(0,true)
	var direct=""
	for key in hospitality.SHOPS:
		if OS.get_cmdline_user_args().has("--"+key.to_lower()):direct=key
	if direct:
		hero.warp(hospitality.SHOPS[direct].door)
		switch_shop(true,direct)
	elif OS.get_cmdline_user_args().has("--pharmacy"):
		hero.warp(shop.DOOR)
		switch_shop(true)
	elif OS.get_cmdline_user_args().has("--inn") or OS.get_cmdline_user_args().has("--tea"):
		var tea=OS.get_cmdline_user_args().has("--tea")
		hero.warp(hospitality.TEA_DOOR if tea else hospitality.INN_DOOR)
		switch_shop(true,"Tea" if tea else "Inn")
	elif trail_demo:
		hero.warp(Vector2(25.8,3.))
		hero.heading=Vector2.RIGHT
		orbit=-.211
		trails.selected=1
		notice("山水试玩 · 不写存档　　Tab 查看五处风物")
		update_view(0,true)
	elif run_preview:
		world_time.preview=212*1440+925
		world_time.manual=0
		world_time.refresh()
		hero.warp(Vector2(40.,2.85))
		hero.heading=Vector2.RIGHT
		orbit=0.
		zoom=2.10
		update_view(0.,true)
	elif OS.get_cmdline_user_args().has("--market"):
		hero.warp(Vector2(122,4.35))
		orbit = -.32
		hero.heading = Vector2.RIGHT
		update_view(0,true)
	elif farewell_preview:
		hero.warp(Vector2(-2.86,-1.89))
		hero.heading=Vector2.RIGHT
		update_view(0,true)
	elif bridge_preview:
		profile.stage=2
		profile.mother_entrusted=true
		collect("porch",["pack"])
		profile.gear["背饰"]="pack"
		hero.dress(profile.gear)
		hero.warp(Vector2(3.5,3.))
		hero.heading=Vector2.RIGHT
		update_view(0,true)
	elif town_demo or town_overview_start:
		hero.warp(Vector2(178,6))
		overview=town_overview_start
		orbit = 0. if overview else -.48
		hero.heading = Vector2.UP
		update_view(0,true)

func build_interface():
	var focus_layer := CanvasLayer.new()
	focus_layer.layer = 2
	add_child(focus_layer)
	var focus_rect := ColorRect.new()
	focus_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var focus_material := ShaderMaterial.new()
	focus_material.shader = preload("res://focus.gdshader")
	focus_rect.material = focus_material
	focus_effect = focus_material
	focus_layer.add_child(focus_rect)
	ui = load("res://interface.gd").new()
	ui.game = self
	var layer = CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	layer.add_child(ui)

func pending_farewell():
	return profile.stage==2 and not profile.mother_entrusted

func resume_at_save():
	var loc=profile.get("location",[])
	if pending_farewell() and (loc.size()!=2 or Vector2(loc[0],loc[1]).distance_to(TARGETS[1])>1.18 or hero.floor_at(Vector2(loc[0],loc[1]))<0):
		loc=[-2.94,.44]
	if loc.size()==2 and loc[0]>78.6 and loc[0]<=266 and loc[1]>=-70 and loc[1]<=81.7 and hero.floor_at(Vector2(loc[0],loc[1]))<0:
		# A previous street may now lie under a roof or inside the river.
		loc=[178.,6.]
	if loc.size()==2 and hero.floor_at(Vector2(loc[0],loc[1]))>=0:
		hero.warp(Vector2(loc[0],loc[1]))
		met=profile.get("met",false)
		checked_in=profile.get("registered",false)
		update_view(0,true)
		update_people(0)
		if pending_farewell():begin_farewell()

func begin_farewell():
	if farewell or bridge_scene or dialogue.speaker or ui.mode or shop.visible or arriving: return
	farewell=preload("res://farewell/scene.gd").new()
	add_child(farewell)

func reset(replay=true):
	trails.cancel(true)
	trails.wander_to=-1
	ridge.looking=false
	ridge.reveal=0.0
	shop.hide()
	shop=pharmacy
	hero.set_interior(null)
	if replay:
		world_time.restore(world_time.START)
		profile.stage = 0
		profile.mother_entrusted=false
		if profile.gear["背饰"]=="pack": profile.gear["背饰"]=""
	hero.warp(Vector2(-3.48,2.66))
	hero.route.clear()
	hero.heading = Vector2.DOWN
	clock = 0
	orbit = 0
	zoom = 1
	until = 0
	hide_at = 0
	met = false
	overview = false
	checked_in = false
	inside = false
	outside = false
	for actor in actors:
		var start = actor.route[0]
		actor.point = Vector2(start[0],start[1])
		actor.wait = start[2]
		actor.index = 0
		actor.return_from_rain=null
		actor.heading = actor.initial_heading
	update_view(0,true)
	update_people(0.0)
	if replay:save_game()

func restore(location):
	var state = JSON.parse_string(FileAccess.get_file_as_string(location))
	if state is Dictionary and state.get("slots",[]).size()==24 and state.get("gear") is Dictionary and state.has("seen") and state.has("claimed"):
		profile = state
		profile.coins=maxi(0,int(state.get("coins",0)))
		world_time.restore(state.get("minutes",world_time.START))
		profile.stage = clampi(int(state.stage),0,3)
		# Only new saves can represent an interrupted farewell. Older players
		# who already took the basket must stay where they were.
		profile.mother_entrusted=state.get("mother_entrusted",profile.stage>=2)
		profile.medicine_delivered=state.get("medicine_delivered",false)
		profile.thread_delivered=state.get("thread_delivered",false)
		if economy.account!=null:economy.bind(profile,world_time)

func save_game():
	if preparing:return false
	# During the scene the hero is being staged. Keep the porch checkpoint.
	if farewell:return true
	autosave=0.0
	if bridge_preview or farewell_preview or trail_demo:
		hero.dress(profile.gear)
		return true
	economy.sync()
	profile.minutes=world_time.minutes
	hero.dress(profile.gear)
	var spot=shop.entrance if shop.visible else hero.here()
	profile.location=[spot.x,spot.y]
	profile.met=met
	profile.registered=checked_in
	profile.saved_at=Time.get_unix_time_from_system()
	profile.place="落霞岭" if on_ridge else "清河镇" if in_town else "秋收路" if outside else "青溪村"
	if not Journal.write(save_path,profile):
		notice("存档写入失败")
		return false
	return true

func sound(key):
	if muted: return
	if key=="walk":
		footsteps.play()
		return
	var player = AudioStreamPlayer.new()
	add_child(player)
	player.stream = load("res://audio/"+key+".wav")
	player.volume_db = -6
	player.finished.connect(player.queue_free)
	player.play()

func mute():
	muted = not muted
	AudioServer.set_bus_mute(0,muted)
	notice("已静音" if muted else "声音已开启")

func _setup_environment() -> void:
	var environment := Environment.new()
	town_env = environment
	environment.background_mode = Environment.BG_CANVAS
	environment.background_canvas_max_layer = -1
	environment.background_color = Color(0.58, 0.51, 0.39)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.86, 0.79, 0.80)
	environment.ambient_light_energy = 0.54
	environment.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	environment.tonemap_exposure = 0.92
	environment.fog_enabled = true
	environment.fog_light_color = Color(1.0, 0.83, 0.62)
	environment.fog_light_energy = 1.0
	environment.fog_mode = Environment.FOG_MODE_DEPTH
	environment.fog_depth_begin = 18.8
	environment.fog_depth_end = 34.0
	environment.fog_density = 0.73
	environment.adjustment_enabled = true
	environment.adjustment_brightness = 1.0
	environment.adjustment_contrast = 0.99
	environment.adjustment_saturation = 0.98
	var world_environment := WorldEnvironment.new()
	world_environment.environment = environment
	add_child(world_environment)

	var sun := DirectionalLight3D.new()
	sunlight = sun
	sun.light_color = Color(1.0, 0.86, 0.70)
	sun.light_energy = 0.62
	sun.rotation_degrees = Vector3(-46.0, -32.0, 0.0)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 48.0
	sun.shadow_bias = 0.05
	sun.shadow_normal_bias = 1.0
	add_child(sun)

	var fill := DirectionalLight3D.new()
	fill_light=fill
	fill.light_color = Color(0.72, 0.82, 1.0)
	fill.light_energy = 0.14
	fill.rotation_degrees = Vector3(-30.0, 120.0, 0.0)
	fill.shadow_enabled = false
	add_child(fill)

func _build_world() -> void:
	seed(7014)
	var sky_layer := CanvasLayer.new()
	sky_layer.layer = -10
	add_child(sky_layer)
	sky.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sky.size = Vector2(1810,1080)
	sky.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sky_layer.add_child(sky)
	land.get_node("Mill").position = Vector3(0.83,1.08,-1.68)
	meal = prop("food",-2.08,0.97,-2.57,0.67,0.35)
	pack = prop("pack",-2.32,0.354,0.39,0.53,0.72)
	prop("flowers",-5.41,0.34,0.38,0.55,0.59)
	hearth.position=Vector3(-3.16,2.16,-2.55)
	hearth.light_color=Color("ffca8d")
	hearth.omni_range=4.9
	add_child(hearth)
	porch_lamp.position=Vector3(-2.46,1.92,.77)
	porch_lamp.light_color=Color("ffad61")
	porch_lamp.omni_range=3.95
	add_child(porch_lamp)
	var river = MeshInstance3D.new()
	var plane = PlaneMesh.new()
	plane.size = Vector2(6.52,29)
	river.mesh = plane
	river.position = Vector3(3.5,-0.41,0)
	var water = stream_surface
	water.shader = load("res://water.gdshader")
	# One half-height mirror is reused by the creek, the canal and the lake.
	reflected.size = Vector2i(768,432)
	reflected.disable_3d = false
	reflected.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(reflected)
	mirror.fov = 35
	mirror.cull_mask = 1
	mirror.environment = Environment.new()
	mirror.environment.background_mode = Environment.BG_COLOR
	mirror.environment.background_color = Color("95bdbe")
	mirror.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	mirror.environment.ambient_light_color = Color("ddd5c9")
	mirror.environment.ambient_light_energy = 0.5
	reflected.add_child(mirror)
	river.layers = 2
	water.set_shader_parameter("reflection",reflected.get_texture())
	river.material_override = water
	add_child(river)
	for index in 62:
		var mote = Sprite3D.new()
		mote.texture = load("res://art/map_18.png")
		mote.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		mote.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mote)
		motes.append(mote)

func atmosphere():
	for index in motes.size():
		var mote = motes[index]
		var phase = fposmod(clock*(0.135 if index<42 else 0.22)+index*0.153,1)
		if index<42:
			var origin = data.smoke[index%data.smoke.size()]
			mote.visible = not (inside and index%data.smoke.size()==0)
			mote.position = Vector3(origin[0]+phase*phase*1.9,origin[1]+phase*2.3,origin[2])
			mote.modulate = Color(1,0.91,0.79,0.21*sin(phase*PI))
			mote.pixel_size = (0.58+phase)/96
		else:
			mote.position = Vector3([-9.45,9.55,21,70.15][index%4]+sin(phase*6+index)+phase*1.5,5.4-5.38*phase,sin(index*0.87)*2)
			mote.modulate = Color(1,0.42,0.08,sin(phase*PI))
			mote.visible=world_time.season==2
			mote.pixel_size = 0.0014
			mote.scale.y = 0.56

func prop(id,left,height,depth,width,tall):
	var piece = Sprite3D.new()
	piece.texture = load("res://art/"+id+".webp")
	piece.pixel_size = tall/piece.texture.get_height()
	piece.scale.x = width/(piece.pixel_size*piece.texture.get_width())
	piece.position = Vector3(left,height+tall/2,depth)
	piece.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	piece.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	add_child(piece)
	return piece

func _spawn():
	for definition in data.actors:
		var actor = definition.duplicate(true)
		var sprite
		if actor.name:
			sprite=Figure.new()
			add_child(sprite)
			sprite.setup(actor.kind,actor.name,actor.height)
		else:
			sprite=Animal.new()
			add_child(sprite)
			sprite.setup(actor.kind,actor.height)
		var shadow = MeshInstance3D.new()
		shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		shadow.visibility_range_end = 38.
		var plane = PlaneMesh.new()
		plane.size = Vector2(actor.height*0.81,actor.height*0.48)
		shadow.mesh = plane
		var ink = StandardMaterial3D.new()
		ink.albedo_texture = load("res://art/map_18.png")
		ink.albedo_color = Color(0.09,0.04,0.01,0.62)
		ink.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		shadow.material_override = ink
		add_child(shadow)
		actor.initial_heading = {"front":Vector2.DOWN,"right":Vector2.RIGHT,"left":Vector2.LEFT,"back":Vector2.UP}.get(actor.dir,Vector2.DOWN)
		actor.return_from_rain=null
		actor.shelter=null
		if actor.name in ["方药师","小药童","阿豆","小砚","林小竹"]:
			actor.shelter={"方药师":Vector2(136,.32),"小药童":Vector2(139.85,.31),"阿豆":Vector2(120.9,1.5),"小砚":Vector2(150,-43.6),"林小竹":Vector2(181.55,-2.7)}[actor.name]
		actor.shadow = shadow
		actor.sprite = sprite
		actor.pose_elapsed=0.
		actors.append(actor)

func update_people(delta,pose_delta=-1.):
	# Dialogue pauses route movement, but the actors keep breathing and talking.
	if pose_delta<0.: pose_delta=delta
	people.tick(self,delta)
	for actor in actors:
		if bridge_scene and bridge_scene.stage>=2 and actor.sprite==bridge_scene.boy.sprite: continue
		var speaking=actor.sprite==dialogue.speaker
		var working=actor.name!="何玉麒" and not shop.visible and (people.on_duty(self,actor) or speaking)
		actor.sprite.visible=working
		actor.shadow.visible=working
		if not working: continue
		var route = actor.route
		var close = hero.here().distance_to(actor.point)<1.44 and actor.name!=""
		var mode = 0
		var direction = Vector2.ZERO
		if close or speaking:
			direction = hero.here()-actor.point
			if speaking: mode = 3
		elif actor.shelter!=null and (world_time.air.z>.23 or world_time.air.w>.29) and hero.clear_line(actor.point,actor.shelter):
			if actor.return_from_rain==null: actor.return_from_rain=actor.point
			direction=actor.shelter-actor.point
			if direction.length()>.02:
				actor.point=actor.point.move_toward(actor.shelter,delta*1.75)
				mode=1
			else:
				direction=Vector2.DOWN
		elif actor.return_from_rain!=null:
			direction=actor.return_from_rain-actor.point
			actor.point=actor.point.move_toward(actor.return_from_rain,delta*1.45)
			mode=1
			if actor.point==actor.return_from_rain: actor.return_from_rain=null
		elif actor.wait>0:
			actor.wait-=delta
		elif actor.speed>0:
			var next = (actor.index+1)%route.size()
			var mark = route[next]
			var dest = Vector2(mark[0],mark[1])
			direction = dest-actor.point
			actor.point = actor.point.move_toward(dest,delta*actor.speed)
			mode = 1
			if actor.point.distance_to(dest)<0.001:
				actor.index = next
				actor.wait = mark[2]
		if direction.length()>0: actor.heading = direction.normalized()
		var point:Vector2=actor.point
		if delta==0. or point.x!=actor.shadow.position.x or point.y!=actor.shadow.position.z:
			var ground = max(hero.floor_at(point),0)
			actor.shadow.position = Vector3(point.x,ground+0.017,point.y)
			actor.sprite.position = actor.shadow.position
		# Distant residents still follow their schedules. Limit the rate
		# of sprite frame changes outside the active camera.
		var range_sq:float=hero.here().distance_squared_to(point)
		if speaking or range_sq<38.*38.:
			# Movement and schedules run every tick. Accumulate elapsed time only
			# for distant bone poses, always updating the actor facing the hero.
			var elapsed:float=pose_delta
			if pose_delta>0. and not speaking and graphics.settings.detail<2 and range_sq>49.:
				var interval:=.05 if range_sq<256. else .09
				if graphics.settings.detail==1:interval*=.66
				if not camera.is_position_in_frustum(actor.sprite.position+Vector3.UP):interval=.18
				elapsed+=actor.pose_elapsed
				if elapsed<interval:
					actor.pose_elapsed=elapsed
					continue
			actor.pose_elapsed=0.
			if actor.sprite is Figure:
				if not close and mode==0 and actor.kind in ["farmer","aunt"] and (actor.get("outside") or actor.get("life_shift")==1):
					mode=Figure.WORK
				actor.sprite.animate(elapsed,actor.heading,mode)
				if actor.sprite.carrying: people.props.follow_hand(actor)
			else:
				if mode==0 and sin(clock*1.7+actor.route[0][0])>-.45: mode=2
				actor.sprite.animate(elapsed,actor.heading,mode)

func update_view(delta,snap=false):
	var point = hero.here()
	var left = point.x
	var depth = point.y
	inside = abs(left+4)<2.82 and depth<0.72 and depth>=-3.85
	outside = left>15.6
	on_ridge = depth < -70.
	in_town = left>78.6 and not on_ridge
	if shop.visible or (not in_town and not on_ridge): overview = false
	if not on_ridge or overview: ridge.looking=false
	var mountain = smoothstep(68.,83.,-depth)
	ridge.reveal=move_toward(ridge.reveal,1. if ridge.looking else 0.,delta*.72)
	var gaze=smoothstep(0.,1.,ridge.reveal)
	town.visible = left>38 and not shop.visible
	land.visible=not shop.visible
	$Pavilion.visible=not shop.visible
	sky.visible=not shop.visible
	town_env.background_mode=Environment.BG_COLOR if shop.visible else Environment.BG_CANVAS
	town_env.fog_enabled=not shop.visible
	town_env.background_color=Color("191219") if shop.visible else Color(.58,.51,.39)
	# Keep the eaves out of the porch two-shot, even after Ahe steps outside.
	# Restore them during the pullback, or once a seated conversation ends.
	var show_roof=not inside and dialogue.speaker!=porch.mother and (farewell==null or farewell.age>=15.7)
	roof_sight.cutaway(land.get_node("Roof"),show_roof,delta,snap)
	land.get_node("Mill").rotation.z = -clock*0.35
	meal.visible = profile.stage==0
	pack.visible = profile.stage<2
	var country = smoothstep(12,21,left)
	var framing=dialogue.step(delta,snap)
	var reveal:float=trails.advance(self,delta,snap)
	yaw = camera_angle()+dialogue.turn*framing
	if reveal>0.:yaw=lerp_angle(yaw,trails.SITES[trails.current].yaw,reveal)
	hero.orient(yaw,delta)
	var district = smoothstep(79,102,left)
	var forward = Vector3(-sin(yaw),0,-cos(yaw))
	var aim = Vector3(left+.5*(1-country),lerpf(1.07,1.72,country),depth)+forward*lerpf(1.86,.58,country)
	if inside: aim = Vector3(-4,.91,-1.55)
	var slope = .71 if inside else lerpf(.355,.204,country)
	var distance = (8.8 if inside else 15.7)/zoom
	# Lift above the wheat on approach. Track the hero up the mill steps.
	if left>19.2 and left<76.:
		var spur:=smoothstep(19.2,25.,left)*(1.-smoothstep(68.,76.,left))
		var turn:=spur*smoothstep(.3,5.4,absf(depth-2.91))
		slope=lerpf(slope,.285,spur)
		slope=lerpf(slope,.465,turn)
		aim.y+=hero.position.y*spur-.41*turn
		aim+=forward*.63*turn
		distance+=1.2*turn/zoom
	if run_preview and not inside and not overview:
		var lane := smoothstep(19.,24.,left)*(1.-smoothstep(72.,79.,left))
		aim.y=lerpf(aim.y,.97,lane*smoothstep(1.52,2.1,zoom))
	if district>0:
		aim = aim.lerp(hero.position+Vector3.UP*1.42+forward*1.55,district)
		slope = lerpf(slope,.53,district)
		distance += district*5.2/zoom
	if mountain>0:
		var courtyard = 1.-smoothstep(6.,14.,point.distance_to(ridge.LODGE))
		slope=lerpf(slope,.447-.17*courtyard,mountain)
		aim.y+=mountain*(.5+1.53*courtyard)
		distance+=mountain*1.35/zoom
		var yard=1.-smoothstep(7.4,14.,point.distance_to(Vector2(164,-154)))
		distance=lerpf(distance,14.3/zoom,yard)
		aim.y-=yard*.58
		slope+=yard*.063
	if overview:
		aim = Vector3(165,21,-139) if on_ridge else Vector3(182,2,4)
		slope = .83
		distance = (246+abs(sin(yaw*2))*33)/zoom if on_ridge else (232+abs(sin(yaw))*23+abs(sin(2*yaw))*109)/zoom
	if shop.visible:
		inside=true
		var anchor=shop.position+Vector3.UP*1.29
		aim=anchor+(hero.position-shop.position)*(.18+.51*smoothstep(1.,1.52,zoom))
		slope=.526
		distance=(14.35+2.42*absf(sin(yaw)))/zoom
		shop.look(self,delta,snap)
	if framing>0.:
		aim=aim.lerp(dialogue.focus+Vector3.UP*.49,framing)
		distance=lerpf(distance,8.6+maxf(0.,dialogue.spacing-1.5)*1.4,framing)
	if reveal>0.:
		var site=trails.SITES[trails.current]
		aim=aim.lerp(site.aim,reveal)
		slope=lerpf(slope,site.pitch,reveal)
		distance=lerpf(distance,site.range,reveal)
	if focus_effect:
		focus_effect.set_shader_parameter("dialogue",framing)
		focus_effect.set_shader_parameter("panorama",maxf(float(overview),maxf(.33*mountain,maxf(gaze,.38*reveal))))
		focus_effect.set_shader_parameter("urban",district*(1.-.29*mountain))
		focus_effect.set_shader_parameter("town",district*(1.-mountain) if not shop.visible else 0.)
		focus_effect.set_shader_parameter("interior",float(inside))
	world_time.illuminate(self,district,distance)
	if left>19. and left<79.:
		var haze = smoothstep(19.,28.,left)*(1.-smoothstep(72.,79.,left))
		town_env.fog_depth_begin+=haze*4.2
		town_env.fog_depth_end+=haze*5.8
	if reveal>0.:
		town_env.fog_depth_begin+=2.5*reveal
		town_env.fog_depth_end+=7.*reveal
	camera.set_meta("ink_night",snappedf(world_time.darkness,.01))
	if graphics.game:graphics.light(distance)
	surfaces.step(self)
	if shop.visible:
		sunlight.light_energy=.24
	var blend = 1.0 if snap or was_overview!=overview else 1-exp(-8.0*delta)
	was_overview = overview
	if on_ridge and not overview:
		town_env.fog_depth_begin+=gaze*15
		town_env.fog_depth_end+=mountain*8.+gaze*23
	target = target.lerp(aim,blend)
	camera.position = target+(Vector3.UP*sin(slope)-forward*cos(slope))*distance
	if on_ridge and not overview:
		camera.position.y+=ridge.camera_lift(hero.position+Vector3.UP*.78,camera.position)
	if gaze>0: camera.position=camera.position.lerp(Vector3(166,40.4,-163),gaze)
	camera.look_at(target.lerp(Vector3(139,46.7,-193),gaze))
	if focus_effect:
		var size=get_viewport().get_visible_rect().size
		var base=camera.unproject_position(hero.position)
		var top=camera.unproject_position(hero.position+Vector3.UP*hero.sprite.height)
		var extent=base.distance_to(top)
		var core=base.lerp(top,.5)/size
		focus_effect.set_shader_parameter("actor_plane",Vector4(core.x,core.y,extent*.44/size.x,extent*.63/size.y))
	ridge.step(camera.position,hero.position,overview,delta,world_time,ui!=null and ui.clean)
	for canopy in world_time.canopies:
		canopy.set_shader_parameter("sight_focus",hero.position+Vector3.UP*.93)
		canopy.set_shader_parameter("sight_enabled",not overview and not shop.visible)
	if town.visible:town.check_sight(camera.position,hero.position,overview,delta,snap or overview)
	reflected.render_target_update_mode=SubViewport.UPDATE_DISABLED
	scenery.step(self,delta)
	if not graphics.settings.reflection:
		ridge.lake_material.set_shader_parameter("mirrored",false)
		if town.visible and not on_ridge and not shop.visible:
			town.river_surface.set_shader_parameter("reflected",0.)
			town.river_surface.set_shader_parameter("dusk",world_time.twilight*(1.-world_time.air.x))
			town.river_surface.set_shader_parameter("cloud",world_time.air.x)
	elif left<=17:
		reflect_creek(target)
	elif not shop.visible and scenery.reflect(self):
		town.river_surface.set_shader_parameter("reflected",0.)
	else:
		ridge.reflection(reflected,mirror,camera.position,target,on_ridge and not overview and point.distance_to(Vector2(166,-99))<28.)
		if town.visible and not on_ridge and not shop.visible:
			QingheWater.reflect(self)
	atmosphere()
	sky.texture = preload("res://art/road.webp") if outside else preload("res://art/valley.webp")
	sky.position = Vector2(-247+214*sin(orbit)-minf(left,80)*.64,0)

func reflect_creek(aim:Vector3):
	# Reject only if the whole water rectangle is outside a frustum plane.
	# Small water slivers beside the wheel still reflect in an oblique view.
	for plane in camera.get_frustum():
		var extent=3.26*absf(plane.normal.x)+14.5*absf(plane.normal.z)
		if plane.distance_to(Vector3(3.5,-.41,0.))>extent+.18:
			reflected.render_target_update_mode=SubViewport.UPDATE_DISABLED
			return
	reflected.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	stream_surface.set_shader_parameter("aspect",get_viewport().get_visible_rect().size.aspect()/Vector2(reflected.size).aspect())
	mirror.position=Vector3(camera.position.x,-.82-camera.position.y,camera.position.z)
	mirror.look_at(Vector3(aim.x,-.82-aim.y,aim.z))

func camera_angle():
	return orbit+.17*(1-smoothstep(12,21,hero.position.x))*(.22 if inside else 1.0)

func rotate_view(angle):
	if angle!=0:
		ridge.looking=false
		trails.cancel()
	orbit = wrapf(orbit+angle,-PI,PI)

func _process(delta):
	if preparing or not ui or arriving: return
	if community.busy():return
	ui.queue_redraw()
	porch.tick(delta)
	if farewell:
		clock+=delta
		farewell.step(delta)
		return
	if ui.mode:
		press = null
		return
	clock+=delta
	if bridge_scene:
		bridge_scene.step(delta)
		return
	if dialogue.speaker:
		update_view(delta)
		update_people(0.,delta)
		return
	world_time.tick(delta*life_speed)
	if economy.sync():save_game()
	var flood=world_time.preview<0 and profile.life.event=="河汛"
	var water_level=move_toward(flood_height,.20 if flood else 0.,delta*.15)
	if water_level!=flood_height:
		flood_height=water_level
		town.river_surface.set_shader_parameter("flood",flood_height)
	if not (checks or bridge_preview or farewell_preview or trail_demo):
		autosave+=delta
		if autosave>=30: save_game()
	town.step(delta,hero.position.x)
	if flood_height>0. and town.visible:
		for row in town.boats:row[0].position.y+=flood_height
	rotate_view(delta*1.32*sensitivity*(int(Input.is_key_pressed(KEY_R))-int(Input.is_key_pressed(KEY_Q))))
	var input = Vector2(int(held(KEY_D,KEY_RIGHT))-int(held(KEY_A,KEY_LEFT)),int(held(KEY_S,KEY_DOWN))-int(held(KEY_W,KEY_UP)))
	var running = Input.is_key_pressed(KEY_SHIFT)
	if input!=Vector2.ZERO: overview=false
	if input!=Vector2.ZERO or hero.route:
		ridge.looking=false
		trails.cancel()
	if input!=Vector2.ZERO:trails.wander_to=-1
	var remain = min(delta,0.13)
	var before_step=hero.here()
	while remain>0:
		var span = min(remain,0.016)
		hero.move(span,input,running,camera_angle())
		remain-=span
	if before_step.y>=-70. and hero.position.z< -70. and world_time.preview<0 and economy.sealed():
		hero.warp(before_step)
		hero.route.clear()
		notice("北门积雪　按 L 打开岁时，协助清雪后通行")
	if hospitality.visible: hospitality.step(self,delta)
	update_view(delta)
	if hero.current_action!="idle" and hero.sprite.footfall:sound("walk")
	update_people(delta)
	if world_time.preview>=0 or shop.visible: return
	if profile.stage==2 and profile.mother_entrusted and BRIDGE_CENTER.has_point(hero.here()):
		bridge_scene=preload("res://bridge_scene.gd").new()
		add_child(bridge_scene)
		return
	if in_town or on_ridge:
		for district in (ridge.districts if on_ridge else town.districts):
			if district[1] not in profile.seen and hero.here().distance_to(Vector2(district[2],district[3]))<6.0:
				profile.seen.append(district[1])
				if district[1]=="gate" and "aunt" not in profile.seen: profile.seen.append("aunt")
				if on_ridge and "vista" not in profile.seen: profile.seen.append("vista")
				save_game()
				notice("走访 · "+district[0])
	for visit in VISITS:
		if not visit[0] in profile.seen and hero.here().distance_to(Vector2(visit[1],visit[2]))<visit[3]:
			learn(visit[0])

func held(primary,other):
	return Input.is_physical_key_pressed(primary) or Input.is_key_pressed(other)

func learn(flag):
	if flag in profile.seen or not DISCOVERY.has(flag): return
	profile.seen.append(flag)
	save_game()
	notice("舆图 · "+DISCOVERY[flag])

func notice(message):
	toast = message
	hide_at = clock+3

func say(name_text,words):
	hide_at=0
	info = name_text+"　│　"+words
	until = clock+4.6

func converse(speaker,caption,lines):
	overview=false
	press=null
	drag=false
	hero.route.clear()
	hero.face_towards(speaker.global_position)
	hero.move(0.,Vector2.ZERO,false,yaw)
	hide_at=0
	until=0
	info=caption+"　│　"+"".join(lines)
	dialogue.begin(self,speaker,caption,lines)
	ui.queue_redraw()

func collect(source,items,commit=true):
	if source in profile.claimed: return true
	var slots = profile.slots.duplicate(true)
	var names = []
	for id in items:
		var stack = slots.find_custom(func(entry): return entry!=null and entry.id==id)
		if stack>=0:
			if not profile.gear.has(data.library[id][1]): slots[stack].count+=1
		else:
			var index = slots.find(null)
			if index<0:
				notice("行囊已满，按 B 整理行囊")
				return false
			slots[index] = {"id":id,"count":1}
		names.append(data.library[id][0])
	profile.slots = slots
	profile.claimed.append(source)
	if not commit:return true
	notice("获得　"+"、".join(names)+"　·　B 查看")
	save_game()
	sound("paper")
	return true

func owned(id):
	return profile.slots.any(func(entry):return entry!=null and entry.id==id)

func trade(index):
	var key=hospitality.room
	if ui.mode!="trade" or not hospitality.visible or not key in OFFERS or nearby()!=hospitality.SHOPS[key].action:return
	if index==2:
		world_time.minutes+=60
		world_time.refresh()
		profile.coins+=12
		ui.receipt="忙活了一个小时，工钱十二文。"
		save_game()
		update_view(0,true)
		return
	if index<0 or index>=OFFERS[key].size():return
	var offer=OFFERS[key][index]
	var id=offer[0]
	var equipment=key!="Feast"
	var have=equipment and owned(id)
	var price=0 if have else offer[2]
	if profile.coins<price:
		ui.receipt="铜钱不够，可先在铺里帮工。"
		return
	if id=="meal":
		world_time.minutes+=30
		world_time.refresh()
		update_view(0,true)
		ui.receipt="一碗热面下肚，过了两刻钟。"
	else:
		var slot=profile.slots.find_custom(func(entry):return entry!=null and entry.id==id)
		if slot<0:
			slot=profile.slots.find(null)
			if slot<0:
				ui.receipt="行囊已满，未扣钱。"
				return
			profile.slots[slot]={"id":id,"count":1}
		elif not equipment:
			profile.slots[slot].count+=1
		if equipment:
			profile.gear[data.library[id][1]]=id
			ui.receipt="已穿戴　"+offer[1]
		else:ui.receipt="清粥已放入行囊。"
	profile.coins-=price
	save_game()

func cycle(kind):
	var choices = [""]
	for entry in profile.slots:
		if entry and data.library[entry.id][1]==kind: choices.append(entry.id)
	if choices.size()==1:
		notice("回屋看看木箱吧")
		return
	var id = choices[(choices.find(profile.gear[kind])+1)%choices.size()]
	profile.gear[kind] = id
	notice(data.library[id][0] if id else "青布短衣" if kind=="衣装" else "收起兵器")
	sound("paper")
	save_game()

func rest_place():
	if world_time.preview>=0: return ""
	if inside and hero.here().distance_to(Vector2(-4.97,-1.85))<=1.25: return "家中"
	if hospitality.visible and hospitality.action(hero.here())=="休息 · 长风驿": return "长风驿"
	return ""

func rest(index):
	if ui.mode!="rest" or not rest_place() or index<0 or index>2: return
	var wake=world_time.rest_target(index)
	ui.show_panel("")
	world_time.restore(wake)
	economy.sync()
	until=0.
	update_people(0.)
	update_view(0,true)
	save_game()
	notice("歇息过后　"+world_time.time_text())

func change_floor(up):
	hospitality.select_room("Suite" if up else "Inn")
	hero.set_interior(hospitality)
	hero.warp(shop.CENTER+(Vector2(0,2.28) if up else Vector2(3.42,.53)))
	hero.heading=Vector2.UP if up else Vector2.LEFT
	orbit=0.
	zoom=1.
	until=0
	update_view(0,true)

func switch_shop(enter,key="Pharmacy"):
	if enter:
		shop=pharmacy if key=="Pharmacy" else hospitality
		if shop==hospitality: hospitality.select_room(key)
	hero.set_interior(shop if enter else null)
	shop.visible=enter
	overview=false
	until=0
	hide_at=0
	if enter:
		shop.entrance=hero.here()
		shop.last_zoom=zoom
		shop.last_angle=orbit
		orbit=0.
		zoom=1.
		hero.warp(shop.CENTER+Vector2(0,2.3))
		hero.heading=Vector2.UP
	else:
		zoom=shop.last_zoom
		orbit=shop.last_angle
		hero.warp(shop.entrance)
		hero.heading={"Tea":Vector2.LEFT,"Silk":Vector2.UP}.get(hospitality.room,Vector2.DOWN) if shop==hospitality else Vector2.DOWN
		shop=pharmacy
	update_view(0,true)
	update_people(0.)

func nearby():
	if shop.visible:
		var choice=shop.action(hero.here())
		return choice if world_time.preview<0 or choice.begins_with("出门 · ") or choice=="下楼 · 大堂" else ""
	var scenic=trails.prompt(self)
	if scenic:return scenic
	if world_time.preview>=0: return ""
	if not overview:
		for store in hospitality.SHOPS.values():
			if hero.here().distance_to(store.door)<1.12:return "进入"+store.name
		if pharmacy.at_door(hero.here()): return "进入回春堂"
		if hero.here().distance_to(hospitality.INN_DOOR)<1.23: return "进入长风驿"
		if hero.here().distance_to(hospitality.TEA_DOOR)<1.23: return "进入春江茶肆"
	var point = hero.here()
	if on_ridge:
		var original=ridge.action(point)
		return original if original else community.nearby(point)
	var stage = profile.stage
	if stage<ACTIONS.size():
		var dist = point.distance_to(TARGETS[stage])
		if (stage==0 and inside and dist<=1.34 and point.x> -3.20) or (stage==1 and dist<=1.17 and point.y>=0.16 and point.y<=1.06 and point.x>=-3.49 and point.x<=-1.32):
			return ACTIONS[stage]
	if inside and not "chest" in profile.claimed and point.distance_to(Vector2(-4.06,-3.49))<1.88: return "打开木箱"
	if rest_place(): return "休息 · "+rest_place()
	if point.distance_to(porch.SEAT)<1.12 and point.y>=.14 and hero.clear_line(point,porch.SEAT):return "对话 · 娘"
	var best = 1.47 if outside else 1.36
	var choice = ""
	for actor in actors:
		var distance = point.distance_to(actor.point)
		if actor.sprite.visible and actor.name and distance<=best and hero.clear_line(point,actor.point):
			best = distance
			choice = "对话 · "+actor.name
	var well = point.distance_to(Vector2(13.62,0.28))
	if well<=1.62 and well-0.68<best: return "打水"
	return choice if choice else community.nearby(point)

func interact():
	if bridge_scene or farewell or arriving or ui.mode: return
	if dialogue.speaker:
		dialogue.advance()
		ui.queue_redraw()
		return
	if world_time.preview>=0 and not nearby():
		notice("按 F9 返回当前时刻再交互")
		return
	var choice = nearby()
	if not choice:
		notice("走近人物或物件，再按 E")
		return
	hero.route.clear()
	if trails.toggle(self):return
	if community.interact(choice):return
	if choice.begins_with("休息 · "):
		ui.show_panel("rest")
		return
	if on_ridge:
		overview=false
		ridge.toggle_lookout(hero)
		return
	for key in hospitality.SHOPS:
		var store= hospitality.SHOPS[key]
		if choice=="进入"+store.name:
			sound("tap")
			switch_shop(true,key)
			return
		if choice==store.action:
			ui.show_panel("trade")
			return
	match choice:
		"查看铁砧":
			say("阿禾","砧边有几道浅印。林师傅说，头几锤得轻，手腕才稳得住。")
		"细看布料":
			say("阿禾","布边织着几朵小云，翻过来，背面也看不出线头。")
		"听食客闲谈":
			var guest= hospitality.diner(hero.here())
			if guest: converse(guest,"食客",["今早那队挑药的从北门过，走在最后的，肩上还多扛了一根扁担。"])
		"进入回春堂","进入长风驿","进入春江茶肆":
			sound("tap")
			switch_shop(true,{"进入回春堂":"Pharmacy","进入长风驿":"Inn","进入春江茶肆":"Tea"}[choice])
		"出门 · 东市","出门 · 百铺街","出门 · 西市","出门 · 南街":
			sound("tap")
			switch_shop(false)
		"上楼 · 客房","下楼 · 大堂":
			sound("tap")
			change_floor(choice=="上楼 · 客房")
		"对话 · 何玉麒":
			converse(hospitality.waiter.sprite,"何玉麒",people.indoor(self,"何玉麒",["小心，汤烫！要去落霞山？明早我给你留两个热馒头，赶路吃。"]))
		"查看书案":
			say("阿禾","上个住客在纸背画了座山。山腰那道石阶，怎么画到一半就断了？")
		"品茶 · 余茶娘":
			sound("bowl")
			converse(hospitality.tea_host,"余茶娘",people.indoor(self,"余茶娘",["这碗春茶算我请的。你慢慢喝，瞧窗外，山头的雾快散了。"]))
		"问诊 · 方药师":
			converse(shop.staff,"方药师",people.indoor(self,"方药师",["阿禾，进来歇歇。柜上那杆小秤，一粒种子也称得出来。"]))
		"翻阅药方":
			sound("paper")
			say("阿禾","纸角沾了几滴药汁，底下还能认出一行小字，写着青溪村。")
		"辨认药材":
			say("阿禾","左边是紫苏叶，右边是晒干的山楂。娘教过我。")
		"查看药炉":
			say("阿禾","盖子轻轻地响着，满屋都是苦里带甜的药香。")
		"喝粥":
			hero.heading = Vector2.RIGHT
			sound("bowl")
			say("阿禾","粥底还藏着一小撮咸菜。娘记得我爱吃这个。")
		"取篓":
			var before=profile.duplicate(true)
			if not collect("porch",["pack"],false): return
			profile.gear["背饰"] = "pack"
			profile.stage=2
			pack.hide()
			if not save_game():
				profile=before
				economy.bind(profile,world_time)
				hero.dress(profile.gear)
				pack.show()
				return
			begin_farewell()
			return
		"对话 · 娘":
			if not profile.mother_entrusted:
				converse(porch.mother,"娘",["粥还温着，先吃两口。" if not profile.stage else "药篓在门边，背上试试。"])
			else:
				var reminders=[]
				if not profile.medicine_delivered:reminders.append("药要亲手交给清河镇回春堂的方先生。")
				if not profile.thread_delivered:reminders.append("回来的时候，给娘捎一包结实的针线。")
				converse(porch.mother,"娘",reminders if reminders else ["回来了？坐下歇会儿。"])
		"打开木箱":
			if collect("chest",["jade","wood"]): say("阿禾","这身长袍还合身。木剑也在，正好带上。")
		"打水":
			sound("bowl")
			say("阿禾","井水真凉。桶底还晃着半轮月亮。")
		_:
			for actor in actors:
				if choice!="对话 · "+actor.name: continue
				var words = ""
				if actor.name=="方药师" and (world_time.air.z>.1 or world_time.air.w>.1): words="天色变了，药材收进堂里才好。"
				if actor.get("outside"):
					if actor.name=="卫执事": checked_in=true
					if actor.name=="陌生少年":
						if profile.stage>=3:
							met=true
							words="你看见的时候，雾是往哪边走的？"
				else:
					if actor.kind=="elder" and profile.stage<3:words="过桥慢些。早上雾重，木板上有露水。"
					learn(actor.kind)
					if not actor.kind in profile.claimed:
						match actor.kind:
							"elder":
								if profile.stage==3 and collect("elder",["ember","sword"]): words="这件劲装和这把旧剑，留给你练身手。"
							"granny":
								if collect("granny",["herb","herb","bottle"]): words="带几片青叶草吧，磕着碰着就抹点药膏。"
							"farmer":
								if collect("farmer",["grain","grain","grain","herb"]): words="今年的新稻和这把青叶草，捎点回去。"
							"aunt":
								if collect("aunt",["food","scroll"]): words="给你留了碗粥。你娘的采药札记也一并带走。"
				var lines=[words] if words else actor.words.duplicate()
				var greeting=people.greet(self,actor)
				if not greeting.is_empty():
					lines.append_array(greeting)
					save_game()
				converse(actor.sprite,actor.name,lines)
				break
	if choice in ACTIONS:
		profile.stage+=1
		save_game()

func _notification(what):
	if checks or preparing: return
	if what==NOTIFICATION_WM_CLOSE_REQUEST and ui: save_game()
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and ui:
		if farewell:farewell.cancel_skip()
		if bridge_scene:
			bridge_scene.skipping=false
			bridge_scene.held=0.
		press = null
		hero.route.clear()
		music.stream_paused = true
	if what==NOTIFICATION_APPLICATION_FOCUS_IN and ui:
		music.stream_paused = ui.mode!=""

func open_graphics()->bool:
	if preparing or not ui or arriving or community.busy():return false
	if dialogue.speaker or bridge_scene or farewell or not ui.mode in ["","pause"]:return false
	ui.show_panel("quality")
	return true

func set_quality(level:int,persist:=true)->bool:
	return graphics.change("preset",level,persist)

func _input(event):
	if preparing or not ui or arriving: return
	if community.busy():return
	if farewell:
		farewell.input_event(event)
		return
	if bridge_scene:
		bridge_scene.input_event(event)
		return
	if dialogue.speaker:
		if event is InputEventKey and event.pressed and not event.echo:
			if event.keycode in [KEY_E,KEY_ENTER,KEY_SPACE]: interact()
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode==KEY_N:
			mute()
			return
		if event.keycode==KEY_F:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN)
			return
		if ui.mode:
			ui.key(event.keycode)
			return
		if trails.viewing and event.keycode not in [KEY_E,KEY_ENTER,KEY_SPACE,KEY_H,KEY_F6,KEY_F7,KEY_F8,KEY_F9]:
			trails.cancel()
			if event.keycode==KEY_ESCAPE:return
		match event.keycode:
			KEY_TAB:ui.show_panel("trails")
			KEY_L:community.open_book()
			KEY_G:community.visit("garden")
			KEY_Y:community.visit("yard")
			KEY_J:community.open_book(1)
			KEY_T:
				if world_time.preview<0:
					var speeds=[1,12,60,120]
					life_speed=speeds[(speeds.find(life_speed)+1)%speeds.size()]
					notice("时光流速　×%d"%life_speed)
			KEY_F6,KEY_F7,KEY_F8,KEY_F9:
				world_time.cycle(event.keycode)
				update_view(0,true)
				update_people(0)
			KEY_B: ui.show_panel("bag")
			KEY_M: ui.show_panel("atlas")
			KEY_F5: open_graphics()
			KEY_ESCAPE,KEY_P: ui.show_panel("pause")
			KEY_Z: cycle("衣装")
			KEY_X: cycle("兵器")
			KEY_H: ui.clean = not ui.clean
			KEY_C:
				ridge.looking=false
				orbit = 0
				zoom = 1
				overview = false
			KEY_V:
				if (in_town or on_ridge) and not shop.visible:
					overview = not overview
					hero.route.clear()
			KEY_E,KEY_ENTER,KEY_SPACE: interact()
	elif event is InputEventMouse:
		if ui.mode:
			press = null
			ui.mouse(event)
			return
		if event is InputEventMouseMotion and press!=null:
			if event.position.distance_to(press)>5: drag = true
			if drag: rotate_view(-event.relative.x*sensitivity/265.0)
		if event is InputEventMouseButton:
			if event.pressed:
				if event.button_index in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT]:
					if event.button_index==MOUSE_BUTTON_LEFT and ui.click(event.position): return
					press = event.position
					drag_button = event.button_index
					drag = false
				elif event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
					ridge.looking=false
					trails.cancel()
					zoom = clampf(zoom*(1.08 if event.button_index==MOUSE_BUTTON_WHEEL_UP else 1/1.08),0.81,2.45 if run_preview else 1.52)
			elif event.button_index==drag_button and press!=null:
				if not drag and not overview and drag_button==MOUSE_BUTTON_LEFT:
					if ridge.looking or trails.viewing:
						trails.cancel()
						ridge.looking=false
						press=null
						return
					var point = pick_ground(event.position)
					if point!=null:
						trails.wander_to=-1
						hero.navigate(point)
				press = null

func life_changed():
	if not save_game():notice("存档写入失败，本次变动仅在本局生效。")

func life_advance(days:int):
	if world_time.preview>=0 or days<1:return
	world_time.restore((world_time.day+days)*1440.+420.)
	economy.sync()
	life_changed()
	if not community.in_annex():life_refresh()

func life_refresh():
	update_people(0.)
	update_view(0,true)
	ui.queue_redraw()

func life_close_garden(to_book=false):
	community.leave.call_deferred(to_book)

func life_sell_panel():
	community.open_book.call_deferred(1)

func life_selling():
	return community.book_open()

func pick_ground(pixel):
	var origin = camera.project_ray_origin(pixel)
	var direction = camera.project_ray_normal(pixel)
	if direction.y>=-.01: return null
	if shop.visible:
		var floor_hit=origin+direction*((.048-origin.y)/direction.y)
		return Vector2(floor_hit.x,floor_hit.z)
	var low = 0.0
	var high = origin.y/-direction.y+.1
	# On a switchback a ray can meet several slopes. Bracket the nearest
	# surface first, then refine it using exactly the same heights as walking.
	if (hero.position.x>12 and hero.position.x<81) or hero.position.z>55:
		# A ray crossing a high deck may hit flat land again behind it.
		var near:=maxf(0.,(origin.y-1.61)/-direction.y)
		while near<minf(high,85.):
			var at=origin+direction*near
			var y=hero.floor_at(Vector2(at.x,at.z))
			if y>=0. and at.y<=y:
				high=near
				low=maxf(0.,near-.095)
				break
			near+=.095
	elif on_ridge or hero.position.z< -49:
		var cursor = .18
		while cursor<minf(high,85.):
			var at = origin+direction*cursor
			var spot=Vector2(at.x,at.z)
			var y=ridge.surface(spot) if at.z< -70 else town.ground(spot)
			if at.y<=y:
				high=cursor
				low=maxf(0.,cursor-.18)
				break
			cursor+=.18
	for iteration in 18:
		var distance = (low+high)*.5
		var hit = origin+direction*distance
		var point = Vector2(hit.x,hit.z)
		var height = hero.floor_at(point)
		if height<0: height = ridge.surface(point) if hit.z< -70 else town.ground(point) if hit.x>=99 else 0.0
		if hit.y>height: low=distance
		else: high=distance
	var final_hit = origin+direction*high
	return Vector2(final_hit.x,final_hit.z)

extends Node3D
const Farm=preload("res://living/garden/farm.gd")
const Land=preload("res://living/garden/scenery/land.gd")
const Plots=preload("res://living/garden/scenery/plots.gd")
const Cottage=preload("res://living/garden/scenery/cottage.gd")
const Hero=preload("res://living/garden/scenery/farmer.gd")
const Hud=preload("res://living/garden/hud.gd")
const UP=Vector3.UP
var state=Farm.new()
var land=Land.new()
var patch=Plots.new()
var hero=Hero.new()
var camera=Camera3D.new()
var ui=Hud.new()
var sun=DirectionalLight3D.new()
var fill=DirectionalLight3D.new()
var sky=Environment.new()
var moving=false
var destination=Vector3.ZERO
var target=-1
var verb=""
var clock=0.
var busy=0.
# Only supplies picked in this visit are eligible. Never sell stored materials.
var direct_sale=false
var swinging=-1
var hit=false
var hover=-1
var keyboard=false
var facing=Vector3(0,0,-1)
var mouse=Vector2(-100,-100)
var notice=""
var expiry=0.
var panel=""
var curtains=0.
var destination_day=0
var silent=false
var sounds
var game
var feeding=false
var section=0
var quick=[9,0,1]
const START_ZOOM=13.48
var zoom=START_ZOOM
var pops=[]
var focus_effect=ShaderMaterial.new()
var reflected=SubViewport.new()
var mirror=Camera3D.new()
var distance_zoom=START_ZOOM
var frozen=false

func _ready():
	state.bind(game)
	quick=[state.current,0,1]
	if state.current==0:quick[1]=9
	if state.current==1:quick[2]=9
	section=state.current/9
	_display()
	add_child(land)
	land.build()
	_water_reflection()
	var hut=Cottage.new()
	land.add_child(hut)
	hut.position=land.HOUSE
	hut.build(land.paint)
	add_child(patch)
	patch.build(land,state)
	add_child(hero)
	hero.build(game.profile)
	hero.position=Vector3(-1.05,0,4.13)
	hero.rotation.y=.44
	add_child(ui)
	ui.start(self)
	weather()
	sounds=load("res://living/garden/fx.gd").new()
	add_child(sounds)
	save_now()

func _display():
	# Keep HUD and pixel art at the configured size while sampling thin crop silhouettes.
	get_viewport().msaa_3d=Viewport.MSAA_4X
	get_viewport().scaling_3d_scale=1.12
	add_child(camera)
	camera.projection=Camera3D.PROJECTION_PERSPECTIVE
	camera.fov=35.
	camera.near=.16
	camera.far=100.
	camera.current=true
	_frame()
	var env=WorldEnvironment.new()
	env.environment=sky
	sky.background_mode=Environment.BG_COLOR
	sky.background_color=Color("e1c198")
	sky.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	sky.tonemap_mode=Environment.TONE_MAPPER_LINEAR
	sky.tonemap_exposure=.92
	sky.fog_enabled=true
	sky.fog_mode=Environment.FOG_MODE_DEPTH
	sky.fog_density=.73
	sky.fog_light_energy=1.
	sky.adjustment_enabled=true
	sky.adjustment_contrast=.99
	sky.adjustment_saturation=.98
	add_child(env)
	add_child(sun)
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=48.
	sun.directional_shadow_blend_splits=true
	sun.shadow_blur=1.57
	sun.shadow_bias=.036
	sun.shadow_normal_bias=.75
	sun.rotation_degrees=Vector3(-44.,-39.,0.)
	add_child(fill)
	fill.light_color=Color(.72,.82,1.)
	fill.light_energy=.14
	fill.rotation_degrees=Vector3(-30.,120.,0.)
	var focus=ColorRect.new()
	focus.name="Lens"
	focus.mouse_filter=Control.MOUSE_FILTER_IGNORE
	focus.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	focus_effect.shader=preload("res://living/garden/luoxia/focus.gdshader")
	focus_effect.set_shader_parameter("panorama",.33)
	focus_effect.set_shader_parameter("urban",.71)
	focus.material=focus_effect
	add_child(focus)

func _water_reflection():
	# Match Qingxi's mirror pass. The ground and creek surface are on layer 2.
	reflected.size=Vector2i(640,360)
	reflected.msaa_3d=Viewport.MSAA_2X
	reflected.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	add_child(reflected)
	mirror.fov=camera.fov
	mirror.cull_mask=1
	mirror.environment=Environment.new()
	mirror.environment.background_mode=Environment.BG_COLOR
	mirror.environment.background_color=Color("95bdbe")
	mirror.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	mirror.environment.ambient_light_color=Color("ddd5c9")
	mirror.environment.ambient_light_energy=.5
	reflected.add_child(mirror)
	land.stream.set_shader_parameter("reflection",reflected.get_texture())
	_frame()

func _frame():
	var pivot=Vector3(0,.60,.92)
	var distance=distance_zoom/.6306
	var pitch=.603
	camera.position=pivot+(Vector3(sin(.127),0,cos(.127))*cos(pitch)+UP*sin(pitch))*distance
	camera.look_at(pivot)
	if mirror.is_inside_tree():
		mirror.position=Vector3(camera.position.x,-.224-camera.position.y,camera.position.z)
		mirror.look_at(Vector3(pivot.x,-.224-pivot.y,pivot.z))

func weather():
	var wet=state.rain_today
	var calendar=game.world_time
	sun.light_energy=.409 if wet else .747
	sun.light_color=Color(.862,.878,.94) if wet else Color(1.,.882,.739)
	sky.ambient_light_color=Color(.61,.74,.93) if wet else Color(.602,.705,.883)
	sky.ambient_light_energy=.615 if wet else .524
	sky.fog_light_color=Color("8fa4b3") if wet else Color("d7ccae")
	sun.shadow_opacity=.44 if wet else .84
	focus_effect.set_shader_parameter("rain",.42 if wet else 0.)
	land.weather(wet)
	var night=float(calendar.darkness)
	sun.light_energy*=1.-night*.72
	sky.ambient_light_color=sky.ambient_light_color.lerp(Color("4a6290"),night)
	sky.fog_light_color=sky.fog_light_color.lerp(Color("354b70"),night)
	land.air=Vector4(calendar.spring,calendar.summer,calendar.snow,maxf(.19*float(wet),night))
	land.earth.set_shader_parameter("climate",land.air)
	land.paint.set_shader_parameter("night",land.air.w)
	focus_effect.set_shader_parameter("night",night)
	focus_effect.set_shader_parameter("dusk",calendar.twilight)
	focus_effect.set_shader_parameter("flakes",calendar.air.w)

func _forest_step(dt):
	sky.fog_depth_begin=distance_zoom/.6306+(1.4 if state.rain_today else 4.2)
	sky.fog_depth_end=sky.fog_depth_begin+(10. if state.rain_today else 17.)
	focus_effect.set_shader_parameter("seconds",clock)
	land.update(camera,hero,dt,clock)


func set_panel(next):
	panel=next
	moving=false
	target=-1
	hover=-1
	mouse=Vector2(-100,-100)
	hero.move_anim(false)
	patch.focus_cell(-1,clock)
	if next!="":play("tap")

func play(which):
	if sounds!=null and not silent:sounds.play_fx(which)

func message(s,duration=2.1):
	notice=s
	expiry=clock+duration

func save_now():
	game.life_changed()

func at(i):
	if i==-2:return land.WELL
	if i==-3:return land.HOUSE+Vector3(0,0,1.78)
	return land.plot(i)

func projected(p):
	return camera.unproject_position(p)

func floor_hit(point,h=.188):
	var pos=camera.project_ray_origin(point)
	var dir=camera.project_ray_normal(point)
	return pos+dir*(h-pos.y)/dir.y

func badge(i):
	# The first row has sky room. Use the gap between rows for the other markers.
	var anchor=Vector3(0.,1.31 if state.ready(i) else 1.04,0.) if i<6 else Vector3(.51,.72,-.08)
	var p=projected(at(i)+anchor)
	p.y+=sin(clock*2.7+i)*2.4
	return p

func pick_at(point):
	for i in state.COUNT:
		if state.task(i) in ["water","harvest","weed"] and point.distance_squared_to(badge(i))<268.:return i
	if point.distance_to(projected(land.WELL+UP*.91))<53:return -2
	if point.distance_to(projected(land.HOUSE+Vector3(0,1.04,1.86)))<53:return -3
	var i=land.pick(floor_hit(point))
	if i<0:
		var upper=land.pick(floor_hit(point,.79))
		if upper>=0 and state.beds[upper].crop>=0:return upper
	return i

func walkable(p):
	p.y=0
	p.x=clampf(p.x,-5.88,6.03)
	p.z=clampf(p.z,-2.74,5.16)
	if p.x< -4.67 and p.z< -1.53:
		if p.z+1.53>p.x+4.67:p.z=-1.53
		else:p.x=-4.67
	return p

func nearby():
	if hero.position.distance_to(at(-2))<1.23 and facing.dot((at(-2)-hero.position).normalized())>-.12:return -2
	if hero.position.distance_to(at(-3))<1.44 and facing.z<-.2:return -3
	var trypt=hero.position+facing*.89
	var i=land.pick(trypt)
	if i>=0:return i
	var nearest=land.pick(hero.position)
	if nearest>=0:return nearest
	var best=1.48
	for k in state.COUNT:
		var d=hero.position.distance_to(at(k))
		if d<best and facing.dot((at(k)-hero.position).normalized())>-.25:
			best=d
			i=k
	return i

func aim():
	if moving:return target
	if busy>0:return swinging
	if keyboard:return nearby()
	return hover

func request(i):
	if i==-1 or busy>0 or curtains>0. or panel!="":return
	var p=at(i)
	moving=false
	target=-1
	if not feeding or i<0:
		match state.task(i):
			"wait":
				message("这格已浇过水，歇到明早再看吧")
				return
			"sow":
				var problem=state.sow_issue(i)
				if problem!="":
					message(problem)
					return
	var offset=hero.position-p
	offset.y=0.
	if offset.length()<.22:offset=Vector3.BACK
	if i==-2:offset=Vector3(.95,0,.66)
	if i==-3:offset=Vector3(0,0,1.25)
	destination=walkable(p+offset.normalized()*(1.32 if i<0 else .95))
	moving=true
	target=i
	play("step")

func change_day():
	if busy>0 or curtains>0:return
	moving=false
	target=-1
	hover=-1
	panel=""
	hero.move_anim(false)
	curtains=1.
	destination_day=state.day+1
	play("night")

func arrival():
	moving=false
	if target==-1:return
	swinging=target
	target=-1
	facing=(at(swinging)-hero.position).normalized()
	hero.rotation.y=atan2(facing.x,facing.z)
	if swinging==-3:
		change_day()
		return
	verb="feed" if feeding and swinging>=0 else state.task(swinging)
	if verb=="wait":return
	hit=false
	busy=.46
	hero.play_action("till" if verb=="weed" else ("sow" if verb=="feed" else verb))

func impact():
	hit=true
	var i=swinging
	var seed=state.beds[i].crop if i>=0 else -1
	var amount=state.harvest_count(i) if verb=="harvest" else 0
	var problem=state.act(i,verb)
	if problem!="":
		message(problem)
		return
	if i>=0:patch.refresh(i)
	var label=""
	match verb:
		"sow":label=Farm.VARIETIES[state.current][0]+"已播种浇水"
		"water":label="已浇水"
		"fill":label="水壶已满"
		"harvest":
			var crop=Farm.VARIETIES[seed][0]
			if direct_sale:
				message(game.economy.sell(crop,amount),2.)
				label="%s　+%d 文"%[crop,game.economy.price(crop)*amount]
			else:
				label=crop+"入仓 +%d"%amount
				message("已入仓，按 V 直接卖或留作材料",3.)
		"weed":label="已除虫"
		"feed":
			label="地力 +2" if state.beds[i].fertility<5 else "地力已满"
			feeding=false
	play("till" if verb=="weed" else ("sow" if verb=="feed" else verb))
	pops.append([at(i)+UP*.55,label,clock])
	save_now()

func choose(k:int):
	state.data.current=k
	quick.erase(k)
	quick.push_front(k)
	quick.resize(3)
	feeding=false
	section=k/9

func button(code):
	if code=="" or curtains>0 or (busy>0 and not (code=="sell" and hit)):return
	match code:
		"direct":
			direct_sale=not direct_sale
			message("收获即卖，只卖本次新摘的作物" if direct_sale else "收获入仓，可留作材料或按 V 卖菜",2.8)
		"close","closex":set_panel("")
		"back","ledger":
			frozen=true
			game.life_close_garden(code=="ledger")
		"shop","help":set_panel(code)
		"shop2":set_panel("shop")
		"quick0","quick1","quick2":
			state.data.current=quick[int(code.right(1))]
			section=state.current/9
			feeding=false
			play("tap")
			save_now()
		"sound":
			silent=not silent
			play("tap")
		"sleep":change_day()
		"well":
			var n=state.irrigate()
			for j in state.COUNT:patch.refresh(j)
			play("water")
			message("已浇好 %d 格田，水壶已装满"%n if n else "田里不缺水，水壶已装满")
			save_now()
		"sell":
			set_panel("")
			game.life_sell_panel()
		"feed":
			moving=false
			target=-1
			feeding=not feeding
			message("选一格已播种的地施肥" if feeding else "已收起堆肥")
		_:
			if code.begins_with("seed"):
				var k=int(code.trim_prefix("seed"))
				if k<0 or k>=Farm.VARIETIES.size():return
				choose(k)
				set_panel("")
				play("tap")
				save_now()
			elif code.begins_with("page"):
				section=clampi(int(code.trim_prefix("page")),0,5)
				play("tap")
			elif code.begins_with("buy") or code.begins_with("breed"):
				var buying=code.begins_with("buy")
				var k=int(code.trim_prefix("buy" if buying else "breed"))
				if k<0 or k>=Farm.VARIETIES.size():return
				var before=state.data.seeds[k]
				message(state.buy(k) if buying else state.breed(k))
				if before!=state.data.seeds[k]:
					choose(k)
					play("sell")
					save_now()

func _input(event):
	if frozen or game.life_selling() or not ui.is_node_ready():return
	if event is InputEventMouseMotion:
		keyboard=false
		mouse=event.position
		hover=pick_at(mouse) if panel=="" and ui.button_at(mouse)=="" else -1
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var key=event.keycode
		if key==KEY_V:
			button("sell")
			return
		if curtains>0 or busy>0:return
		if key==KEY_ESCAPE:
			if panel!="":set_panel("")
			else:button("back")
			return
		if key==KEY_B:
			set_panel("" if panel=="shop" else "shop")
			return
		if panel=="shop":
			if key in [KEY_LEFT,KEY_RIGHT]:
				section=posmod(section+(1 if key==KEY_RIGHT else -1),6)
			elif key>=KEY_1 and key<=KEY_9:
				button("seed"+str(section*9+key-KEY_1))
			return
		if panel!="":return
		match key:
			KEY_C:button("direct")
			KEY_1,KEY_2,KEY_3:
				var k=quick[key-KEY_1]
				state.data.current=k
				section=k/9
				feeding=false
				play("tap")
				save_now()
			KEY_G:button("feed")
			KEY_L:button("ledger")
			KEY_H,KEY_F1:set_panel("help")
			KEY_R:change_day()
			KEY_Q:button("well")
			KEY_E,KEY_SPACE,KEY_ENTER:
				keyboard=true
				var n=nearby()
				if n==-1:message("靠近田格按 E，也可直接点击菜地")
				else:request(n)
		return
	if event is InputEventMouseButton and event.pressed:
		if busy>0 and hit and event.button_index==MOUSE_BUTTON_LEFT and ui.button_at(event.position)=="sell":
			button("sell")
			return
		if busy>0 or curtains>0:return
		mouse=event.position
		keyboard=false
		if event.button_index==MOUSE_BUTTON_RIGHT:
			if panel!="":set_panel("")
			else:
				feeding=false
				moving=false
				target=-1
			return
		if event.button_index==MOUSE_BUTTON_LEFT:
			var click=ui.button_at(mouse)
			if click!="":button(click);return
			if panel!="":return
			hover=pick_at(mouse)
			if hover!=-1:request(hover)
			else:
				target=-1
				destination=walkable(floor_hit(mouse,0.))
				moving=true
		elif panel=="" and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			zoom=clampf(zoom+(.58 if event.button_index==MOUSE_BUTTON_WHEEL_DOWN else -.58),10.3,15.3)

func _process(delta):
	if frozen or game.life_selling():return
	if state.day!=game.world_time.day:
		state.bind(game)
		weather()
		for j in state.COUNT:patch.refresh(j)
	clock+=delta
	if clock>expiry:notice=""
	_forest_step(delta)
	var prev_size=distance_zoom
	distance_zoom=lerp(distance_zoom,zoom,1.-exp(-delta*12.))
	if absf(prev_size-distance_zoom)>.0001:_frame()
	if absf(prev_size-distance_zoom)>.001 and not keyboard and panel=="" and ui.button_at(mouse)=="":
		hover=pick_at(mouse)
	while pops.size() and clock-pops[0][2]>1.24:pops.pop_front()
	if panel!="":return
	if curtains>0:
		curtains=maxf(0.,curtains-delta*.75)
		if curtains<=.5 and state.day!=destination_day:
			var ripe=state.count_tasks("harvest")
			game.life_advance(1)
			state.bind(game)
			destination_day=state.day
			var grown=state.count_tasks("harvest")-ripe
			weather()
			for j in state.COUNT:patch.refresh(j)
			save_now()
			play("morning")
			message(("雨水浇透了整片田" if state.rain_today else "新的一天")+("，新熟了 %d 格庄稼"%grown if grown>0 else "，去看看田里的长势"),3.)
		return
	if busy>0:
		patch.focus_cell(swinging,clock)
		busy=maxf(0.,busy-delta)
		if not hit and busy<=.219:impact()
		hero.move_anim(false)
		if busy<=0 and not keyboard and ui.button_at(mouse)=="":hover=pick_at(mouse)
		return
	var axis=Vector2(float(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT))-float(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)),float(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))-float(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)))
	var d=Vector3.ZERO
	if axis.length_squared()>.01:
		moving=false
		target=-1
		keyboard=true
		d=Vector3(axis.x,0,axis.y).normalized()
		hero.position=walkable(hero.position+d*delta*4.5)
	elif moving:
		d=destination-hero.position
		d.y=0.
		if d.length()<.053:
			arrival()
			d=Vector3.ZERO
		else:
			d=d.normalized()
			hero.position+=d*minf(delta*6.9,Vector2(destination.x-hero.position.x,destination.z-hero.position.z).length())
	if not d.is_zero_approx():
		facing=d
		hero.rotation.y=lerp_angle(hero.rotation.y,atan2(d.x,d.z),1.-exp(-delta*25.))
	hero.move_anim(not d.is_zero_approx())
	hero.position.y=.168 if land.pick(hero.position)>=0 else 0.
	patch.focus_cell(aim(),clock)

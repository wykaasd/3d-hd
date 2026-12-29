extends RefCounted
## Keep the same camera (including shop, conversation and cutscene rigs).
## The kit owns its Environment and CameraAttributesPractical, never the lens pose.
const Kit=preload("res://yunxiu/kit/hd2d_light.gd")
const KEYS=["","neutral","snow","forest","coast","overcast","lantern","cavern","dry"]
const LABELS=["随时辰","中性日照","雪暮","林下","水岸","阴雨","灯市","暗室","高地"]
var kit:=Kit.new()
var env:Environment
var manual:=0
var bokeh:=true
var lamp_gain:=1.
var lamp_color:=Color("ffb66d")
var shadow_energy:=1.
var palette:={}
var inspector:=""
var exposure:=.76
var hero_feet:Array=[]
var original_camera:=false

func attach(view:Camera3D,sun:DirectionalLight3D)->Environment:
	kit.attach(view,sun)
	env=kit.env
	# Convert from the supplied HTML swatches once, never per fragment.
	for key in Kit.LOOKS:
		var row:Array=Kit.LOOKS[key]
		palette[key]=[Color(row[0]),row[1],Color(row[2]),row[3],Color(row[4]),Color(row[5]),row[6],row[7]]
	palette["grove"]=[Color("98b5ce"),.557,Color("ffe3ac"),.828,Color("87a5bc"),Color("ffc784"),.817,.75]
	palette["orchard"]=[Color("94b6dc"),.526,Color("ffe2aa"),.923,Color("9fb3c3"),Color("ffc783"),.676,.58]
	manual=clampi(OS.get_environment("QX_LOOK").to_int(),0,8)
	bokeh=OS.get_environment("QX_LENS")!="off"
	inspector=OS.get_environment("QX_MATERIALS")
	original_camera=OS.get_environment("QX_CAMERA")=="main"
	return env

func set_choice(choice:int)->void:
	if choice==9:bokeh=not bokeh
	elif choice>=0 and choice<KEYS.size():manual=choice
	kit.focus_range=Vector2.ZERO

func action(event:InputEventKey)->bool:
	if not event.ctrl_pressed:return false
	if event.keycode==KEY_F:set_choice(9)
	elif event.keycode>=KEY_0 and event.keycode<=KEY_8:set_choice(event.keycode-KEY_0)
	else:return false
	return true

func mix_row(a:Array,b:Array,t:float)->Array:
	if t<=0.:return a
	if t>=1.:return b
	return [a[0].lerp(b[0],t),lerpf(a[1],b[1],t),a[2].lerp(b[2],t),lerpf(a[3],b[3],t),
			a[4].lerp(b[4],t),a[5].lerp(b[5],t),lerpf(a[6],b[6],t),lerpf(a[7],b[7],t)]

func illuminate(game,district:float,weather)->void:
	var p:Vector3=game.hero.position
	var farm:=smoothstep(14.,28.,p.x)*(1.-smoothstep(70.,94.,p.x))
	var harbor:=smoothstep(27.,65.,p.z)*district
	var ridge:=smoothstep(67.,91.,-p.z)
	var direct:float=1.-weather.air.x
	var dusk:float=weather.twilight*direct
	var day:float=weather.daylight
	var cloud:=clampf(weather.air.x+weather.air.y*.24,0.,1.)
	var cold:=maxf(weather.snow,weather.air.w)
	var sun:DirectionalLight3D=game.sunlight
	var row:Array
	if manual:
		row=palette[KEYS[manual]]
	else:
		var morning:float=(1.-smoothstep(6.4,11.4,weather.hour))*.74+weather.twilight*.23
		row=mix_row(palette.grove,palette.forest,(1.-morning)*.42)
		row=mix_row(row,palette.neutral,district*.316)
		row=mix_row(row,palette.orchard,farm*.86)
		row=mix_row(row,palette.dry,farm*.17)
		row=mix_row(row,palette.coast,harbor*.72)
		row=mix_row(row,palette.forest,ridge*.85)
		row=mix_row(row,palette.overcast,cloud)
		row=mix_row(row,palette.snow,cold)
		row=mix_row(row,palette.lantern,maxf(weather.darkness,1.-day)*.98)
		if game.shop.visible:row=mix_row(row,palette.cavern,.61)
	env.ambient_light_color=row[0]
	env.ambient_light_energy=row[1]
	sun.light_color=row[2]
	sun.light_energy=row[3]
	env.fog_light_color=row[4]
	env.fog_density=row[7]
	lamp_color=row[5]
	lamp_gain=row[6]
	shadow_energy=row[3]
	if manual==0:
		env.ambient_light_color=env.ambient_light_color.lerp(Color("aca6d2"),dusk*.53)
		sun.light_color=sun.light_color.lerp(Color("ffa559"),dusk*.92)
		sun.light_energy+=dusk*.18
		env.fog_light_color=env.fog_light_color.lerp(Color("f5a36d"),dusk*.55)
		env.fog_density=clampf(env.fog_density+weather.air.y*.26,0.,.98)
	# Preserve the passage of time and the original east-west direction.
	var arc:=clampf((weather.hour-5.)/14.,0.,1.)
	var yaw:=lerpf(-73.,73.,arc)+107.*smoothstep(19.,24.,weather.hour)-107.*(1.-smoothstep(0.,5.,weather.hour))
	sun.rotation_degrees=Vector3(-20.-39.*sin(arc*PI)-weather.darkness*19.,yaw,0.)
	sun.shadow_opacity=1.-.23*cloud
	sun.shadow_blur=1.63+cloud*.77
	sun.light_volumetric_fog_energy=1.93
	if manual==0:
		env.glow_intensity=.489
		env.glow_hdr_threshold=1.097
		env.glow_bloom=.019
	else:
		env.glow_intensity=.32
		env.glow_hdr_threshold=1.14
		env.glow_bloom=.012
	env.tonemap_exposure=exposure
	env.background_color=Color("181220") if game.shop.visible else env.fog_light_color
	env.fog_enabled=not game.shop.visible
	game.fill_light.light_energy=0.
	game.hearth.light_color=lamp_color
	game.porch_lamp.light_color=lamp_color
	game.hearth.light_energy=(1.01+.038*sin(game.clock*3.2))*lamp_gain
	game.porch_lamp.light_energy=(.217+.015*sin(game.clock*3.8))*lamp_gain
	game.porch_lamp.visible=p.x<12. and not game.shop.visible
	game.hearth.visible=game.porch_lamp.visible
	game.sky.modulate=Color("263970").lerp(Color.WHITE,day).lerp(Color("ffd4a5"),dusk*.7)
	var cast:Vector3=-sun.global_basis.z
	var offset:=Vector2(cast.x,cast.z)*3.4/maxf(.64,-cast.y)
	game.town.pavement.set_shader_parameter("canopy_cast",Vector3(offset.x,offset.y,day*direct))
	game.town.night=weather.darkness if manual==0 else 1. if manual in [6,7] else .52 if manual==2 else 0.
	if game.overview and manual==0:
		game.town.night=maxf(game.town.night,cold*.819+weather.twilight*.214)
	game.mirror.environment.background_color=env.fog_light_color.lerp(Color("697f8d"),.18)
	game.mirror.environment.ambient_light_color=env.ambient_light_color
	game.mirror.environment.ambient_light_energy=env.ambient_light_energy

# Doors are the destination of a climb. Pull the far edge of the focal
# interval up to the text as the camera aligns with a lintel. Keep the
# foreground and distant second storeys outside it. No camera roll or snap.
const PLAQUES=[
	Vector3(164.,46.52,-190.868),Vector3(203.,47.55,-190.03),
	Vector3(118.4,31.7,-154.95),Vector3(164.,27.66,-143.29)
]
func approach(feet:Vector3)->float:
	if feet.z> -128. or feet.x<104.:return 0.
	var pull:=0.
	var axis:=kit.camera.global_basis.z
	for at:Vector3 in PLAQUES:
		var to_hero:=feet-at
		var d:=axis.dot(to_hero)+axis.y*1.35
		if d<1. or d>12.:continue
		var across:=absf(kit.camera.global_basis.x.dot(to_hero))
		var near:=1.-smoothstep(6.7,12.,d)
		var inside:float=(1.-smoothstep(5.,11.,across))*smoothstep(.32,.93,axis.z)
		pull=maxf(pull,near*inside*maxf(0.,d-1.33))
	return pull

func focus(game,delta:float,reveal:float=0.,gaze:float=0.,party:Array=[])->void:
	var level:int=game.graphics.settings.post
	var overview:bool=game.overview or gaze>.64
	kit.depth_enabled=bokeh and level>0 and inspector.is_empty()
	kit.margin=1.48 if game.inside else 2.35
	kit.transition=Vector2(3.2,6.2)
	kit.blur=.105
	var far_focus:=0.
	hero_feet.clear()
	if party:
		hero_feet.append_array(party)
	else:
		hero_feet.append(game.hero.global_position)
		if game.shop.visible:
			kit.margin=1.74
			kit.blur=.082
			if game.shop==game.pharmacy and is_instance_valid(game.pharmacy.staff):
				hero_feet.append(game.pharmacy.staff.global_position)
			elif game.shop==game.hospitality:
				for staff in game.hospitality.staff:
					if staff.room==game.hospitality.room and not staff.seated:
						hero_feet.append(staff.sprite.global_position)
		elif not game.inside and not overview:far_focus=approach(game.hero.global_position)
		if game.dialogue.speaker is Node3D:hero_feet.append(game.dialogue.speaker.global_position)
		if reveal>0.:
			var aim:Vector3=game.trails.SITES[game.trails.current].aim
			var axis:=kit.camera.global_basis.z
			# The far timbers of the unwalkable bridge are framed by the
			# dial. Extend the same lens interval to keep both in focus.
			if game.trails.SITES[game.trails.current].key=="cliff":
				aim=Vector3(210.,28.965,-174.16)
			far_focus=maxf(0.,axis.dot(game.hero.global_position-aim))*reveal
			kit.blur=lerpf(kit.blur,.066,reveal)
	kit.focus(hero_feet,1.8,overview,delta,far_focus)
	if game.overview:kit.sun.directional_shadow_max_distance=330.
	elif game.graphics.settings.shadow==1:
		kit.sun.directional_shadow_max_distance=clampf(kit.sun.directional_shadow_max_distance-19.,24.,64.)
	if gaze>.01:
		env.fog_depth_begin+=gaze*14.
		env.fog_depth_end+=gaze*54.
	env.glow_enabled=level>0
	env.ssao_enabled=level>0 and RenderingServer.get_current_rendering_method()=="forward_plus"
	if inspector=="flat":
		env.tonemap_mode=Environment.TONE_MAPPER_LINEAR
		env.tonemap_exposure=1.
		env.ambient_light_color=Color.WHITE
		env.ambient_light_energy=1.
		kit.sun.light_energy=0.
		env.ssao_enabled=false
		env.glow_enabled=false
		env.fog_enabled=false
		game.hearth.light_energy=0.
		game.porch_lamp.light_energy=0.

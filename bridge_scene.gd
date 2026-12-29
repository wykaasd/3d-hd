extends CanvasLayer

const SKY_BASE=Vector3(0,150,0)
const HOLD=.8
var game
var boy
var lines=preload("res://conversation.gd").new()
var gate=preload("res://cloud_gate.gd").new()
var peaks=TextureRect.new()
var mist=ColorRect.new()
var home: Transform3D
var home_target: Vector3
var age=0.
var held=0.
var skipping=false
var bars=0.
var boy_start: Vector2
var boy_stop: Vector2
var move_time=0.
var stage=0
var waiting=false
var read_time=0.

func _ready():
	game=get_parent()
	layer=1
	home=game.camera.transform
	home_target=game.target
	game.hero.route.clear()
	game.press=null
	game.drag=false
	game.until=0
	game.hide_at=0
	game.hero.move(0.,Vector2.ZERO,false,game.yaw)
	for actor in game.actors:
		if actor.name=="石头":
			boy=actor
			break
	boy_start=boy.point
	boy_stop=game.hero.here()+Vector2(1.55,0.)
	gate.position=SKY_BASE
	gate.visible=false
	game.add_child(gate)
	peaks.texture=preload("res://art/cloud_sect.png")
	peaks.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	peaks.mouse_filter=Control.MOUSE_FILTER_IGNORE
	peaks.visible=false
	game.sky.get_parent().add_child(peaks)
	mist.material=ShaderMaterial.new()
	mist.material.shader=preload("res://bridge_mist.gdshader")
	mist.mouse_filter=Control.MOUSE_FILTER_IGNORE
	mist.visible=false
	add_child(mist)
	mist.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	game.ui.queue_redraw()

func input_event(event):
	if not event is InputEventKey or event.echo: return
	if event.keycode==KEY_ESCAPE:
		skipping=event.pressed
		if not skipping: held=0.
	elif event.pressed and waiting and event.keycode in [KEY_E,KEY_ENTER,KEY_SPACE]:
		next_line()

func next_line():
	lines.advance()
	if lines.speaker:
		read_time=page_duration()
	else:
		waiting=false
		stage+=1
		age=0.

func page_duration():
	return maxf(1.5,.65+.19*lines.pages[lines.index].length())

func speak(sprite,title,words):
	lines.begin(game,sprite,title,[words])
	waiting=true
	read_time=page_duration()

func step(delta):
	if skipping:
		held+=delta
		if held>=HOLD:
			finish()
			return
	game.update_view(delta)
	game.update_people(0.,delta)
	if waiting:
		read_time-=delta
		if read_time<=0.: next_line()
	else:
		age+=delta
	bars=1.
	var origin=game.hero.position
	match stage:
		0:
			bars=smoothstep(0.,.68,age)
			if age>.38: game.hero.heading=Vector2.UP
			var push=smoothstep(.14,2.85,age)
			var angle=lerp_angle(game.camera_angle(),.17,push)
			var aim=home_target.lerp(origin+Vector3(-.1,1.19,0),push)
			var length=lerpf(home.origin.distance_to(home_target),7.1,push)
			var tilt=lerpf(.355,.157,push)
			var eye=aim+Vector3(sin(angle)*cos(tilt),sin(tilt),cos(angle)*cos(tilt))*length
			look(eye,aim,angle)
			if age>=3.1 and not waiting: speak(game.hero.sprite,"阿禾","咦……")
		1:
			var lift=smoothstep(0.,1.45,age)
			if age<1.45:
				look(origin+Vector3(1.09,2.3,6.91).lerp(Vector3(.38,3.45,3.45),lift),
					origin+Vector3(-.1,1.19,0).lerp(Vector3(0,4.1,-2),lift),.17)
				mist.visible=age>1.
				mist.modulate.a=smoothstep(1.,1.45,age)
				mist.material.set_shader_parameter("light_tint",game.sky.modulate)
				mist.material.set_shader_parameter("veil",1.)
			else:
				summit(age-1.45)
			if age>=9.4:
				stage=2
				age=0.
		2,3,4,5:
			gate.visible=false
			peaks.visible=false
			mist.visible=stage==2 and age<.53
			if mist.visible: mist.modulate.a=1.-smoothstep(0.,.53,age)
			var release=smoothstep(.45,2.7,age) if stage==5 else 0.
			bars=1.-smoothstep(.45,2.45,age) if stage==5 else 1.
			var angle=lerp_angle(.16,game.camera_angle(),release)
			var aim=(origin+Vector3(.74,1.25,0)).lerp(home_target,release)
			var tilt=lerpf(.345,.355,release)
			var length=lerpf(7.75,home.origin.distance_to(home_target),release)
			look(aim+Vector3(sin(angle)*cos(tilt),sin(tilt),cos(angle)*cos(tilt))*length,aim,angle)
			move_time+=delta
			var progress=minf(1.,move_time/1.65)
			var entry=Vector2(7.02,3.)
			boy.point=boy_start.lerp(entry,progress/.32) if progress<.32 else entry.lerp(boy_stop,(progress-.32)/.68)
			boy.heading=Vector2.UP if stage>=4 else Vector2.LEFT
			if progress<.32: boy.heading=boy_start.direction_to(entry)
			var floor_y=game.hero.floor_at(boy.point)
			boy.shadow.position=Vector3(boy.point.x,floor_y+.017,boy.point.y)
			boy.sprite.position=boy.shadow.position
			boy.sprite.visible=true
			boy.shadow.visible=true
			var mode=1 if progress<1. else 3 if stage in [2,4] else 0
			boy.sprite.animate(delta,boy.heading,mode)
			if stage==2 and age>=1.78 and not waiting:
				speak(boy.sprite,"石头","阿禾哥，你看什么呢？")
			if stage==3:
				game.hero.heading=Vector2.RIGHT if age<.9 else Vector2.UP
				if age>=1.15 and not waiting: speak(game.hero.sprite,"阿禾","那山上……好像有人在飞。")
			if stage==4 and age>=.65 and not waiting: speak(boy.sprite,"石头","哪儿啊，我怎么没看见？")
			if stage==5 and age>=2.7: finish()

func look(eye,aim,angle):
	game.camera.position=eye
	game.camera.look_at(aim)
	game.film.focus(game,0.,0.,0.,[game.hero.global_position,boy.sprite.global_position])
	game.hero.orient(angle)
	game.reflect_creek(aim)
	game.focus_effect.set_shader_parameter("panorama",.42*bars)

func summit(seconds):
	game.reflected.render_target_update_mode=SubViewport.UPDATE_DISABLED
	gate.visible=true
	peaks.visible=true
	mist.visible=true
	mist.modulate.a=1.
	var push=smoothstep(0.,7.95,seconds)
	var veil=1.-smoothstep(.05,2.,seconds)+smoothstep(5.87,7.91,seconds)
	var eye=SKY_BASE+Vector3(-1.9+2.55*push,2.38+.62*push,16.6-3.3*push)
	game.camera.position=eye
	game.camera.look_at(SKY_BASE+Vector3(.62-.53*push,2.16,0))
	game.film.focus(game,0.,0.,0.,[SKY_BASE])
	gate.animate(seconds,game.sky.modulate)
	peaks.size=Vector2(1280,720)*(1.045+.044*push)
	peaks.position=Vector2(640,360)-peaks.size*.5+Vector2(-12.+30.*push,-3.)
	peaks.modulate=game.sky.modulate
	game.focus_effect.set_shader_parameter("panorama",1.)
	mist.material.set_shader_parameter("age",seconds)
	mist.material.set_shader_parameter("veil",veil)
	mist.material.set_shader_parameter("light_tint",game.sky.modulate)

func draw(ui):
	var height=roundf(ui.size.y*.088*bars)
	var ink=Color("080a0e")
	ui.draw_rect(Rect2(0,0,ui.size.x,height),ink)
	ui.draw_rect(Rect2(0,ui.size.y-height,ui.size.x,height),ink)
	if waiting: lines.draw(ui,false)
	if skipping:
		ui.text_at("长按 Esc 跳过",ui.size.x-156,ui.size.y-25,17,Color("e7d6b9"))
		if held>0: ui.draw_rect(Rect2(ui.size.x-156,ui.size.y-17,110.*held/HOLD,2),ui.GOLD)

func finish():
	if move_time>0.:
		boy.return_from_rain=Vector2(7.02,3.) if boy.point.x<7.02 else boy_start
	gate.hide()
	gate.queue_free()
	peaks.hide()
	peaks.queue_free()
	mist.hide()
	game.profile.stage=3
	game.hero.heading=Vector2.RIGHT
	game.bridge_scene=null
	game.update_view(0.,true)
	game.update_people(0.)
	if not "vista" in game.profile.seen: game.profile.seen.append("vista")
	game.save_game()
	game.ui.queue_redraw()
	queue_free()

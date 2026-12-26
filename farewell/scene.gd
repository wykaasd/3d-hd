extends CanvasLayer

# One local clock drives the gestures, camera, dialogue and one-shot sounds.
# Neither the player route nor the village save location doubles as a camera rail.
const HOLD=.8
const DURATION=18.
const STAND=Vector2(-4.53,.575)
const SHOULDER=Vector2(-3.45,.54)
const LANDING=Vector2(-3.34,.97)
const LINES=[
	[1.12,2.83,"娘","等会儿。"],
	[3.52,5.19,"娘","还勒不勒？"],
	[5.42,6.86,"阿禾","不勒了。"],
	[7.14,9.63,"娘","药交给回春堂的方先生。"],
	[9.63,11.04,"娘","别搁门口。"],
	[11.91,13.60,"娘","回来捎包针线。"],
	[13.71,15.03,"阿禾","记着呢。"]
]
const SOUNDS=[
	[.64,"cloth",-4.],[1.85,"cloth",0.],[3.83,"thread",0.],[5.34,"cloth",-2.],
	[7.63,"tuck",0.],[9.11,"cloth",-4.],[11.37,"step",0.],[11.49,"coins",0.],
	[15.78,"hen",0.],[16.48,"thread",-7.]
]
var game
var porch
var hero
var insert
var lines=preload("res://conversation.gd").new()
var active_line=-1
var age=0.
var bars=0.
var held=0.
var skipping=false
var start:Vector2
var home:Transform3D
var home_target:Vector3
var shoulder_y:float
var fast_until=0.

func _ready():
	game=get_parent()
	porch=game.porch
	hero=game.hero
	layer=9
	home=game.camera.transform
	home_target=game.target
	start=hero.here()
	shoulder_y=hero.sprite.position.y
	hero.route.clear()
	hero.move(0.,Vector2.ZERO,false,game.yaw)
	game.press=null
	game.drag=false
	game.until=0.
	game.hide_at=0.
	game.ui.prompt=Rect2()
	insert=preload("res://farewell/strap_closeup.gd").new()
	add_child(insert)
	insert.mouse_filter=Control.MOUSE_FILTER_IGNORE
	insert.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	insert.hide()
	game.ui.queue_redraw()

func input_event(event):
	if not event is InputEventKey or event.echo:return
	if event.keycode==KEY_ESCAPE:
		skipping=event.pressed
		if not skipping:held=0.
	elif event.pressed and event.keycode in [KEY_E,KEY_ENTER,KEY_SPACE] and active_line>=0:
		# Advance to the next cue without cutting out the intervening action.
		fast_until=LINES[active_line+1][0] if active_line+1<LINES.size() else 15.1

func cancel_skip():
	skipping=false
	held=0.

func step(delta):
	if skipping:
		held+=delta
		if held>=HOLD:
			finish()
			return
	var prev=age
	age=minf(age+delta*6.,fast_until) if fast_until>age else age+delta
	if age>=DURATION:
		finish()
		return
	for cue in SOUNDS:
		if prev<cue[0] and age>=cue[0]:porch.play(cue[1],cue[2])
	bars=smoothstep(.34,1.13,age)*(1.-smoothstep(16.56,17.53,age))
	game.ui.self_modulate.a=1. if bars>0. else hud_opacity()
	actors()
	game.update_view(delta)
	game.update_people(delta)
	camera_rig()
	hero.orient(lerp_angle(.04,game.yaw,smoothstep(15.18,17.94,age)))
	insert.visible=age>=2.93 and age<=7.08
	if insert.visible:
		insert.modulate.a=smoothstep(2.93,3.04,age)*(1.-smoothstep(6.96,7.08,age))
		insert.seek(clampf(age-3.,0.,4.))
	var index=LINES.find_custom(func(row):return row[0]<=age and row[1]>age)
	if index!=active_line:
		active_line=index
		if index<0:
			lines.speaker=null
		else:
			var row=LINES[index]
			lines.begin(game,porch.mother if row[2]=="娘" else hero.sprite,row[2],[row[3]])

func actors():
	var rise=smoothstep(.31,1.37,age)
	var sit=smoothstep(14.86,16.24,age)
	var mother_at=porch.SEAT.lerp(STAND,smoothstep(.92,1.86,age)*(1.-sit))
	var frame=16+int(age*4.)%8
	if age<.31:frame=int(game.clock*3.5)%8
	elif age<1.37:frame=8+roundi(rise*7.)
	elif age<7.03:frame=24+roundi(smoothstep(1.51,3.77,age)*7.)
	elif age<8.83:frame=32+roundi(smoothstep(7.04,8.63,age)*7.)
	elif age<10.2:frame=40+roundi(smoothstep(8.83,10.16,age)*7.)
	elif age>16.24:frame=int(game.clock*3.5)%8
	elif age>14.86:frame=15-roundi(sit*7.)
	porch.mother.texture=porch.LINEN if age>=8.84 else porch.BLUE
	porch.pose(frame,mother_at)
	var turn=smoothstep(.45,1.32,age)
	var drop=smoothstep(10.97,11.77,age)
	var feet=start.lerp(SHOULDER,turn).lerp(LANDING,drop)
	var walking=feet.distance_to(hero.here())>.00025
	hero.warp(feet)
	if age<1.18:hero.heading=Vector2.LEFT if start.x>SHOULDER.x else Vector2.RIGHT
	elif age<11.14:hero.heading=Vector2.RIGHT
	elif age<11.91:hero.heading=Vector2.DOWN
	elif age<15.21:hero.heading=Vector2(-1,.65)
	else:hero.heading=Vector2.DOWN
	hero._set_action("walk" if walking else "idle")
	var nod=sin(PI*smoothstep(13.73,14.33,age))
	hero.sprite.position.y=shoulder_y-.041*nod+.04*sin(PI*smoothstep(5.3,5.94,age))
	hero.sprite.rotation.z=.043*nod

func camera_rig():
	# update_view has already solved the live exploration camera, including
	# the saved orbit and zoom. Blend towards that exact pose at the landing.
	var cam=game.camera
	var approach=smoothstep(.03,2.28,age)
	var after=smoothstep(6.6,11.62,age)
	var hold=smoothstep(11.52,15.7,age)
	var release=smoothstep(15.24,17.91,age)
	var aim=Vector3(-4.,1.37,.51).lerp(Vector3(-3.89,1.39,.71),after)
	aim.x-=.16*hold
	var bearing=lerpf(-.15,.095,after)-.14*hold
	var elevation=.148+.045*after
	var distance=5.22+.51*after+.46*hold
	# Orbit around the actors, never through them when the player faces west.
	var base=home_target if release<=0. else game.target
	var offset=(home.origin if release<=0. else cam.position)-base
	var weight=approach*(1.-release)
	var center=base.lerp(aim,weight)
	bearing=lerp_angle(atan2(offset.x,offset.z),bearing,weight)
	elevation=lerpf(asin(offset.normalized().y),elevation,weight)
	distance=lerpf(offset.length(),distance,weight)
	cam.position=center+Vector3(sin(bearing)*cos(elevation),sin(elevation),cos(bearing)*cos(elevation))*distance
	cam.look_at(center)
	var pos=cam.position
	game.mirror.position=Vector3(pos.x,-.82-pos.y,pos.z)
	game.mirror.look_at(Vector3(center.x,-.82-center.y,center.z))
	game.focus_effect.set_shader_parameter("dialogue",.6*bars)

func hud_opacity():
	return 1.-smoothstep(0.,.34,age)+smoothstep(17.53,17.99,age)

func draw(ui):
	var height=roundf(ui.size.y*.088*bars)
	ui.draw_rect(Rect2(0,0,ui.size.x,height),Color("080a0e"))
	ui.draw_rect(Rect2(0,ui.size.y-height,ui.size.x,height),Color("080a0e"))
	if lines.speaker:
		var anchor=null
		if insert.visible:
			anchor=Vector2(345 if lines.title=="娘" else 913,232)
		lines.draw(ui,false,anchor,height+15.)
	if skipping:
		ui.text_at("长按 Esc 跳过",ui.size.x-156,ui.size.y-25,17,Color("e7d6b9"))
		ui.draw_rect(Rect2(ui.size.x-156,ui.size.y-17,110.*held/HOLD,2),ui.GOLD)

func finish():
	porch.stop_cues()
	porch.cluck_at=14.
	insert.hide()
	hero.warp(LANDING)
	hero.heading=Vector2.DOWN
	hero.sprite.rotation.z=0.
	hero.sprite.position.y=shoulder_y
	hero.route.clear()
	hero.move(0.,Vector2.ZERO,false,game.camera_angle())
	game.farewell=null
	game.ui.self_modulate.a=1.
	game.profile.mother_entrusted=true
	porch.rest_pose()
	game.update_view(0.,true)
	game.update_people(0.)
	game.save_game()
	game.ui.queue_redraw()
	queue_free()

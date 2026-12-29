extends CanvasLayer

# One local clock drives the gestures, camera, dialogue and one-shot sounds.
# Neither the player route nor the village save location doubles as a camera rail.
const HOLD=.8
const DURATION=18.
const STAND=Vector2(-4.21,.544)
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
var lines=preload("res://conversation.gd").new()
var active_line=-1
var age=0.
var bars=0.
var held=0.
var skipping=false
var start:Vector2
var home:Transform3D
var home_target:Vector3
var fast_until=0.

func _ready():
	game=get_parent()
	porch=game.porch
	hero=game.hero
	layer=9
	home=game.camera.transform
	home_target=game.target
	start=hero.here()
	hero.route.clear()
	hero.move(0.,Vector2.ZERO,false,game.yaw)
	game.press=null
	game.drag=false
	game.until=0.
	game.hide_at=0.
	game.ui.prompt=Rect2()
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
	if age>=1.49 and age<=14.52:
		var nod=sin(PI*smoothstep(13.73,14.33,age))
		var shrug=sin(PI*smoothstep(5.3,5.94,age))
		var glance=smoothstep(3.6,4.73,age)-smoothstep(6.25,7.42,age)
		var shoulder_turn=smoothstep(1.49,2.25,age)-smoothstep(10.52,11.14,age)
		hero.sprite.pose(.04+.075*nod-.06*shrug-.06*shoulder_turn-.09*glance,0.,0.,nod)
	game.update_people(delta)
	camera_rig()
	hero.orient(lerp_angle(.04,game.yaw,smoothstep(15.18,17.94,age)))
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
	var approach=smoothstep(.92,1.86,age)-smoothstep(14.2,15.37,age)
	var reach=smoothstep(1.29,2.21,age)-smoothstep(8.82,10.16,age)
	var tuck=smoothstep(6.31,8.29,age)-smoothstep(8.62,9.51,age)
	porch.pose(porch.SEAT.lerp(STAND,approach),rise-sit,reach,tuck,age>=porch.TUCK,age,approach)
	porch.place_fold()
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

func camera_rig():
	# update_view has already solved the live exploration camera, including
	# the saved orbit and zoom. Blend towards that exact pose at the landing.
	var cam=game.camera
	var approach=smoothstep(.03,2.28,age)
	var after=smoothstep(2.28,11.62,age)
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
	game.film.focus(game,0.,0.,0.,[game.hero.global_position,game.porch.mother.global_position])
	game.reflect_creek(center)
	game.focus_effect.set_shader_parameter("dialogue",.6*bars)

func hud_opacity():
	return 1.-smoothstep(0.,.34,age)+smoothstep(17.53,17.99,age)

func draw(ui):
	var height=roundf(ui.size.y*.088*bars)
	ui.draw_rect(Rect2(0,0,ui.size.x,height),Color("080a0e"))
	ui.draw_rect(Rect2(0,ui.size.y-height,ui.size.x,height),Color("080a0e"))
	if lines.speaker:
		lines.draw(ui,false,null,height+15.)
	if skipping:
		ui.text_at("长按 Esc 跳过",ui.size.x-156,ui.size.y-25,17,Color("e7d6b9"))
		ui.draw_rect(Rect2(ui.size.x-156,ui.size.y-17,110.*held/HOLD,2),ui.GOLD)

func finish():
	porch.stop_cues()
	porch.cluck_at=14.
	hero.warp(LANDING)
	hero.heading=Vector2.DOWN
	hero.route.clear()
	hero.move(0.,Vector2.ZERO,false,game.camera_angle())
	game.farewell=null
	game.ui.self_modulate.a=1.
	game.profile.mother_entrusted=true
	porch.rest_pose()
	porch.place_fold()
	game.update_view(0.,true)
	game.update_people(0.)
	game.save_game()
	game.ui.queue_redraw()
	queue_free()

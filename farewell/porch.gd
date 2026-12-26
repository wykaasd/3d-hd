extends Node3D

# The seat is left of the walkable doorway. The centre of the steps stays free.
const SEAT=Vector2(-4.91,.47)
const FOOT=.36
const BASE_LEVEL=-8.
const TUCK=8.38
const Props=preload("res://people/hand_props.gd")
var game
var mother=preload("res://people/figure.gd").new()
var blue:MeshInstance3D
var linen:MeshInstance3D
var needle:MeshInstance3D
var thread:MeshInstance3D
var shadow:MeshInstance3D
var stream=AudioStreamPlayer.new()
var cues={}
var voices=[]
var hush=0.
var cluck_at=8.

func _sewing_corner():
	var props=Props.new()
	for i in [-1,1]:
		for j in [-1,1]:
			props.rod(Vector3(i*.188,-.014,j*.157),Vector3(i*.136,.291,j*.118),.031,"6e3729",.038)
		props.rod(Vector3(-.166,.108,.143*i),Vector3(.166,.108,.143*i),.019,"965131")
	props.block(Vector3(0,.255,0),Vector3(.386,.066,.314),"6a372b")
	for plank in [-1,0,1]:
		props.block(Vector3(0,.302,plank*.125),Vector3(.482,.046,.122),"b36338" if plank else "c8794a")
	var base=Vector3(-.55,.003,.11)
	props.rod(base,base+Vector3.UP*.17,.167,"a85f37",.225)
	for i in 5:
		props.rod(base+Vector3.UP*(.021+i*.036),base+Vector3.UP*(.036+i*.036),.184+i*.012,"df9b55")
	for i in 5:
		var pos=base+Vector3(.115*sin(i*TAU/5.),.113,.115*cos(i*TAU/5.))
		var lift=Vector3(.035*sin(i),.127+.035*cos(i),.043*cos(i))
		props.rod(pos,pos+lift,.029,"e3bb7c")
		props.rod(pos+lift*.18,pos+lift*.87,.041,["3c7271","c7463a","e6b262","28568b","dfddd3"][i])
	props.mount(self,"SewingCorner").position=Vector3(SEAT.x,FOOT,SEAT.y)

func _cloth(label:String,dye:String,trim:String) -> MeshInstance3D:
	var cloth=Props.new()
	for i in 3:
		cloth.block(Vector3(-.039,-.076+.01*i,.011*i),Vector3(.162,.16,.015),dye,Vector3(0,0,.032*i))
	cloth.block(Vector3(-.039,-.114,.031),Vector3(.161,.014,.005),trim)
	for i in 7:
		cloth.block(Vector3(-.096+.019*i,-.094,.031),Vector3(.01,.004,.004),"f5d79a")
	return cloth.mount(mother,label)

func _ready():
	game=get_parent()
	_sewing_corner()
	mother.name="Mother"
	add_child(mother)
	mother.setup("mother","娘",1.60)
	blue=_cloth("BlueFold","3069ad","93bfde")
	linen=_cloth("Linen","dcb881","984835")
	var pin=Props.new()
	pin.rod(Vector3(.034,.029,0),Vector3(-.065,-.049,.025),.005,"f7ede3",.001)
	needle=pin.mount(mother,"Needle")
	var strand=Props.new()
	strand.rod(Vector3.ZERO,Vector3.UP,.0024,"e1b77a")
	thread=strand.mount(mother,"Thread")
	shadow=game.hero.shadow_mesh.duplicate()
	add_child(shadow)
	rest_pose()
	for id in ["step","cloth","thread","coins","tuck","hen"]:
		cues[id]=load("res://farewell/sound/"+id+".wav")
	for i in 4:
		var player=AudioStreamPlayer.new()
		add_child(player)
		voices.append(player)
	var water=load("res://farewell/sound/stream.wav").duplicate()
	water.loop_mode=AudioStreamWAV.LOOP_FORWARD
	water.loop_end=roundi(water.get_length()*water.mix_rate)
	stream.stream=water
	stream.volume_db=-70.
	add_child(stream)

func _process(_delta):
	place_fold()

func place_fold():
	var given=game.farewell.age>=TUCK if game.farewell else game.profile.mother_entrusted
	game.hero.sprite.set_fold(given and game.profile.gear["背饰"]=="pack")

# Body and hand poses are evaluated at the story clock, including on fast
# advance. The lower legs counter-rotate so both soles stay on the porch.
func pose(foot: Vector2, rise: float, reach: float, tuck: float, given: bool, t: float, approach:=0.):
	var seated=1.-rise
	var knee=1.43*seated
	var lower=.302*(1.-cos(knee))+.007*sin(knee)
	var breath=sin(t*2.62)
	var stitch=.5+.5*sin(t*4.4)
	var stretch=sin(t*5.25)*reach
	var turning=clampf((t-10.65)/1.4,0.,1.)
	var stride=sin(TAU*approach)*rise
	var swing=sin(PI*approach)*rise
	mother.position=Vector3(foot.x,FOOT-lower,foot.y)
	mother.rotation.y=lerpf(.77,1.56-.38*turning,rise)
	shadow.position=Vector3(foot.x,FOOT+.008,foot.y)
	mother.bend("chest",.047+.11*seated+.14*reach+.014*breath+.22*sin(PI*rise))
	mother.bend("head",.18*seated+.045*breath-.13*rise+.12*tuck,-.31*rise+.13*tuck,-.034*stretch)
	for sign_x in [-1.,1.]:
		var side=".L" if sign_x>0 else ".R"
		var step_up=.48*swing*maxf(0.,sign_x*cos(TAU*approach))
		mother.bend("thigh"+side,-knee-.28*sign_x*stride-.52*step_up)
		mother.bend("shin"+side,knee+step_up)
		mother.bend("foot"+side,.24*sign_x*stride-.42*step_up)
		var draw=stitch*seated if sign_x>0 else 0.
		var lift=reach*(1.-tuck*.41) if sign_x>0 else reach
		var top=lerpf(-.12-.19*seated,-1.52-.08*tuck+.061*stretch,lift)
		var elbow=lerpf(-.72-.24*seated-.54*draw,-.44+.08*tuck,lift)
		mother.bend("upper_arm"+side,top,0.,-sign_x*(.27+.18*seated-.08*draw+.055*lift))
		mother.bend("forearm"+side,elbow,-sign_x*(.28+.12*draw+.09*tuck),-.056*sign_x)
	blue.visible=not given
	linen.visible=given and seated>.48
	needle.visible=seated>.48
	thread.visible=needle.visible
	var cloth=linen if given else blue
	if cloth.visible:
		# The visible side of the pack sits against Ahe's right shoulder.
		cloth.position=Props.grip(mother,".R")+Vector3(.068*seated,.0,.018*reach)
		cloth.rotation=Vector3(-.15+.48*tuck,-.47*reach,.09*breath)
	if needle.visible:
		needle.position=Props.grip(mother,".L")
		needle.rotation.z=-.39*stitch
		var end=cloth.position+Vector3(-.014,-.024,.02)
		var start=needle.position+Vector3(.031,.023,.008)
		thread.position=start
		thread.basis=Basis(Quaternion(Vector3.UP,start.direction_to(end)))
		thread.scale.y=start.distance_to(end)

func rest_pose():
	pose(SEAT,0.,0.,0.,game.profile.mother_entrusted,game.clock)

func play(id: String,level=0.):
	if game.muted or game.checks:return
	for player in voices:
		if not player.playing:
			player.stream=cues[id]
			player.pitch_scale=1.+.07*sin(game.clock*3.) if id=="cloth" else 1.
			player.volume_db=level
			player.play()
			break

func stop_cues():
	for player in voices:player.stop()

func tick(delta: float):
	var point=game.hero.here()
	var near_home=point.x<14. and not game.shop.visible and not game.on_ridge
	visible=near_home
	if near_home and not game.farewell:rest_pose()
	if game.checks:return
	if game.ui.mode or game.dialogue.speaker:
		stream.stream_paused=stream.playing
		return
	if stream.stream_paused:stream.stream_paused=false
	var level=0.
	if near_home:
		level=1.-smoothstep(5.,12.,point.distance_to(Vector2(.83,-1.68)))
		if not game.farewell and point.x<0 and not game.inside and not game.bridge_scene:
			cluck_at-=delta
			if cluck_at<=0.:
				play("hen",-6.)
				cluck_at=17.
	if level>0. and not stream.playing:stream.play()
	if level==0. and stream.playing:stream.stop()
	stream.volume_db=linear_to_db(maxf(.0002,level))
	# Keep the porch unscored from breakfast to the first steps into the yard.
	var quiet=game.farewell!=null or (near_home and point.x<-.4 and game.profile.stage<=1)
	hush=move_toward(hush,1. if quiet else 0.,delta/(.38 if quiet else 2.3))
	game.music.volume_db=BASE_LEVEL+linear_to_db(maxf(.0001,1.-hush))

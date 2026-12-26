extends Node3D

# The seat is left of the walkable doorway. The centre of the steps stays free.
const SEAT=Vector2(-4.91,.47)
const FOOT=.36
const SCALE=.023
const BASE_LEVEL=-8.
var game
var mother:Sprite3D
var fold:Sprite3D
const BLUE=preload("res://farewell/art/mother.png")
const LINEN=preload("res://farewell/art/mother_linen.png")
var shadow:MeshInstance3D
var stream=AudioStreamPlayer.new()
var cues={}
var voices=[]
var hush=0.
var cluck_at=8.

func prop(path: String,foot: Vector3,pixel: float,offset: float,parent:Node=self) -> Sprite3D:
	var sprite=Sprite3D.new()
	sprite.texture=load("res://farewell/art/"+path+".png")
	sprite.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
	sprite.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
	sprite.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	sprite.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sprite.pixel_size=pixel
	sprite.position=foot+Vector3.UP*pixel*offset
	parent.add_child(sprite)
	return sprite

func _ready():
	game=get_parent()
	var seat=Vector3(SEAT.x,FOOT,SEAT.y)
	prop("stool",seat+Vector3(-.14,-.004,-.11),SCALE,11.)
	prop("sewing_basket",seat+Vector3(-.46,.008,.12),.017,14.)
	mother=prop("mother",seat,SCALE,34.)
	mother.hframes=8
	mother.vframes=6
	fold=prop("blue_fold",Vector3.ZERO,.013,0.,game.hero)
	fold.hide()
	shadow=game.hero.shadow_mesh.duplicate()
	shadow.scale=Vector3(.66,.59,.66)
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

# Offsets in the original 156 x 128 hero atlas. The fold follows the basket
# rim through all eight walk/run frames without changing the wardrobe sheets.
const RIM_HEIGHT=[65,65,64,64,66,62,65,69,66,62,65,69,64,58,62,69,64,58,62,69]
const BACK_HEIGHT=[60,60,59,59,60,59,60,62,60,58,61,62,59,55,58,63,59,55,59,63]
const RIM_X=[
	[18,17,18,18,17,18,17,18,17,15,16,16,12,14,13,13,12,11,11,11],
	[19,19,19,19,18,16,17,19,18,16,17,19,10,10,11,11,11,13,10,11],
	[17,17,17,17,17,12,13,16,17,13,16,18,10,6,7,10,10,8,10,12]
]

func _process(_delta):
	place_fold()

func place_fold():
	var hero=game.hero
	var facing=hero.facing
	var given=game.farewell.age>=8.38 if game.farewell else game.profile.mother_entrusted
	fold.visible=given and facing!=0 and game.profile.gear["背饰"]=="pack" and hero.sprite.visible
	if not fold.visible:return
	var column=hero.sprite.frame+int({"idle":0,"walk":4,"run":12}[hero.current_action])
	var side=mini(facing,8-facing)
	var dx=5 if side==4 else RIM_X[side-1][column]*(-1 if facing<4 else 1)
	var height=BACK_HEIGHT[column] if side==4 else RIM_HEIGHT[column]
	var offset=Vector3(dx,height-55.,4.)*hero.PIXEL_SIZE
	fold.global_position=hero.sprite.global_position+game.camera.global_basis*offset
	fold.flip_h=facing>4

func pose(frame: int,foot: Vector2):
	mother.frame=frame
	mother.position=Vector3(foot.x,FOOT+34.*SCALE,foot.y)
	shadow.position=Vector3(foot.x,FOOT+.008,foot.y)

func rest_pose():
	mother.texture=LINEN if game.profile.mother_entrusted else BLUE
	pose(int(game.clock*3.5)%8,SEAT)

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
	if not game.farewell:rest_pose()
	if game.checks:return
	if game.ui.mode or game.dialogue.speaker:
		stream.stream_paused=stream.playing
		return
	if stream.stream_paused:stream.stream_paused=false
	var level=0.
	if near_home:
		level=1.-smoothstep(5.,12.,point.distance_to(Vector2(.83,-1.68)))
		if game.farewell:
			var t=game.farewell.age
			level*=1.-.37*smoothstep(2.8,3.3,t)*(1.-smoothstep(6.5,7.1,t))
		elif point.x<0 and not game.inside and not game.bridge_scene:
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

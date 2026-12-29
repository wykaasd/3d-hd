extends Node3D
## Main keeps its original measure in metres. Facing, gear and gait choose
## pixels from flat sheets. No Skeleton3D, skinned mesh or 3D impostor LOD.
const Ink := preload("res://people/ink/sheets.gd")
const Stride := preload("res://people/stride.gd")
const FINISH := preload("res://people/ink/pixel.gdshader")
const IDLE := 0
const WALK := 1
const WORK := 2
const TALK := 3
const RUN := 4
const SIT := 5
static var roster: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://people/roster.json"))

var height := 1.7
var figure := Sprite3D.new()
var ink := ShaderMaterial.new()
var code := ""
var number := 0
var carrying := false
var packed := false
var folded := false
var footfall := false
var costume := ""
var weapon := ""
var facing := 0
var _given := false
var _mode := IDLE
var _phase := 0.
var _age := 0.
var _training_role := ""
var _lean := 0.
var _reach := 0.
var _sit := 0.
var _nodding := 0.
var _night := -1.
var _angle := INF
var _force := true
var _camera: Camera3D

func setup(kind: String, person: String, stature: float) -> void:
	code = roster[person].code if roster.has(person) else kind
	number = int(Ink.cast[person])
	height = stature
	if code.begins_with("tm_"):
		_training_role = code.get_slice("_",1)
	_age = 0. if code=="hero" else fposmod(person.hash()*.013,TAU)
	figure.name="Ink"
	figure.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
	figure.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
	figure.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	figure.offset.y=50. # 106 px sole, cell centre at 56 px
	figure.pixel_size=height/Ink.height(number)
	figure.extra_cull_margin=.32
	ink.shader=FINISH
	if code=="hero":
		var line:=ShaderMaterial.new()
		line.shader=preload("res://people/ink/behind.gdshader")
		line.render_priority=4
		ink.next_pass=line
	figure.material_override=ink
	if code not in ["hero","mother","rider"]:
		figure.visibility_range_end=47.
	add_child(figure)
	process_priority=3
	animate(0.,Vector2.DOWN,IDLE)

func dress(gear: Dictionary) -> void:
	costume=gear.get("衣装","")
	weapon=gear.get("兵器","")
	packed=gear.get("背饰","")=="pack"
	ink.set_shader_parameter("outfit",2. if costume=="ember" else 1. if costume=="jade" else 0.)
	ink.set_shader_parameter("weapon",2. if weapon=="sword" else 1. if weapon=="wood" else 0.)
	_force=true
	set_fold(_given)
	_update_card()

func set_fold(shown: bool) -> void:
	_given=shown
	var now:=shown and packed
	if folded!=now:
		folded=now
		ink.set_shader_parameter("keepsake",folded)

# Story and tool gestures use body-relative anchors instead of skeleton poses.
func pose(lean: float, reach: float, seated: float=0., nod: float=0.) -> void:
	_lean=lean
	_reach=reach
	_sit=seated
	_nodding=nod
	_force=true

func grip(side: String) -> Vector3:
	var sign_x := 1. if side==".L" else -1.
	var level := .455+.22*_reach-.18*_sit+.016*sin(_age*4.)
	return Vector3(sign_x*(.142-.043*_reach),level,.135+.19*_reach)*height

func animate(delta: float, heading: Vector2, mode: int, travel := -1.) -> void:
	footfall=false
	if heading.length_squared()>.00001:
		rotation.y=atan2(heading.x,heading.y)
	if mode!=_mode:
		_mode=mode
		_force=true
	_age+=delta
	if mode==WALK or mode==RUN:
		var stride := Stride.RUN_CYCLE if mode==RUN else Stride.WALK_CYCLE
		var distance := travel if travel>=0. else delta*(1.72 if code!="hero" else 5.35 if mode==RUN else 3.2)
		var next := _phase+distance/stride
		footfall=distance>0. and floori(next*2.)!=floori(_phase*2.)
		_phase=fposmod(next,1.)
	if code!="mother":
		_lean=.07 if mode==WORK else 0.
		_reach=.32 if mode==WORK else 0.
		_sit=float(mode==SIT)
		_nodding=0.
	_update_card()

func _process(_delta: float) -> void:
	if not is_visible_in_tree():return
	# Camera may be rotated after the movement step (portrait, cutscene, map).
	# Keep the plane vertical while turning its normal towards the lens.
	var lens := get_viewport().get_camera_3d()
	if not lens:return
	if code!="hero" and global_position.distance_squared_to(lens.global_position)>48.*48.:return
	if lens!=_camera or _angle!=global_rotation.y-lens.global_rotation.y or _force:
		_update_card()
	var dark:float=lens.get_meta("ink_night",0.)
	if dark!=_night:
		ink.set_shader_parameter("moon",dark)
		_night=dark

func _update_card() -> void:
	if not is_inside_tree() or not number:return
	_camera=get_viewport().get_camera_3d()
	var yaw:=_camera.global_rotation.y if _camera else 0.
	var angle:=global_rotation.y-yaw
	if _force or angle!=_angle:
		_angle=angle
		figure.rotation.y=-angle
		facing=posmod(roundi(angle*4./PI),8)
		ink.set_shader_parameter("direction",facing)
		ink.set_shader_parameter("sun_side",cos(yaw))
	_force=false
	var mirror := false
	var walk := _mode==WALK or _mode==RUN
	if code=="hero":
		var clip:=floori(_age*4.)%4
		if walk:clip=(12 if _mode==RUN else 4)+floori(_phase*8.)%8
		_frame(Ink.PACK if packed else Ink.HERO,20,8,facing*20+clip)
	else:
		var away:=facing>=3 and facing<=5
		mirror=facing>=5
		if walk:
			_frame(Ink.walking(number,away),8,1,floori(_phase*8.)%8)
		elif _mode in [TALK,WORK] and not away:
			_frame(Ink.gesture(number),8,1,floori(_age*6.)%8)
		else:
			_frame(Ink.REAR if away else Ink.STANDING,20,10,number-1)
	if figure.flip_h!=mirror:
		figure.flip_h=mirror
		ink.set_shader_parameter("mirror",-1. if mirror else 1.)
	var breath:=0. if walk or code=="hero" else floorf(sin(_age*2.35)+.25)/Ink.height(number)
	figure.scale.y=1.+breath-.21*_sit-.045*_nodding-.025*absf(_lean)
	ink.set_shader_parameter("lean",_lean*sin(angle))
	if ink.next_pass:ink.next_pass.set_shader_parameter("lean",_lean*sin(angle))

func _frame(tex:Texture2D,columns:int,rows:int,index:int) -> void:
	if figure.texture!=tex:
		figure.frame=0
		figure.texture=tex
		figure.hframes=columns
		figure.vframes=rows
		ink.set_shader_parameter("sheet",tex)
		if ink.next_pass:ink.next_pass.set_shader_parameter("sheet",tex)
	if figure.frame!=index:figure.frame=index

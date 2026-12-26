extends Node3D

# The root always denotes the feet. Attachments, dialogue and navigation use
# world coordinates. Only the imported skeleton is scaled to the actor's height.
const Stride := preload("res://people/stride.gd")
const FINISH := preload("res://tangmen/finish.gd")
const DEFAULT_GEAR := {"衣装":"","背饰":"","兵器":""}
const IDLE := 0
const WALK := 1
const WORK := 2
const TALK := 3
const RUN := 4
const SIT := 5
static var roster: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://people/roster.json"))
static var pigments := {}

var height := 1.7
var figure: Node3D
var rig: Skeleton3D
var parts := {}
var joints := {}
var fold: MeshInstance3D
var carrying := false
var code := ""
var _given := false
var _phase := 0.
var footfall := false
var _age := 0.
var _stride := 0.
var _run := 0.
var _first := true
var _outfit := []
var _pace := 1.
var _training_role := ""

func setup(kind: String, person: String, stature: float) -> void:
	code = roster[person].code if roster.has(person) else kind
	if code.begins_with("tm_"):
		_training_role = code.get_slice("_",1)
	height = stature
	var scene := load("res://models/people/"+code+".glb") as PackedScene
	figure = scene.instantiate()
	add_child(figure)
	figure.scale = Vector3.ONE * (height/1.8)
	rig = figure.find_children("*","Skeleton3D",true,false)[0]
	for i in rig.get_bone_count():
		var axes := rig.get_bone_global_rest(i).basis.get_rotation_quaternion()
		var local := rig.get_bone_rest(i).basis.get_rotation_quaternion()
		joints[rig.get_bone_name(i)] = [i,local*axes.inverse(),axes]
	FINISH.apply(figure,pigments)
	for piece in figure.find_children("*","MeshInstance3D",true,false):
		parts[str(piece.name)] = piece
		piece.extra_cull_margin = .28
		if code not in ["hero","mother","rider"]:
			piece.visibility_range_end = 45.
			piece.visibility_range_end_margin = 2.
	if code == "hero":
		fold = parts.Fold
		dress(DEFAULT_GEAR)
	else:
		_age = fposmod(person.hash()*.013,TAU)
		_pace = 1.03 + .12*sin(_age) + (.17 if height<1.4 else 0.)
	animate(0.,Vector2.DOWN,IDLE)
	_first = true

func dress(gear: Dictionary) -> void:
	var clothes: String = gear.get("衣装","")
	if clothes not in ["jade","ember"]: clothes = "linen"
	var look := [clothes,gear.get("兵器",""),gear.get("背饰","")]
	if _outfit == look: return
	_outfit = look
	for key in ["linen","jade","ember"]:
		parts[key].visible = key == clothes
	parts.Wood.visible = look[1] == "wood"
	parts.Sword.visible = look[1] == "sword"
	parts.Pack.visible = look[2] == "pack"
	set_fold(_given)

func set_fold(shown: bool) -> void:
	_given = shown
	fold.visible = shown and parts.Pack.visible

# Bone roll differs on either side of the glTF skeleton. Express every action
# about character axes, then return the rotation into the joint's local frame.
func bend(bone: String, pitch: float, yaw := 0., roll := 0.) -> void:
	var joint: Array = joints[bone]
	var rotation_delta := Quaternion.from_euler(Vector3(pitch,yaw,roll))
	rig.set_bone_pose_rotation(joint[0],joint[1]*rotation_delta*joint[2])

func animate(delta: float, heading: Vector2, mode: int, travel := -1.) -> void:
	footfall=false
	var snap := _first or delta<=0.
	_first = false
	if heading.length_squared() > .00001:
		var angle := atan2(heading.x,heading.y)
		rotation.y = angle if snap else rotate_toward(rotation.y,angle,delta*13.)
	_age += delta
	if not _training_role.is_empty():
		_training()
		return
	var motion := float(mode==WALK or mode==RUN)
	_stride = motion if snap else move_toward(_stride,motion,delta*8.5)
	_run = float(mode==RUN) if snap else move_toward(_run,float(mode==RUN),delta*6.5)
	if code=="hero" and mode in [IDLE,WALK,RUN]:
		_locomotion(delta,travel,mode)
		return
	_phase = fposmod(_phase+delta*TAU*_pace*_stride,TAU)
	var swing := sin(_phase)*_stride
	var beat := cos(_phase)*_stride
	var breath := sin(2.48*_age)
	var speaking := float(mode==TALK)
	var working := float(mode==WORK)
	var seated := float(mode==SIT)
	var lift := (.032+.025*_run)*absf(beat)
	figure.position.y = lift - (.033+.026*_run)*_stride - seated*(height*.41-.65)
	bend("pelvis",0.,.062*swing,-.027*swing)
	bend("chest",.016*breath+.19*_run+.21*working+.10*seated,-.142*swing,.023*swing)
	bend("head",.012*breath-.083*_run+.093*speaking*sin(_age*5.)+.17*working,
		.069*swing+.048*sin(_age*1.31),.021*sin(_age*1.86))
	for s in [-1.,1.]:
		var suffix := ".L" if s>0. else ".R"
		var drive: float = swing*s
		var knee := maxf(0.,-s*beat)*(.70+.67*_run)
		var hip := -drive*(.52+.32*_run)-.46*knee
		if seated:
			hip = -1.49
			knee = 1.37
		bend("thigh"+suffix,hip,0.,s*.02*_stride)
		bend("shin"+suffix,knee)
		bend("foot"+suffix,-.63*(hip+knee),s*.04)
		var reach := working*(.64+.23*sin(_age*3.8+s))
		var gesture := speaking*(.45+.14*breath) if s<0 else 0.
		var held: bool = carrying and s<0.
		var arm := drive*(.43+.29*_run)-.035-reach-gesture-.34*seated
		var elbow := -.17+.021*breath-.64*_run-gesture-.49*seated
		if held:
			arm = -.42
			elbow = -1.21
		bend("upper_arm"+suffix,arm,0.,-s*(.098+.12*working+.14*seated))
		bend("forearm"+suffix,elbow,-s*(gesture+.38*seated),0.)


# Gameplay supplies actual horizontal travel, summed over collision substeps.
# Scripted scenes without a motion sample use their own animation clock.
func _locomotion(delta: float, travel: float, mode: int) -> void:
	if travel<0.:
		travel = delta*(5.35 if mode==RUN else 3.2)*_stride
	if travel>0.:
		var cycle := Stride.RUN_CYCLE if mode==RUN else Stride.WALK_CYCLE
		var next := _phase+TAU*travel/cycle
		footfall = floori(next/PI)!=floori(_phase/PI)
		_phase = fposmod(next,TAU)
	var weight := smoothstep(0.,1.,_stride)
	var run := smoothstep(0.,1.,_run)
	var effort := run*weight
	var breath := sin(2.48*_age)
	var stride := cos(_phase+.83)
	var pump := cos(_phase+.66)
	var load_foot := cos(2.*_phase-1.13)
	var hip_height := lerpf(.687-.032*cos(2.*_phase+1.12),.694-.060*load_foot,run)
	var hip_twist := -lerpf(.072,.128,run)*stride*weight
	var hip_roll := -.032*sin(_phase+.91)*weight
	var bank := .018*cos(_phase-.78)*weight
	var lean := .016*breath+.061*weight+.187*effort
	figure.position=Vector3(bank,((hip_height-.74)*figure.scale.y-.011)*weight,0.)
	bend("pelvis",0.,hip_twist,hip_roll)
	bend("chest",lean+.025*effort*load_foot,-hip_twist+(.102+.084*run)*pump*weight,-hip_roll-bank)
	bend("head",.012*breath-lean*.71-.018*effort*load_foot,
		-(.09+.072*run)*pump*weight+.048*sin(_age*1.31)*(1.-weight),.021*sin(_age*1.86)+bank*.6)
	for side in [-1.,1.]:
		var suffix := ".L" if side>0. else ".R"
		var step := fposmod(_phase/TAU+(.5 if side<0. else 0.),1.)
		var leg := Stride.leg(step,run,hip_height)*weight
		bend("thigh"+suffix,leg.x,0.,-hip_roll-side*.035*weight)
		bend("shin"+suffix,leg.y)
		bend("foot"+suffix,leg.z,side*.04)
		# Opposite shoulder leads. The bent arm opens behind the body
		# and the forearm swings slightly inward on its return.
		var drive: float = pump*side
		var arm := -.035+weight*lerpf(.075+.43*drive,.253+.717*drive,run)
		var elbow := -.17+.021*breath+weight*lerpf(-.15+.10*drive,-1.016+.207*drive,run)
		var inward: float = (.135-.108*drive)*effort
		if carrying and side<0.:
			arm=-.42
			elbow=-1.21
			inward=0.
		bend("upper_arm"+suffix,arm,-side*inward*.52,-side*(.098+.093*weight))
		bend("forearm"+suffix,elbow,-side*inward)

# Bind the same load-bearing poses used in blender/people_weapons.py.
# The spear remains vertical. Hammer and crossbow follow their wielder.
func _training():
	var breath:=sin(_age*2.37)
	bend("head",breath*.02,.08*sin(_age*1.12))
	match _training_role:
		"guard":
			bend("upper_arm.L",-.12)
			bend("forearm.L",-1.54)
			bend("upper_arm.R",-.18,.27,.21)
			bend("forearm.R",-.86,.27)
		"smith":
			var drive:=smoothstep(.08,.82,.5-.5*cos(_age*4.1))
			bend("chest",.23*drive)
			bend("upper_arm.R",-1.16+.81*drive)
			bend("forearm.R",-1.44+.53*drive)
			bend("upper_arm.L",-.26,-.25)
			bend("forearm.L",-1.19,-.27)
		"bow":
			var aim:=smoothstep(-.55,.79,cos(_age*1.92))
			bend("chest",.013*breath)
			for side in [-1.,1.]:
				var suffix: String = ".L" if side>0. else ".R"
				bend("upper_arm"+suffix,-.69+.14*aim,-.35*side)
				bend("forearm"+suffix,-.97,-.74*side)

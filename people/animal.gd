extends Node3D

# Shared by the village path, kitchen garden and livestock pens. Roots remain
# at the soles, so the same paths and ground samples work at all animal sizes.
const FINISH := preload("res://tangmen/finish.gd")
static var pigments := {}
var figure: Node3D
var rig: Skeleton3D
var joints := {}
var code := ""
var height := 1.
var _first := true
var _stride := 0.
var _feeding := 0.
var _age := 0.
var _phase := 0.
var _pace := 1.

func setup(kind: String, stature: float) -> void:
	code = kind
	height = stature
	var scene := load("res://models/people/" + code + ".glb") as PackedScene
	figure = scene.instantiate()
	add_child(figure)
	figure.scale = Vector3.ONE * height
	rig = figure.find_children("*","Skeleton3D",true,false)[0]
	for i in rig.get_bone_count():
		var axes := rig.get_bone_global_rest(i).basis.get_rotation_quaternion()
		var local := rig.get_bone_rest(i).basis.get_rotation_quaternion()
		joints[rig.get_bone_name(i)] = [i,local*axes.inverse(),axes]
	FINISH.apply(figure,pigments)
	for piece in figure.find_children("*","MeshInstance3D",true,false):
		piece.extra_cull_margin = .4
	_age = posmod(get_instance_id(),127)*.17
	_pace = (.76 if code=="ox" else (2.48 if code=="chick" else 1.9))*(1.+.06*sin(_age))
	_phase = fposmod(_age,TAU)
	animate(0.,Vector2.DOWN,0)
	_first = true

func _bend(tag: String, pitch: float, yaw := 0., roll := 0.) -> void:
	var joint: Array = joints[tag]
	var twist := Quaternion.from_euler(Vector3(pitch,yaw,roll))
	rig.set_bone_pose_rotation(joint[0],joint[1]*twist*joint[2])

# Solve each two-link leg in the direction of travel. The offset of the
# resting knee determines which way it folds. Feet stay flat in stance.
func _step(tag: String, cycle: float, drop: float, rear := false) -> void:
	var ox := code=="ox"
	var knee := (-4.5 if rear else 2.) if ox else -4.
	var upper := Vector2(knee,27. if ox else 15.)
	var lower := Vector2(-knee,21. if ox else 13.)
	var lift := maxf(0.,cos(cycle))*_stride
	var forward := sin(cycle)*_stride*(11. if ox else 8.)
	var down := upper.y+lower.y-drop-lift*(7. if ox else 5.5)
	var c := (forward*forward+down*down-upper.length_squared()-lower.length_squared())/(2.*upper.length()*lower.length())
	var hinge := signf(knee)*acos(clampf(c,-1.,1.))
	var angle := atan2(forward,down)+atan2(lower.length()*sin(hinge),upper.length()+lower.length()*cos(hinge))
	var hip := atan2(upper.x,upper.y)-angle
	var fold := hinge-atan2(upper.x,upper.y)+atan2(lower.x,lower.y)
	_bend(tag,hip)
	_bend(tag+"_shin",fold)
	_bend(tag+"_foot",-hip-fold+.18*lift)

func animate(delta: float, heading: Vector2, mode: int) -> void:
	var snap := _first or delta<=0.
	_first = false
	if heading.length_squared()>.00001:
		var angle := atan2(heading.x,heading.y)
		rotation.y = angle if snap else rotate_toward(rotation.y,angle,delta*(4. if code=="ox" else 11.))
	_age += delta
	var moving := float(mode==1)
	var eating := float(mode==2)
	_stride = moving if snap else move_toward(_stride,moving,delta*6.)
	_feeding = eating if snap else move_toward(_feeding,eating,delta*(1.6 if code=="ox" else 3.5))
	_phase = fposmod(_phase+TAU*delta*_pace*_stride,TAU)
	var drop := _stride*(.33+1.07*absf(sin(_phase)))
	figure.position.y = -height*drop*.01
	var beat := _stride*sin(_phase)
	var look := (1.-_feeding)*.16*sin(_age*1.5)
	var breath := .017*sin(_age*3.)
	if code=="ox":
		_bend("body",breath*.53,.019*beat,.021*beat)
		_bend("neck",_feeding*(1.235+.037*cos(3.73*_age))+.037*beat,look*.44)
		_bend("head",-.58*_feeding+.024*sin(_age*4.3),look,.023*beat)
		_bend("tail",.026+.026*cos(_age*2.6),0.,.34*sin(_age*2.2)+.16*sin(_age*4.6))
	else:
		var peck := _feeding*(.73+.27*sin(10.8*_age))
		var neck := 1.35 if code=="chick" else (1.435 if code=="rooster" else 1.338)
		_bend("body",breath+.058*peck,0.,.044*beat)
		_bend("neck",neck*peck+.095*beat,look*.36)
		_bend("head",(-.64 if code=="chick" else -.36)*peck-.062*beat,look,.041*sin(_age*2.8))
		_bend("tail",.072*sin(_age*3.2)-.18*peck,.042*beat)
	for s in [-1.,1.]:
		var suffix := ".L" if s>0. else ".R"
		var cycle := _phase if s>0. else _phase+PI
		_step("fore"+suffix,cycle,drop)
		if code=="ox":
			_step("hind"+suffix,cycle+.76*PI,drop,true)
			_bend("ear"+suffix,0.,.041*sin(_age*4.),s*.24*pow(maxf(0.,sin(3.1*_age+s)),8.))
		else:
			_bend("wing"+suffix,.032*beat,0.,s*(.038+.075*absf(beat)+breath))

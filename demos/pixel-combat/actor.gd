extends Node3D

var rig: Skeleton3D
var joints := {}
var fists := {}
const LEFT := Vector3(0.24,1.17,0.33)
const RIGHT := Vector3(-0.24,1.14,0.23)
const BACK := Vector3(-0.17,0.09,-0.235)
const REST := [Vector3(0,-0.074,0), Vector3(4,-15,0), LEFT, RIGHT, BACK, 0.0]
const PULL := [Vector3(0,-0.106,-0.05),Vector3(7,4,1),Vector3(.24,1.04,.21),Vector3(-.22,1.18,.31),BACK,0.0]
const JAB := [Vector3(0,-.084,.131),Vector3(11,-41,-3),Vector3(.012,1.083,.724),Vector3(-.06,1.07,.245),BACK,0.0]
const LOAD := [Vector3(0,-.12,.017),Vector3(8,-36,-2),Vector3(.19,1.1,.39),Vector3(-.29,.93,.055),BACK,0.0]
const CROSS := [Vector3(0,-.098,.133),Vector3(13,42,4),Vector3(.10,1.02,.205),Vector3(-.01,1.04,.727),Vector3(-.175,.15,-.153),0.0]
const PIVOT := [Vector3(.048,-.10,.095),Vector3(3,16,6),Vector3(.116,1.19,.35),Vector3(-.26,1.03,.26),Vector3(-.24,.17,-.092),0.0]
const CHAMBER := [Vector3(.123,-.068,.13),Vector3(-10,52,8),Vector3(.25,1.14,.24),Vector3(-.25,1.19,.378),Vector3(-.168,.494,.178),.58]
const KICK := [Vector3(.096,-.042,.139),Vector3(-26,72,7),Vector3(.256,1.08,-.212),Vector3(-.144,1.018,.24),Vector3(.011,.995,.727),1.0]
const LAND := [Vector3(.024,-.14,.058),Vector3(11,-8,-6),LEFT,Vector3(-.28,.89,.115),BACK,0.0]
const SEAL := [Vector3(0,-.122,-.032),Vector3(9,-3,0),Vector3(.048,1.023,.308),Vector3(-.048,1.02,.306),BACK,0.0]
const LIFT := [Vector3(0,-.04,-.037),Vector3(-9,-32,0),Vector3(.134,1.18,.241),Vector3(-.43,1.15,-.348),BACK,0.0]
const HIGH := [Vector3(.01,-.058,-.022),Vector3(-8,-11,1),Vector3(.258,.824,.27),Vector3(-.28,1.425,-.335),BACK,0.0]
const CUT := [Vector3(.021,-.14,.127),Vector3(18,44,1),Vector3(.395,.85,-.123),Vector3(-.039,.902,.732),Vector3(-.17,.14,-.165),0.0]
const HOLD := [Vector3(.018,-.094,.094),Vector3(11,35,0),Vector3(.372,.833,-.142),Vector3(-.092,1.013,.629),BACK,0.0]
const TRACKS := [
	[[0,REST],[.15,PULL],[.275,JAB],[.327,JAB],[.475,LOAD],[.72,REST]],
	[[0,REST],[.205,LOAD],[.37,CROSS],[.441,CROSS],[.66,PIVOT],[.9,REST]],
	[[0,REST],[.18,PIVOT],[.39,CHAMBER],[.566,KICK],[.663,KICK],[.856,CHAMBER],[1.06,LAND],[1.35,REST]],
	[[0,REST],[.47,SEAL],[.69,SEAL],[1.16,LIFT],[1.89,HIGH],[2.33,HIGH],[2.62,CUT],[2.88,CUT],[3.32,HOLD],[3.87,SEAL],[4.24,REST]],
	[[0,REST],[.15,PULL],[.275,JAB],[.327,JAB],[.505,LOAD],[.67,CROSS],[.741,CROSS],[.876,PIVOT],[1.1,CHAMBER],[1.276,KICK],[1.373,KICK],[1.57,CHAMBER],[1.774,LAND],[2.064,REST]]
]
const HITS := [[.275],[.37],[.566],[2.635],[.275,.67,1.276]]

func _ready():
	var figure = preload("res://hero.glb").instantiate()
	add_child(figure)
	rotation.y = PI/2
	rig = figure.find_children("*","Skeleton3D",true,false)[0]
	for part in figure.find_children("*","MeshInstance3D",true,false):
		part.visible = str(part.name) in ["linen","Head"]
		part.extra_cull_margin = 1.0
	for index in rig.get_bone_count():
		joints[rig.get_bone_name(index)] = index

func rest(bone):
	return rig.get_bone_global_rest(joints[bone])

func pose(bone):
	return rig.get_bone_global_pose(joints[bone])

func orient(bone, basis):
	var current = pose(bone)
	current.basis = basis * rest(bone).basis
	rig.set_bone_global_pose(joints[bone],current)

func limb(base, middle, end, goal, pole, follow):
	var start = pose(base).origin
	var upper = rest(middle).origin - rest(base).origin
	var lower = rest(end).origin - rest(middle).origin
	var axis = (goal-start).normalized()
	var reach = clampf(goal.distance_to(start),.055,upper.length()+lower.length()-.0002)
	var along = (upper.length_squared()-lower.length_squared()+reach*reach)/(2*reach)
	var offset = sqrt(maxf(0.0,upper.length_squared()-along*along))
	var hinge = axis*along + pole.slide(axis).normalized()*offset
	var first = Basis(Quaternion(upper.normalized(),hinge.normalized()))
	var second = Basis(Quaternion(lower.normalized(),(axis*reach-hinge).normalized()))
	orient(base,first)
	orient(middle,second)
	orient(end,second if follow == null else follow)
	return pose(end).origin

func sample_action(move, tick, clock):
	var track = TRACKS[move]
	var frame = 1
	while frame < track.size()-1 and tick > track[frame][0]:
		frame += 1
	var before = track[frame-1]
	var after = track[frame]
	var blend = smoothstep(before[0],after[0],tick)
	var state = []
	for index in REST.size():
		state.append(lerp(before[1][index],after[1][index],blend))
	var breath = .012*sin(clock*3.4)
	var leap = 0.0
	var direction = 1.0
	if move == 3:
		var retreat = smoothstep(.125,.63,tick)-smoothstep(3.56,4.145,tick)
		direction = 1.0 if tick<2.2 else -1.0
		leap = sin(PI*retreat)
		state[4] += Vector3(-.02,.218,.085*direction)*leap
		state[1].x += direction*leap*9
		state[0].y -= .045*leap
		state[2] += Vector3(.085,-.117,.056)*leap
		state[3] += Vector3(-.101,-.095,-.125)*leap
	var turn = state[1]*PI/180
	var pelvis = rest("pelvis")
	pelvis.origin += state[0]+Vector3.UP*breath
	pelvis.basis = Basis(Vector3.UP,turn.y*.53+state[5]*.6)*pelvis.basis
	rig.set_bone_global_pose(joints.pelvis,pelvis)
	orient("chest",Basis.from_euler(turn))
	var gaze = -0.33*smoothstep(.82,1.8,tick)*(1-smoothstep(2.27,2.6,tick)) if move == 3 else 0.0
	orient("neck",Basis.from_euler(Vector3(.06+gaze,turn.y*.22,turn.z*.24)))
	limb("thigh.L","shin.L","foot.L",Vector3(.167,.09+leap*.061,.222+leap*.102*direction),Vector3(.285,0,1),Basis(Vector3.UP,.15+state[5]*1.45))
	limb("thigh.R","shin.R","foot.R",state[4],Vector3(-.48-state[5]*.46,.92*state[5],1),Basis.from_euler(Vector3(-state[5]*.38,-.49+state[5]*.51,-state[5]*1.22)))
	for side in [1,-1]:
		var suffix = ".L" if side==1 else ".R"
		var target = state[2 if side==1 else 3]+Vector3.UP*breath
		var pole = Vector3(.59*side,-1,-.36)
		fists[suffix] = limb("upper_arm"+suffix,"forearm"+suffix,"hand"+suffix,target,pole,null)

const CYCLE_LENGTH = 1.56
const SUPPORT = .32
var toe_pitch = {".L":0.0,".R":0.0}

func foot_path(progress):
	if progress<SUPPORT:
		return Vector3(.09,.20-progress*CYCLE_LENGTH,0)
	var swing = (progress-SUPPORT)/(1.0-SUPPORT)
	var sweep = smoothstep(.185,.865,swing)
	var forward = lerpf(-.372,.259,sweep)
	forward += .073*(1-smoothstep(0,.19,swing))-.059*smoothstep(.86,1,swing)
	var height = .09+.227*sin(PI*swing)*(.94+.32*cos(PI*swing))
	var pitch = .84*sin(PI*swing)*(1-smoothstep(.31,.81,swing))-.12*sin(PI*smoothstep(.71,1,swing))
	return Vector3(height,forward,pitch)

func walk(phase,weight,clock):
	var cycle = phase/TAU
	var swing = cos(phase+.14)
	var pace = weight*swing
	var hop = .5-.5*cos(2*phase-1.54)
	var pelvis = rest("pelvis")
	pelvis.origin += Vector3(.021*weight*cos(phase-.76),lerpf(-.038+.009*sin(clock*3),-.098+.068*hop,weight),0)
	pelvis.basis = Basis(Vector3.UP,-pace*.16)*pelvis.basis
	rig.set_bone_global_pose(joints.pelvis,pelvis)
	orient("chest",Basis.from_euler(Vector3(.02+.25*weight,.25*pace,-.035*pace)))
	orient("neck",Basis.from_euler(Vector3(.02+.037*weight,.038*pace,0)))
	for side in [1,-1]:
		var suffix = ".L" if side==1 else ".R"
		var progress = fposmod(cycle+(.5 if side<0 else 0.0),1.0)
		var path = foot_path(progress)
		var heel = Vector3(side*(.124-weight*.036),lerpf(.09,path.x,weight),lerpf(side*.064,path.y,weight))
		toe_pitch[suffix] = path.z*weight
		limb("thigh"+suffix,"shin"+suffix,"foot"+suffix,heel,Vector3(side*.14,0,1),Basis.from_euler(Vector3(path.z*weight,side*.09,0)))
		var pump = -side*cos(phase+.16)
		var rest_hand = Vector3(side*.259,.744,.057-side*.024)
		var shoulder = pose("upper_arm"+suffix).origin
		var swing_angle = -.47+.63*pump
		var forearm_angle = .97+.32*pump+.065*side*sin(phase)
		var elbow = shoulder+Vector3(side*.044,-.207*cos(swing_angle),.207*sin(swing_angle))
		var wrist = elbow+Vector3(-side*.011,-.19*cos(forearm_angle),.19*sin(forearm_angle))
		var pole = Vector3(side*.25,-.52,-1.0)
		limb("upper_arm"+suffix,"forearm"+suffix,"hand"+suffix,rest_hand.lerp(wrist,weight),pole,null)

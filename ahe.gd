extends Node3D

var rig
var parts={}
var joints={}
var phase=0.0
var age=0.0
var stride=0.0
var sprint=0.0
var braking=0.0
var greeting=0.0
var idle=0.
var shader=ShaderMaterial.new()
var outfit=[]
var wind=0.
var cold=0.

func _ready():
	var character=preload("res://models/ahe.glb").instantiate()
	add_child(character)
	rig=character.find_children("*","Skeleton3D",true,false)[0]
	for index in rig.get_bone_count():
		joints[rig.get_bone_name(index)]=index
	shader.shader=preload("res://ahe.gdshader")
	for mesh in character.find_children("*","MeshInstance3D",true,false):
		parts[str(mesh.name)]=mesh
		mesh.material_override=shader
	equip({"衣装":"","背饰":"","兵器":""})
	animate(0.,"idle",0.,true)

func equip(gear):
	var next=[gear["衣装"] if gear["衣装"] else "linen",gear["兵器"],gear["背饰"]]
	if next==outfit: return
	outfit=next
	for part in parts: parts[part].visible=part=="body" or part=="eyes" or part in outfit

func bend(tag,pitch,yaw=0.,roll=0.):
	var index=joints[tag]
	var rest=rig.get_bone_rest(index).basis
	var parent=rig.get_bone_parent(index)
	var axes=rig.get_bone_global_rest(parent).basis if parent>=0 else Basis.IDENTITY
	var turn=Basis.from_euler(Vector3(pitch,yaw,roll))
	rig.set_bone_pose_rotation(index,(axes.inverse()*turn*axes*rest).get_rotation_quaternion())

func animate(delta,action,angle,snap=false):
	age+=delta
	var moving=action!="idle"
	idle=0. if moving else idle+delta
	if not moving and sprint>.68 and stride>.93: braking=1.
	stride=move_toward(stride,float(moving),delta*7.4)
	sprint=move_toward(sprint,float(action=="run"),delta*6.)
	braking=move_toward(braking,0.,delta*3.45)
	greeting=move_toward(greeting,0.,delta*1.36)
	phase=fposmod(phase+delta*TAU*lerpf(1.78,2.42,sprint)*stride,TAU)
	var turn=wrapf(angle-rotation.y,-PI,PI)
	rotation.y=angle if snap else rotate_toward(rotation.y,angle,delta*17.)
	var lead=0. if snap else clampf(turn,-.36,.36)
	var breath=sin(age*2.66)
	var oscillation=sin(phase)*stride
	var bounce=abs(cos(phase))*stride
	var bow=sin(greeting*PI)
	var shiver=cold*sin(age*34.)*.013*(1.-stride)
	var rain=wind*.17*(1.-stride)
	var glance=sin(age*2.1)*smoothstep(4.,6.,idle)*.27
	var root=joints["Root"]
	rig.set_bone_pose_position(root,Vector3(.015*oscillation,.007*breath+.046*bounce-.046*stride+.038*sprint*bounce-.042*braking,0))
	bend("Chest",.031+.014*breath+.25*sprint+.27*bow+.065*braking+rain,.145*oscillation,-.043+.024*oscillation+shiver)
	bend("Head",-.024-.131*sprint+.083*bow+.025*breath,lead+glance-.123*oscillation-.149*(1.-stride),.024)
	bend("Tail",.09+.055*sin(age*2.3)+.39*sprint+.12*oscillation,-lead+.119*sin(age*2.),.1*oscillation)
	bend("Ribbon",-.08+.13*sin(age*3.7)+.14*wind+.1*sprint,.39*sin(age*3.26)+.28*oscillation,-lead)
	bend("Sash",.16*oscillation+.14*sprint,.16*sin(age*2.2),.127*sin(age*2.8))
	for side in [-1,1]:
		var tag="Right" if side>0 else "Left"
		var drive=side*oscillation
		var fold=maxf(0.,-side*cos(phase))*stride
		var lift=fold*(.81+.99*sprint)
		var hip=-drive*(.53+.39*sprint)-.35*lift+.063*side*(1.-stride)
		bend("Thigh"+tag,hip,side*.105,side*.059)
		bend("Shin"+tag,lift+.085)
		bend("Foot"+tag,-.5*(hip+lift)-.042,side*.11)
		bend("Hem"+tag,hip*.59-.14*sprint,.093*drive,.026*side)
		bend("Arm"+tag,drive*(.39+.49*sprint)+.125-.26*bow,.24*side*bow,side*(.066+.093*sprint))
		bend("Wrist"+tag,-.32-.88*sprint-.23*fold-.85*bow,-side*.26*bow,-side*.72*bow)
	var blink=fposmod(age+1.37,4.26)<.102
	parts.eyes.visible=not blink
	parts.blink.visible=blink

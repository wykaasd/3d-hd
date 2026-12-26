extends Node3D

# All positions are local to the terrace centre.
const COMPLEX := preload("res://models/tang_school.glb")
const OCCLUDERS := [
	"AncestralHall", "AncestralRoof", "Kitchen", "KitchenRoof", "Infirmary",
	"InfirmaryRoof", "EastWall", "WestWall", "MountainGate", "RegisterFrame",
	"RegisterBoard", "PracticeBag", "BagSupport", "StaffRack", "CornerStores"
]
var parts := {}

func _sign(ridge, part: String, words: String, at: Vector3, size: float, tint: Color) -> void:
	var obj: Node = parts[part]
	ridge.sign_at(obj,words,at,size,tint)
	var label := obj.get_child(-1) as Label3D
	label.double_sided=false

func build(ridge):
	name="TangSchool"
	var plot: Dictionary=ridge.data.school
	position=Vector3(plot.center[0],plot.height,plot.center[1])
	var assembly := COMPLEX.instantiate()
	add_child(assembly)
	for obj in assembly.find_children("*","MeshInstance3D",true,false):
		var id := String(obj.name)
		parts[id]=obj
		obj.mesh.surface_set_material(0,ridge.paint)
		if id in OCCLUDERS:
			var bounds: AABB=(obj.global_transform*obj.get_aabb()).grow(.2)
			if id=="MountainGate":
				bounds.size.y+=1.3
			ridge.scenery.append([obj,bounds])
	var gold:=Color("ffdc83")
	_sign(ridge,"MountainGate","唐 门",Vector3(0,2.99,1.24),.0094,gold)
	_sign(ridge,"AncestralHall","过桥先数人，进门再点货",Vector3(0,3.046,1.988),.0052,gold)
	_sign(ridge,"Kitchen","伙 房",Vector3(0,2.596,2.054),.00545,gold)
	_sign(ridge,"Infirmary","养 伤 廊",Vector3(0,2.596,2.054),.00485,gold)
	_sign(ridge,"RegisterBoard","出 山 牌",Vector3(0,.321,.103),.0036,gold)
	var center := Vector2(position.x,position.z)
	for block in [[-4.14,0,.63],[-4.49,0,.52],[1.1,3.2,.46],[-1.1,3.2,.46],
			[-6.84,-4.97,.44],[-6.12,-5.11,.46],[6.95,-4.97,.42],[6.57,-4.37,.49],
			[5.94,4.97,.44],[6.78,4.97,.48]]:
		ridge.terrain.reserve(center+Vector2(block[0],block[1]),block[2],true)
	for x in [-5.,-4.5,-4.,-3.5,-3.,2.5,3.,3.5,4.,4.5]:
		ridge.terrain.reserve(center+Vector2(x,6.43),.58,true)
	# Close the narrow pocket between the register and the wall.
	ridge.terrain.reserve(center+Vector2(5.,7.),.31,true)
	for s in [-1.,1.]:
		var point:=center+Vector2(3.39*s,9.31)
		ridge.prop("StoneLamp",point)
		ridge.terrain.reserve(point,.46,true)
		ridge.lamp(position+Vector3(3.39*s,1.18,9.31))
		ridge.lamp(position+Vector3(s*2.59,2.82,-5.63),7.1)
		ridge.lamp(position+Vector3(s*1.74,2.61,8.93))

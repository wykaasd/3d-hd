extends Node3D

# Keep the original shader-driven formation for long views of the estate.
# Close to the camera the same anchors carry the full Tangmen skeletons.
const Figure=preload("res://people/figure.gd")
const UNITS=["执枪弟子","锻造弟子","机弩弟子"]
const ORDINALS=["","·二","·三","·四","·五","·六","·七","·八"]
var _counts: Array[int] = [0,0,0]
var pairs: Array=[]
const GARBS:=["Guard","Smith","Student"]

func build(ridge,parts):
	name="Disciples"
	for side in [-1.,1.]:
		place(ridge,parts,0,164.+side*2.61,-147.67,-.26*side)
		place(ridge,parts,0,164.+side*5.72,-183.4,-.18*side)
		place(ridge,parts,0,164.+side*5.27,-170.31,-.23*side)
		for j in 3:
			place(ridge,parts,2,164.+side*(9.45+2.18*j),-155.95,0.)
	for x in [114.75,123.8]:
		place(ridge,parts,1,x,-153.53,0.)
		ridge.terrain.reserve(Vector2(x-.46,-152.92),.56,true)
	for z in [-144.2,-148.5]:
		place(ridge,parts,2,122.,z,-PI*.5)
	place(ridge,parts,0,198.9,-188.66,.16)
	place(ridge,parts,0,207.05,-188.66,-.16)
	assert(_counts==[8,2,8])

func place(ridge,parts,kind:int,x:float,z:float,yaw:float):
	var p:=Vector2(x,z)
	var visual:=MeshInstance3D.new()
	visual.mesh=parts[GARBS[kind]].mesh
	var paint:=ShaderMaterial.new()
	paint.shader=preload("res://tangmen/disciples.gdshader")
	paint.set_shader_parameter("role",kind)
	paint.set_shader_parameter("phase",fposmod(x*.86+z,TAU))
	visual.material_override=paint
	visual.position=Vector3(x,ridge.surface(p)+.027,z)
	visual.rotation.y=yaw
	if kind==2:visual.scale=Vector3.ONE*(.91+.065*sin(x-z))
	visual.visibility_range_end=198.
	var anchor:=Node3D.new()
	anchor.transform=visual.transform
	visual.transform=Transform3D.IDENTITY
	add_child(anchor)
	anchor.add_child(visual)
	var member:=Figure.new()
	anchor.add_child(member)
	var person:String=UNITS[kind]+ORDINALS[_counts[kind]]
	_counts[kind]+=1
	anchor.name=person
	var row:Dictionary=Figure.roster[person]
	member.setup(row.code,person,row.height)
	member._age=fposmod(x*.86+z,TAU)
	member.hide()
	pairs.append([anchor,visual,member])
	ridge.terrain.reserve(p,.41,true)

func _process(delta:float):
	if not is_visible_in_tree():return
	var camera:=get_viewport().get_camera_3d()
	if not camera:return
	var eye:=camera.global_position
	for pair in pairs:
		var member:Figure=pair[2]
		var threshold:=33. if member.visible else 30.
		var near:bool=pair[0].global_position.distance_squared_to(eye)<threshold*threshold
		if member.visible!=near:
			member.visible=near
			pair[1].visible=not near
		if near:member.animate(delta,Vector2.DOWN,Figure.IDLE)

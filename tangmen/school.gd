extends Node3D

# The original mountain gate is local to the forecourt. The other
# buildings sit at their surveyed positions in ridge space.
var panorama := false
const FRONT := ["MountainGate","EastWall","WestWall","EastBelfry","WestBelfry","EastStandard","WestStandard"]
const OCCLUDERS := [
	"Kitchen", "KitchenRoof", "Infirmary",
	"InfirmaryRoof", "RegisterFrame",
	"RegisterBoard", "PracticeBag", "BagSupport", "StaffRack", "CornerStores"
]
var parts := {}
var behind_gate := false
var outside_eye := false
var screen_cut := 0.
var fireboxes:Array[OmniLight3D]=[]

func foundry(ridge)->void:
	if not OS.get_environment("QX_MATERIALS").is_empty():return
	var ember:=BoxMesh.new()
	ember.size=Vector3(.031,.057,.031)
	var paint:=ShaderMaterial.new()
	paint.shader=preload("res://yunxiu/sparks.gdshader")
	ember.material=paint
	var rng:=RandomNumberGenerator.new()
	rng.seed=7318
	for side in [-1.,1.]:
		var center:=Vector3(118.4+side*3.75,28.63,-155.29)
		var light:=OmniLight3D.new()
		light.position=center+Vector3(0.,.51,.44)
		light.light_color=Color("ff792a")
		light.omni_range=4.38
		light.omni_attenuation=.81
		light.visible=false
		fireboxes.append(light)
		ridge.add_child(light)
		var sparks:=MultiMesh.new()
		sparks.mesh=ember
		sparks.transform_format=MultiMesh.TRANSFORM_3D
		sparks.use_custom_data=true
		sparks.instance_count=23
		for i in sparks.instance_count:
			sparks.set_instance_custom_data(i,Color(rng.randf(),rng.randf(),rng.randf(),rng.randf()))
			sparks.set_instance_transform(i,Transform3D(Basis.IDENTITY,Vector3(rng.randf_range(-.64,.64),0.,rng.randf_range(-.139,.178))))
		var node:=MultiMeshInstance3D.new()
		node.name="FoundrySparks"
		node.position=center
		node.multimesh=sparks
		node.custom_aabb=AABB(Vector3(-1.16,-.32,-.48),Vector3(2.32,3.07,1.71))
		node.visibility_range_end=43.
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		ridge.add_child(node)

func firelight(feet:Vector3,wide:bool,time:float)->void:
	for light in fireboxes:
		var weight:=1.-smoothstep(11.,23.,feet.distance_to(light.position))
		light.visible=not wide and weight>.001
		var t:=time+light.position.x*2.74
		light.light_energy=weight*(1.694+.123*sin(13.2*t)+.19*cos(9.1*t))

# Preserve orbit and wheel zoom. When looking up the processional axis,
# draw back gradually so the crest and the hero share the frame.
func frame(camera:Camera3D,feet:Vector3,eye:Vector3) -> Vector3:
	if not camera or not eye.is_equal_approx(camera.global_position):return eye
	var back:=camera.global_basis.z
	var along:=Vector3(back.x,0.,back.z).normalized()
	var p:=feet-global_position
	var across:=1.-smoothstep(6.,15.,absf(p.x))
	var gate:=across*smoothstep(2.,10.,p.z)*(1.-smoothstep(13.,20.,p.z))
	var court:=across*smoothstep(-16.,-3.,p.z)*(1.-smoothstep(1.,9.,p.z))
	var peak:=across*smoothstep(6.,15.,-p.z)
	var tower:float=(1.-smoothstep(6.,14.,absf(feet.x-203.)))*smoothstep(175.,182.,-feet.z)
	var forge:float=(1.-smoothstep(7.,17.,absf(feet.x-121.)))*smoothstep(139.,146.,-feet.z)
	var front:float=smoothstep(.45,.92,along.z)
	var weight:=front*minf(1.,gate+court+peak+tower+forge)
	if weight<=0.:return eye
	var distance:=((eye-feet).dot(along)+1.55)/maxf(.1,back.dot(along))
	if distance<8.:return eye
	var aim:=eye-back*distance
	var inner:=1.-smoothstep(7.4,14.,Vector2(p.x,p.z).length())
	var zoom:=clampf(lerpf(22.25,14.3,inner)/distance,.68,1.55)
	var grand:=minf(1.,peak+tower)
	var pitch:=lerpf(asin(clampf(back.y,-1.,1.)),.283+.047*forge+.053*court,weight)
	var radius:=lerpf(distance,(22.17+grand*3.22+court*1.85+forge*1.144+peak*3.412*(1.-smoothstep(16.,25.,-p.z)))/zoom,weight)
	aim.y=lerpf(aim.y,feet.y+radius*(.122+.031*grand-.017*forge),weight)
	# Reproduce the main-branch boom for fixed-view comparisons only.
	if camera.has_meta("qx_original_rig"):
		pitch=lerpf(asin(clampf(back.y,-1.,1.)),.12+.18*forge+.09*court,weight)
		radius=lerpf(distance,(23.+grand*20.+court*3.+forge*3.+peak*5.5*(1.-smoothstep(16.,25.,-p.z)))/zoom,weight)
		aim.y=lerpf(eye.y-back.y*distance,feet.y+radius*(.172+.054*grand-.024*forge),weight)
	var next:=aim+(Vector3.UP*sin(pitch)+along*cos(pitch))*radius
	camera.global_position=next
	camera.look_at(aim)
	return next

func overlook(camera:Camera3D) -> Vector3:
	var back:=camera.global_basis.z
	var along:=Vector3(back.x,0.,back.z).normalized()
	var aim:=Vector3(162.,36.,-173.)
	var dist:=camera.position.distance_to(Vector3(165.,21.,-139.))
	var radius:=dist*134./(246.+absf(2.*along.x*along.z)*33.)
	camera.position=aim+(Vector3.UP*sin(.57)+along*cos(.57))*radius
	camera.look_at(aim)
	return camera.position

# Cross the front wall once as a unit, the way a roof lifts on entering
# a house. Different entry/exit thresholds prevent chatter in the doorway.
func threshold(eye:Vector3, feet:Vector3, wide:bool, delta:float) -> float:
	var p:=feet-global_position
	var view:=eye-global_position
	var reset:=wide or absf(p.x)>13. or p.z< -8. or p.z>13.
	if reset or delta==0.:
		behind_gate=not reset and p.z<8.35
	elif p.z<7.95: behind_gate=true
	elif p.z>9.05: behind_gate=false
	if reset or delta==0.:
		outside_eye=view.z>6.9
	elif view.z>7.3: outside_eye=true
	elif view.z<6.1: outside_eye=false
	var target:=float(behind_gate and outside_eye)
	screen_cut=target if delta==0. or reset else move_toward(screen_cut,target,delta/.33)
	return smoothstep(0.,1.,screen_cut)

func _sign(ridge, part: String, words: String, at: Vector3, size: float, tint: Color) -> void:
	var obj: Node = parts[part]
	ridge.sign_at(obj,words,at,size,tint)
	var label := obj.get_child(-1) as Label3D
	label.double_sided=false

func build(ridge):
	name="TangSchool"
	var plot: Dictionary=ridge.data.school
	position=Vector3(plot.center[0],plot.height,plot.center[1])
	var assembly:Node3D = ridge.arcade.placed(ridge,"tang")
	add_child(assembly)
	for obj in assembly.find_children("*","MeshInstance3D",true,false):
		var id := String(obj.name)
		if id in ["Kitchen","KitchenRoof","Infirmary","InfirmaryRoof"]:
			obj.position=Vector3(signf(obj.position.x)*12.,4.25,-8.25)
			obj.rotation.y=0.
		parts[id]=obj
		if id in ["RegisterFrame","RegisterBoard"]:
			# Aim the register into the court, clear of the eastern disciple.
			obj.position.x=4.14
			obj.rotation.y=PI+.49
			obj.scale=Vector3.ONE*.84
			obj.position.y*=.84
		if id in OCCLUDERS or id in FRONT:
			var bounds: AABB=(obj.global_transform*obj.get_aabb()).grow(.2)
			ridge.scenery.append([obj,bounds])
	var estate:Node3D = ridge.arcade.placed(ridge,"highcourt")
	ridge.add_child(estate)
	for obj in estate.find_children("*","MeshInstance3D",true,false):
		var id:=String(obj.name)
		parts[id]=obj
		if id.ends_with("Paving"):continue
		if id=="EastCourt" or id.begins_with("WingBase"):continue
		var bounds:AABB=(obj.global_transform*obj.get_aabb()).grow(.15)
		ridge.scenery.append([obj,bounds])
	var crowd=preload("res://tangmen/disciples.gd").new()
	ridge.add_child(crowd)
	crowd.build(ridge,parts)
	var gold:=Color("ffdc83")
	_sign(ridge,"MountainGate","唐 门",Vector3(0,4.36,2.21),.014,gold)
	_sign(ridge,"PalaceHall","千 机 殿",Vector3(0,5.72,5.932),.0175,gold)
	_sign(ridge,"EastTower","天 机 阁",Vector3(0,3.75,5.67),.012,gold)
	_sign(ridge,"WestForge","百 炼 坊",Vector3(0,4.10,3.20),.0107,gold)
	for side in [-1.,1.]:
		for step in [[4.93,25.2,-158.6],[4.93,31.28,-163.5],[4.93,37.4,-168.5],
				[5.88,38.,-173.6],[5.88,42.75,-179.8],[7.9,44.7,-181.]]:
			ridge.lamp(Vector3(164.+side*step[0],step[1],step[2]),5.8)
		ridge.lamp(Vector3(203.+side*3.,47.1,-190.7),7.3)
		ridge.lamp(Vector3(164.+side*4.82,46.09,-191.24),8.)
	foundry(ridge)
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
		# The gate's stone plinth now occupies the old lamp socket.
		ridge.terrain.reserve(point,.46,true)
		ridge.lamp(position+Vector3(10.2*s,3.72,9.45),5.2)
		ridge.lamp(position+Vector3(s*2.98,3.36,-5.83),7.1)
		ridge.lamp(position+Vector3(s*2.60,3.31,10.18),4.8)
		# Warm spill from the side galleries reaches faces at the edge of the ring.
		ridge.lamp(position+Vector3(s*3.75,2.82,.35),6.9)

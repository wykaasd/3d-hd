extends Node3D

const Props=preload("res://people/hand_props.gd")
const DURATION := .44
const SPOUT := Vector3(0,-.065,.425)

var _actor = preload("res://people/figure.gd").new()
var _tools := {}
var _specks: Array[MeshInstance3D] = []
var _walking := false
var _action := ""
var _age := 0.
var _shadow := MeshInstance3D.new()

func build(profile: Dictionary) -> void:
	if _actor.get_parent()!=null:return
	_actor.name="Ahe"
	add_child(_actor)
	_actor.setup("hero","阿禾",1.64)
	var gear=profile.get("gear",{"衣装":"","兵器":"","背饰":""})
	_actor.dress(gear)
	_actor.set_fold(profile.get("mother_entrusted",false) and gear["背饰"]=="pack")
	_make_shadow()
	_make_tools()
	_refresh(0.)

func _make_shadow() -> void:
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.,.48,.81,1.])
	gradient.colors = PackedColorArray([Color("24131cb5"),Color("291c206b"),Color("38271e1c"),Color("33251a00")])
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(.5,.5)
	texture.fill_to = Vector2(1.,.5)
	texture.width = 96
	texture.height = 96
	var material := StandardMaterial3D.new()
	material.albedo_texture = texture
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var quad := PlaneMesh.new()
	quad.size = Vector2(1.09,.72)
	_shadow.mesh = quad
	_shadow.material_override = material
	_shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_shadow)
	_shadow.position.y = .042

# Tool origins are the grip in the right palm. All props and particles live
# in the garden viewport so the entire scene can be hidden or freed together.
func _make_tools() -> void:
	var hoe=Props.new()
	hoe.rod(Vector3(0,0,-.14),Vector3(0,0,.806),.024,"ad6a34",.019)
	hoe.rod(Vector3(0,0,.71),Vector3(0,0,.775),.036,"485359")
	hoe.block(Vector3(0,-.105,.752),Vector3(.19,.215,.034),"55707a")
	hoe.block(Vector3(0,-.21,.752),Vector3(.19,.02,.028),"b3c9c5")
	_tools.till=hoe.mount(_actor,"Hoe")
	var can=Props.new()
	var bottom=Vector3(0,-.344,0)
	can.rod(bottom,Vector3(0,-.109,0),.15,"347271",.133)
	can.rod(bottom,Vector3(0,-.32,0),.158,"78b098")
	can.rod(Vector3(0,-.13,0),Vector3(0,-.11,0),.141,"e2aa55")
	for side in [-.112,.112]:
		can.rod(Vector3(0,-.119,side),Vector3(0,0,side),.016,"cb8e4f")
	can.rod(Vector3(0,0,-.127),Vector3(0,0,.127),.018,"e2a965")
	can.rod(Vector3(0,-.29,.1),SPOUT,.053,"397273",.021)
	can.rod(SPOUT-Vector3(0,.036,.053),SPOUT,.026,"daa257",.054)
	_tools.water=can.mount(_actor,"WateringCan")
	_tools.fill=_tools.water
	var pouch=Props.new()
	pouch.rod(Vector3(0,-.18,0),Vector3(0,-.08,0),.076,"cc7733",.096)
	pouch.rod(Vector3(0,-.08,0),Vector3.ZERO,.096,"eeae52",.027)
	pouch.rod(Vector3(0,-.036,0),Vector3(0,.036,0),.033,"a64738",.044)
	_tools.sow=pouch.mount(_actor,"Seeds")
	var sheaf=Props.new()
	for i in range(-3,4):
		sheaf.rod(Vector3(.007*i,-.126,0),Vector3(i*.027,.157,0),.011,"90aa48")
		sheaf.rod(Vector3(i*.027,.132,0),Vector3(i*.05,.262-.01*abs(i),.013*i),.031,"ecd253",.008)
	sheaf.rod(Vector3(0,-.06,0),Vector3(0,-.034,0),.046,"a24628")
	_tools.harvest=sheaf.mount(_actor,"Harvest")
	for prop in _tools.values():prop.hide()
	var bead=SphereMesh.new()
	bead.radius=.023
	bead.height=.046
	bead.radial_segments=8
	bead.rings=4
	for i in 11:
		var dot:=MeshInstance3D.new()
		dot.mesh=bead
		dot.material_override=StandardMaterial3D.new()
		dot.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		dot.hide()
		_actor.add_child(dot)
		_specks.append(dot)

func move_anim(moving: bool) -> void:
	_walking=moving

func play_action(kind: String) -> void:
	if not _tools.has(kind):return
	if _action!="":_tools[_action].hide()
	_action=kind
	_age=0.
	_refresh(0.)

func _process(delta: float) -> void:
	if _actor.get_parent()!=null:_refresh(delta)

func _refresh(dt: float) -> void:
	# garden.gd turns the parent toward the chosen plot. Local +Z is forward.
	_actor.animate(dt,Vector2.DOWN,1 if _walking and _action=="" else 0)
	if _action=="":return
	_age+=dt
	var prop:MeshInstance3D=_tools[_action]
	if _age>=DURATION:
		prop.hide()
		for dot in _specks:dot.hide()
		_action=""
		return
	var t:=_age/DURATION
	var arc:=sin(PI*t)
	var hit:=smoothstep(.18,.54,t)-smoothstep(.67,1.,t)
	var swing:=hit if _action=="till" else arc
	var lean:=.65 if _action in ["harvest","fill"] else .47
	_actor.bend("chest",lean*swing,.12*swing)
	_actor.bend("head",.19-.1*swing)
	_actor.bend("upper_arm.R",-.76-.33*(1.-swing),0.,.21)
	_actor.bend("forearm.R",-.55-.25*(1.-swing),.26,.07)
	_actor.bend("upper_arm.L",-.38+.4*swing,0.,.16*swing)
	_actor.bend("forearm.L",-.65,-.14)
	prop.position=Props.grip(_actor,".R")
	prop.visible=true
	prop.rotation=Vector3.ZERO
	match _action:
		"till":prop.rotation=Vector3(lerpf(-.55,.70,hit),.17,0.)
		"water":prop.rotation.x=.73*arc
		"fill":prop.rotation.x=-.57*arc
		"sow":prop.rotation.z=.52*arc
		"harvest":
			prop.visible=t>.43
			prop.rotation.x=.62*(1.-t)
	_spray(t,prop)

func _spray(t: float, prop: MeshInstance3D) -> void:
	var start:=prop.position
	if _action=="water":start=prop.transform*SPOUT
	var end:=Vector3(0,.045,.88)
	if _action=="fill":
		start=Vector3(0,.68,1.21)
		end=prop.transform*Vector3(0,-.11,0)
	for i in _specks.size():
		var dot:=_specks[i]
		var u:=(t-.14-i*.036)*2.43
		var scatter:=Vector3(sin(i*2.4),0,cos(i*2.2))
		var color:=Color.WHITE
		match _action:
			"water","fill":
				dot.position=start.lerp(end+scatter*.08,u)+Vector3.UP*.07*sin(PI*u)
				color=Color("b9eef2") if i%3 else Color("65b8d1")
			"sow":
				dot.position=start.lerp(end+scatter*.2,u)+Vector3.UP*.16*sin(PI*u)
				color=Color("ffcc60")
			_:
				u=(t-.43-i*.011)*2.3
				dot.position=end+scatter*.31*u+Vector3.UP*sin(PI*u)*(.13+i*.012)
				color=(Color("c68743") if i%2 else Color("82502e")) if _action=="till" else Color("c9d669")
		dot.visible=u>0. and u<1.
		if dot.visible:
			dot.scale=Vector3.ONE*(.61+i%4*.154)
			dot.material_override.albedo_color=color

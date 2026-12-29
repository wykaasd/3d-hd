extends Node3D

const CENTER=Vector2(136,-3)
const DOOR=Vector2(136,.77)
const BLOCKS=[
	Rect2(-3.55,-2.32,7.1,1.71),Rect2(-5.97,-.35,3.19,1.83),
	Rect2(-4.85,1.29,1.36,1.25),Rect2(2.96,-.95,3.,1.85),
	Rect2(3.34,1.,2.54,1.78),Rect2(-5.85,2.76,4.95,1.62),
	Rect2(.9,2.76,4.95,1.62),Rect2(-5.87,-3.7,.99,3.51),
	Rect2(4.88,-3.7,.99,3.51),Rect2(-1.,-3.71,2.,1.45)
]
var walls={}
var sight=preload("res://sight.gd").new()
var paint=room_finish("Pharmacy")
var lamps=[]
var haze=ShaderMaterial.new()
var sun_disk
var staff
var staff_shadow
var last_zoom=1.
var last_angle=0.
var entrance=DOOR

# Shared by the apothecary and the other shops. Each room keeps its own
# visibility field so a wall fading in never uses another shop's shadows.
const CONTACT={
	"Pharmacy":preload("res://shop_lighting/pharmacy.png"),
	"Inn":preload("res://shop_lighting/inn.png"),
	"Suite":preload("res://shop_lighting/suite.png"),
	"Tea":preload("res://shop_lighting/tea.png"),
	"Forge":preload("res://shop_lighting/forge.png"),
	"Silk":preload("res://shop_lighting/silk.png"),
	"Feast":preload("res://shop_lighting/feast.png")
}

static func room_geometry(apothecary:bool)->Node3D:
	var archive=preload("res://yunxiu/arcade.gd").new()
	var shell:Node3D=archive.library("chambers")
	for part:MeshInstance3D in shell.find_children("*","MeshInstance3D",true,false):
		var store:=str(part.name) in ["Room","Counter","Fixtures","Front","West","East","North","South"]
		if apothecary!=store:part.free()
	return shell

static func room_finish(room_name:String) -> ShaderMaterial:
	var surface=ShaderMaterial.new()
	surface.shader=preload("res://pharmacy.gdshader")
	surface.set_shader_parameter("clay",OS.get_environment("QX_MATERIALS")=="clay")
	surface.set_shader_parameter("flat_pass",OS.get_environment("QX_MATERIALS")=="flat")
	if DisplayServer.get_name()!="headless":
		surface.set_shader_parameter("swatches",preload("res://yunxiu/city_fabric.gd").pigments())
	surface.set_shader_parameter("contact",CONTACT[room_name])
	surface.set_shader_parameter("fibers",preload("res://shop_lighting/fibers.png"))
	surface.set_shader_parameter("forge",room_name=="Forge")
	surface.set_shader_parameter("silks",room_name=="Silk")
	return surface

static func add_lamp(parent:Node3D,spot:Vector3,lights:Array):
	var lamp=OmniLight3D.new()
	lamp.position=spot
	lamp.omni_range=4.91 if lights.size()<4 else 4.45
	lamp.omni_attenuation=1.19
	lamp.light_specular=.52
	lamp.shadow_enabled=false
	parent.add_child(lamp)
	lights.append(lamp)

static func lamp_haze(parent:Node3D,drift:ShaderMaterial,sources:Array):
	# Billboard only the veil around existing lanterns. One draw per wall, so
	# glows fade with their parent and are depth-tested against nearby props.
	var batch=MultiMeshInstance3D.new()
	var quads=MultiMesh.new()
	quads.transform_format=MultiMesh.TRANSFORM_3D
	quads.mesh=QuadMesh.new()
	quads.mesh.size=Vector2.ONE
	quads.instance_count=sources.size()
	for i in sources.size():
		var p:Vector4=sources[i]
		quads.set_instance_transform(i,Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*p.w),Vector3(p.x,p.y,p.z)))
	batch.multimesh=quads
	batch.material_override=drift
	batch.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(batch)

static func side_haze(west:Node3D,east:Node3D,south:Node3D,drift:ShaderMaterial,herbs=false):
	for side in [-1.,1.]:
		var spot=Vector4(5.25*side,3.26,1.93,2.25) if herbs else Vector4(5.36*side,3.19,1.88,2.18)
		lamp_haze(west if side<0. else east,drift,[spot])
	var depth=3.56 if herbs else 3.38
	var y=2.85 if herbs else 3.38
	lamp_haze(south,drift,[Vector4(-1.61,y,depth,2.2),Vector4(1.61,y,depth,2.2)])

static func relight(game,surface:ShaderMaterial,window:ShaderMaterial,lights:Array,drift:ShaderMaterial):
	var sky=game.world_time
	var clouds=sky.air.x
	var daylight=sky.daylight
	var angle=clampf((sky.hour-5.)/14.,0.,1.)
	var outside=Vector4(daylight,angle,sky.twilight,clouds)
	for material in [surface,window]:
		material.set_shader_parameter("night",sky.darkness)
		material.set_shader_parameter("sky_light",outside)
	drift.set_shader_parameter("night",sky.darkness)
	var lit=clampf(1.-daylight+.35*clouds+.35*sky.twilight,0.,1.)
	var paper=Color("ffdfab").lerp(Color("ffad62"),lit)
	var fill=Color("ffedce").lerp(Color("94b6e1"),sky.darkness)
	for i in lights.size():
		var lamp=lights[i]
		if i==4:
			lamp.light_color=fill
			lamp.light_energy=.88-.21*lit
		else:
			lamp.light_color=paper
			lamp.light_energy=(1.63+.62*lit)*(1. if i<2 else .88)

static func floor_at(point):
	var local=point-CENTER
	if absf(local.x)>5.51 or local.y>3.79 or local.y< -3.01: return -1
	for obstacle in BLOCKS:
		if obstacle.has_point(local):return -1
	return .048

static func at_door(point):
	return absf(point.x-DOOR.x)<1.19 and point.y>=.08 and point.y<1.96

func _ready():
	position=Vector3(CENTER.x,0,CENTER.y)
	var shell=room_geometry(true)
	add_child(shell)
	for mesh in shell.find_children("*","MeshInstance3D",true,false):
		mesh.material_override=paint
		walls[str(mesh.name)]=mesh
	var font=SystemFont.new()
	font.font_names=PackedStringArray(["KaiTi","STKaiti","Microsoft YaHei"])
	for sign in [["回 春 堂",0,4.105,-3.504,.0085],["但\n愿\n人\n无\n病",-1.653,2.388,-3.58,.0049],["何\n妨\n药\n生\n尘",1.653,2.388,-3.58,.0049]]:
		var label=Label3D.new()
		label.text=sign[0]
		label.font=font
		label.font_size=64
		label.pixel_size=sign[4]
		label.modulate=Color("ffe3a5")
		label.outline_size=6
		label.position=Vector3(sign[1],sign[2],sign[3])
		walls.North.add_child(label)
	var window=MeshInstance3D.new()
	window.mesh=QuadMesh.new()
	window.mesh.size=Vector2.ONE*2.59
	window.position=Vector3(0,2.32,-3.997)
	sun_disk=ShaderMaterial.new()
	sun_disk.shader=preload("res://shop_lighting/moongate.gdshader")
	sun_disk.set_shader_parameter("mountains",preload("res://art/valley.webp"))
	window.material_override=sun_disk
	window.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	walls.North.add_child(window)
	haze.shader=preload("res://shop_lighting/lantern.gdshader")
	side_haze(walls.West,walls.East,walls.South,haze,true)
	lamp_haze(walls.North,haze,[Vector4(-2.17,3.51,-2.66,2.34),Vector4(2.17,3.51,-2.66,2.34),
		Vector4(-5.55,3.17,-2.99,1.97),Vector4(5.55,3.17,-2.99,1.97)])
	lamp_haze(walls.Fixtures,haze,[Vector4(4.13,.75,1.93,1.53)])
	for spot in [Vector3(-2.17,3.12,-2.34),Vector3(2.17,3.12,-2.34),Vector3(-4.91,2.83,1.87),Vector3(4.91,2.83,1.87),Vector3(0,2.48,2.7)]:
		add_lamp(self,spot,lamps)
	for index in 9:
		var plume=MeshInstance3D.new()
		plume.mesh=QuadMesh.new()
		plume.mesh.size=Vector2(1.6,1.6)
		var vapor=ShaderMaterial.new()
		vapor.shader=preload("res://steam.gdshader")
		vapor.set_shader_parameter("phase",index/9.)
		plume.material_override=vapor
		plume.position=Vector3(3.62,1.61,1.93)
		plume.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(plume)
	hide()

func place_staff(actors):
	for actor in actors:
		if actor.name!="方药师": continue
		staff=preload("res://people/figure.gd").new()
		staff_shadow=actor.shadow.duplicate()
		add_child(staff)
		staff.setup(actor.kind,actor.name,actor.height)
		add_child(staff_shadow)
		staff.position=Vector3(-.26,.341,-2.46)
		staff_shadow.position=staff.position
		return

func action(point):
	var offset=point-CENTER
	if absf(offset.x)<1.3 and offset.y>2.59:return "出门 · 百铺街"
	if absf(offset.x)<1.27 and offset.y<.49 and offset.y>-.7: return "问诊 · 方药师"
	if offset.distance_to(Vector2(-3.69,.65))<1.49:return "翻阅药方"
	if offset.distance_to(Vector2(4.05,1.91))<1.45:return "查看药炉"
	if offset.distance_to(Vector2(3.82,-.04))<1.44:return "辨认药材"
	return ""

func look(game,delta,snap):
	var angle=game.yaw
	sight.cutaway(walls.North,cos(angle)>-.31,delta,snap)
	sight.cutaway(walls.South,cos(angle)<.18,delta,snap)
	sight.cutaway(walls.West,sin(angle)>-.33,delta,snap)
	sight.cutaway(walls.East,sin(angle)<.33,delta,snap)
	sight.cutaway(walls.Front,cos(angle)<.85 or game.hero.here().y< -1.5,delta,snap)
	relight(game,paint,sun_disk,lamps,haze)
	var speaking=game.dialogue.speaker==staff
	var heading=game.hero.here()-CENTER-Vector2(staff.position.x,staff.position.z) if speaking else Vector2.DOWN
	staff.animate(delta,heading.normalized(),3 if speaking else 0)

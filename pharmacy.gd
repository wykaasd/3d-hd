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
var paint=ShaderMaterial.new()
var sun_disk
var staff
var staff_shadow
var last_zoom=1.
var last_angle=0.
var entrance=DOOR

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
	var shell=preload("res://models/pharmacy.glb").instantiate()
	add_child(shell)
	paint.shader=preload("res://pharmacy.gdshader")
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
	sun_disk.shader=preload("res://round_window.gdshader")
	sun_disk.set_shader_parameter("mountains",preload("res://art/valley.webp"))
	window.material_override=sun_disk
	walls.North.add_child(window)
	for place in [[-2.19,3.01,-2.21],[2.19,3.01,-2.21],[-4.76,2.25,1.56],[4.76,2.25,1.56],[0,2.03,2.66]]:
		var lamp=OmniLight3D.new()
		lamp.position=Vector3(place[0],place[1],place[2])
		lamp.light_color=Color("ffb063")
		lamp.omni_range=4.89
		lamp.light_energy=2.12 if place[0] else .76
		add_child(lamp)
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
		staff=actor.sprite.duplicate()
		staff_shadow=actor.shadow.duplicate()
		add_child(staff)
		add_child(staff_shadow)
		staff.position=Vector3(-.26,.415+actor.height*.46,-2.37)
		staff_shadow.position=Vector3(-.26,.035,-2.59)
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
	var darkness=game.world_time.darkness
	paint.set_shader_parameter("night",darkness)
	sun_disk.set_shader_parameter("night",darkness)
	var speaking=game.dialogue.speaker==staff
	var heading=game.hero.here()-CENTER-Vector2(staff.position.x,staff.position.z) if speaking else Vector2.DOWN
	var facing=posmod(roundi((PI*.5-heading.angle()-angle)*2./PI),4)
	staff.frame=(facing*4+int(speaking)*3)*8+int(game.clock*4.)%8

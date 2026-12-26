extends Node3D

const INN_DOOR=Vector2(113,-2)
const TEA_DOOR=Vector2(193.2,26)
const SHOPS={
	"Forge":{"door":Vector2(207,-4),"center":Vector2(207,-8),"name":"百炼坊","area":"东市","action":"选剑 · 林铁匠"},
	"Silk":{"door":Vector2(135,11),"center":Vector2(135,15),"name":"云裳坊","area":"百铺街","action":"试衣 · 绣娘玉檀"},
	"Feast":{"door":Vector2(123,-1),"center":Vector2(123,-5),"name":"醉月楼","area":"百铺街","action":"点菜 · 桂姨"}
}
const STOPS=[Vector2(-1.67,1.34),Vector2(-.95,.36),Vector2(1.52,.76),Vector2(1.94,2.24),Vector2(.92,1.06)]
const BLOCKS={
	"Forge":[Rect2(-6,-4,3.94,2.51),Rect2(-4.93,-.68,2.77,1.99),Rect2(-5.7,1.76,2.91,1.82),Rect2(-1.43,-4,7.43,3.57),Rect2(2.69,-.51,3.31,2.27)],
	"Silk":[Rect2(-6,-4,12,3.69),Rect2(-6,.39,3.18,2.12),Rect2(2.82,.39,3.18,2.12)],
	"Feast":[Rect2(-6,-4,12,3.24)],
	"Inn":[Rect2(-6,-4,9.1,3.52),Rect2(3.1,-4,3,4.33)],
	"Suite":[Rect2(-6,-4,5.78,3.94),Rect2( .82,-3.62,4.95,2.91),Rect2(2.24,-1,1.37,.54),Rect2(-5.9,.62,2.07,2.02)],
	"Tea":[Rect2(-6,-4,12,2.16),Rect2(-3.08,-2,6.16,1.35),Rect2(-6,-2,1.52,1.1),Rect2(4.48,-2,1.52,1.1)]
}
const TABLES={
	"Forge":[],"Silk":[],"Feast":[Vector2(-3.216,1.344),Vector2(3.216,1.344)],
	"Inn":[Vector2(-3.72,1.71),Vector2(3.88,2.47)],
	"Suite":[Vector2(3.59,2.149)],
	"Tea":[Vector2(-3.641,1.135),Vector2(3.641,1.135)]
}
const TITLES={"Forge":"百 炼 坊","Silk":"云 裳 坊","Feast":"醉 月 楼","Inn":"长 风 驿","Suite":"临 街 客 房","Tea":"春 江 茶 肆"}
const HINTS={"Forge":"柜前选剑，左侧看铁砧","Silk":"柜前试衣，两侧看布料","Feast":"柜前点菜，桌边听闲谈","Inn":"右侧上楼，南门出驿","Suite":"床前歇脚，南门下楼","Tea":"柜前品茶，南门离席"}
var CENTER=Vector2(113,-6)
var room="Inn"
var last_zoom=1.
var last_angle=0.
var entrance=INN_DOOR
var furnace=OmniLight3D.new()
const Interior=preload("res://pharmacy.gd")
const Figure=preload("res://people/figure.gd")
const LANTERNS={
	"Inn":[Vector3(-1.84,2.94,-1.43),Vector3(1.89,2.98,-1.37)],
	"Suite":[Vector3(-.33,2.74,-2.22),Vector3(3.16,2.74,-2.22)],
	"Tea":[Vector3(-1.91,2.92,-2.46),Vector3(1.91,2.92,-2.46)],
	"Feast":[Vector3(-2.22,2.87,-2.34),Vector3(2.22,2.87,-2.34)],
	"Silk":[Vector3(-1.79,2.83,-2.27),Vector3(1.79,2.83,-2.27)],
	"Forge":[Vector3(-1.42,3.18,-2.33),Vector3(2.4,3.18,-2.33)]
}
var paints={}
var lamps=[]
var haze=ShaderMaterial.new()
var disk=ShaderMaterial.new()
var walls={}
var sight=preload("res://sight.gd").new()
var staff=[]
var waiter
var stop=0
var wait_time=1.65
var tea_host
var font=SystemFont.new()

func _ready():
	font.font_names=PackedStringArray(["KaiTi","STKaiti","Microsoft YaHei"])
	for key in TITLES:
		paints[key]=Interior.room_finish(key)
	for scene in [preload("res://models/hospitality.glb"),preload("res://models/trades.glb")]:
		var shell=scene.instantiate()
		add_child(shell)
		for mesh in shell.find_children("*","MeshInstance3D",true,false):
			for key in paints:
				if str(mesh.name).begins_with(key):
					mesh.material_override=paints[key]
					break
			walls[str(mesh.name)]=mesh
	sign_text(walls.ForgeNorth,TITLES.Forge,Vector3(.36,4.214,-3.409),.0096)
	sign_text(walls.SilkNorth,TITLES.Silk,Vector3(0,3.62,-2.939),.0096)
	sign_text(walls.FeastNorth,TITLES.Feast,Vector3(0,4.24,-2.659),.0096)
	furnace.position=Vector3(-4.13,1.27,-1.51)
	furnace.light_color=Color("ff8536")
	furnace.omni_range=4.5
	furnace.light_specular=.62
	var motes=CPUParticles3D.new()
	motes.amount=36
	motes.lifetime=1.18
	motes.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
	motes.emission_box_extents=Vector3(.85,.056,.18)
	motes.gravity=Vector3(.06,1.23,0)
	motes.direction=Vector3.UP
	motes.initial_velocity_min=.39
	motes.initial_velocity_max=1.21
	motes.scale_amount_min=.42
	motes.scale_amount_max=1.14
	motes.mesh=BoxMesh.new()
	motes.mesh.size=Vector3(.029,.057,.032)
	var ember=StandardMaterial3D.new()
	ember.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	ember.albedo_color=Color("ffcb61")
	motes.mesh.material=ember
	motes.position=Vector3(-4.133,.977,-1.839)
	walls.ForgeFloor.add_child(motes)
	walls.ForgeFloor.add_child(furnace)
	sign_text(walls.InnNorth,"长 风 驿",Vector3(-.13,3.56,-1.568),.0098)
	sign_text(walls.TeaNorth,"一 盏 春 山 色".replace(" ","\n"),Vector3(-2.66,2.47,-3.23),.0057)
	sign_text(walls.TeaNorth,"半 窗 江 水 声".replace(" ","\n"),Vector3(2.66,2.47,-3.23),.0057)
	disk.shader=preload("res://shop_lighting/moongate.gdshader")
	disk.set_shader_parameter("mountains",preload("res://art/valley.webp"))
	for side in ["TeaNorth","SuiteNorth","FeastNorth"]:
		var window=MeshInstance3D.new()
		window.mesh=QuadMesh.new()
		window.mesh.size=Vector2.ONE*2.68
		window.position=Vector3(1.46 if side=="SuiteNorth" else 0,2.54,-3.842)
		window.material_override=disk
		window.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		walls[side].add_child(window)
	setup_lanterns()
	for spot in LANTERNS.Inn+[Vector3(-4.92,2.82,1.75),Vector3(4.92,2.82,1.75),Vector3(.16,2.68,2.55)]:
		Interior.add_lamp(self,spot,lamps)
	for index in 9:
		var plume=MeshInstance3D.new()
		plume.mesh=QuadMesh.new()
		plume.mesh.size=Vector2(1.6,1.6)
		var vapor=ShaderMaterial.new()
		vapor.shader=preload("res://steam.gdshader")
		vapor.set_shader_parameter("phase",index/9.)
		plume.material_override=vapor
		plume.position=Vector3(.36,1.66,-1.73)
		plume.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		walls.TeaFloor.add_child(plume)
		var steam=plume.duplicate()
		steam.position=Vector3(-4.071,2.16,-1.902)
		walls.FeastFloor.add_child(steam)
	hide()

func setup_lanterns():
	haze.shader=preload("res://shop_lighting/lantern.gdshader")
	for key in TITLES:
		Interior.side_haze(walls[key+"West"],walls[key+"East"],walls[key+"South"],haze)
	var sources={
		"InnNorth":[Vector4(-5.64,2.61,-1.765,1.88),Vector4(-1.53,2.61,-1.765,1.88),
			Vector4(2.58,2.61,-1.765,1.88),Vector4(-1.92,3.63,-1.61,1.7),Vector4(1.68,3.63,-1.61,1.7)],
		"SuiteNorth":[Vector4(-.33,3.07,-2.29,2.),Vector4(3.16,3.07,-2.29,2.)],
		"SuiteFloor":[Vector4(1.65,1.82,-2.586,.76),Vector4(-5.12,1.82,1.842,.76)],
		"TeaNorth":[], "SilkNorth":[], "FeastNorth":[], "FeastFloor":[],
		"ForgeNorth":[Vector4(-1.506,3.743,-3.22,1.84),Vector4(2.226,3.743,-3.22,1.84)],
		"ForgeFloor":[Vector4(-4.133,1.19,-1.83,3.82),Vector4(1.28,1.91,-1.557,.76)]
	}
	for side in [-1.,1.]:
		sources.TeaNorth.append(Vector4(1.91*side,3.231,-3.081,2.07))
		sources.SilkNorth.append(Vector4(1.79*side,3.214,-2.718,2.))
		sources.SilkNorth.append(Vector4(4.929*side,3.264,-2.67,2.15))
		for x in [3.38,4.86]: sources.TeaNorth.append(Vector4(x*side,3.39,-2.313,1.71))
		for i in 3: sources.FeastNorth.append(Vector4((1.749+1.63*i)*side,3.543-i%2*.247,-2.64,2.29))
		for x in [-1.16,1.16]: sources.FeastFloor.append(Vector4(4.072*side+x,1.82,-1.91,.76))
	for wall in sources: Interior.lamp_haze(walls[wall],haze,sources[wall])

func sign_text(parent,words,spot,size):
	var label=Label3D.new()
	label.text=words
	label.font=font
	label.font_size=64
	label.pixel_size=size
	label.modulate=Color("ffe3a5")
	label.outline_size=8
	label.position=spot
	parent.add_child(label)
	return label

func place_staff(actors):
	# Local floor heights follow the platforms in blender/trades.py and
	# blender/hospitality.py. A table guest sits over the stool's centre.
	var roles={
		"林铁匠":["Forge",Vector2(.914,-2.46),Vector2.DOWN,.442],
		"绣娘玉檀":["Silk",Vector2(.33,-2.54),Vector2.DOWN,.442],
		"桂姨":["Feast",Vector2(-.27,-2.874),Vector2.DOWN,.442],
		"孟行舟":["Feast",Vector2(-4.46,1.344),Vector2.RIGHT,0.],
		"吴七":["Feast",Vector2(4.46,1.344),Vector2.LEFT,0.],
		"何玉麒":["Inn",STOPS[0],Vector2.DOWN,.025],
		"陆掌柜":["Inn",Vector2(-2.88,-2.59),Vector2.DOWN,.474],
		"青衫客":["Inn",Vector2(-4.97,1.71),Vector2.RIGHT,0.],
		"顾行商":["Inn",Vector2(5.12,2.47),Vector2.LEFT,0.],
		"余茶娘":["Tea",Vector2(-.46,-2.75),Vector2.DOWN,.476],
		"柳书生":["Tea",Vector2(-4.88,1.14),Vector2.RIGHT,0.]
	}
	for actor in actors:
		if not roles.has(actor.name): continue
		var role=roles[actor.name]
		var sprite=Figure.new()
		var shadow=actor.shadow.duplicate()
		walls[role[0]+"Floor"].add_child(sprite)
		sprite.setup(actor.kind,actor.name,actor.height)
		walls[role[0]+"Floor"].add_child(shadow)
		var seated=actor.name in ["孟行舟","吴七","青衫客","顾行商","柳书生"]
		var person={"room":role[0],"point":role[1],"heading":role[2],"floor_y":role[3],
			"height":actor.height,"seated":seated,"sprite":sprite,"shadow":shadow}
		staff.append(person)
		if actor.name=="余茶娘": tea_host=sprite
		if actor.name=="何玉麒":
			waiter=person
			var label=sign_text(sprite,actor.name,Vector3.UP*(actor.height+.28),.0049)
			label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
			label.outline_size=14
			waiter.label=label

func select_room(key):
	room=key
	for i in 2: lamps[i].position=LANTERNS[key][i]
	CENTER=SHOPS[key].center if key in SHOPS else (Vector2(197,26) if key=="Tea" else Vector2(113,-6))
	position=Vector3(CENTER.x,0,CENTER.y)
	for group in walls:
		walls[group].visible=group.begins_with(room)
	if room=="Inn":
		waiter.point=STOPS[0]
		waiter.heading=Vector2.DOWN
		waiter.walking=false
		stop=0
		wait_time=1.65

func floor_at(point):
	var local=point-CENTER
	if absf(local.x)>5.52 or local.y>3.79 or local.y< -3.04: return -1
	if absf(local.x)>4.66 and local.y>2.76: return -1
	for block in BLOCKS[room]:
		if block.has_point(local): return -1
	for center in TABLES[room]:
		if local.distance_to(center)<1.39: return -1
		for side in [Vector2.UP,Vector2.DOWN,Vector2.LEFT,Vector2.RIGHT]:
			if room=="Inn" and center.x>0 and side==Vector2.UP: continue
			if local.distance_to(center+side*1.24)<.52: return -1
	return .064

func action(point):
	var local=point-CENTER
	if absf(local.x)<1.17 and local.y>2.64:
		if room in SHOPS:return "出门 · "+SHOPS[room].area
		return {"Inn":"出门 · 西市","Suite":"下楼 · 大堂","Tea":"出门 · 南街"}[room]
	match room:
		"Forge":
			if local.x> -1.1 and local.x<3.22 and local.y<.68:return SHOPS.Forge.action
			if local.distance_to(Vector2(-3.27,.46))<1.98:return "查看铁砧"
		"Silk":
			if absf(local.x)<2.29 and local.y<.61:return SHOPS.Silk.action
			if absf(local.x)>2.46 and local.y> -.25 and local.y<2.96:return "细看布料"
		"Feast":
			if absf(local.x)<2.37 and local.y<.39:return SHOPS.Feast.action
			for center in TABLES.Feast:
				if local.distance_to(center)<2.14:return "听食客闲谈"
		"Inn":
			if local.x>=3.12 and local.y<1.09:return "上楼 · 客房"
			if local.x>=-4.79 and local.x< -.48 and local.y<.31:return "休息 · 长风驿"
			if local.distance_to(waiter.point)<1.36:return "对话 · 何玉麒"
		"Suite":
			if local.x< -.58 and local.y<.88 and local.y> -.42:return "休息 · 长风驿"
			if local.distance_to(Vector2(2.24,-1.75))<1.72:return "查看书案"
		"Tea":
			if absf(local.x)<2.64 and local.y<.55:return "品茶 · 余茶娘"
	return ""

func diner(point):
	var nearest=null
	var distance=INF
	for person in staff:
		if person.room!="Feast" or person.point.y<0: continue
		var gap=point.distance_to(CENTER+person.point)
		if gap<distance:
			distance=gap
			nearest=person.sprite
	return nearest

func step(game,delta):
	if room!="Inn":return
	var toward=game.hero.here()-CENTER-waiter.point
	waiter.walking=false
	if toward.length()<1.36 or game.dialogue.speaker==waiter.sprite:
		if toward.length()>.02: waiter.heading=toward
	elif wait_time>0:
		wait_time-=delta
	else:
		var dest=STOPS[(stop+1)%STOPS.size()]
		waiter.heading=dest-waiter.point
		waiter.point=waiter.point.move_toward(dest,delta*1.23)
		waiter.walking=true
		if waiter.point==dest:
			stop=(stop+1)%STOPS.size()
			wait_time=1.42 if stop in [0,3] else .15

func look(game,delta,snap):
	var angle=game.yaw
	if room=="Inn":
		waiter.label.visible=not game.dialogue.speaker and (not game.ui or game.ui.clean or action(game.hero.here())!="对话 · 何玉麒")
	sight.cutaway(walls[room+"North"],cos(angle)>-.31,delta,snap)
	sight.cutaway(walls[room+"South"],cos(angle)<.18,delta,snap)
	sight.cutaway(walls[room+"West"],sin(angle)>-.33,delta,snap)
	sight.cutaway(walls[room+"East"],sin(angle)<.33,delta,snap)
	if room=="Inn":sight.cutaway(walls.InnStairs,sin(angle)<.67 or game.hero.here().x-CENTER.x>2.8,delta,snap)
	if room=="Forge":furnace.light_energy=3.2+.18*sin(13.*game.clock)+.14*sin(9.*game.clock)
	Interior.relight(game,paints[room],disk,lamps,haze)
	for person in staff:
		if person.room!=room: continue
		var speaking=person.sprite==game.dialogue.speaker
		var heading=game.hero.here()-CENTER-person.point if speaking and not person.seated else person.heading
		var mode=1 if person.get("walking",false) else 0
		if speaking:mode=3
		if person.seated:mode=5
		person.shadow.position=Vector3(person.point.x,person.floor_y+.01,person.point.y)
		person.sprite.position=person.shadow.position
		person.sprite.animate(delta,heading.normalized(),mode)

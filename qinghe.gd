extends Node3D

const WEST = 78.6
const EAST = 266.0
static var layout = JSON.parse_string(FileAccess.get_file_as_string("res://layout.json"))
static var blocked = {}
var districts = layout.districts
var assets = {}
var obstacles = []
var veil = ShaderMaterial.new()
var boats = []
var night=0.0
var paints=[]
var pavement=ShaderMaterial.new()
var river_surface=ShaderMaterial.new()
var lamps = []
var litter
var leaves = []
var additions = []
var last_center=Vector3.INF
var wide_view=false
var orb
var typeface = SystemFont.new()
var town_clock = 0.0

static func key_for(point):
	return Vector2i(floori(point.x/8),floori(point.y/8))

static func block(center,half):
	var rect = Rect2(center-half,half*2)
	var low = key_for(rect.position)
	var high = key_for(rect.end)
	for col in range(low.x,high.x+1):
		for row in range(low.y,high.y+1):
			var key = Vector2i(col,row)
			if not blocked.has(key): blocked[key] = []
			blocked[key].append(rect)

static func ground(point):
	var north = smoothstep(28.0,44.0,-point.y)*7.0*smoothstep(99.0,128.0,point.x)
	var raised = 1.65*(1.0-smoothstep(15.0,22.0,point.distance_to(Vector2(182,-2))))
	return .19+north+raised

static func elevation(point):
	var left = point.x
	var depth = point.y
	if left>EAST: return -1
	if left<89:
		if depth<0.5 or depth>5.32: return -1
		if left<80.18 and depth<1.24: return -1
		return .19*smoothstep(80,87,left)
	if left<99:
		if depth<1.02 or depth>4.98: return -1
		return .19+.85*(1-pow((left-94)/5,2))
	if depth< -70 or depth>71.4 or left<99.65 and abs(depth-3)>2.0: return -1
	if depth>40.6 and depth<51.4:
		for bridge in layout.bridges:
			if abs(left-bridge)<1.99:
				return .19+.85*maxf(0,1-pow((depth-46)/5,2))
		return -1
	if point.distance_squared_to(Vector2(182,-10))<46.24: return -1
	for rect in blocked.get(key_for(point),[]):
		if rect.has_point(point): return -1
	return ground(point)

static func map_point(point):
	return (point-Vector2(75,-74))*6

static func map_sheet():
	var zones = []
	for district in layout.districts:
		var center = map_point(Vector2(district[2],district[3]))
		var points = []
		for step in 24:
			var angle = step*TAU/24
			points.append([center.x+cos(angle)*43,center.y+sin(angle)*46])
		zones.append({"name":district[0],"flag":district[1],"center":[center.x,center.y],"note":district[4],"points":points})
	return {"title":"清河镇","width":1200,"height":900,"regions":zones}

func terrain(center,dimensions,paint):
	var piece = MeshInstance3D.new()
	piece.mesh = PlaneMesh.new()
	piece.mesh.size = dimensions
	piece.position = center
	piece.material_override = paint
	piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(piece)
	return piece

func join_road(land):
	for batch in land.get_node("Village").get_children():
		var mesh = batch.multimesh
		if mesh.instance_count>1 and mesh.mesh.get_aabb().size.z<.001:
			for index in mesh.instance_count:
				var piece = mesh.get_instance_transform(index)
				if piece.origin.x>81 and piece.origin.x<87 and piece.origin.z>0 and piece.origin.z<4 and piece.basis.y.length()>3:
					piece.origin.z=-5.7
					mesh.set_instance_transform(index,piece)
		if mesh.instance_count!=1: continue
		var transform_data = mesh.get_instance_transform(0)
		var origin = transform_data.origin
		if abs(origin.x-67.2)<.01 and mesh.mesh.get_aabb().size.x>90:
			transform_data.basis.x*=69.8/96.0
			transform_data.origin.x=54.1
			mesh.set_instance_transform(0,transform_data)
			var soil = batch.material_override.duplicate()
			soil.uv1_scale.x=69.8/96.0
			batch.material_override=soil
		if origin.x>81 and origin.x<87 and origin.z>0 and origin.z<4:
			batch.hide()
	typeface.font_names = PackedStringArray(["KaiTi","STKaiti","Microsoft YaHei"])
	blocked.clear()
	veil.shader = preload("res://clear_view.gdshader")
	var prefabs = preload("res://models/quarters.glb").instantiate()
	for node in prefabs.find_children("*","MeshInstance3D",true,false):
		assets[str(node.name)] = node.mesh
		var surface=ShaderMaterial.new()
		surface.shader=preload("res://painted.gdshader")
		node.mesh.surface_set_material(0,surface)
		var kind=str(node.name)
		surface.set_shader_parameter("lit_windows",kind.begins_with("House") or kind=="SevenStoreys")
		surface.set_shader_parameter("lit_lamps",kind.begins_with("House") or kind.begins_with("Awning") or kind in ["Lamp","Festival","Bridge","Barge","WestGate"])
		surface.set_shader_parameter("lighting_offset",posmod(hash(kind),31)*.01)
		paints.append(surface)
	prefabs.free()
	build_ground()
	build_streets()
	build_waterfront()
	decorate()
	grow_trees()
	create_lights()
	dress_districts()

func build_ground():
	pavement.shader = preload("res://street.gdshader")
	pavement.set_shader_parameter("coverage",preload("res://art/ways.png"))
	for plot in [[-74,41],[51,72]]:
		var lane=terrain(Vector3(184.5,.19,(plot[0]+plot[1])*.5),Vector2(171,plot[1]-plot[0]),pavement)
		lane.mesh.subdivide_width=185
		lane.mesh.subdivide_depth=plot[1]-plot[0]
	var water = river_surface
	water.shader = preload("res://river.gdshader")
	terrain(Vector3(94,-.38,1),Vector2(10,460),water)
	terrain(Vector3(276,-.38,46),Vector2(354,10),water)
	terrain(Vector3(276,-.38,82),Vector2(354,20),water)
	var backing=ShaderMaterial.new()
	backing.shader=preload("res://foothills.gdshader")
	var hills=terrain(Vector3(178,-.73,0),Vector2(640,580),backing)
	hills.mesh.subdivide_width=270
	hills.mesh.subdivide_depth=245
	var grade=ShaderMaterial.new()
	grade.shader=preload("res://slope.gdshader")
	grade.set_shader_parameter("soil",load("res://art/map_29.png"))
	var ramp=terrain(Vector3(84.5,.007,1.2),Vector2(9,17),grade)
	ramp.mesh.subdivide_width=28
	piece("Bridge",Vector2(94,3),0,.19,false)
	for left in layout.bridges: piece("Bridge",Vector2(left,46),1,.19,false)

func piece(id,spot,turns,base,fade=true):
	var mesh=MeshInstance3D.new()
	mesh.mesh=assets[id]
	mesh.name=id+"_"+str(get_child_count())
	mesh.rotation.y=turns*PI/2
	mesh.position=Vector3(spot.x,base,spot.y)
	add_child(mesh)
	if fade:
		var bounds=mesh.transform*mesh.get_aabb()
		obstacles.append([mesh,bounds.grow(.18)])
	return mesh

func sign_on(parent,words,anchor,flip=false):
	if not words: return
	var label=Label3D.new()
	label.font=typeface
	label.font_size=59
	label.pixel_size=.008
	label.outline_size=6
	label.modulate=Color("ffe79d")
	label.text=words
	label.position=anchor
	if flip: label.rotation.y=PI
	parent.add_child(label)

func build_streets():
	var tower=piece("SevenStoreys",Vector2(182,-10),0,1.84)
	sign_on(tower,"问 仙 塔",Vector3(0,3.36,6.15))
	for house in layout.houses:
		var center=Vector2(house[0],house[1])
		var turns=int(house[2])
		var kind=int(house[3])
		var radius=Vector2(layout.widths[kind]*.5+.44,3.1)
		if turns%2: radius=Vector2(radius.y,radius.x)
		var base=ground(center)
		var building=piece("House"+str(kind),center,turns,base)
		block(center,radius)
		sign_on(building,house[4] if house.size()>4 else "",Vector3(0,2.62,4.04))
		foundation(center,radius-Vector2(.13,.25),base)
	for gate in layout.gates:
		var center=Vector2(gate[0],gate[1])
		var portal=piece("WestGate",center,gate[2],ground(center))
		sign_on(portal,gate[3],Vector3(0,4.31,.68))
		sign_on(portal,gate[3],Vector3(0,4.31,-.23),true)
		for distance in [-4.19,-2.15,2.15,4.19]:
			block(center+Vector2(distance,0).rotated(-gate[2]*PI/2),Vector2(.58,.58))
	for index in layout.stalls.size():
		var stand=layout.stalls[index]
		var center=Vector2(stand[0],stand[1])
		piece("Stand"+str(index%4),center,stand[2],ground(center))
		block(center,Vector2(1,2.04) if int(stand[2])%2 else Vector2(2.04,1))
	for depth in [-4,9]:
		for across in [174,190]:
			var spot=Vector2(across,depth)
			piece("Lamp",spot,0,ground(spot))
			block(spot,Vector2(.69,.69))
	for depth in [-70,70]:
		for index in 55:
			var left=101+index*3
			if abs(left-182)<6 or depth>0 and abs(left-182)<17: continue
			var spot=Vector2(left,depth)
			piece("Wall",spot,0,ground(spot))
			block(spot,Vector2(1.51,.51))
	for depth in range(-68,68,3):
		if abs(depth-3)<6 or abs(depth-46)<7: continue
		var spot=Vector2(266,depth)
		piece("Wall",spot,1,ground(spot))
		block(spot,Vector2(.52,1.56))

func foundation(spot,radius,base):
	var slab=MeshInstance3D.new()
	var stone=StandardMaterial3D.new()
	stone.albedo_texture=preload("res://art/stone.webp")
	stone.uv1_triplanar=true
	stone.uv1_scale=Vector3.ONE*.39
	slab.mesh=BoxMesh.new()
	slab.mesh.size=Vector3(radius.x*2,4,radius.y*2)
	slab.position=Vector3(spot.x,base-1.87,spot.y)
	slab.material_override=stone
	add_child(slab)

func build_waterfront():
	for left in range(100,266,2):
		if layout.bridges.any(func(across):return abs(across-left)<3.95):continue
		for depth in [40.8,51.2]:
			piece("Parapet",Vector2(left,depth),0,.19,false)
	for depth in range(-69,70,2):
		if abs(depth-3)>3 and abs(depth-46)>6:
			piece("Parapet",Vector2(99.25,depth),1,.19,false)
	for coord in [[94,-5,1],[120,46,0],[160,46,0],[212,46,0],[182,74,0],[195,74,0]]:
		var boat=piece("Barge",Vector2(coord[0],coord[1]),coord[2],-.26,false)
		boats.append([boat,boat.position])
	for across in [172,182,192]:
		for index in range(9):
			var board=MeshInstance3D.new()
			board.mesh=BoxMesh.new()
			board.mesh.size=Vector3(4.78,.42,.48)
			var wood=StandardMaterial3D.new()
			wood.albedo_color=Color("875234") if index%2 else Color("9f6438")
			board.position=Vector3(across,.011,69.3+.5*index)
			board.mesh.material=wood
			add_child(board)

func decorate():
	for site in [[116,3,1],[151,5,1],[221,0,1],[182,14,0],[182,34,0],[182,-46,0]]:
		var spot=Vector2(site[0],site[1])
		piece("Festival",spot,site[2],ground(spot))
		for side in [-1,1]:
			block(spot+Vector2(4.6*side,0).rotated(-site[2]*PI/2),Vector2(.36,.36))
	for site in [[169,69],[175,68],[188,69],[195,67],[232,58],[238,58],[144,56],[116,-1],[211,-2],[206,7]]:
		var spot=Vector2(site[0],site[1])
		piece("Cargo",spot,0,ground(spot))
		block(spot+Vector2(0,.36),Vector2(1.1,1.04))
	for site in [[176,-2,0],[188,-2,2],[178,10,0],[186,10,2],[178,-31,0],[186,-31,2],[178,-43,0],[186,-43,2],[178,64,0],[186,64,2]]:
		var spot=Vector2(site[0],site[1])
		piece("Banner",spot,site[2],ground(spot))
		block(spot,Vector2(.36,.36))

func grow_trees():
	var random=RandomNumberGenerator.new()
	random.seed=72391
	var grove=layout.trees.duplicate(true)
	for step_index in 85:
		for row in [-78,94]:
			var left=86+step_index*2.4
			if abs(left-94)>6: grove.append([left,row+random.randf_range(-1,1),random.randi_range(0,3)])
	for step_index in 50:
		if abs(46-(-72+step_index*3))>6: grove.append([272+random.randf_range(-2,2),-72+step_index*3,random.randi_range(0,3)])
		if abs(3-(-72+step_index*3))>7:
			grove.append([85+random.randf_range(-1,1),-72+step_index*3,random.randi_range(0,3)])
	for step_index in 245:
		var left=random.randf_range(46,87)
		var depth=random.randf_range(13,88)*(-1 if step_index%2 else 1)
		grove.append([left,depth,random.randi_range(0,3)])
	for spot in [[113,-18],[122,-18],[127,-27],[150,-27],[165,-31],[171,-38],[192,-39],[206,-31],[222,-19],[242,-19],[253,-30],[115,25],[125,25],[155,26],[161,27],[214,27],[230,24],[248,26],[152,-52],[140,-52],[201,-55],[223,-52],[176,24],[192,21],[173,28],[189,32],[177,-39],[187,-40],[177,-52],[193,65],[170,63]]:
		if elevation(Vector2(spot[0],spot[1]))>=0: grove.append([spot[0],spot[1],random.randi_range(0,3)])
	for group in [[116,-30],[123,-51],[157,-52],[202,-42],[213,-30],[242,-18],[247,-40],[136,27],[201,27],[230,30],[112,23],[248,15],[140,-9],[129,19],[161,-51],[255,-61],[222,-60],[131,-10],[226,-31],[117,18],[239,68],[112,68],[170,-60],[195,-59],[165,-18],[200,10],[113,18],[133,29],[119,67],[208,68],[131,18.9],[150,-.65],[242,21],[145,-27],[132,-59],[231,-41],[166,34]]:
		for offset in [-1,1]:
			var spot=Vector2(group[0]+1.34*offset,group[1])
			if elevation(spot)>=0: grove.append([spot.x,spot.y,random.randi_range(0,3)])
	for entry in grove:
		var point=Vector2(entry[0],entry[1])
		var sprite=Sprite3D.new()
		sprite.texture=load("res://art/"+["maple","camphor","willow","bamboo"][entry[2]]+".webp")
		var height=random.randf_range(5.9,9.5)
		# Keep the seeded sequence for the town, replacing only the north backdrop.
		if point.y < -74 and point.x >= 100 and point.x <= 236:
			sprite.free()
			continue
		sprite.pixel_size=height/sprite.texture.get_height()
		sprite.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y
		sprite.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
		sprite.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		var base=ground(point) if point.x>=99 and point.x<=266 and abs(point.y)<=72 else ground(point)-.94
		sprite.position=Vector3(point.x,base+height*.49,point.y)
		add_child(sprite)
		var extent=Vector3(height*.37,height*.52,height*.37)
		if point.x<81: continue
		obstacles.append([sprite,AABB(sprite.position-extent,extent*2)])
		if point.x>99 and point.x<267 and abs(point.y)<72: block(point,Vector2(.42,.42))

func create_lights():
	var gem=StandardMaterial3D.new()
	gem.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	gem.albedo_color=Color("85ffe8")
	orb=MeshInstance3D.new()
	orb.mesh=SphereMesh.new()
	orb.mesh.radius=.74
	orb.mesh.height=1.48
	orb.position=Vector3(182,38.65,-10)
	orb.material_override=gem
	add_child(orb)
	var glow=OmniLight3D.new()
	glow.position=Vector3(182,5.1,-2.8)
	glow.light_color=Color("ffe6aa")
	glow.light_energy=1.0
	glow.omni_range=10
	add_child(glow)
	for area in [[110,128,3],[140,160,5],[203,222,1],[232,251,0]]:
		for left in range(area[0],area[1]+1,5):
			for side in [-1,1]:
				var spot=Vector2(left,area[2]+side*4.36)
				if elevation(spot)<0: continue
				if layout.stalls.any(func(stall): return spot.distance_to(Vector2(stall[0],stall[1]))<3):continue
				var light=piece("Lamp",spot,0,ground(spot))
				light.scale=Vector3.ONE*.77
				block(spot,Vector2(.43,.43))
				hearth(spot,2.65)


func furnish(kind,spot,turns=0):
	var radius={"Handcart":Vector2(1.2,1.68),"Teahouse":Vector2(1.09,1.14),"Remedies":Vector2(1.68,.73),"Wine":Vector2(1.06,.92),"Steamer":Vector2(1.35,.77),"Parasol":Vector2(.26,.26),"Cargo":Vector2(1.13,1.35)}
	if radius.has(kind):
		var half=radius[kind]
		block(spot,Vector2(half.y,half.x) if turns%2 else half)
	var prop=piece(kind,spot,turns,ground(spot),kind!="Garden")
	additions.append(prop)
	if kind=="Steamer":
		for side in [-1,1]:
			for tuft in range(6):
				var plume=MeshInstance3D.new()
				plume.mesh=QuadMesh.new()
				plume.mesh.size=Vector2(1.38,1.34)
				var vapor=ShaderMaterial.new()
				vapor.shader=preload("res://steam.gdshader")
				vapor.set_shader_parameter("phase",tuft/6.0+.17*side)
				plume.material_override=vapor
				plume.position=Vector3(side*.53,1.72+.22*side,0)
				plume.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				prop.add_child(plume)
	return prop

func hearth(spot,tall):
	var lantern=OmniLight3D.new()
	lantern.position=Vector3(spot.x,ground(spot)+tall,spot.y)
	lantern.light_color=Color("ff983c")
	lantern.omni_range=4.4
	lantern.omni_attenuation=1.5
	lantern.light_energy=2.0
	lantern.visible=false
	add_child(lantern)
	lamps.append(lantern)

func autumn():
	var random=RandomNumberGenerator.new()
	random.seed=31359
	var leaf_mesh=QuadMesh.new()
	leaf_mesh.size=Vector2(.146,.082)
	var amber=StandardMaterial3D.new()
	amber.albedo_color=Color("e88a32")
	amber.cull_mode=BaseMaterial3D.CULL_DISABLED
	amber.emission_enabled=true
	amber.emission=Color("a2470c")
	leaf_mesh.material=amber
	var spots=[]
	for entry in layout.trees:
		if entry[2]==0: spots.append(Vector2(entry[0],entry[1]))
	spots.append_array([Vector2(116,1),Vector2(125,1),Vector2(133,-1),Vector2(178,4),Vector2(188,6),Vector2(178,25),Vector2(213,3)])
	litter=MultiMeshInstance3D.new()
	litter.multimesh=MultiMesh.new()
	var batch=litter.multimesh
	batch.transform_format=MultiMesh.TRANSFORM_3D
	batch.mesh=leaf_mesh
	batch.instance_count=spots.size()*40
	litter.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(litter)
	var index=0
	for spot in spots:
		for sample in range(40):
			var point=spot+Vector2.RIGHT.rotated(random.randf()*TAU)*random.randf_range(.4,4.4)
			var floor_height=ground(point)
			var rot=Basis(Vector3.UP,random.randf()*PI)*Basis(Vector3.RIGHT,-PI*.5)
			batch.set_instance_transform(index,Transform3D(rot,Vector3(point.x,floor_height+.026,point.y)))
			index+=1
			if sample>=5: continue
			var leaf=MeshInstance3D.new()
			leaf.mesh=leaf_mesh
			leaf.set_meta("origin",Vector3(point.x,floor_height,point.y))
			leaf.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(leaf)
			leaves.append(leaf)

func dress_districts():
	autumn()
	for point in [Vector2(139,-42),Vector2(158,-42),Vector2(154,-38),Vector2(144,-38),Vector2(178,38),Vector2(186,38),Vector2(184,70),Vector2(172,70),Vector2(192,70)]:
		if elevation(point)<0: continue
		var lamp=piece("Lamp",point,0,ground(point))
		lamp.scale=Vector3.ONE*.68
		block(point,Vector2(.32,.32))
		hearth(point,2.8)
	for group in [[115,-28],[124,-51],[152,-50.8],[204,-41],[213,-30],[242,-18],[247,-40],[138,28],[201,26],[229,30],[114,24],[248,15],[140,-9],[129,19],[161,-51],[255,-61],[222,-60],[131,-10],[227,-32],[117,18],[239,68],[112,69],[170,-60],[195,-59]]:
		var center=Vector2(group[0],group[1])
		for direction in [-1,0,1]:
			var site=center+Vector2(direction*2.82,0)
			if elevation(site)<0: continue
			piece("Parapet",site,0,ground(site),false)
			furnish("Garden",site+Vector2(0,.42))
			block(site,Vector2(1.02,.23))

	var goods={
		"Teahouse":[[120,.12],[115,6.54],[144,9],[172,25],[190,24],[189,30],[224,5],[144,-41.75],[214,-45],[175,53.9]],
		"Wine":[[125.6,-.64],[110,-1.2],[122,9.45],[150,10],[159,9.6],[192,28],[204,7],[251,-1.56],[112,59],[247,59]],
		"Steamer":[[125.5,1.15],[148,9.27,2],[216,7,2],[175,28,1],[131,60,2],[188,57]],
		"Remedies":[[138,.93],[133,.93],[193,-19,3],[113,25,2],[154,-18],[207,-19],[229,-4],[206,36]],
		"Parasol":[[118.83,-.04],[126.86,1.1],[142.69,9.27],[171,25],[191.2,24],[188.52,30],[175,26.65],[130,60],[221.84,5],[189.4,57],[172,55]],
		"Handcart":[[104,11],[116,-10.5,1],[154,10.75],[156,-10,1],[207,22,1],[217,-17],[215,60,1],[153,66,1],[176,66],[193,60,1],[252,58,1],[122,58],[125,-49],[111,-37,1],[249,26,1],[231,-29,1]],
		"Cargo":[[142,32],[113,67],[156,68],[210,59],[246,67],[226,61],[145,-9],[106,-19],[203,9],[251,-15],[246,-29],[156,-31],[225,28],[106,29],[118,-30],[113,-55],[167,-56],[231,-50],[239,-53],[191,-21]]
	}
	for kind in goods:
		for site in goods[kind]:
			furnish(kind,Vector2(site[0],site[1]),site[2] if site.size()>2 else 0)
	var index=0
	for house in layout.houses:
		var turn=int(house[2])
		var center=Vector2(house[0],house[1])
		var forward=Vector2.DOWN.rotated(-turn*PI*.5)
		var across=Vector2.RIGHT.rotated(-turn*PI*.5)
		var width=layout.widths[int(house[3])]
		var side=1 if index%2 else -1
		if index in [0,1,2,4,5,7,11,13,15,30,32,43,44,46,52,56,58,59,62,63] or index%3==1:
			var shade=center+forward*2.82+across*side*(width*.27)
			furnish("Awning"+str((index+3)%4),shade,turn)
			hearth(center+forward*3.45-across*side*2.46,2.13)
		for offset in [-1,1]:
			furnish("Garden",center+across*(width*.5+.54)*offset-forward*1.2,turn+1)
		furnish("Garden",center-forward*3.25+across*side*1.62,turn)
		if index%3==0:
			furnish("Garden",center+forward*3.28-across*side*2.4,turn)
		index+=1
	for entry in layout.trees:
		var spot=Vector2(entry[0],entry[1])
		if spot.x<99: continue
		furnish("Garden",spot,0)
		if entry[2]!=2: furnish("Garden",spot+Vector2(.68,.36),1)
	for spot in [Vector2(112,0),Vector2(123,-1),Vector2(136,.3),Vector2(181,-2),Vector2(182,32),Vector2(181,61),Vector2(174,9),Vector2(190,9),Vector2(174,-4),Vector2(190,-4)]:
		hearth(spot,2.8)
	for across in [173,191]:
		for depth in [-15,-8,8,16,30,-41,-53]:
			furnish("Garden",Vector2(across,depth))
	for index_light in range(8):
		var light=OmniLight3D.new()
		light.omni_range=3.2
		light.light_color=Color("ffb344")
		light.position=Vector3(182+7*cos(index_light*PI*.25),3.49,-10+7*sin(index_light*PI*.25))
		light.visible=false
		add_child(light)
		lamps.append(light)

func check_sight(eye,feet,overview):
	if wide_view!=overview or last_center.distance_squared_to(feet)>4:
		last_center=feet
		wide_view=overview
		for detail in additions: detail.visible=overview or detail.position.distance_squared_to(feet)<1849
	for leaf in leaves:
		var phase=fposmod(town_clock*.143+leaf.get_index()*.618,1.)
		var origin=leaf.get_meta("origin")
		var drift=Vector3(sin(town_clock*1.81+leaf.get_index())*.64+phase*1.43,5.4*(1.-phase),cos(phase*8.+leaf.get_index())*.63)
		leaf.position=origin+drift
		leaf.rotation=Vector3(town_clock*2.45+leaf.get_index(),phase*TAU,phase*11.0)
	for surface in paints: surface.set_shader_parameter("night",night)
	for lantern in lamps:
		lantern.visible=not overview and lantern.position.distance_squared_to(feet)<370
		if lantern.visible: lantern.light_energy=.61+night*(3.55+.38*sin(lantern.position.x*3.))+.11*sin(town_clock*4.7+lantern.position.x)
	var focus=feet+Vector3.UP*.93
	veil.set_shader_parameter("center",focus)
	for row in obstacles:
		var node=row[0]
		var bounds=row[1]
		var covered=not overview and bounds.intersects_segment(eye,focus)!=null
		if node is Sprite3D:
			node.visible=not covered
			continue
		if covered and node.name.begins_with("WestGate"):
			var local= node.to_local(focus)
			if abs(local.x)<1.5 and abs(local.z)<2.4: covered=false
		if covered==(node.material_override!=null): continue
		if covered:
			node.material_override=veil
			if node==obstacles[0][0] or node.name.begins_with("House"): node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
		else:
			node.material_override=null
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		for label in node.get_children(): label.visible=not covered

func step(delta,left):
	visible=left>49
	if not visible:return
	town_clock+=delta
	orb.position.y=38.65+sin(town_clock*1.7)*.32
	for row in boats:
		var boat=row[0]
		boat.position=row[1]+Vector3(0,.06*sin(town_clock*1.8),0)
		boat.rotation.x=.036*sin(town_clock*1.28+row[1].x)

extends Node3D

const Paths := preload("res://trails/paths.gd")
const WEST = 78.6
const EAST = 266.0
static var layout = JSON.parse_string(FileAccess.get_file_as_string("res://layout.json"))
static var blocked = {}
var districts = layout.districts
var assets = {}
var hand_paints:Array[ShaderMaterial]=[]
var arcade=preload("res://yunxiu/arcade.gd").new()
var obstacles = []
var _sight_cells := {}
var _sight_window := Rect2i()
var _sight_candidates := {}
var tree_groups = {}
var sight=preload("res://sight.gd").new()
var boats = []
var night=0.0
var _painted_night = -1.
var paints=[]
var pavement=ShaderMaterial.new()
var footings:=ShaderMaterial.new()
var river_surface=ShaderMaterial.new()
var lamps = []
var light_field:Image
var litter
var leaves = []
var _leaf_origins := PackedVector3Array()
var _falling := MultiMesh.new()
var _first_leaf := 0
var additions = []
var last_center=Vector3.INF
var wide_view=false
var orb
var typeface = SystemFont.new()
var town_clock = 0.0

static func key_for(point):
	return Vector2i(floori(point.x/8),floori(point.y/8))

# Narrow-phase tests preserve the angles of the new streets. The broad phase
# still uses the same 8 m cells as the navigation grid.
static func block(center,half,turn=0.0):
	var angle=float(turn)*PI*.5
	var extent=Vector2.RIGHT.rotated(angle).abs()*half.x+Vector2.DOWN.rotated(angle).abs()*half.y
	var low=key_for(center-extent)
	var high=key_for(center+extent)
	var shape=[center,half,angle]
	for col in range(low.x,high.x+1):
		for row in range(low.y,high.y+1):
			var key=Vector2i(col,row)
			if not blocked.has(key): blocked[key]=[]
			blocked[key].append(shape)

static func obstructed(point,margin=0.):
	for shape in blocked.get(key_for(point),[]):
		var d=(point-shape[0]).rotated(shape[2]).abs()
		if d.x<shape[1].x+margin and d.y<shape[1].y+margin:return true
	return false

# The banks, boats, chart and walking surface all use the same world-space
# profiles. The first component of a sample is the centre, the second its radius.
static func profile_at(rows,key):
	var i=1
	while i<rows.size()-1 and key>rows[i][0]: i+=1
	var a=rows[i-1]
	var b=rows[i]
	var t=smoothstep(a[0],b[0],key)
	return Vector2(lerpf(a[1],b[1],t),lerpf(a[2],b[2],t) if a.size()==3 else 0.)

static func west_edge(z):
	var r=profile_at(layout.westRiver,z)
	return r.x+r.y

static func ground(point):
	var x=point.x
	var z=point.y
	# A ridge in two flights, with a landing between them. Keep the pass at
	# the precise height of the neighbouring Luoxia terrain.
	var n=-z+sin((x-182.)*.121)*1.65
	var rise=3.0*smoothstep(27.,34.4,n)+4.0*smoothstep(35.,42.9,n)
	var north=rise*smoothstep(93.,125.,x)
	var plaza=1.65*(1.-smoothstep(14.6,22.,point.distance_to(Vector2(182,-2))))
	return .19+north+plaza

static func elevation(point):
	var x=point.x
	var z=point.y
	if x>EAST or z< -70 or z>81.7:return -1.
	if x<89:
		if z<.5 or z>5.32 or (x<80.18 and z<1.24):return -1.
		return .19*smoothstep(80.,87.,x)
	if x<99 and z>=1.02 and z<=4.98:
		return .19+1.36*(1.-pow((x-94.)/5.,2))
	if x<west_edge(z)+.34 and (x<99. or absf(z-3.)>1.98):return -1.
	if z>31.:
		var cut=profile_at(layout.river,x)
		if absf(z-cut.x)<cut.y+.38:
			for bx in layout.bridges:
				if absf(x-bx)<(2.32 if bx==182 else 1.82):
					if bx==182:return .19+1.36*maxf(0.,1.-pow((z-cut.x)/(cut.y+.35),2))
					return .19
			return -1.
		if z>profile_at(layout.shore,x).x-.32:
			return Paths.wharf(point)
	if point.distance_squared_to(Vector2(182,-10))<46.24 or obstructed(point):return -1.
	return ground(point)

func surface(p:Vector2) -> float:
	return ground(p)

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
	typeface.generate_mipmaps=true
	blocked.clear()
	# All fixed models now belong to the Yunxiu library. Umbrellas and
	# festival hand props are unwrapped vertex-colour meshes assembled at runtime.
	for is_lit in [false,true]:
		var ink:=ShaderMaterial.new()
		ink.shader=preload("res://painted.gdshader")
		ink.set_shader_parameter("lit_lamps",is_lit)
		paints.append(ink)
		hand_paints.append(ink)
	arcade.bind(self)
	build_streets()
	build_ground()
	preload("res://qinghe_landmarks.gd").new().build(self)
	build_waterfront()
	preload("res://qinghe_fishing.gd").new().build(self)
	decorate()
	grow_trees()
	create_lights()
	dress_districts()
	preload("res://qinghe_gardens.gd").new().plant(self)
	_index_sight()
	for surface in paints:
		surface.set_shader_parameter("town_palette",true)
		surface.set_shader_parameter("fibres",preload("res://art/qinghe_fibres.png"))
		surface.set_shader_parameter("tiles",preload("res://art/qinghe_tiles.png"))

var western_grade:MeshInstance3D

func build_ground():
	pavement.shader=preload("res://street.gdshader")
	pavement.set_shader_parameter("coverage",preload("res://art/ways.png"))
	pavement.set_shader_parameter("paving",preload("res://yunxiu/swatch/Ashlar.png"))
	pavement.set_shader_parameter("meadow_map",preload("res://yunxiu/swatch/Grass.png"))
	pavement.set_shader_parameter("slab",preload("res://yunxiu/swatch/Slab.png"))
	pavement.set_shader_parameter("clay",arcade.clay)
	pavement.set_shader_parameter("flat_pass",arcade.flat)
	pavement.set_shader_parameter("weathering",preload("res://art/qinghe_fibres.png"))
	preload("res://yunxiu/waterways.gd").dress(river_surface,2)
	var backing=ShaderMaterial.new()
	backing.shader=preload("res://foothills.gdshader")
	backing.set_shader_parameter("cliffs",preload("res://yunxiu/swatch/Fieldstone.png"))
	backing.set_shader_parameter("turf",preload("res://yunxiu/swatch/Grass.png"))
	paints.append(backing)
	var hills=terrain(Vector3(178,-.73,0),Vector2(640,580),backing)
	hills.mesh.subdivide_width=310
	hills.mesh.subdivide_depth=278
	var grade=ShaderMaterial.new()
	grade.shader=preload("res://slope.gdshader")
	grade.set_shader_parameter("soil",load("res://art/map_29.png"))
	var ramp=terrain(Vector3(84.5,.007,1.2),Vector2(9,17),grade)
	ramp.mesh.subdivide_width=28
	western_grade=ramp
	preload("res://qinghe_banks.gd").new().build_banks(self)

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
	var brush=FontVariation.new()
	brush.base_font=typeface
	brush.variation_embolden=.54
	label.font=brush
	label.font_size=80
	label.pixel_size=.006
	label.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	label.outline_size=4
	label.outline_modulate=Color("361e11")
	label.modulate=Color("ffe7a4")
	label.text=words
	label.position=anchor
	if flip: label.rotation.y=PI
	parent.add_child(label)

func build_streets():
	var tower=piece("SevenStoreys",Vector2(182,-10),0,1.84)
	sign_on(tower,"问 仙 塔",Vector3(0,3.36,6.15))
	for lot in layout.houses.size():
		var house=layout.houses[lot]
		var center=Vector2(house[0],house[1])
		var turns=house[2]
		var kind=int(house[3])
		var radius=Vector2(layout.widths[kind]*.5+.39,3.05)
		var base=ground(center)
		var model:String=arcade.house(lot,house)
		var building=piece(model,center,turns,base)
		var bay:=MeshInstance3D.new()
		bay.name="InnerBay"
		bay.mesh=assets["Inside_"+model]
		bay.visible=false
		bay.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		building.add_child(bay)
		block(center,radius,turns)
		sign_on(building,house[4],Vector3(0,2.62,4.04))
		foundation(center,radius-Vector2(.13,.25),base,turns)
	var faces=["WestGate","WestGateRidge","WestGateEast","WestGateSouth"]
	for i in layout.gates.size():
		var gate=layout.gates[i]
		var center=Vector2(gate[0],gate[1])
		var portal=piece(faces[i],center,gate[2],ground(center))
		sign_on(portal,gate[3],Vector3(0,4.31,.68))
		sign_on(portal,gate[3],Vector3(0,4.31,-.793),true)
		for distance in [-4.19,-2.15,2.15,4.19]:
			block(center+Vector2(distance,0).rotated(-gate[2]*PI*.5),Vector2(.56,.56))
	for i in layout.stalls.size():
		var stand=layout.stalls[i]
		var center=Vector2(stand[0],stand[1])
		piece(arcade.parcels.stalls[i].model,center,stand[2],ground(center))
		block(center,Vector2(2.04,1),stand[2])
	for pos in [[174,-4],[191,-3],[175,9],[190,10]]:
		var spot=Vector2(pos[0],pos[1])
		piece("Lamp",spot,0,ground(spot))
		block(spot,Vector2(.54,.54))

# Group walls around individual enclosures, leaving openings towards the lanes.
func wall_path(path):
	for i in range(1,path.size()):
		var a=Vector2(path[i-1][0],path[i-1][1])
		var b=Vector2(path[i][0],path[i][1])
		var count=maxi(1,roundi(a.distance_to(b)/3.))
		var turn=-a.direction_to(b).angle()/(PI*.5)
		var length=a.distance_to(b)/count
		for j in count:
			var site=a.lerp(b,(j+.5)/count)
			var wall=piece("Wall",site,turn,ground(site)-.04)
			wall.scale.x=length/3.
			block(site,Vector2(length*.5+.03,.43),turn)

func foundation(spot,radius,base,turn):
	var slab=MeshInstance3D.new()
	if footings.shader==null:
		footings.shader=preload("res://yunxiu/threshold.gdshader")
		footings.set_shader_parameter("ashlar",preload("res://yunxiu/swatch/Ashlar.png"))
		footings.set_shader_parameter("plank",preload("res://yunxiu/swatch/Teak.png"))
		footings.set_shader_parameter("clay",arcade.clay)
		footings.set_shader_parameter("flat_pass",arcade.flat)
		paints.append(footings)
	slab.mesh=BoxMesh.new()
	slab.mesh.size=Vector3(radius.x*2,4,radius.y*2)
	slab.position=Vector3(spot.x,base-1.87,spot.y)
	slab.rotation.y=turn*PI*.5
	slab.material_override=footings
	add_child(slab)
	slab.set_instance_shader_parameter("half_span",radius)

func build_waterfront():
	var craft=["Barge","BargePassenger","BargeSalt","BargePassenger","Barge","BargeSalt","BargeSalt","BargePassenger"]
	for i in layout.boats.size():
		var row=layout.boats[i]
		var boat=piece(craft[i%craft.size()],Vector2(row[0],row[1]),row[2],-.325,false)
		boats.append([boat,boat.position])

func decorate():
	for path in layout.walls:wall_path(path)
	for site in [[119.6,3.5,.88],[153,1.9,1.18],[222,1.5,1.],[184,17,.14],[182,38,0],[182,65,0]]:
		var spot=Vector2(site[0],site[1])
		piece("Festival",spot,site[2],ground(spot))
		for side in [-1,1]:
			block(spot+Vector2(4.6*side,0).rotated(-site[2]*PI*.5),Vector2(.35,.35))
	for site in [[174,-2,0],[190,-2,2],[181,-29,0],[191,-29,2],[174,-42,0],[185,-41,2],[178,64,0],[186,64,2]]:
		var spot=Vector2(site[0],site[1])
		piece("Banner",spot,site[2],ground(spot))
		block(spot,Vector2(.32,.32))

# Keep the walkable town deliberately sparse. Only the outside slopes use
# generated groups, with irregular spacing and gaps for the entrances.
func grow_trees():
	var random=RandomNumberGenerator.new()
	random.seed=72391
	var textures=[preload("res://art/maple.webp"),preload("res://art/camphor.webp"),preload("res://art/willow.webp"),preload("res://art/bamboo.webp")]
	var grove=layout.trees.duplicate(true)
	for group in [[83,-20,8,9],[78,-46,14,16],[83,28,12,10],[72,47,18,18],[92,72,17,10],[137,87,18,5],[236,90,16,8],[269,74,11,7],[279,25,12,12],[278,-18,10,16],[272,-47,12,12],[257,-66,17,6],[242,-71,12,5],[120,-70,14,3],[157,-71,9,2],[200,-70,10,3],[226,-71,9,3]]:
		for j in range(int(group[2]*2.8)):
			var off=Vector2.RIGHT.rotated(random.randf()*TAU)*sqrt(random.randf())
			var spot=Vector2(group[0]+off.x*group[2],group[1]+off.y*group[3])
			if spot.x>town_limit(spot.y) and spot.x<266 and spot.y> -68 and spot.y<79:continue
			if spot.x<97 and absf(spot.y)<7:continue
			if spot.y> -74 and spot.x<111 and spot.x>town_limit(spot.y)-1.2:continue
			if spot.x>251 and absf(spot.y-3.)<6.:continue
			if spot.y>72 and spot.y<92:continue
			if spot.x>259 and absf(spot.y-43.)<8:continue
			var species=0 if j%5==0 or (spot.y< -64 and j%3==0) else (3 if j%7==0 else 1)
			grove.append([spot.x,spot.y,species,random.randf_range(5.,11.8)])
	# Uneven stands behind the first belt of rocks frame all four approaches.
	var understory=[]
	for j in 1040:
		var spot=Vector2(random.randf_range(50.,311.),random.randf_range(-86.,122.))
		if spot.x>89. and spot.x<269. and spot.y<92.:continue
		if spot.y< -72 and spot.x>93. and spot.x<254.:continue
		if spot.x<99:
			if absf(spot.y)<13 or spot.x>=town_limit(spot.y)-.65:continue
		elif absf(spot.y-43.)<9. or (spot.y>64 and spot.y<92) or absf(spot.y-3.)<4.:continue
		grove.append([spot.x,spot.y,[1,3,1,0][j%4],random.randf_range(6.8,13.)])
		if spot.y< -15 and (spot.x<76 or spot.x>278):
			for n in 3:
				var offset=Vector2.RIGHT.rotated(j*1.37+n*2.12)*(2.9+n*.95)
				understory.append([spot.x+offset.x,spot.y+offset.y,0 if j%4==3 and n==0 else 1,6.3+n*1.55])
	# A low, broken hedge masks the seam where the original village fields end.
	for n in 22:
		var x=49.+n*1.8
		for side in [-1,1]:
			var z=side*(10.8+1.7*sin(x*.4)+.84*sin(x*1.1))
			understory.append([x,z,3 if n%7==0 else 1,5.4+1.85*sin(x*.78+side)])
	grove.append_array(understory)
	# Distant trees on the far bank follow overlapping clumps at the foot
	# of the hills; the visible end of the pier opens onto water.
	for k in range(32):
		var x=102.+k*5.7
		for t in 10:
			var z=97.+6.*sin(x*.086)+random.randf_range(-2.,8.)
			grove.append([x+random.randf_range(-5.,5.),z,0 if k%6==0 else 1,random.randf_range(6.,11.)])
	var clusters={}
	for i in grove.size():
		var entry=grove[i]
		var point=Vector2(entry[0],entry[1])
		var local=i<layout.trees.size()
		if local and (elevation(point)<0 or obstructed(point,.35)):continue
		var height=entry[3]*(1.21 if local else 1.12)
		# Keep the southern hedge on the far side of the lotus reach.
		# Relocate after generating the grove so the town keeps its seed.
		# Only the distant background grove is dressed onto the new ledges.
		if not local and point.x>101. and point.x<281. and point.y>86.:
			var edge:=95.9+1.92*cos(point.x*.157)+2.86*sin(point.x*.114)+1.08*sin(point.x*.562)
			point.y=maxf(point.y,edge+3.49+sin(point.x*3.17))
		if not local and point.x<73. and point.y>7. and point.y<25.:
			var clearing:=smoothstep(44.,49.,point.x)*(1.-smoothstep(68.,73.,point.x))
			point.y=lerpf(point.y,24.+(point.y-8.)*.68,clearing)
			height*=1.-.26*clearing
		var mirror=random.randf()>.5
		var base=ground(point)
		if not local and (point.x>272 or point.x<town_limit(point.y) or point.y>74):
			base=outside_height(point)-1.5
			if point.x>101 and point.x<281 and point.y>87.:base=maxf(base,1.329)
		var key=Vector3i(int(entry[2]),floori(point.x/36.),floori(point.y/36.))
		if not clusters.has(key):clusters[key]=[]
		var basis=Basis.from_scale(Vector3(height*(-1 if mirror else 1),height,1.))
		clusters[key].append(Transform3D(basis,Vector3(point.x,base+height*.478,point.y)))
		if local:
			block(point,Vector2(.38,.38))
			var bed=furnish("Garden",point,random.randf()*2.)
			bed.scale=Vector3.ONE*random.randf_range(.71,1.24)
	# Share the four seasonal materials and cull whole stands in street view.
	var quad=QuadMesh.new()
	for key in clusters:
		var stand=MultiMeshInstance3D.new()
		var batch=MultiMesh.new()
		batch.transform_format=MultiMesh.TRANSFORM_3D
		batch.mesh=quad
		batch.instance_count=clusters[key].size()
		for j in batch.instance_count:batch.set_instance_transform(j,clusters[key][j])
		stand.multimesh=batch
		stand.extra_cull_margin=8.
		stand.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		tree_groups[stand]=textures[key.x]
		add_child(stand)

# Keep outlying trees on the same rolling ground rendered by foothills.gdshader.
# The local, traversable map uses ground() and the existing bridge heights.
func outside_ridges(p:Vector2)->float:
	var waves:=1.2+.39*sin(p.x*.13+cos(p.y*.11))+.41*cos(p.y*.14+sin(p.x*.1))
	return waves+.14*sin(p.x*.304+p.y*.21)*cos(p.y*.278)

func outside_height(p:Vector2)->float:
	var edge:=maxf(maxf(75.-p.x,p.x-270.),maxf(-p.y-74.,p.y-92.))
	var valley:=smoothstep(14.,37.,absf(p.y))*lerpf(smoothstep(24.,40.,absf(p.y)),1.,smoothstep(62.,86.,p.x))
	var river:=1.-smoothstep(3.,6.,absf(p.x-94.+sin(p.y*.12)*1.3))
	var outflow:=1.-smoothstep(3.,7.,absf(p.y-46.+sin(p.x*.13)))
	var estuary:=1.-smoothstep(6.,14.,absf(p.y-41.))
	var cut:=maxf(river,maxf(outflow,estuary)*smoothstep(264.,273.,p.x))
	var h:=7.*smoothstep(31.,46.,-p.y)*smoothstep(99.,128.,p.x)
	h+=16.*smoothstep(0.,44.,edge)*outside_ridges(p)*valley*(1.-cut)
	h-=(smoothstep(94.,101.,p.x)*(1.-smoothstep(270.,273.,p.x)))*2.8*smoothstep(22.,31.,-p.y)*(1.-smoothstep(43.,50.,-p.y))
	var north:=smoothstep(73.,78.,-p.y)*(1.-smoothstep(209.,220.,-p.y))
	h=lerpf(h,-5.,north*smoothstep(96.,105.,p.x)*(1.-smoothstep(243.,252.,p.x)))
	h+=smoothstep(108.,136.,p.y)*smoothstep(97.,109.,p.x)*(13.+outside_ridges(p*.721)*10.)
	h+=smoothstep(312.,343.,p.x)*smoothstep(16.,39.,p.y)*(12.+8.*outside_ridges(p))
	return h-.73

func town_limit(z):
	var r=profile_at(layout.westRiver,z)
	return r.x-r.y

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
				if elevation(spot)<0 or (left==140 and side<0): continue
				if layout.stalls.any(func(stall): return spot.distance_to(Vector2(stall[0],stall[1]))<3):continue
				var light=piece("Lamp",spot,0,ground(spot))
				light.scale=Vector3.ONE*.77
				block(spot,Vector2(.43,.43))
				hearth(spot,2.65)


func furnish(kind,spot,turns=0):
	var radius={"Handcart":Vector2(1.2,1.68),"Teahouse":Vector2(1.09,1.14),"Remedies":Vector2(1.68,.73),"Wine":Vector2(1.06,.92),"Steamer":Vector2(1.35,.77),"Parasol":Vector2(.26,.26),"Cargo":Vector2(1.13,1.35)}
	if radius.has(kind):
		var half=radius[kind]
		block(spot,Vector2(half.y,half.x) if int(turns)%2 else half)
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
	leaf_mesh.size=Vector2(.161,.132)
	var amber=StandardMaterial3D.new()
	amber.albedo_color=Color("e88a32")
	amber.cull_mode=BaseMaterial3D.CULL_DISABLED
	# A curled leaf and its stem read clearly in close-up under the gate.
	var cutout:=Image.create(12,10,false,Image.FORMAT_RGBA8)
	var shape:=["000000010000","000011120000","001112220000","000123332211","011233322110",
		"000122321000","002012221000","010010011000","100000001000","000000000000"]
	var tones:=[Color.TRANSPARENT,Color("a88a69"),Color("e6cb95"),Color("fff1ce")]
	for y in 10:
		for x in 12:cutout.set_pixel(x,y,tones[int(shape[y][x])])
	cutout.generate_mipmaps()
	amber.albedo_texture=ImageTexture.create_from_image(cutout)
	amber.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
	amber.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	amber.alpha_scissor_threshold=.4
	amber.emission_enabled=true
	amber.emission_energy_multiplier=.184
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
	# One moving batch shares the seasonal material of the fallen leaves.
	# Preserve the original sibling indices as seeds for the drift animation.
	_first_leaf=get_child_count()
	_falling.transform_format=MultiMesh.TRANSFORM_3D
	_falling.mesh=leaf_mesh
	var airborne=MultiMeshInstance3D.new()
	airborne.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	airborne.multimesh=_falling
	add_child(airborne)
	leaves.append(airborne)
	var index=0
	for spot in spots:
		for sample in range(40):
			var point=spot+Vector2.RIGHT.rotated(random.randf()*TAU)*random.randf_range(.4,4.4)
			var floor_height=ground(point)
			var rot=Basis(Vector3.UP,random.randf()*PI)*Basis(Vector3.RIGHT,-PI*.5)
			rot=rot.scaled(Vector3.ONE*(.78+.447*absf(sin(index*1.314))))
			batch.set_instance_transform(index,Transform3D(rot,Vector3(point.x,floor_height+.026,point.y)))
			index+=1
			if sample>=5: continue
			_leaf_origins.append(Vector3(point.x,floor_height,point.y))
	_falling.instance_count=_leaf_origins.size()

func dress_districts():
	autumn()
	for point in [Vector2(139,-42),Vector2(160,-42),Vector2(144,-39),Vector2(178,38),Vector2(186,38),Vector2(184.7,70),Vector2(174.5,70),Vector2(194,67)]:
		if elevation(point)<0:continue
		var lamp=piece("Lamp",point,0,ground(point))
		lamp.scale=Vector3.ONE*.68
		block(point,Vector2(.32,.32))
		hearth(point,2.8)
	var goods={
		"Teahouse":[[119.3,.42],[114,7.45],[144,8.6],[171,25],[190,24],[190,30],[225,5],[144,-41.75],[214,-44.3],[175,55]],
		"Wine":[[125.6,-.64],[109,-1.2],[122,8.8],[149,7.8],[159,5.3],[192,28],[204,5],[253,-.7],[117,60],[249,59]],
		"Steamer":[[125.5,1.15],[148,8.27,2],[220,6,2],[175,29,1],[131,60,2],[188,57]],
		"Remedies":[[138,.93],[133,.93],[193,-19,3],[114,25,2],[154,-18],[207,-19],[229,-4],[206,34]],
		"Parasol":[[118.83,-.04],[126.86,1.1],[142.69,9.27],[171,25],[191.2,24],[188.52,30],[175,27],[130,60],[221.84,5],[189.4,57],[172,55]],
		"Handcart":[[104,11],[116,-10.5,1],[154,8.9],[156,-15,1],[207,22,1],[217,-16],[215,59,1],[153,66,1],[176,66],[193,60,1],[252,58,1],[122,58],[125,-49],[111,-37,1],[249,26,1],[231,-29,1]],
		"Cargo":[[142,32],[121,67],[156,68],[210,55],[246,67],[226,61],[145,-9],[106,-22],[203,13],[251,-15],[246,-29],[156,-31],[225,28],[106,29],[118,-30],[113,-55],[167,-56],[231,-50],[239,-53],[191,-21],[169,69],[175,68],[188,67],[195,66],[232,58],[238,58],[144,56],[116,-1],[211,-2],[206,7]]
	}
	for kind in goods:
		for site in goods[kind]:
			var point=Vector2(site[0],site[1])
			if elevation(point)<0 or obstructed(point,.27):continue
			furnish(kind,point,site[2] if site.size()>2 else 0)
	var index=0
	for house in layout.houses:
		var turn=house[2]
		var center=Vector2(house[0],house[1])
		var forward=Vector2.DOWN.rotated(-turn*PI*.5)
		var across=Vector2.RIGHT.rotated(-turn*PI*.5)
		var width=layout.widths[int(house[3])]
		var side=1 if index%2 else -1
		if index in [0,1,2,4,5,7,11,13,15,30,32,43,44,46,52,56,58,59,62,63] or index%3==1:
			var shade=center+forward*2.82+across*side*(width*.27)
			var awning=furnish("Awning"+str((index+3)%4),shade,turn)
			awning.position.y=ground(center)
			hearth(center+forward*3.45-across*side*2.46,2.13)
		for offset in [-1,1]:
			var plot=center+across*(width*.5+.54)*offset-forward*1.2
			if elevation(plot)>=0:furnish("Garden",plot,turn+1)
		furnish("Garden",center-forward*3.25+across*side*1.62,turn)
		if index%3==0:
			furnish("Garden",center+forward*3.28-across*side*2.4,turn)
		index+=1
	for spot in [Vector2(112,0),Vector2(123,-1),Vector2(136,.3),Vector2(181,-2),Vector2(182,32),Vector2(181,61),Vector2(174,9),Vector2(190,9),Vector2(174,-4),Vector2(190,-4)]:
		hearth(spot,2.8)
	for index_light in 8:
		var light=OmniLight3D.new()
		light.omni_range=3.2
		light.light_color=Color("ffb344")
		light.position=Vector3(182+7*cos(index_light*PI*.25),3.49,-10+7*sin(index_light*PI*.25))
		light.visible=false
		add_child(light)
		lamps.append(light)

# Pixel characters are unshaded by design. Sample the same light field as the
# paving so they pick up lantern colour without losing their drawn outlines.
func sprite_light(point:Vector2,weather)->Color:
	var uv=((point-Vector2(75,-74))*4.).clamp(Vector2.ZERO,Vector2(798,598))
	var x=floori(uv.x)
	var y=floori(uv.y)
	var a=light_field.get_pixel(x,y).lerp(light_field.get_pixel(x+1,y),uv.x-x)
	var b=light_field.get_pixel(x,y+1).lerp(light_field.get_pixel(x+1,y+1),uv.x-x)
	var shade=a.lerp(b,uv.y-y)
	var daylight=Color.WHITE.lerp(Color(.78,.82,.89),clampf(.58*shade.r+.42*shade.g+.56*weather.air.x,0.,1.))
	var lamp=Color(.63,.713,.91).lerp(Color(1.,.858,.692),shade.b)
	return daylight.lerp(Color(1.,.875,.766),weather.twilight*.48).lerp(lamp,weather.darkness)

# Static obstacles only. Index the same padded boxes as the ray test, after
# the façades and quays have finished updating their bounds.
const SIGHT_MARGIN = .95

func _index_sight():
	for row in obstacles:
		var bounds:AABB=row[1].grow(SIGHT_MARGIN)
		var low=key_for(Vector2(bounds.position.x,bounds.position.z))
		var high=key_for(Vector2(bounds.end.x,bounds.end.z))
		for x in range(low.x,high.x+1):
			for z in range(low.y,high.y+1):
				var cell=Vector2i(x,z)
				if not _sight_cells.has(cell):_sight_cells[cell]=[]
				_sight_cells[cell].append(row)

func _select_sight(eye:Vector3,focus:Vector3,overview:bool):
	var window:=Rect2i()
	if not overview:
		var a:Vector2i=key_for(Vector2(eye.x,eye.z))
		var b:Vector2i=key_for(Vector2(focus.x,focus.z))
		window=Rect2i(a.min(b),(a-b).abs()+Vector2i.ONE)
	if window==_sight_window:return
	_sight_window=window
	# An object leaving the ray still needs to finish fading back in.
	var next:Dictionary={}
	for node in sight.states:next[node]=_sight_candidates[node]
	for x in range(window.position.x,window.end.x):
		for z in range(window.position.y,window.end.y):
			for row in _sight_cells.get(Vector2i(x,z),[]):
				next[row[0]]=row[1]
	_sight_candidates=next

func check_sight(eye,feet,overview,delta,snap):
	if wide_view!=overview or last_center.distance_squared_to(feet)>4:
		last_center=feet
		wide_view=overview
		for detail in additions: detail.visible=overview or detail.position.distance_squared_to(feet)<1849
	if litter.visible:
		for i in _leaf_origins.size():
			var seed_index:=_first_leaf+i
			var phase=fposmod(town_clock*.143+seed_index*.618,1.)
			var drift=Vector3(sin(town_clock*1.81+seed_index)*.64+phase*1.43,5.4*(1.-phase),cos(phase*8.+seed_index)*.63)
			var spin=Basis.from_euler(Vector3(town_clock*2.45+seed_index,phase*TAU,phase*11.0))
			_falling.set_instance_transform(i,Transform3D(spin,_leaf_origins[i]+drift))
	if _painted_night!=night:
		for surface in paints: surface.set_shader_parameter("night",night)
		_painted_night=night
	for lantern in lamps:
		lantern.visible=(night>.09 if overview else lantern.position.distance_squared_to(feet)<370)
		if lantern.visible:
			lantern.light_energy=(.12+night*(2.45+.26*sin(lantern.position.x*3.)+.07*sin(town_clock*3.+lantern.position.x)))*(2.61 if overview else 1.)
	var focus=feet+Vector3.UP*.93
	_select_sight(eye,focus,overview)
	for node in _sight_candidates:
		var bounds:AABB=_sight_candidates[node]
		var covered=not overview and bounds.grow(SIGHT_MARGIN).intersects_segment(eye,focus)!=null
		if covered and node.name.begins_with("House"):
			# A world-aligned box includes empty space beside rotated gables.
			# Check the roof and the wall in the house's own coordinate system.
			var local_box=node.get_aabb()
			local_box.size.y-=1.0
			covered=local_box.grow(.3).intersects_segment(node.to_local(eye),node.to_local(focus))!=null
		elif covered and bounds.size.y<6.:
			covered=node.get_aabb().grow(.17).intersects_segment(node.to_local(eye),node.to_local(focus))!=null
		if covered and node.name.begins_with("WestGate"):
			# Looking straight down a bay leaves the eaves intact. Looking
			# sideways through a post or lintel must still reveal the figure.
			covered=_blocked_bay(node,eye,feet)
		sight.building(node,bounds,eye,focus,covered,delta,snap)

func _blocked_bay(portal:MeshInstance3D,eye:Vector3,feet:Vector3)->bool:
	var camera:=portal.to_local(eye)
	var sole:=portal.to_local(feet)
	var skull:=sole+Vector3.UP*1.73
	# Test the upper bound of each post and the entire curved lower fascia
	# conservatively, allowing enough time for the short dissolve on approach.
	for x in [-4.19,-2.15,2.15,4.19]:
		var column:=AABB(Vector3(x-.658,-.18,-.666),Vector3(1.316,4.65,1.332))
		if column.intersects_segment(camera,sole)!=null or column.intersects_segment(camera,skull)!=null:return true
	for x in [-3.46,3.46]:
		var low:=AABB(Vector3(x-1.61,2.372,-1.552),Vector3(3.22,2.998,3.104))
		if low.intersects_segment(camera,skull)!=null:return true
	var high:=AABB(Vector3(-2.961,3.54,-1.962),Vector3(5.922,3.42,3.924))
	return high.intersects_segment(camera,skull)!=null

func step(delta,left):
	# main.update_view owns visibility, including when a shop is open.
	# Setting it here too toggled the entire town twice per indoor frame.
	if left<=49:return
	town_clock+=delta
	if not visible:return
	orb.position.y=38.65+sin(town_clock*1.7)*.32
	for row in boats:
		var boat=row[0]
		boat.position=row[1]+Vector3(0,.032*sin(town_clock*1.45+row[1].x),0)
		boat.rotation.x=.036*sin(town_clock*1.28+row[1].x)

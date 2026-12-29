extends Node3D
## Visual replacement. None of these resources install collision shapes.
## Gameplay coordinates stay in hero.gd, Qinghe/Paths and the Luoxia heightfield.
var parts:Dictionary={}
var finishes:Dictionary={}
var cut_amount:=0.
var near_home:=true
var clay:=false
const Mist=preload("res://yunxiu/atmosphere.gd")
const Plants=preload("res://yunxiu/botany.gd")
var mist:Mist
var plants:Plants
const Weather=preload("res://yunxiu/precipitation.gd")
var weather:Weather
var model:Node3D
var harvest:Node3D
var quay:Node3D
var banks:Node3D
var horizon:Node3D
var conifers:=preload("res://yunxiu/summit_grove.gd").new()
var hiking:Node3D
var stats:Dictionary={}

func model_source(zone:String)->Node3D:
	# The neutral GLB is kept beside the review plates, outside the runtime pack.
	if clay and OS.has_feature("editor"):
		var path:=OS.get_environment("LOCALAPPDATA_QX").path_join("中性模型").path_join(zone+".glb")
		var doc:=GLTFDocument.new()
		var state:=GLTFState.new()
		if doc.append_from_file(path,state)==OK:return doc.generate_scene(state)
	var source:PackedScene=load("res://models/"+zone+".glb")
	return source.instantiate()

func mount(zone:String)->Node3D:
	var mesh_root:=model_source("yunxiu_"+zone)
	add_child(mesh_root)
	var original:=parts.size()
	for piece:MeshInstance3D in mesh_root.find_children("*","MeshInstance3D",true,false):
		assert(not parts.has(str(piece.name)),"Duplicate scenery name "+str(piece.name))
		parts[str(piece.name)]=piece
		piece.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	stats[zone]=parts.size()-original
	return mesh_root

func bind(game)->void:
	name="Yunxiu"
	game.land.add_child(self)
	clay=game.film.inspector=="clay"
	model=mount("village")
	harvest=mount("harvest")
	quay=mount("quay")
	banks=mount("embankment")
	horizon=mount("horizon")
	horizon.add_child(conifers)
	if not clay:conifers.build()
	hiking=mount("hiking")
	game.scenery.rotor=parts.Harvest_Sails
	for batch in game.land.get_node("Village").get_children():
		var i=int(str(batch.name).trim_prefix("Batch"))
		if (i>=218 and i<=238) or i in [246,247,248,315] or i<=159 or (i>=173 and i<=185) or i in [196,197,202,214,215,216,217,249,250,251]:batch.hide()
	for group in ["Roof","Home","Mill"]:game.land.get_node(group).hide()
	plants=Plants.new()
	mist=Mist.new()
	add_child(plants)
	plants.plant(game)
	add_child(mist)
	mist.bind()
	if not clay:
		decorate(game)
		if DisplayServer.get_name()!="headless":
			weather=Weather.new()
			add_child(weather)
			weather.bind()

func shutters(game,requested:bool,dt:float,snap:bool)->void:
	if not near_home:return
	var base:Vector3=game.hero.global_position
	var cam:Camera3D=game.camera
	var blocked:=not requested
	if requested and base.distance_squared_to(Vector3(-4.,0.,-2.))<215.:
		var aabb:=AABB(Vector3(-7.47,2.39,-4.98),Vector3(6.94,1.88,6.13))
		for offset in [.32,1.44]:
			if aabb.intersects_segment(base+Vector3.UP*offset,cam.global_position)!=null:
				blocked=true
				break
	cut_amount=float(blocked) if snap else move_toward(cut_amount,float(blocked),dt*(4.5 if blocked else 3.2))
	for key in ["Home_Roof","Home_Eaves","Home_Screen"]:
		parts[key].visible=cut_amount<.999

func update(game,dt:float,snap:bool,show_roof:bool)->void:
	var p:Vector3=game.hero.position
	harvest.visible=(p.x<127. or game.overview) and not game.shop.visible and (not game.on_ridge or game.overview)
	hiking.visible=(game.overview or (p.x>95. and p.z< -21.)) and not game.shop.visible
	horizon.visible=not game.shop.visible
	banks.visible=game.town.visible and (game.overview or p.z> -124.)
	quay.visible=(game.overview or (game.in_town and p.z>10.)) and not game.shop.visible
	near_home=p.x<63. and not game.shop.visible
	model.visible=(game.overview or (p.x<119. and not game.on_ridge)) and not game.shop.visible
	if near_home:
		parts.Creek_Scoops.rotation.z=-game.clock*.35
		shutters(game,show_roof,dt,snap)
	if not clay:climate(game,p)
	mist.adjust(game,game.film)
	if weather:weather.follow(game)

const MaterialKit=preload("res://yunxiu/kit/surface_kit.gd")
const WRAP=preload("res://yunxiu/finish.gdshader")
const TYPES={"Tile":1,"SilkLamp":2,"Window":3,"Bronze":4,"Slab":5,"Slate":5,"Shale":5,"Ashlar":5,"Fieldstone":5,"Silk":6,"Chalk":7}
const FOLD=["Home_Roof","Home_Eaves","Home_Screen"]
const VILLAGE_TRAILS=[
	[[-10.,2.98],[-7.19,3.21],[-4.,2.72],[-1.3,2.99],[.26,3.]],
	[[-4.,.78],[-4.,2.72],[-3.23,5.17],[-3.47,8.49]],
	[[-2.6,2.76],[-1.26,1.29],[.36,.69]],
	[[6.74,3.],[10.68,3.15],[13.51,2.84],[16.32,3.04],[21.18,3.]],
	[[8.52,3.],[8.111,1.38],[8.28,-1.31],[9.36,-4.85]],
	[[13.54,2.76],[13.62,.83]],[[13.74,2.91],[13.43,5.28],[14.28,7.4]]
]
const FIELD_TRAILS=[
	[[17.5,3.],[25.79,3.],[33.,3.03],[42.47,2.86],[49.61,3.],[62.5,3.15],[74.,2.86],[81.9,3.],[88.988,3.]],
	[[25.8,2.48],[25.8,-.84],[25.88,-6.14],[29.42,-6.15]],
	[[46.46,2.82],[46.46,-.84],[46.37,-6.18],[42.11,-6.15]],
	[[49.66,3.56],[49.66,6.72],[49.647,8.82],[50.65,8.82]],
	[[66.5,3.54],[66.5,6.62],[66.53,11.85],[63.31,11.85]]
]
const LOCAL_LIGHTS=[
	[172.307,10.237,-91.,3.7,.792],[175.693,10.237,-91.,3.7,.792],
	[172.307,11.592,-99.,4.164,1.126],[175.693,11.592,-99.,4.164,1.126],
	[172.307,10.237,-107.,3.7,.792],[175.693,10.237,-107.,3.7,.792],
	[125.37,20.642,-134.646,3.34,.783],[143.63,20.642,-134.646,3.34,.783],
	[125.37,20.642,-131.354,3.34,.783],[143.63,20.642,-131.354,3.34,.783],
	[130.32,20.642,-134.646,5.06,1.286],[138.68,20.642,-134.646,5.06,1.286],
	[89.,1.522,.66,3.17,.64],[89.,1.522,5.34,3.17,.64],[99.,1.522,.66,3.17,.64],[99.,1.522,5.34,3.17,.64],
	[179.41,1.522,40.86,3.31,.771],[184.59,1.522,40.86,3.31,.771],
	[179.41,2.881,48.,3.31,.771],[184.59,2.881,48.,3.31,.771],
	[179.41,1.522,55.14,3.31,.771],[184.59,1.522,55.14,3.31,.771],
	[132.918,1.329,40.419,3.04,.613],[137.082,1.329,40.419,3.04,.613],
	[132.918,1.329,51.581,3.04,.613],[137.082,1.329,51.581,3.04,.613],
	[232.442,2.802,40.2,4.23,.85],[237.558,2.802,40.2,4.23,.85],
	[232.442,2.802,45.,4.23,.878],[237.558,2.802,45.,4.23,.877],
	[232.442,2.802,49.8,4.23,.85],[237.558,2.802,49.8,4.23,.85],
	[171.584,3.003,77.71,4.49,.881],[180.414,3.343,77.71,4.48,.897],
	[183.586,3.343,77.71,4.48,.897],[192.416,3.003,77.71,4.49,.881],
	[175.311,3.073,77.71,4.12,.763],[188.646,3.074,77.71,4.12,.748],
	[179.268,1.952,81.55,3.297,.974],[184.732,1.952,81.55,3.297,.974],
	[170.19,1.237,72.183,3.04,.678],[193.732,1.237,70.716,3.04,.647],
	[180.27,1.237,73.619,3.04,.658],[183.76,1.237,73.57,3.04,.64],
	[-5.123,1.025,4.931,2.94,.89],[7.654,.86,4.671,2.835,.76],[9.681,.88,.966,2.77,.78],[-7.14,.934,1.352,2.45,.72],
	[-6.063,2.128,.74,2.86,.91],[-1.937,2.128,.74,2.93,.97],
	[.561,1.221,2.08,2.76,.69],[6.44,1.221,2.08,2.76,.69],
	[12.852,1.813,.97,2.69,.71],[-3.09,1.84,-3.,2.54,.65],
	[71.38,2.09,.518,3.406,.763],[74.421,2.09,.678,3.406,.763],
	[54.411,1.698,7.97,2.32,.43],[63.49,1.39,12.802,2.32,.43]
]
var ground:Array[ShaderMaterial]=[]
var light_points:Array[OmniLight3D]=[]
var lights_gain:Dictionary={}
var flat_pass:=false

func road(country:bool)->ShaderMaterial:
	var tile:=MaterialKit.ground(preload("res://yunxiu/swatch/Grass.png"),FIELD_TRAILS if country else VILLAGE_TRAILS,{
		"earth_map":preload("res://yunxiu/swatch/Earth.png"),"stone_map":preload("res://yunxiu/swatch/Ashlar.png"),
		"tile_m":4.39,"pixels_m":32.,"wear":.98,"path_width":2.56 if country else 1.43,
		"wheel_marks":.247 if country else .047,"worn":Color("c1a076"),"village":not country,
		"flat_pass":flat_pass,"tint":Color.WHITE})
	ground.append(tile)
	return tile

func decorate(game)->void:
	flat_pass=game.film.inspector=="flat"
	var trail:=road(false)
	var field:=road(true)
	var ramp:=field.duplicate() as ShaderMaterial
	ramp.set_shader_parameter("approach",true)
	game.town.western_grade.material_override=ramp
	ground.append(ramp)
	fit_materials(trail,field)
	for gate in game.town.layout.gates:
		var center:=Vector2(gate[0],gate[1])
		var along:=Vector2.RIGHT.rotated(-float(gate[2])*PI*.5)
		for s in [-1,1]:
			var q:Vector2=center+along*3.14*s
			place_lamp(Vector3(q.x,game.town.ground(q)+2.97,q.y),4.9,1.144)
	for row in LOCAL_LIGHTS:
		place_lamp(Vector3(row[0],row[1],row[2]),row[3],row[4])

func bind_ridge_preview()->void:
	name="Scenery"
	clay=OS.get_environment("QX_MATERIALS")=="clay"
	flat_pass=OS.get_environment("QX_MATERIALS")=="flat"
	horizon=mount("horizon")
	horizon.add_child(conifers)
	if not clay:conifers.build()
	hiking=mount("hiking")
	if not clay:fit_materials()

func fit_materials(trail:ShaderMaterial=null,field:ShaderMaterial=null)->void:
	for k in parts:
		var mesh:MeshInstance3D=parts[k]
		for i in mesh.mesh.get_surface_count():
			var mat:StandardMaterial3D=mesh.mesh.surface_get_material(i)
			var sample:=mat.resource_name.trim_prefix("Yx_")
			if trail and (sample=="Grass" or (k=="Path_Rises" and sample=="Earth")):
				mesh.set_surface_override_material(i,field if k in ["Path_Banks","Path_Rises"] else trail)
			else:
				mesh.set_surface_override_material(i,finish(sample,k))

func finish(sample:String,unit:String)->ShaderMaterial:
	var fold:=unit in FOLD
	var inner:=unit in ["Home_Furnishings","Home_Platform","Home_Walls"]
	var soften:=unit.begins_with("Break_") or unit.begins_with("Banks_Pier") or unit in ["Cliff_Dial","Lost_Span_1","Lost_Span_2","Lake_Arch","Rain_Passage","Gorge_Cliff","Lost_Plaque"] or unit.begins_with("Flight_") or unit.begins_with("Outcrop_") or unit in ["Wharf_Lanterns","Wharf_Rails","Wharf_Shoal"] or unit in ["Autumn_Wagon","Autumn_Posts"] or unit.begins_with("Wangshan_") or unit.begins_with("Harvest_") or unit in ["Lotus_Gangway","Home_Walls","East_Spring","West_Indigo","Home_Veranda","Home_Furnishings"]
	var skyline:=unit.begins_with("Shelf_") or unit.begins_with("Ridge_") or unit.begins_with("Clumps_") or unit.begins_with("Southern_Water")
	var key:=[sample,fold,inner,soften,skyline]
	if finishes.has(key):return finishes[key]
	var m:=ShaderMaterial.new()
	m.shader=WRAP
	m.set_shader_parameter("grain",load("res://yunxiu/swatch/"+sample+".png"))
	m.set_shader_parameter("surface",TYPES.get(sample,0))
	m.set_shader_parameter("indoors",inner)
	m.set_shader_parameter("skyline",skyline)
	m.set_shader_parameter("soften",soften)
	m.set_shader_parameter("flat_pass",flat_pass)
	finishes[key]=m
	return m

func place_lamp(spot:Vector3,radius:float,watts:float)->void:
	var light:=OmniLight3D.new()
	light.position=spot
	light.omni_range=radius
	light.omni_attenuation=1.12
	light.light_specular=.09
	light.light_volumetric_fog_energy=3.4
	light.light_energy=watts
	light.visible=false
	add_child(light)
	lights_gain[light]=watts
	light_points.append(light)

func climate(game,p:Vector3)->void:
	var w=game.world_time
	var night:float=game.town.night
	var season:=Vector4(w.snow,w.wet,night,maxf(w.spring,w.summer))
	shade(season,p,game.film.lamp_gain)
	for light in light_points:
		var falloff:=1.-smoothstep(27.,36.,p.distance_to(light.position))
		if game.overview:
			falloff=1.637 if night>.11 and light.position.x>80. else 0.
		light.visible=not flat_pass and not game.shop.visible and falloff>0.
		if light.visible:
			light.light_color=game.film.lamp_color
			light.light_energy=lights_gain[light]*game.film.lamp_gain*falloff*(.92+.543*night+.024*sin(game.clock*3.+light.position.x))

func shade(season:Vector4,p:Vector3,gain:float)->void:
	conifers.shade(season)
	for m in ground:m.set_shader_parameter("season",season)
	for key in finishes:
		var m:ShaderMaterial=finishes[key]
		m.set_shader_parameter("season",season)
		if key[1]:m.set_shader_parameter("removal",cut_amount)
		if key[3]:m.set_shader_parameter("focus",p+Vector3.UP*.866)
		if key[0]=="SilkLamp":m.set_shader_parameter("power",gain)

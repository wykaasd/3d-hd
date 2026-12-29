extends Node3D

var blade = Node3D.new()
var arc = MeshInstance3D.new()
var light = OmniLight3D.new()
var halos := []
var sparks := []
var rings := []
var mist := []
var scene
var charge = Node3D.new()
var glow: StandardMaterial3D
var ember: StandardMaterial3D

func unlit(tint,additive=false):
	var paint = StandardMaterial3D.new()
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.albedo_color = Color(tint)
	paint.cull_mode = BaseMaterial3D.CULL_DISABLED
	if additive:
		paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		paint.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	return paint

func plate(coords, depth, paint):
	var points := PackedVector3Array()
	for point in coords:
		points.push_back(Vector3(point.x,point.y,depth))
	var surface = SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for index in Geometry2D.triangulate_polygon(coords):
		surface.add_vertex(points[index])
	surface.generate_normals()
	scene.piece(blade,surface.commit(),Vector3.ZERO,paint)

func strip(points,depth,paint):
	var path = PackedVector2Array()
	for point in points:
		path.push_back(Vector2(point[0],point[1]))
	for index in range(points.size()-1,-1,-1):
		if points[index][1]>0.0:
			path.push_back(Vector2(points[index][0],-points[index][1]))
	plate(path,depth,paint)

func craft(world):
	scene = world
	add_child(blade)
	add_child(arc)
	add_child(charge)
	add_child(light)
	light.light_color = Color("52fcfc")
	light.omni_range = 4
	light.shadow_enabled = false
	glow = unlit("66fff783",true)
	ember = unlit("fff6af")
	var gold = unlit("f9bb59")
	var dark = unlit("133144")
	var white = unlit("edfff6")
	var jade = unlit("0d848f")
	strip([[0,.205],[.32,.285],[.67,.25],[4.49,.152],[5.6,0]],.021,white)
	strip([[0,.177],[.32,.253],[.67,.214],[4.45,.123],[5.33,0]],.03,jade)
	strip([[0,.142],[.32,.197],[.69,.154],[4.41,.07],[5.1,0]],.04,dark)
	strip([[0,.054],[4.4,.016],[5.25,0]],.05,glow)
	strip([[.31,.09],[.61,.113],[1.54,0]],.06,gold)
	strip([[.35,.06],[.61,.077],[1.29,0]],.07,dark)
	strip([[.5,.02],[.69,.036],[3.95,0]],.08,white)
	for index in range(6):
		var center = 1.65+index*.39
		var width = .089-index*.007
		strip([[center-.13,0],[center,width],[center+.13,0]],.09,gold)
		strip([[center-.104,0],[center,width*.71],[center+.104,0]],.097,dark)
		strip([[center-.04,0],[center,.023],[center+.04,0]],.1,white)
	for side in [-1,1]:
		var points = PackedVector2Array()
		for corner in [[-.17,.03],[-.32,.42],[.29,.78],[.15,.55],[.68,.49],[.38,.31],[.46,.16],[.11,.03]]:
			points.push_back(Vector2(corner[0],corner[1]*side))
		plate(points,.11,gold)
		var inset = PackedVector2Array()
		for point in points:
			inset.push_back(point.lerp(Vector2(.028,.36*side),.265))
		plate(inset,.12,dark)
		scene.block(blade,Vector3(.117,.40*side,.14),Vector3(.34,.033,.022),gold).rotation.z = side*.52
	scene.post(blade,Vector3(-.763,0,0),.081,1.35,"132839").rotation.z = PI/2
	for index in range(11):
		scene.post(blade,Vector3(-.278-index*.105,0,0),.088,.03,gold).rotation.z = PI/2
	for center in [0,-1.42]:
		var size = .312 if center==0 else .16
		for layer in range(4):
			scene.post(blade,Vector3(center,0,.153+layer*.013),size*(1-layer*.247),.065,[gold,dark,jade,white][layer],1,4).rotation.x = PI/2
	var aura = ShaderMaterial.new()
	aura.shader = Shader.new()
	aura.shader.code = """
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled;
void fragment(){
	float edge=abs(UV.y-.5)*2.;
	float shade=pow(1.-edge,3.8)*smoothstep(.0,.14,UV.x)*(1.-smoothstep(.68,1.,UV.x));
	ALBEDO=vec3(.04,.92,1.);
	ALPHA=shade;
}"""
	var veil = QuadMesh.new()
	veil.size = Vector2(7.3,2.2)
	halos.append(scene.piece(blade,veil,Vector3(2.2,0,-.05),aura))
	var smoke = ShaderMaterial.new()
	smoke.shader = Shader.new()
	smoke.shader.code = """
shader_type spatial;
render_mode unshaded, cull_disabled;
void fragment(){
	ALBEDO=vec3(.81,.697,.49);
	ALPHA=.34*(1.-smoothstep(.04,.5,length(UV-.5)));
}"""
	for index in range(24):
		var puff = QuadMesh.new()
		puff.size = Vector2(1.7,1.04)
		mist.append(scene.piece(self,puff,Vector3.ZERO,smoke))
	arc.mesh = ImmediateMesh.new()
	arc.material_override = unlit("ffffff",true)
	arc.material_override.vertex_color_use_as_albedo = true
	for index in range(3):
		var circle = scene.hoop(self,Vector3.ZERO,1,.021,glow if index!=1 else unlit("fff6bf99",true))
		rings.append(circle)
	for index in range(96):
		var shard = scene.block(self,Vector3.ZERO,Vector3.ONE,["776659","504035",gold,ember,glow,white][index%6])
		shard.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		sparks.append(shard)
	for index in range(40):
		var seedling = scene.block(charge,Vector3.ZERO,Vector3(.018,.126,.018),glow if index%3 else ember)
		seedling.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func trail(fall, amount):
	arc.mesh.clear_surfaces()
	if amount < .01 or fall<.01:
		return
	for band in range(3):
		arc.mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		for step in range(35):
			var ratio = step/34.0
			var angle = deg_to_rad(15-60*fall*(1-ratio))
			var axis = Vector3(cos(angle),sin(angle),0)
			var strength = amount*pow(1-ratio,1.8)
			var radius = 5.57-band*.3
			arc.mesh.surface_set_color(Color(.15,.95,1,strength*(.92 if band else .56)))
			arc.mesh.surface_add_vertex(axis*radius)
			arc.mesh.surface_set_color(Color(.01,.38,.47,strength*.05))
			arc.mesh.surface_add_vertex(axis*(.24 if band==0 else radius-.052))
		arc.mesh.surface_end()

func update_sword(tick, enabled):
	blade.visible = tick>.42 and tick<3.56
	charge.visible = enabled and tick>.26 and tick<2.59
	var gather = smoothstep(.42,1.34,tick)
	var grow = smoothstep(1.05,2.15,tick)
	var fall = smoothstep(2.375,2.68,tick)
	var fade = smoothstep(3.03,3.56,tick)
	var size = (.194*smoothstep(.42,.87,tick)+.806*grow)*(1-fade)
	blade.scale = Vector3.ONE*maxf(.0001,size)
	blade.position = Vector3(-2.85,1.14,-.23).lerp(Vector3(-2.35,3.27,0),gather)
	blade.position.y += grow*.86-fall*.265+.045*sin(tick*5)
	blade.rotation.z = deg_to_rad(86-51*gather-20*grow-60*fall)
	blade.rotation.x = -.19
	arc.position = blade.position
	for halo in halos:
		halo.visible = enabled
	arc.visible = enabled
	trail(fall,1-smoothstep(2.67,2.935,tick) if enabled else 0)
	for index in charge.get_child_count():
		var seedling = charge.get_child(index)
		var ratio = fposmod(index*.547+tick*.786,1)
		var radius = (.45+grow*1.15)*(1-ratio*.85)
		seedling.position = Vector3(-2.42+radius*sin(index*7+ratio*4),.04+ratio*blade.position.y,radius*cos(index*7+ratio*4))
		seedling.scale = Vector3.ONE*maxf(.001,sin(ratio*PI))
	light.position = blade.position+Vector3.RIGHT*1.52*size
	light.light_energy = size*2.82 if enabled else 0.0

func impact(age,kind,enabled):
	var magic = kind==3
	var power = 1.0 if magic else (.58 if kind==2 else .39)
	var life = .88 if magic else .28
	var active = enabled and age>=0 and age<life
	var point = Vector3(1.44,.036,0) if magic else Vector3(.35,1.05,.07)
	for index in mist.size():
		var puff = mist[index]
		puff.visible = active and magic
		if puff.visible:
			var angle = index*2.4
			var ratio = age/life
			var spread = 3.12*sqrt(ratio)*(.72+.28*cos(index*1.3))
			puff.position = point+Vector3(cos(angle)*spread,ratio*(.42+.21*sin(index*2.5)),sin(angle)*spread)
			puff.scale = Vector3.ONE*maxf(.001,sin(PI*sqrt(ratio)))
			puff.rotation.x = -.38
	for index in rings.size():
		var ripple = rings[index]
		ripple.visible = active and (magic or index==0)
		if ripple.visible:
			var radius = .045+power*(1-pow(1-age/life,3))*(3.58-index*.55)
			ripple.position = point+Vector3.UP*index*.015
			ripple.rotation.z = 0 if magic else 1.2
			ripple.scale = Vector3(radius if magic else radius*.53,maxf(.001,1-age/life),radius)
			ripple.visible = age<life*(.67-index*.11)
	for index in sparks.size():
		var shard = sparks[index]
		shard.visible = active and (magic or index<33 and index%6>1)
		if not shard.visible:
			continue
		var ratio = age/life
		var angle = index*2.4
		var spread = .17+ratio*(2+fposmod(index*1.357,2.9))*power
		var direction = Vector3(cos(angle),sin(index*1.65),sin(angle)*.41)
		if magic:
			direction = Vector3(cos(angle),1.6*(1-ratio)-.32,sin(angle)*.61)
		shard.position = point+direction*spread
		shard.look_at(to_global(shard.position+direction))
		var width = (.132 if index%6<2 else .031)*power*maxf(.001,1-ratio)
		shard.scale = Vector3(width,width,width*(1.51 if index%6<2 else 5.36))
		if index%6<2:
			shard.rotation.x += age*6
	if magic and active:
		light.position = point+Vector3.UP
		light.light_energy = 7.2*pow(1-age/life,3)

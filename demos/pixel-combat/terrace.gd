extends Node3D

var cache := {}
var dummy := Node3D.new()
var leaves := []
var contact := []
var rng := RandomNumberGenerator.new()

func material(tint):
	if tint is Material:
		return tint
	if not cache.has(tint):
		var paint = StandardMaterial3D.new()
		paint.albedo_color = Color(tint)
		paint.roughness = .82
		cache[tint] = paint
	return cache[tint]

func piece(parent, mesh, location, tint):
	var item = MeshInstance3D.new()
	item.mesh = mesh
	item.material_override = material(tint)
	item.position = location
	parent.add_child(item)
	return item

func block(parent, location, dims, tint):
	var shape = BoxMesh.new()
	shape.size = dims
	return piece(parent,shape,location,tint)

func post(parent, location, radius, height, tint, top=1.0, sides=24):
	var shape = CylinderMesh.new()
	shape.radial_segments = sides
	shape.rings = 1
	shape.top_radius = radius*top
	shape.bottom_radius = radius
	shape.height = height
	return piece(parent,shape,location,tint)

func hoop(parent,location,radius,width,tint):
	var shape = TorusMesh.new()
	shape.inner_radius = radius-width*.5
	shape.outer_radius = radius+width*.5
	shape.rings = 96
	shape.ring_segments = 6
	return piece(parent,shape,location,tint)

func tree(kind, location, height, flip=false):
	var sprite = Sprite3D.new()
	sprite.texture = load("res://"+kind+".webp")
	sprite.pixel_size = height/sprite.texture.get_height()
	sprite.position = location+Vector3.UP*height*.5
	sprite.flip_h = flip
	sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	sprite.alpha_scissor_threshold = .38
	sprite.modulate = Color(.86,.82,.76)
	add_child(sprite)

func lantern(location):
	var stand = Node3D.new()
	add_child(stand)
	stand.position = location
	post(stand,Vector3.UP*.14,.25,.28,"4b4640",.7,6)
	post(stand,Vector3.UP*.36,.112,.35,"53493d",1,6)
	post(stand,Vector3.UP*.54,.17,.096,"342e2c",1.55,6)
	var lit = material("ffbd59")
	lit.emission_enabled = true
	lit.emission = Color("ff8f20")
	post(stand,Vector3.UP*.752,.155,.34,lit,1,6)
	for index in range(6):
		var offset = Vector3(.15,.75,0).rotated(Vector3.UP,index*PI/3)
		block(stand,offset,Vector3(.034,.36,.034),"41251c")
	post(stand,Vector3.UP*.986,.328,.176,"302e2a",.24,6)
	post(stand,Vector3.UP*1.13,.077,.163,"95642c",.13,6)
	var light = OmniLight3D.new()
	light.light_color = Color("ff9c45")
	light.omni_range = 1.8
	light.light_energy = 1.8
	light.position.y = .77
	stand.add_child(light)

func target():
	add_child(dummy)
	dummy.position.x = .505
	post(self,Vector3(.505,.055,0),.262,.11,"383536",.87,8)
	post(self,Vector3(.505,.116,0),.198,.038,"a5753f",1,8)
	post(dummy,Vector3.UP*.821,.137,1.47,"7e4428",.92)
	post(dummy,Vector3.UP*1.554,.119,.01,"ce8b4f")
	for index in range(28):
		var offset = Vector3(.129,.8,0).rotated(Vector3.UP,TAU*index/28)
		post(dummy,offset,.007,rng.randf_range(1.27,1.47),["8e5530","62331d","553225"][index%3],.38,5)
	for level in [.26,.805,1.29,1.479]:
		post(dummy,Vector3.UP*level,.142,.059,"48241b")
		for side in [-1,1]:
			post(dummy,Vector3.UP*(level+.027*side),.144,.011,"cc9246")
	post(dummy,Vector3.UP*1.037,.153,.401,"af7237")
	for index in range(19):
		hoop(dummy,Vector3.UP*(.85+index*.021),.155,.022,["cf9954","d2a565","e0b570"][index%3])
	for side in [-1,1]:
		var arm = post(dummy,Vector3(.02,.736,.198*side),.044,.234,"8c4d2a",.89)
		arm.rotation.x = side*1.29
		post(dummy,Vector3(.02,.767,.29*side),.045,.033,"c99c52").rotation.x = side*1.29

func ground_shadows():
	var paint = ShaderMaterial.new()
	paint.shader = Shader.new()
	paint.shader.code = """
shader_type spatial;
render_mode unshaded, cull_disabled;
void fragment(){
	ALBEDO=vec3(.065,.042,.06);
	ALPHA=.73*pow(1.0-smoothstep(.0,.5,length(UV-.5)),1.4);
}"""
	for radius in [1.37,1.34,.74,.74]:
		var plane = PlaneMesh.new()
		plane.size = Vector2(radius,radius*.76)
		var shade = piece(self,plane,Vector3(.52,.013,0),paint)
		shade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		contact.append(shade)

func track_feet(hero):
	contact[1].position = Vector3(hero.position.x,.013,hero.position.z)
	for index in [2,3]:
		var shoe = hero.rig.to_global(hero.pose("foot.L" if index==2 else "foot.R").origin)
		contact[index].position = Vector3(shoe.x,.015,shoe.z)+hero.basis.z*.035
		contact[index].scale = Vector3.ONE*clampf(1.2-shoe.y*2.8,.001,1)

func _ready():
	rng.seed = 2443
	var sky = CanvasLayer.new()
	sky.layer = -10
	add_child(sky)
	var backdrop = TextureRect.new()
	backdrop.texture = preload("res://valley.webp")
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sky.add_child(backdrop)
	backdrop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var env = WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_CANVAS
	env.environment.background_canvas_max_layer = -5
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color("e6efff")
	env.environment.ambient_light_energy = .68
	add_child(env)
	var sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48,-128,0)
	sun.light_color = Color("ffdda6")
	sun.light_energy = 1.74
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 22
	sun.shadow_normal_bias = .6
	add_child(sun)
	var fill = DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-32,40,0)
	fill.light_energy = .39
	add_child(fill)
	ground_shadows()
	var stonework = preload("res://stone.webp").get_image()
	if stonework.is_compressed():
		stonework.decompress()
	stonework.resize(512,512)
	for row in 512:
		for column in 512:
			var shade = stonework.get_pixel(column,row).get_luminance()
			stonework.set_pixel(column,row,Color.WHITE*(.68+.29*shade))
	var texture = ImageTexture.create_from_image(stonework)
	block(self,Vector3(0,-.26,1.5),Vector3(17.2,.35,14.3),"3e4142")
	for column in range(-8,9):
		for row in range(-7,12):
			var shade = ["80776b","827d71","7f7b72","858071","878479"][rng.randi_range(0,4)]
			var stone = material(shade)
			stone.albedo_texture = texture
			stone.uv1_scale = Vector3(.63,.51,1)
			stone.uv1_offset = Vector3(column*.16,row*.25,0)
			var offset = posmod(row,2)*.51
			var edge = signi(column) if absi(column)==8 else 0
			var width = 1.013-edge*offset
			block(self,Vector3(column*1.02+offset*(.5 if edge else 1.0),-.056,row*.75),Vector3(width,.11,.743),stone)
	for radius in [1.97,2.04,2.27]:
		hoop(self,Vector3(0,.001,0),radius,.016,"ce9c57")
	for index in range(64):
		var angle = TAU*index/64
		var trim = block(self,Vector3(2.155,.004,0).rotated(Vector3.UP,angle),Vector3(.113,.006,.113) if index%4==0 else Vector3(.037,.006,.037),"ce9c57")
		trim.rotation.y = angle+PI*.25
	for index in range(-6,7):
		var base = Vector3(1.31*index,0,-3.65)
		post(self,base+Vector3.UP*.42,.092,.84,"542e24",1,8)
		post(self,base+Vector3.UP*.135,.154,.27,"544a43",.9,8)
		post(self,base+Vector3.UP*.832,.112,.059,"ba8048",1,8)
		post(self,base+Vector3.UP*.925,.116,.14,"49362e",.1,8)
		for level in [.35,.69]:
			block(self,base+Vector3(.65,level,0),Vector3(1.32,.094,.11),"713e2a")
		if abs(index)%3==0 and index!=0:
			lantern(base+Vector3(0,0,.83))
	for side in [1,-1]:
		tree("maple",Vector3(5.6*side,-1,-5.3),7.6,side==1)
		tree("bamboo",Vector3(4.12*side,-.7,-4.6),3.17,side==-1)
		tree("camphor",Vector3(5.42*side,-3.7,-6.2),5.66,side==1)
		for index in range(3):
			tree("flowers",Vector3(side*(3.32+index*.5),-.042,-3.25),rng.randf_range(.44,.72),index%2==1)
	for index in range(134):
		var spot = Vector3(rng.randf_range(-4.6,4.6),.012,rng.randf_range(-3.4,2.7))
		var leaf = block(self,spot,Vector3(.066,.005,.034),["e08028","992d17","da4921","ffb732"][index%4])
		leaf.rotation.y = index*1.741
		leaf.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if index<33:
			leaves.append(leaf)
	target()

func wind(clock):
	for index in leaves.size():
		var leaf = leaves[index]
		leaf.position = Vector3(fposmod(index*1.9+clock*.52,10)-5+.22*sin(index+clock),fposmod(index*2.2-clock*.51,5),-1.05-index*.087)
		leaf.rotation = Vector3(index+clock*1.9,index-clock,clock*3)

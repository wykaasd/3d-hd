extends Node3D

# World-space batches. Each group covers one patch, so the frustum can skip
# whole stands of maples without tracking individual trees in _process.
enum Kind { MAPLE, CAMPHOR, BAMBOO, GRASS, LITTER, DRIFT }
const TREES = [
	preload("res://yunxiu/grove/maple.png"),
	preload("res://yunxiu/grove/camphor.png"),
	preload("res://yunxiu/grove/bamboo.png"),
]
const CELL = 36.0
const TREE_SHADER = preload("res://living/garden/luoxia/maple.gdshader")
const LEAF_SHADER = preload("res://living/garden/luoxia/forest_floor.gdshader")
var _materials: Array[ShaderMaterial] = []
var _meshes: Array[Mesh] = []
var _batches = {}
var _rng = RandomNumberGenerator.new()
var _clock := 0.0
var _last_eye := Vector3.ZERO

func build(ridge):
	_rng.seed = 254198
	var quad := QuadMesh.new()
	quad.subdivide_width = 5
	quad.subdivide_depth = 7
	var leaf := _leaf_mesh()
	_meshes = [quad, quad, quad, _grass_mesh(), leaf, leaf]
	for kind in _meshes.size():
		var paint := ShaderMaterial.new()
		if kind < Kind.GRASS:
			paint.shader = TREE_SHADER
			# The source sprites have mipmaps disabled for the town. Generate a
			# private mip chain so fine foliage stays stable on the distant hills.
			var image: Image = TREES[kind].get_image()
			var tex: Texture2D = TREES[kind]
			if image != null and not image.is_compressed() and image.generate_mipmaps() == OK:
				tex = ImageTexture.create_from_image(image)
			paint.set_shader_parameter("crown",tex)
			paint.set_shader_parameter("species",kind)
		else:
			paint.shader = LEAF_SHADER
			paint.set_shader_parameter("grass",kind == Kind.GRASS)
			paint.set_shader_parameter("airborne",kind == Kind.DRIFT)
		_materials.append(paint)
	_garden(ridge)
	for group in _batches:
		_build_batch(group.x,_batches[group])
	_batches.clear()

func _place(kind: int, pos: Vector3, basis: Basis, phase: float, slope := Vector2.ZERO):
	var group := Vector3i(kind,floori(pos.x / CELL),floori(pos.z / CELL))
	if not _batches.has(group):
		_batches[group] = []
	var data := Color(clampf(phase,0.,1.),_rng.randf(),_rng.randf(),_rng.randf())
	if kind < Kind.GRASS:
		data.b = clampf(.5+slope.x*.125,0.,1.)
		data.a = clampf(.5+slope.y*.125,0.,1.)
	_batches[group].append([Transform3D(basis,pos),data])

func _build_batch(kind: int, rows: Array):
	var mesh := MultiMesh.new()
	mesh.transform_format = MultiMesh.TRANSFORM_3D
	mesh.use_custom_data = true
	# With INSTANCE_CUSTOM present, Compatibility multiplies vertex colors by
	# the instance color. Explicit white keeps the leaf folds and blade tips.
	mesh.use_colors = kind >= Kind.GRASS
	mesh.mesh = _meshes[kind]
	mesh.instance_count = rows.size()
	for i in rows.size():
		mesh.set_instance_transform(i, rows[i][0])
		mesh.set_instance_custom_data(i, rows[i][1])
		if mesh.use_colors:
			mesh.set_instance_color(i,Color.WHITE)
	var stand := MultiMeshInstance3D.new()
	stand.multimesh = mesh
	stand.material_override = _materials[kind]
	# Allow for the billboard pivot above the roots and for fluttering leaves.
	stand.extra_cull_margin = 8.0 if kind < Kind.GRASS or kind == Kind.DRIFT else .5
	if kind >= Kind.GRASS:
		stand.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	else:
		stand.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	add_child(stand)
	return stand

func _garden(ridge):
	# Keep sight lines to the vegetable rows open. Autumn pigment is the same
	# height gradient as on the trail, with a few trees already turning red.
	for row in [
		[-10.15,-6.3,7.1,.34,0],[-5.13,-6.15,6.3,.51,0],[-2.89,-4.37,4.91,.32,0],
		[.7,-7.81,6.1,.69,0],[1.9,-8.3,5.8,.51,1],[-8.86,-9.6,4.9,.25,1],
		[-10.04,-.93,5.62,.29,0],[-9.75,2.,4.35,.27,2],
		[-8.58,6.83,5.64,.52,0],[-6.22,7.74,3.92,.39,0],
		[8.19,-5.1,6.6,.66,0],[9.09,-2.71,5.2,.42,1],[9.82,1.5,5.4,.39,0],
		[9.13,3.24,5.7,.73,0],[8.71,6.12,4.85,.58,0],[6.61,8.75,4.11,.44,0],
		[7.75,-1.98,3.48,.14,2],[8.23,-2.5,3.27,.32,2],[-10.3,-2.15,4.3,.2,2]]:
		var p:=Vector2(row[0],row[1])
		var h:float=row[2]
		var y:float=ridge.surface(p)
		var rise:=Vector2(ridge.surface(p+Vector2.RIGHT*.5)-ridge.surface(p-Vector2.RIGHT*.5),
				ridge.surface(p+Vector2.DOWN*.5)-ridge.surface(p-Vector2.DOWN*.5))
		_place(row[4],Vector3(p.x,y-.07-minf(.3,rise.length()*.13),p.y),Basis.from_scale(Vector3(h*_rng.randf_range(.85,1.04),h,1.)),row[3],rise)
	for i in 84:
		var p:=Vector2(_rng.randf_range(-22.,20.),_rng.randf_range(-18.,-10.3))
		var y:float=ridge.surface(p)
		var h:=_rng.randf_range(4.,8.2)
		_place(Kind.MAPLE if i%3 else Kind.CAMPHOR,Vector3(p.x,y-.47,p.y),Basis.from_scale(Vector3(.87*h,h,1.)),_rng.randf_range(.21,.91))
	for i in 1900:
		var p:=Vector2(_rng.randf_range(-12.,12.),_rng.randf_range(-9.4,8.3))
		if not ridge.open_ground(p):continue
		var size:=_rng.randf_range(.36,1.17)
		if p.y>-3.1 and absf(p.x)<6.25 and p.y<5.24:size*=.45
		var basis:=Basis(Vector3.UP,_rng.randf()*TAU).scaled(Vector3.ONE*size)
		_place(Kind.GRASS,Vector3(p.x,ridge.surface(p)-.065,p.y),basis,_rng.randf_range(.05,.6))
	for i in 1480:
		var p:=Vector2(_rng.randf_range(-10,11),_rng.randf_range(-6.,7.1))
		if abs(p.x)<4.7 and abs(p.y-.7)<2.35:continue
		var y:float=ridge.surface(p)
		if y<-.08 or y>.15:continue
		var size:=_rng.randf_range(.074,.186)
		var basis:=Basis(Vector3.UP,_rng.randf()*TAU).scaled(Vector3.ONE*size)
		_place(Kind.LITTER,Vector3(p.x,y+.018,p.y),basis,_rng.randf_range(.15,.84))
	for i in 31:
		var size:=_rng.randf_range(.124,.225)
		var p:=Vector3(_rng.randf_range(-11.,9.),0.,_rng.randf_range(-5.,7.))
		_place(Kind.DRIFT,p,Basis.from_scale(Vector3.ONE*size),_rng.randf_range(.22,.79))


func _leaf_mesh() -> ArrayMesh:
	# Five lobes with a narrowing petiole. The crease catches light in flight.
	var shape := SurfaceTool.new()
	shape.begin(Mesh.PRIMITIVE_TRIANGLES)
	var side := [Vector2(0,-.6),Vector2(.075,-.27),Vector2(.12,-.3),
		Vector2(.1,-.13),Vector2(.39,-.36),Vector2(.31,-.14),Vector2(.38,-.16),
		Vector2(.19,.015),Vector2(.52,-.019),Vector2(.37,.11),Vector2(.42,.14),
		Vector2(.13,.17),Vector2(.21,.27),Vector2(.02,.18),Vector2(.01,.49)]
	for sign_x in [-1.,1.]:
		for i in range(1,side.size()):
			var color := Color.WHITE*(.94 if sign_x>0 else .83)
			shape.set_color(color)
			shape.add_vertex(Vector3(0,0,.12))
			for j in [i-1,i]:
				var tip: Vector2 = side[j]
				shape.set_color(Color.WHITE)
				shape.add_vertex(Vector3(tip.x*sign_x,absf(tip.x)*.14,tip.y))
	shape.index()
	return shape.commit()

func _grass_mesh() -> ArrayMesh:
	var shape := SurfaceTool.new()
	shape.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 19:
		var axis := Vector3.RIGHT.rotated(Vector3.UP,i*2.4)
		var lateral := axis.cross(Vector3.UP)
		var root := axis*_rng.randf_range(0.,.22)
		var h := _rng.randf_range(.25,.69)
		var knee := root+axis*.1+Vector3.UP*h*.62
		var tip := root+axis*_rng.randf_range(.19,.57)+Vector3.UP*h
		for p in [root-lateral*.038,root+lateral*.038,knee-lateral*.026,
				knee-lateral*.026,root+lateral*.038,knee+lateral*.026,
				knee-lateral*.026,knee+lateral*.026,tip]:
			shape.set_color(Color.WHITE*(.36+.69*p.y/h))
			shape.add_vertex(p)
	shape.index()
	return shape.commit()

func update_view(eye: Vector3, feet: Vector3, overview: bool, delta: float, climate:Vector4):
	_clock = fposmod(_clock+delta,3600.)
	var moving := eye.distance_squared_to(_last_eye) > .000004
	_last_eye = eye
	for i in _materials.size():
		var shader := _materials[i]
		shader.set_shader_parameter("climate",climate)
		shader.set_shader_parameter("wind_time",_clock)
		shader.set_shader_parameter("overview",overview)
		if i < Kind.GRASS:
			shader.set_shader_parameter("moving",moving)
			shader.set_shader_parameter("eye",eye)
			shader.set_shader_parameter("focus",feet+Vector3.UP*.98)

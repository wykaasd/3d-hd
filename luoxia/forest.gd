extends Node3D

# World-space batches. Each group covers one patch, so the frustum can skip
# whole stands of maples without tracking individual trees in _process.
enum Kind { MAPLE, CAMPHOR, BAMBOO, GRASS, LITTER, DRIFT }
const TREES = [
	preload("res://art/maple.webp"),
	preload("res://art/camphor.webp"),
	preload("res://art/bamboo.webp"),
]
const CELL = 36.0
const TREE_SHADER = preload("res://luoxia/maple.gdshader")
const LEAF_SHADER = preload("res://luoxia/forest_floor.gdshader")
var _materials: Array[ShaderMaterial] = []
var _meshes: Array[Mesh] = []
var _batches = {}
var _far_stands: Array[MultiMeshInstance3D] = []
var _rng = RandomNumberGenerator.new()
var _clock := 0.0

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
	_plant_groves(ridge)
	_dress_paths(ridge)
	for group in _batches:
		_build_batch(group.x,_batches[group])
	_batches.clear()
	# Only the bird's-eye camera sees the adjoining ridges. Give those a
	# sparse canopy so the dense play area does not end in a straight line.
	_plant_horizon(ridge)
	for group in _batches:
		_far_stands.append(_build_batch(group.x,_batches[group]))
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

func _plant_horizon(ridge):
	_rng.seed=17035
	for col in range(99,255,3):
		for row in range(-221,-74,3):
			var p := Vector2(col+_rng.randf_range(-1.26,1.26),row+_rng.randf_range(-1.26,1.26))
			if p.x>100. and p.x<236. and p.y> -204.: continue
			if p.x<99. or p.y> -76.: continue
			var gap := maxf(maxf(100.-p.x,p.x-236.),-204.-p.y)
			var patch := sin(.157*p.x+.129*p.y)+cos(.21*p.y)
			if gap>10.+patch*3.+_rng.randf_range(0.,3.): continue
			var y:float = ridge.surface(p)
			var h := _rng.randf_range(5.7,10.1)
			var kind := Kind.CAMPHOR if _rng.randf()<.25 else Kind.MAPLE
			_place(kind,Vector3(p.x,y-1.22,p.y),Basis.from_scale(Vector3(h,h,1.)),ridge.autumn(y)+patch*.049)

# Crown height is fixed at planting time. Along the uphill view, graduate the
# front row into small trees and keep the taller silhouettes behind the path.
# Use the actual road elevations so the trees below a cliff stay full size.
func _trail_height(land, p: Vector2, root: float, height: float) -> float:
	var limit := height
	for dz in range(3,20):
		var q := p - Vector2(0,dz)
		if q.y < -204.: break
		var i: int = land.index_at(q)
		var edge: float = land.distance[i]
		if edge > 1.8: continue
		var clearance: float = land.road_y[i] - root + .56*dz + .08
		var weight := 1.-smoothstep(-.94,1.8,edge)
		limit = minf(limit,lerpf(height,maxf(1.65+.132*height,clearance),weight))
	return limit

func _plant_groves(ridge):
	# Variable-radius rejection sampling leaves irregular glades between thickets.
	var occupied = {}
	for trial in 6200:
		var p := Vector2(_rng.randf_range(100,236),_rng.randf_range(-205,-75.5))
		var height := _rng.randf_range(4.8,10.6)
		if not ridge.plantable(p,1.0 + .10 * height):
			continue
		var patch := sin(p.x*.157 + cos(p.y*.214)) * cos(p.y*.164 + .26*sin(p.x*.71))
		var radius := 1.4 + patch*.61 + .099*(height-7.)
		var tile := Vector2i((p / 5.).floor())
		if _crowded(occupied,tile,p,radius):
			continue
		if not occupied.has(tile):
			occupied[tile] = []
		occupied[tile].append(Vector3(p.x,p.y,radius))
		var y: float = ridge.surface(p)
		var autumn: float = ridge.autumn(y)
		var tint := autumn + patch*.05 + _rng.randf_range(-.102,.102)
		var species := Kind.MAPLE
		var bamboo := p.distance_to(Vector2(148,-99)) < 13.0 and p.x < 151
		if bamboo and _rng.randf() < .73:
			species = Kind.BAMBOO
			height *= .69
		elif _rng.randf() < lerpf(.26,.08,autumn):
			species = Kind.CAMPHOR
		height = _trail_height(ridge.terrain,p,y,height)
		var width := height * _rng.randf_range(.72,1.15)
		# The trunk is a billboard. Store the local grade in both axes so
		# its roots can follow the hillside as the player rotates the view.
		var slope := Vector2(
			ridge.surface(p+Vector2.RIGHT*.5)-ridge.surface(p-Vector2.RIGHT*.5),
			ridge.surface(p+Vector2.DOWN*.5)-ridge.surface(p-Vector2.DOWN*.5))
		var sink := minf(.48,slope.length()*.17)
		_place(species,Vector3(p.x,y-sink,p.y),Basis.from_scale(Vector3(width,height,1)),tint,slope)
		if trial % 3 == 0:
			_grass(ridge,p + Vector2.RIGHT.rotated(_rng.randf()*TAU)*1.45,tint)

func _crowded(occupied, tile: Vector2i, p: Vector2, radius: float) -> bool:
	for dx in range(-1,2):
		for dz in range(-1,2):
			var key := tile+Vector2i(dx,dz)
			if not occupied.has(key):
				continue
			for tree: Vector3 in occupied[key]:
				if p.distance_squared_to(Vector2(tree.x,tree.y)) < (tree.z+radius)*(tree.z+radius):
					return true
	return false

func _grass(ridge, p: Vector2, phase: float):
	if ridge.plantable(p,0.):
		var size := _rng.randf_range(.45,1.42)
		var basis := Basis(Vector3.UP,_rng.randf()*TAU).scaled(Vector3.ONE*size)
		_place(Kind.GRASS,Vector3(p.x,ridge.surface(p)-.05,p.y),basis,phase)

func _dress_paths(ridge):
	for route in ridge.data.routes:
		var half: float = route.width*.5
		var bridge: bool = route.kind in ["arch","wood"]
		for i in range(1,route.points.size()):
			var a = route.points[i-1]
			var b = route.points[i]
			var start := Vector2(a[0],a[1])
			var end := Vector2(b[0],b[1])
			var tangent := start.direction_to(end)
			var span := start.distance_to(end)
			var angle := atan2(b[2]-a[2],span) if route.kind != "steps" else 0.0
			var tilt := Basis(Vector3(-tangent.y,0,tangent.x),angle)
			for j in ceili(span*.9):
				var ratio := _rng.randf()
				var anchor := start.lerp(end,ratio)
				if anchor.y > -74.5: continue
				var crossway := tangent.orthogonal() * (-1. if _rng.randf() < .5 else 1.)
				var phase: float = ridge.autumn(lerpf(a[2],b[2],ratio))
				if not bridge:
					for k in _rng.randi_range(2,6):
						_grass(ridge,anchor + tangent*_rng.randf_range(-1.,1.) + crossway*(half+_rng.randf_range(.28,1.96)),phase)
				if _rng.randf() < .67:
					var drift := anchor + crossway * _rng.randf_range(-1.,half+1.)
					var size := _rng.randf_range(.105,.217)
					_place(Kind.DRIFT,Vector3(drift.x,ridge.surface(anchor),drift.y),Basis.from_scale(Vector3.ONE*size),phase)
				# Small drifts collect on the outer stones, with a thinner scattering
				# on the bridge and in the middle of the footpath.
				var count := _rng.randi_range(1,3) if bridge else _rng.randi_range(3,12)
				for k in count:
					var lateral := (1.-_rng.randf()**3.)*(half-.16)
					var p := anchor + crossway*lateral + tangent*_rng.randf_range(-.88,.88)
					var y: float = ridge.surface(p)
					_litter(ridge,p,y,tilt)
	for plaza in ridge.data.plazas:
		var center := Vector2(plaza[0],plaza[1])
		for clump in ceili(plaza[2]*2.):
			var axis := Vector2.RIGHT.rotated(_rng.randf()*TAU)
			var edge := center + axis * float(plaza[2]) * _rng.randf_range(.62,.96)
			for leaf in _rng.randi_range(5,13):
				var p := edge + axis.orthogonal()*_rng.randf_range(-.85,.85) + axis*_rng.randf_range(-.75,.37)
				_litter(ridge,p,ridge.surface(p),Basis.IDENTITY)

func _litter(ridge, p: Vector2, y: float, tilt: Basis):
	var size := _rng.randf_range(.08,.217)
	var basis := tilt * Basis(Vector3.UP,_rng.randf()*TAU)
	_place(Kind.LITTER,Vector3(p.x,y+.025,p.y),basis.scaled(Vector3.ONE*size),ridge.autumn(y)+_rng.randf_range(-.12,.15))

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
	for stand in _far_stands: stand.visible=overview
	_clock = fposmod(_clock+delta,3600.)
	for i in _materials.size():
		var shader := _materials[i]
		shader.set_shader_parameter("climate",climate)
		shader.set_shader_parameter("wind_time",_clock)
		shader.set_shader_parameter("overview",overview)
		if i < Kind.GRASS:
			shader.set_shader_parameter("eye",eye)
			shader.set_shader_parameter("focus",feet+Vector3.UP*.832)

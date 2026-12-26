extends RefCounted

# All measurements are in House<n> local space, as exported by blender/qinghe.py.
# The original imported surface (including its LODs) stays intact. The second
# surface shares its material and fades together with the house via sight.gd.
const SLATE = Color("263c48")
const TILE = Color("425d65")
const EDGE = Color("5e7678")
const CEDAR = Color("693b29")
const INK = Color("452921")
const COPPER = Color("c59955")
const BAMBOO = Color("a68251")
const X = Vector3.RIGHT
const Y = Vector3.UP
const Z = Vector3.BACK
const STOREY = 3.22

var _part = preload("res://luoxia/masonry.gd").new()
var _rng := RandomNumberGenerator.new()


func build(town):
	var variants = {}
	for row in town.obstacles:
		var house = row[0]
		if not house.name.begins_with("House"): continue
		var kind = int(house.name.get_slice("_", 0).trim_prefix("House"))
		var side = 1 if int(house.position.x * 1.72 + house.position.z * .64) % 2 else -1
		var key = Vector2i(kind, side)
		if not variants.has(key):
			var mesh: ArrayMesh = house.mesh.duplicate()
			# The imported shadow proxy only has the original surface. Use the
			# complete two-surface mesh, including the new gable silhouette.
			mesh.shadow_mesh = null
			_trim(mesh, town.layout.widths[kind], kind, side)
			variants[key] = mesh
		house.mesh = variants[key]
		row[1] = (house.transform * house.get_aabb()).grow(.18)


func _trim(mesh: ArrayMesh, width: float, kind: int, side: int):
	_rng.seed = 735 + kind * 5 + side
	var tall = kind in [1, 2]
	var eave = (2 if tall else 1) * STOREY + .03
	var half = width * .5
	_part.st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_ridge(half, eave, tall, side > 0 and kind in [0, 3])
	_plaque()
	var coarse = _part.st.commit_to_arrays()[Mesh.ARRAY_VERTEX].size()
	_brackets(width, eave)
	_entrance(width, kind)
	if kind == 2: _valance(width)
	if tall: _back_shelter(half)
	for direction in [-1, 1]:
		_screen(half, direction, -1.11 if side == direction else 1.17, STOREY if tall else 0.)
		_shade(half, direction, (STOREY if tall and direction == side else 0.), 1.17 if side == direction else -1.11)
	if tall:
		_box_garden(width * .27 * side, STOREY + .67, 3.69, 1.43)
		if kind == 2: _box_garden(-width * .28 * side, STOREY + .67, 3.69, 1.04)
	else:
		_box_garden(-width * .39 * side, .55, 2.86, 1.07)
	_part.st.index()
	var arrays = _part.st.commit_to_arrays()
	var detail = mesh.get_surface_count()
	# Retain the roof silhouette in town view, omit cords and flower sprays.
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {.048: arrays[Mesh.ARRAY_INDEX].slice(0, coarse)})
	mesh.surface_set_material(detail, mesh.surface_get_material(0))


# Coping stones fill the joint under the ridge and wrap around the gable beam.
func _ridge(half: float, eave: float, tall: bool, stepped: bool):
	var end = half + .435
	for side in [-1, 1]:
		var a := Vector3(0., eave + 1.62, .05)
		for f in [.55, .79, .94, 1.]:
			var b = Vector3(side * end * f, eave + 1.62 + .179 * pow(f, 4.), .05)
			_part.beam(a, b, .282, .31, SLATE)
			_part.beam(a + Y * .085, b + Y * .085, .06, .413, TILE)
			_barrel(a + Y * .10, b + Y * .10, .168, side)
			a = b
		if stepped:
			_firewall(half, eave, side)
			continue
		# A compact raised scroll at each end of the ridge.
		var nose = a + Vector3(side * .205, .356 if tall else .31, 0.)
		_part.beam(a - X * side * .48 + Y * .15, nose, .15, .28, TILE)
		_part.beam(nose - X * side * .06 - Y * .02, nose + Vector3(.07 * side, .16, 0.), .115, .20, EDGE)
		_part.beam(a + X * side * .038, nose - X * side * .037, .164, .22, TILE)
		var lug = a + Vector3(.053 * side, .21, .145)
		_disk(lug, .109, EDGE)
		_disk(lug + Z * .008, .071, SLATE)
		for face in [-1, 1]:
			var corner = Vector3(side * end, eave + .39, .05 + face * 3.48)
			var prev = corner
			for i in range(1, 5):
				var t = i * .25
				var b = corner + Vector3(0., 1.48 * pow(t, 1.66) - .21 * t, -face * 3.48 * t)
				_part.beam(prev, b, .19, .19, TILE)
				prev = b
			# Narrow flashing over the timber truss at each gable.
			prev = Vector3(side * (half - .04), eave + .27, .05 + face * 3.48)
			for i in range(1, 5):
				var t = i * .25
				var b = Vector3(prev.x, eave + .27 + 1.48 * pow(t, 1.66) - .12 * t, .05 + face * 3.48 * (1. - t))
				_part.beam(prev, b, .30, .16, SLATE)
				prev = b


# Stepped firebreaks on some low courtyard houses, topped with slate coping.
# The blocks extend down into the existing gable rather than down the street.
func _firewall(half: float, eave: float, side: int):
	var wall = side * (half + .19)
	var lime = Color("d2c4a9")
	var anchor = Vector3(wall, eave + .20, .05)
	_part.box(anchor - Y * .05, Vector3(.518, .26, 5.98), INK)
	_part.box(anchor - X * side * .185, Vector3(.247, .79, 5.06), lime)
	_part.box(anchor, Vector3(.537, .21, 6.74), TILE)
	for i in range(-2, 3):
		var height = [2.32, 1.73, 1.14][absi(i)]
		var offset = [0., 1.64, 2.839][absi(i)] * signi(i)
		var span = [2.11, 1.17, 1.228][absi(i)]
		var p = Vector3(wall, eave + height, .05 + offset)
		_part.box(p - Y * ((height - .235) * .5), Vector3(.51, height - .235, span), lime)
		_part.box(p - Y * .09, Vector3(.552, .069, span + .03), Color("91958b"))
		_part.box(p, Vector3(.62, .142, span + .072), SLATE)
		_part.box(p + Y * .09, Vector3(.73, .093, span + .16), TILE)
		for d in [-1, 1]:
			var curl = p + Y * .09 + Z * d * (span * .5)
			_part.beam(curl - Z * d * .25, curl + Vector3(0., .092, d * .135), .65, .095, TILE)
			if d == signi(i) or i == 0:
				_part.box(curl - Y * .19 - d * Z * .014, Vector3(.57, .29, .127), TILE)
		_part.box(p + Y * .14, Vector3(.23, .125, span + .15), EDGE)


func _barrel(a: Vector3, b: Vector3, radius: float, side: int):
	for j in 5:
		var angle = j * PI / 5.
		var first = radius * (Y * sin(angle) + Z * cos(angle))
		var next = radius * (Y * sin(angle + PI * .2) + Z * cos(angle + PI * .2))
		var tone = TILE.lerp(EDGE, .43 if j == 2 else .13)
		if side < 0: _part.face(a + first, b + first, b + next, a + next, tone)
		else: _part.face(a + first, a + next, b + next, b + first, tone)


func _plaque():
	# A recessed wooden surround leaves the original lettering unobstructed.
	for side in [-1, 1]:
		_part.box(Vector3(0., 2.61 + side * .365, 3.575), Vector3(2.84, .139, .83), INK)
		_part.box(Vector3(1.335 * side, 2.61, 3.56), Vector3(.175, .73, .84), CEDAR)
		_strip(Vector3(0., 2.61 + side * .311, 4.005), X * 1.29, Y * .018, COPPER)
		_strip(Vector3(1.267 * side, 2.61, 4.005), X * .019, Y * .294, COPPER)
		for top in [-1, 1]:
			_strip(Vector3(1.256 * side, 2.61 + .302 * top, 4.018), X * .067, Y * .058, COPPER)


func _brackets(width: float, eave: float):
	for i in range(6):
		var x = width * (.2 * i - .5)
		var rise = .39 * pow(absf(x) / (.5 * width + .435), 4.)
		var end = Vector3(x, eave + rise - .195, 3.48)
		var foot = Vector3(x, eave - .57, 2.635)
		_part.beam(foot, end - Z * .075, .168, .134, CEDAR)
		_part.box(end - Z * .38, Vector3(.21, .125, .93), INK)
		_part.box(end - Z * .29 - Y * .075, Vector3(.39, .135, .23), CEDAR)
		_strip(end + Z * .103, X * .055, Y * .05, COPPER)
	# Interrupted roll of barrel tiles, aligned to the original roof grooves.
	var span = width + .87
	var count = int(span * 4.6)
	for i in range(0, count, 2):
		var f = -1. + 2. * i / count
		var center = Vector3(f * span * .5, eave + .39 * pow(absf(f), 4.) - .04, 3.643)
		_disk(center, .084, TILE)
		_disk(center + Z * .013, .043, EDGE)


func _disk(p: Vector3, radius: float, tint: Color):
	for j in 3:
		var a = TAU * j / 3.
		var r = X * cos(a) + Y * sin(a)
		var s = X * cos(a + PI / 3.) + Y * sin(a + PI / 3.)
		_part.face(p, p + radius * (s - r), p + radius * s, p + radius * r, tint)


# Front-facing strips keep thin joinery readable without hidden back faces.
func _strip(p: Vector3, across: Vector3, rise: Vector3, tint: Color):
	_part.face(p - across - rise, p - across + rise, p + across + rise, p + across - rise, tint)


# Recessed, paired timber doors. Only the centre bay changes; keep the original
# door width, interaction point and sign clearance.
func _entrance(width: float, kind: int):
	var radius = width * .10 - .061
	var panel = radius * .5 - .024
	var lacquer = [Color("884029"), Color("7c321f"), Color("28534f"), Color("573328")][kind]
	for side in [-1, 1]:
		var x = side * radius * .5
		var p = Vector3(x, 1.35, 2.655)
		_strip(p, X * panel, Y * 1.04, lacquer)
		var field = p + Vector3(0., -.659, .008)
		_strip(field, X * (panel - .074), Y * .261, INK)
		_strip(field + Z * .011, X * (panel - .101), Y * .229, lacquer.darkened(.11))
		var upper = p + Vector3(0., .296, .019)
		_strip(upper, X * (panel - .058), Y * .462, INK)
		var span = panel - .093
		_strip(upper + Z * .013, X * span, Y * .430, Color("e8b473"))
		for d in [-1, 1]:
			_strip(upper + Z * .023 + X * span * (.478 * d), X * .024, Y * .435, INK)
			_strip(upper + Vector3(0., .189 * d, .023), X * span, Y * .023, INK)
		var bolt = Vector3(side * .135, 1.098, 2.713)
		_disk(bolt, .081, COPPER)
		_disk(bolt + Vector3(0., -.081, .011), .073, COPPER)
		_disk(bolt + Vector3(0., -.082, .019), .046, INK)


# One lantern-paper panel over the high grille, leaving other bays dark.
func _screen(half: float, side: int, z: float, level: float):
	var out = X * side
	var along = Z * -side
	var p = Vector3((half + .146) * side, level + 1.901, z)
	_strip(p, along * .694, Y * .42, INK)
	_strip(p + out * .008, along * .631, Y * .353, Color("eab878"))
	for i in [-1, 1]:
		_strip(p + along * .336 * i + out * .023, along * .029, Y * .366, CEDAR)
		_strip(p + Y * .199 * i + out * .023, along * .633, Y * .024, CEDAR)
		for j in [-1, 1]:
			var tilt = along * .138 + Y * (-.175 * i * j)
			_strip(p + Y * (.171 * i) + along * (.138 * j) + out * .024, tilt, Y * .042, INK)


# Overlapping panels sag between ties. The centre and outside flaps hang lower.
func _valance(width: float):
	var silk = Color("235054")
	var braid = Color("c29f5b")
	_part.box(Vector3(0., 5.981, 3.59), Vector3(width * .956, .081, .098), INK)
	for i in 7:
		var x = width * .13 * (i - 3)
		var p = Vector3(x, 5.441, 3.59)
		var sag = .083 + .18 * absf(cos(i * PI / 3.))
		var flap = silk.lerp(Color("558379"), .18 + .115 * sin(2. * i))
		var previous = []
		for j in range(7):
			var f = (j - 3.) / 3.
			var fullness = 1. - f * f
			var fold = .029 + .128 * fullness + .031 * cos(2. * PI * f)
			var base = p + X * f * width * .065
			var top = base + Y * (.511 - .06 * fullness) + Z * .017
			var hem = base + Y * (-.563 - sag * fullness) + Z * fold
			var row = [top, hem + Y * .095, hem + Y * .056, hem]
			if j > 0:
				for n in 3:
					var tint = flap.lightened(.059) if j in [2, 5] else flap
					_part.face(previous[n], row[n], row[n+1], previous[n+1], braid if n == 1 else tint)
			previous = row
		for side in [-1, 1]:
			var tie = p + X * side * width * .059
			_strip(tie + Vector3(0., .493, .073), X * .034, Y * .102, braid)
		if i % 2 == 1:
			var seal = p + Vector3(0., -.047, .157)
			_disk(seal, .214, braid)
			_disk(seal + Z * .008, .183, silk)
			for j in 5:
				var a = TAU * j / 5.
				_disk(seal + Vector3(sin(a) * .081, cos(a) * .081, .017), .056, braid)


# The small lean-to over the rear windows keeps the back elevation in shade.
func _back_shelter(half: float):
	var span = half - .06
	for i in 12:
		var x = (i / 6. - 1.) * span
		var nx = ((i + 1) / 6. - 1.) * span
		var a = Vector3(x, 3.19 + .165 * pow(absf(x) / span, 4.), -2.93)
		var b = Vector3(nx, 3.19 + .165 * pow(absf(nx) / span, 4.), -2.93)
		var slope = Vector3(0., .215, .53)
		_part.face(a, b, b + slope, a + slope, SLATE)
		_part.beam(a, b, .118, .084, INK)
		_part.beam(a, a + slope, .063, .065, TILE)
		_part.beam(a.lerp(b, .5), a.lerp(b, .5) + slope, .063, .065, TILE)
		if i % 4 == 0 or i == 11:
			var post = a if i != 11 else b
			_part.beam(post + Z * .09, post + Z * .518 - Y * .407, .09, .119, CEDAR)


func _shade(half: float, side: int, level: float, z: float):
	var top = Vector3(side * (half + .208), level + 2.52, z)
	var drop = _rng.randf_range(.51, 1.16)
	var foot = top + Vector3(side * drop * .256, -drop, 0.)
	_part.box(top - side * X * .089, Vector3(.33, .133, 1.69), INK)
	for i in 9:
		var a = top.lerp(foot, i / 9.)
		var b = top.lerp(foot, (i + 1.) / 9.)
		var over = Z * -.73 * side
		_part.face(a - over, a + over, b + over, b - over, BAMBOO * _rng.randf_range(.82, 1.13))
	for off in [-.60, .60]:
		var cord = Z * off + side * X * .014
		_part.beam(top + cord, foot + cord, .03, .032, INK)
	_part.box(foot, Vector3(.12, .1, 1.54), CEDAR)


func _box_garden(x: float, y: float, z: float, width: float):
	var p = Vector3(x, y, z)
	_part.box(p, Vector3(width, .243, .339), CEDAR)
	_part.box(p + Y * .084, Vector3(width + .061, .08, .362), INK)
	for s in [-1, 1]:
		_part.box(p + X * (s * width * .383) - Y * .11 - Z * .055, Vector3(.101, .16, .47), INK)
	var blooms = [Color("d6825a"), Color("c55d52"), Color("e6c78d")]
	for k in 10:
		var start = p + X * width * (k - 4.5) * .09 + Y * .084
		var tip = start + Vector3(_rng.randf_range(-.1, .1), _rng.randf_range(.18, .46), _rng.randf_range(.03, .16))
		for j in 5:
			var angle = TAU * j * .2 + k
			var dir = Vector3(cos(angle), 0., sin(angle))
			var normal = dir.cross(Y) * .095
			var root = tip - Y * .171
			var reach = dir * .23
			var mid = root + reach * .51 + Y * .1
			var edge = mid + reach * .5 - Y * _rng.randf_range(.02, .158)
			_part.face(root, mid + normal, edge, mid - normal, Color("759148") * _rng.randf_range(.61, 1.24))
		if k % 3 != 0:
			var tint = blooms[(k + 1) % 3]
			_strip(start.lerp(tip, .5), X * .012, (tip - start) * .5, Color("608145"))
			for j in 4:
				var a = TAU * j * .25 + k
				var u = X * cos(a) + Z * sin(a)
				var v = Y.cross(u)
				_part.face(tip, tip + u * .044 + v * .039, tip + u * .088 + Y * .065, tip + u * .044 - v * .039, tint)
			_disk(tip + Y * .022 + Z * .019, .039, Color("e2bd65"))

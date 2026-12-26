extends RefCounted

const X = Vector3.RIGHT
const Z = Vector3.BACK
const UP = Vector3.UP
const WOOD = Color("9a6241")
const BAMBOO = Color("d3a660")
const HEMP = Color("e5c998")
const BINDING = Color("764733")
const RUSH = Color("89953c")
const WRAP_RADIUS = .065

var _parts := preload("res://luoxia/masonry.gd").new()
var _rng := RandomNumberGenerator.new()
var _paint := ShaderMaterial.new()


func build(town):
	_rng.seed = 2836
	_paint.shader = preload("res://painted.gdshader")
	town.paints.append(_paint)
	# Each gap sits outside the bank, between the existing stonework and boats.
	_group(town, "FishingNets", _bank(town, 127.34, 3.727), _bank(town, 132.19, 1.89))
	_group(town, "DriedCatch", _bank(town, 166.39, 1.81, true), _bank(town, 169.36, 1.45, true))
	_group(town, "DyedSilks", _bank(town, 224.18, 2.07), _bank(town, 229.14, 2.48))


func _bank(town, x: float, distance: float, lake := false) -> Vector3:
	if lake:
		return Vector3(x, 0, town.profile_at(town.layout.shore, x).x + distance)
	var cut: Vector2 = town.profile_at(town.layout.river, x)
	return Vector3(x, 0, cut.x + cut.y - distance)


func _group(town, title: String, a: Vector3, b: Vector3):
	var span := a.distance_to(b)
	_parts.st.begin(Mesh.PRIMITIVE_TRIANGLES)
	match title:
		"FishingNets": _net(span)
		"DriedCatch": _fish_line(span)
		"DyedSilks": _drying_rack(span)
	_parts.st.index()
	_parts.st.set_material(_paint)
	var node := MeshInstance3D.new()
	node.name = title
	node.mesh = _parts.st.commit()
	var along := a.direction_to(b)
	node.transform = Transform3D(Basis(along, UP, along.cross(UP)), a)
	town.add_child(node)
	town.additions.append(node)
	town.obstacles.append([node, (node.transform * node.get_aabb()).grow(.14)])


func _round(a: Vector3, b: Vector3, radius: float, end: float, tint: Color, sides := 8):
	var axis := a.direction_to(b)
	var u := axis.cross(X if absf(axis.y) > .9 else UP).normalized()
	var v := u.cross(axis)
	var prev := u
	for i in range(1, sides + 1):
		var t := TAU * i / sides
		var next := u * cos(t) + v * sin(t)
		if end > 0:
			_parts.face(a + prev * radius, a + next * radius, b + next * end, b + prev * end, tint)
		else:
			var q := a + prev * radius
			var r := a + next * radius
			_parts.st.set_color(tint.srgb_to_linear())
			_parts.st.set_normal((b - q).cross(r - q).normalized())
			_parts.st.add_vertex(q)
			_parts.st.add_vertex(r)
			_parts.st.add_vertex(b)
		prev = next


func _post(top: Vector3, lean: Vector3):
	var base := top * Vector3(1, 0, 1) + lean - UP * .91
	var axis := base.direction_to(top)
	_round(base, top + axis * .163, .105, .073, WOOD, 10)
	_round(top + axis * .161, top + axis * .167, .073, 0., BAMBOO, 10)
	for i in range(-2, 3):
		var p := top + axis * (.031 * i)
		_round(p, p + axis * .03, .091, .092, HEMP.darkened(.078 * (i % 2)), 9)


func _reeds(root: Vector3, count: int):
	for i in count:
		var angle := _rng.randf() * TAU
		var radial := Vector3(cos(angle), 0, sin(angle))
		var start := root + radial * _rng.randf_range(.045, .286) - UP * .524
		var height := _rng.randf_range(.75, 1.68)
		var stem := start + UP * height + radial * .146
		var hue := RUSH.lerp(Color("d5b94c"), _rng.randf())
		for j in 3:
			var reach := (radial * .64 + X.rotated(UP, angle + j * 2.4)).normalized()
			var tip := start + UP * height * .79 + reach * _rng.randf_range(.26, .54)
			var joint := start.lerp(tip, .63) + UP * .185 - reach * .09
			var w := reach.cross(UP) * .035
			_parts.face(joint - w, tip, joint + w, start, hue)
		if i % 3 == 0:
			_parts.beam(start, stem, .02, .02, hue)
			_round(stem - UP * .027, stem + UP * .179 + radial * .062, .032, .009, Color("e3c585"), 5)


# The drying net shares its knots across both diagonal families of cords.
func _knot(u: float, v: float, span: float) -> Vector3:
	var sag := 4 * u * (1 - u)
	var height := lerpf(2.31, 2.04, u) - .462 * sag - v * (1.32 + .22 * sag)
	var pleat := sin(18 * u + .29 * v) * sag
	return Vector3(span * u + (.5 - u) * .23 * v, height + .068 * pleat * v,
		-.15 * sag - .289 * sin(v * 2.1) + pleat * (.06 + .09 * v))


func _net(span: float):
	const COLS = 36
	const ROWS = 14
	_post(_knot(0, 0, span), -X * .116 + Z * .067)
	_post(_knot(1, 0, span), X * .093)
	var above := PackedVector3Array()
	for j in ROWS + 1:
		var row := PackedVector3Array()
		for i in COLS + 1:
			var p := _knot(float(i) / COLS, float(j) / ROWS, span)
			if j == 0 or j == ROWS:
				if i:
					_parts.beam(row[-1], p, .036, .031, HEMP)
				if i % 4 == 3:
					if j == 0:
						var cork := Color("c35436") if i % 8 == 3 else Color("f1c066")
						_round(p - UP * .083, p, .032, .067, cork)
						_round(p, p + UP * .083, .067, .032, cork)
					else:
						_round(p - UP * .113, p, .045, .023, Color("827267"), 6)
			if j and i in [0, COLS]:
				_parts.beam(above[i], p, .021, .021, HEMP)
			if j and i:
				var a := row[-1] if (i + j) % 2 else above[i - 1]
				var b := above[i] if (i + j) % 2 else p
				var h := UP * .012
				var color := HEMP.lerp(Color("ab8b56"), float(j) / ROWS)
				_parts.face(a - h, a + h, b + h, b - h, color)
				_parts.face(a - Z * .009, b - Z * .009, b + Z * .009, a + Z * .009, color)
			row.append(p)
		above = row
	_tray(Vector3(span - .916, .257, 1.164))
	_reeds(Vector3(span - 1.99, 0, .68), 17)
	_reeds(Vector3(-.386, 0, .461), 9)


# A narrow work table on piles holds a hollow creel and a shallow fish basket.
func _tray(p: Vector3):
	for side in [-1, 1]:
		var end: Vector3 = p + X * side * .559
		_round(end - UP * 1.21, end - UP * .088, .084, .07, WOOD)
		_parts.beam(end - Z * .35 - UP * .111, end + Z * .35 - UP * .111, .102, .088, WOOD)
	for j in 5:
		var at := p + Z * ((j - 2) * .143) - UP * .034
		_parts.beam(at - X * .765, at + X * .765, .137, .068, WOOD.lightened(j * .056))
	var creel := p - X * .402
	_basket(creel, [.181, .217, .274, .297, .307, .292, .252, .207, .154, .13, .151], .071)
	var handle := creel + UP * .659 + X * .144
	for k in range(1, 11):
		var angle := PI * k / 10
		var knot := creel + UP * (.659 + .228 * sin(angle)) + X * .144 * cos(angle)
		_parts.beam(handle, knot, .021, .021, BAMBOO)
		handle = knot
	var shallow := p + X * .318
	_basket(shallow, [.263, .308, .333, .347], .057)
	for j in 3:
		var across := X.rotated(UP, (j - 1) * .203)
		_fish(shallow + Z * ((j - 1) * .112) + UP * .055, across, across.cross(UP), .399)


func _basket(p: Vector3, radii: Array, step: float):
	_round(p + UP * .02, p + UP * .021, radii[0], 0, BINDING, 16)
	for i in range(1, radii.size()):
		var q := p + UP * i * step
		var tone := BAMBOO if i % 2 else Color("b77e42")
		_round(q - UP * step, q, radii[i - 1], radii[i], tone, 16)
		if i == radii.size() - 1 or i % 4 == 1:
			_round(q - UP * .028, q + UP * .004, radii[i] + .015, radii[i] + .015, BINDING, 16)
		for j in 12:
			var radial := X.rotated(UP, j * TAU / 12)
			var w := radial.cross(UP) * .012
			var a: Vector3 = q - UP * step + radial * (radii[i - 1] + .005)
			var b: Vector3 = q + radial * (radii[i] + .005)
			_parts.face(a + w, a - w, b - w, b + w, BAMBOO.lightened(.126) if (j + i) % 2 else WOOD)
	var rim := p + UP * ((radii.size() - 1) * step)
	_round(rim, rim + UP * .029, radii.back() + .016, radii.back() - .008, BAMBOO, 16)


func _fish_line(span: float):
	var left := UP * 1.626
	var right := X * span + UP * 1.96
	_post(left, X * .18)
	_post(right, -X * .143)
	var line := left - X * .187
	_round(line, right + X * .188, .047, .041, BAMBOO, 9)
	_round(line, line - X * .008, .047, 0., HEMP, 9)
	_round(right + X * .188, right + X * .194, .041, 0., HEMP, 9)
	for i in 9:
		var u := (i + .643) / 9.31
		var p := left.lerp(right, u)
		var angle := _rng.randf_range(-.163, .163)
		var axis := -UP.rotated(Z, angle)
		var across := X.rotated(Z, angle).rotated(axis, _rng.randf_range(-.74, .74))
		var length := _rng.randf_range(.598, .748)
		var tie := p - UP * _rng.randf_range(.16, .37)
		_parts.beam(p, tie, .019, .019, HEMP)
		_fish(tie + axis * (.293 * length), axis, across, length)
		_round(tie - axis * .021, tie + axis * .022, .052, .044, BINDING)
	_reeds(Vector3(.11, 0, -.76), 25)
	_reeds(Vector3(span - .63, 0, -.494), 14)


func _fish(p: Vector3, axis: Vector3, across: Vector3, length: float):
	var head := axis * length
	var fin := across * length
	var side := axis.cross(across) * length
	# An oval section narrows behind the gill and at the tail.
	var profile := [Vector3(-.317, .027, .023), Vector3(-.18, .062, .044),
		Vector3(.032, .132, .085), Vector3(.194, .14, .088), Vector3(.34, .108, .075),
		Vector3(.449, .053, .04), Vector3(.48, .019, .011)]
	var scale := [Color("628a86"), Color("94b4ad"), Color("bcd1c8"), Color("ebe4c8")]
	var stripe := [0, 0, 1, 2, 3, 3, 2, 1]
	var before := PackedVector3Array()
	for section in profile:
		var row := PackedVector3Array()
		for i in 8:
			var angle := i * TAU / 8
			var point: Vector3 = p + head * section.x + fin * section.y * cos(angle)
			row.append(point + side * section.z * sin(angle))
		if not before.is_empty():
			for i in 8:
				var shade: Color = scale[stripe[i]]
				_parts.face(before[i - 1], row[i - 1], row[i], before[i], shade)
		before = row
	var tail := p - head * .283
	for direction in [-1., 1.]:
		var wing: Vector3 = side * direction
		var eye := p + head * .335 + fin * .026 + wing * .057
		_round(eye, eye + wing * .026, length * .03, 0., Color("2f2621"), 7)
		_parts.face(p + head * .243 + wing * .089, p + head * .09 + wing * .119,
			p + head * .144 - fin * .054 + wing * .108, p + head * .221 - fin * .04 + wing * .09, Color("ad8d61"))
		_parts.face(tail, p - head * .501 + fin * .137 * direction, p - head * .456 + fin * .036 * direction,
			p - head * .423, Color("c38654"))
	_parts.face(p - head * .104 + fin * .081, p + head * .038 + fin * .19,
		p + head * .157 + fin * .153, p + head * .18 + fin * .102, Color("70877b"))


func _drying_rack(span: float):
	var height := 2.754
	for x in [0., span]:
		var top := Vector3(x, height, 0)
		for side in [-1, 1]:
			var foot: Vector3 = top - UP * (height + .74) + Z * .44 * side
			var axis := foot.direction_to(top)
			var start: Vector3 = foot + X * .049 * side
			var end: Vector3 = top + axis * .284 + X * .049 * side
			_round(start, end, .076, .052, BAMBOO)
			_round(end - axis * .005, end, .052, 0., HEMP)
			for i in range(3, 10):
				var p := start.lerp(end, .09 * i)
				_round(p, p + axis * .046, .073, .077, WOOD)
		for j in 5:
			var at := top + UP * (.04 * j - .1)
			_round(at, at + UP * .036, .123, .126, BINDING if j % 3 else HEMP)
	var pole := UP * height
	_round(pole - X * .301, pole + X * (span + .301), .064, .064, WOOD, 12)
	_round(pole - X * .301, pole - X * .304, .064, 0., BAMBOO, 12)
	_round(pole + X * (span + .301), pole + X * (span + .304), .064, 0., BAMBOO, 12)
	var dyes := [Color("4479ab"), Color("e08d52"), Color("f4d58b"), Color("439b93"), Color("cc4533")]
	var lengths := [2.036, 1.743, 1.916, 1.647, 1.89]
	var width := (span - .452) / dyes.size()
	for i in dyes.size():
		var left := pole + X * (.239 + width * i)
		_cloth(left, width - .066, lengths[i], i * 1.741, dyes[i])
	_reeds(Z * .667 + X * .713, 14)
	_reeds(X * (span + .267) + Z * .553, 19)


# Use the same section at every join, including the curve over the bamboo pole.
func _cloth_point(u: float, depth: float, width: float, phase: float, side: float) -> Vector3:
	var fold := sin(17 * u + phase + .4 * depth) * .058 + sin(9 * u - phase) * .034
	var drift := sin(2.72 * depth + phase) * .12 + .146
	var lift := cos(7 * u + phase) * .019
	return Vector3(u * width + depth * depth * .023, depth * (lift - 1),
		side * WRAP_RADIUS + depth * smoothstep(.0, .116, depth) * (fold + drift * .76))


func _cloth(origin: Vector3, width: float, length: float, phase: float, color: Color):
	const COLS = 16
	var rows := [.0, .049, .142, .281, .421, .558, .693, .752, .771, .787, .869, .882, .904, .987, 1.]
	var border := Color("a05939") if color.g > .75 else Color("ffe1a6")
	for i in COLS:
		var u := float(i) / COLS
		var v := float(i + 1) / COLS
		var seam := i == 0 or i == COLS - 1
		var tint := color.lightened(.14 if seam else .026 + .036 * sin(u * 17 + phase))
		for k in 6:
			var a := UP.rotated(X, k * PI / 6 - PI / 2) * WRAP_RADIUS
			var b := UP.rotated(X, (k + 1) * PI / 6 - PI / 2) * WRAP_RADIUS
			_parts.face(origin + X * width * u + a, origin + X * width * v + a,
				origin + X * width * v + b, origin + X * width * u + b, tint)
		for side in [-1., 1.]:
			var prev := origin + X * (u * width) + Z * WRAP_RADIUS * float(side)
			var end := origin + X * (v * width) + Z * WRAP_RADIUS * float(side)
			for j in range(1, rows.size()):
				var h: float = rows[j] * length * (1.0 if side < 0 else .42)
				var p := origin + _cloth_point(u, h, width, phase, side)
				var q := origin + _cloth_point(v, h, width, phase, side)
				var dye := border if j in [8, 11, 14] else tint
				if j == 10:
					# The two halves meet at a lozenge woven into each band.
					var center := (prev + p) * .5
					var right := (end + q) * .5
					var t := (i % 4) * .5 - 1.
					var ta := .98 - .96 * absf(t)
					var tb := .98 - .96 * absf(t + .5)
					var l0 := center.lerp(prev, ta)
					var l1 := center.lerp(p, ta)
					var r0 := right.lerp(end, tb)
					var r1 := right.lerp(q, tb)
					_parts.face(prev, end, r0, l0, dye)
					_parts.face(l0, r0, r1, l1, border)
					_parts.face(l1, r1, q, p, dye)
				else:
					_parts.face(prev, end, q, p, dye)
				prev = p
				end = q

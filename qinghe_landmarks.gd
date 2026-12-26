extends RefCounted

const GINKGO = Vector2(173, 3)
const WELL = Vector2(187, 6)
const PAVILION = Vector2(157, -46)
const UP = Vector3.UP
const X = Vector3.RIGHT
const Z = Vector3.BACK
const STONE = Color("aaa89b")
const LIGHT_STONE = Color("c6beaa")
const INK = Color("392528")
const BRONZE = Color("bc8842")
const GOLD = Color("e8aa52")
const WOOD = Color("a46c43")
const RED = Color("a13720")
const TILE = Color("263c48")
const RIDGE = Color("64777b")
const VERDIGRIS = Color("286365")
const BARK = Color("90674a")

var _surface := SurfaceTool.new()
var _dice := RandomNumberGenerator.new()


func build(town):
	_dice.seed = 77183
	_surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	_tree_seat()
	_ginkgo()
	_place(town, GINKGO, "WishingGinkgo")
	# Stepped rectangles follow the stone arris, leaving the four corners clear.
	for half in [Vector2(2.12, 1.06), Vector2(1.91, 1.44), Vector2(1.68, 1.68)]:
		town.block(GINKGO, half)
		if half.x != half.y:
			town.block(GINKGO, Vector2(half.y, half.x))

	_surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	_well()
	_place(town, WELL, "WindlassWell")
	for half in [Vector2(.97, .54), Vector2(.54, .97), Vector2(.79, .79)]:
		town.block(WELL, half)
	town.block(WELL + Vector2(1.03, 0), Vector2(.14, .24))

	_surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	_pavilion(town)
	_place(town, PAVILION, "ScholarsPavilion", true)


func _place(town, point: Vector2, title: String, lanterns := false):
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://painted.gdshader")
	paint.set_shader_parameter("lit_lamps", lanterns)
	town.paints.append(paint)
	_surface.set_material(paint)
	_surface.index()
	var node := MeshInstance3D.new()
	node.name = title
	node.mesh = _surface.commit()
	node.position = Vector3(point.x, town.ground(point), point.y)
	town.add_child(node)
	town.obstacles.append([node, (node.transform * node.get_aabb()).grow(.18)])


func _ray(angle: float) -> Vector3:
	return Vector3(cos(angle), 0, sin(angle))


func _rand(lo: float, hi: float) -> float:
	return _dice.randf_range(lo, hi)


# Store linear RGB like the imported quarter meshes. SurfaceTool takes clockwise faces.
func _triangle(a: Vector3, b: Vector3, c: Vector3, color: Color):
	_surface.set_normal((b - a).cross(c - a).normalized())
	_surface.set_color(color.srgb_to_linear())
	_surface.add_vertex(a)
	_surface.add_vertex(c)
	_surface.add_vertex(b)


func _quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, color: Color):
	_surface.set_normal((c - a).cross(d - b).normalized())
	_surface.set_color(color.srgb_to_linear())
	_surface.add_vertex(a)
	_surface.add_vertex(c)
	_surface.add_vertex(b)
	_surface.add_vertex(a)
	_surface.add_vertex(d)
	_surface.add_vertex(c)


func _rod(a: Vector3, b: Vector3, radius: float, color: Color, sides := 8, tip := -1.0, capped := true):
	var axis := (b - a).normalized()
	var u := axis.cross(X if absf(axis.y) > .88 else UP).normalized()
	var v := axis.cross(u)
	var head := radius if tip < 0 else tip
	var prev := u
	for i in range(1, sides + 1):
		var angle := TAU * i / sides
		var next := u * cos(angle) + v * sin(angle)
		_quad(a + prev * radius, a + next * radius, b + next * head, b + prev * head, color)
		if capped:
			_triangle(a, a + next * radius, a + prev * radius, color)
			_triangle(b, b + prev * head, b + next * head, color)
		prev = next


func _beam(a: Vector3, b: Vector3, width: float, height: float, color: Color):
	var axis := (b - a).normalized()
	var u := axis.cross(X if absf(axis.y) > .99 else UP).normalized()
	var v := axis.cross(u) * height * .5
	u *= width * .5
	var corners := [u + v, -u + v, -u - v, u - v]
	_quad(a + corners[3], a + corners[2], a + corners[1], a + corners[0], color)
	_quad(b + corners[0], b + corners[1], b + corners[2], b + corners[3], color)
	for i in 4:
		var p: Vector3 = corners[i - 1]
		var q: Vector3 = corners[i]
		_quad(a + p, a + q, b + q, b + p, color)


# One course of individually bevelled voussoirs, open through the middle.
func _course(inner: float, outer: float, low: float, high: float, count: int, phase: float, stone: Color):
	var chamfer := minf(.026, (high - low) * .21)
	var shape := [Vector2(outer, low), Vector2(outer, high - chamfer),
		Vector2(outer - chamfer, high), Vector2(inner + chamfer, high),
		Vector2(inner, high - chamfer), Vector2(inner, low)]
	for i in count:
		var a := _ray(phase + TAU * i / count)
		var b := _ray(phase + TAU * (i + 1) / count)
		var tint := stone * _rand(.89, 1.06)
		var edge := (b - a).normalized() * .005
		var l := PackedVector3Array()
		var r := PackedVector3Array()
		for p in shape:
			l.append(a * p.x + UP * p.y + edge)
			r.append(b * p.x + UP * p.y - edge)
		for j in range(1, shape.size()):
			_quad(l[j - 1], l[j], r[j], r[j - 1], tint.lightened(.075) if j == 2 else tint)
		_quad(l[5], l[4], l[1], l[0], tint.darkened(.32))
		_quad(r[0], r[1], r[4], r[5], tint.darkened(.32))
		_quad(l[4], l[3], l[2], l[1], tint)
		_quad(r[1], r[2], r[3], r[4], tint)


func _tree_seat():
	var turn := PI / 8
	_rod(-UP * .08, UP * .264, 1.69, Color("615636"), 16)
	_course(1.48, 1.85, -.09, .115, 8, turn, Color("858780"))
	_course(1.52, 1.79, .115, .312, 8, turn, STONE)
	_course(1.45, 1.86, .312, .41, 8, turn, LIGHT_STONE)
	for i in 4:
		var out := _ray(PI * .5 * i)
		var along := out.cross(UP)
		for offset in [-.49, .49]:
			var foot: Vector3 = out * 1.97 + along * offset
			_beam(foot, foot + UP * .42, .13, .13, INK)
			_beam(foot - out * .32 + UP * .425, foot + out * .1 + UP * .425, .115, .08, WOOD)
		for j in 3:
			var seat := out * (1.69 + j * .154) + UP * .496
			_beam(seat - along * .695, seat + along * .695, .146, .063, WOOD.lightened(.06 * j))
			for offset in [-.49, .49]:
				var pin: Vector3 = seat + along * offset
				_rod(pin + UP * .03, pin + UP * .036, .018, BRONZE, 6)
	for i in 28:
		var angle := _rand(0, TAU)
		var radial := _ray(angle)
		var stone := radial * _rand(.8, 1.24) + UP * .26
		var radius := _rand(.12, .25)
		var rock := Color("6c6655").lerp(Color("9d9681"), _rand(0, 1))
		var peak := stone + Vector3(_rand(-.07, .07), radius * _rand(.48, 1.23), .01)
		_rod(stone - UP * .036, peak, radius, rock, 7, radius * .71)
		_rod(peak - UP * .022, peak + UP * .022, radius * .76, Color("80833b"), 7, radius * .56)
		for j in 9:
			var blade := _ray(j * 2.4)
			var stem := stone + radial * .157
			var mid := stem + blade * _rand(.06, .14) + UP * _rand(.11, .21)
			var p := blade.cross(UP) * .035
			_quad(stem, mid - p, mid + blade * .085 + UP * _rand(.04, .18), mid + p,
				Color("4f642b").lerp(Color("b9b244"), _rand(0, 1)))
	for i in 120:
		var p := _ray(_rand(0, TAU)) * _rand(1.9, 2.325) + UP * _rand(.012, .022)
		_fan(p, _ray(_rand(0, TAU)), _rand(.058, .104), Color("fed044") * _rand(.8, 1.05))


# A swept, fluted trunk keeps the grain continuous as each bough changes direction.
func _bough(points: Array, radii: Array, sides: int):
	var before := PackedVector3Array()
	var across := Z
	var twist := _rand(0, TAU)
	for k in points.size():
		var axis: Vector3 = (points[mini(k + 1, points.size() - 1)] - points[maxi(0, k - 1)]).normalized()
		if absf(axis.dot(across)) > .98:
			across = X
		var normal := axis.cross(across).normalized()
		across = normal.cross(axis)
		var ring := PackedVector3Array()
		for j in sides:
			var angle := TAU * j / sides + twist + k * .091
			var radius: float = radii[k] * (.93 + .115 * (j % 2) + .076 * cos(3 * angle))
			ring.append(points[k] + (across * cos(angle) + normal * sin(angle)) * radius)
		if k:
			for j in sides:
				var value := .95 + .11 * cos(j * 1.72) + .13 * (j % 2)
				_quad(before[j - 1], before[j], ring[j], ring[j - 1], BARK * value)
		before = ring
	for j in sides:
		_triangle(points.back(), before[j - 1], before[j], BARK)


func _ginkgo():
	var base := Vector3(-.16, 1.23, .06)
	var fork := Vector3(.19, 2.24, 0)
	var high := Vector3(-.44, 3.55, .16)
	var peak := Vector3(-.17, 4.83, -.27)
	_bough([UP * .2, Vector3(-.18, .56, .08), base, Vector3(.09, 1.84, -.02), fork, high,
		Vector3(-.51, 4.08, -.1), peak, Vector3(.33, 5.61, -.36)],
		[.88, .638, .479, .438, .484, .351, .274, .196, .082], 22)
	for i in 11:
		var r := _ray(i * TAU / 11 + _rand(-.17, .17))
		var q := r.cross(UP)
		_bough([base + r * .29, base + r * .377 - UP * .51, r * .91 + q * .17 + UP * .39,
			r * 1.4 + q * .02 + UP * .24], [.123, .192, .153, .036], 8)
	# Deliberate spaces between the broad low arms, the raised east fork and the crown.
	var branches := [
		[base + UP * .42, Vector3(-1.1, 2.64, .38), Vector3(-2.54, 2.95, .48), Vector3(-3.73, 3.64, 1.04)],
		[fork, Vector3(.97, 2.52, .52), Vector3(2.36, 2.84, .36), Vector3(3.74, 3.48, .51)],
		[fork, Vector3(-.36, 2.58, -1.02), Vector3(-1.67, 3.11, -1.66), Vector3(-2.39, 3.5, -2.63)],
		[fork, Vector3(.27, 2.89, .84), Vector3(.21, 3.17, 1.84), Vector3(1.34, 3.62, 2.83)],
		[fork, Vector3(1.12, 3.13, -.64), Vector3(1.28, 3.56, -1.9), Vector3(2.28, 3.96, -2.76)],
		[high, Vector3(-1.56, 3.81, -.42), Vector3(-2.66, 4.08, -.23), Vector3(-3.14, 4.8, -1.26)],
		[high, Vector3(-.9, 3.92, .93), Vector3(-1.97, 4.24, 1.42), Vector3(-2.23, 4.69, 2.26)],
		[fork, Vector3(1.06, 3.47, .26), Vector3(1.73, 4.18, .66), Vector3(2.95, 4.98, 1.12)],
		[high, Vector3(-.51, 4.37, -1.23), Vector3(-.39, 4.57, -2.49), Vector3(.06, 5.04, -3.2)],
		[peak, Vector3(.84, 5.03, -.19), Vector3(1.84, 5.39, -1.23), Vector3(2.44, 5.93, -1.41)],
		[high, Vector3(-1.14, 4.6, -.24), Vector3(-1.05, 5.3, -.64), Vector3(-2.04, 5.98, -.59)],
		[peak, Vector3(.18, 5.58, .4), Vector3(-.25, 5.8, 1.13), Vector3(-.16, 6.09, 1.96)],
		[peak, Vector3(.33, 5.61, -.36), Vector3(.76, 6.17, -.38), Vector3(1.17, 6.78, .02)],
		[peak, Vector3(-.66, 5.87, -.76), Vector3(-.57, 6.64, -1.1), Vector3(-.86, 7.13, -.89)]
	]
	for i in branches.size():
		var arm: Array = branches[i]
		var girth := 1.0 if i < 9 else .62
		_bough(arm, [.243 * girth, .182 * girth, .122 * girth, .051 * girth], 10)
		if i < 7:
			_ribbon(arm[2].lerp(arm[3], _rand(.06, .43)), _rand(.92, 1.36))
		var outward: Vector3 = (arm[3] - arm[2]) * Vector3(1, 0, 1)
		outward = outward.normalized()
		for j in 6:
			var side := outward.rotated(UP, j * 2.4 + _rand(-.32, .32))
			var tip: Vector3 = arm[3].lerp(arm[2], _rand(.0, .94)) + side * _rand(.48, 1.16)
			tip.y += _rand(.14, .78)
			var start: Vector3 = arm[2].lerp(arm[3], _rand(0, .51))
			var bend := start.lerp(tip, .56) + side * .166 + UP * _rand(-.17, .12)
			_bough([start, bend, tip], [.064 * girth, .034, .012], 6)
			if j == 0 and i < 5:
				_ribbon(bend, _rand(.66, 1.14))
			_spray(tip, side, _rand(.75, 1.19))


func _spray(origin: Vector3, outward: Vector3, size: float):
	var shade := Color("d79127").lerp(Color("fdbf26"), _rand(0, 1))
	var sun := Color("ffd539").lerp(Color("fff486"), _rand(0, 1))
	for i in 18:
		var radial := _ray(i * 2.4)
		var reach := sqrt(_rand(0, 1))
		var layer := _rand(-.37, .53) - .26 * reach
		var stem: Vector3 = origin + (radial * reach * .84 + UP * layer + outward * .22) * size
		var tint := shade.lerp(sun, clampf(.54 + layer + reach * .24, 0, 1))
		if i % 3 == 0:
			_rod(origin - UP * .09, stem, .014, BARK, 4, .004, false)
		for j in 6:
			var angle := j * 2.4 + _rand(0, .72)
			var direction := (_ray(angle) + radial * .51 + UP * _rand(-.79, .68)).normalized()
			var p := stem + direction * _rand(.015, .155)
			_fan(p, direction, size * _rand(.124, .26), tint * _rand(.89, 1.1))


# Four triangles describe the scalloped rim and the cleft of a ginkgo leaf.
func _fan(p: Vector3, direction: Vector3, size: float, color: Color):
	var across := direction.cross(UP).normalized()
	var normal := across.cross(direction).lerp(UP, .36).normalized()
	var a := direction * size
	var b := across * size
	var end := p + a * .952
	var edge := p + a * .618
	var notch := p + a * .809 + normal * size * .081
	var curve := [edge + b * .6, end + b * .307, notch, end - b * .307, edge - b * .6]
	var base := color.darkened(.18).srgb_to_linear()
	var rim := color.srgb_to_linear()
	_surface.set_normal(normal)
	for j in 4:
		_surface.set_color(base)
		_surface.add_vertex(p)
		_surface.set_color(rim)
		_surface.add_vertex(curve[j + 1])
		_surface.add_vertex(curve[j])


func _ribbon(at: Vector3, length: float):
	_rod(at - UP * .16, at + UP * .018, .078, RED, 8, .066)
	for side in [-1, 1]:
		var prev := at - UP * .105
		var twist := _rand(-1.1, 1.1)
		var edge := _ray(twist) * .047
		var tint := Color("f1361f") if side < 0 else Color("d82219")
		for i in range(1, 8):
			var t := i / 7.0
			var curve := Vector3(.071 * sin(6 * t + twist) + side * t * .112, -length * t * (.88 + side * .12), t * .14)
			var next := at + curve
			var q := _ray(twist + t * 1.61) * .046
			_quad(prev + edge, prev - edge, next - q, next + q, GOLD if i == 6 else tint)
			prev = next
			edge = q


func _well():
	_course(.53, 1.086, -.085, .073, 12, 0, STONE)
	_course(.54, .875, .073, .149, 12, 0, Color("7c837e"))
	for i in 3:
		_course(.555, .814, .149 + .167 * i, .311 + .167 * i, 12, i * PI / 12, STONE)
	_course(.529, .881, .646, .793, 12, 0, LIGHT_STONE)
	_rod(UP * .025, UP * .047, .558, Color("204348"), 32)
	for i in 2:
		for j in 8:
			var a := _ray(j * .18 + i * PI)
			var b := _ray(j * .18 + i * PI + .18)
			var r := .336 + .085 * i
			_quad(a * r + UP * .05, a * (r - .011) + UP * .05, b * (r - .011) + UP * .05, b * r + UP * .05, Color("639693"))

	var shaft := UP * 1.459
	var iron := Color("566567")
	for side in [-1, 1]:
		var x: Vector3 = X * side
		var post: Vector3 = x * .716
		_beam(post + UP * .785, post + UP * 1.695, .156, .168, WOOD)
		_beam(post + UP * .793, post + UP * .925, .204, .222, iron)
		_beam(post + UP * 1.59, post + UP * 1.641, .179, .192, iron)
		_beam(post + UP * 1.69, post + UP * 1.755, .207, .22, WOOD)
		_rod(post + UP * 1.75, post + UP * 1.80, .134, BRONZE, 8, .058)
		_rod(shaft + x * .792, shaft + x * .84, .124, iron, 14)
		_rod(shaft + x * .226, shaft + x * .263, .161, WOOD, 16)
		_rod(shaft + x * .263, shaft + x * .282, .149, iron, 16)
		for offset in [-1, 1]:
			var foot: Vector3 = post + Z * offset * .239 - x * .07
			_beam(foot + UP * .791, post + UP * 1.133, .067, .076, WOOD)
			_rod(post + UP * .864, post + UP * .864 + Z * offset * .125, .024, BRONZE)
	_rod(shaft - X * .889, shaft + X * .979, .072, WOOD, 14)
	_rod(shaft - X * .225, shaft + X * .225, .105, WOOD, 14)
	for j in 14:
		var loop := shaft + X * (.029 * j - .206)
		_rod(loop, loop + X * .027, .124, Color("bf914f") * _rand(.91, 1.12), 16)
	var crank := shaft + X * .941
	var turn := crank - UP * .24 + Z * .17
	_beam(crank, turn, .083, .078, iron)
	_rod(turn - X * .06, turn + X * .208, .046, WOOD, 10, .057)
	_rod(turn + X * .19, turn + X * .219, .059, BRONZE, 10)
	_rod(shaft + Z * .114, UP * .978 + Z * .114, .018, Color("ceaa70"))

	# Bucket staves taper towards the bottom. Two hoops bind them below the lip.
	var pail := UP * .416 + Z * .114
	for j in 12:
		var a := _ray(TAU * j / 12)
		var b := _ray(TAU * (j + 1) / 12)
		var top := pail + UP * .31
		var tint := Color("ad703f") * _rand(.8, 1.07)
		_quad(pail + a * .164, top + a * .192, top + b * .192, pail + b * .164, tint)
		_quad(top + a * .192, top + a * .173, top + b * .173, top + b * .192, tint.lightened(.18))
		for h in [.06, .25]:
			var r: float = .169 + .09 * h
			var band: Vector3 = pail + h * UP
			_quad(band + r * a, band + r * a + UP * .029, band + r * b + UP * .029, band + r * b, iron)
	var prev := pail + UP * .232 + X * .194
	for j in 12:
		var angle := PI * (j + 1) / 12
		var next := pail + UP * (.232 + sin(angle) * .337) + X * (.194 * cos(angle))
		_rod(prev, next, .015, iron, 6, .015, false)
		prev = next
	_rod(pail, pail + UP * .163, .174, Color("294443"), 12)

func _pavilion(town):
	# The paving is almost flush so both paths into the pavilion stay walkable.
	_rod(-UP * .17, UP * .033, 1.26, Color("bfb7a3"), 12)
	_course(1.19, 2.226, -.16, .042, 6, 0, STONE)
	_course(1.073, 1.184, .016, .044, 12, 0, Color("81796b"))
	for i in 6:
		var ray := _ray(i * PI / 3)
		var following := _ray((i + 1) * PI / 3)
		var post := ray * 1.832
		var end := following * 1.832
		town.block(PAVILION + Vector2(post.x, post.z), Vector2(.259, .259))
		_rod(post, post + UP * .169, .195, LIGHT_STONE, 10)
		_rod(post + UP * .169, post + UP * .256, .19, STONE, 12, .142)
		_rod(post + UP * .255, post + UP * 2.67, .125, Color("bc4026"), 14, .109)
		for y in [.275, .363, 2.257, 2.345]:
			_rod(post + UP * y, post + UP * (y + .028), .13, BRONZE, 12)
		var tangent := ray.cross(UP)
		_beam(post - tangent * .262 + UP * 2.492, post + tangent * .262 + UP * 2.492, .246, .125, RED)
		_beam(post - ray * .212 + UP * 2.615, post + ray * .322 + UP * 2.615, .22, .13, VERDIGRIS)
		_beam(post - tangent * .373 + UP * 2.743, post + tangent * .373 + UP * 2.743, .19, .125, RED)
		_beam(post - ray * .244 + UP * 2.81, post + ray * .516 + UP * 2.81, .146, .113, BRONZE)
		_beam(post + UP * 2.4, end + UP * 2.4, .158, .141, RED)
		_beam(post + UP * 2.481, end + UP * 2.481, .174, .026, GOLD)
		_beam(post + UP * 2.578, end + UP * 2.578, .126, .151, VERDIGRIS)
		_beam(post + UP * 2.701, end + UP * 2.701, .177, .123, RED)
		_beam(post + UP * 2.053, post.lerp(end, .244) + UP * 2.37, .08, .094, RED)
		_beam(end + UP * 2.053, end.lerp(post, .244) + UP * 2.37, .08, .094, RED)
		# The stepped brackets carry the corner rafters up to each hip.
		var seat := post + UP * 2.897
		var knuckle := ray * 2.417 + UP * 2.984
		_beam(seat, ray * 1.085 + UP * 3.351, .147, .155, WOOD)
		_beam(seat, knuckle, .144, .146, RED)
		_beam(knuckle, ray * 2.822 + UP * 3.209, .128, .132, RED)
		_beam(seat - UP * .073, end + UP * 2.824, .156, .131, WOOD)
		_beam(ray * 1.092 + UP * 3.334, UP * 4.39, .112, .147, WOOD)
		if i % 3 != 1:
			_railing(town, post, end)
		if i % 3 != 0:
			_lantern(ray * 2.45 + UP * 2.545)
		_roof_panel(ray, following)
	_rod(UP * 4.29, UP * 4.49, .196, TILE, 12, .218)
	_rod(UP * 4.49, UP * 4.57, .22, GOLD, 12, .124)
	_rod(UP * 4.57, UP * 4.696, .088, BRONZE, 12, .144)
	_rod(UP * 4.696, UP * 4.83, .144, GOLD, 12, .044)
	_rod(UP * 4.83, UP * 5.02, .052, BRONZE, 8, .008)


func _railing(town, a: Vector3, b: Vector3):
	_beam(a + UP * .22, b + UP * .22, .124, .126, WOOD)
	_beam(a + UP * .7, b + UP * .7, .113, .085, RED)
	_beam(a + UP * .79, b + UP * .79, .154, .083, WOOD)
	for i in range(1, 8):
		var p := a.lerp(b, i / 8.0)
		town.block(PAVILION + Vector2(p.x, p.z), Vector2(.174, .174))
		if i % 2 == 1:
			_beam(p + UP * .277, p + UP * .67, .054, .054, RED)
		else:
			for side in [-1, 1]:
				var mid: Vector3 = p + (b - a) * (.078 * side) + UP * .47
				_rod(p + UP * .275, mid, .023, BRONZE, 5)
				_rod(mid, p + UP * .676, .023, BRONZE, 5)


func _lantern(pos: Vector3):
	_rod(pos - UP * .456, pos + UP * .52, .013, BRONZE, 5)
	_rod(pos - UP * .221, pos - UP * .176, .084, GOLD, 10)
	_rod(pos - UP * .176, pos - UP * .114, .083, RED, 12, .143)
	_rod(pos - UP * .114, pos + UP * .114, .145, Color("e64724"), 12)
	_rod(pos + UP * .114, pos + UP * .176, .143, RED, 12, .083)
	_rod(pos + UP * .176, pos + UP * .221, .084, GOLD, 10)
	for h in [-.12, .106]:
		_rod(pos + UP * h, pos + UP * (h + .016), .148, GOLD, 12)
	_rod(pos - UP * .452, pos - UP * .256, .043, RED, 8, .016)


# Each of six roof pitches has a concave section and an independent lift at the hips.
func _roof_point(a: Vector3, b: Vector3, across: float, rise: float) -> Vector3:
	var height := 2.908 + 1.563 * pow(rise, 1.87)
	height += .393 * pow(absf(2 * across - 1), 3.05) * pow(1 - rise, 2.4)
	return a.lerp(b, across) * lerpf(2.837, .121, rise) + UP * height


func _roof_panel(a: Vector3, b: Vector3):
	const TILES = 17
	const STEPS = 7
	for j in TILES:
		var f := float(j) / TILES
		var g := float(j + 1) / TILES
		var tint := Color("46565e").lerp(Color("2c3d46"), _rand(.18, .98))
		var p := _roof_point(a, b, f, 0)
		var q := _roof_point(a, b, g, 0)
		_beam(p - UP * .078, q - UP * .078, .124, .126, INK)
		_beam(p - UP * .143, q - UP * .143, .069, .048, RED)
		if j > 0:
			var out := a.lerp(b, f).normalized()
			_rod(p - out * .087, p + out * .042, .059, RIDGE, 8)
			_rod(p + out * .037, p + out * .05, .031, Color("8b948c"), 7)
		for k in STEPS:
			var h := float(k + 1) / STEPS
			var r := _roof_point(a, b, f, h)
			var s := _roof_point(a, b, g, h)
			_quad(p, r, s, q, tint)
			if j == 0:
				_rod(p, r, .079, RIDGE, 8, .078, false)
				_rod(p + UP * .091, r + UP * .091, .017, Color("bdad87"), 5, .017, false)
			elif k < 5 or j % 2 == 0:
				_rod(p, r, .033 * (1 - h * .45), RIDGE, 5, .03 * (1 - h * .45), false)
			if j % 3 == 1 and k < 3:
				_beam(p - UP * .076, r - UP * .076, .069, .116, WOOD)
			p = r
			q = s
	var lip := _roof_point(a, b, 0, 0)
	_rod(lip, lip + a * .139 + UP * .132, .084, RIDGE, 8, .061)
	_rod(lip + a * .139 + UP * .132, lip + a * .224 + UP * .349, .061, RIDGE, 8, .009)
	_rod(lip - UP * .081, lip - UP * .304, .009, GOLD, 5)
	_rod(lip - UP * .304, lip - UP * .429, .038, BRONZE, 8, .069)
	_rod(lip - UP * .466, lip - UP * .41, .021, GOLD, 6)

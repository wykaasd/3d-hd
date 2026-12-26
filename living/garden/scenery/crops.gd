extends Node3D
## One draw per plot. The leaf midrib, veins and fruit stripes are vertex painted.
## Mesh coordinates are in metres with zero at the top of the soil mound.

const VARIETIES = preload("res://living/garden/farm.gd").VARIETIES
const UP := Vector3.UP
const PAK := 0
const DAIKON := 1
const SQUASH := 2
const SPROUT := 3
const LEAF_WIDTHS := [-1.0, -0.59, -0.09, 0.09, 0.59, 1.0]
static var _paint: ShaderMaterial
static var _meshes: Dictionary = {}
var _random := RandomNumberGenerator.new()
var _st: SurfaceTool
var _plant: MeshInstance3D
var _wind := 0.0

func setup(type: int, stage: int, salt: int) -> void:
	if not is_instance_valid(_plant):
		_plant = MeshInstance3D.new()
		_plant.name = "Vegetable"
		add_child(_plant)
	var key := Vector3i(type if stage >= 2 else -1, stage, posmod(salt, 2))
	if not _meshes.has(key):
		_random.seed = 8513 * key.z + 1979 * type + 91
		_st = SurfaceTool.new()
		_st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var variety=VARIETIES[type]
		var pigment=Color(variety[7])
		if stage < 2:
			_seedlings(key.z, stage)
		else:
			var ripe=stage==3
			match variety[6]:
				"菜":_pak_choi(ripe,pigment)
				"根":_radishes(ripe,pigment)
				"瓜":_pumpkins(ripe,pigment)
				"穗","葱","玉":_stalks(variety[6],pigment,ripe)
				"芝":_fungi(pigment,ripe)
				_:_shrub(variety[6],pigment,ripe)
		if _meshes.size()>=56:_meshes.erase(_meshes.keys()[0])
		_st.set_material(_material())
		_meshes[key] = _st.commit()
		_st = null
	_plant.mesh = _meshes[key]
	_plant.rotation.y = 0.018 * (posmod(salt * 11, 9) - 4)

func _material() -> ShaderMaterial:
	if not _paint:
		_paint = ShaderMaterial.new()
		_paint.shader = Shader.new()
		_paint.shader.code = """
shader_type spatial;
render_mode cull_disabled, specular_disabled;
varying vec3 field;
float grain(vec2 v) {
	vec3 t=fract(v.xyx*vec3(.1031,.103,.0973));
	t+=dot(t,t.yzx+33.33);
	return fract((t.x+t.y)*t.z);
}
void vertex() {
	field = VERTEX;
	float wave = TIME * 1.83 + MODEL_MATRIX[3].x * 0.9 + MODEL_MATRIX[3].z * 0.56;
	float gust = sin(wave + VERTEX.z * 2.3) + 0.41 * sin(1.74 * wave + VERTEX.x * 3.2);
	VERTEX.x += gust * 0.019 * COLOR.a;
	VERTEX.y += gust * VERTEX.x * 0.013 * COLOR.a;
}
void fragment() {
	if (!FRONT_FACING) NORMAL = -NORMAL;
	float fleck=grain(floor((field.xz+field.xy*vec2(.14,.93))*48.));
	vec3 tone = mix(COLOR.rgb,vec3(dot(COLOR.rgb,vec3(.27,.60,.13))),.132);
	tone*=vec3(.872,.852,.812)*mix(.64,1.,smoothstep(.0,.18,field.y));
	tone+=.061*(fleck-.47);
	ALBEDO = OUTPUT_IS_SRGB ? tone : pow(tone, vec3(2.2));
	ROUGHNESS = 0.92;
}
"""
	return _paint

func _dir(angle: float) -> Vector3:
	return Vector3(cos(angle), 0.0, sin(angle))

func _vertex(v: Vector3, c: Color, w: float) -> void:
	c.a = w
	_st.set_color(c)
	_st.add_vertex(v)

func _tri(a: Vector3, b: Vector3, c: Vector3, col: Color) -> void:
	_st.set_normal((b - a).cross(c - a).normalized())
	_vertex(a, col, _wind)
	_vertex(c, col, _wind)
	_vertex(b, col, _wind)

func _quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, lo: Color, hi: Color, w: float = 0.0, w2: float = 0.0) -> void:
	_st.set_normal((c - a).cross(d - b).normalized())
	_vertex(a, lo, w)
	_vertex(c, hi, w2)
	_vertex(b, lo, w)
	_vertex(a, lo, w)
	_vertex(d, hi, w2)
	_vertex(c, hi, w2)

# A tapered stroke in 3D for the trailing vines, stems and feelers.
func _stroke(a: Vector3, b: Vector3, r: float, s: float, col: Color, n: int = 6) -> void:
	var ax := (b - a).normalized()
	var u := ax.cross(Vector3.RIGHT if absf(ax.x) < 0.84 else UP).normalized()
	var v := ax.cross(u)
	var prev := u
	for i in range(1, n + 1):
		var t := TAU * i / n
		var cur := u * cos(t) + v * sin(t)
		_quad(a + prev * r, a + cur * r, b + cur * s, b + prev * s, col, col)
		prev = cur

# Ring profiles are (height, radius, radial colour). Slightly lean the root
# away from the centre of the bed to make its white shoulder legible from above.
func _rings(p: Vector3, lean: Vector3, rings: Array, n: int) -> void:
	for k in range(1, rings.size()):
		var lo: Array = rings[k-1]
		var hi: Array = rings[k]
		var a := p + (UP + lean) * float(lo[0])
		var b := p + (UP + lean) * float(hi[0])
		var prev := _dir(0)
		for i in range(1, n+1):
			var cur := _dir(-TAU * i / n)
			_quad(a+prev*float(lo[1]), a+cur*float(lo[1]), b+cur*float(hi[1]), b+prev*float(hi[1]), lo[2], hi[2])
			prev = cur

# Each leaf is a bent and cupped strip. x is reach, y height, z half width.
const BLADES := [
	[Vector3(.0,.0,.030), Vector3(.043,.105,.048), Vector3(.073,.182,.057),
	Vector3(.119,.256,.083), Vector3(.158,.327,.128), Vector3(.223,.395,.137),
	Vector3(.277,.426,.116), Vector3(.311,.424,.076), Vector3(.337,.396,.004)],
	[Vector3(0,0,.011), Vector3(.045,.074,.013), Vector3(.085,.124,.038),
	Vector3(.136,.185,.085), Vector3(.150,.209,.051), Vector3(.200,.267,.094),
	Vector3(.218,.278,.058), Vector3(.270,.318,.105), Vector3(.310,.325,.072),
	Vector3(.353,.322,.002)],
	[Vector3(.0,0,.012), Vector3(.084,.094,.018), Vector3(.140,.139,.179),
	Vector3(.200,.157,.138), Vector3(.277,.156,.200), Vector3(.300,.153,.102),
	Vector3(.367,.137,.106), Vector3(.447,.098,.003)],
	[Vector3(.0,0,.009), Vector3(.023,.050,.015), Vector3(.066,.095,.059),
	Vector3(.118,.120,.072), Vector3(.163,.129,.043), Vector3(.178,.125,.001)]
]
func _leaf(origin: Vector3, direction: Vector3, shape: int, size: Vector3, hue: Color, stem: Color) -> void:
	var side := direction.cross(UP)
	var profile: Array = BLADES[shape]
	var prev: Array[Vector3] = []
	var previous := stem
	var weight := 0.0
	var twist := _random.randf_range(-.23, .23)
	for i in profile.size():
		var q: Vector3 = profile[i] * size
		var k := float(i) / (profile.size() - 1)
		var middle := origin + direction*q.x + UP*q.y + side * q.x * k * twist
		var length_dir: Vector3 = (profile[mini(profile.size()-1,i+1)] - profile[maxi(0,i-1)]) * size
		var normal := (UP*length_dir.x - direction*length_dir.y).normalized()
		var row: Array[Vector3] = []
		var new_weight := smoothstep(0.24, 1.0, k) * minf(1.0, size.y)
		var tone := stem.lerp(hue, smoothstep(.20,.51,k)).lightened(.12 * k * k)
		if shape == SQUASH:
			tone = hue.darkened(0.2 * (1.0-k))
		for f: float in LEAF_WIDTHS:
			var curl := q.z * (absf(f) * absf(f) * .33 + f * twist + (.09 if absf(f) < .16 else 0.0))
			if absf(f) > .90:
				curl += q.z * sin(i * 3.3 + f) * .09
			row.append(middle + side * (q.z*f) + normal*curl)
		if i > 0:
			for stripe in range(5):
				var c1 := previous
				var c2 := tone
				if stripe == 2:
					c1 = stem.lerp(hue, .25 * k)
					c2 = stem.lerp(hue, .51 * k)
				elif stripe == 0 or stripe == 4:
					c1 = previous.darkened(.09)
					c2 = tone.darkened(.065)
				elif stripe == 3:
					c1 = previous.lightened(.052)
					c2 = tone.lightened(.052)
				_quad(prev[stripe], prev[stripe+1], row[stripe+1], row[stripe], c1, c2, weight, new_weight)
			# Tapered side veins emerging from each side of the pale rib.
			if shape != SPROUT and i >= 4 and i < profile.size() - 1 and i % 2 == 0:
				_wind = (weight + new_weight) * .5
				for pair in [[2,1], [3,4]]:
					var a: Vector3 = prev[pair[0]] + normal * .003
					var b: Vector3 = row[pair[0]] + normal * .003
					var c: Vector3 = row[pair[1]] + normal * .004
					_tri(a, a.lerp(b, .33), c, hue.lerp(stem, .44))
				_wind = 0.0
		prev = row
		previous = tone
		weight = new_weight

func _seedlings(type: int, stage: int) -> void:
	var count := [3,2,2][type] as int
	for i in count:
		var origin := _dir(TAU * i / count + 1.13) * .27
		if stage == 0:
			for j in 3:
				var seed := origin + _dir(2.09*j) * .073
				_rings(seed, _dir(j) * .65, [[-.008,.026,Color("b87b38")],[.026,.046,Color("ffdc8a")],[.048,.001,Color("fff6c7")]], 6)
		var size := .53 if stage == 0 else 1.14
		var angle := _random.randf_range(-.78,.78)
		if stage == 1:
			_stroke(origin, origin + UP*.089, .021, .015, Color("b7d65e"))
			origin.y += .076
		for j in 2:
			_leaf(origin, _dir(j*PI+angle), SPROUT, Vector3(size,size,size), Color("7dc942") if j else Color("afdd43"), Color("d6f583"))
		if stage == 1:
			_leaf(origin, _dir(angle-1.71), SPROUT, Vector3(.65,1.46,.86), Color("aadd3d"), Color("e2f087"))

func _pak_choi(ripe: bool,pigment:Color) -> void:
	var hearts := [Vector3(-.08,0,-.283),Vector3(-.275,0,.205),Vector3(.253,0,.114)]
	var greens := ["33803c", "62b537", "86c52c", "a2d344"]
	for j in 3:
		var p: Vector3 = hearts[j]
		var s := _random.randf_range(.93,1.02) * (1.0 if ripe else .69)
		var turn := _random.randf_range(.1,TAU)
		var base := Color("c3d8a8") if ripe else Color("87b955")
		var white := Color("f2ffe1") if ripe else Color("cde887")
		_rings(p,Vector3.ZERO,[[-.035,.108*s,base],[.103*s,.126*s,white],[.24*s,.071*s,white],[.31*s,.002,base]],9)
		for i in (11 if ripe else 6):
			var inner := i >= 6
			var a := turn + TAU*(i-6)/5.0+.4 if inner else turn + TAU*i/6.0
			var low := Vector3(1.0, _random.randf_range(.94,1.19),.86)
			var high := Vector3(.58, _random.randf_range(1.28,1.48),.81)
			var shape := (high if inner else low)*s
			var c := Color(greens[(2 if inner else 0) + i%2]).lerp(pigment,.42)
			_leaf(p + UP*(.085*s if inner else .0), _dir(a), PAK, shape, c, white)
		if ripe:
			_leaf(p + UP*.18, _dir(turn), PAK, Vector3(.25,1.27,.59)*s,Color("c1e453"),Color("f7fbd3"))

func _radishes(ripe: bool,pigment:Color) -> void:
	var colors := ["398943","5ba346","83c743","459e47"]
	for j in 2:
		var p := Vector3(-.226,.0,.159) if j==0 else Vector3(.209,.0,-.148)
		if ripe: p.y -= .065
		var lean := Vector3(-.115,0,-.171) if j == 0 else Vector3(.108,0,-.207)
		var height := _random.randf_range(.396,.435) if ripe else .088
		var r := .193 if ripe else .101
		_rings(p,lean,[
			[-.034,r*.66,Color("bc986b")],[height*.23,r*.85,pigment.darkened(.19)],
			[height*.68,r,pigment],[height*.86,r*.93,pigment.lightened(.21)],
			[height*.95,r*.67,pigment.lerp(Color("bcdd6e"),.37)],[height,r*.23,Color("bbdf67")],
			[height,r*.001,Color("8fb34b")]],13)
		if ripe:
			for i in 3:
				var pos := p + (UP+lean) * (height*(.27+.148*i))
				var out := _dir(1.44 + (i-1)*.35)
				var start := pos + out * r*(.873 + .066*i)
				var side := out.cross(UP)
				_tri(start-side*.036, start+side*.047 + UP*.009, start+UP*.015, Color("d9c899"))
		var source := p + (UP + lean) * (height-.014)
		var shift := _random.randf_range(-.22,.22)
		for i in (8 if ripe else 6):
			var vec := _dir(TAU * i / (8 if ripe else 6) + shift)
			var reach := .91 if absf(vec.z) < .5 else .78
			var up := _random.randf_range(.98,1.34) * (1.058 if ripe else .98)
			if vec.z>.3:
				up *= .77
			var size := Vector3(reach,up,1.12)
			_leaf(source,vec,DAIKON,size,Color(colors[(i+j)%4]),Color("d3ea78"))

func _gourd(p: Vector3, r: float, rot: float, ripe: bool,pigment:Color) -> void:
	var paint := [pigment.darkened(.24),pigment.darkened(.09),pigment,pigment.lightened(.19),pigment]
	if not ripe:
		paint = [Color("669327"),Color("8ea73d"),Color("acd342"),Color("d2dc6e"),Color("aec44c")]
	var rings := [
		Vector2(.041,.12), Vector2(.061,.59), Vector2(.225,.83), Vector2(.550,.984),
		Vector2(.938,1.0), Vector2(1.242,.917), Vector2(1.471,.714),
		Vector2(1.536,.427), Vector2(1.456,.226), Vector2(1.29,.002)]
	var count := 40
	for row in range(1,rings.size()):
		var lower: Vector2 = rings[row-1]*r
		var upper: Vector2 = rings[row]*r
		for i in count:
			var a := _dir(rot - TAU * i / count)
			var b := _dir(rot - TAU * (i+1) / count)
			var u := a * float([.889,.983,1.028,.983][i%4])
			var v := b * float([.889,.983,1.028,.983][(i+1)%4])
			var lo1 := p + UP*(lower.x-.036) + u*lower.y
			var lo2 := p + UP*(lower.x-.036) + v*lower.y
			var hi1 := p + UP*(upper.x-.036) + u*upper.y
			var hi2 := p + UP*(upper.x-.036) + v*upper.y
			var low: Color = paint[mini((row-1)>>1,4)]
			var high: Color = paint[mini(row>>1,4)]
			var shadow := float([.06,.0,.0,.123][i%4])
			if i%8 < 4:
				shadow += .039
			_quad(lo1,lo2,hi2,hi1,low.darkened(shadow),high.darkened(shadow))
	var crown := p + UP*(1.34*r-.036)
	var mid := crown + UP*.46*r
	var end := mid + (UP*.256+_dir(rot)*.245)*r
	_stroke(crown,mid,.222*r,.126*r,Color("60832f"),8)
	_stroke(mid,end,.126*r,.139*r,Color("809138"),8)
	_stroke(end,end+UP*.012,.139*r,.002,Color("d5b663"),8)

func _pumpkins(ripe: bool,pigment:Color) -> void:
	var base := Vector3(.0,.018,-.112)
	var shift := _random.randf_range(-.14,.12)
	var leaf_data := [
		[Vector3(-.26,.183,-.19),-1.91,.93], [Vector3(.17,.225,-.212),-1.01,1.0],
		[Vector3(.31,.128,-.023),-.39,.72], [Vector3(-.37,.147,-.03),2.81,.57],
		[Vector3(.11,.056,.25),1.49,.74], [Vector3(-.28,.029,.284),1.99,.70],
		[Vector3(-.044,.249,-.166),-1.47,.9]]
	var greens := ["30754a","509c44","67ac37","5c9d3f","81af44"]
	for i in leaf_data.size():
		var data: Array = leaf_data[i]
		var vec := _dir(float(data[1])+shift)
		var start: Vector3 = data[0]
		var size := float(data[2])*(1.0 if ripe else .839)
		_stroke(base,start,.024,.015,Color("6c943b"))
		_leaf(start,vec,SQUASH,Vector3(size,1.12*size,size),Color(greens[i%5]),Color("b7d35a"))
	for j in 2:
		var begin := Vector3(.424,.037,-.046) if j == 0 else Vector3(-.447,.07,-.142)
		var mid := begin + Vector3(.058 if j == 0 else -.088,.2,-.036)
		_stroke(base,begin,.019,.012,Color("67912a"))
		_stroke(begin,mid,.012,.010,Color("8eb341"))
		var prev := mid
		for i in range(1,20):
			var t := i*.424
			var f := 1.0-i*.042
			var end := mid + Vector3(.071*sin(t)*f,.093*(1.0-cos(t)*f),-.003*i)
			_stroke(prev,end,.010,.009,Color("b2d754"),4)
			prev = end
	if not ripe:
		_gourd(Vector3(-.142,.024,.092),.167,.65+shift,false,pigment)
		for j in 2:
			var stem := Vector3(.26,.275,.037) if j == 0 else Vector3(-.29,.35,-.107)
			_stroke(base,stem,.021,.011,Color("739a26"))
			for i in 5:
				var d := _dir(TAU * i / 5.0)
				var t := d.cross(UP)
				var outer := stem + d*.11+UP*.096
				_tri(stem,outer+t*.063,outer-t*.063,Color("ffae16") if i%2 else Color("ffda3f"))
	else:
		_gourd(Vector3(-.170,.0,.066),.359,2.31+shift,true,pigment)
		_gourd(Vector3(.343,.0,.175),.231,.48+shift,true,pigment)

func _berry(pos:Vector3,r:float,h:float,shade:Color,lean:=Vector3.ZERO):
	_rings(pos,lean,[[0.,.001,shade.darkened(.29)],[h*.18,r*.76,shade.darkened(.17)],[h*.52,r,shade],[h*.85,r*.74,shade.lightened(.09)],[h,.002,shade.lightened(.16)]],7)

func _stalks(kind:String,pigment:Color,ripe:bool):
	var broad=kind=="玉"
	var reed=kind=="葱"
	var count=4 if broad else (14 if reed else 19)
	var gold=pigment if ripe else Color("b6c964")
	for i in count:
		var ray=_dir(i*2.4)
		var p=ray*(.28 if broad else (.11+.41*sqrt(float(i)/count)))
		var h=(1.1 if broad else (.52 if reed else .81))*(1. if ripe else .69)*_random.randf_range(.86,1.12)
		var lean=_dir(i*1.11)*.073
		var tip=p+UP*h+lean
		var greens=Color("578637").lerp(Color("bdc055"),_random.randf_range(.0,.7))
		if reed:greens=pigment
		_stroke(p-UP*.04,tip,.036 if broad else .017,.014 if broad else .007,greens,4)
		for j in (6 if broad else 3):
			var axis=_dir(j*2.38+i)
			var side=axis.cross(UP)*(.068 if broad else .026)
			var base=p.lerp(tip,.18+.12*j)
			var mid=base+axis*.12+UP*(.27 if broad else .16)
			var end=mid+axis*(.18 if broad else .089)-UP*(.064 if not reed else -.13)
			_quad(base-side*.26,base+side*.26,mid+side,mid-side,greens.darkened(.25),greens,.16,.65)
			_tri(mid-side,mid+side,end,greens.lightened(.1))
		if broad:
			_berry(p.lerp(tip,.46)+ray*.058,.086,h*.39,gold,ray*.29)
		elif not reed:
			var seed_axis=_dir(i*1.33)
			var curve=seed_axis*(.215 if ripe else .085)
			_stroke(tip,tip+curve+UP*.076,.012,.006,greens,4)
			for j in 6:
				var t=(j+.5)/6.
				var center=tip+curve*t+UP*(.096*sin(t*2.03))
				var dir=seed_axis*(.5+t*.48)+UP*(1.4-t)
				_stroke(center,center+dir*.087,.029,.014,gold.lerp(Color("fbe9a5"),t*.36),5)

func _flowers(center:Vector3,petal:Color,big:bool):
	for k in (11 if big else 7):
		var ray=_dir(k*TAU/(11 if big else 7))
		var side=ray.cross(UP)*(.048 if big else .024)
		var tip=center+ray*(.181 if big else .094)+UP*(.129 if big else .038)
		var mid=center.lerp(tip,.52)
		_quad(center-side*.18,center+side*.18,mid+side,mid-side,petal.darkened(.19),petal)
		_tri(mid-side,mid+side,tip,petal.lightened(.24))
	_berry(center,.043,.066,Color("ffbf34"))

func _shrub(kind:String,pigment:Color,ripe:bool):
	var green=Color("4e9239")
	var leaf=kind in ["叶","木"]
	var vine=kind in ["葡","藤"]
	var pod=kind=="荚"
	var lotus=kind=="莲"
	var heads=4 if kind in ["花","叶","棉"] else 3
	for j in heads:
		var axis=_dir(TAU*j/heads+.16)
		var p=axis*.29
		var h=(.43 if leaf or lotus else (1.03 if vine else .71))*(1. if ripe else .76)
		if vine:_stroke(p,p+UP*1.07-axis*.21,.027,.02,Color("b68849"))
		var crown=p+UP*(h*_random.randf_range(.91,1.14))+axis*(.029 if not vine else -.18)
		_stroke(p-UP*.06,crown,.032,.012,Color("639747"),5)
		for i in 6:
			var dir=_dir(j*2.34+i*2.1)
			var base=p.lerp(crown,.08+.142*i)
			var col=green.lerp(pigment if leaf else Color("b3cf4e"),.27+.08*i)
			_leaf(base,dir,SQUASH if lotus or leaf else SPROUT,Vector3(.77,.82,.69) if lotus or leaf else Vector3(1.48,1.45,1.37),col,col.lightened(.2))
			if leaf:continue
			if kind in ["棉","花","莲"]:
				if i==5 or (not lotus and i==3):
					var center=base+dir*.12+UP*.12
					if not ripe:_berry(center,.043,.085,Color("afc654"))
					elif kind=="棉":
						for n in 4:_berry(center+_dir(n*1.58)*.055,.079,.137,pigment)
					else:_flowers(center,pigment,lotus)
			elif i in [2,4,5]:
				var tip=base+dir*.142
				_stroke(base,tip,.014,.011,green,4)
				var color=pigment if ripe else Color("91bb48")
				var length=.088 if not ripe else (.237 if vine or pod else .18)
				if kind=="葡":
					for n in 9:
						var spot=tip+_dir(n*2.4)*(.071*(9.-n)/9.)-UP*(length*n/9.)
						_berry(spot,.048,.089,color.lightened(.05*(n%3)))
				else:_berry(tip-UP*length,.038 if pod else .069,length,color,dir*.19)

func _fungi(pigment:Color,ripe:bool):
	for i in 5:
		var p=_dir(i*2.4)*.39
		var h=(.19 if not ripe else .31)*_random.randf_range(.74,1.24)
		var cap=p+UP*h+_dir(i)*.088
		_stroke(p-UP*.03,cap,.061,.038,Color("ca8b4a"))
		var r=h*.72
		_rings(cap,Vector3(.17,.0,.09),[[.0,.01,pigment],[.05,r,Color("ffdc88")],[.089,r*.89,pigment],[.115,r*.63,pigment.darkened(.24)],[.133,.01,pigment]],13)

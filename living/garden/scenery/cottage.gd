extends Node3D
## Farmstead on the old mountain road. Local +Z is the doorway.
## The main building, roof and props share one opaque surface.

const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK
const PLASTER := Color("ffebc5")
const BEAM := Color("633823")
const BARK := Color("392422")
const GRAIN := Color("975432")
const OCHRE := Color("df933f")
const STONE := Color("948674")
const TILE := Color("30353e")
const TILE_CAP := Color("515b63")
const CLAY := Color("aa4928")
const GOLD := Color("ffc357")

var _rng := RandomNumberGenerator.new()
var _st: SurfaceTool

func build(paint: Material) -> void:
	if has_node("House"):
		return
	_rng.seed = 9186
	_st = SurfaceTool.new()
	_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_structure()
	_porch()
	_roof()
	_harvest()
	_st.index()
	var house := MeshInstance3D.new()
	house.name = "House"
	house.mesh = _st.commit()
	house.material_override = paint
	add_child(house)
	_chimney_smoke()
	_st = null

func _vary(col: Color, spread := 0.09) -> Color:
	var v := _rng.randf_range(-spread, spread)
	return col.darkened(-v) if v < 0.0 else col.lightened(v * 0.6)

func _triangle(a: Vector3, b: Vector3, c: Vector3, col: Color) -> void:
	_st.set_normal((b-a).cross(c-a).normalized())
	_st.set_color(col)
	_st.add_vertex(a)
	_st.add_vertex(c)
	_st.add_vertex(b)

func _quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color) -> void:
	_triangle(a, b, c, col)
	_triangle(c, d, a, col)

func _slab(p: Vector3, a: Vector3, b: Vector3, c: Vector3, col: Color) -> void:
	_quad(p-a-b+c, p+a-b+c, p+a+b+c, p-a+b+c, col)
	_quad(p+a-b-c, p-a-b-c, p-a+b-c, p+a+b-c, col)
	_quad(p+a-b+c, p+a-b-c, p+a+b-c, p+a+b+c, col)
	_quad(p-a-b-c, p-a-b+c, p-a+b+c, p-a+b-c, col)
	_quad(p-a+b+c, p+a+b+c, p+a+b-c, p-a+b-c, col)
	_quad(p-a-b-c, p+a-b-c, p+a-b+c, p-a-b+c, col)

func _box(p: Vector3, size: Vector3, col: Color) -> void:
	_slab(p, X*size.x*0.5, Y*size.y*0.5, Z*size.z*0.5, col)

func _bar(a: Vector3, b: Vector3, height: float, depth: float, col: Color) -> void:
	var axis := (b-a).normalized()
	var normal := axis.cross(Y).normalized()
	if normal.is_zero_approx():
		normal = Z
	_slab((a+b)*0.5, (b-a)*0.5, normal.cross(axis)*(height*0.5), normal*(depth*0.5), col)

func _rod(a: Vector3, b: Vector3, ra: float, rb: float, col: Color, n := 8) -> void:
	var axis := (b-a).normalized()
	var u := axis.cross(Y).normalized()
	if u.is_zero_approx():
		u = X
	var v := axis.cross(u)
	var prev := u
	for i in range(1, n+1):
		var theta := TAU * i/n
		var cur := u*cos(theta) + v*sin(theta)
		_quad(a+prev*ra, a+cur*ra, b+cur*rb, b+prev*rb, col)
		_triangle(a, a+cur*ra, a+prev*ra, col)
		_triangle(b, b+prev*rb, b+cur*rb, col)
		prev = cur

func _oval(p: Vector3, r: Vector3, col: Color, n := 8) -> void:
	var rings := [Vector2(-1,0), Vector2(-0.58,0.81), Vector2(0,1),
			Vector2(0.58,0.81), Vector2(1,0)]
	for k in range(4):
		var h: Vector2 = rings[k]
		var g: Vector2 = rings[k+1]
		var prev := X
		for i in range(1,n+1):
			var theta := TAU*i/n
			var cur := X*cos(theta)-Z*sin(theta)
			var a := p+(Y*h.x + prev*h.y)*r
			var c := p+(Y*g.x + cur*g.y)*r
			if k > 0:
				_triangle(a,p+(Y*h.x+cur*h.y)*r,c,col)
			if k < 3:
				_triangle(a,c,p+(Y*g.x+prev*g.y)*r,col)
			prev = cur

func _structure() -> void:
	_box(Vector3(0,0.12,0),Vector3(4.49,0.27,3.29),STONE.darkened(0.27))
	for sign_x in [-1.0,1.0]:
		for i in 9:
			_box(Vector3(i*0.5-2.0,0.115,sign_x*1.602),Vector3(0.489,0.242,0.167),_vary(STONE))
		for i in 7:
			_box(Vector3(sign_x*2.199,0.115,i*0.444-1.332),Vector3(0.165,0.242,0.433),_vary(STONE))
	_box(Vector3(0,1.21,0),Vector3(4.34,1.92,3.15),PLASTER)
	_box(Vector3(0,0.3,0),Vector3(4.52,0.125,3.31),BEAM)
	_box(Vector3(0,2.125,0),Vector3(4.71,0.185,3.34),BEAM)
	for sx in [-1.0,1.0]:
		var side := Vector3(sx*2.156,0,0)
		for sz in [-1.0,1.0]:
			for px in [0.67,2.16]:
				var post := Vector3(sx*px,0,sz*1.588)
				_box(post+Y*1.2, Vector3(0.145,1.96,0.14),_vary(BEAM))
				_box(post+Y*0.21, Vector3(0.189,0.35,0.184),STONE)
				_box(post+Y*1.995, Vector3(0.22,0.12,0.23),GRAIN)
				_box(post+Y*2.09, Vector3(0.28,0.12,0.6),BEAM)
				_bar(post+Y*1.79,post+Y*2.088+Z*sz*0.276,0.099,0.091,GRAIN)
		_box(side+Y*1.2,Vector3(0.15,1.96,0.135),BEAM)
		for i in 7:
			var z0 := -1.58+i*(3.16/7.0)
			var z1 := z0+3.16/7.0
			var a := side+Z*z0+Y*2.12
			var b := side+Z*z1+Y*2.12
			var c := side+Z*z1+Y*(_roof_point(0.85,absf(z1)/2.049).y-0.119)
			var d := side+Z*z0+Y*(_roof_point(0.85,absf(z0)/2.049).y-0.119)
			if sx > 0:
				_quad(a,d,c,b,PLASTER)
			else:
				_quad(a,b,c,d,PLASTER)
			_bar(c+X*0.032*sx,d+X*0.032*sx,0.16,0.13,BEAM)
		_box(side+Y*2.82, Vector3(0.13,1.25,0.13),BEAM)
		_box(side+Y*2.79, Vector3(0.13,0.11,1.66),GRAIN)
		for sz in [-1.0,1.0]:
			for y in [0.65,1.78]:
				_box(side+Y*y+Z*sz*0.791,Vector3(0.107,0.08,1.55),GRAIN)
			_box(side+Y*1.25+Z*sz*0.801,Vector3(0.12,0.81,0.84),BEAM)
			for j in 5:
				_box(side+Y*1.25+Z*(sz*0.801+(j-2)*0.143),Vector3(0.142,0.65,0.101),GOLD)
			_box(side+Y*1.27+Z*sz*0.801,Vector3(0.163,0.047,0.79),BEAM)

func _porch() -> void:
	# Recessed wooden panels with hammered copper door pulls.
	_box(Vector3(0,1.16,1.593),Vector3(1.26,1.72,0.105),BARK)
	for s in [-1.0,1.0]:
		for i in 4:
			var x: float = s*(0.08+i*0.14)
			_box(Vector3(x,1.15,1.64),Vector3(0.135,1.51,0.078),_vary(GRAIN))
		for y in [0.52,1.07,1.82]:
			_box(Vector3(s*0.295,y,1.683),Vector3(0.55,0.066,0.053),BEAM)
		_box(Vector3(s*0.283,1.543,1.692),Vector3(0.42,0.356,0.026),Color("c38847"))
		for j in 4:
			_box(Vector3(s*(0.082+j*0.135),1.546,1.714),Vector3(0.029,0.394,0.03),BEAM)
		_box(Vector3(s*0.285,1.55,1.72),Vector3(0.437,0.034,0.03),BEAM)
		var knob := Vector3(s*0.122,1.18,1.711)
		_rod(knob-Z*0.03,knob+Z*0.018,0.07,0.061,BARK)
		_oval(knob+Z*0.024,Vector3(0.026,0.049,0.032),GOLD)
		_window(s*1.387)
		_lantern(Vector3(s*0.72,1.725,1.972))
	_box(Vector3(0,2.01,1.668),Vector3(1.484,0.14,0.148),GRAIN)
	_box(Vector3(0,0.34,1.698),Vector3(1.28,0.11,0.18),GRAIN)
	for i in 3:
		var size := 1.62-i*0.122
		var step := Vector3(0, 0.045+0.099*i,2.355-0.261*i)
		_box(step,Vector3(size,0.103,0.27),_vary(Color("b3a490")))
		_box(step+Y*0.039,Vector3(size+0.04,0.032,0.287),Color("cabab0"))
		_box(step-Y*0.05,Vector3(size-0.01,0.1+i*0.1,0.25),STONE.darkened(0.15))

func _window(x: float) -> void:
	var c := Vector3(x,1.277,1.607)
	_box(c,Vector3(1.097,0.92,0.101),BEAM)
	_box(c+Z*0.043,Vector3(0.986,0.771,0.048),Color("d39d5f"))
	for k: int in [-1,1]:
		_box(c+Y*(k*0.451),Vector3(1.178,0.077,0.198),GRAIN)
		for i in 3:
			var v := c+X*(k*(0.122+i*0.163))+Z*0.081
			_box(v,Vector3(0.031,0.819,0.037),BEAM)
		_box(c+Y*(k*0.19)+Z*0.083,Vector3(1.01,0.034,0.04),BEAM)
	# Centre diamond.
	for i in 4:
		var a := c+Z*0.093+X.rotated(Z,i*PI*0.5)*0.19
		var b := c+Z*0.093+X.rotated(Z,(i+1)*PI*0.5)*0.19
		_bar(a,b,0.026,0.025,BEAM)

func _lantern(c: Vector3) -> void:
	var red := Color("da2819")
	_rod(c+Y*0.218,c+Y*0.47,0.019,0.017,BARK,6)
	_oval(c,Vector3(0.174,0.252,0.174),red,12)
	_rod(c-Y*0.125,c+Y*0.125,0.156,0.156,Color("f83a1c"),12)
	for k: int in [-1,1]:
		var edge := c+Y*k*0.216
		_rod(edge-Y*0.029,edge+Y*0.029,0.104,0.104,Color("872318"))
		_rod(edge-Y*0.009,edge+Y*0.009,0.108,0.108,GOLD)
		var rim := c+Y*k*0.142
		_rod(rim-Y*0.008,rim+Y*0.008,0.147,0.147,Color("ed8629"))
	_rod(c-Y*0.3,c-Y*0.234,0.029,0.027,GOLD)
	_rod(c-Y*0.449,c-Y*0.295,0.039,0.024,red)

func _roof_point(u: float, t: float) -> Vector3:
	var a := absf(t)
	var flare := pow(absf(u),4.0)
	var y := 2.235+1.398*(1.0-a)*(1.0-0.341*a)+flare*(0.064+0.21*a)
	return Vector3(u*(2.472+0.05*a), y, 2.049*t)

func _ridge(a: Vector3, b: Vector3, w: float, h: float, col: Color) -> void:
	# A three-plane glazed cover tile along one vertical run.
	var left := X*w
	var high := Y*h
	var shoulder := left*0.6
	var bevel := high*0.85
	var a0 := a-left
	var a1 := a-shoulder+bevel
	var a2 := a+shoulder+high
	var a3 := a+left
	var b0 := b-left
	var b1 := b-shoulder+bevel
	var b2 := b+shoulder+high
	var b3 := b+left
	_quad(a0,b0,b1,a1,col.darkened(0.1))
	_quad(a1,b1,b2,a2,col)
	_quad(a2,b2,b3,a3,col.darkened(0.29))

func _roof() -> void:
	# Each slope is a continuous curved base, split into offset, overlapping
	# tile courses. The eaves rise only near the corners.
	const RIBS := 24
	const ROWS := 10
	for s: float in [-1.0,1.0]:
		for row in ROWS:
			var t := row*s/ROWS
			var t2 := (row+1)*s/ROWS
			for i in RIBS:
				var u := i*2.0/RIBS-1.0
				var u2 := (i+1)*2.0/RIBS-1.0
				var a := _roof_point(u,t)
				var b := _roof_point(u,t2)
				var c := _roof_point(u2,t2)
				var d := _roof_point(u2,t)
				var col := _vary(TILE,0.097)
				if s>0.0:
					_quad(a,b,c,d,col)
					_quad(b-Y*0.016,a-Y*0.016,d-Y*0.016,c-Y*0.016,BARK)
				else:
					_quad(b,a,d,c,col)
					_quad(a-Y*0.016,b-Y*0.016,c-Y*0.016,d-Y*0.016,BARK)
				if row>0:
					_bar(a,d,0.012,0.015,col.darkened(0.39))
				if row==ROWS-1:
					_bar(b-Y*0.049,c-Y*0.049,0.101,0.053,TILE.darkened(0.1))
					_bar(b-Y*0.116,c-Y*0.116,0.05,0.047,Color("c0ba9d"))
					_bar(b-Y*0.174,c-Y*0.174,0.081,0.098,BEAM)
			for i in RIBS+1:
				var u := i*2.0/RIBS-1.0
				var a := _roof_point(u,t)
				var b := _roof_point(u,t2)
				var rim := (i==0 or i==RIBS)
				var col := _vary(TILE_CAP,0.096)
				var w := 0.049 if rim else 0.031
				var h := 0.087 if rim else 0.038
				_ridge(a if s>0.0 else b,b if s>0.0 else a,w,h,col)
				if rim:
					_bar(a-Y*0.039,b-Y*0.039,0.113,0.074,TILE)
					_bar(a-Y*0.124,b-Y*0.124,0.057,0.063,PLASTER)
					_bar(a-Y*0.181,b-Y*0.181,0.067,0.077,BEAM)
				if row==ROWS-1:
					var cap := b-Y*0.014
					_rod(cap-Z*s*0.034,cap+Z*s*0.047,w*1.47,w*1.54,TILE_CAP)
					if i%2==0:
						_bar(b-Y*0.191-Z*s*0.49,b-Y*0.191,0.109,0.083,BEAM)
	for i in RIBS:
		var a := _roof_point(i*2.0/RIBS-1.0,0.0)
		var b := _roof_point((i+1)*2.0/RIBS-1.0,0.0)
		_bar(a+Y*0.026,b+Y*0.026,0.111,0.193,TILE_CAP)
		_rod(a+Y*0.099,b+Y*0.099,0.067,0.067,_vary(TILE_CAP))
	for s: float in [-1.0,1.0]:
		var tip := _roof_point(s,0.0)
		_rod(tip+Y*0.066,tip+Y*0.216+X*s*0.056,0.082,0.027,TILE)
		_rod(tip+Y*0.018-X*s*0.044,tip+Y*0.07-X*s*0.14,0.094,0.068,TILE_CAP)
	# One small flue behind the ridge with a rain cap.
	var flue := Vector3(-1.562,3.487,-0.628)
	_box(flue,Vector3(0.351,0.765,0.364),Color("9d816e"))
	for k in 4:
		_box(flue+Y*(0.024+0.096*k),Vector3(0.364,0.011,0.369),Color("826657"))
	_box(flue+Y*0.323,Vector3(0.44,0.074,0.44),STONE)
	_box(flue+Y*0.392,Vector3(0.352,0.042,0.355),BARK)
	# A handful of windblown maple leaves.
	for i in 52:
		var u := clampf(_rng.randfn(-0.61,0.262),-0.963,0.966)
		var t := clampf(_rng.randfn(0.727,0.265),0.082,0.973)
		var p := _roof_point(u,t)+Y*0.029
		var len_leaf := _rng.randf_range(0.029,0.073)
		var dir := Vector2.from_angle(_rng.randf_range(0.0,TAU))*len_leaf
		var shape := Vector3(dir.x,-dir.y*0.53,dir.y)
		var side := Vector3(-dir.y,-dir.x*0.53,dir.x)*0.62
		var leaf := _vary([Color("be4224"),Color("d77f25"),Color("ba6124")][i%3],0.198)
		_quad(p+shape,p-side,p-shape*0.68,p+side,leaf)

func _basket(base: Vector3, size: float, greens: bool) -> void:
	var h := size*1.25
	var top := base+Y*h
	_rod(base,top,size*0.73,size,Color("a86a2c"),12)
	for k in 5:
		var t := k*0.238+0.047
		var r := size*(0.783+t*0.271)
		_rod(base+Y*(t*h-0.011),base+Y*(t*h+0.011),r,r,Color("dfa856"),12)
	for i in 9:
		var radial := (X*cos(i*TAU/9.0)+Z*sin(i*TAU/9.0))*size
		_rod(base+radial*0.761,top+radial*1.025,0.011,0.014,Color("7a4526"),5)
	for i in 7:
		var p := top+Y*0.049 if i==6 else top+(X*cos(i*TAU/6.0)+Z*sin(i*TAU/6.0))*size*0.682
		var shade := Color("83b144") if greens else Color("ef771f")
		_oval(p,Vector3(0.36,0.479,0.36)*size,_vary(shade,0.16),6)
		if greens:
			_oval(p+Y*size*0.293,Vector3(0.207,0.309,0.204)*size,Color("c9d65a"),6)

func _harvest() -> void:
	# Split firewood piled in three diminishing rows on a timber rack.
	for i in 3:
		for j in 6-i:
			var p := Vector3(-1.98+(j+i*0.5)*0.176,0.111+i*0.155,2.126+_rng.randf_range(-0.035,0.029))
			var r := _rng.randf_range(0.069,0.09)
			_rod(p-Z*0.47,p,r,r,_vary(BEAM),7)
			_rod(p,p+Z*0.004,r*0.798,r*0.798,_vary(Color("d49c57")),7)
			_rod(p+Z*0.004,p+Z*0.006,r*0.298,r*0.298,GRAIN,6)
	for x in [-2.087,-0.994]:
		_rod(Vector3(x,0.004,2.02),Vector3(x,0.435,2.02),0.043,0.036,GRAIN)
	_basket(Vector3(1.136,0,2.063),0.252,true)
	_basket(Vector3(1.691,0,2.158),0.226,false)
	var urn := Vector3(2.241,0.308,1.922)
	_oval(urn,Vector3(0.234,0.321,0.231),Color("724233"),11)
	_rod(urn+Y*0.184,urn+Y*0.3,0.152,0.15,CLAY,11)
	_rod(urn+Y*0.284,urn+Y*0.338,0.164,0.169,OCHRE,11)
	_rod(urn+Y*0.337,urn+Y*0.344,0.116,0.116,BARK,11)
	for s: float in [-1.0,1.0]:
		var hook := Vector3(s*1.995,2.018,1.868)
		_rod(hook-Y*0.388,hook,0.011,0.01,OCHRE)
		for i in 4:
			var tilt := (-1.0 if i%2 else 1.0)
			var tip := hook-Y*(0.119+i*0.097)+Z*(0.049*i)
			var cob := tip+X*tilt*0.063-Y*0.136
			_rod(tip,cob,0.012,0.029,Color("ad762b"),6)
			_oval(cob,Vector3(0.061,0.133,0.063),_vary(GOLD,0.183))
			for j in 3:
				var band := cob+Y*((j-1)*0.058)
				_rod(band,band+Y*0.013,0.061,0.061,OCHRE,6)

func _chimney_smoke() -> void:
	_st = SurfaceTool.new()
	_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 7:
		_st.set_uv(Vector2(i/7.0,_rng.randf()))
		_oval(Vector3.ZERO,Vector3(0.89,1.23,1.0),Color.WHITE,7)
	var smoke := MeshInstance3D.new()
	smoke.name = "Smoke"
	smoke.mesh = _st.commit()
	smoke.position = Vector3(-1.562,3.846,-0.628)
	smoke.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	smoke.custom_aabb = AABB(Vector3(-0.6,-0.2,-0.8),Vector3(2.1,1.88,1.6))
	var style := ShaderMaterial.new()
	style.shader = Shader.new()
	style.shader.code = """
shader_type spatial;
render_mode unshaded, depth_draw_never;
varying float age;
void vertex() {
	age = fract(TIME * 0.237 + UV.x);
	VERTEX *= (0.064 + age*0.146) * (0.9+UV.y*0.18);
	VERTEX.x += 0.64*age*age + 0.05*sin(TIME*1.4+age*7.0);
	VERTEX.y += 1.44*age;
	VERTEX.z += 0.052*sin(UV.x*14.0+age*5.0);
}
void fragment() {
	ALBEDO = vec3(0.923,0.865,0.778);
	ALPHA = 0.345*(1.0-age)*smoothstep(0.0,0.09,age);
}
"""
	smoke.material_override = style
	add_child(smoke)

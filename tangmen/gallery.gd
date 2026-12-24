extends Control

# This viewer owns its camera, lights and controls. It never loads a saved game.
const CAST := [
	["唐明伟", "宗主", "tang_mingwei"],
	["谭祥贵", "大师兄", "tan_xianggui"],
	["顾嘉诚", "二师兄", "gu_jiacheng"],
	["谭博之", "三师妹", "tan_bozhi"],
]
const CANVAS := Vector2(1280, 720)
const INK := Color("173332")
const RUSSET := Color("a33728")
const BRASS := Color("aa8655")
const GROUP := -1
const STEP := 1.23
const GROUP_HEIGHT := 3.04
const SOLO_HEIGHT := 2.31

var camera := Camera3D.new()
var brush := SystemFont.new()
var small := SystemFont.new()
var stages: Array[Node3D] = []
var current := GROUP
var yaw := 0.0
var zoom := 1.0
var shift := 0.0
var buttons := {}
var hover := ""
var dragging := false
var start := Vector2.ZERO
var travel := 0.0
var clean := false


func _ready():
	get_window().title = "唐门 · 落霞岭"
	get_viewport().msaa_3d = Viewport.MSAA_4X
	brush.font_names = PackedStringArray(["KaiTi", "STKaiti", "Noto Serif SC", "Microsoft YaHei"])
	small.font_names = PackedStringArray(["Microsoft YaHei", "Noto Sans SC", "PingFang SC"])
	brush.hinting = TextServer.HINTING_NONE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_studio()
	var pigments := {}
	for i in CAST.size():
		var stage := Node3D.new()
		add_child(stage)
		stages.append(stage)
		_plinth(stage)
		var scene := load("res://models/tangmen/%s.glb" % CAST[i][2]) as PackedScene
		var person := scene.instantiate()
		stage.add_child(person)
		_apply_pigments(person, pigments)
	resized.connect(_layout)
	_layout()

func _apply_pigments(person: Node, pigments: Dictionary):
	for item in person.find_children("*", "MeshInstance3D", true, false):
		for i in item.mesh.get_surface_count():
			var surface := item.mesh.surface_get_material(i) as StandardMaterial3D
			if surface == null or not surface.vertex_color_use_as_albedo:
				continue
			if not pigments.has(surface):
				var material := ShaderMaterial.new()
				material.shader = preload("res://tangmen/pigment.gdshader")
				material.set_shader_parameter("rough", surface.roughness)
				material.set_shader_parameter("metal", surface.metallic)
				pigments[surface] = material
			item.set_surface_override_material(i, pigments[surface])

func _studio():
	# Paint the backdrop once. The 3D scene, ink lettering and controls stay live.
	var layer := CanvasLayer.new()
	layer.layer = -2
	add_child(layer)
	var backdrop := SubViewport.new()
	backdrop.size = Vector2i(1920, 1080)
	backdrop.disable_3d = true
	backdrop.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(backdrop)
	var paper := ColorRect.new()
	var wash := ShaderMaterial.new()
	wash.shader = preload("res://tangmen/ridge.gdshader")
	paper.material = wash
	paper.size = backdrop.size
	backdrop.add_child(paper)
	var sprig := Control.new()
	sprig.scale = Vector2.ONE * 1.5
	sprig.draw.connect(_maple.bind(sprig))
	backdrop.add_child(sprig)
	var wall := TextureRect.new()
	wall.texture = backdrop.get_texture()
	wall.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	wall.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	wall.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	wall.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(wall)
	var env := Environment.new()
	env.background_mode = Environment.BG_CANVAS
	env.background_canvas_max_layer = -2
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("f6f4f2")
	env.ambient_light_energy = .321
	add_child(camera)
	var world := WorldEnvironment.new()
	world.environment = env
	add_child(world)
	camera.current = true
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.near = .1
	camera.far = 24.
	var key := _light(-37, -35, "fff3ea", .252)
	key.shadow_enabled = true
	key.shadow_opacity = .68
	key.shadow_bias = .056
	key.shadow_normal_bias = .95
	key.shadow_blur = 3.0
	key.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	key.directional_shadow_max_distance = 10.0
	_light(-14, 52, "daecff", .245)
	_light(-30, 138, "fff4db", .75)

func _maple(art: Control):
	# One arching twig, a pair of side shoots and a scattering of leaves.
	var leaf := PackedVector2Array([Vector2(0, 1), Vector2(-8, 0), Vector2(-12, -6),
		Vector2(-6, -5), Vector2(-10, -14), Vector2(-3, -9), Vector2(0, -21),
		Vector2(3, -9), Vector2(10, -14), Vector2(6, -5), Vector2(12, -6), Vector2(8, 0)])
	var rng := RandomNumberGenerator.new()
	rng.seed = 71
	for twig in [[[1290,0],[1235,16],[1208,34],[1146,43],[1118,55],[1081,60]],
		[[1190,37],[1149,28],[1123,29],[1060,13]],[[1260,10],[1243,50],[1211,64],[1197,92]]]:
		var p := Vector2(twig[0][0],twig[0][1])
		for i in range(1,twig.size()):
			var q := Vector2(twig[i][0],twig[i][1])
			var count: int = twig.size()-i
			art.draw_line(p, q, Color("623b23bd"), .72*count, true)
			for n in 7:
				var origin := p.lerp(q, rng.randf())
				var angle := rng.randf_range(1.,5.4)
				var stem := origin + Vector2(0,-rng.randf_range(2.,14.)).rotated(angle)
				var scale_leaf := rng.randf_range(.45,1.15)
				var tint := RUSSET.lerp(Color("e49740"),rng.randf()*.84)
				var points := Transform2D(angle,Vector2.ONE*scale_leaf,0.,stem) * leaf
				art.draw_line(origin,stem,Color(tint,.6),.7,true)
				art.draw_colored_polygon(points, Color(tint,rng.randf_range(.45,.96)))
			p = q
	for v in [Vector3(1060,81,2.3),Vector3(1190,138,-1.35),Vector3(1244,180,3.9)]:
		var points := Transform2D(v.z,Vector2(.81,.52),0.,Vector2(v.x,v.y)) * leaf
		art.draw_colored_polygon(points, Color(RUSSET,.7))

func _light(pitch: float, angle: float, tint: String, energy: float) -> DirectionalLight3D:
	var lamp := DirectionalLight3D.new()
	lamp.rotation_degrees = Vector3(pitch, angle, 0)
	lamp.light_color = Color(tint)
	lamp.light_energy = energy
	add_child(lamp)
	return lamp

func _plinth(stage: Node3D):
	for data in [[.442, .041, -.021, "2b4946"], [.445, .007, -.01, "d2a463"],
		[.43, .023, -.048, "21302e"], [.432, .005, -.057, "af8651"]]:
		var disc := CylinderMesh.new()
		disc.radial_segments = 96
		disc.top_radius = data[0]
		disc.bottom_radius = data[0]
		disc.height = data[1]
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(data[3])
		mat.roughness = .6
		disc.material = mat
		var part := MeshInstance3D.new()
		part.mesh = disc
		part.position.y = data[2]
		stage.add_child(part)
	_shadow(stage, 1.64, -.061, .38)
	_shadow(stage, .67, .001, .7)

func _shadow(stage: Node3D, width: float, y: float, opacity: float):
	var shade := GradientTexture2D.new()
	shade.fill = GradientTexture2D.FILL_RADIAL
	shade.fill_from = Vector2(.5, .5)
	shade.fill_to = Vector2(1., .5)
	shade.gradient = Gradient.new()
	shade.gradient.offsets = PackedFloat32Array([0., .5, .8, 1.])
	shade.gradient.colors = PackedColorArray([Color(INK, opacity),Color(INK, opacity*.78),
		Color(INK, opacity*.11),Color(INK,0)])
	var mat := StandardMaterial3D.new()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_texture = shade
	var plane := PlaneMesh.new()
	plane.size = Vector2(width, width)
	plane.material = mat
	var part := MeshInstance3D.new()
	part.mesh = plane
	part.position.y = y
	stage.add_child(part)

func _layout():
	if stages.is_empty() or not is_inside_tree() or size.x <= 0 or size.y <= 0: return
	var group := current == GROUP
	var height := GROUP_HEIGHT if group else SOLO_HEIGHT
	camera.size = height * maxf(1., CANVAS.aspect()/size.aspect()) / zoom
	var target_height := .687 if group else .838 + .84 * (1.-1./zoom) + shift
	var aim := Vector3(0., target_height, 0.)
	camera.position = aim + Vector3(0., 1.23, 8.)
	camera.look_at(aim)
	for i in stages.size():
		stages[i].visible = group or current == i
		stages[i].position.x = (i-1.5)*STEP if group else 0.0
		stages[i].rotation.y = yaw
	queue_redraw()

func _choose(i: int):
	current = i
	zoom = 1.
	shift = 0.
	yaw = 0.
	hover = ""
	mouse_default_cursor_shape = CURSOR_ARROW
	buttons.clear()
	_layout()

func _scale_factor() -> float:
	return minf(size.x/CANVAS.x, size.y/CANVAS.y)

func _canvas_point(p: Vector2) -> Vector2:
	return (p - size*.5)/_scale_factor() + CANVAS*.5

func _button_at(p: Vector2) -> String:
	for code in buttons:
		if buttons[code].has_point(p):
			return code
	return ""

func _activate(code: String):
	match code:
		"all": _choose(GROUP)
		"prev": _choose(posmod(current-1, CAST.size()) if current != GROUP else CAST.size()-1)
		"next": _choose(posmod(current+1, CAST.size()))
		"reset": _choose(current)
		"clean":
			clean = not clean
			queue_redraw()
		_:
			if code.is_valid_int(): _choose(code.to_int())

func _input(event: InputEvent):
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_1, KEY_2, KEY_3, KEY_4: _choose(event.keycode-KEY_1)
			KEY_LEFT, KEY_A: _activate("prev")
			KEY_RIGHT, KEY_D: _activate("next")
			KEY_0, KEY_ESCAPE: _activate("all")
			KEY_HOME, KEY_R: _activate("reset")
			KEY_H: _activate("clean")
	if event is InputEventMouseMotion:
		if dragging:
			var d: Vector2 = event.relative / _scale_factor()
			travel += d.length()
			if travel > 4.:
				yaw += d.x*.008
				var limit := .83*(1.-1./zoom)
				shift = clampf(shift + d.y*SOLO_HEIGHT/CANVAS.y/zoom, -2.*limit, limit)
				_layout()
		else:
			var hit := _button_at(_canvas_point(event.position))
			if hover != hit:
				hover = hit
				queue_redraw()
			mouse_default_cursor_shape = CURSOR_POINTING_HAND if hover else CURSOR_ARROW
	if event is InputEventMouseButton:
		var point := _canvas_point(event.position)
		var hit := _button_at(point)
		if event.button_index == MOUSE_BUTTON_LEFT:
			dragging = event.pressed
			if dragging:
				travel = 0.
				start = point
			elif travel <= 4. and point.distance_to(start) <= 4. and hit == _button_at(start):
				_activate(hit)
		if not event.pressed: return
		match event.button_index:
			MOUSE_BUTTON_RIGHT: _activate("all")
			MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN:
				var inward: bool = event.button_index == MOUSE_BUTTON_WHEEL_UP
				if current == GROUP:
					if inward:
						_choose(clampi(roundi((point.x-640.)*GROUP_HEIGHT/CANVAS.y/STEP+1.5), 0, 3))
				else:
					zoom = clampf(zoom * (1.15 if inward else 1./1.15), 1., 3.5)
					var limit := .83*(1.-1./zoom)
					shift = clampf(shift, -2.*limit, limit)
					_layout()

func _label(words: String, x: float, baseline: float, px: int, color: Color, ui := false):
	draw_string(small if ui else brush, Vector2(roundf(x)-160., roundf(baseline)), words,
		HORIZONTAL_ALIGNMENT_CENTER, 320., px, color)

func _rule(x: float, y: float, length: float):
	var p := Vector2(x, y)
	var r := Vector2(length, 0)
	draw_line(p, p+r, Color(BRASS,.75), 1., true)
	var up := Vector2.UP * 3.5
	var right := Vector2.RIGHT * 4.
	draw_colored_polygon([p-up,p-right,p+up,p+right], BRASS)

func _seal(x: float, y: float, words: String):
	var h := words.length()*18.+6.
	var stamp := Rect2(x-11.,y,22.,h)
	draw_rect(stamp,RUSSET)
	draw_rect(stamp.grow(2.),RUSSET,false,.8)
	for i in words.length():
		_label(words[i],x,y+18.+18.*i,17,Color("fff5df"))

func _arrow(x: float, sign_x: float, code: String):
	buttons[code] = Rect2(x-35.,304.,70.,112.)
	var color := RUSSET if hover == code else INK
	draw_arc(Vector2(x,360),21.,0.,TAU,60,Color(color,.4),1.2,true)
	draw_polyline([Vector2(x-3.*sign_x,352),Vector2(x+4.*sign_x,360),Vector2(x-3.*sign_x,368)],color,2.,true)

func _draw():
	if stages.is_empty(): return
	var k := _scale_factor()
	draw_set_transform((size-CANVAS*k)*.5,0.,Vector2.ONE*k)
	buttons.clear()
	if current == GROUP:
		for i in CAST.size():
			var x := 640. + (i-1.5)*CANVAS.y*STEP/GROUP_HEIGHT
			var code := str(i)
			buttons[code] = Rect2(x-126.,84.,252.,560.)
			if clean: continue
			var role: String = CAST[i][1]
			_label(role,x,589.,19,RUSSET,true)
			_rule(x-44.,581.,-27.)
			_rule(x+44.,581.,27.)
			_label(CAST[i][0],x,632.,37,RUSSET if hover == code else INK)
		if clean: return
		_label("唐 门",630.,65.,53,INK)
		_seal(715.,25.,"落霞")
		_rule(530.,46.,-125.)
		_rule(763.,46.,125.)
	else:
		if clean: return
		_arrow(65.,-1.,"prev")
		_arrow(1215.,1.,"next")
		buttons["all"] = Rect2(24.,18.,126.,54.)
		_label("‹  四人合影",84.,52.,17,RUSSET if hover == "all" else INK,true)
		_label("唐 门",217.,204.,26,INK)
		_rule(217.,227.,-44.)
		_rule(217.,227.,44.)
		for i in 3:
			_label(CAST[current][0][i],217.,298.+i*72.,64,INK)
		_seal(165.,396.,CAST[current][1])
	var instruction := "点选人物     ·     拖动旋转     ·     滚轮放大" if current == GROUP else "左右切换     ·     拖动旋转     ·     滚轮缩放"
	if zoom > 1.0:
		draw_rect(Rect2(357,664,566,41),Color("faf6e9e8"))
		instruction = "拖动旋转     ·     上下平移     ·     滚轮缩放"
	var ink := Color(INK,.78)
	_label(instruction,538.,690.,15,ink,true)
	for item in [["reset","R  复位",753.],["clean","H  隐藏",848.]]:
		var code: String = item[0]
		buttons[code] = Rect2(item[2]-45.,662.,90.,40.)
		_label(item[1],item[2],690.,15,RUSSET if hover == code else ink,true)

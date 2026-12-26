extends Node3D

# The original Qingxi linen outfit, 20 columns and eight clockwise headings.
const SHEET := preload("res://art/linen_none_0.png")
const CELL := Vector2i(156,128)
const PIXEL := 1.65 / 96.0
const DURATION := 0.44
const DIRECTIONS = ["front", "frontRight", "right", "backRight", "back", "backLeft", "left", "frontLeft"]

var _body := Node3D.new()
var _actor := AnimatedSprite3D.new()
var _tool := Sprite3D.new()
var _specks: Array[Sprite3D] = []
var _icons: Dictionary = {}
var _walking := false
var _action := ""
var _age := 0.0
var _shadow := MeshInstance3D.new()

func build() -> void:
	if _body.get_parent() != null: return
	add_child(_body)
	_actor.name = "Ahe"
	_body.add_child(_actor)
	_configure(_actor)
	_actor.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	_actor.offset.y = 52 # soles on row 116
	var frames := SpriteFrames.new()
	frames.remove_animation("default")
	for i in 8:
		_clip(frames, i, "idle", 0, 4, 3)
		_clip(frames, i, "walk", 4, 8, 16)
		_clip(frames, i, "reach", 0, 4, 11)
	_actor.sprite_frames = frames
	_actor.play("idle_front")
	_make_shadow()
	_make_tools()
	_refresh(0.0)

func _configure(node: SpriteBase3D) -> void:
	node.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	node.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	node.shaded = false
	node.double_sided = true
	node.pixel_size = PIXEL
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _clip(frames: SpriteFrames, row: int, kind: String, first: int, count: int, fps: int) -> void:
	var anim := StringName(kind+"_"+DIRECTIONS[row])
	frames.add_animation(anim)
	frames.set_animation_speed(anim,fps)
	frames.set_animation_loop(anim, kind!="reach")
	for offset in count:
		var atlas := AtlasTexture.new()
		atlas.atlas = SHEET
		atlas.region = Rect2i(Vector2i((first+offset)*CELL.x,row*CELL.y),CELL)
		atlas.filter_clip = true
		frames.add_frame(anim,atlas)

func _make_shadow() -> void:
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.,.48,.81,1.])
	gradient.colors = PackedColorArray([Color("24131cb5"),Color("291c206b"),Color("38271e1c"),Color("33251a00")])
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(.5,.5)
	texture.fill_to = Vector2(1.,.5)
	texture.width = 96
	texture.height = 96
	var material := StandardMaterial3D.new()
	material.albedo_texture = texture
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var quad := QuadMesh.new()
	quad.size = Vector2(1.32,.77)
	_shadow.mesh = quad
	_shadow.material_override = material
	_shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_shadow)
	_shadow.position.y = .042

# Tiny local pixel props, in the same dark ink and blue-green palette as the tunic.
func _stamp(lines: Array) -> ImageTexture:
	var palette := {
		"#":"271b25","b":"774330","m":"b77742","h":"efb765","y":"ffe6a1",
		"n":"253748","g":"387274","t":"61a4a3","s":"acc7c1","w":"f1f3da",
		"o":"f8973a","r":"aa4b32","v":"436136","p":"89b547","l":"c9db75"
	}
	var w := 0
	for row in lines: w = maxi(w,row.length())
	var img := Image.create(w, lines.size(), false, Image.FORMAT_RGBA8)
	for y in lines.size():
		for x in lines[y].length():
			var key: String = lines[y][x]
			if palette.has(key): img.set_pixel(x,y,Color(palette[key]))
	return ImageTexture.create_from_image(img)

func _make_tools() -> void:
	var hoe := [
		"...................#######.",
		".................##swwttsg#",
		".................#ssstttgn#",
		".................#nnggggnn#",
		".................##nnnnnn#.",
		"###...............#bbmbb#..",
		"#mh#################mmmb##.",
		"#mhhhhhhmmmmmmmmmbmmhmmmmb#",
		"#bbbbmmmmmmmmmmmmmbbbbbbb##",
		"###################nngtn#..",
		"..................#nggts#..",
		"..................#ggttg#..",
		"..................#gttss#..",
		"..................#sswww#..",
		"...................#####..."]
	var can := [
		".....#######...............",
		"...##hmmmmmb#..............",
		"..#hm######mb#.............",
		"..#m#......#b#.........##..",
		"..#m#......#b#.......##hh#.",
		".##############.....#hmmmh#",
		".#ssttsssssttt#......##gmm#",
		"#n#ggggggggggn##....#st###.",
		"#t#ttggggggnngn#..##stn#...",
		"#t#tggggggngggn###sstn#....",
		"#g#ttgggggggggn#sstgn#.....",
		"#g#ttgggggggggnstggn#......",
		"#n#tggggggggggngggn#.......",
		".##gggggggggggngnn#........",
		"..#hmmmmmmmmmmb###.........",
		"..#nnnnnnnnnnnn#...........",
		"...############............"]
	var seed := [
		"..########....",
		"..#hmhmmh#....",
		"...#mmmm#.....",
		"..##rrrbr#....",
		".#yhhhmmbb#...",
		"#hhmyhmmbbb#..",
		"#hhhhhmmmmmb#.",
		"#hmmmbmmmmbb#.",
		"#hmmmmmmmbbb#.",
		".#mbbbbbbmb#..",
		"..#########..."]
	var leaf := [
		"...##..##..##..",
		".##pp##lp##pp#.",
		"#vllppplpppvv#.",
		"#vplpplpppvvv#.",
		".#vpllvlpvvv#..",
		"..#vvwlwsvv#...",
		"...#vwwwwv#....",
		"....#swws#.....",
		".....####......"]
	_icons["till"] = _stamp(hoe)
	_icons["water"] = _stamp(can)
	_icons["fill"] = _icons["water"]
	_icons["sow"] = _stamp(seed)
	_icons["harvest"] = _stamp(leaf)
	_body.add_child(_tool)
	_configure(_tool)
	_tool.visible = false
	var grain := _stamp([".ww.","wwww","wwww",".ww."])
	for i in 11:
		var dot := Sprite3D.new()
		dot.texture = grain
		dot.visible = false
		_configure(dot)
		_body.add_child(dot)
		_specks.append(dot)

func move_anim(moving: bool) -> void:
	_walking = moving

func play_action(kind: String) -> void:
	if not _icons.has(kind):return
	_action = kind
	_age = 0.
	_tool.texture = _icons[kind]
	_refresh(0.)

func _process(delta: float) -> void:
	if _body.get_parent()!=null:_refresh(delta)

func _refresh(dt: float) -> void:
	var cam := get_viewport().get_camera_3d()
	if cam==null:return
	var view := cam.global_basis
	var aim := global_basis.z
	var right := view.x
	var toward := Vector3(-right.z,0.,right.x).normalized()
	var angle := atan2(aim.dot(right),aim.dot(toward))
	var row := posmod(roundi(angle*4./PI),8)
	# Keep the soles directly on their ground position at any camera pitch.
	_body.global_transform = Transform3D(view,global_position+Vector3.UP*.036+view.z*.115)
	_shadow.global_basis = Basis(right, -toward, Vector3.UP)
	_age += dt
	if _age>=DURATION:_action=""
	var active := not _action.is_empty()
	var anim := "reach" if active else ("walk" if _walking else "idle")
	var clip := StringName(anim+"_"+DIRECTIONS[row])
	if _actor.animation!=clip:_actor.play(clip)
	if not active:
		_actor.position = Vector3.ZERO
		_actor.scale = Vector3.ONE
		_tool.visible = false
		for dot in _specks:dot.visible=false
		return
	var t := clampf(_age/DURATION,0.,1.)
	var arc := sin(PI*t)
	var side := -1.0 if sin(angle)<-.2 else 1.0
	var across := absf(sin(angle))
	var bend := arc * (.19 if _action=="harvest" else .105)
	_actor.position = Vector3(sin(angle)*.075*arc,0.,0.)
	_actor.scale.y = 1.-bend
	_actor.frame = clampi(roundi(arc*3.),0,3)
	_tool.visible = true
	var grip := float([16,14,2,8,16,8,2,14][row]) + 4.2*arc*across
	var origin := Vector2(grip,35.*(1.-bend))
	var spin := 0.
	var factor := 1.25
	match _action:
		"till":
			var hit := smoothstep(.19,.54,t)-smoothstep(.69,1.0,t)
			spin = lerpf(.67,-.83,hit)
			origin += Vector2(17,0).rotated(spin)
			origin.y += 4.-hit*5.
			factor = 1.94
		"water":
			spin = -.12-.46*arc
			origin += Vector2(8.,-9.).rotated(spin)
			origin.y+=maxf(0.,aim.dot(view.y))*19.*arc
			factor = 1.48
		"fill":
			spin = .42*arc
			origin += Vector2(6.,-5.-5.*arc)
			factor = 1.48
		"harvest":
			origin += Vector2(4.,-7.+8.*t)
			factor = 1.55
		"sow":
			origin += Vector2(4.,1.)
			spin = -arc*.51
	_tool.flip_h = side<0
	_tool.rotation.z = spin*side
	_tool.scale = Vector3.ONE*factor
	_tool.position = Vector3(origin.x*side*PIXEL,origin.y*PIXEL,.045)
	_spray(t,origin,side,across,aim.dot(view.y))

func _spray(t: float, start: Vector2, side: float, across: float, upward: float) -> void:
	var end := Vector2(maxf(19.,across*53.),clampf(upward*35.,-17.,22.))
	for i in _specks.size():
		var dot := _specks[i]
		var u := (t-.14-i*.036)*2.43
		var scatter := Vector2(sin(i*2.4),cos(i*2.2))
		var p := Vector2.ZERO
		var color := Color.WHITE
		match _action:
			"water","fill":
				var mouth := start+Vector2(18,-7)
				if _action=="fill":mouth=start+Vector2(0,10)
				p=mouth.lerp(end+scatter*4.,u)
				p.y+=3.*sin(PI*u)
				color=Color("b9eef2") if i%3 else Color("65b8d1")
			"sow":
				p=start.lerp(end+scatter*11.,u)
				p.y+=sin(u*PI)*11.
				color=Color("ffcc60")
			_:
				u=(t-.43-i*.011)*2.3
				p=end+scatter*18.*u
				p.y+=sin(u*PI)*(8.+i*.7)
				color=(Color("c68743") if i%2 else Color("82502e")) if _action=="till" else Color("c9d669")
		dot.visible=u>0. and u<1.
		if dot.visible:
			dot.position=Vector3(p.x*side*PIXEL,p.y*PIXEL,.062)
			dot.scale=Vector3.ONE*(.42+i%4*.112)
			dot.modulate=color

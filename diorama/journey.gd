extends "res://river/game.gd"

var pointing=preload("res://diorama/pointing.gd").new()
var facing=0
var sprinting=false
var eased=Vector2.ZERO
var lens_zoom=1.
var want_zoom=1.

func _ready():
	# Half-open rectangles measured on the 3D sets only. Home furniture,
	# village lamps, rails and beds, market bells, lakeside posts and votives.
	footprints=JSON.parse_string(FileAccess.get_file_as_string("res://diorama/sets/footprints.json"))
	view=preload("res://diorama/world.gd").new()
	super()
	if not test_mode:get_window().title="青溪初晓 · 归潮篇"

func recenter():
	super()
	eased=pos
	facing=[0,6,2,4][direction]

func set_mode(m):
	pointing.clear()
	if m=="walk" and mode in ["talk","trial","choose","chapter","knock","drying"]:
		facing=[0,6,2,4][direction]
	super(m)

func walk(dt,move,run):
	var start_pos=pos
	var old=land
	var sprint=run or following
	# Map screen horizontal/vertical motion onto the two axes of the camera.
	super(dt,move.rotated(-deg_to_rad(view.stage.yaw)),run)
	if old!=land:return
	var change=pos-start_pos
	if change.length_squared()>.00001 and mode=="walk":
		var visual=change.rotated(deg_to_rad(view.stage.yaw))
		facing=posmod(roundi(atan2(visual.x,visual.y)*4./PI),8)
		sprinting=sprint
	eased=eased.lerp(pos,1.-exp(-dt*13.))

func tick(dt,move=ZERO,run=false):
	super(dt,move,run)
	lens_zoom=lerpf(lens_zoom,want_zoom,1.-exp(-dt*10.))

func _input(ev):
	if paused:return
	if mode=="walk":
		if ev is InputEventKey and ev.pressed and not ev.echo and ev.keycode==KEY_V:
			view.stage.optics=.8 if view.stage.optics==0. else 0.
			if not clean:toast("景深已开启" if view.stage.optics>0. else "景深已关闭")
			return
		if ev is InputEventMouseButton and ev.pressed and ev.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			want_zoom=clampf(want_zoom+(-.085 if ev.button_index==MOUSE_BUTTON_WHEEL_UP else .085),.72,1.24)
			return
		if ev is InputEventKey and ev.pressed and ev.keycode in [KEY_MINUS,KEY_EQUAL,KEY_0,KEY_KP_ADD,KEY_KP_SUBTRACT]:
			if ev.keycode==KEY_0:want_zoom=1.
			else:want_zoom=clampf(want_zoom+(.085 if ev.keycode in [KEY_MINUS,KEY_KP_SUBTRACT] else -.085),.72,1.24)
			return
	super(ev)

func project_click(p):
	if view.stage.key!=land:view.frame_scene()
	var target=pointing.pick(self,p,false)
	pointing.selected_at=clock
	pointing.clicked=p
	if target:
		pursue(target)
	else:
		navigate(view.stage.ground_at(p))

func mouse(p,pressed):
	if mode=="walk":
		pointing.cursor=p
		if pressed and not clean:
			if pointing.route_box(self).has_point(p):
				clear_route()
				return
			if listening>=0 and Rect2(452,28,371,64).has_point(p):
				listen()
				return
	super(p,pressed)

func _draw():
	super()
	if mode=="walk" and not clean and fade<=.06:
		pointing.feedback(self)
	elif pointing.pointer_on:
		pointing.clear()

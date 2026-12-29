extends SceneTree
## Use a windowed Godot 4.8 editor with --main-pack <release.pck>
## --script <absolute path to this file> -- <screenshot directory>.
## Drive the game only through Godot's input queue and its normal frame loop.
var game
var prefix := "user://playthrough_%d_%d_" % [OS.get_process_id(), Time.get_ticks_usec()]
var output := "D:/修仙/精修部署验收/交互/实玩"
var shots := 0
var events := 0
var failures := 0

func _initialize() -> void:
	run.call_deferred()

func check(ok:bool, label:String) -> bool:
	if not ok:
		failures += 1
		printerr("PLAY FAIL ", label, " ", [game.mode, game.after, game.step, game.land, game.pos, game.pending, game.notice])
	return ok

func frame() -> void:
	await RenderingServer.frame_post_draw

func settle(duration:float) -> void:
	var until:float = game.clock + duration
	while game.clock < until:
		await frame()

func shot(label:String) -> bool:
	await frame()
	var image := root.get_texture().get_image()
	if not check(image != null and image.get_size() == Vector2i(1280,720), "viewport"):return false
	if not check(image.save_png(output.path_join(label + ".png")) == OK, label):return false
	shots += 1
	print("PLAY ", label, " ", [game.mode, game.step, game.land, game.pos, game.pending])
	return true

func send(event:InputEventFromWindow) -> void:
	event.window_id = root.get_window_id()
	Input.parse_input_event(event)
	events += 1
	await frame()

func key(code:Key) -> void:
	for pressed in [true,false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.physical_keycode = code
		event.pressed = pressed
		await send(event)

func click(point:Vector2, hover:String = "") -> bool:
	if not check(Rect2(0,0,1280,720).has_point(point), "offscreen " + str(point)):return false
	var motion := InputEventMouseMotion.new()
	motion.position = point
	motion.global_position = point
	await send(motion)
	if not hover.is_empty():
		await settle(.12)
		if not await shot(hover):return false
	print("PLAY click ", point)
	for pressed in [true,false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		event.position = point
		event.global_position = point
		await send(event)
	return true

func at_head(actor) -> Vector2:
	if not game.view.actors.figures.has(actor):return Vector2.INF
	var body:Sprite3D = game.view.actors.figures[actor][0]
	if not body.visible:return Vector2.INF
	var head := body.to_global(Vector3.UP * float(body.get_meta("sole_height")) * body.pixel_size * .88)
	return game.view.stage.camera.unproject_position(head)

func separated(actor:int) -> bool:
	var gap:=absf(at_head("hero").x-at_head(actor).x)
	print("PLAY head spacing ", actor, " ",gap)
	return check(gap>64.,"dialogue heads overlap")

func arrive(mode:String, step:int, land:int, label:String, after:String = "") -> bool:
	var deadline := Time.get_ticks_msec() + 22000
	while Time.get_ticks_msec() < deadline:
		await frame()
		if game.mode == mode and game.step == step and game.land == land and game.road.is_empty() and game.fade <= .01:
			if not after.is_empty() and not check(game.after == after, label + " dialogue"):return false
			await settle(.84 if mode == "talk" else .38)
			return check(not game.save_error, label + " save") and await shot(label)
		if game.road.is_empty() and game.fade <= .01 and game.age > .45:break
	return check(false, label)

func play() -> bool:
	await settle(.65)
	if not check(game.mode == "title" and game.latest == -1 and game.is_processing() and game.is_processing_input(), "boot"):return false
	if not await shot("01-title"):return false
	if not await click(game.panel.button("title",0).get_center()):return false
	if not check(game.mode == "new", "new game"):return false
	if not await shot("02-new"):return false
	if not await click(game.panel.button("new",0).get_center()):return false
	if not await arrive("talk",0,0,"03-awake","breakfast"):return false
	if not check(game.file_path(0) == prefix + "1.json" and FileAccess.file_exists(game.file_path(0)), "isolated slot"):return false
	await key(KEY_ESCAPE)
	if not await arrive("walk",1,0,"04-home"):return false
	if not await click(at_head(3),"05-mother-head"):return false
	if not check(game.pending == "npc娘", "approaching mother"):return false
	if not await arrive("talk",1,0,"06-mother"):return false
	if not check(game.lines[0][0] == "娘", "wrong mother"):return false
	if not separated(3):return false
	await key(KEY_E)
	if not await arrive("walk",1,0,"07-after-mother"):return false
	if not await click(game.view.hotspot(game.goal()),"08-bowl"):return false
	if not await arrive("talk",1,0,"09-breakfast","out"):return false
	await key(KEY_ESCAPE)
	if not await arrive("walk",2,0,"10-door"):return false
	await key(KEY_TAB)
	if not await arrive("walk",3,1,"11-porch"):return false
	if not await click(game.view.at(game.C.BASKET,14.),"12-basket"):return false
	if not await arrive("talk",3,1,"13-packing","pack"):return false
	await key(KEY_ESCAPE)
	if not await arrive("walk",4,1,"14-to-bridge"):return false
	var marker:Array = game.view.marker()
	if not check(not marker.is_empty(), "bridge marker"):return false
	if not await click(marker[0] * 2.):return false
	if not await arrive("talk",4,1,"15-bridge","cross"):return false
	await key(KEY_ESCAPE)
	if not await arrive("walk",5,1,"16-to-town"):return false
	if not await click(at_head(5),"16a-stone-head"):return false
	if not await arrive("talk",5,1,"16b-stone"):return false
	if not check(game.lines[0][0]=="石头","wrong Stone") or not separated(5):return false
	await key(KEY_E)
	await settle(.35)
	await key(KEY_TAB)
	await settle(.75)
	if not await shot("17-east-road"):return false
	if not await arrive("walk",5,2,"18-town"):return false
	if not await click(at_head(14),"19-shopkeeper-head"):return false
	if not check(game.pending == "npc唐掌柜", "approaching shopkeeper"):return false
	if not await shot("20-approach"):return false
	if not await arrive("talk",5,2,"21-shopkeeper"):return false
	if not check(game.lines[0][0] == "唐掌柜", "wrong shopkeeper") or not separated(14):return false
	await key(KEY_E)
	await settle(.5)
	if not await click(Vector2(1135,385)):return false
	if not await arrive("walk",5,2,"22-square"):return false
	if not await click(at_head(15),"23-child-head"):return false
	if not await arrive("talk",5,2,"24-child"):return false
	if not check(game.lines[0][0]=="小满","wrong child") or not separated(15):return false
	await key(KEY_E)
	await settle(.5)
	await key(KEY_R)
	await settle(.4)
	return check(game.mode=="neighbor" and game.village.npc[1]=="小满","directions") and await shot("25-directions")

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size():output = args[0]
	if DisplayServer.get_name() == "headless" or DirAccess.make_dir_recursive_absolute(output) != OK:
		printerr("This test needs a rendering window and a writable screenshot folder")
		quit(2)
		return
	root.unfocusable = true
	game = load("res://diorama/game.tscn").instantiate()
	game.set_meta("testing", true)
	game.set_meta("prefix", prefix)
	root.add_child(game)
	var ok := await play()
	if not ok:await shot("failure")
	game.queue_free()
	await process_frame
	var path := prefix + "1.json"
	if FileAccess.file_exists(path):DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("PLAYTHROUGH events=", events, " screenshots=", shots, " frames=", Engine.get_process_frames(), " failures=", failures)
	quit(0 if ok else 1)

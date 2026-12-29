extends SceneTree
# Fixed controls for comparing a clean checkout, the new routes, and light presets.
const VIEWS := [
	["start",-3.48,2.66,0.],["bridge",3.5,3.,0.],["willow",8.,1.,.35],
	["east",14.8,3.,-.64],["road",21.,3.,0.],["wagon",28.5,3.,-.37],
	["field",44.,3.,0.],["field_east",43.,3.,-1.2],["field_back",50.,3.,2.73],
	["bend",62.,3.,-.5],["pavilion",73.,3.,.48],["approach",83.,3.,-.8],
	["ford",94.,3.,-.7],["gate",104.,3.,-1.1],["market",123.,4.,-.32],
	["pharmacy",138.,4.,0.],["tower",178.,6.,-.48],["tea",181.,26.,2.9],
	["dock",182.,57.,-.48],["waterfront",168.2,38.,.6],["eastbank",217.2,34.4,.6],
	["town",182.,4.,0.,true],["north",182.,-67.,0.],["ridge",182.,-76.,0.],
	["lake",174.,-99.,.13],["falls",134.,-133.,-.41],["school",164.,-154.,.38],
	["mountain",165.,-139.,.16,true],
]
var game
func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var directory := OS.get_environment("RESULTS")
	if directory.is_empty() or DisplayServer.get_name()=="headless":
		printerr("Set RESULTS to a capture directory and use a graphical driver.")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(directory)
	seed(1703)
	game = load("res://main.tscn").instantiate()
	game.farewell_preview = true # do not load or save any player slot
	root.add_child(game)
	while game.preparing:
		await process_frame
	if game.film.original_camera:game.camera.set_meta("qx_original_rig",true)
	game.music.stop()
	game.muted=true
	game.set_process(false)
	game.set_process_input(false)
	game.ui.clean=true
	game.ui.hide()
	game.reset(false)
	var args := OS.get_cmdline_user_args()
	var level := OS.get_environment("QX_LEVEL")
	game.set_quality(level.to_int() if level else 1,false)
	game.clock=3.5
	game.world_time.preview=182*1440+460
	game.world_time.manual=0
	game.world_time.refresh()
	print("Scenery ",game.scenery.pieces.keys()," crop=",game.scenery.thinned," trees=",game.scenery.shifted)
	var list: Array = VIEWS.duplicate()
	var extra := OS.get_environment("QX_VIEWS")
	if extra:
		list.append_array(JSON.parse_string(extra))
	var report := {}
	for shot in list:
		if args and not args.has(shot[0]): continue
		var point := Vector2(shot[1],shot[2])
		game.trails.cancel(true)
		game.hero.warp(point)
		game.orbit=shot[3]
		var front:=OS.get_environment("QX_FACING")
		game.hero.heading=Vector2.DOWN.rotated(-game.camera_angle()) if front=="viewer" else Vector2.DOWN if front=="south" else Vector2.RIGHT
		if shot.size()>12 and shot[12]!=null:game.hero.heading=Vector2.DOWN.rotated(-float(shot[12])*PI/4.)
		if shot.size()>13:game.film.set_choice(int(shot[13]))
		game.overview=shot.size()>4 and shot[4]
		game.zoom=1.
		game.world_time.preview=182*1440+(shot[5] if shot.size()>5 else 460)
		game.world_time.manual=shot[6] if shot.size()>6 else 0
		game.world_time.refresh()
		# Resolve the current district before opening its atlas and placing pins.
		game.update_view(0.,true)
		game.update_people(0)
		if shot.size()>7 and shot[7]:
			game.trails.toggle(game)
		game.ui.clean=not (shot.size()>8 and shot[8])
		game.ui.visible=not game.ui.clean
		if game.ui.mode:game.ui.show_panel("")
		if shot.size()>9 and shot[9]:
			var panel:String=shot[9]
			if panel=="story" or panel=="read":
				game.world_time.preview=-1
				if panel=="read":game.profile.seen.append("scenery_"+game.trails.SITES[game.trails.current].key)
			else:
				game.ui.show_panel(panel)
				if panel=="atlas":game.ui.page_to(4)
				if panel=="trails" and shot.size()>10:
					game.trails.selected=shot[10]
					if shot.size()>11:game.profile.seen.append_array(shot[11])
		game.ui.queue_redraw()
		for i in 6:
			game.town.step(0.,point.x)
			game.update_view(.1,true)
			await RenderingServer.frame_post_draw
		var image := root.get_texture().get_image()
		var name: String = shot[0]
		var error := image.save_png(directory.path_join(name+".png"))
		if error:
			printerr("failed to save ",name)
			quit(1)
			return
		if OS.get_environment("QX_PLATES")=="1" and game.trails.viewing:
			DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://trails/plates"))
			var sheet:=image.duplicate() as Image
			sheet.resize(768,432,Image.INTERPOLATE_LANCZOS)
			var site=game.trails.SITES[game.trails.current]
			sheet.save_png("res://trails/plates/"+site.key+".png")
		image.resize(480,270,Image.INTERPOLATE_LANCZOS)
		image.save_png(directory.path_join(name+"-small.png"))
		report[name] = {"fov":game.camera.fov,"camera":str(game.camera.transform),"hero":str(game.hero.position),
			"floor":game.hero.floor_at(point),"draws":Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
			"triangles":Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)}
		print(name," ",report[name])
	var f := FileAccess.open(directory.path_join("views.json"),FileAccess.WRITE)
	f.store_string(JSON.stringify(report,"  "))
	f.close()
	for player in game.find_children("*","AudioStreamPlayer",true,false):player.stop()
	game.queue_free()
	for i in 6:await process_frame
	quit(0)

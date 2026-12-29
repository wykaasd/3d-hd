extends SceneTree
## Exercise the real keyboard, click targets, stage and HUD with an in-memory
## checkpoint. Set RIVER_SHOTS to capture the day and night plates graphically.
var g
var prefix = "user://lookout_%s_%s_" % [OS.get_process_id(),Time.get_ticks_usec()]
var output = OS.get_environment("RIVER_SHOTS")
var failures = 0
var checks = 0
var captured = 0

func _initialize():
	run.call_deferred()

func check(ok,description):
	checks += 1
	if not ok:
		failures += 1
		printerr("LOOKOUT ",description," ",[g.land,g.mode,g.pos])
	return ok

func snap(id):
	if output=="" or DisplayServer.get_name()=="headless":return
	g.fade = 0.
	g.banner = 0.
	g.display = 0.
	for i in 4:
		g.queue_redraw()
		await RenderingServer.frame_post_draw
	var img = root.get_texture().get_image()
	if check(img!=null and img.save_png(output.path_join(id+".png"))==OK,"capture "+id):
		captured += 1

func advance(n):
	for i in n:g.tick(.1)
	g.view.frame_scene()

func survey(zone):
	var look = g.lookout
	var picks = look.BOOK[zone]
	g.relocate(zone,picks[0][2])
	var start = g.pos
	var visited = g.voyage.state.views
	if not check(look.available(),"available"):return
	var closest = 0
	for i in picks.size():
		if start.distance_squared_to(picks[i][2])<start.distance_squared_to(picks[closest][2]):
			closest = i
	g.keyboard(KEY_Y)
	if not check(g.mode=="lookout" and look.active==closest,"enter nearest"):return
	g.view.frame_scene()
	g.keyboard(KEY_UP)
	check(look.active==posmod(closest-1,picks.size()),"previous")
	g.keyboard(KEY_DOWN)
	check(look.active==closest,"next")
	g.mouse(look.dot_pos(0),true)
	check(look.active==0,"select first dot")
	g.mouse(look.BUTTONS[0].get_center(),true)
	check(look.active==picks.size()-1,"wrap left")
	g.mouse(look.BUTTONS[1].get_center(),true)
	check(look.active==0,"wrap right")
	advance(24)
	if zone==2:await snap("lookout_hud")
	g.keyboard(KEY_H)
	check(g.clean,"hide HUD")
	for i in picks.size():
		var view = picks[i]
		if i>0:
			g.keyboard(KEY_RIGHT)
			advance(24)
		if not check(look.active==i,"selected "+view[0]):return
		check(g.view.camera_point.distance_to(view[2])<.01 and absf(g.view.stage.width-view[3].x)<.01,"camera "+view[0])
		check(g.pos==start and g.clean,"stationary "+view[0])
		check(g.night_blend<.01,"day "+view[0])
		await snap(view[0]+"_day")
		g.keyboard(KEY_T)
		advance(15)
		check(g.night_blend>.99,"night "+view[0])
		await snap(view[0]+"_night")
		g.keyboard(KEY_T)
		advance(15)
	g.mouse(Vector2(640,360),true)
	check(not g.clean,"click restores HUD")
	g.keyboard(KEY_RIGHT)
	check(look.active==0,"wrap right from last")
	g.keyboard(KEY_LEFT)
	check(look.active==picks.size()-1,"wrap left from first")
	g.keyboard(KEY_Y)
	check(g.mode=="walk" and g.pos==start,"return via Y")
	g.keyboard(KEY_Y)
	g.back()
	check(g.mode=="walk" and g.pos==start,"back")
	g.keyboard(KEY_Y)
	g.mouse(look.BUTTONS[4].get_center(),true)
	check(g.mode=="walk" and g.pos==start,"exit button")
	check(g.voyage.state.views==visited,"journal unchanged")

func run():
	g=load("res://diorama/game.tscn").instantiate()
	g.set_meta("testing",true)
	g.set_meta("prefix",prefix)
	root.add_child(g)
	g.set_process(false)
	g.set_process_input(false)
	if output!="" and DisplayServer.get_name()!="headless":
		check(DirAccess.make_dir_recursive_absolute(output)==OK,"output directory")
	g.snapshots[0]={"version":1,"land":1,"x":955,"y":293,"step":16,"reply":0,"hits":3,"heard":31,"herbs":7,"best":5}
	g.start(0,false)
	g.slot=-1
	g.voyage.state.flags.airborne=true
	g.voyage.state.visits=31
	g.voyage.state.journal.append("ticket")
	g.relocate(0,Vector2(320,235))
	check(not g.lookout.available(),"disabled indoors")
	for zone in [1,2,3,4]:
		await survey(zone)
	if output!="" and DisplayServer.get_name()!="headless":check(captured==25,"all captures")
	print("LOOKOUT checks=",checks," captures=",captured," failures=",failures)
	g.queue_free()
	await process_frame
	if FileAccess.file_exists(prefix+"1.json"):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(prefix+"1.json"))
	quit(0 if not failures else 1)

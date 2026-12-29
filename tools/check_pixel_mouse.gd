extends SceneTree

# Launch with --script res://tools/check_pixel_mouse.gd, or pass the absolute
# path to the same script after --main-pack to exercise a packaged build.
var game
var prefix="user://pixel_click_%d_%d_"%[OS.get_process_id(),Time.get_ticks_usec()]
var errors=0
var clicks=0
var shots=OS.get_environment("PIXEL_SHOTS")

func _initialize():
	run.call_deferred()

func expect(ok,where):
	if not ok:
		printerr("Mouse check failed at ",where," ",[game.mode,game.step,game.land,game.pos,game.notice])
		errors+=1
	return ok

func click(at,right=false):
	var event=InputEventMouseButton.new()
	event.position=at
	event.button_index=MOUSE_BUTTON_RIGHT if right else MOUSE_BUTTON_LEFT
	event.pressed=true
	game._input(event)
	clicks+=1

func select(n):
	click(game.panel.button(game.mode,n).get_center())

func tick(frames):
	for i in frames:game.tick(1./60.)

func arrive():
	for i in 1500:
		if not game.road:break
		game.tick(1./60.)
	tick(40)
	expect(game.road.is_empty() and not game.save_error,"walk or autosave")

func photo(label):
	if shots.is_empty() or DisplayServer.get_name()=="headless":return
	game.queue_redraw()
	await RenderingServer.frame_post_draw
	var pic=root.get_texture().get_image()
	expect(pic.save_png(shots.path_join(label+".png"))==OK,"screenshot")

func go(label,kind="track"):
	if not expect(game.mode=="walk" and not game.goal().is_empty(),"enter "+label):return false
	match kind:
		"mark":
			var mark=game.view.marker()
			if not expect(not mark.is_empty(),"marker "+label):return false
			click(mark[0]*2.)
		"map":
			var spot=game.goal()[0]
			click(game.panel.corner(0).get_center())
			var area=game.panel.map_rect()
			click(area.position+spot*area.size/game.paths[game.land].bounds)
		"gate":
			var spot=game.goal()[0]
			click(game.panel.corner(0).get_center())
			click(game.panel.gate_rect(spot).get_center())
		_:
			click(Vector2(152,73))
	arrive()
	print(label," ",[game.land,game.step,game.mode])
	return errors==0

func read(label):
	if not expect(game.mode=="talk" and game.after==label,"dialogue "+label):return false
	for i in 15:
		if game.mode!="talk":break
		click(Vector2(1083,650))
		tick(9)
	return expect(game.mode!="talk","finish "+label)

func play():
	select(0)
	select(2)
	if not expect(game.mode=="talk" and game.slot==2,"new game"):return
	tick(118)
	await photo("起床")
	click(Vector2(402,653))
	expect(game.automatic,"auto on")
	click(Vector2(410,652))
	click(Vector2(505,660))
	expect(not game.automatic and game.clean,"clean")
	click(Vector2(532,360))
	expect(not game.clean and game.page==0,"restore UI")
	click(Vector2(878,658))
	if not expect(game.mode=="walk" and game.step==1,"skip"):return
	target_click(Vector2(659,281))
	arrive()
	if not read("out"):return
	if not go("home door","gate"):return
	if not expect(game.step==3 and game.land==1,"door"):return
	target_click((game.C.BASKET-game.scroll.round()-Vector2(0,14))*2.)
	arrive()
	if not read("pack"):return
	click(game.panel.corner(3).get_center())
	select(4)
	expect(game.mode=="title","pause to title")
	select(0)
	select(2)
	expect(game.mode=="replace","occupied slot")
	select(0)
	click(Vector2(1122,660),true)
	select(1)
	if not expect(game.mode=="walk" and game.step==4 and game.slot==2,"continue after cancel"):return
	if not go("bridge","mark") or not read("cross"):return
	if not go("town","gate") or not go("pass","gate"):return
	for i in 3:
		if not go("orchid "+str(i),"map") or not read("picked"):return
	if not go("shrine","mark") or not read("knock"):return
	if not expect(game.mode=="knock","wood puzzle"):return
	for k in [0,0,1]:select(k)
	if not read("open"):return
	select(0)
	if not go("hand herbs","mark") or not read("dry"):return
	select(0)
	for i in 3:click(Vector2(1001,47))
	if not expect(game.mode=="chapter" and game.step==9,"three days"):return
	click(Vector2(155,634))
	if not read(""):return
	if not go("message","map") or not read("news"):return
	if not go("east","gate") or not go("queue","map") or not read("lost"):return
	if not go("bell") or not read("found"):return
	if not go("girl","map") or not read("returned"):return
	if not go("ritual","mark") or not read("trial"):return
	for i in 1200:
		if game.mode!="trial":break
		game.tick(1./60.)
		if game.rhythm=="aim" and game.aligned():click(Vector2(959,344))
	if not expect(game.hits==3,"ritual timing") or not read("answer"):return
	select(1)
	if not read("respond"):return
	if not go("west","gate") or not go("pavilion","map") or not read("end"):return
	if not expect(game.step==16 and game.mode=="chapter" and game.reply==1,"ending"):return
	click(Vector2(202,636))
	click(game.panel.corner(1).get_center())
	click(game.panel.ECHO_BUTTON.get_center())
	expect(game.mode=="album","open echoes")
	select(0)
	click(game.panel.ECHO_BUTTON.get_center())
	arrive()
	if not read("heard"):return
	click(game.panel.corner(3).get_center())
	select(4)
	select(2)
	select(2)
	expect(game.mode=="walk" and game.step==16 and game.heard==1,"read slot 3")
	tick(120)
	await photo("回到桥上")

func target_click(flat):
	if game.view.has_method("frame_scene"):
		game.view.frame_scene()
		click(game.view.hotspot(game.goal()))
	else:click(flat)

func run():
	var main=ProjectSettings.get_setting("application/run/main_scene")
	if OS.has_environment("QINGXI_SCENE"):main=OS.get_environment("QINGXI_SCENE")
	game=load(main).instantiate()
	game.set_meta("testing",true)
	game.set_meta("prefix",prefix)
	root.add_child(game)
	game.set_process(false)
	game.set_process_input(false)
	await photo("像素版标题")
	await play()
	expect(game.step==16,"all chapters")
	for i in 3:
		var path=prefix+str(i+1)+".json"
		if FileAccess.file_exists(path):DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	game.queue_free()
	await process_frame
	print("PIXEL mouse events=",clicks," failures=",errors)
	quit(1 if errors else 0)

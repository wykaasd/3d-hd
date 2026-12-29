extends SceneTree
## Isolated, graphical input checks. Includes the final window transform, so a
## click has to reach the painted button through the actual viewport stretch.
const Hud=preload("res://yunxiu/hud.gd")
var game
var output:=OS.get_environment("RESULTS").replace("\\","/").simplify_path()
var count:=0
var issues:=0
var report:={}
func _initialize():
	run.call_deferred()

func test(ok:bool,reason:String):
	count+=1
	if not ok:
		issues+=1
		printerr("FAIL ",reason)

func key(code:Key,ctrl:=false):
	var input:=InputEventKey.new()
	input.keycode=code
	input.pressed=true
	input.ctrl_pressed=ctrl
	root.push_input(input,true)
	input=input.duplicate()
	input.pressed=false
	root.push_input(input,true)

func click(point:Vector2):
	var p:Vector2=root.get_final_transform()*point
	for down in [true,false]:
		var input:=InputEventMouseButton.new()
		input.pressed=down
		input.button_index=MOUSE_BUTTON_LEFT
		input.position=p
		input.global_position=p
		root.push_input(input,false)

func settle(frames:=4):
	for j in frames:
		game.update_view(.1,true)
		game.update_people(0.)
		game.ui.queue_redraw()
		await RenderingServer.frame_post_draw

func shot(id:String):
	await settle()
	var img:=root.get_texture().get_image()
	test(img.get_width()>600 and img.get_height()>340,id+" output area")
	test(img.save_png(output.path_join(id+".png"))==OK,id+" write")
	report[id]={"display":str(root.size),"visible":str(root.get_visible_rect()),
		"camera":str(game.camera.global_position),"district":str(game.hero.here()),"ui":str(game.ui.mode),
		"thumb":str(game.ui.thumb),"transform":str(root.get_final_transform())}
	img.resize(480,roundi(img.get_height()*480./img.get_width()),Image.INTERPOLATE_LANCZOS)
	img.save_png(output.path_join(id+"-small.png"))

func panel(code:Key,expected:String):
	key(code)
	test(game.ui.mode==expected,"open "+expected)
	await shot(expected)
	key(KEY_ESCAPE)
	test(game.ui.mode.is_empty(),"close "+expected)

func district(at:Vector2,tag:String):
	game.hero.warp(at)
	game.orbit=0.
	game.hero.heading=Vector2.DOWN
	await shot(tag)
	var thumb:Rect2=Hud.mini(game.on_ridge,game.in_town)
	test(thumb==game.ui.thumb,"bounds "+tag)
	var full:Rect2=Rect2(0.,0.,1280.,720.)
	for i in 3:test(full.encloses(Hud.control(game.ui,i)),tag+" control")
	test(full.encloses(Hud.journal(game.ui)),tag+" guide")
	click(thumb.get_center())
	test(game.ui.mode=="atlas","miniature "+tag)
	key(KEY_ESCAPE)
	click(Hud.journal(game.ui).get_center())
	test(game.ui.mode=="trails","guide "+tag)
	key(KEY_ESCAPE)
	click(Hud.control(game.ui,0).get_center())
	test(game.muted,tag+" mute")
	key(KEY_N)
	test(not game.muted,tag+" unmute")
	click(Hud.control(game.ui,2).get_center())
	test(game.ui.mode=="pause","pause "+tag)
	key(KEY_ESCAPE)
	if tag!="village":
		key(KEY_V)
		await settle()
		test(game.overview and not game.film.kit.lens.dof_blur_near_enabled,"wide "+tag)
		key(KEY_C)
		await settle()
		test(not game.overview and game.film.kit.lens.dof_blur_near_enabled,"lens "+tag)

func run():
	var folder:=OS.get_user_data_dir().replace("\\","/").simplify_path()
	if DisplayServer.get_name()=="headless" or output.length()<5 or not folder.begins_with(output+"/profile/"):
		printerr("Requires hardware rendering and a temporary APPDATA of RESULTS/profile")
		quit(2)
		return
	seed(1703)
	change_scene_to_file("res://main.tscn")
	while current_scene==null or current_scene.preparing or current_scene.arriving:await process_frame
	game=current_scene
	game.set_process(false)
	game.music.stop()
	game.muted=false
	game.set_quality(1,false)
	game.reset(false)
	print("WINDOW ",root.size," canvas ",root.get_visible_rect()," transform ",root.get_final_transform())
	await district(Vector2(-3.48,2.66),"village")
	await panel(KEY_B,"bag")
	await panel(KEY_M,"atlas")
	await panel(KEY_TAB,"trails")
	key(KEY_F5)
	test(game.ui.mode=="quality","quality")
	await shot("quality")
	var pick=game.ui.quality.lens
	for slot in range(1,9):
		click(pick.bounds(slot).get_center())
		test(game.film.manual==slot,"panel choice "+str(slot))
		if slot in [2,6]:await shot("look"+str(slot))
	click(pick.bounds(9).get_center())
	test(not game.film.bokeh,"panel depth")
	key(KEY_F,true)
	test(game.film.bokeh,"toggle while paused")
	click(pick.bounds(0).get_center())
	test(game.film.manual==0,"panel automatic")
	key(KEY_F5)
	test(game.ui.mode.is_empty(),"close quality")
	await panel(KEY_ESCAPE,"pause")
	for i in [0,2]:
		click(Hud.LIFE[i].get_center())
		await process_frame
		test(game.community.book_open(),"ledger tab "+str(i))
		if game.community.book_open():
			await shot("ledger"+str(i))
			game.community.close_book()
	click(Hud.LIFE[1].get_center())
	while game.community.switching:await process_frame
	test(game.community.in_annex(),"garden")
	if game.community.in_annex():game.community.leave()
	while game.community.switching:await process_frame
	test(not game.community.busy(),"garden return")
	key(KEY_H)
	test(game.ui.clean,"hide")
	await shot("clean")
	key(KEY_H)
	test(not game.ui.clean,"show")
	var before:Vector3=game.camera.global_position
	var lens:CameraAttributesPractical=game.film.kit.lens
	var window:=DisplayServer.window_get_mode()
	for level in range(1,9):
		key(KEY_0+level,true)
		await settle(2)
		test(game.film.manual==level,"look "+str(level))
		test(game.camera.global_position.is_equal_approx(before),"unchanged pose "+str(level))
		test(lens.dof_blur_far_enabled,"lens remains active")
	key(KEY_0,true)
	test(game.film.manual==0,"automatic time")
	key(KEY_F,true)
	await settle(2)
	test(not game.film.bokeh and not lens.dof_blur_far_enabled and not lens.dof_blur_near_enabled,"bokeh off")
	test(DisplayServer.window_get_mode()==window,"ctrl-f kept window mode")
	key(KEY_F,true)
	await settle(2)
	test(game.film.bokeh and lens.dof_blur_far_enabled,"bokeh on")
	var epoch:float=game.world_time.minutes
	key(KEY_F6)
	test(game.world_time.preview>=0,"time preview")
	var season:int=game.world_time.season
	key(KEY_F7)
	test(game.world_time.season!=season,"season preview")
	key(KEY_F8)
	test(game.world_time.manual>=0,"weather")
	key(KEY_F9)
	test(game.world_time.preview<0 and game.world_time.manual==-1 and game.world_time.minutes==epoch,"restore time")
	await district(Vector2(123.,4.),"market")
	await district(Vector2(164.,-142.),"gate")
	var file:=FileAccess.open(output.path_join("report.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"  "))
	file.close()
	game.queue_free()
	await process_frame
	await create_timer(.25).timeout
	print("CONTROLS checks=",count," failures=",issues)
	quit(int(issues>0))

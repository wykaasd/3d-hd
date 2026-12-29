extends SceneTree
## Run from the editor with a fresh, redirected APPDATA inside RESULTS.
## The test refuses to run in an existing player profile.
const MAIN="res://main.tscn"
const TITLE="res://dawn/title.tscn"
const STORY="res://diorama/game.tscn"
const FIRST="user://qingxi_v1.json"
const RIVER="user://qingxi_river_1.json"
const OLD="user://qingxi_pixels_2.json"
var output:=OS.get_environment("RESULTS").replace("\\","/").simplify_path()
var failures:=0
var checks:=0

func _initialize():
	run.call_deferred()

func check(ok:bool,label:String) -> bool:
	checks+=1
	if not ok:
		failures+=1
		printerr("MENU FAIL ",label)
	return ok

func wait_for_scene(path:String):
	for frame in 600:
		if current_scene and current_scene.scene_file_path==path and (path!=MAIN or not current_scene.preparing):
			return current_scene
		await process_frame
	check(false,"timeout "+path)
	quit(1)
	return null

func press(code:Key):
	var e:=InputEventKey.new()
	e.keycode=code
	e.pressed=true
	current_scene._input(e)

func click(at:Vector2):
	var e:=InputEventMouseButton.new()
	e.button_index=MOUSE_BUTTON_LEFT
	e.pressed=true
	e.position=at
	current_scene._input(e)

func shot(label:String):
	if DisplayServer.get_name()=="headless":return
	for i in 4:await RenderingServer.frame_post_draw
	var photo:=root.get_texture().get_image()
	check(photo.save_png(output.path_join(label+".png"))==OK,label)
	photo.resize(560,315,Image.INTERPOLATE_LANCZOS)
	photo.save_png(output.path_join(label+"-small.png"))

func leave_map():
	press(KEY_ESCAPE)
	check(current_scene.ui.mode=="pause","main pause")
	click(Vector2(620,522))
	await wait_for_scene(TITLE)

func leave_story():
	var story=current_scene
	if story.mode=="talk":press(KEY_ESCAPE)
	check(story.mode=="walk","dialogue to walk")
	press(KEY_ESCAPE)
	check(story.mode=="pause","story pause")
	press(KEY_UP)
	press(KEY_E)
	check(story.mode=="title" and story.index==1,"back to story menu")
	for i in 3:press(KEY_DOWN)
	press(KEY_E)
	await wait_for_scene(TITLE)

func run():
	var folder:=OS.get_user_data_dir().replace("\\","/").simplify_path()
	if output.length()<5 or not folder.begins_with(output+"/profile/") or FileAccess.file_exists(FIRST) or FileAccess.file_exists(RIVER) or FileAccess.file_exists(OLD):
		printerr("Requires a fresh APPDATA set to RESULTS/profile")
		quit(2)
		return
	check(ProjectSettings.get_setting("application/run/main_scene")==TITLE or ResourceLoader.get_resource_uid(TITLE)==ResourceUID.text_to_id(ProjectSettings.get_setting("application/run/main_scene")),"title boot")
	check(not ResourceLoader.exists("res://models/ahe.glb") and not ResourceLoader.exists("res://pixel/game.tscn"),"no old launchers or model")
	change_scene_to_file(TITLE)
	if OS.get_cmdline_user_args().has("--trails"):
		var direct=await wait_for_scene(MAIN)
		if not direct:return
		check(direct.trail_demo,"direct tour")
		await leave_map()
		check(current_scene.intro==4. and not FileAccess.file_exists(FIRST),"return from direct tour")
	var title=await wait_for_scene(TITLE)
	if not title:return
	title.intro=4.
	title._process(0.)
	check(title.cursor==1 and title.latest==-1,"new default")
	await shot("menu")
	press(KEY_ENTER)
	check(title.page=="new" and title.cursor==0,"new map slot")
	press(KEY_ENTER)
	var game=await wait_for_scene(MAIN)
	if not game:return
	check(not game.trail_demo and game.profile.stage==0 and game.hero.here().x<0.,"new map village")
	check(FileAccess.file_exists(FIRST) and not FileAccess.file_exists(RIVER),"first save only")
	while game.arriving:await process_frame
	await shot("start")
	await leave_map()
	title=current_scene
	check(title.latest==0 and title.cursor==0,"continue is main")
	var saved:=FileAccess.get_file_as_string(FIRST)
	click(title.region(3).get_center())
	game=await wait_for_scene(MAIN)
	if not game:return
	check(game.trail_demo and game.hero.here().distance_to(Vector2(25.8,3.))<.1,"tour start on wheat road")
	await shot("tour")
	press(KEY_TAB)
	check(game.ui.mode=="trails","tour album")
	await shot("guide")
	press(KEY_ESCAPE)
	game.save_game()
	await leave_map()
	title=current_scene
	check(FileAccess.get_file_as_string(FIRST)==saved,"tour cannot save")
	click(title.region(4).get_center())
	var story=await wait_for_scene(STORY)
	if not story:return
	check(story.mode=="title" and story.latest<0 and story.index==0,"new story")
	await shot("story")
	press(KEY_E)
	check(story.mode=="new" and story.index==0,"new story slot")
	await shot("story_slots")
	press(KEY_E)
	check(story.mode=="talk" and story.step==0 and FileAccess.file_exists(RIVER),"first dialogue")
	story.fade=0.
	story.line_time=1.6
	story.age=1.6
	await shot("waking")
	await leave_story()
	title=current_scene
	check(FileAccess.get_file_as_string(FIRST)==saved and title.latest==0,"no cross-save")
	var historic:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(RIVER))
	historic.erase("voyage")
	historic.stamp=0
	var original:=JSON.stringify(historic)
	var old_save:=FileAccess.open(OLD,FileAccess.WRITE)
	old_save.store_string(original)
	old_save.close()
	click(title.region(4).get_center())
	story=await wait_for_scene(STORY)
	if not story:return
	check(story.latest==0 and story.index==1 and story.snapshots[1] and not story.snapshots[1].has("voyage"),"modern and legacy saves")
	press(KEY_DOWN)
	press(KEY_E)
	press(KEY_DOWN)
	press(KEY_E)
	check(story.slot==1 and story.mode!="load","import legacy")
	await leave_story()
	check(FileAccess.get_file_as_string(OLD)==original and FileAccess.file_exists("user://qingxi_river_2.json"),"legacy preserved and migrated on save")
	var secondary:=FileAccess.get_file_as_string(RIVER)
	press(KEY_ENTER)
	game=await wait_for_scene(MAIN)
	if not game:return
	check(not game.trail_demo and game.save_path==FIRST and game.profile.stage==0,"resume reconstructed map")
	check(FileAccess.get_file_as_string(RIVER)==secondary,"main leaves story untouched")
	print("MENU checks=",checks," failures=",failures)
	game.music.stop()
	game.queue_free()
	await process_frame
	await create_timer(.15).timeout
	quit(int(failures>0))

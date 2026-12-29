extends SceneTree
## Walk through the same transitions as a visitor. Exercises room selection,
## both floors, rotation, light change and restoring the street pose.
var game
var results:=OS.get_environment("RESULTS")
var errors:Array=[]
var samples:=0
var capture:=DisplayServer.get_name()!="headless"
var rooms:Dictionary={}

func _initialize():
	run.call_deferred()

func check(ok:bool,note:String)->void:
	if ok:return
	errors.append(note)
	printerr("FAIL ",note)

func frame(tag:String)->void:
	if not capture or tag.is_empty():return
	for n in 7:await RenderingServer.frame_post_draw
	var img:=root.get_texture().get_image()
	img.save_png(results.path_join(tag+".png"))
	img.resize(480,270,Image.INTERPOLATE_LANCZOS)
	img.save_png(results.path_join(tag+"-small.png"))

func visit(room:String,entrance:Vector2)->void:
	game.hero.warp(entrance)
	game.orbit=.479
	game.zoom=1.115
	game.switch_shop(true,"Inn" if room=="Suite" else room)
	if room=="Suite":game.change_floor(true)
	check(game.shop.visible and game.shop.floor_at(game.hero.here())>=0.,room+" landing")
	check(not game.town.visible and not game.land.visible and not game.ridge.visible,room+" outside")
	var center:Vector2=game.shop.CENTER
	var size:=0
	for k in game.shop.walls:
		if room!="Pharmacy" and not k.begins_with(room):continue
		var wall:MeshInstance3D=game.shop.walls[k]
		check(wall.mesh!=null and wall.material_override is ShaderMaterial,room+" "+k)
		size+=1
	rooms[room]=size
	check(size>=5,room+" parts")
	for pose in [["",0.,2.3,0.,465],["Side",0.,.469,1.65,742],["Reverse",0.,1.47,PI,1060],["Night",0.,.41,.093,1220]]:
		var point:=center+Vector2(pose[1],pose[2])
		check(game.shop.floor_at(point)>=0.,room+" position "+str(point))
		game.hero.warp(point)
		game.orbit=pose[3]
		game.hero.heading=Vector2.DOWN.rotated(-game.orbit)
		game.world_time.preview=182*1440+pose[4]
		game.world_time.refresh()
		game.update_people(0.)
		game.update_view(0.,true)
		for t in [.127,1.69]:
			check(game.camera.is_position_in_frustum(game.hero.position+Vector3.UP*t),room+" frame")
		check(game.camera.position.is_finite(),room+" camera")
		await frame(room+pose[0])
		samples+=1
	if room=="Suite":game.change_floor(false)
	game.switch_shop(false)
	check(not game.shop.visible and game.hero.here().distance_to(entrance)<.01,room+" return")
	check(is_equal_approx(game.orbit,.479) and is_equal_approx(game.zoom,1.115),room+" restored")

func run():
	seed(1703)
	game=preload("res://main.tscn").instantiate()
	game.farewell_preview=true
	root.add_child(game)
	while game.preparing:await process_frame
	game.music.stop()
	game.muted=true
	game.set_process(false)
	game.set_process_input(false)
	game.reset(false)
	game.ui.clean=true
	game.ui.hide()
	game.set_quality(1,false)
	game.world_time.manual=0
	await visit("Pharmacy",game.pharmacy.DOOR)
	await visit("Inn",game.hospitality.INN_DOOR)
	await visit("Suite",game.hospitality.INN_DOOR)
	await visit("Tea",game.hospitality.TEA_DOOR)
	for room in game.hospitality.SHOPS:await visit(room,game.hospitality.SHOPS[room].door)
	print("ROOMS ",rooms," samples=",samples," issues=",errors.size())
	game.queue_free()
	await process_frame
	await process_frame
	quit(0 if errors.is_empty() else 1)

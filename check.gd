extends RefCounted
var game
var failures = 0

func verify(condition,message):
	print("PASS " if condition else "FAIL ",message)
	if not condition: failures+=1

func shot(title):
	if OS.get_cmdline_user_args().has("--seasons") and not title.begins_with("season_"): return
	await game.get_tree().create_timer(0.4).timeout
	await RenderingServer.frame_post_draw
	var image = game.get_viewport().get_texture().get_image()
	image.save_png("res://screenshots/"+title+".png")

func travel(left,depth):
	var end = Vector2(left,depth)
	game.hero.navigate(end)
	for tick in 3600:
		if not game.hero.route: break
		game.hero.move(0.016,Vector2.ZERO,true,0)
	verify(game.hero.here().distance_to(end)<0.09,"path to "+str(end)+" actual "+str(game.hero.here()))
	game.update_view(0,true)
	game.update_people(0)

func run(scene):
	game = scene
	verify(game.hero.sprite is AnimatedSprite3D and game.hero.sprite.sprite_frames.has_animation("run_front"),"original pixel hero")
	verify(game.ui.model.scene_file_path=="res://models/avatar.scn","original inventory and atlas model")
	verify(game.land.get_node("Village/Batch0").multimesh.get_instance_transform(0).basis.determinant()!=0,"mesh transforms")
	await shot("start")
	var start = game.hero.here()
	game.interact()
	verify(game.hero.here()==start and game.hero.route.is_empty() and not game.profile.stage,"E at distance")
	verify(game.music.playing,"music")
	verify(game.profile.slots.count(null)==24,"empty")
	var test_click = InputEventMouseButton.new()
	test_click.button_index = MOUSE_BUTTON_LEFT
	test_click.pressed = true
	test_click.position = game.camera.unproject_position(Vector3(-4.5,0,3))
	game._input(test_click)
	test_click.pressed = false
	game._input(test_click)
	verify(not game.hero.route.is_empty(),"click walking")
	travel(-4,-2.5)
	game.interact()
	verify("chest" in game.profile.claimed,"chest")
	await shot("inside")
	game.ui.show_panel("bag")
	game.ui.equip()
	game.ui.key(KEY_RIGHT)
	game.ui.equip()
	verify(game.profile.gear["衣装"]=="jade" and game.profile.gear["兵器"]=="wood","equip")
	await shot("bag")
	test_click.pressed = true
	test_click.position = game.ui.slot_rect(1).get_center()
	game.ui.mouse(test_click)
	test_click.pressed = false
	test_click.position = game.ui.slot_rect(5).get_center()
	game.ui.mouse(test_click)
	verify(game.profile.slots[5] and game.profile.slots[5].id=="wood","slot drag")
	game.ui.bag_click(Vector2(550,621))
	verify(game.profile.slots[1] and game.profile.slots[1].id=="wood","sort")
	game.ui.show_panel("")
	travel(-2.94,-1.89)
	travel(-2.86,-1.89)
	game.interact()
	verify(game.profile.stage==1,"meal")
	travel(-2.94,0.44)
	game.interact()
	verify(game.profile.stage==2 and game.profile.gear["背饰"]=="pack","basket")
	travel(3.5,3)
	await shot("bridge")
	game.interact()
	verify(game.profile.stage==3,"vista")
	travel(13.61,1.48)
	game.interact()
	verify(game.info.contains("井水"),"well")
	game.ui.show_panel("atlas")
	game.ui.change(1.32,Vector2(630,330))
	verify(game.ui.magnify>1,"atlas zoom")
	game.ui.key(KEY_HOME)
	verify(game.ui.level==4,"locate")
	for level in 5:
		game.ui.page_to(level)
		await RenderingServer.frame_post_draw
	await shot("map")
	game.ui.show_panel("")
	travel(27,3)
	game.until = 0
	await shot("farm")
	travel(42.55,2.04)
	game.interact()
	verify(game.info.contains("沈婶"),"road npc")
	travel(72.16,2.07)
	game.interact()
	verify(game.met,"traveler")
	await shot("pavilion")
	game.ui.show_panel("atlas")
	game.ui.key(KEY_HOME)
	await shot("locate")
	game.ui.show_panel("")
	game.until=0
	travel(84,3)
	verify(game.data.actors.filter(func(actor): return actor.get("town",false)).size()==72,"72 residents")
	verify(game.hero.clear_line(Vector2(78,3),Vector2(116,3)),"west road and bridge")
	verify(game.hero.floor_at(Vector2(94,6))<0 and game.hero.floor_at(Vector2(130,1.35))<0,"river and stall bounds")
	var invalid = []
	for resident in game.actors:
		if not resident.get("town",false): continue
		for index in resident.route.size():
			var start_mark = resident.route[index]
			var end_mark = resident.route[(index+1)%resident.route.size()]
			if not game.hero.clear_line(Vector2(start_mark[0],start_mark[1]),Vector2(end_mark[0],end_mark[1])):
				invalid.append(resident.name)
				for sample in 51:
					var spot=Vector2(start_mark[0],start_mark[1]).lerp(Vector2(end_mark[0],end_mark[1]),sample/50.0)
					if game.hero.floor_at(spot)<0:
						print("BLOCKED ",resident.name,spot)
						break
	verify(invalid.is_empty(),"resident routes "+str(invalid))
	game.ui.clean=true
	await shot("approach")
	travel(94,3)
	await shot("ford")
	travel(103.5,3)
	await shot("gate")
	travel(114,3)
	await shot("market")
	travel(122,4.35)
	game.orbit=-.32
	game.update_view(0,true)
	await shot("inn")
	game.orbit=.35
	travel(135,5)
	await shot("herbs")
	game.orbit=0
	travel(178,6)
	game.orbit=-.48
	game.hero.heading=Vector2.UP
	game.update_view(0,true)
	await shot("plaza")
	game.ui.clean=false
	game.hide_at=0
	await shot("town_start")
	game.orbit=0
	game.overview=true
	game.update_view(0,true)
	game.ui.clean=true
	await shot("tower")
	game.ui.clean=false
	game.overview=false
	travel(181.9,-1.6)
	game.interact()
	verify(game.checked_in,"tower attendant")
	game.ui.show_panel("atlas")
	game.ui.key(KEY_HOME)
	verify(game.ui.sheet().title=="清河镇","town atlas")
	await shot("town_atlas")
	game.ui.show_panel("")
	game.until=0
	game.ui.clean=true
	travel(182,4)
	var initial = game.camera.position
	var hidden = false
	var visible_again = false
	var facings = {}
	for step in 32:
		game.rotate_view(TAU/32)
		game.update_view(0,true)
		facings[game.hero.facing]=true
		var tower = game.town.obstacles[0][0]
		if tower.material_override: hidden=true
		elif hidden: visible_again=true
		if step==15: await shot("reverse")
	verify(hidden and visible_again,"occlusion and restore")
	verify(game.camera.position.distance_to(initial)<.001 and facings.size()==8,"full orbit with 8 facings")
	test_click.button_index=MOUSE_BUTTON_RIGHT
	test_click.position=Vector2(600,300)
	test_click.pressed=true
	game._input(test_click)
	test_click.pressed=false
	game._input(test_click)
	verify(game.hero.route.is_empty(),"right click stays put")
	travel(182,-34)
	var slope_pixel = game.camera.unproject_position(Vector3(182,game.town.ground(Vector2(182,-36)),-36))
	verify(game.pick_ground(slope_pixel).distance_to(Vector2(182,-36))<.01,"slope picking")
	await shot("north")
	travel(182,-68)
	game.orbit=PI
	game.update_view(0,true)
	await shot("hilltop")
	game.orbit=0
	travel(149,-42)
	await shot("academy")
	travel(182,3)
	travel(220,1)
	await shot("east")
	travel(262,3)
	travel(235,46)
	travel(235,58)
	travel(180.6,70)
	game.orbit=2.7
	await shot("dock")
	game.orbit=0
	travel(182,46)
	await shot("south")
	travel(182,24)
	game.orbit=.65
	game.update_view(0,true)
	await shot("lanterns")
	game.orbit=0
	travel(135,46)
	travel(135,57)
	travel(135,5)
	game.ui.clean=false
	travel(79,3)
	travel(-3.48,2.66)
	for kind in ["elder","aunt","granny","farmer"]:
		for person in game.actors:
			if person.kind!=kind: continue
			travel(person.point.x,person.point.y)
			game.interact()
			game.interact()
			verify(game.profile.claimed.count(kind)==1,"reward "+kind)
			break
	game.cycle("衣装")
	game.cycle("兵器")
	verify(game.profile.gear["衣装"]=="ember" and game.profile.gear["兵器"]=="sword","second outfit")
	game.ui.show_panel("bag")
	game.ui.selected = -1
	await shot("collection")
	game.ui.show_panel("")
	game.reset(false)
	game.profile.stage = 0
	game.restore("user://check.json")
	verify(game.profile.stage==3 and game.profile.gear["兵器"]=="sword" and game.profile.seen.has("vista"),"save")
	await check_seasons()
	print("FINISHED failures=",failures)
	game.get_tree().quit(failures)

func check_seasons():
	var calendar=game.world_time
	var original=calendar.minutes
	calendar.restore(359*1440+1439)
	game.update_view(0,true)
	var midnight_sun=game.sunlight.basis.z
	calendar.tick(1.)
	game.update_view(0,true)
	verify(midnight_sun.dot(game.sunlight.basis.z)>.999,"continuous midnight lighting")
	verify(calendar.year==1074 and calendar.month==0 and calendar.minute==0,"new year")
	calendar.restore(original)
	game.ui.show_panel("pause")
	game._process(2.)
	verify(calendar.minutes==original,"pause clock")
	game.ui.show_panel("")
	travel(-4.85,-1.56)
	game.update_view(0,true)
	game.interact()
	verify(game.ui.mode=="rest","bed opens rest")
	await shot("season_rest")
	game.ui.key(KEY_1)
	verify(abs(calendar.minutes-original-120.)<.001,"two hour nap")
	travel(113,-2)
	game.update_view(0,true)
	game.interact()
	verify(game.ui.mode=="rest","inn opens rest")
	game.ui.key(KEY_3)
	verify(calendar.minute==420,"next morning")
	var saved=calendar.minutes
	game.rest(2)
	verify(calendar.minutes==saved,"no remote rest")
	calendar.cycle(KEY_F6)
	calendar.cycle(KEY_F7)
	calendar.cycle(KEY_F8)
	calendar.tick(90)
	verify(game.nearby()=="","preview interaction guard")
	game.save_game()
	verify(calendar.minutes==saved and game.profile.minutes==saved,"preview never changes saved time")
	calendar.cycle(KEY_F9)
	game.restore("user://check.json")
	verify(calendar.minutes==saved and calendar.preview<0 and calendar.manual<0,"load time")
	game.hero.warp(Vector2(122,4.35))
	game.orbit=-.32
	game.hide_at=0
	game.until=0
	game.hero.heading=Vector2.RIGHT
	for scene in [["morning",182,470,0],["dusk",182,1090,0],["night",182,1240,0],["rain",136,915,4],["snow",313,980,7],["spring",42,550,0],["summer",120,605,0]]:
		game.ui.clean=scene[0]!="morning"
		calendar.preview=scene[1]*1440+scene[2]
		calendar.manual=scene[3]
		calendar.refresh()
		game.update_view(0,true)
		game.update_people(0)
		await shot("season_"+scene[0])
		if scene[0]=="night":
			var sleeping=game.actors.filter(func(actor):return actor.name=="方药师")[0]
			verify(not sleeping.sprite.visible and not sleeping.shadow.visible and calendar.darkness>.98,"night shift")
		if scene[0]=="rain": verify(calendar.wet>.9 and calendar.air.z>.9,"wet streets")
		if scene[0]=="snow": verify(calendar.snow>.9 and calendar.winter>.9,"winter snow")
	game.hero.warp(Vector2(46,3))
	game.orbit=0
	calendar.preview=130*1440+580
	calendar.manual=0
	calendar.refresh()
	game.update_view(0,true)
	await shot("season_fields")
	calendar.cycle(KEY_F9)
	game.ui.clean=false

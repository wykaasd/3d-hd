extends RefCounted
const Figure=preload("res://people/figure.gd")
var game
var failures = 0

func verify(condition,message):
	print("PASS " if condition else "FAIL ",message)
	if not condition: failures+=1

func shot(title):
	if OS.get_cmdline_user_args().has("--trades") and not title.begins_with("trade_"):return
	if OS.get_cmdline_user_args().has("--hospitality") and not title.begins_with("stay_"): return
	if OS.get_cmdline_user_args().has("--shop") and not title.begins_with("pharmacy"): return
	if OS.get_cmdline_user_args().has("--seasons") and not title.begins_with("season_"): return
	await game.get_tree().create_timer(0.4).timeout
	await RenderingServer.frame_post_draw
	var image = game.get_viewport().get_texture().get_image()
	var output=OS.get_environment("RESULTS")
	image.save_png((output if output else "res://screenshots").path_join(title+".png"))

func finish_dialogue():
	for press in 16:
		if not game.dialogue.speaker: break
		game.interact()
	verify(not game.dialogue.speaker,"dialogue closed on final press")

func travel(left,depth):
	var end = Vector2(left,depth)
	game.hero.navigate(end)
	for tick in 3600:
		if not game.hero.route: break
		game.hero.move(0.016,Vector2.ZERO,true,0)
	verify(game.hero.here().distance_to(end)<0.09,"path to "+str(end)+" actual "+str(game.hero.here()))
	game.update_view(0,true)
	game.update_people(0)

func check_town_guide():
	var guide=preload("res://qinghe_atlas.gd")
	var start=game.hero.here()
	var places=game.ui.sheet().regions
	var doors=guide.doors(game)
	for n in places.size()+doors.size():
		game.hero.warp(Vector2(178,6))
		game.ui.show_panel("atlas")
		var goal
		if n<places.size():
			goal=guide.APPROACH[places[n].flag]
			guide.click(game.ui,guide.row(n).get_center())
			guide.click(game.ui,guide.GO.get_center())
		else:
			goal=doors[n-places.size()]
			guide.click(game.ui,guide.shop(n-places.size()).get_center())
		for tick in 3600:
			if game.hero.route.is_empty():break
			game.hero.move(.016,Vector2.ZERO,true,0)
		verify(game.ui.mode=="" and game.hero.here().distance_to(goal)<.09,"town guide to "+str(goal))
	game.hero.warp(start)

func run(scene):
	game = scene
	if OS.get_cmdline_user_args().has("--farewell"):
		var completed=load("res://farewell/check.gd").new().run(self)
		game.get_tree().quit(1 if failures or not completed else 0)
		return
	verify(game.hero.sprite.figure is Sprite3D and game.hero.sprite.figure.vframes==8,"eight-direction pixel hero")
	verify(game.ui.model.figure.texture==game.hero.sprite.figure.texture,"inventory uses the in-world character")
	verify(game.actors.filter(func(a): return a.name!="" and a.sprite is Figure and a.sprite.figure is Sprite3D).size()==84,"84 pixel residents")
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
	verify(game.get("farewell")!=null,"basket starts farewell automatically")
	for frame in 190:
		if not game.get("farewell"): break
		game._process(.1)
	verify(game.profile.get("mother_entrusted",false) and not game.get("farewell"),"mother gives instructions")
	travel(3.5,3)
	game._process(.016)
	verify(game.bridge_scene!=null and game.profile.stage==2,"bridge automatic trigger")
	if not game.bridge_scene:return
	game._process(3.3)
	await shot("bridge")
	verify(game.bridge_scene.waiting,"first line appears automatically")
	game._process(1.6)
	verify(game.bridge_scene.stage==1,"bridge line advances without input")
	var press_key=InputEventKey.new()
	press_key.pressed=true
	game._process(4.8)
	verify(game.bridge_scene.gate.visible and game.bridge_scene.peaks.visible and game.hero.here().distance_to(Vector2(3.5,3))<.09,"mountain gate and movement lock")
	verify(game.bridge_scene.gate.traveller.visible,"sword flight")
	await shot("bridge_summit")
	press_key.keycode=KEY_ESCAPE
	game._input(press_key)
	game._process(.35)
	verify(game.bridge_scene!=null,"brief escape cannot skip")
	game._process(.51)
	verify(game.bridge_scene==null and game.profile.seen.has("vista"),"skip commits vista")
	game._process(.016)
	verify(game.bridge_scene==null,"no repeated bridge sequence")
	game.restore("user://check.json")
	verify(game.profile.stage==3 and "vista" in game.profile.seen,"bridge save restored")
	verify(game.profile.stage==3,"vista")
	game.profile.stage=2
	game._process(.016)
	var dialogue_stages=[]
	for tick in 360:
		game._process(.1)
		if not game.bridge_scene: break
		if game.bridge_scene.waiting and not game.bridge_scene.stage in dialogue_stages:
			dialogue_stages.append(game.bridge_scene.stage)
	verify(dialogue_stages==[0,2,3,4],"all bridge lines play without input")
	verify(not game.bridge_scene and game.profile.stage==3 and game.hide_at<=game.clock,"automatic return without discovery popup")
	game._process(.016)
	verify(not game.bridge_scene,"bridge remains complete after automatic playback")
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
	var original_position=game.hero.here()
	var original_orbit=game.orbit
	var original_zoom=game.zoom
	var input=InputEventKey.new()
	input.keycode=KEY_E
	input.pressed=true
	input.echo=true
	game._input(input)
	verify(game.dialogue.speaker and game.dialogue.index==0,"ignore held E")
	var wheel=InputEventMouseButton.new()
	wheel.button_index=MOUSE_BUTTON_WHEEL_UP
	wheel.pressed=true
	game._input(wheel)
	game._process(5.)
	verify(game.dialogue.speaker and game.hero.here()==original_position and game.hero.route.is_empty(),"pause movement and wait for E")
	verify(game.zoom==original_zoom and game.orbit==original_orbit and game.dialogue.weight==1.,"camera locked")
	input.echo=false
	game._input(input)
	verify(game.dialogue.index==1,"one E one sentence")
	finish_dialogue()
	travel(72.16,2.07)
	game.interact()
	verify(game.met,"traveler")
	await shot("pavilion")
	finish_dialogue()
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
	finish_dialogue()
	game.ui.show_panel("atlas")
	game.ui.key(KEY_HOME)
	verify(game.ui.sheet().title=="清河镇","town atlas")
	await shot("town_atlas")
	check_town_guide()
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
	var sight=preload("res://sight.gd").new()
	var sample=game.town.obstacles[0][0]
	var mid=sight.transition(sample,true,.125,false)
	verify(is_equal_approx(mid,.5),"partial fade at 125 ms")
	verify(is_equal_approx(sight.transition(sample,false,.06,false),mid),"hold short occlusion gaps")
	verify(sight.transition(sample,true,.125,false)==1.,"reverse without flashing")
	verify(sight.transition(sample,false,.49,false)==0. and sight.states.is_empty(),"restore after hold")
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
			finish_dialogue()
			game.interact()
			finish_dialogue()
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
	await check_pharmacy()
	await check_hospitality()
	await check_trades()
	# In fixed-fps runs the last sound can still be queued on the audio thread.
	for player in game.find_children("*","AudioStreamPlayer",true,false):
		player.stop()
	await game.get_tree().create_timer(.25).timeout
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
	verify(game.hospitality.visible,"inn opens door")
	travel(111,-6)
	game.interact()
	verify(game.ui.mode=="rest","inn opens rest")
	game.ui.key(KEY_3)
	verify(calendar.minute==420,"next morning")
	var saved=calendar.minutes
	game.rest(2)
	verify(calendar.minutes==saved,"no remote rest")
	travel(113,-2.7)
	game.interact()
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

func check_pharmacy():
	game.world_time.restore(game.world_time.START)
	game.ui.clean=true
	game.hero.warp(Vector2(136,4))
	game.update_view(0,true)
	verify(game.nearby()!="进入回春堂","door distance")
	travel(136,.77)
	game.interact()
	verify(game.shop.visible and game.hero.in_shop and game.inside,"enter pharmacy")
	await shot("pharmacy")
	game.orbit=-.31
	game.zoom=1.07
	game.update_view(0,true)
	await shot("pharmacy_hall")
	if not game.shop.visible: return
	verify(game.hero.floor_at(Vector2(136,-4.5))<0,"counter collision")
	travel(136,-3.17)
	game.interact()
	verify(game.info.contains("小秤"),"pharmacist")
	finish_dialogue()
	game.until=0
	game.orbit=-.42
	game.zoom=1.19
	game.update_view(0,true)
	await shot("pharmacy_counter")
	travel(133.56,-2.4)
	verify(game.nearby()=="翻阅药方","desk")
	travel(138.88,-1.14)
	verify(game.nearby()=="查看药炉","stove")
	travel(138.8,-3.06)
	verify(game.nearby()=="辨认药材","herbs")
	travel(138.88,-1.14)
	game.orbit=.54
	game.zoom=1.04
	game.update_view(0,true)
	await shot("pharmacy_stove")
	game.orbit=PI
	travel(136,.19)
	game.interact()
	verify(not game.shop.visible and not game.hero.in_shop and game.hero.here().distance_to(Vector2(136,.77))<.02,"return to same spot")

func check_hospitality():
	game.world_time.restore(182*1440+525)
	game.hero.warp(Vector2(113,2))
	game.update_view(0,true)
	verify(game.nearby()!="进入长风驿","inn distance")
	travel(113,-2)
	game.interact()
	var rooms=game.hospitality
	verify(rooms.visible and rooms.room=="Inn","enter inn")
	if not rooms.visible: return
	game.ui.clean=true
	game.orbit=-.21
	game.update_view(0,true)
	await shot("stay_hall")
	game.world_time.restore(182*1440+1215)
	game.orbit=.12
	game.zoom=1.06
	game.update_view(0,true)
	await shot("stay_night")
	verify(game.hero.floor_at(Vector2(109.28,-4.29))<0,"table collision")
	var previous=rooms.waiter.point
	var original=game.hero.here()
	game.interact()
	verify(game.hero.here()==original and game.hero.route.is_empty() and game.ui.mode=="","E does not move or rest across hall")
	rooms.wait_time=0.
	rooms.step(game,.28)
	verify(rooms.waiter.point.distance_to(previous)>.15,"waiter serves tables")
	travel(112.57,-4.76)
	game.interact()
	verify(game.info.contains("热馒头"),"waiter dialogue")
	previous=rooms.waiter.point
	rooms.step(game,.24)
	verify(rooms.waiter.point==previous,"waiter pauses to talk")
	game.ui.clean=false
	game.orbit=-.21
	game.zoom=1.32
	game.update_view(0,true)
	await shot("stay_waiter")
	finish_dialogue()
	game.ui.clean=true
	game.until=0
	travel(116.42,-5.47)
	game.interact()
	verify(rooms.room=="Suite","go upstairs")
	if rooms.room!="Suite":return
	game.orbit=-.17
	game.zoom=1.05
	game.update_view(0,true)
	await shot("stay_suite")
	travel(114.62,-6.23)
	game.interact()
	verify(game.info.contains("石阶"),"desk note")
	travel(110,-5.8)
	game.interact()
	verify(game.ui.mode=="rest","guest bed")
	game.ui.key(KEY_3)
	verify(game.world_time.minute==420,"wake in room")
	game.until=0
	travel(113,-2.65)
	game.interact()
	verify(rooms.room=="Inn","go downstairs")
	travel(113,-2.67)
	game.interact()
	verify(not rooms.visible and game.hero.here().distance_to(Vector2(113,-2))<.09,"inn street return")
	game.hero.warp(Vector2(189,26))
	game.update_view(0,true)
	travel(193.2,26)
	game.interact()
	verify(rooms.visible and rooms.room=="Tea","enter teahouse")
	if not rooms.visible:return
	game.orbit=.17
	game.zoom=1.045
	game.update_view(0,true)
	await shot("stay_tea")
	travel(197,26)
	game.interact()
	verify(game.info.contains("春茶"),"tea dialogue")
	finish_dialogue()
	travel(197,29.3)
	game.interact()
	verify(not rooms.visible and game.hero.here().distance_to(rooms.TEA_DOOR)<.09,"teahouse street return")

func check_trades():
	var rooms=game.hospitality
	game.profile.slots.fill(null)
	game.profile.gear={"衣装":"","兵器":"","背饰":""}
	game.profile.coins=0
	game.hero.dress(game.profile.gear)
	for key in rooms.SHOPS:
		var store=rooms.SHOPS[key]
		var start=Vector2(store.door.x,4)
		game.hero.warp(start)
		game.update_view(0,true)
		verify(game.nearby()!="进入"+store.name,key+" door distance")
		travel(store.door.x,store.door.y)
		game.interact()
		verify(rooms.visible and rooms.room==key,key+" entry")
		if not rooms.visible:continue
		game.world_time.restore(182*1440+{"Forge":1110,"Silk":525,"Feast":1030}[key])
		game.ui.clean=true
		game.orbit={"Forge":.19,"Silk":-.14,"Feast":-.23}[key]
		game.zoom=1.04
		game.update_view(0,true)
		await shot("trade_"+key.to_lower())
		var before=game.hero.here()
		game.interact()
		verify(not game.ui.mode and game.hero.here()==before and game.hero.route.is_empty(),key+" no remote trade")
		travel(rooms.CENTER.x,rooms.CENTER.y)
		game.interact()
		verify(game.ui.mode=="trade",key+" counter")
		if game.ui.mode!="trade":return
		if key=="Forge":
			game.ui.key(KEY_ENTER)
			verify(game.profile.coins==0 and not game.owned("wood"),"insufficient money")
		var minutes=game.world_time.minutes
		game.ui.key(KEY_3)
		verify(game.profile.coins==12 and game.world_time.minutes==minutes+60,key+" work")
		if key=="Forge":
			game.profile.slots.fill({"id":"food","count":1})
			game.ui.key(KEY_ENTER)
			verify(game.profile.coins==12 and not game.owned("wood"),"full bag no charge")
			game.profile.slots.fill(null)
		game.ui.key(KEY_2)
		if key=="Silk":
			verify(not game.profile.gear["衣装"],"preview leaves worn outfit unchanged")
			await shot("trade_preview")
		game.ui.key(KEY_ENTER)
		if key=="Feast":
			verify(game.world_time.minutes==minutes+90 and game.profile.coins==8,"restaurant meal")
			game.ui.key(KEY_1)
			game.ui.key(KEY_ENTER)
			game.ui.key(KEY_ENTER)
			var index=game.profile.slots.find_custom(func(entry):return entry!=null and entry.id=="food")
			verify(index>=0 and game.profile.slots[index].count==2 and game.profile.coins==4,"stack food")
		else:
			var id=game.OFFERS[key][1][0]
			verify(game.owned(id) and game.profile.gear[game.data.library[id][1]]==id and game.profile.coins==0,key+" buy and equip")
			game.ui.key(KEY_ENTER)
			verify(game.profile.coins==0 and game.ui.receipt.contains("已穿戴"),"no second charge")
		game.ui.key(KEY_ESCAPE)
		travel(rooms.CENTER.x,rooms.CENTER.y+3.2)
		game.interact()
		verify(not rooms.visible and game.hero.here().distance_to(store.door)<.09,key+" exit")
	game.profile.coins=0
	game.restore("user://check.json")
	verify(game.profile.coins==4 and game.owned("sword") and game.owned("ember"),"trading save")

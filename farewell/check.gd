extends RefCounted

const HOME=Vector2(-2.94,.44)
const LANDING=Vector2(-3.34,.97)
const SAVE="user://check.json"
const Journal=preload("res://dawn/journal.gd")
var test
var g

func expect(value,description):
	test.verify(value,"[farewell] "+description)

func walk_to(p):
	test.travel(p.x,p.y)

func key(code,down=true):
	var event=InputEventKey.new()
	event.keycode=code
	event.pressed=down
	g._input(event)

func click(p):
	var mouse=InputEventMouseButton.new()
	mouse.position=g.camera.unproject_position(Vector3(p.x,g.hero.floor_at(p),p.y))
	mouse.button_index=MOUSE_BUTTON_LEFT
	mouse.pressed=true
	g._input(mouse)
	mouse.pressed=false
	g._input(mouse)

func advance(seconds):
	for n in roundi(seconds*60.):
		g._process(1./60.)

func load_safe():
	g.restore(SAVE)
	g.reset(false)
	g.resume_at_save()

func run(suite):
	test=suite
	g=test.game
	walk_to(Vector2(-2.86,-1.89))
	g.interact()
	expect(g.profile.stage==1,"drink the porridge")
	walk_to(HOME)
	var before=g.profile.duplicate(true)
	expect(not "山门" in str(g.data.maps[3].regions) and not "御剑" in str(g.data.maps[3].regions),"no gate revealed on the pre-bridge map")
	g.profile.slots.fill({"id":"herb","count":1})
	g.interact()
	expect(g.profile.stage==1 and not g.get("farewell") and g.pack.visible and not g.owned("pack") and "porch" not in g.profile.claimed and "满" in g.toast,"full bag blocks trigger and keeps basket")
	g.ui.show_panel("bag")
	g.ui.bag_click(Vector2(550,621))
	g.ui.show_panel("")
	expect(g.profile.slots.count(null)==23 and g.profile.slots[0].count==24,"real bag sort consolidates materials without losing any")
	g.profile=before.duplicate(true)
	g.orbit=.32
	g.zoom=1.17
	g.update_view(0.,true)
	g.hero.route=[Vector2(-4,.4)]
	g.interact()
	expect(g.get("farewell")!=null,"automatic on successful pickup")
	if not g.get("farewell"):return
	expect(g.profile.gear["背饰"]=="pack" and not g.pack.visible,"wear the only basket immediately")
	var safe=JSON.parse_string(FileAccess.get_file_as_string(SAVE))
	g.save_game()
	expect(safe.stage==2 and not safe.mother_entrusted and safe.gear["背饰"]=="pack","pending safe checkpoint, equipment and stage together")
	for k in [KEY_B,KEY_M,KEY_V,KEY_F6,KEY_H]:key(k)
	click(Vector2(-4,1.4))
	expect(not g.ui.mode and not g.ui.clean and not g.hero.route and not g.press and g.world_time.preview<0,"scene locks input and clears path")
	var porch_in_view=true
	var cloth_in_hand=false
	var cloth_tucked=false
	var speech=[]
	var last=""
	for frame in 1090:
		if not g.farewell:break
		g._process(1./60.)
		if g.farewell and g.farewell.active_line in [1,2]:
			var shot=g.get_viewport().get_visible_rect()
			for actor in [g.porch.mother,g.hero.sprite]:
				for h in [0.,actor.height]:
					porch_in_view=porch_in_view and shot.has_point(g.camera.unproject_position(actor.global_position+Vector3.UP*h))
			for child in g.farewell.get_children():
				if child is Control and child.visible and child.get_global_rect().encloses(shot):porch_in_view=false
			cloth_in_hand=g.porch.blue.visible and not g.hero.sprite.fold.visible
		if g.farewell and g.farewell.active_line==4:
			cloth_tucked=not g.porch.blue.visible and g.hero.sprite.fold.visible
		if g.farewell and g.farewell.lines.speaker:
			var current=g.farewell.lines.pages[g.farewell.lines.index]
			if last!=current:
				speech.append(current)
				last=current
		if frame==1050:expect(g.farewell!=null,"still playing at 17.5 s")
	expect(not g.farewell and g.profile.mother_entrusted and g.profile.stage==2,"auto finish after 18 s")
	expect(porch_in_view,"both speakers stay on the porch without a full-screen cutaway")
	expect(cloth_in_hand and cloth_tucked,"the blue fold moves from mother's hand to Ahe's basket")
	expect(speech==["等会儿。","还勒不勒？","不勒了。","药交给回春堂的方先生。","别搁门口。","回来捎包针线。","记着呢。"],"spoken instructions "+str(speech))
	expect(is_equal_approx(g.orbit,.32) and is_equal_approx(g.zoom,1.17) and not g.ui.clean,"camera and HUD restored")
	var final_camera=g.camera.transform
	advance(.2)
	expect(final_camera.is_equal_approx(g.camera.transform),"no camera snap on handoff")
	expect(g.hero.here().distance_to(LANDING)<.01 and not g.hero.route and not g.bridge_scene,"stops on first step before bridge")
	g.hero.heading=Vector2.RIGHT
	g.hero.orient(0.)
	g.porch.place_fold()
	expect(g.hero.sprite.fold.visible,"blue cloth travels with the basket")
	g.profile.gear["背饰"]=""
	g.porch.place_fold()
	expect(not g.hero.sprite.fold.visible,"no floating cloth when the basket is unequipped")
	g.profile.gear["背饰"]="pack"
	var normal=JSON.parse_string(FileAccess.get_file_as_string(SAVE))
	expect(normal.mother_entrusted and not normal.medicine_delivered and not normal.thread_delivered and not "vista" in normal.seen,"independent story flags without spoilers")
	g.ui.clean=true
	Journal.write(SAVE,safe)
	load_safe()
	expect(g.farewell!=null and g.owned("pack"),"quit right after pickup resumes only pending farewell")
	advance(1.45)
	key(KEY_E)
	advance(.35)
	expect(g.farewell.age>=3.,"E advances current cue")
	key(KEY_ESCAPE)
	advance(.45)
	expect(g.farewell!=null,"short Esc cannot skip")
	key(KEY_ESCAPE,false)
	advance(.05)
	key(KEY_ESCAPE)
	advance(.85)
	key(KEY_ESCAPE,false)
	expect(not g.farewell and g.ui.clean,"hold Esc skips and preserves hidden HUD")
	g.ui.clean=false
	var skipped=JSON.parse_string(FileAccess.get_file_as_string(SAVE))
	for state in [normal,skipped]:state.erase("saved_at")
	expect(normal==skipped,"normal and skip commit identical data")
	load_safe()
	expect(not g.farewell and g.profile.claimed.count("porch")==1 and g.profile.slots.filter(func(e):return e and e.id=="pack").size()==1,"completed reload no replay or duplicate")
	walk_to(HOME)
	advance(.1)
	expect(not g.farewell and g.nearby()!="取篓","return to porch cannot replay")
	walk_to(LANDING)
	click(Vector2(-3.1,2.98))
	advance(.95)
	expect(g.hero.here().distance_to(Vector2(-3.1,2.98))<.1 and not g.bridge_scene,"mouse click to walk out")
	click(Vector2(3.52,3.))
	advance(2.3)
	expect(g.bridge_scene!=null and g.profile.stage==2,"bridge only after manual click")
	if g.bridge_scene:g.bridge_scene.finish()
	var old=g.profile.duplicate(true)
	for field in ["mother_entrusted","medicine_delivered","thread_delivered"]:old.erase(field)
	old.stage=3
	old.location=[122.,4.35]
	old.registered=true
	Journal.write(SAVE,old)
	load_safe()
	expect(g.hero.here().distance_to(Vector2(122,4.35))<.01 and g.profile.stage==3 and not g.farewell and g.profile.mother_entrusted and g.checked_in,"legacy post-bridge load stays in town")
	for target in [Vector2(122,4.35),Vector2(182,-74.7),Vector2(45,3),Vector2(7.7,3)]:
		g.hero.warp(target)
		g.update_view(0.,true)
		expect(g.ui.tracking()[0]=="去清河镇回春堂送药","delivery stays active at "+str(target))
	old.stage=2
	old.location=[-2.94,.44]
	Journal.write(SAVE,old)
	load_safe()
	expect(not g.farewell and g.profile.mother_entrusted and g.profile.stage==2,"legacy pickup is not a pending scene")
	safe.location=[122.,4.35]
	Journal.write(SAVE,safe)
	load_safe()
	expect(g.farewell!=null and g.hero.here().distance_to(HOME)<.03,"recover a moved pending checkpoint without consuming another basket")
	if g.farewell:g.farewell.finish()
	g.reset(false)
	Journal.write(SAVE,safe)
	g.restore(SAVE)
	g.orbit=2.36
	g.resume_at_save()
	var framed=true
	for tick in 180:
		g._process(.1)
		var chest=g.hero.position+Vector3.UP*.8
		framed=framed and not g.camera.is_position_behind(chest) and Rect2(0,0,1280,720).has_point(g.camera.unproject_position(chest))
	expect(framed,"both transitions hold player in frame at 135 degrees")
	if g.farewell:g.farewell.finish()
	g.hero.warp(Vector2(-4.3,.47))
	g.update_view(0.,true)
	g.interact()
	expect(g.dialogue.speaker==g.porch.mother and "方先生" in str(g.dialogue.pages) and "针线" in str(g.dialogue.pages),"mother can repeat both instructions after skip")
	test.finish_dialogue()
	g.hero.warp(g.pharmacy.DOOR)
	g.switch_shop(true)
	expect(g.ui.tracking()[0]==g.TITLES.back() and g.ui.tracking()[1]==null,"indoor delivery stays active without outdoor marker")
	g.switch_shop(false)
	print("FAREWELL FAILURES ",test.failures)
	return true

extends SceneTree
# End-to-end test of the chapter 2 handover, both routes, all activities, travel and replay.
var g
var errors=0
var checks=0
var prefix="user://river_test_%d_%d_"%[OS.get_process_id(),Time.get_ticks_usec()]
var seen={}
var path="res://diorama/game.tscn"
var output=OS.get_environment("RIVER_SHOTS")
var pictures={}
var route=0

func _initialize():
	run.call_deferred()

func assert_ok(test,label):
	checks+=1
	if not test:
		errors+=1
		printerr("RIVER FAIL ",label," ",[g.mode,g.after,g.land,g.pos,g.step,g.voyage.state.event,g.notice])
	return test

func snap(id):
	if output=="" or pictures.has(id):return
	g.fade=0.
	pictures[id]=true
	g.queue_redraw()
	await RenderingServer.frame_post_draw
	var img=root.get_texture().get_image()
	assert_ok(img and img.save_png(output.path_join(id+".png"))==OK,"photo "+id)

func new_game():
	if is_instance_valid(g):
		g.queue_free()
		await process_frame
	g=load(path).instantiate()
	g.set_meta("testing",true)
	g.set_meta("prefix",prefix)
	root.add_child(g)
	g.set_process(false)
	g.set_process_input(false)

func boot(branch):
	await new_game()
	var data={"version":1,"land":1,"x":955,"y":293,"step":16,"reply":branch,"hits":3,"heard":31,"herbs":7,"best":5}
	assert_ok(g.valid(data),"real pre-voyage save shape")
	g.snapshots[branch]=data
	g.start(branch,false)
	assert_ok(g.voyage.active.id=="reunion" and g.goal(),"old save picks up at reunion")
	g.save()

func walk():
	for i in 2700:
		if not g.road:return true
		g.tick([.043,.028,.08][i%3])
		if not g.paths[g.land].free_at(g.pos):return assert_ok(false,"illegal step")
	return assert_ok(false,"walking timed out")

func reach():
	for gate in 7:
		if g.mode!="walk":return assert_ok(false,"expected map")
		var goal=g.goal()
		if not assert_ok(goal,"goal"):return false
		var next=g.land
		var entry=g.current().id
		if route==1 and g.view.has_method("frame_scene") and gate==0:
			# Pick the rendered person or item. Off-screen destinations are
			# represented by the edge arrow, never by an off-window click.
			g.view.frame_scene()
			g.view.actors.begin()
			g.view.people()
			g.view.actors.finish()
			var pt:Vector2=g.view.hotspot(goal)
			var pin=g.view.marker()
			var occupant=g.pointing.pick(g,pt,false)
			if not occupant or occupant[2]!=goal[2] or g.pointing.over_hud(g,pt):
				if not assert_ok(pin,"missing offscreen marker"):return false
				pt=pin[0]*2.
			g.mouse(pt,true)
		elif route==1:g.mouse(g.panel.TRACK.get_center(),true)
		else:g.keyboard(KEY_TAB)
		if not walk():return false
		if g.mode!="walk" or not g.current() or entry!=g.current().id:return true
		if g.land==next:return assert_ok(false,"could not interact "+str(goal))
	return assert_ok(false,"loop of gates")

func play_activity():
	var unit=g.practice
	match unit.kind:
		"knock":
			for i in 45:g.tick(.1)
			g.keyboard(KEY_2)
			assert_ok(unit.errors>0 and unit.notes.is_empty(),"mismatch restarts")
			for a in unit.answer:g.keyboard(KEY_1+int(a))
		"breath":
			for i in 480:
				if unit.resolved:break
				g.tick(.05)
				if unit.good_breath():g.keyboard(KEY_E)
		"brew":
			for i in 4:
				for j in 4:
					if not unit.resolved and unit.VALUES[i]+unit.VALUES[j]==unit.target:
						g.mouse(unit.box_for(i).get_center(),true)
						g.mouse(unit.box_for(j).get_center(),true)
		"seal":
			for i in 3:
				for n in posmod(-unit.rings[i],6):g.keyboard(KEY_1+i)
		"letter":g.keyboard(KEY_1+route)
	if not assert_ok(unit.resolved,unit.kind+" resolution"):return
	for i in 10:g.tick(.1)

func process_event(ev):
	var activity=ev.kind
	for i in 100:
		match g.mode:
			"talk":
				if ev.id in ["reunion","flight","home_letter","roll_call","packing","registry","water","mirror"]:
					await snap("talk_"+ev.id)
				g.keyboard(KEY_E)
			"choose":
				await snap("choice")
				g.keyboard(KEY_1+route)
			"passage":
				g.tick(4.8)
				await snap("airship")
				g.keyboard(KEY_E)
			"practice":
				await snap("rite_"+activity)
				if route==1 and activity!="letter":
					g.keyboard(KEY_H)
					g.keyboard(KEY_E)
				else:play_activity()
			"battle":
				await snap("fight_"+ev.arg)
				if ev.id=="water" and route==0:
					g.duel.flee()
					if not assert_ok(g.mode=="walk" and g.voyage.active.id=="water","flee preserves checkpoint"):return false
					g.begin_task(ev)
					if g.mode=="talk":g.back()
				var result=g.duel.autoplay()
				if not assert_ok(result.won,"win "+ev.arg):return false
			"credits","leaf":
				for j in 25:g.tick(.1)
				await snap("end_"+str(ev.get("chapter",0)))
				g.keyboard(KEY_E)
			"walk":return true
			_:return assert_ok(false,"unexpected mode "+g.mode)
	return assert_ok(false,"event timeout")

func flow(branch):
	route=branch
	await boot(branch)
	for i in 140:
		if g.voyage.state.done:break
		var ev=g.current()
		if not assert_ok(ev,"missing event"):return
		seen[ev.id]=true
		if not reach():return
		if not await process_event(ev):return
		if not assert_ok(g.mode=="walk" and not g.save_error and ev.id in g.voyage.state.journal,"finish "+ev.id):return
		if g.voyage.state.done:break
		if i%7==3 or ev.kind in ["flight","choice"]:
			var saved=g.voyage.state.duplicate(true)
			var pos=g.pos
			await new_game()
			g.start(branch,false)
			if not assert_ok(saved.event==g.voyage.state.event and saved.flags==g.voyage.state.flags and saved.cash==g.voyage.state.cash and g.pos.distance_to(pos)<.05,"reload after "+ev.id):return
		if ev.id in ["flight","garden","route","ascent","order","lamp"]:
			for j in 30:g.tick(.1)
			await snap("world_"+ev.id)
			if ev.id=="flight":
				g.keyboard(KEY_T)
				for j in 13:g.tick(.1)
				await snap("night_gate")
				g.keyboard(KEY_T)
	if not assert_ok(g.voyage.state.done and g.voyage.state.battles==6 and g.goal().is_empty(),"ending"):return
	await new_game()
	g.start(branch,false)
	assert_ok(g.voyage.state.done and g.voyage.state.stamp==["溪桥","兰草"][branch],"seal retained")
	assert_ok(g.voyage.state.flags.has(["flat","linen"][branch]),"packing flag")
	assert_ok(g.voyage.state.flags.has(["study","truth"][branch]),"letter flag")
	assert_ok(g.voyage.state.journal.size()==g.voyage.state.journal.reduce(func(acc,x):acc[x]=true;return acc,{}).size(),"no duplicate claims")
	print("RIVER route=",branch," events=",g.voyage.state.journal.size()," victories=",g.voyage.state.battles," turns=",g.voyage.state.rounds)

func optional_play():
	g.keyboard(KEY_J)
	await snap("desk")
	var coins=g.voyage.state.cash
	g.keyboard(KEY_E)
	assert_ok(coins>g.voyage.state.cash and g.voyage.state.power==3,"upgrading")
	g.keyboard(KEY_RIGHT)
	await snap("side_list")
	g.keyboard(KEY_ESCAPE)
	for i in 5:
		g.keyboard(KEY_Q)
		g.desk.select(i)
		if not g.voyage.state.night:g.change_hour()
		g.keyboard(KEY_E)
		if not walk():return
		for sub in range(g.voyage.state.side[i],g.Journey.QUESTS[i][3].size()):
			var ev=g.voyage.side_task(i)
			if not ev:break
			if g.mode=="walk" and not reach():return
			if not await process_event(ev):return
			if not assert_ok(g.voyage.state.side[i]==sub+1,"errand "+ev.id):return
		if not assert_ok(not g.voyage.side_task(i) and g.tracking==-1,"side complete "+str(i)):return
	g.keyboard(KEY_J)
	g.desk.focus(4)
	await snap("replay")
	g.desk.select(11)
	g.keyboard(KEY_E)
	if g.mode=="talk":g.keyboard(KEY_ESCAPE)
	assert_ok(g.mode=="desk" and g.index==11,"log scroll restored")
	g.desk.focus(3)
	g.keyboard(KEY_E)
	if not assert_ok(g.mode=="battle","rematch"):return
	var history=g.voyage.state.battles
	g.duel.autoplay()
	assert_ok(g.mode=="walk" and g.voyage.state.battles==history,"no practice rewards")
	for zone in 5:
		g.keyboard(KEY_G)
		g.desk.select(zone)
		g.keyboard(KEY_E)
		if not assert_ok(g.land==zone and g.mode=="walk","station "+str(zone)):return
		for i in g.secrets.size():
			if g.secrets[i][0]!=zone:continue
			for obj in g.objects():
				if obj[2]=="loot"+str(i):
					g.pursue(obj)
					walk()
					break
			if not assert_ok(g.voyage.state.treasure&(1<<i),"treasure "+str(i)):return
		for j in 12:g.tick(.1)
		await snap("night_"+str(zone))
	await new_game()
	g.start(route,false)
	assert_ok(g.voyage.completed()==5 and g.number_of(g.voyage.state.treasure)==12,"completion reload")

func run():
	if OS.has_environment("QINGXI_SCENE"):path=OS.get_environment("QINGXI_SCENE")
	await flow(0)
	if not errors:await flow(1)
	if not errors:assert_ok(seen.size()==g.voyage.events.size(),"unvisited events")
	if not errors:await optional_play()
	print("RIVER events=",seen.size()," sides=",g.voyage.completed()," loot=",g.number_of(g.voyage.state.treasure)," checks=",checks," failures=",errors)
	g.queue_free()
	await process_frame
	for i in [1,2]:
		var f=prefix+str(i)+".json"
		if FileAccess.file_exists(f):DirAccess.remove_absolute(ProjectSettings.globalize_path(f))
	quit(1 if errors else 0)

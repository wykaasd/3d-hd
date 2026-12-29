extends SceneTree
## Real walk masks and controls. Uses a separate slot prefix, never a player's saves.
var prefix="user://hills_%s_%d_"%[OS.get_process_id(),Time.get_ticks_usec()]
var output=OS.get_environment("RIVER_SHOTS")
var g
var errors=0
var checks=0
var which=OS.get_environment("QINGXI_SCENE")

func _initialize():run.call_deferred()

func check(ok,label):
	checks+=1
	if not ok:
		errors+=1
		printerr("SCENERY ",label," ",[g.mode,g.land,g.pos,g.notice])
	return ok

func snap(id):
	if output=="":return
	g.fade=0.
	g.display=0.
	g.banner=0.
	for i in 3:
		g.queue_redraw()
		await RenderingServer.frame_post_draw
	var img=root.get_texture().get_image()
	check(img and img.save_png(output.path_join(id+".png"))==OK,"capture "+id)

func travel():
	for i in 1500:
		if not g.road:return true
		g.tick(.061)
		if not check(g.paths[g.land].free_at(g.pos),"walk onto blocked place"):return false
	return check(false,"timeout")

func stand(zone,pt,id,night=false,hud=false):
	g.relocate(zone,pt)
	g.clean=not hud
	g.night_blend=1. if night else 0.
	g.voyage.state.night=night
	g.clock=3.
	await snap(id)

func survey():
	for i in g.sights.BOOK.size():
		var spot=g.sights.BOOK[i]
		print("VIEW ",spot[2]," ",g.sights.points[i]," offset ",spot[1].distance_to(g.sights.points[i]))
		g.keyboard(KEY_J)
		g.mouse(g.desk.tab_rect(5).get_center(),true)
		check(g.desk.tab==5,"open map journal")
		g.desk.select(i)
		if i==4:await snap("journal")
		g.keyboard(KEY_E)
		if not travel() or not check(g.mode=="vista" and g.sights.active==i,"arrive at "+spot[2]):return
		for j in 32:g.tick(.1)
		if i==3:await snap("caption")
		g.keyboard(KEY_H)
		await snap("day"+str(i))
		g.keyboard(KEY_T)
		for j in 14:g.tick(.1)
		await snap("moon"+str(i))
		g.keyboard(KEY_T)
		for j in 14:g.tick(.1)
		g.keyboard(KEY_E)
		var cash=g.voyage.state.cash
		var xp=g.voyage.state.xp
		g.pursue(g.sights.item(i))
		check(g.mode=="vista" and not g.sights.fresh and g.voyage.state.cash==cash and g.voyage.state.xp==xp,"no repeat prize")
		g.mouse(Vector2(255,164),true)
	check(g.sights.count()==12 and g.voyage.state.xp==60 and g.voyage.state.cash==150,"all rewards")
	g.keyboard(KEY_J)
	g.desk.focus(6)
	await snap("token")
	g.keyboard(KEY_ESCAPE)
	g.refresh_slots()
	g.start(0,false)
	check(g.sights.count()==12 and "十二景图卷" in g.voyage.state.tokens,"album reload")
	g.relocate(2,Vector2(86,409))
	g.keyboard(KEY_M)
	await snap("atlas")
	g.keyboard(KEY_ESCAPE)
	for i in 2:
		for obj in g.objects():
			if obj[2]=="skiff"+str(i):g.pursue(obj);break
		if not travel() or not check(g.mode=="skiff","board"):return
		for j in 23:g.tick(.1)
		check(g.paths[2].free_at(g.pos),"mooring is save position")
		if i==0:
			await snap("ferry")
			for j in 28:g.tick(.1)
		else:g.keyboard(KEY_ESCAPE)
		check(g.mode=="walk" and g.pos.distance_to(g.sights.DOCKS[1-i])<3.,"disembark")
	for x in [224,688,1150]:
		g.relocate(2,Vector2(x,654))
		g.navigate(Vector2(x,944))
		if not travel():return
		check(g.pos.distance_to(Vector2(x,944))<3.,"bridge "+str(x))
	if output!="":
		for p in [[1,615,375,"creek"],[1,264,278,"house"],[1,1017,397,"garden"],[2,568,382,"court"],[2,927,218,"north"],[2,1150,786,"inside"],[2,688,791,"arch"],[2,442,697,"quay"],[2,516,884,"south"],[3,464,382,"falls"],[4,660,823,"school"],[4,660,574,"bell"],[4,660,285,"stars"]]:
			await stand(p[0],Vector2(p[1],p[2]),p[3])
			await stand(p[0],Vector2(p[1],p[2]),p[3]+"_night",true)
		await stand(2,Vector2(687,721),"hud",true,true)

func run():
	if which=="":which="res://diorama/game.tscn"
	g=load(which).instantiate()
	g.set_meta("testing",true)
	g.set_meta("prefix",prefix)
	root.add_child(g)
	g.set_process(false)
	g.set_process_input(false)
	g.snapshots[0]={"version":1,"land":1,"x":955,"y":293,"step":16,"reply":0,"hits":3,"heard":31,"herbs":7,"best":5}
	g.start(0,false)
	g.voyage.state.flags.airborne=true
	g.voyage.state.visits=31
	g.voyage.state.journal.append("ticket")
	await survey()
	print("SCENERY count=",g.sights.count()," checks=",checks," failures=",errors)
	g.queue_free()
	await process_frame
	if FileAccess.file_exists(prefix+"1.json"):DirAccess.remove_absolute(ProjectSettings.globalize_path(prefix+"1.json"))
	quit(0 if not errors else 1)

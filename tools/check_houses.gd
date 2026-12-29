extends SceneTree
## Full keyboard and mouse house walk, with a private save prefix.
var out=OS.get_environment("RIVER_SHOTS")
var g
var h
var count=0
var failures=0
var shots=0
var prefix="user://room_%d_"%OS.get_process_id()
func _initialize():run.call_deferred()
func check(test,hint):
	count+=1
	if not test:
		failures+=1
		printerr("HOUSE ",hint," ",g.mode," ",g.pos," ",h.current," ",h.pos)
	return test
func shot(key,clean=true):
	if out=="":return
	g.clean=clean
	g.fade=0.
	g.display=0.
	for f in 3:
		g.queue_redraw()
		await RenderingServer.frame_post_draw
	var img=root.get_texture().get_image()
	check(img.save_png(out.path_join(key+".png"))==OK,"screenshot")
	shots+=1
	g.clean=false
func arrive():
	for i in 840:
		if g.mode!="walk" or g.road.is_empty():return
		g.tick(.085)
func inside_walk():
	for i in 88:
		if h.target==null:return
		g.tick(.07)
func settle():
	g.keyboard(KEY_E)
	for k in 18:
		g.tick(.167)
		if h.state=="done":break
		g.keyboard(KEY_E)
	check(h.state=="done","action")
	g.keyboard(KEY_E)
func exercise():
	var s=OS.get_environment("QINGXI_SCENE")
	if not s:s="res://diorama/game.tscn"
	g=load(s).instantiate()
	g.set_meta("prefix",prefix)
	g.set_meta("testing",true)
	root.add_child(g)
	g.set_process(false)
	g.set_process_input(false)
	h=g.houses
	g.slot=0
	g.step=16
	g.herbs=7
	g.voyage.state.done=true
	g.voyage.active={}
	g.set_mode("walk")
	g.relocate(2,Vector2(688,800))
	g.save()
	g.keyboard(KEY_M)
	g.mouse(h.MAP_BUTTON.get_center(),true)
	if not check(g.mode=="addresses","M -> list"):return
	await shot("addresses",false)
	g.keyboard(KEY_R)
	check(h.pointer==14,"next")
	g.keyboard(KEY_Q)
	g.keyboard(KEY_L)
	check(g.mode=="atlas","back to atlas")
	g.keyboard(KEY_M)
	if not check(g.mode=="walk","close map"):return
	var opts=OS.get_environment("UNIT_TESTS")
	var ids=range(h.entries.size())
	if opts:
		ids=[]
		for id in opts.split(",",false):ids.append(int(id))
	for i in ids:
		var n=h.entries[i]
		g.keyboard(KEY_L)
		if not check(g.mode=="addresses","list"):return
		for k in 49:
			if h.pointer==i:break
			g.keyboard(KEY_RIGHT)
		check(h.pointer==i,"address")
		if i%2:g.mouse(h.item_rect(i).get_center(),true)
		else:g.keyboard(KEY_E)
		arrive()
		if i>=h.doors.size():
			check(g.mode=="walk" and g.pos.distance_to(h.address(i))<1. and h.known(i),"studio")
			continue
		if not check(g.mode=="inside" and h.current==i and h.known(i),"enter "+str(i)):return
		g.voyage.state.night=false
		g.night_blend=0.
		g.clock=5.28
		g.tick(.31)
		h.scene()
		check(h.stage.key==6+i and h.stage.library[6+i].surface.ready and h.stage.room_cache.size()<=3,"surfaces")
		var keeper=h.actors.figures["keeper_%d"%i][0]
		var number=preload("res://xianxia/people.gd").number(-1,n.host)
		check(number>0 and keeper.visible and keeper.get_meta("costume")==number,"actor "+n.host)
		await shot("unit%02d"%i)
		for f in 88:g.tick(.08)
		check((h.person.x-h.GUEST.x)*h.flip>20.,"indoor routine")
		var stop=h.person.x
		h.pos=Vector2(-97,-46)
		g.keyboard(KEY_1)
		inside_walk()
		check(h.state=="chat" and is_equal_approx(h.person.x,stop),"mobile owner")
		g.keyboard(KEY_E)
		h.pos=Vector2(0,61)
		h.person=h.GUEST
		h.host_step=0
		h.host_rest=3.
		g.clock=5.59
		h.scene()
		if i in [0,2,20,43]:await shot("ui%02d"%i,false)
		g.tick(.1,Vector2.RIGHT)
		check(h.pos.x>0,"movement")
		g.mouse(h.stage.uv(h.person,23),true)
		inside_walk()
		if not check(h.state=="chat","speaker"):return
		if i in [2,20,43]:await shot("chat%02d"%i,false)
		g.keyboard(KEY_E)
		if i%7==0:
			var here=h.pos
			g.save()
			g.refresh_slots()
			g.start(0,false)
			if not check(g.mode=="inside" and h.current==i and h.pos.distance_to(here)<.05,"restore"):return
		g.keyboard(KEY_T)
		for f in 16:g.tick(.09)
		if not check(g.night_blend>.99,"night"):return
		h.pos=Vector2(0,46)
		g.clock=6.2
		h.scene()
		await shot("unit%02d_night"%i)
		g.keyboard(KEY_1)
		inside_walk()
		check(h.state=="chat" and n.night!=n.day,"night greeting")
		g.keyboard(KEY_E)
		if i%6==0:h.pos=Vector2(-96,-46)
		g.mouse(h.stage.uv(Vector2(62*h.flip,-72),31.),true)
		inside_walk()
		if not check(h.state=="examine","inspect"):return
		settle()
		check(h.Trades.STEPS[n.id].size()==2,"trade hints")
		if i in [2,9,11,14,19,20,30,35,45]:
			h.scene()
			g.tick(.17)
			h.scene()
			var found=false
			for part in h.stage.zone.get_children():
				if part is Node3D and not part is Light3D and part.transform!=Transform3D.IDENTITY:found=true
			check(found,"animated furniture")
		check(g.voyage.state.marks.has("trade_"+n.id),"work")
		var before=g.voyage.state.duplicate(true)
		g.keyboard(KEY_E)
		settle()
		for k in ["xp","cash","potions","tokens"]:check(g.voyage.state[k]==before[k],"repeat "+k)
		if i%2:g.keyboard(KEY_ESCAPE)
		else:
			g.mouse(h.stage.uv(h.OUT,2.),true)
			inside_walk()
		if not check(g.mode=="walk" and g.pos.distance_to(h.address(i))<.01,"leave"):return
		g.keyboard(KEY_T)
		check(not g.save_error,"save")
	if not opts:check(h.visits()==49 and g.voyage.state.tokens.count("清河百业图")==1,"visits")
func run():
	await exercise()
	g.queue_free()
	await process_frame
	for suffix in ["1.json","1.json.writing"]:
		var p=prefix+suffix
		if FileAccess.file_exists(p):DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	print("HOUSES checks=",count," shots=",shots," failures=",failures)
	quit(1 if failures else 0)

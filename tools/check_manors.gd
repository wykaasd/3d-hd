extends SceneTree
## Production movement, doors, furniture collision, vertical travel, independent saves.
var g
var h
var out=OS.get_environment("RIVER_SHOTS")
var prefix="user://homes_%d_"%OS.get_process_id()
var checks=0
var errors=0
var shots=0
var floors=[0,0,0]
var height_peak=0.
var night=true
var detail=true

func _initialize():run.call_deferred()
func check(ok,why):
	checks+=1
	if not ok:
		errors+=1
		if errors<35:printerr("MANOR ",h.current," floor ",h.storey," ",why," ",h.pos," state ",h.state," goal ",h.target)
	return ok
func shoot(label,clean=true):
	if out=="":return
	g.clean=clean
	for i in 3:
		g.queue_redraw()
		await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png(out.path_join(label+".png"))==OK,"shot")
	shots+=1
	g.clean=false
func wait_motion():
	for step in 220:
		if h.target==null and not h.flight:return
		var p=h.pos
		g.tick(.047)
		if h.flight!=0:
			height_peak=maxf(height_peak,h.lifting)
		elif h.target!=null:
			check(h.floorplan.clear(h.pos),"walkable")
			check(h.pos.distance_to(p)<4.3,"step")
	check(false,"stuck")
func settle(dt=1.):
	for k in roundi(dt*30.):g.tick(1./30.)
	h.scene()
func inspect_bay(j):
	if not check(h.layout.has("bay_rect"),"bay plan"):return
	var r=h.layout.bay_rect
	var end=Vector2((r[0]+r[2])*.5,(r[1]+r[3])*.5)
	if h.layout.porch>0.:
		end.y=r[3]-5.
	else:
		end.x=r[0]+5. if end.x<0. else r[2]-5.
	var start=h.pos
	for q in [end,start]:
		h.target=q
		h.request=-1
		h.floorplan.last=Vector2.INF
		wait_motion()
		if not check(h.pos.distance_to(q)<.5,"bay path to "+str(q)):return
		if q==end:
			settle(.18)
			if detail:await shoot("wing%02d"%j)
			g.save()
			g.refresh_slots()
			g.start(0,false)
			check(g.mode=="inside" and h.current==j and h.storey==0 and q.distance_to(h.pos)<.01,"bay restore")
			settle(.8)
func survey(label,j,k):
	floors[k]+=1
	g.clock=5.5
	g.night_blend=0.
	g.voyage.state.night=false
	settle()
	check(h.stage.key==j+6+k*100 and h.stage.room_cache.size()<=3,"cache")
	var surface=h.stage.library[h.stage.key].surface
	check(surface.ready and surface.has_windows==(k<2),"volume")
	check(h.floorplan.clear(h.pos),"entrance")
	await shoot(label)
	if detail and (j in [0,1,2,5,12,34,45]):await shoot(label+"_hud",false)
	if night:
		g.keyboard(KEY_T)
		settle(1.3)
		check(g.night_blend>.99,"moon")
		await shoot(label+"_night")
		g.keyboard(KEY_T)
		settle(1.3)
func excursion(j,k):
	var name="loft" if k==1 else "court"
	var button=h.STAIRS if k==1 else h.ARCH
	if j%3==0:g.mouse(button.get_center(),true)
	elif j%3==1:g.keyboard(KEY_3 if k==1 else KEY_4)
	else:g.mouse(h.mark_point(k+2),true)
	wait_motion()
	if not check(h.storey==k,"enter "+name):return
	await survey("%s%02d"%[name,j],j,k)
	var start=h.pos
	if j%2==0:g.keyboard(KEY_1)
	else:g.mouse(h.mark_point(5),true)
	wait_motion()
	if check(h.state=="study","see "+name):
		settle(.6)
		if detail:await shoot("%s%02d_detail"%[name,j])
		g.keyboard(KEY_E)
	var at=h.pos
	check(at.distance_to(h.portal(5))<7.,"reach")
	g.save()
	g.refresh_slots()
	g.start(0,false)
	check(g.mode=="inside" and h.current==j and h.storey==k and at.distance_to(h.pos)<.01,"loaded")
	settle(.88)
	if j%3==0:g.keyboard(KEY_ESCAPE)
	elif j%3==1:g.keyboard(KEY_2)
	else:g.mouse(h.mark_point(6),true)
	wait_motion()
	check(h.storey==0 and h.current==j,"return")
	settle()
func play():
	var s=OS.get_environment("QINGXI_SCENE")
	g=load(s if s else "res://diorama/game.tscn").instantiate()
	g.set_meta("testing",true)
	g.set_meta("prefix",prefix)
	root.add_child(g)
	g.set_process(false)
	g.set_process_input(false)
	g.slot=0
	g.step=16
	g.herbs=7
	g.voyage.state.done=true
	g.voyage.active={}
	g.set_mode("walk")
	h=g.houses
	var selected=OS.get_environment("UNIT_TESTS")
	var ids=range(46)
	if selected:
		ids=[]
		for n in selected.split(",",false):ids.append(int(n))
	var partial=OS.get_environment("PARTIAL")!=""
	night=OS.get_environment("DAY_ONLY")==""
	detail=OS.get_environment("QUICK")==""
	for j in ids:
		g.relocate(2,h.address(j))
		h.enter(j)
		await survey("unit%02d"%j,j,0)
		check(h.layout.step or h.layout.gate,"layout")
		await inspect_bay(j)
		for k in [1,2]:
			if not h.enabled(k+2):
				if not partial:check((h.layout.step if k==1 else h.layout.gate)==0,"missing "+str(k))
				continue
			await excursion(j,k)
			if h.storey:break
		if h.storey:continue
		g.keyboard(KEY_2)
		wait_motion()
		check(h.state=="examine","work")
		g.keyboard(KEY_ESCAPE)
		g.keyboard(KEY_1)
		wait_motion()
		check(h.state=="chat","talk")
		g.keyboard(KEY_E)
		h.aim(2)
		wait_motion()
		check(g.mode=="walk" and g.pos.distance_to(h.address(j))<.05 and not g.save_error,"outside")
		if errors>30:return
	if not partial and not selected:
		check(floors==[46,33,34],"all scenes")
		check(height_peak>60.,"climb")
func run():
	await play()
	g.queue_free()
	await process_frame
	for suffix in ["1.json","1.json.writing"]:
		if FileAccess.file_exists(prefix+suffix):DirAccess.remove_absolute(ProjectSettings.globalize_path(prefix+suffix))
	print("MANORS floors=",floors," height=",height_peak," shots=",shots," checks=",checks," failures=",errors)
	quit(1 if errors else 0)

extends SceneTree
## godot --headless --path . --script res://tools/check_dialogue_positions.gd
## With a renderer, RIVER_SHOTS enables optional captures of the HD-2D dialogue scenes.
const C=preload("res://pixel/chronicle.gd")
const T=preload("res://story/tales.gd")
var checks:=0
var failures:=0
var g
var view
var shots:=OS.get_environment("RIVER_SHOTS")

func _initialize():
	run.call_deferred()

func check(ok:bool,label:String):
	checks+=1
	if ok:return
	failures+=1
	printerr("DIALOGUE ",label)

func draw_pair():
	view.frame_scene()
	view.actors.begin()
	view.people()
	view.actors.finish()
	return view.actors.figures.hero[0]

func projection(body:Sprite3D,portion:=1.)->Vector2:
	return view.stage.camera.unproject_position(body.to_global(Vector3.UP*body.pixel_size*body.get_meta("sole_height")*portion))

func feet(body:Sprite3D)->Vector2:
	return Vector2(body.position.x,body.position.z)/view.stage.S

func inspect_pair(tag,partner:Vector2,label:String):
	var hero=draw_pair()
	var other=view.actors.figures[tag][0]
	check(feet(hero).distance_to(g.pos)<.01,label+" hero moved")
	check(feet(other).distance_to(partner)<.01,label+" partner moved")
	var dx=projection(other,.5).x-projection(hero,.5).x
	check((hero.frame/20)==(2 if dx>0. else 6),label+" hero gaze")
	check(other.flip_h==(dx>0.),label+" partner gaze")
	check(absf(dx)>27.,label+" overlap")
	var expected:float=(projection(hero,0.).y-projection(hero).y)*other.get_meta("sole_height")/hero.get_meta("sole_height")
	check(absf((projection(other,0.).y-projection(other).y)-expected)<1.,label+" inconsistent scale")

func capture(label:String):
	if shots.is_empty() or DisplayServer.get_name()=="headless":return
	g.fade=0.
	g.banner=0.
	g.display=0.
	for i in 4:
		g.queue_redraw()
		await RenderingServer.frame_post_draw
	var file="talk_"+label+".png"
	check(root.get_texture().get_image().save_png(shots.path_join(file))==OK,label+" capture")

func wake():
	g.step=0
	g.relocate(0,C.BED)
	g.talk(T.WAKE,"breakfast")
	for i in 4:
		g.page=i/2
		g.line_time=[.25,1.7,.65,1.2][i]
		g.age=g.line_time+(1.7 if i>=2 else 0.)
		var hero=draw_pair()
		var mother=view.actors.figures[3][0]
		var head=hero.to_global(Vector3.UP*hero.pixel_size*hero.get_meta("sole_height")*.85)/view.stage.S
		check(mother.flip_h,"mother watching the bed")
		check(absf((projection(hero,0.).y-projection(hero).y)-(projection(mother,0.).y-projection(mother).y)*91./96.)<1.,"wake height "+str(i))
		if i==0:
			check(absf(head.z-137.)<9. and absf(head.x-158.)<10. and head.y>29. and head.y<39.,"pillow "+str(head))
			check(view.stage.quilt.visible,"sleeping quilt")
		if i==1:check(absf(hero.rotation.x)<.01 and view.stage.quilt.visible,"seated quilt")
		if i==2:check(not view.stage.quilt.visible and feet(hero).x>191.,"bed edge")
		if i==3:check(feet(hero).distance_to(g.pos)<.01 and absf(hero.rotation.x)<.01,"step onto floor")
		await capture("wake"+str(i))
	return true

func conversations():
	for test in [
		[3,1,C.BASKET+Vector2(0,18),C.GOODBYE,"pack",3,C.MOTHER],
		[4,1,C.BRIDGE,C.CROSS,"cross",5,C.CAST[1][2][2]],
		[8,1,C.MOTHER+Vector2(-32,7),T.HOME,"dry",3,C.MOTHER],
		[9,1,C.BOY-Vector2(32,7),T.LIST,"news",6,C.BOY],
		[10,2,C.ELDER+Vector2(-34,7),T.TICKET,"lost",8,C.ELDER],
		[12,2,C.GIRL-Vector2(34,-7),T.RETURN,"returned",7,C.GIRL],
		[9,1,Vector2(508,433),[["石头","阿禾哥！"],["阿禾","石头！"]],"",5,C.CAST[1][2][2]]]:
		g.step=test[0]
		g.relocate(test[1],test[2])
		g.talk(test[3],test[4])
		var label=test[4] if test[4] else "stone"
		var start=g.pos
		g.age=.8
		g.line_time=.8
		inspect_pair(test[5],test[6],label)
		check(view.conversation_partner().distance_to(test[6])<.01,label+" target")
		await capture(label)
		if label!="cross":
			g.advance()
			check(view.conversation_partner().distance_to(test[6])<.01,label+" reply")
			inspect_pair(test[5],test[6],label+" reply")
		if label=="lost":
			g.page=3
			check(view.gaze_target()==C.GIRL,"turn to Xiaozhu")
			await capture("ticket")
		if label=="returned":g.page=2;check(view.gaze_target()==C.ELDER,"turn to steward")
		g.finish_talk()
		check(g.pos==start,label+" return")
	g.step=12
	g.relocate(2,g.streets.rows[8][2]+Vector2(6,9))
	var expected=g.streets.stand(8,g.pos)
	draw_pair()
	g.streets.meet(8)
	g.age=.8
	g.line_time=.8
	check(view.conversation_partner().distance_to(expected)<.01,"town target")
	inspect_pair(33,expected,"resident")
	await capture("resident")
	g.finish_talk()
	check(g.mode=="walk" and g.streets.stand(8,g.pos).distance_to(expected)<.01,"town return")
	g.streets.meet(8)
	g.relocate(2,Vector2(208,364))
	g.talk([["唐掌柜","慢点扬，烫！"]])
	check(view.conversation_partner()==Vector2(236,357),"interrupt distant resident")
	g.streets.reset()
	g.stage_actor=[5,"石头",C.GIRL,1]
	g.task={"actor":"卫执事"}
	g.talk([["卫执事","等等。"]],"event_intro")
	check(not view.conversation_partner().is_finite(),"remote guest")
	g.stage_actor=[]
	g.task={}
	return true

func house():
	var h=g.houses
	h.enter(2,true)
	h.travel_time=2.
	h.pos=h.person+Vector2(0,35)
	h.scene()
	var host=h.actors.figures.keeper_2[0]
	for part in [.95,.5,.08]:
		var mouse=h.stage.camera.unproject_position(host.to_global(Vector3.UP*host.pixel_size*host.get_meta("sole_height")*part))
		h.mouse(mouse)
		check(h.state=="chat","keeper click "+str(part))
		h.close_weight=1.
		h.scene()
		var hero=h.actors.figures.hero[0]
		var foot=Vector2(hero.position.x,hero.position.z)/h.stage.S
		check(foot.distance_to(h.pos)<.01,"counter displacement")
		check(host.flip_h==(hero.frame/20==2),"counter gaze")
		if part==.95:await capture("counter")
		h.confirm()
		h.close_weight=0.
		h.scene()
	for i in h.doors.size():
		h.enter(i,true)
		h.travel_time=2.
		h.pos=h.floorplan.safe(h.person+Vector2(h.flip*26.,19.),h.person)
		h.interact(0)
		h.close_weight=1.
		h.scene()
		for tag in ["hero","keeper_%d"%i]:
			var body=h.actors.figures[tag][0]
			var point=body.to_global(Vector3.UP*body.pixel_size*body.get_meta("sole_height")*.81)
			check(not view.sight_blocked(point,h.stage.camera.position),str([i,tag,view.shot_angles]))
	return true

func sight_lines():
	g.step=12
	g.relocate(2,C.GIRL)
	for row in g.residents():
		if not g.visible_npc(row):continue
		var target=[row[2],row[1],"npc"+row[1]]
		for side in [-1.,1.]:
			g.pos=row[2]+Vector2(side*55.,12.)
			var points=g.approach_points(target)
			if not points:continue
			g.pos=points[0]
			g.recenter()
			if row[0]>=25:g.streets.meet(row[0]-25)
			else:g.talk([[row[1],"……"]])
			g.age=.7
			g.line_time=.7
			draw_pair()
			for tag in ["hero",row[0]]:
				var body=view.actors.figures[tag][0]
				var face=body.to_global(Vector3.UP*body.pixel_size*body.get_meta("sole_height")*.81)
				check(not view.sight_blocked(face,view.stage.camera.position),str([row[1],side,tag,view.shot_angles]))
			if row[0] in [14,25,28,31] and side<0.:await capture("shop"+str(row[0]))
			g.finish_talk()
	return true

func run():
	g=load("res://diorama/game.tscn").instantiate()
	g.set_meta("testing",true)
	g.set_meta("prefix","user://dialogue_%d_"%OS.get_process_id())
	root.add_child(g)
	g.set_process(false)
	g.set_process_input(false)
	g.slot=-1
	view=g.view
	for method in ["wake","conversations","sight_lines","house"]:
		check(await call(method)==true,method+" completed")
	g.free()
	print("DIALOGUE checks=",checks," failures=",failures)
	quit(int(failures>0))

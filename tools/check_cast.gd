extends SceneTree
## godot --headless --path . --script res://tools/check_cast.gd
## Set RIVER_SHOTS and use a renderer to capture the interaction and bridge.
const People = preload("res://xianxia/people.gd")
var checks := 0
var failures := 0
var slots := {}
var g

func _initialize():
	run.call_deferred()

func check(ok: bool, label: String):
	checks+=1
	if not ok:
		failures+=1
		if failures<=18: printerr("CAST FAIL ",label)

func sheet(texture: Texture2D, cell: Vector2i, columns: int, rows: int, soles:=false):
	var img := texture.get_image()
	check(img.get_size()==cell*Vector2i(columns,rows),texture.resource_path)
	for i in columns*rows:
		var rect := Rect2i(People.region(i,cell,columns))
		var used := img.get_region(rect).get_used_rect()
		check(used.has_area() and (not soles or used.end.y==106),"%s frame %d" % [texture.resource_path,i])

func role(actor: int, speaker: String):
	var id := People.number(actor,speaker)
	check(People.roles.names.has(speaker) and id in range(1,201),speaker)
	if not slots.has(actor): slots[actor]={}
	for other in slots[actor]:
		if other!=speaker: check(slots[actor][other]!=id,"shared costume "+speaker+" / "+other)
	slots[actor][speaker]=id

func capture(label: String):
	var path := OS.get_environment("RIVER_SHOTS")
	if path.is_empty() or DisplayServer.get_name()=="headless":return
	g.fade=0.
	g.banner=0.
	g.display=0.
	for j in 4:
		g.queue_redraw()
		await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png(path.path_join(label+".png"))==OK,label)

func run():
	sheet(People.STANDING,Vector2i(80,112),20,10,true)
	sheet(People.REAR,Vector2i(80,112),20,10,true)
	sheet(People.PORTRAITS,Vector2i(128,128),20,10)
	sheet(People.MAP,Vector2i(96,96),20,10)
	for i in range(1,6):sheet(load("res://xianxia/art_%02d.png"%i),Vector2i(320,480),10,4)
	for tex in People.HEROES:sheet(tex,Vector2i(80,112),20,8,true)
	for actor in 3:check(People.number(actor)==132,"Ahe outfit %d"%actor)
	check(People.number(19,"七岁的阿禾")==188,"childhood")
	check(People.number(-1,"回音璧")==0,"object assigned a human face")
	g=preload("res://diorama/game.tscn").instantiate()
	g.set_meta("testing",true)
	g.set_meta("prefix","user://cast_%d_"%OS.get_process_id())
	root.add_child(g)
	g.set_process(false)
	g.set_process_input(false)
	g.slot=-1
	g.step=12
	g.relocate(1,Vector2(482,404))
	for group in g.C.CAST:
		for row in group:role(row[0],row[1])
	for speaker in g.Journey.FACES:role(g.Journey.FACES[speaker],speaker)
	for row in g.streets.rows:role(row[0],row[1])
	for i in g.houses.doors.size():
		var host=g.houses.entries[i]
		role(int(host.actor),host.host)
	var shared:=0
	var actors=g.view.actors
	actors.begin()
	for actor in slots:
		if slots[actor].size()>1:shared+=1
		for speaker in slots[actor]:
			var id=slots[actor][speaker]
			for action in [0,1,0]:
				var body=actors.person(actor,g.pos,2,action,0.,"test",speaker)
				check(body.get_meta("costume")==id and body.texture==(People.walking(id) if action else People.STANDING) and (action or body.frame==id-1),speaker+" gait")
	actors.begin()
	actors.finish()
	check(shared==8,"expected eight reused actor slots")
	g.keyboard(KEY_R)
	check(g.mode=="neighbor" and g.village.npc[1]=="石头","neighbor portrait")
	await capture("neighbor")
	g.set_mode("walk")
	g.relocate(1,Vector2(770,501))
	await capture("paddy_bridge")
	g.relocate(2,Vector2(2510,335))
	await capture("bronze_bell")
	# Pausing during a sidestep must not snap the resident back into the player.
	g.relocate(2,g.streets.rows[8][2])
	for mode in ["walk","pause","walk"]:
		if g.mode!=mode:g.keyboard(KEY_ESCAPE)
		check(g.mode==mode,"pause toggle")
		g.view.frame_scene()
		actors.begin()
		g.view.people()
		actors.finish()
		var gap:Vector3=actors.figures[33][0].position-actors.figures.hero[0].position
		check(Vector2(gap.x,gap.z).length()>=15.99*g.view.stage.S,"resident overlap during "+mode)
	g.free()
	print("CAST sheets=12 source=200 hero_frames=480 shared_slots=",shared," checks=",checks," failures=",failures)
	quit(int(failures>0))

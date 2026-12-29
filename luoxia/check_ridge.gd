extends RefCounted

var game
var failures := 0

func verify(value, label):
	print("PASS " if value else "FAIL ",label)
	if not value: failures+=1

func shot(title, angle:=0., clean:=true):
	game.orbit=angle
	game.ui.clean=clean
	game.hide_at=0
	game.until=0
	game.update_view(0,true)
	if DisplayServer.get_name()=="headless": return
	for tick in 5: await RenderingServer.frame_post_draw
	var image=game.get_viewport().get_texture().get_image()
	var directory=OS.get_environment("RIDGE_CAPTURE_DIR")
	if directory.is_empty(): directory="res://screenshots"
	var filename=directory.path_join("luoxia_"+title+".png")
	verify(image.save_png(filename)==OK,filename)

func travel(x,z):
	var point:=Vector2(x,z)
	var hero=game.hero
	hero.navigate(point)
	for tick in 8000:
		if not hero.route: break
		hero.move(.016,Vector2.ZERO,true,0.)
	verify(hero.here().distance_to(point)<.09,"walk to "+str(point)+" actual "+str(hero.here()))
	game.update_view(0,true)
	game.update_people(0)
	game._process(0.)

func check_connected(grid):
	# A valid click at the edge of a terrace must not snap to an isolated cell.
	var stack: Array[Vector2i] = [Vector2i(364,-140)]
	var visited := {}
	while stack:
		var here:Vector2i=stack.pop_back()
		if visited.has(here): continue
		visited[here]=true
		for offset in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
			var cell:Vector2i=here+offset
			if cell.y> -140 or visited.has(cell) or not grid.is_in_boundsv(cell): continue
			if not grid.is_point_solid(cell): stack.append(cell)
	var lost:=0
	for y in range(grid.region.position.y,-140):
		for x in range(grid.region.position.x,grid.region.end.x):
			var cell:=Vector2i(x,y)
			if not visited.has(cell) and not grid.is_point_solid(cell): lost+=1
	verify(lost==0,"no isolated A* cells north of gate, isolated %d" % lost)

func check_sight(ridge):
	var school=ridge.school
	var gate=school.parts["MountainGate"]
	var sight=ridge.sight
	var at:Vector3=gate.global_position
	var eye:=at+Vector3(0,2,6)
	var focus:=at+Vector3(0,1,-2)
	verify(not sight.blocks(gate,eye,focus),"a sightline through the open gateway stays clear")
	verify(sight.blocks(gate,eye+Vector3.RIGHT*2.68,focus+Vector3.RIGHT*2.68),"the solid gate pier blocks sight")
	var hit:=0.
	for fps in [30,60,120]:
		var dt:float=1./fps
		sight.advance(gate,false,0.,true)
		for i in roundi(.14*fps):hit=sight.advance(gate,true,dt,false)
		verify(hit==0.,"no expansion on a brush at %d fps"%fps)
		for i in fps:hit=sight.advance(gate,true,dt,false)
		for i in roundi(.32*fps):hit=sight.advance(gate,false,dt,false)
		verify(hit==1.,"hold across a brief gap at %d fps"%fps)
		for i in fps:hit=sight.advance(gate,false,dt,false)
		verify(hit==0. and not sight.states.has(gate),"fully restored at %d fps"%fps)
	# Jitter on both sides of the sill must not toggle the entry cutaway.
	school.threshold(eye,at+Vector3.BACK,false,0.)
	var stable:=true
	for j in 90:
		if school.threshold(eye,at+Vector3.BACK*.25*sin(j),false,.016)>0.:stable=false
	for j in 30:school.threshold(eye,at+Vector3.FORWARD,false,.016)
	for j in 90:
		if school.threshold(eye,at+Vector3.BACK*.25*sin(j),false,.016)<1.:stable=false
	verify(stable,"one threshold crossing despite repeated reversals on the sill")
	verify(school.threshold(eye,focus,true,.016)==0.,"overview restores gate and belfries")

func run(scene):
	game=scene
	var ridge=game.ridge
	var hero=game.hero
	var ui=game.ui
	await game.get_tree().process_frame
	check_sight(ridge)
	hero.warp(Vector2(182,-65))
	verify(hero.clear_line(Vector2(182,-67),Vector2(182,-80)),"continuous north gate")
	verify(is_equal_approx(hero.floor_at(Vector2(182,-70.01)),7.19),"flush with north road")
	verify(hero.floor_at(Vector2(166,-99))<0 and hero.floor_at(Vector2(210,-168))<0 and hero.floor_at(Vector2(165,-71))<0,"water, broken span and city wall blocked")
	verify(ridge.autumn(7.19)<ridge.autumn(19) and ridge.autumn(19)<ridge.autumn(35) and ridge.autumn(35)<ridge.autumn(43),"autumn advances with height")
	var stair_error := 0.
	for flight in ridge.terrain.stairs:
		for i in flight.tops.size():
			var center:Vector2=flight.start+flight.direction*(flight.span*(i+.5)/flight.tops.size())
			for side in [-1.,0.,1.]:
				var hit=ridge.surface(center+flight.direction.orthogonal()*side*flight.half*.78)
				stair_error=maxf(stair_error,absf(hit-flight.tops[i]))
	verify(stair_error<.16,"feet follow the full width of the treads, maximum deviation %.3f" % stair_error)
	for i in 100: hero.move(.016,Vector2.UP,true,0)
	verify(hero.position.z< -72,"walk through the gate with keyboard")
	travel(182,-76)
	verify(game.on_ridge and not game.in_town,"HUD changes after the gate")
	await shot("entrance",.16,false)
	ui.show_panel("atlas")
	var click:=InputEventMouseButton.new()
	click.button_index=MOUSE_BUTTON_LEFT
	click.pressed=true
	click.position=preload("res://luoxia/atlas.gd").row(9).get_center()
	ui.mouse(click)
	verify(ui.locked and ui.locked.flag=="ridge_school","select Tangmen from the atlas")
	click.position=Vector2(1050,567)
	ui.mouse(click)
	verify(ui.mode=="" and not hero.route.is_empty() and hero.route.back().distance_to(Vector2(164,-154))<.1,"atlas sets full climbing route")
	check_connected(hero.town_grid)
	hero.route.clear()
	travel(174,-89)
	await shot("lake",.22)
	travel(174,-99)
	verify(absf(hero.position.y-10.28)<.04,"stone bridge crest")
	await shot("arch",1.12)
	travel(186,-101)
	await shot("temple",-1.08)
	travel(148,-99)
	await shot("pavilion",-.94)
	travel(156,-116.2)
	await shot("steps",1.13)
	travel(134,-133)
	verify(game.nearby().is_empty(),"unobstructed scenic path")
	await shot("falls",-.2)
	travel(169,-143)
	await shot("valley",-1.09)
	travel(154,-126)
	await shot("path",-.74)
	travel(164,-142)
	hero.heading=Vector2.UP
	await shot("gate",0.)
	var inside_frame:=true
	var viewpoints:=[Vector2(164,-142),Vector2(164,-145),Vector2(164,-148),Vector2(164,-150),
		Vector2(164,-154),Vector2(164,-161),Vector2(164,-171),Vector2(164,-184),
		Vector2(121,-152),Vector2(203,-184),Vector2(142,-153),Vector2(186,-184),
		Vector2(144,-186),Vector2(160,-191),Vector2(168,-191)]
	for spot in viewpoints:
		hero.warp(spot)
		for factor in [.81,1.,1.52]:
			game.zoom=factor
			for i in 12:
				game.orbit=i*TAU/12.
				game.update_view(0.,true)
				for height in [0.,1.65]:
					if not game.camera.is_position_in_frustum(hero.position+Vector3.UP*height):
						inside_frame=false
	verify(inside_frame,"feet and head stay in frame at 540 courtyard viewpoints")
	game.zoom=1.
	game.orbit=0.
	hero.warp(Vector2(164,-142))
	travel(164,-150)
	hero.heading=Vector2.UP
	await shot("court",0.,false)
	var figures=ridge.residents.members
	var disciples=ridge.get_node("Disciples").get_children()
	verify(disciples.size()==18 and disciples.all(func(actor):
		var foot=Vector2(actor.global_position.x,actor.global_position.z)
		return absf(ridge.surface(foot)+.027-actor.global_position.y)<.05 and hero.floor_at(foot)<0.
	),"apprentices stand on their reserved ground")
	verify(figures.size()==4,"four permanent residents")
	for id in figures:
		var actor=figures[id]
		var point=ridge.residents.CAST[id].point
		verify(actor.figure.figure is Sprite3D and actor.label.visible,"sprite and name "+id)
		verify(hero.floor_at(point)<0 and absf(actor.root.position.y-23.317)<.02,"reserved floor "+id)
	game.zoom=1.12
	await shot("cast",0.)
	verify(figures.values().all(func(a):return not a.label.visible),"clean view without nameplates")
	game.zoom=1.
	travel(164,-154)
	verify(game.nearby()=="" and game.profile.stage==0,"courtyard free of quest triggers")
	travel(121,-152)
	await shot("forge")
	travel(164,-154)
	travel(164,-171)
	await shot("landing")
	travel(164,-184)
	await shot("palace")
	travel(160,-191)
	verify(hero.position.y>42.,"western porch steps")
	travel(168,-191)
	verify(hero.position.y>42.,"eastern porch steps")
	travel(203,-184)
	await shot("tower")
	travel(164,-184)
	travel(139,-187)
	travel(164,-154)
	travel(211,-155)
	await shot("bridge",.13)
	travel(182,-164)
	await shot("grove",1.15)
	travel(161,-169)
	game.interact()
	verify(ridge.looking,"mist reveal")
	for frame in 100: game.update_view(.016)
	await shot("mist",.72)
	game.interact()
	for frame in 100: game.update_view(.016)
	verify(not ridge.looking and ridge.reveal==0.,"release view")
	travel(139,-187)
	hero.heading=Vector2.UP
	await shot("lodge")
	var worst := 100.
	for factor in [.81,1.,1.52]:
		game.zoom=factor
		for i in 36:
			game.orbit=i*TAU/36.
			game.update_view(0,true)
			for sample in range(1,61):
				var p: Vector3=(hero.position+Vector3.UP*.78).lerp(game.camera.position,sample/60.)
				worst=minf(worst,p.y-ridge.surface(Vector2(p.x,p.z)))
	verify(worst>0,"summit orbit at three zoom levels, minimum clearance %.2f" % worst)
	game.zoom=1.
	game.orbit=0.
	travel(139,-188.5)
	verify(game.nearby()=="","lodge exterior")
	verify(ridge.districts.all(func(place): return place[1] in game.profile.seen),"all ridge landmarks")
	ui.show_panel("atlas")
	verify(ui.sheet().title=="落霞岭","local map")
	await shot("atlas",0.,false)
	ui.page_to(3)
	verify(ui.pin()==Vector2(562,62),"county map pin")
	ui.show_panel("")
	game.overview=true
	await shot("overview",.07)
	game.overview=false
	var time=game.world_time
	var saved_minutes=time.minutes
	for sample in [["spring",43,720,0],["summer",134,830,0],["snow",312,760,7],["dusk",224,1090,0]]:
		time.preview=sample[1]*1440+sample[2]
		time.manual=sample[3]
		time.refresh()
		travel(174,-93)
		await shot(sample[0],.35)
		var palette=ridge.earth.get_shader_parameter("climate")
		verify(palette.is_equal_approx(ridge.lake_material.get_shader_parameter("climate")),"weather on land and lake "+sample[0])
		if sample[0]=="snow": verify(palette.z>.9,"winter terrain")
	time.cycle(KEY_F9)
	verify(time.minutes==saved_minutes and time.preview<0,"preview leaves clock unchanged")
	travel(151,-117)
	game.orbit=1.1
	game.update_view(0,true)
	var mark=Vector2(148,-118.4)
	var pixel=game.camera.unproject_position(Vector3(mark.x,hero.floor_at(mark),mark.y))
	verify(game.pick_ground(pixel).distance_to(mark)<.02,"pick on the ascending trail")
	travel(180,-63)
	verify(game.in_town and not game.on_ridge and ui.local_index()==6,"return to Qinghe")
	verify(game.nearby()=="对话 · 值门弟子","return to original gate attendant")
	game.profile.seen=[]
	game.restore("user://ridge_check.json")
	verify("ridge_school" in game.profile.seen and "ridge_gate" in game.profile.seen and "ridge_medicine" in game.profile.seen,"restore ridge visits")
	for player in game.get_children():
		if player is AudioStreamPlayer: player.stop()
	await game.get_tree().create_timer(.12).timeout
	print("RIDGE FINISHED failures=",failures)
	game.get_tree().quit(failures)

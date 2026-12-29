extends SceneTree

# Exercise the perspective camera against the actual walk masks. Never select
# a save slot. Timing is optional and only meaningful on a graphical display.
var game
var errors=0
var checks=0
var stage
var peak=0.
var samples=0

func _initialize():
	run.call_deferred()

func expect(ok,label):
	checks+=1
	if not ok:
		printerr("DIORAMA ",label," ",[game.land,game.pos,game.mode,game.road.size(),game.lens_zoom])
		errors+=1

func key(code):
	var ev=InputEventKey.new()
	ev.keycode=code
	ev.pressed=true
	game._input(ev)

func inspect_station(idx,origin,target):
	game.relocate(idx,origin)
	var path=game.paths[idx]
	expect(path.free_at(origin) and path.free_at(target),"invalid test station %s"%target)
	for zoom in [.72,1.,1.24]:
		game.relocate(idx,origin)
		game.want_zoom=zoom
		game.lens_zoom=zoom
		game.view.frame_scene()
		for x in range(-112,113,14):
			for z in range(-67,68,12):
				var p=origin+Vector2(x,z)
				if not path.free_at(p):continue
				var screen=stage.uv(p)
				if not Rect2(30,30,1220,660).has_point(screen):continue
				var gap=stage.ground_at(screen).distance_to(p)
				peak=maxf(gap,peak)
				samples+=1
				expect(gap<1.,"projection %s off by %.3f"%[p,gap])
		game.mouse(stage.uv(target),true)
		for j in 240:
			game.tick(1./60.)
			if game.road.is_empty():break
		expect(game.mode=="walk" and game.pos.distance_to(target)<1.,"click to %s"%target)
	key(KEY_0)
	for j in 80:game.tick(1./60.)
	expect(is_equal_approx(game.lens_zoom,1.),"reset zoom")
	key(KEY_V)
	expect(stage.optics==0.,"disable blur")
	key(KEY_V)
	expect(stage.optics>0.,"restore blur")
	game.view.frame_scene()
	var a=stage.uv(game.pos)
	game.tick(.05,Vector2.RIGHT,true)
	var delta=stage.uv(game.pos)-a
	expect(delta.x>4. and absf(delta.y)<delta.x*.3,"right motion %s"%delta)
	var d=Vector2(1,-1)
	game.tick(.05,d)
	var last=game.facing
	game.tick(.05)
	expect(last==3 and game.facing==last,"diagonal idle %s -> %s"%[last,game.facing])

func speed():
	for j in 15:
		game.tick(1./60.)
		game.queue_redraw()
		await RenderingServer.frame_post_draw
	var start=Time.get_ticks_usec()
	for j in 90:
		game.tick(1./60.)
		game.queue_redraw()
		await RenderingServer.frame_post_draw
	print("DIORAMA zone=",game.land," average=%.2f ms/frame"%((Time.get_ticks_usec()-start)/90000.))

func run():
	game=load("res://diorama/game.tscn").instantiate()
	game.set_meta("testing",true)
	game.set_meta("prefix","user://diorama_qa_%d_"%OS.get_process_id())
	root.add_child(game)
	game.set_process(false)
	game.set_process_input(false)
	stage=game.view.stage
	game.step=16
	game.heard=31
	var starts=[Vector2(304,226),Vector2(585,375),Vector2(302,398),Vector2(415,636)]
	var ends=[Vector2(355,237),Vector2(666,371),Vector2(368,401),Vector2(392,637)]
	for j in 4:
		inspect_station(j,starts[j],ends[j])
		if OS.has_environment("QINGXI_BENCH") and DisplayServer.get_name()!="headless":
			await speed()
	game.queue_free()
	await process_frame
	print("DIORAMA checks=",checks," samples=",samples," peak=%.3f"%peak," failures=",errors)
	quit(1 if errors else 0)

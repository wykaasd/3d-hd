extends SceneTree
## Deterministic in-engine capture. No player saves or extra scenery.
var g
var out=""
var frame=0
var fps=24
var failed=false

func _initialize():run.call_deferred()

func stage(zone,p,night=false):
	g.relocate(zone,p)
	g.voyage.state.night=night
	g.night_blend=float(night)
	g.banner=0.
	g.display=0.
	g.fade=0.
	g.clean=true
	g.want_zoom=1.
	g.lens_zoom=1.
	print(frame," begin ",zone," at ",g.pos)
	if out!="":
		for j in 3:
			g.queue_redraw()
			await RenderingServer.frame_post_draw

func shoot(duration):
	for n in int(duration*fps):
		g.tick(1./fps)
		g.clean=true
		g.fade=0.
		if out!="":
			g.queue_redraw()
			await RenderingServer.frame_post_draw
			var img=root.get_texture().get_image()
			if img.save_jpg(out.path_join("%04d.jpg"%frame),.974)!=OK:
				failed=true
				return
		frame+=1
	print(frame," end ",g.mode," ",g.pos)

func stroll(zone,a,b,seconds,night=false):
	await stage(zone,a,night)
	var dest=g.paths[zone].safe(b)
	g.navigate(dest)
	await shoot(seconds)
	if g.pos.distance_to(dest)>4.:
		printerr("Incomplete path to ",dest," (gap ",g.pos.distance_to(dest),")")
		failed=true

func panorama(i,seconds,night=false,sundown=false):
	await stage(g.sights.BOOK[i][0],g.sights.points[i],night)
	g.sights.enter(i)
	if sundown:
		await shoot(seconds*.5)
		g.keyboard(KEY_T)
		await shoot(seconds*.5)
	else:await shoot(seconds)

func run():
	out=OS.get_environment("TOUR_OUT")
	if out!="":DirAccess.make_dir_recursive_absolute(out)
	g=load("res://diorama/game.tscn").instantiate()
	g.set_meta("testing",true)
	g.set_meta("prefix","user://tour_%d_"%OS.get_process_id())
	root.add_child(g)
	g.set_process(false)
	g.set_process_input(false)
	g.step=16
	g.herbs=7
	g.voyage.state.flags.airborne=true
	g.voyage.state.journal.append("ticket")
	g.voyage.state.done=true
	g.voyage.active={}
	await stage(1,Vector2(285,277))
	g.want_zoom=.76
	g.lens_zoom=.93
	await shoot(2.5)
	await stroll(1,Vector2(443,373),Vector2(838,375),4.)
	await panorama(0,3.)
	await stage(2,Vector2(224,591))
	g.want_zoom=.8
	await shoot(2.5)
	await stage(2,Vector2(927,336),true)
	g.want_zoom=.82
	await shoot(2.5)
	await stroll(2,Vector2(688,600),Vector2(688,942),3.5)
	await stage(2,g.sights.DOCKS[0])
	g.sights.embark(0)
	await shoot(4.5)
	await panorama(3,4.,false,true)
	await panorama(8,3.)
	await stage(3,Vector2(460,382))
	g.want_zoom=1.16
	await shoot(3.5)
	await panorama(6,4.,true)
	await panorama(10,3.)
	await panorama(11,4.,false,true)
	print("Tour total ",frame," frames")
	g.queue_free()
	await process_frame
	quit(1 if failed else 0)

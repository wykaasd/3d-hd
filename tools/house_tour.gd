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

func visit(x,z,duration,zoom=.86,dark=false):
	await stage(2,Vector2(x,z),dark)
	g.want_zoom=zoom
	g.lens_zoom=1.17
	await shoot(duration)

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
	await horizon(0,3.5)
	await visit(1582,348,3.,.77)
	await stroll(2,Vector2(2028,356),Vector2(2028,176),3.)
	await visit(1582,165,3.,.88)
	await inside(7,3.5,1)
	await inside(19,3.,2)
	await inside(2,3.,2)
	await inside(20,3.,2)
	await horizon(5,3.)
	await visit(1150,1300,1.5,.84)
	g.keyboard(KEY_T)
	await shoot(1.5)
	await stroll(2,Vector2(1150,1420),Vector2(1150,1692),3.5,true)
	await inside(35,3.,2,true)
	await inside(1,3.,1,true)
	await inside(45,3.,2,true)
	await horizon(4,3.,true)
	print("Tour total ",frame," frames")
	g.queue_free()
	await process_frame
	quit(1 if failed or frame!=1116 else 0)

func horizon(k,seconds,dark=false):
	var point=g.lookout.BOOK[2][k][2]
	await stage(2,point,dark)
	g.keyboard(KEY_Y)
	if g.mode!="lookout":failed=true
	g.lookout.active=k
	await shoot(seconds)

func inside(k,seconds,code,dark=false):
	await stage(2,g.houses.address(k),dark)
	g.houses.enter(k)
	await shoot(.5)
	g.keyboard(KEY_1 if code==1 else KEY_2)
	await shoot(1.5)
	if g.houses.state!=("chat" if code==1 else "examine"):failed=true
	if code==2:
		g.keyboard(KEY_E)
		await shoot(.5)
		g.keyboard(KEY_E)
	else:await shoot(.5)
	await shoot(seconds-2.5)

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
		if out!="":
			g.queue_redraw()
			await RenderingServer.frame_post_draw
			var img=root.get_texture().get_image()
			if img.save_jpg(out.path_join("%04d.jpg"%frame),.974)!=OK:
				failed=true
				return
		frame+=1
	print(frame," end ",g.mode," ",g.pos)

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
	var h=g.houses
	await stage(2,h.address(2)+Vector2(0,83))
	h.pointer=2
	h.travel()
	await shoot(4.5)
	verify(2,0)
	walk(Vector2(6,4))
	await shoot(1.5)
	g.keyboard(KEY_3)
	await shoot(5.)
	verify(2,1)
	g.keyboard(KEY_1)
	await shoot(2.5)
	g.keyboard(KEY_E)
	g.keyboard(KEY_ESCAPE)
	await shoot(1.5)
	verify(2,0)
	h.aim(2)
	await shoot(3.)
	if g.mode!="walk":failed=true
	await house(7)
	await shoot(2.5)
	var r=h.layout.bay_rect
	walk(Vector2(r[0]+8.,(r[1]+r[3])*.5))
	await shoot(2.5)
	g.keyboard(KEY_4)
	await shoot(4.)
	verify(7,2)
	g.keyboard(KEY_1)
	await shoot(2.5)
	await house(5)
	await shoot(2.)
	g.keyboard(KEY_3)
	await shoot(3.)
	verify(5,1)
	await house(1)
	await shoot(1.5)
	walk(Vector2(-34,4))
	await shoot(1.5)
	g.keyboard(KEY_T)
	await shoot(3.5)
	g.keyboard(KEY_4)
	await shoot(3.)
	verify(1,2)
	await house(11)
	await shoot(3.)
	g.keyboard(KEY_4)
	await shoot(3.5)
	verify(11,2)
	await house(35,true)
	await shoot(3.)
	g.keyboard(KEY_3)
	await shoot(3.)
	verify(35,1)
	g.keyboard(KEY_1)
	await shoot(2.5)
	print("MANOR TOUR ",frame," frames, failed=",failed)
	g.queue_free()
	await process_frame
	quit(1 if failed or frame!=1416 else 0)
func walk(point):
	var h=g.houses
	if not h.floorplan.clear(point,h.person):failed=true
	h.target=point
	h.request=-1
	h.floorplan.last=Vector2.INF
func house(j,dark=false):
	await stage(2,g.houses.address(j),dark)
	g.houses.enter(j)
func verify(j,k):
	if g.houses.current!=j or g.houses.storey!=k or g.houses.flight!=0:
		printerr("Incomplete ",j," ",k," at ",frame," ",g.houses.pos)
		failed=true

extends SceneTree
## Fixed in-game cameras for material and lighting review. Read-only with no save slot.
const VIEWS=[
	["home",0,329,245,1.],["porch",1,285,277,.76],["meadow",1,440,381,1.16],
	["creek",1,619,373,1.],["orchard",1,673,176,1.08],["barley",1,981,423,.97],
	["tea",2,224,591,.84],["market",2,927,336,1.],["square",2,568,402,1.12],
	["pass",2,928,184,1.],["jetty",2,435,711,1.09],["canal",2,688,788,1.16],
	["gallery",2,1150,782,.93],["falls",3,460,382,1.],["crag",3,156,216,1.06],
	["temple",3,1002,246,1.],["maple",3,837,432,1.12],["shore",3,798,606,1.08],
	["gate",4,660,823,1.],["whale",4,426,349,1.1],["halo",4,660,182,1.08],
	["dyers",2,1582,350,1.],["ink",2,2028,316,1.],["inside",2,2028,175,1.],
	["loom",2,1582,164,1.],["copper",2,2510,168,1.],["bell",2,2488,398,1.],
	["foundry",2,2500,590,1.],["lecture",2,2087,590,1.],["newbridge",2,1970,779,1.18],
	["alley",2,420,1275,1.],["play",2,1150,1300,1.],["lights",2,1150,1560,1.],
	["shipyard",2,1950,1510,1.],["kiln",2,2530,1530,1.],["fair",2,1020,1850,1.],
	["work",2,1750,1375,1.],["wharf",2,1880,1818,1.],["park",2,420,1880,1.],
	["pottery",2,2590,1925,1.],["docks",2,2160,1241,1.],["mansion",2,490,1205,1.],
	["west",2,217,388,.85],["bridge6",2,2530,789,1.],["shop",2,1070,373,.84]]
var out=OS.get_environment("RIVER_SHOTS")
var g
var errors=0
var count=0
var active=0
var verified={}
var bench=int(OS.get_environment("BENCH_FRAMES"))

func _initialize():run.call_deferred()

func capture(key):
	if out=="":return
	g.queue_redraw()
	await RenderingServer.frame_post_draw
	var img=root.get_texture().get_image()
	if img.save_png(out.path_join(key+".png"))!=OK:errors+=1
	count+=1

func run():
	g=load("res://diorama/game.tscn").instantiate()
	g.set_meta("testing",true)
	g.set_meta("prefix","user://lighttest_%d_"%OS.get_process_id())
	root.add_child(g)
	g.set_process(false)
	g.set_process_input(false)
	g.step=16
	g.herbs=7
	g.voyage.state.flags.airborne=true
	g.voyage.state.journal.append("ticket")
	g.voyage.state.done=true
	g.voyage.active={}
	var selection=OS.get_environment("MATERIAL_VIEWS").split(",",false)
	for row in VIEWS:
		if selection.size()>0 and not row[0] in selection:continue
		active+=1
		g.relocate(row[1],Vector2(row[2],row[3]))
		g.clean=true
		g.display=0.
		g.fade=0.
		g.banner=0.
		g.lens_zoom=row[4]
		g.want_zoom=row[4]
		for night in [false,true]:
			g.voyage.state.night=night
			g.night_blend=float(night)
			g.clock=4.4
			g.view.frame_scene()
			var stage=g.view.stage
			if stage.key!=row[1]:errors+=1
			if not verified.has(stage.key):
				var volume=stage.library[stage.key].surface
				if not volume.ready or volume.dims.x<200 or volume.pages.size()!=3:
					printerr("Missing baked surface for ",stage.key)
					errors+=1
				if stage.lens.get_shader_parameter("opening_count")<1:errors+=1
				for part in stage.library[stage.key].meshes:
					if not part[1] in stage.MATERIALS:errors+=1
				verified[stage.key]=volume.ready
			if stage.uv(g.pos).distance_to(Vector2(640,360))>270.:errors+=1
			if out=="" or DisplayServer.get_name()=="headless":continue
			for j in 6:
				g.queue_redraw()
				await RenderingServer.frame_post_draw
			await capture(row[0]+("_night" if night else ""))
			if bench>0 and not night and row[0] in ["creek","canal","square","maple","gate","ink","play","shipyard","pottery"]:
				var start=Time.get_ticks_usec()
				for i in bench:
					g.tick(.016)
					g.eased=g.pos+Vector2(24*sin(i*.054),6.*cos(i*.054))
					g.queue_redraw()
					await RenderingServer.frame_post_draw
				print("TIME ",row[0]," %.2f ms"%((Time.get_ticks_usec()-start)/(1000.*bench)))
				g.eased=g.pos
	if active==0:errors+=1
	if out!="" and DisplayServer.get_name()!="headless" and count!=active*2:errors+=1
	print("SURFACES views=",active," maps=",verified.size()," shots=",count," failures=",errors)
	g.queue_free()
	await process_frame
	quit(0 if errors==0 else 1)

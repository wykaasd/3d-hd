extends SceneTree
## In-game render benchmark. Run with --disable-vsync, a dedicated APPDATA and RESULTS path.
## Frames include moving townsfolk, current weather, post, water, shadows and HUD.
const STOPS=[
	["start",-3.48,2.66,0.],["field",44.,3.,0.],["market",123.,4.,-.32],
	["along",137.,3.,-1.54],["canal",168.2,38.,.6],["quay",182.,79.78,3.08],
	["ravine",162.8,-134.01,3.28],["cascade",134.,-133.,.02],
	["palace",164.,-184.,0.],["summit",165.,-139.,.16],["county",182.,4.,0.],
	["shower",182.,47.,.275,793,4],["snow",-3.48,2.66,0.,1093,7],["evening",182.,79.78,0.,1143,0],
]
var game
func _initialize()->void:
	begin.call_deferred()

func _ms(ordered:Array,percentile:float)->float:
	return snappedf(ordered[clampi(ceili(percentile*ordered.size())-1,0,ordered.size()-1)],.01)

func begin()->void:
	if DisplayServer.get_name()=="headless" or not OS.get_environment("RESULTS"):
		printerr("A graphical renderer and RESULTS directory are required.")
		quit(1)
		return
	Engine.max_fps=0
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	seed(1703)
	game=load("res://main.tscn").instantiate()
	game.farewell_preview=true
	root.add_child(game)
	while game.preparing:await process_frame
	game.music.stop()
	game.muted=true
	game.set_process(false)
	game.set_process_input(false)
	game.reset(false)
	game.world_time.preview=182*1440+460
	game.world_time.manual=0
	game.world_time.refresh()
	var level:=OS.get_environment("QX_LEVEL")
	game.set_quality(level.to_int() if level else 1,false)
	var frames:=OS.get_environment("QX_FRAMES").to_int()
	if frames<1:frames=48
	var selection:=OS.get_cmdline_user_args()
	var device:=RenderingServer.get_video_adapter_name()
	var result:={"gpu":device,"size":str(root.size),"settings":game.graphics.settings,"points":{}}
	print("BENCH ",device," ",root.size," ",game.graphics.settings)
	for stop in STOPS:
		if not selection.is_empty() and not stop[0] in selection:continue
		game.trails.cancel(true)
		game.world_time.preview=182*1440+(stop[4] if stop.size()>4 else 460)
		game.world_time.manual=stop[5] if stop.size()>5 else 0
		game.world_time.refresh()
		game.hero.warp(Vector2(stop[1],stop[2]))
		game.orbit=stop[3]
		game.zoom=1.
		game.overview=stop[0] in ["county","summit"]
		game.clock=3.5
		game.update_view(0.,true)
		game.update_people(0.)
		var ms:Array[float]=[]
		var cpu:Array[float]=[]
		var start:=0
		var last:=0
		var draws:=0.
		var primitives:=0.
		for n in range(-18,frames):
			var tick:=Time.get_ticks_usec()
			game._process(1./60.)
			if n>=0:cpu.append(float(Time.get_ticks_usec()-tick)*.001)
			await RenderingServer.frame_post_draw
			var now:=Time.get_ticks_usec()
			if n==-1:start=now
			if n>=0:
				ms.append((now-last)*.001)
				draws+=Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
				primitives+=Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)
			last=now
		ms.sort()
		cpu.sort()
		var data:={"fps":snappedf(1000000.*frames/maxi(1,last-start),.1),"p50_ms":_ms(ms,.5),
			"p95_ms":_ms(ms,.95),"logic_ms":_ms(cpu,.5),"draws":roundi(draws/frames),
			"triangles":roundi(primitives/frames),"vram_mb":roundi(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)/1048576.)}
		print(stop[0]," ",data)
		result.points[stop[0]]=data
	var file:=FileAccess.open(OS.get_environment("RESULTS").path_join("profile.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify(result,"  "))
	file.close()
	for player in game.find_children("*","AudioStreamPlayer",true,false):player.stop()
	game.queue_free()
	for i in 6:await process_frame
	quit()

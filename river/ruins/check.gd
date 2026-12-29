extends SceneTree
## --headless --path . --script res://river/ruins/check.gd
## Omit --headless and pass -- <folder> [site ...] to render the same stations.
const R=preload("res://river/ruins/sites.gd")
const Stage=preload("res://diorama/stage.gd")
const Road=preload("res://pixel/road.gd")
const Cast=preload("res://diorama/cast.gd")
var foot=0.
var clock=2.4
var sprinting=false
var failures=0
var tested=0
var maximum=0.
func avatar():return 1

func _initialize():
	check.call_deferred()

func require(ok, text):
	if not ok:
		if failures<20:printerr(text)
		failures+=1

func check():
	var road=Road.new()
	road.load_mask(load("res://pixel/ruins_walk.png"))
	var ferry=Road.new()
	ferry.load_mask(load("res://pixel/ridge_walk.png"))
	require(ferry.free_at(R.GATE) and ferry.free_at(R.RIDGE_ENTRY) and not ferry.route(R.RIDGE_ENTRY,R.GATE).is_empty(),"Invalid ferry gate")
	var stations=R.POINTS.duplicate()
	stations["arrival"]=R.ENTRY
	stations["departure"]=R.SOUTH
	for key in stations:
		var a=stations[key]
		require(road.free_at(a),"unwalkable "+key)
		for next in stations:
			if key==next:continue
			var b=stations[next]
			var path=road.route(a,b)
			require(not path.is_empty() and path.back()==b,"no route "+key+" -> "+next)
			var prev=a
			for step in path:
				require(road.line(prev,step),"off road "+key+" -> "+next)
				prev=step
	var stage=Stage.new()
	root.add_child(stage)
	stage.show_set(R.LAND)
	var approaches=[]
	for id in R.POINTS:
		var destination=R.POINTS[id]
		for advance in [Vector2(34,7),Vector2(-34,7),Vector2(0,27)]:
			if road.free_at(destination+advance):
				approaches.append(destination+advance)
				break
	for endpoint in approaches:
		for key in stations:
			require(not road.route(endpoint,stations[key]).is_empty(),"unreachable after conversation "+str([endpoint,key]))
			require(not road.route(stations[key],endpoint).is_empty(),"unreachable from conversation "+str([endpoint,key]))
	var actors=Cast.new()
	actors.setup(self,stage)
	for key in stations:
		var p=stations[key]
		for zoom in [.72,1.,1.24]:
			stage.compose(p,526.*zoom,36.,-6.,25.+16.*(1.-smoothstep(150.,240.,p.y)),clock,p)
			for x in range(-150,151,11):
				for z in range(-100,101,11):
					var q=p+Vector2(x,z)
					if not road.free_at(q):continue
					var uv=stage.uv(q)
					if not Rect2(0,0,1280,720).has_point(uv):continue
					var gap:float=stage.ground_at(uv).distance_to(q)
					maximum=maxf(maximum,gap)
					tested+=1
					require(gap<1.,"projection error "+str([key,q,gap]))
	R.animate(stage,clock,{"west":true,"cache_a":true})
	require(not stage.zone.get_node("hide_signal_cache_a").visible,"collected chest")
	require(stage.zone.get_node("hide_signal_cache_b").visible,"unopened chest")
	require(stage.zone.get_node("hide_signal_west").visible,"lit beacon")
	require(not stage.zone.get_node("hide_signal_east").visible,"unlit beacon")
	print("TIANZHU routes=%d approaches=%d projections=%d max_delta=%.4f failures=%d" % [stations.size()*(stations.size()-1),approaches.size()*stations.size()*2,tested,maximum,failures])
	var args=OS.get_cmdline_user_args()
	if args.size()>0 and DisplayServer.get_name()!="headless":
		DirAccess.make_dir_recursive_absolute(args[0])
		for key in stations:
			if args.size()>1 and key not in args:continue
			var p=stations[key]
			stage.compose(p,526.,36.,-6.,25.+16.*(1.-smoothstep(150.,240.,p.y)),clock,p)
			stage.lens.set_shader_parameter("twilight",.12)
			R.animate(stage,clock,{"west":true,"east":true})
			actors.begin()
			actors.hero(p,0,false,1.)
			actors.finish()
			for j in 4:await RenderingServer.frame_post_draw
			var path=args[0].path_join(key+".png")
			var img=root.get_texture().get_image()
			require(img.save_png(path)==OK,"image "+path)
			print("Saved ",path)
	stage.queue_free()
	await process_frame
	quit(0 if failures==0 else 1)

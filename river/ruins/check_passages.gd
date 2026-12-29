extends SceneTree
## --headless --path . --script res://river/ruins/check_passages.gd
## Omit --headless and pass -- <folder> [site ...] to render the same stations.
const Boat=preload("res://river/ruins/airship.gd")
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
	road.load_mask(load("res://pixel/ridge_walk.png"))
	# Verify every real A* edge against Road.line's per-pixel checks. This is
	# stronger than connected components of the six-pixel A* mask alone.
	var edges=0
	for y in road.grid.region.size.y:
		for x in road.grid.region.size.x:
			var start=Vector2i(x,y)
			if road.grid.is_point_solid(start):continue
			for d in [Vector2i(1,0),Vector2i(0,1),Vector2i(1,1),Vector2i(-1,1)]:
				var end=start+d
				if not road.grid.is_in_boundsv(end) or road.grid.is_point_solid(end):continue
				if d.x and d.y:
					if road.grid.is_point_solid(Vector2i(end.x,y)) or road.grid.is_point_solid(Vector2i(x,end.y)):continue
				var a=Vector2(start*road.SPAN)
				var b=Vector2(end*road.SPAN)
				require(road.line(a,b) and road.line(b,a),"Blocked edge "+str([a,b]))
				edges+=1
	print("LUOXIA traversable edges checked both ways ",edges)
	var stations={
		"entry":Vector2(900,881),"south":Vector2(900,922),
		"starting":Vector2(816,788),"lantern":Vector2(798,606),
		"gorge":Vector2(542,641),"arch":Vector2(415,636),
		"flower":Vector2(275,488),"medicine":Vector2(224,355),
		"oak":Vector2(156,216),"waygate":Vector2(147,283),
		"gate":R.GATE,"return":R.RIDGE_ENTRY,"falls":Vector2(478,374),
		"pier":Vector2(631,393),"bend":Vector2(749,451),
		"pavilion":Vector2(837,432),"ascent":Vector2(911,350),
		"temple":Vector2(1002,246),"shore":Vector2(1090,468),
		"echo1":Vector2(962,825),"echo2":Vector2(449,374),
		"stairs":Vector2(783,660),"above":Vector2(949,314),
		"fork":Vector2(875,431),"east":Vector2(1002,468)}
	for key in stations:
		var a=stations[key]
		require(road.free_at(a),"unwalkable "+key)
		for next in stations:
			if key==next:continue
			var b=stations[next]
			var path=road.route(a,b)
			require(not path.is_empty() and path.back()==b,"no route "+key+" -> "+next)
			if path.is_empty():
				var grid_points=road.grid.get_point_path(road.cell(a),road.cell(b))
				for pt in range(1,grid_points.size()):
					if not road.line(grid_points[pt-1],grid_points[pt]):printerr("block ",grid_points[pt-1], " --> ",grid_points[pt])
			var prev=a
			for step in path:
				require(road.line(prev,step),"off road "+key+" -> "+next)
				prev=step
	var stage=Stage.new()
	root.add_child(stage)
	stage.show_set(3)
	var approaches=[]
	for id in stations:
		var destination=stations[id]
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
			stage.compose(p,508.*zoom,38.,7.,25.,clock,p)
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
	print("LUOXIA routes=%d approaches=%d projections=%d max_delta=%.4f failures=%d" % [stations.size()*(stations.size()-1),approaches.size()*stations.size()*2,tested,maximum,failures])
	var args=OS.get_cmdline_user_args()
	if args.size()>0 and DisplayServer.get_name()!="headless":
		DirAccess.make_dir_recursive_absolute(args[0])
		var night="night" in args
		for key in stations:
			if args.size()>(2 if night else 1) and key not in args:continue
			var p=stations[key]
			stage.compose(p,508.,38.,7.,25.,clock,p)
			stage.illumination(1. if night else 0.,.12)
			Boat.show_ship(stage,clock)
			actors.begin()
			actors.hero(p,0,false,1.)
			actors.finish()
			for j in 4:await RenderingServer.frame_post_draw
			var path=args[0].path_join(key+("_night" if night else "")+".png")
			var img=root.get_texture().get_image()
			require(img.save_png(path)==OK,"image "+path)
			print("Saved ",path)
	stage.queue_free()
	await process_frame
	quit(0 if failures==0 else 1)

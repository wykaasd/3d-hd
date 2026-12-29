extends SceneTree
## Run --headless --path . --script res://river/ruins/check_canal.gd .
## Add -- source to test the latest on-disk mask before editor import.
const C=preload("res://pixel/chronicle.gd")
const Journey=preload("res://river/route.gd")
const Views=preload("res://river/sights.gd")
const Stage=preload("res://diorama/stage.gd")
const Road=preload("res://pixel/road.gd")
const SPAN=Road.SPAN
var road=Road.new()
var stage=Stage.new()
var errors={}
var places={}
var approaches={}
var projections=0
var worst=0.
var worst_pair=[]
var checks=0
var foot=0.
var clock=2.4
var sprinting=false
func avatar():return 1

func _initialize():
	run.call_deferred()

func flag(kind,detail):
	if not errors.has(kind):errors[kind]=0
	errors[kind]+=1
	if errors[kind]<=12:print("ERROR ",kind," ",detail)

func station(label,p,snap=false):
	var q=road.safe(p) if snap else p
	if q==null or not road.free_at(q):
		flag("blocked_station",[label,p,q])
		return
	if q!=p:print("SAFE ",label," ",p," -> ",q)
	places[label]=q

func approach(label,p,choices):
	for d in choices:
		if road.free_at(p+d):
			approaches[label]=p+d
			if not road.line(p,p+d):print("INDIRECT ",label," ",p," -> ",p+d)
			return
	approaches[label]=p
	print("CENTER ",label, " ",p)

func targets():
	station("west",C.WEST)
	station("west_spawn",Vector2(83,409))
	station("entry",C.ENTRIES[2])
	station("north",C.NORTH)
	station("north_spawn",Vector2(928,98))
	for idx in C.AT.size():
		if C.REALMS[idx]!=2:continue
		station("step_"+str(idx),C.AT[idx])
		if idx==11:approach("step_11",C.AT[idx],[Vector2(0,18)])
	for cast in C.CAST[2]:
		station(cast[1],cast[2])
		approach(cast[1],cast[2],[Vector2(28,7),Vector2(-28,7),Vector2(0,18)])
	for key in Journey.SITES:
		var data=Journey.SITES[key]
		if data[0]!=2:continue
		station(key,data[1],true)
		if places.has(key):approach("job_"+key,places[key],[Vector2(34,7),Vector2(-34,7),Vector2(0,27)])
	for loot in Journey.TREASURES:
		if loot[0]==2:station("loot_"+loot[2],loot[1],true)
	for view in Views.BOOK:
		if view[0]==2:station("view_"+view[2],view[1],true)
	for k in Views.DOCKS.size():station("ferry_"+str(k),Views.DOCKS[k])
	for p in [Vector2(432,703),Vector2(928,715),Vector2(515,883),Vector2(980,893)]:
		station("quay_"+str(p.x),p)
	for x in [224,688,1150]:
		for z in [663,792,937]:station("bridge_%d_%d"%[x,z],Vector2(x,z))
		for z in range(665,935,4):
			if not road.free_at(Vector2(x,z)):flag("bridge_centerline",[x,z])
	# Mark duplicate anchors explicitly. Routes between coincident targets use
	# the direct branch; the surrounding anchors still exercise actual A*.
	print("QINGHE stations=",places.size()," approaches=",approaches.size())
	print("JOB TARGETS ",approaches)

func edges():
	var count=0
	var free=0
	var steep=0.
	var slope_pair=[]
	for y in road.grid.region.size.y:
		for x in road.grid.region.size.x:
			var a=Vector2i(x,y)
			if road.grid.is_point_solid(a):continue
			free+=1
			for d in [Vector2i(1,0),Vector2i(0,1),Vector2i(1,1),Vector2i(-1,1)]:
				var b=a+d
				if not road.grid.is_in_boundsv(b) or road.grid.is_point_solid(b):continue
				if d.x and d.y:
					if road.grid.is_point_solid(Vector2i(b.x,y)) or road.grid.is_point_solid(Vector2i(x,b.y)):continue
				var start=Vector2(a*SPAN)
				var end=Vector2(b*SPAN)
				if not (road.line(start,end) and road.line(end,start)):
					flag("edge_hole",[start,end])
				var slope=absf(stage.altitude(2,start)-stage.altitude(2,end))/start.distance_to(end)
				if slope>steep:
					steep=slope
					slope_pair=[start,end]
				count+=1
	var stack=[road.cell(C.WEST)]
	var reached={stack[0]:true}
	while not stack.is_empty():
		var p=stack.pop_back()
		for d in [Vector2i.UP,Vector2i.LEFT,Vector2i.DOWN,Vector2i.RIGHT]:
			var n=p+d
			if reached.has(n) or not road.grid.is_in_boundsv(n) or road.grid.is_point_solid(n):continue
			if not road.line(Vector2(p*SPAN),Vector2(n*SPAN)):continue
			stack.push_back(n)
			reached[n]=true
	if reached.size()!=free:flag("grid_components",[reached.size(),free])
	print("QINGHE edges=",count," grid=",free," reached=",reached.size()," steepest=",steep," at ",slope_pair)

func path(label,a,b):
	checks+=1
	var route=road.route(a,b)
	if route.is_empty() or route.back()!=b:
		flag("no_route",[label,a,b])
		return
	var last=a
	for step in route:
		if not road.line(last,step):flag("route_gap",[label,last,step])
		last=step

func routes():
	for key in places:
		var a=places[key]
		for to in places:
			if key!=to:path(key+" -> "+to,a,places[to])
		for to in approaches:
			path(key+" => "+to,a,approaches[to])
			path(to+" => "+key,approaches[to],a)
	print("QINGHE routes=",checks)

func projection(origin,q):
	var uv=stage.uv(q)
	if not Rect2(0,0,1280,720).has_point(uv):return
	var back=stage.ground_at(uv)
	var gap:float=back.distance_to(q)
	projections+=1
	if gap>worst:
		worst=gap
		worst_pair=[origin,q,back]
	if gap>=1.:flag("misprojection",[origin,q,back,gap])

func cameras():
	# Actual default camera of diorama/world.gd for zone 2. Probe both the
	# avatar's feet and visible points ahead of each bridge and ramp.
	var origins=places.values()+approaches.values()
	for x in [224,688,1150]:
		for y in range(654,960,24):origins.append(Vector2(x,y))
	for y in range(90,304,20):origins.append(Vector2(928,y))
	for p in origins:
		stage.compose(p,529.,37.,-6.,25.,0.,p)
		projection(p,p)
		for x in range(-201,202,13):
			for y in range(-174,175,11):
				var q=p+Vector2(x,y)
				if road.free_at(q):projection(p,q)
	# Also visit every navigable A* cell, including unobvious joins.
	for y in road.grid.region.size.y:
		for x in road.grid.region.size.x:
			if road.grid.is_point_solid(Vector2i(x,y)):continue
			var p=Vector2(x*SPAN,y*SPAN)
			stage.compose(p,529.,37.,-6.,25.,0.,p)
			projection(p,p)
	print("QINGHE projections=",projections," worst=",worst," at ",worst_pair)

func render_samples(folder):
	var actors=preload("res://diorama/cast.gd").new()
	actors.setup(self,stage)
	DirAccess.make_dir_recursive_absolute(folder)
	for p in [Vector2(850,48),Vector2(858,53),Vector2(993,92),Vector2(854,200),Vector2(843,208),Vector2(1004,260),Vector2(716,569),Vector2(396,565),Vector2(224,792),Vector2(688,792),Vector2(1150,792),Vector2(432,703),Vector2(928,715),Vector2(515,883),Vector2(980,893)]:
		if not road.free_at(p):continue
		stage.compose(p,529.,37.,-6.,25.,clock,p)
		stage.illumination(0.,0.)
		actors.begin()
		actors.hero(p,0,false,1.)
		actors.finish()
		for j in 4:await RenderingServer.frame_post_draw
		var path=folder.path_join("qinghe_%d_%d.png"%[p.x,p.y])
		var img=root.get_texture().get_image()
		if img.save_png(path)!=OK:flag("image",path)
		else:print("Saved ",path)

func run():
	var tex=load("res://pixel/town_walk.png")
	var file=Image.load_from_file(ProjectSettings.globalize_path("res://pixel/town_walk.png"))
	var source="source" in OS.get_cmdline_user_args()
	if source:tex=ImageTexture.create_from_image(file)
	road.load_mask(tex)
	print("QINGHE source=",source," selected=",road.bounds," disk=",file.get_size())
	if road.image.get_size()!=file.get_size():flag("stale_import",road.bounds)
	root.add_child(stage)
	stage.show_set(2)
	var args=OS.get_cmdline_user_args()
	if DisplayServer.get_name()!="headless" and args.size()>0:
		await render_samples(args[0])
	else:
		targets()
		edges()
		cameras()
		routes()
	print("QINGHE failures=",errors)
	stage.queue_free()
	await process_frame
	quit(0 if errors.is_empty() else 1)

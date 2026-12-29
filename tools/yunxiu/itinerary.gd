extends SceneTree
## A deterministic walk for replay and camera review. Use --fixed-fps 30.
## Every leg between cuts is a continuous walk on the real map. No test
## collisions or custom cameras. The normal preview clock disables saving.
const FPS=30
const STEP=1./FPS
const JOURNEY=[
	# name, minute, weather, duration, yaw start/end, zoom, waypoints, scene, delay
	["home",460,0,4.28,.0,-.256,1.,[[-3.48,2.66],[-1.821,3.],[6.94,3.]],"",.84],
	["mill",493,0,5.7,-.374,-.106,1.03,[[25.93,-6.14],[35.65,-6.1]],"wind",.12],
	["iris",601,0,4.2,.18,.615,1.07,[[65.419,11.78],[56.3,11.78]],"",.1],
	["west",691,0,4.1,-1.116,-.352,1.11,[[89.3,3.],[101.2,3.]],"",.1],
	["market",756,0,4.8,-.59,-.134,1.086,[[116.2,3.65],[130.17,3.65]],"",.16],
	["canal",793,4,4.5,.409,-.16,1.14,[[182.,39.1],[182.,52.16]],"",.12],
	["maples",834,0,4.4,.786,.291,1.044,[[174.,-92.56],[174.,-105.37]],"",.04],
	["fall",879,0,4.45,-.592,.239,1.104,[[127.48,-133.],[140.6,-133.]],"",.12],
	["armillary",953,0,4.65,-.183,-.563,1.,[[195.22,-160.13],[198.5,-162.8],[201.,-163.]],"cliff",.12],
	["yard",984,0,5.04,.05,-.103,1.01,[[164.,-141.95],[164.,-155.74]],"",.08],
	["palace",1006,0,3.89,-.34,.099,1.035,[[164.,-175.79],[164.,-185.26]],"",.06],
	["snow",1082,7,3.968,.908,.519,.968,[[182.,4.]],"overhead",0.],
	["quay",1143,0,6.75,.476,.069,1.117,[[172.,78.64],[182.,78.64],[182.,79.78]],"harbor",.24],
	["return",1173,7,4.37,-.232,.108,1.076,[[6.32,3.],[-1.821,3.],[-3.48,2.66]],"",.08]
]
var game
var root_dir:=OS.get_environment("RESULTS")
var write_frames:=OS.get_environment("QX_FRAMES")=="all"
var quick:=OS.get_environment("QX_FRAMES")=="test"
var indices:=0
var problems:Array=[]
var takes:Dictionary={}
var time_on_feet:=0.
var distance:=0.
var faces:Dictionary={}

func _initialize()->void:
	journey.call_deferred()

func problem(text:String)->void:
	printerr("FAIL ",text)
	problems.append(text)

func mark(filename:String,image:Image)->void:
	if image.save_jpg(root_dir.path_join(filename+".jpg"),.971)!=OK:
		problem(filename)

func journey()->void:
	if not root_dir or (DisplayServer.get_name()=="headless" and not quick):
		printerr("Set RESULTS, and enable a graphical renderer for capture")
		quit(2)
		return
	DirAccess.make_dir_recursive_absolute(root_dir)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps=0
	seed(1703)
	game=load("res://main.tscn").instantiate()
	game.farewell_preview=true
	root.add_child(game)
	while game.preparing:await process_frame
	game.set_process(false)
	game.set_process_input(false)
	game.music.stop()
	game.muted=true
	game.ui.clean=true
	game.ui.hide()
	game.reset(false)
	game.set_quality(2,false)
	var filter:=OS.get_cmdline_user_args()
	for row in JOURNEY:
		if not filter.is_empty() and row[0] not in filter:continue
		await leg(row)
	var summary={"frames":indices,"seconds":float(indices)/FPS,"walk":snappedf(time_on_feet,.01),
			"distance":snappedf(distance,.01),"phases":faces.size(),"problems":problems,"shots":takes}
	print("REPLAY ",summary.seconds,"s, ",indices," frames, ",summary.distance,"m, ",summary.phases," cells, ",problems.size()," issues")
	var log:=FileAccess.open(root_dir.path_join("replay.json"),FileAccess.WRITE)
	log.store_string(JSON.stringify(summary,"  ")+"\n")
	log.close()
	for player in game.find_children("*","AudioStreamPlayer",true,false):player.stop()
	game.queue_free()
	for i in 8:await process_frame
	quit(1 if not problems.is_empty() else 0)

func leg(row:Array)->void:
	var label:String=row[0]
	var frames:=roundi(row[3]*FPS)
	var points:Array[Vector2]=[]
	for pair in row[7]:points.append(Vector2(pair[0],pair[1]))
	var hero=game.hero
	for j in points.size():
		var pos:=points[j]
		if hero.floor_at(pos)<0.:
			problem(label+" outside "+str(pos))
			return
		if j and not hero.clear_line(points[j-1],pos):
			problem(label+" blocked "+str(points[j-1])+" to "+str(pos))
			return
	var mark_view:String=row[8]
	game.trails.cancel(true)
	game.trails.wander_to=-1
	game.ridge.looking=false
	hero.route.clear()
	hero.warp(points.front())
	game.overview=mark_view=="overhead"
	game.orbit=row[4]
	game.zoom=row[6]
	hero.heading=Vector2.DOWN.rotated(-game.camera_angle()) if label=="home" or points.size()==1 else points[0].direction_to(points[1])
	hero.move(0.,Vector2.ZERO,false,game.camera_angle())
	game.world_time.preview=182*1440+row[1]
	game.world_time.manual=row[2]
	game.world_time.refresh()
	game.clock=3.5
	game.town.step(0.,hero.position.x)
	game.update_view(0.,true)
	game.update_people(0.)
	if not quick:
		for j in 10:
			game.update_view(.03,true)
			await RenderingServer.frame_post_draw
	# Waypoints use the same walking speed, footfall, stepping, door and camera
	# logic as clicking the ground. Record one image for each game update.
	var start_index:=indices
	var from_here:=distance
	var reveal_at:=-1
	var play_from:=roundi(row[9]*FPS)
	var errors:=problems.size()
	var stamps:={}
	for i in range(frames):
		var t:=float(i)/maxi(1,frames-1)
		game.orbit=lerpf(row[4],row[5],t*.58+.42*smoothstep(0.,1.,t))
		if i==play_from:
			for j in range(1,points.size()):hero.route.append(points[j])
		var p:Vector2=hero.here()
		if i>play_from and mark_view not in ["","overhead"] and hero.route.is_empty() and reveal_at<0:
			reveal_at=i+6
		if i==reveal_at:
			if not game.trails.toggle(game) or game.trails.SITES[game.trails.current].key!=mark_view:
				problem(label+" missed viewpoint "+mark_view)
		game._process(STEP)
		var step:float=p.distance_to(hero.here())
		if step>.0001:time_on_feet+=STEP
		distance+=step
		if problems.size()==errors and (hero.floor_at(hero.here())<0. or step>.109):
			problem(label+" step "+str(i)+" "+str(hero.here()))
		var f:int=hero.sprite.figure.frame
		faces[f]=true
		stamps[f]=true
		if not quick:
			await RenderingServer.frame_post_draw
			var stamp:=roundi(t*4.)
			var still:=i==roundi((frames-1)*stamp/4.)
			if write_frames or still:
				var picture:=root.get_texture().get_image()
				if write_frames:mark("frame_%05d"%indices,picture)
				if still:
					var title:=label+str(stamp)
					mark(title,picture)
					picture.resize(480,270,Image.INTERPOLATE_LANCZOS)
					picture.save_png(root_dir.path_join(title+"-small.png"))
		indices+=1
	if hero.here().distance_to(points.back())>.029:
		problem(label+" arrived "+str(hero.here())+" target "+str(points.back()))
	if mark_view not in ["","overhead"] and game.trails.amount<.999:
		problem(label+" incomplete view")
	takes[label]={"first":start_index,"count":frames,"distance":snappedf(distance-from_here,.01),
			"frames":stamps.size(),"view":reveal_at,"end":str(hero.here())}
	print("TAKE ",label," ",takes[label])

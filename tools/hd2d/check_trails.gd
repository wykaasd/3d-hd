extends SceneTree
## Runs against the actual main scene in either mode. No routine player slot
## is loaded. A separate round-trip save is used only inside RESULTS.
const Guide=preload("res://trails/guide.gd")
const Paths=preload("res://trails/paths.gd")
const Figure=preload("res://people/figure.gd")
var game
var hero
var book
var count:=0
var errors:=0
var metres:=0.
var ticks:=0
var trips:=0
var clicks:=0
var largest_step:=0.
var pixel_shift:=0.
var output:=OS.get_environment("RESULTS")

func _initialize() -> void:
	run.call_deferred()

func check(ok:bool,label:String) -> void:
	count+=1
	if not ok:
		errors+=1
		if errors<60:printerr("FAIL ",label)

func point(p:Array) -> Vector2:
	return Vector2(p[0],p[1])

func press_key(code:int) -> void:
	var e:=InputEventKey.new()
	e.keycode=code
	e.pressed=true
	game._input(e)

func click(p:Vector2) -> void:
	var e:=InputEventMouseButton.new()
	e.button_index=MOUSE_BUTTON_LEFT
	e.pressed=true
	e.position=p
	game._input(e)
	e.pressed=false
	game._input(e)

func arrive(p:Vector2,angle:=0.) -> void:
	game.overview=false
	book.cancel(true)
	game.hero.route.clear()
	game.orbit=angle
	hero.warp(p)
	game.update_view(0.,true)
	game.update_people(0.)

func walk_step(input:Vector2,dt:float,yaw:float) -> void:
	var before:Vector3=hero.position
	hero.move(dt,input,true,yaw)
	var step:float=absf(hero.position.y-before.y)
	largest_step=maxf(largest_step,step)
	ticks+=1
	metres+=before.distance_to(hero.position)
	if step>.30:check(false,"vertical jump %s → %s"%[before,hero.position])
	if hero.floor_at(hero.here())<0:check(false,"off route %s"%hero.here())

func walk(path:Array,tag:String) -> void:
	var start:Vector2=point(path[0])
	hero.route.clear()
	hero.warp(start)
	for i in range(1,path.size()):
		var goal:=point(path[i])
		var prev:=point(path[i-1])
		if path[i].size()>3:
			check(not hero.clear_line(prev,goal),tag+" blocked "+str(goal))
			continue
		check(hero.clear_line(prev,goal),tag+" clearance "+str(goal))
		check(hero.floor_at(goal)>=0.,tag+" floor "+str(goal))
		if path[i].size()==3:
			var expected:float=path[i][2]
			# At the stone flight the JSON height is the ground under the
			# landing. The top of the first physical tread is the walking level.
			if goal.y< -70.:
				for flight in game.ridge.terrain.stairs:
					if goal.is_equal_approx(flight.start):
						expected=flight.tops[0]
						check(expected>path[i][2] and expected-path[i][2]<.21,"first tread")
			check(absf(hero.floor_at(goal)-expected)<.045,tag+" grade "+str(goal)+" actual "+str(hero.floor_at(goal)))
		var limit:=ceili(prev.distance_to(goal)/.08)+8
		var yaw:=.41*(i%7)-.5
		for step in limit:
			var d:Vector2=goal-hero.here()
			if d.length()<.001:break
			walk_step(d.rotated(yaw),minf(.016,d.length()/hero.RUN_SPEED),yaw)
		check(goal.distance_to(hero.here())<.005,tag+" stick "+str(goal)+" ended "+str(hero.here()))
		if goal.distance_to(hero.here())>=.005:break

func follow(goal:Vector2,label:String) -> void:
	trips+=1
	var start:Vector2=hero.here()
	var last:=start
	for waypoint in hero.route:
		check(hero.clear_line(last,waypoint),label+" nav line "+str(last)+" → "+str(waypoint))
		last=waypoint
	for i in 10000:
		if hero.route.is_empty():break
		walk_step(Vector2.ZERO,.016,0.)
	check(hero.here().distance_to(goal)<.07,"%s from %s expected %s ended %s"%[label,start,goal,hero.here()])

func inputs() -> void:
	for lane in [Guide.fields,Guide.docks]:
		for path in lane:
			walk(path,"forward")
			if path.back().size()==3:
				var back=path.duplicate()
				back.reverse()
				walk(back,"reverse")
	for path in [[[0.,3.],[0.,.7],[1.6,.7]],[[1.6,.7],[0.,.7],[0.,3.]],[[182,79.78],[182,70.]]]:
		walk(path,"landing")
	for line in game.ridge.data.routes:
		if line.kind!="dirt" or line.points[0][0]!=211:continue
		walk(line.points,"cliff")
		var back=line.points.duplicate()
		back.reverse()
		walk(back,"cliff reverse")
	for p in [Vector2(210,-168),Vector2(3.1,.7),Vector2(1.6,1.65),Vector2(57.5,8.4),
			Vector2(33.,-3.4),Vector2(182,81.62),Vector2(176,75.97),Vector2(175,81.7),
			Vector2(24.93,-2.5),Vector2(67.52,9.5),Vector2(191.,75.8)]:
		check(hero.floor_at(p)<0.,"guarded edge, water or broken span "+str(p))
	check(not hero.clear_line(Vector2(1.6,.7),Vector2(6.81,3.)),"no story bypass")
	var nodes:Array=[Vector2(-3.48,2.66),Vector2(178,6),Vector2(136,.77)]
	for site in book.SITES:nodes.append(site.point)
	for start in nodes:
		for goal in nodes:
			if start==goal:continue
			hero.warp(start)
			hero.navigate(goal)
			follow(goal,"A*")
	print("ROUTES keyboard + ",trips," A* trips, ",ticks," motion steps, metres=",snappedf(metres,.1)," maxRise=",snappedf(largest_step,.001))

func picking() -> void:
	for site in book.SITES:
		for angle in [0.,.63,-1.67,2.91]:
			arrive(site.point,angle)
			var pixel:Vector2=game.camera.unproject_position(hero.position-Vector3.UP*.02)
			var pos=game.pick_ground(pixel)
			if pos==null:
				check(false,"missing hit "+site.title)
				continue
			pixel_shift=maxf(pixel_shift,pos.distance_to(site.point))
			check(pos.distance_to(site.point)<.12,"mouse hit %s at %.2f got %s"%[site.title,angle,pos])
			clicks+=1
	for lane in [[25.8,3.,25.8,-2.,0.],[32.5,-6.,35.65,-6.1,-.23],
			[49.65,8.7,52.4,8.7,-.85],[56.3,11.78,59.7,11.75,-.45],
			[172.,72.,172.,76.,2.91],[192.,78.6,186.,78.6,.84],[201.,-163.,203.,-159.,-2.31]]:
		var start:=Vector2(lane[0],lane[1])
		var goal:=Vector2(lane[2],lane[3])
		arrive(start,lane[4])
		var pixel=game.camera.unproject_position(Vector3(goal.x,hero.floor_at(goal),goal.y))
		check(Rect2(Vector2.ZERO,root.get_visible_rect().size).has_point(pixel),"on-screen "+str(goal))
		click(pixel)
		follow(goal,"mouse walk")
		clicks+=1
	print("PICK ",clicks," recovered positions, max error (m)=",snappedf(pixel_shift,.0001))

func atlas() -> void:
	var origins:=[Vector2(-3.48,2.66),Vector2(25.8,3.),Vector2(46.45,3.),Vector2(182,58),Vector2(195,-160)]
	for i in 5:
		arrive(origins[i])
		for label in [false,true]:
			press_key(KEY_M)
			var ui=game.ui
			check(ui.mode=="atlas" and ui.level==4 and ui.local_index()==Guide.district(i),"atlas district "+str(i))
			var p:=Guide.project(ui,book.SITES[i].point,false)
			var rect:=Guide.tag(ui,i,p)
			check(ui.board.encloses(rect) and ui.board.grow(-11.).has_point(p),"visible pin "+str(i))
			click(rect.get_center() if label else p)
			check(ui.mode=="trails" and book.selected==i,"open correct page "+str(i))
			press_key(KEY_ESCAPE)
	check(book.count(game)==0,"viewing the atlas never stamps the album")

func album() -> void:
	var original=game.profile.stage
	arrive(Vector2(25.8,3.))
	check(book.count(game)==0,"no discoveries from passing through")
	press_key(KEY_TAB)
	check(game.ui.mode=="trails","open album")
	press_key(KEY_DOWN)
	check(book.selected==2,"down from wind")
	press_key(KEY_UP)
	press_key(KEY_ESCAPE)
	check(game.ui.mode=="","close album")
	for i in 5:
		var site:Dictionary=book.SITES[i]
		press_key(KEY_TAB)
		if i%2:
			click(Guide.row(i).get_center())
			click(Guide.GO.get_center())
		else:
			press_key(KEY_1+i)
			press_key(KEY_ENTER)
		check(game.ui.mode=="" and book.wander_to==i,"guide selects "+site.title)
		follow(site.point,"guide "+site.title)
		game.update_view(0.,true)
		check(game.nearby()=="观景 · "+site.title,"prompt "+site.title)
		check(book.count(game)==i,"no automatic stamp "+site.title)
		var base:Vector3=game.camera.position
		game.world_time.preview=game.world_time.START
		press_key(KEY_E)
		check(book.viewing and book.count(game)==i,"preview has no stamp")
		press_key(KEY_E)
		game.world_time.preview=-1.
		press_key(KEY_E)
		for step in 16:game.update_view(.085)
		check(book.viewing and book.amount>.99 and book.count(game)==i+1,"stamp "+site.title)
		check(game.camera.position.distance_to(base)>.5,"viewing shot "+site.title)
		check(game.camera.is_position_in_frustum(hero.position+Vector3.UP*.79),"framed "+site.title)
		press_key(KEY_E)
		for step in 9:game.update_view(.09)
		check(not book.viewing and book.amount==0 and game.camera.position.distance_to(base)<.16,"exit shot "+site.title)
		press_key(KEY_E)
		press_key(KEY_ESCAPE)
		check(not book.viewing and game.ui.mode=="" and book.count(game)==i+1,"escape and unique stamp")
		game.update_view(0.,true)
		press_key(KEY_M)
		click(Guide.ATLAS.get_center())
		check(game.ui.mode=="trails","atlas link")
		press_key(KEY_TAB)
	check(game.profile.stage==original,"quest not advanced by sightseeing")
	print("ALBUM bookmarks=",book.count(game)," input, camera and return")
	if output.is_empty():return
	var file:=output.path_join("sightseeing-save.json")
	game.save_path=file
	game.farewell_preview=false
	check(game.save_game(),"save test")
	game.profile.seen.clear()
	hero.warp(Vector2(-3.48,2.66))
	game.restore(file)
	game.resume_at_save()
	check(book.count(game)==5 and hero.here().distance_to(book.SITES[4].point)<.05,"restore all five")
	game.trail_demo=true
	var prior:=FileAccess.get_file_as_string(file)
	arrive(Vector2(182,79.78))
	game.save_game()
	check(FileAccess.get_file_as_string(file)==prior,"quick tour cannot overwrite a save")

func run() -> void:
	game=load("res://main.tscn").instantiate()
	game.farewell_preview=true
	root.add_child(game)
	while game.preparing:await process_frame
	game.set_process(false)
	game.music.stop()
	game.muted=true
	await process_frame
	book=game.trails
	hero=game.hero
	check(hero.navigation_cached,"cached grid")
	check(hero.sprite.figure is Sprite3D and hero.sprite.figure.hframes==8 and hero.sprite.figure.vframes==8 and hero.sprite.figure.texture.get_size()==Vector2(512,512),"8-way player")
	for person in game.actors:
		if not person.sprite is Figure:continue
		check(person.sprite.figure is Sprite3D and person.sprite.find_children("*","Skeleton3D",true,false).is_empty(),"flat "+person.name)
	if DisplayServer.get_name()!="headless":
		check(game.scenery.thinned>600 and game.scenery.shifted==4,"crop and tree placement")
		check(game.scenery.rotor.global_position.distance_to(Vector3(34.55,3.47,-8.53))<.01,"imported pivot")
	inputs()
	picking()
	atlas()
	album()
	print("TRAILS checks=",count," failures=",errors)
	game.queue_free()
	await process_frame
	await process_frame
	quit(1 if errors else 0)

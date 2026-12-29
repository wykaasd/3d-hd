extends SceneTree
## godot --headless --path . --script res://tools/check_routines.gd
## The HD-2D scene runs the production tick, map masks, navigation and dialogue.
## No frame waits during simulated time. Saves are disabled after an in-memory load.
const SCENES = ["res://diorama/game.tscn"]
const BASE = Vector2(568,399)
const COUNT = 24
const DT = .1
const TICKS = 1200
var g
var daily
var streets
var mask
var failures = 0
var checks = 0
var samples = 0
var chats = 0
var stops = 0
var scenes = 0
var yields = 0
var unsafe_sides = {}
var scene = ""
var prefix = "user://routines_%d_%d_" % [OS.get_process_id(),Time.get_ticks_usec()]

func _initialize():
	run.call_deferred()

func check(ok,what):
	checks += 1
	if not ok:
		failures += 1
		if failures<=24:printerr("ROUTINE FAIL ",scene," ",what)
	return ok

func boot():
	unsafe_sides.clear()
	var packed = load(scene)
	if not check(packed!=null,"scene missing"):return false
	g = packed.instantiate()
	g.set_meta("testing",true)
	g.set_meta("prefix",prefix+str(scenes)+"_")
	root.add_child(g)
	g.set_process(false)
	g.set_process_input(false)
	if not check(g.test_mode and g.file_path(0).begins_with(prefix),"save isolation"):return false
	g.snapshots[0]={"version":1,"land":2,"x":568,"y":399,"step":16,"reply":0,"hits":3,"heard":31,"herbs":7,"best":5}
	g.start(0,false)
	g.slot=-1
	daily = g.daily
	streets = g.streets
	mask = g.paths[2]
	if not check(g.mode=="walk" and g.land==2 and daily.ready,"initial load"):return false
	for group in [streets.rows,daily.STOPS,daily.spots,daily.actions,daily.faces,daily.halted,daily.phases,daily.walks]:
		if not check(group.size()==COUNT,"expected 24 residents"):return false
	for i in COUNT:
		var id = "local"+str(i)
		if not check(streets.rows[i][0]==25+i and streets.object(i)[2]==id and daily.spots[i].size()==4,"registry "+id):return false
		check(streets.rows[i][2]==daily.starts[i] and daily.actions[i]==daily.STOPS[i][6],"day reset "+id)
		for k in 4:
			var p = daily.spots[i][k]
			check(mask.free_at(p),"blocked stop "+str([i,k,p]))
			var next = daily.spots[i][[1,2,0,0][k]]
			check(not mask.route(p,next).is_empty(),"disconnected stops "+str([i,k,p,next]))
	return true

func positions():
	var result = []
	for row in streets.rows:result.append(row[2])
	return result

func change_hour(night):
	var before = positions()
	g.keyboard(KEY_T)
	check(g.mode=="walk" and g.voyage.state.night==night,"T changes hour")
	check(before==positions(),"T must not teleport residents")

func near_visitor(i,point):
	# This is the same offset that both renderers request when a visitor
	# stands beside a resident. Repeated visits can be at different stops.
	for delta in [Vector2(.2,0),Vector2(-18,2),Vector2(0,36)]:
		var hero = point+delta
		if not mask.free_at(hero) or not mask.line(point,hero):continue
		var drawn = streets.stand(i,hero)
		check(drawn.distance_to(hero)>=15.99,"sidestep overlaps hero "+str([i,point,hero,drawn]))
		yields += 1
		if not mask.line(point,drawn) and not unsafe_sides.has(i):
			unsafe_sides[i]=true
			check(false,"sidestep clips wall "+str([i,point,drawn]))
		check(streets.object(i)[0]==point,"sidestep changed navigation")

func observe(night):
	var required = 9 if night else 7
	var label = "night" if night else "day"
	var last = positions()
	var distance = PackedFloat32Array()
	var seen = PackedInt32Array()
	var resting = PackedInt32Array()
	var poses = PackedInt32Array()
	distance.resize(COUNT)
	seen.resize(COUNT)
	resting.resize(COUNT)
	poses.resize(COUNT)
	var initial = samples
	var total_stops = stops
	for tick in TICKS:
		g.tick(DT)
		if not check(daily.dark==night and g.mode=="walk" and g.land==2,"clock and mode"):return false
		for i in COUNT:
			var p = streets.rows[i][2]
			var action = daily.actions[i]
			var face = daily.faces[i]
			var phase = daily.phases[i]
			var length = last[i].distance_to(p)
			samples += 1
			# Inspect every step, including the first update after T. The map's
			# line() traverses all crossed pixel cells, even clipped corners.
			if not mask.free_at(p) or not mask.line(last[i],p):
				return check(false,"wall "+str([label,i,tick,last[i],p]))
			if length>32.*DT*(.79 if night else 1.)+.002:
				return check(false,"teleport "+str([label,i,tick,last[i],p]))
			if action not in [0,1,2,4,5] or face<0 or face>3 or not (required & (1<<phase)):
				return check(false,"state "+str([label,i,tick,phase,action,face]))
			poses[i] |= 1<<action
			if length>.0001:
				var v = p-last[i]
				var heading = (2 if v.x>0 else 1) if absf(v.x)>absf(v.y) else (0 if v.y>0 else 3)
				if action!=1 or face!=heading:
					return check(false,"walk cycle "+str([label,i,tick,v,action,face]))
				if tick%15==0:near_visitor(i,p)
				distance[i] += length
				resting[i] = 0
			elif daily.walks[i].is_empty() and p.distance_to(daily.spots[i][phase])<.02:
				if daily.rests[i]>.85 and action!=daily.STOPS[i][7 if night else 6]:
					return check(false,"wrong working pose "+str([label,i,tick,action]))
				resting[i] += 1
				if resting[i]==5:
					stops += 1
					seen[i] |= 1<<phase
					near_visitor(i,p)
			else:resting[i] = 0
			last[i] = p
		if tick%100==0:
			var objects = g.objects()
			for i in COUNT:
				if not check(streets.object(i) in objects,"moving anchor "+str(i)):return false
	check(samples-initial==COUNT*TICKS and absf(g.night_blend-float(night))<.01,"full interval "+label)
	for i in COUNT:
		var work = daily.STOPS[i][7 if night else 6]
		var need = (1<<work)|3
		check((poses[i]&need)==need,"missing pose "+str([label,i,poses[i],need]))
		check(distance[i]>16.,"no walk "+str([label,i,distance[i]]))
		check(seen[i]==required,"missed dwell "+str([label,i,seen[i],required,distance[i],daily.spots[i]]))
	print("ROUTINE ",scene," ",label," seconds=",TICKS*DT," samples=",samples-initial," dwells=",stops-total_stops," shortest=",Array(distance).min())
	return true

func approach_start(target):
	for radius in [106.,79.,59.]:
		for k in 16:
			var p = target+Vector2.from_angle(k*PI/8.)*radius
			if mask.free_at(p) and mask.line(p,target):return p
	return BASE

func follow(i,night):
	# Choose an actual moving citizen and begin outside speaking range.
	g.relocate(2,BASE)
	for k in 370:
		g.tick(.1)
		if daily.actions[i]==1 and not daily.walks[i].is_empty():break
	if not check(daily.actions[i]==1,"no moving target "+str(i)):return false
	var item = streets.object(i)
	var target = item[0]
	g.relocate(2,approach_start(target))
	g.pursue(item)
	if not check(g.pending==item[2] and g.following and not g.road.is_empty(),"pursuit "+str([i,g.pos,item])):return false
	for k in 450:
		g.tick(.0625)
		if streets.rows[i][2]!=target or daily.actions[i]!=0:
			return check(false,"target moved while selected "+str([i,target,streets.rows[i][2],g.pending]))
		if not mask.free_at(g.pos):return check(false,"player crossed a wall "+str(i))
		if g.mode=="talk" or not g.road:break
	if not check(g.mode=="talk" and streets.current==i and g.pos.distance_to(target)<=g.reach(item),"wrong speaker "+str([i,g.pos,target,g.mode])):return false
	var script = streets.NIGHT[i] if night else streets.DAY[i]
	if not check(g.lines.size()==script.size(),"dialogue length "+str(i)):return false
	for j in script.size():
		var row = script[j]
		var who = "阿禾" if row.begins_with("~") else streets.rows[i][1]
		if not check(g.lines[j]==[who,row.trim_prefix("~")],"dialogue "+str([i,night,j])):return false
	var before = positions()
	for k in 7:g.tick(.1)
	check(before==positions(),"conversation pause")
	for k in 18:
		if g.mode!="talk":break
		g.keyboard(KEY_E)
	if not check(g.mode=="walk" and streets.current==-1 and g.pending=="","finish talk "+str(i)):return false
	chats += 1
	return true

func interruptions():
	g.relocate(2,BASE)
	daily.reset()
	for k in 13:g.tick(.1)
	var i = 0
	var item = streets.object(i)
	var pt = item[0]
	if not check(daily.actions[i]==1,"interrupt moving target"):return
	g.pursue(item)
	g.tick(.1)
	check(g.pending==item[2] and g.road and daily.actions[i]==0,"selected resident waits")
	change_hour(true)
	for k in 6:g.tick(.1)
	check(g.pending==item[2] and daily.dark and streets.object(i)[0]==pt,"selected recipient retained at nightfall")
	g.tick(.05,Vector2.RIGHT)
	check(not g.following and not g.road and g.pending=="","manual direction cancels tracking")
	for k in 25:g.tick(.1)
	check(streets.object(i)[0].distance_to(pt)>3.,"released resident resumed")
	var before = positions()
	var paths = daily.walks.duplicate(true)
	g.keyboard(KEY_M)
	check(g.mode=="atlas","map opened")
	for k in 25:g.tick(.1)
	check(positions()==before and daily.walks==paths,"map pauses schedules")
	g.keyboard(KEY_M)
	g.relocate(1,Vector2(611,370))
	for k in 16:g.tick(.1)
	check(positions()==before and daily.walks==paths,"outside town freezes schedules")
	g.relocate(2,BASE)
	change_hour(false)
	daily.reset()
	for k in 13:g.tick(.1)
	pt=streets.rows[i][2]
	var approach = g.approach(streets.object(i))
	g.relocate(2,approach)
	for k in 25:g.tick(.1)
	check(daily.actions[i]==0 and streets.rows[i][2]==pt,"pause for a nearby player")
	g.relocate(2,BASE)
	for k in 10:g.tick(.1)
	check(streets.rows[i][2]!=pt,"resume when the player walks away")

func crossing():
	# A resident who retreats in the direction of travel can meet the
	# player a second time. Sample the complete crossing from both ends.
	for i in COUNT:
		var home=streets.rows[i][2]
		for spot in daily.spots[i]:
			streets.rows[i][2]=spot
			for j in 8:
				var axis=Vector2.from_angle(j*PI/4.)
				streets.passing.clear()
				for t in range(-44,45,2):
					var hero=spot+axis*t
					if not mask.line(spot,hero):continue
					var drawn=streets.stand(i,hero)
					if not check(mask.line(spot,drawn) and drawn.distance_to(hero)>=15.99,"crossing "+str([i,spot,hero,drawn])):
						break
		streets.rows[i][2]=home
	streets.passing.clear()

func survey():
	crossing()
	if not observe(false):return
	change_hour(true)
	if not observe(true):return
	daily.reset()
	for i in COUNT:
		check(streets.rows[i][2]==daily.spots[i][3] and daily.actions[i]==daily.STOPS[i][7],"night reset "+str(i))
	# The delivery chains replace personal lines. Test those lines in the
	# post-delivery state so both times of day are exercised for every speaker.
	for i in 3:g.voyage.state.marks["town_delivery_"+str(i)]=4
	for night in [true,false]:
		if not night:change_hour(false)
		for i in COUNT:
			if not follow(i,night):return
	interruptions()
	scenes += 1

func run():
	var started = Time.get_ticks_msec()
	for file in SCENES:
		scene = file
		if boot():survey()
		if is_instance_valid(g):
			check(not FileAccess.file_exists(g.file_path(0)),"in-memory test wrote a save")
			g.queue_free()
			await process_frame
	check(scenes==SCENES.size() and scenes>0 and samples==2*scenes*TICKS*COUNT and chats==2*scenes*COUNT and yields>=stops,"incomplete coverage")
	print("ROUTINES scenes=",scenes," samples=",samples," dwells=",stops," sidesteps=",yields," chats=",chats," checks=",checks," ms=",Time.get_ticks_msec()-started," failures=",failures)
	quit(1 if failures else 0)

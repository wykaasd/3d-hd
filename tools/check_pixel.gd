extends SceneTree

# Godot 4.8: godot --headless --path . --script res://tools/check_pixel.gd
# With a display, set PIXEL_SHOTS to an existing directory and omit --headless.
# PIXEL_WALK_HZ can vary the navigation frame rate, e.g. 30, 60 or 144.
# PIXEL_ALL_ROUTES=1 checks routes between all landmarks with variable steps.
# All walking, dialogue, choices and minigames run through normal game controls.
# The second branch reuses a saved checkpoint in another private test slot.
const SCENE="res://diorama/game.tscn"
const DT=.05
var game
var prefix="user://pixel_qa_%d_%d_"%[OS.get_process_id(),Time.get_ticks_usec()]
var output=OS.get_environment("PIXEL_SHOTS")
var walk_dt=DT
var files=[]
var checks=0
var failures=0
var shots=0
var steps=0

func _initialize():
	run.call_deferred()

func verify(ok,label):
	checks+=1
	if not ok:
		failures+=1
		var state=""
		if is_instance_valid(game):
			state=" [%s / %s / step %d, land %d, pos %s]"%[game.mode,game.after,game.step,game.land,game.pos]
		printerr("FAIL ",label,state)
	return ok

func path(slot):
	return prefix+str(slot+1)+".json"

func saved(slot):
	var file=path(slot)
	if not FileAccess.file_exists(file):return {}
	var data=JSON.parse_string(FileAccess.get_file_as_string(file))
	return data if data is Dictionary else {}

func dispose():
	if not is_instance_valid(game):return
	game.queue_free()
	await process_frame
	game=null

func launch():
	await dispose()
	var scene=load(OS.get_environment("QINGXI_SCENE") if OS.has_environment("QINGXI_SCENE") else SCENE)
	if not verify(scene!=null,"pixel scene loads"):return false
	game=scene.instantiate()
	game.set_meta("testing",true)
	game.set_meta("prefix",prefix)
	root.add_child(game)
	game.set_process(false)
	game.set_process_input(false)
	if not verify(game.test_mode and game.slot_prefix==prefix and game.mode=="title","private title"):return false
	for n in 3:
		if not verify(game.file_path(n)==path(n),"private slot "+str(n)):return false
	return true

func key(code):
	game.keyboard(code)

func ticks(n):
	for i in n:game.tick(DT)

func shot(name):
	if output.is_empty():return
	game.queue_redraw()
	await RenderingServer.frame_post_draw
	var frame=root.get_texture().get_image()
	if not verify(frame!=null and not frame.is_empty(),"render "+name):return
	if verify(frame.save_png(output.path_join(name+".png"))==OK,"PNG "+name):shots+=1

func read_all():
	for i in 32:
		if game.mode!="talk":return true
		key(KEY_E)
	return verify(false,"dialogue would not end")

func resume(slot,step):
	if not await launch():return false
	if not verify(game.latest>=0 and game.index==1,"title offers continue"):return false
	key(KEY_DOWN)
	key(KEY_E)
	if not verify(game.mode=="load","slot picker"):return false
	key(KEY_1+slot)
	ticks(15)
	return verify(game.step==step and game.slot==slot and not game.save_error,"reload step "+str(step))

func checkpoint(step):
	var d=saved(game.slot)
	return verify(game.step==step and d.get("step")==step and game.valid(d) and not game.save_error,"checkpoint "+str(step))

# Validate the player's foot position on every frame, including corners where
# the pathfinder and movement checks can sample slightly different pixels.
func hike(label,expected="",capture=""):
	var original_step=game.step
	for leg in 7:
		if game.mode!="walk" or game.step!=original_step:break
		var origin=game.land
		if not game.road:key(KEY_TAB)
		for i in ceili(45./walk_dt):
			if game.mode!="walk" or not game.road:break
			var next=game.road[0]
			game.tick(walk_dt)
			steps+=1
			if not game.paths[game.land].free_at(game.pos):
				return verify(false,label+": collision")
			if not game.road and game.mode=="walk" and game.step==original_step and game.land==origin:
				print("Last waypoint ",next,", previous route from ",game.pos,", goal ",game.goal())
			if capture!="" and i==roundi(.7/walk_dt) and origin==game.land:await shot(capture+"-"+str(origin))
		if not verify(game.road.is_empty() and not game.save_error,label+": end of leg"):return false
		if game.mode=="walk" and game.step==original_step and game.land==origin:
			return verify(false,label+": failed to reach "+str(game.goal())+" "+str(game.notice))
		if game.land!=origin:
			ticks(10)
			if capture!="":await shot(capture+"-arrival-"+str(game.land))
	if expected=="":return verify(game.mode!="walk" or game.step!=original_step,label)
	return verify(game.mode=="talk" and game.after==expected,label)

func wake_up():
	if not await launch():return false
	ticks(45)
	check_title_paths()
	if OS.get_environment("PIXEL_ALL_ROUTES")=="1":check_all_routes()
	await shot("00-title")
	key(KEY_E)
	if not verify(game.mode=="new","empty game opens new slot list"):return false
	await shot("00-slots")
	key(KEY_1)
	ticks(17)
	if not verify(game.mode=="talk" and game.after=="breakfast" and game.land==0,"wake indoors"):return false
	if not checkpoint(0):return false
	await shot("01-wake")
	key(KEY_H)
	key(KEY_A)
	ticks(160)
	verify(game.page==0 and game.clean,"clean mode freezes auto dialogue")
	key(KEY_H)
	ticks(2)
	verify(game.page==1 and game.automatic,"automatic page")
	key(KEY_A)
	if not read_all() or not checkpoint(1):return false
	ticks(6)
	await shot("02-home")
	key(KEY_M)
	verify(game.mode=="atlas","atlas")
	await shot("02-atlas")
	key(KEY_M)
	key(KEY_U)
	verify(game.listening<0,"jade not owned yet")
	key(KEY_TAB)
	ticks(2)
	if not verify(not game.road.is_empty(),"walk to the bowl"):return false
	key(KEY_TAB)
	verify(game.road.is_empty() and not game.following,"Tab cancels walking")
	if not await hike("eat","out"):return false
	read_all()
	if not checkpoint(2):return false
	if not await hike("leave home"):return false
	if not verify(game.mode=="walk" and game.land==1,"arrive village") or not checkpoint(3):return false
	ticks(12)
	await shot("03-village")
	if not await hike("pick up basket","pack"):return false
	await shot("03-basket")
	read_all()
	if not checkpoint(4):return false
	verify(game.avatar()==1,"basket costume")
	if not await hike("cross the creek","cross","04-path"):return false
	key(KEY_E)
	ticks(17)
	await shot("04-bridge")
	read_all()
	return checkpoint(5)

func check_title_paths():
	if not verify(game.paths.size()==game.C.LANDS.size(),"all maps loaded"):return
	for zone in game.paths.size():
		var map=game.paths[zone]
		var entrance=game.C.ENTRIES[zone]
		verify(map.bounds==game.maps[zone].get_size(),"image/mask size "+str(zone))
		verify(map.free_at(entrance),"walkable entrance "+str(zone))
		for gate in game.C.EXITS[zone]:
			verify(not map.route(entrance,gate[0]).is_empty(),"exit "+gate[1])
			verify(game.paths[gate[2]].free_at(gate[3]),"return point "+gate[1])
		for npc in game.C.CAST[zone]:
			var way=map.route(entrance,npc[2])
			verify(not way.is_empty() and way[-1].distance_to(npc[2])<=31.,"can speak to "+npc[1])

# Exercise both directions of optional routes. Use several different frame
# lengths within each walk, because rounding changes near a terrain boundary.
func check_all_routes():
	var count=0
	var points=[]
	for zone in game.paths.size():points.append([])
	for i in game.C.AT.size()-1:
		if i!=5:points[game.C.REALMS[i]].append(game.C.AT[i])
	for i in game.C.ECHO_POS.size():
		points[game.C.ECHO_LANDS[i]].append(game.C.ECHO_POS[i])
	points[3].append_array(game.C.FLOWERS)
	points[3].append(Vector2(1090,468))
	for zone in game.paths.size():
		points[zone].append(game.C.ENTRIES[zone])
		for gate in game.C.EXITS[zone]:
			points[zone].append(gate[0])
			points[gate[2]].append(gate[3])
		for npc in game.C.CAST[zone]:points[zone].append(npc[2])
	for zone in game.paths.size():
		var map=game.paths[zone]
		var unique=[]
		for p in points[zone]:
			var place=map.safe(p)
			if verify(place!=null,"landmark "+str(p)) and place not in unique:unique.append(place)
		for start in unique:
			for end in unique:
				if start==end:continue
				var way=map.route(start,end)
				var p=start
				var n=0
				for waypoint in way:
					while p!=waypoint and n<3000:
						var next=p.move_toward(waypoint,164./[60.,144.,20.,30.,15.][n%5])
						if not map.line(p,next):
							n=3000
							break
						p=next
						n+=1
				verify(p==end,"map %d %s to %s stopped at %s"%[zone,start,end,p])
				count+=1
	print("PIXEL cross routes=",count)

func mountain():
	for i in 3:
		if not await hike("gather "+str(i),"picked","05-hike"+str(i)):return false
		ticks(11)
		verify(game.land==3 and (game.herbs&(1<<game.number))==0,"new orchid")
		await shot("06-orchid"+str(i))
		if i==2:
			key(KEY_E)
			ticks(23)
			await shot("06-star")
		read_all()
		verify(game.number_of(game.herbs)==i+1,"gathered count")
		if i==0:
			var mask=game.herbs
			var point=game.pos
			if not await resume(0,5):return false
			if not verify(game.herbs==mask and game.pos.distance_to(point)<.05 and game.land==3,"flower persists"):return false
			key(KEY_K)
			verify(game.mode=="book","journal")
			await shot("06-journal")
			key(KEY_K)
	if not checkpoint(6):return false
	if not await hike("discover jade","knock","07-trail"):return false
	ticks(12)
	await shot("07-jade")
	read_all()
	if not checkpoint(7):return false
	ticks(38)
	if not verify(game.mode=="knock" and game.knocks.is_empty() and game.cue==3,"demo does not enter notes"):return false
	await shot("08-knock")
	for code in [KEY_2,KEY_1,KEY_1]:key(code)
	if not verify(game.failed and not game.knocks,"wrong rhythm can retry"):return false
	await shot("08-retry")
	key(KEY_R)
	verify(game.cue==0 and not game.failed,"replay hint")
	key(KEY_ESCAPE)
	if not verify(game.mode=="walk" and game.step==7,"puzzle exit"):return false
	key(KEY_E)
	for code in [KEY_1,KEY_1,KEY_2]:key(code)
	if not verify(game.mode=="talk" and game.after=="open","two short one long"):return false
	ticks(17)
	await shot("09-open")
	read_all()
	if not checkpoint(8) or not verify(game.mode=="choose" and game.after=="ride","ride or walk"):return false
	key(KEY_2)
	if not verify(game.mode=="walk" and game.land==3,"defer ride"):return false
	key(KEY_E)
	if not verify(game.land==1 and game.mode=="walk","take cart"):return false
	ticks(12)
	if not await hike("deliver herbs","dry"):return false
	read_all()
	if not verify(game.mode=="choose" and game.after=="dry","three-day choice"):return false
	key(KEY_2)
	if not verify(game.mode=="walk" and game.step==8,"decline drying"):return false
	key(KEY_E)
	read_all()
	key(KEY_1)
	for i in 3:
		if not verify(game.mode=="drying" and game.index==i,"drying day "+str(i+1)):return false
		ticks(37)
		await shot("10-day"+str(i+1))
		verify(saved(0).get("step")==8,"day is not committed early")
		key(KEY_E)
	if not checkpoint(9) or not verify(game.mode=="chapter","chapter one finished"):return false
	ticks(18)
	await shot("11-chapter")
	key(KEY_E)
	read_all()
	return verify(game.mode=="walk" and game.chapter()==1,"chapter two starts")


func town():
	if not await hike("read the notice","news","12-approach"):return false
	ticks(9)
	await shot("12-pavilion")
	read_all()
	if not checkpoint(10):return false
	if not await hike("register","lost","13-town"):return false
	ticks(11)
	await shot("13-registration")
	read_all()
	if not checkpoint(11) or not verify(game.listening==5,"quest bell has priority"):return false
	ticks(10)
	await shot("14-bell")
	key(KEY_U)
	verify(game.listening<0,"mute bell guide")
	key(KEY_U)
	verify(game.listening==5,"reopen bell guide")
	if not await hike("retrieve tag","found"):return false
	ticks(12)
	await shot("14-token")
	read_all()
	if not checkpoint(12):return false
	if not await hike("return tag","returned"):return false
	await shot("14-return")
	read_all()
	if not checkpoint(13):return false
	# Keep the pre-test file as a second save. The first slot stays untouched
	# when exercising the alternate response and the accessible timing path.
	var copy=DirAccess.copy_absolute(ProjectSettings.globalize_path(path(0)),ProjectSettings.globalize_path(path(1)))
	return verify(copy==OK,"copy private checkpoint")

func trial(fast):
	if not await hike("measure spirit","trial"):return false
	read_all()
	if not verify(game.mode=="trial" and game.rhythm=="aim","three breaths begin"):return false
	if fast:key(KEY_ESCAPE)
	var seen=[]
	for i in 600:
		if game.mode!="trial":break
		game.tick(DT)
		if game.mode!="trial":break
		if game.rhythm=="aim" and game.timer>=.12 and game.aligned():
			if not fast and game.round_id==0:await shot("15-measure")
			key(KEY_E)
		if game.rhythm in ["drain","verdict"] and game.rhythm not in seen and game.timer>.78:
			seen.append(game.rhythm)
			if not fast:await shot("15-"+game.rhythm)
	if not verify(game.mode=="talk" and game.after=="answer" and game.hits==(0 if fast else 3),"same verdict at either score"):return false
	if not verify(seen==["drain","verdict"],"reversal and zero"):return false
	return checkpoint(14)

func ending(branch):
	if branch==1:
		if not await resume(1,13) or not await trial(true):return false
		if not await resume(1,14):return false
		verify(game.after=="answer" and game.hits==0,"resume pending choice")
	key(KEY_E)
	key(KEY_E)
	ticks(10)
	if not verify(game.avatar()==2,"red nose appears"):return false
	if branch==0:await shot("16-shame")
	read_all()
	if not verify(game.mode=="choose" and game.after=="answer","two responses"):return false
	key(KEY_ESCAPE)
	verify(game.mode=="choose","no forced answer")
	if branch==0:await shot("16-choices")
	key(KEY_1+branch)
	if not verify(game.mode=="talk" and game.reply==branch and game.after=="respond","personal response "+str(branch)):return false
	ticks(13)
	await shot("16-reply"+str(branch))
	for i in 5:key(KEY_E)
	ticks(11)
	if branch==0:await shot("16-handkerchief")
	read_all()
	if not checkpoint(15):return false
	if not await hike("wave to town","end"):return false
	if branch==0:
		ticks(21)
		await shot("17-hill")
		for i in 3:key(KEY_E)
		ticks(35)
		await shot("17-heaven")
		read_all()
	else:key(KEY_ESCAPE)
	if not checkpoint(16) or not verify(game.mode=="chapter","epilogue"):return false
	ticks(24)
	if branch==0:await shot("18-ending")
	key(KEY_E)
	if not verify(game.mode=="walk" and game.goal() and game.step==16,"next journey alongside free exploration"):return false
	key(KEY_K)
	if branch==0:await shot("18-journal")
	key(KEY_K)
	return verify(saved(branch).get("reply")==branch and saved(branch).get("hits")==game.hits,"record response")

func voices():
	if not await resume(0,16):return false
	if not verify(game.reply==0 and game.hits==3 and game.heard==0,"first slot preserved"):return false
	key(KEY_U)
	if not verify(game.echo() and game.destination()==1,"locate a memory"):return false
	ticks(7)
	await shot("19-resonance")
	key(KEY_U)
	if not verify(not game.echo(),"turn off jade"):return false
	for i in 5:
		key(KEY_K)
		key(KEY_U)
		if not verify(game.mode=="album","open album"):return false
		key(KEY_1+i)
		if not verify(game.index==i,"select echo"):return false
		if i==0:await shot("19-album")
		key(KEY_E)
		if not await hike("reach memory "+str(i),"heard"):return false
		ticks(10)
		if i in [0,3,4]:await shot("19-heard"+str(i))
		var n=game.C.MEMORIES[i].size()+(3 if i==4 else 0)
		verify(game.lines.size()==n and game.found==i,"original and extra lines")
		read_all()
		var expected=(1<<(i+1))-1
		if not verify(game.heard==expected and saved(0).get("heard")==expected,"echo collected"):return false
		if i==2:
			if not await resume(0,16):return false
			verify(game.heard==7 and game.land==1,"voice progress restored")
	for i in [4,3,2,1,0]:
		key(KEY_U)
		if not verify(game.mode=="album","full album opens"):return false
		key(KEY_1+i)
		if i==4:
			await shot("20-complete")
			var before=game.pos
			key(KEY_SPACE)
			if not verify(game.mode=="talk" and game.after=="replay" and game.lines.size()==game.C.MEMORIES[i].size()+3,"replay with bonus lines"):return false
			read_all()
			verify(game.mode=="album" and game.index==i and game.pos==before,"replay keeps location")
		key(KEY_E)
		ticks(11)
		if not verify(game.mode=="walk" and game.land==game.C.ECHO_LANDS[i] and game.pos.distance_to(game.C.ECHO_POS[i])<1.,"travel "+str(i)):return false
	return verify(game.nearby() and game.nearby()[2]=="skip","stone game revealed")

func river():
	key(KEY_E)
	if not verify(game.mode=="skip","stone game"):return false
	await shot("21-bridge")
	key(KEY_E)
	ticks(22)
	if not verify(game.rhythm=="result" and game.bounce_count==1 and game.best==1,"one bounce"):return false
	key(KEY_E)
	ticks(15)
	key(KEY_E)
	if not verify(game.rhythm=="flight" and game.quota==6,"centred throw"):return false
	ticks(25)
	await shot("21-flight")
	ticks(36)
	if not verify(game.rhythm=="result" and game.bounce_count==6 and game.best==6,"six ripples"):return false
	await shot("21-six")
	key(KEY_E)
	ticks(4)
	key(KEY_E)
	key(KEY_ESCAPE)
	if not verify(game.mode=="walk" and game.best==6,"cancel in flight"):return false
	if not await resume(0,16):return false
	if not verify(game.best==6 and game.heard==31 and game.reply==0,"records reloaded"):return false
	game.mouse(game.panel.corner(0).get_center(),true)
	if not verify(game.mode=="atlas","map button"):return false
	var area=game.panel.map_rect()
	game.mouse(area.position+game.C.EAST*area.size/game.paths[game.land].bounds,true)
	if not verify(game.mode=="walk" and game.road and game.following,"click a distant landmark"):return false
	var start=game.pos
	game.tick(DT,Vector2.LEFT,true)
	if not verify(not game.road and not game.following and start.x-game.pos.x>5.,"manual run interrupts navigation"):return false
	key(KEY_ESCAPE)
	if not verify(game.mode=="pause","pause from world"):return false
	await shot("22-pause")
	key(KEY_UP)
	key(KEY_E)
	if not verify(game.mode=="title","return to title"):return false
	var before=FileAccess.get_file_as_string(path(0))
	key(KEY_UP)
	key(KEY_E)
	key(KEY_1)
	if not verify(game.mode=="replace" and game.index==0,"default is not overwrite"):return false
	key(KEY_ESCAPE)
	verify(FileAccess.get_file_as_string(path(0))==before and not FileAccess.file_exists(path(2)),"old slots preserved")
	return true

func exercise():
	if not await wake_up():return false
	if not await mountain():return false
	if not await town():return false
	if not await trial(false):return false
	for branch in 2:
		if not await ending(branch):return false
	if not await voices():return false
	return await river()

func run():
	var hz=int(OS.get_environment("PIXEL_WALK_HZ"))
	if hz>0:walk_dt=1./clampi(hz,10,240)
	if DisplayServer.get_name()=="headless":output=""
	if not output.is_empty() and not DirAccess.dir_exists_absolute(output):
		printerr("PIXEL_SHOTS must point to an existing directory.")
		quit(2)
		return
	for i in 3:
		for file in [path(i),path(i)+".writing"]:
			if FileAccess.file_exists(file):
				printerr("Temporary test save name already in use.")
				quit(2)
				return
			files.append(file)
	if not await exercise() and not failures:verify(false,"exercise interrupted")
	await dispose()
	for file in files:
		if FileAccess.file_exists(file):
			verify(DirAccess.remove_absolute(ProjectSettings.globalize_path(file))==OK,"remove private save")
	print("PIXEL checks=",checks," failures=",failures," steps=",steps," shots=",shots)
	quit(1 if failures else 0)

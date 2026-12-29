extends SceneTree
## Godot --path <project> --script res://tools/check_city.gd
## Or pass this file's absolute path to the portable executable's --script.
## Test the real game, walking masks, progression, controls and save format.
const ROUTES=[[0,13,15,0],[3,16,14,3],[18,21,22,18]]
const PRIZES=["绣错的鱼","手抄戏单","带豁口的小碗"]
var prefix="user://city_test_%d_%d_"%[OS.get_process_id(),Time.get_ticks_usec()]
var scene=OS.get_environment("QINGXI_SCENE")
var output=OS.get_environment("RIVER_SHOTS")
var g
var st
var checks=0
var failures=0
var journeys=0
var shops=0
var stops=0
var day_seen=0
var night_seen=0
var saved=0
var original=[]
var shots=0
var map_visits=[0,0,0]

func _initialize():
	run.call_deferred()

func check(ok,what):
	checks+=1
	if not ok:
		failures+=1
		printerr("CITY FAIL ",what," ",[g.land,g.pos,g.mode,g.pending,g.notice] if is_instance_valid(g) else [])
	return ok

func snap(id):
	if output=="" or DisplayServer.get_name()=="headless":return
	g.fade=0.
	g.display=0.
	g.banner=0.
	for i in 3:
		g.queue_redraw()
		await RenderingServer.frame_post_draw
	var img=root.get_texture().get_image()
	if check(img and img.save_png(output.path_join("city_"+id+".png"))==OK,"capture "+id):shots+=1

func boot():
	if is_instance_valid(g):
		g.queue_free()
		await process_frame
	var packed=load(scene)
	if not check(packed!=null,"load scene"):return false
	g=packed.instantiate()
	g.set_meta("testing",true)
	g.set_meta("prefix",prefix)
	root.add_child(g)
	g.set_process(false)
	g.set_process_input(false)
	st=g.streets
	return check(g.test_mode and g.file_path(0)==prefix+"1.json" and g.read_path(0)==g.file_path(0),"isolated prefix")

func balance():
	var v=g.voyage.state
	return [v.cash,v.xp,v.tokens.duplicate()]

func stages():
	return [st.step(0),st.step(1),st.step(2)]

func reread(cold=false):
	var old=[g.pos,g.voyage.state.night,stages(),balance(),g.voyage.state.event]
	if not check(not g.save_error and FileAccess.file_exists(prefix+"1.json"),"disk save"):return false
	if cold:
		if not await boot():return false
	else:g.refresh_slots()
	if not check(g.latest==0 and g.valid(g.snapshots[0]) and g.snapshots[1]==null and g.snapshots[2]==null,"freshly read slot"):return false
	g.start(0,false)
	saved+=1
	return check(g.land==2 and g.pos.distance_to(old[0])<.05 and g.voyage.state.night==old[1] and stages()==old[2] and balance()==old[3] and g.voyage.state.event==old[4] and st.current==-1 and st.last==-1 and g.mode=="walk","reload")

func arrive(label):
	for i in 2400:
		if not g.road:
			for t in 5:g.tick(.08)
			return true
		g.tick([.05,.038,.071][i%3])
		if not g.paths[2].free_at(g.pos) or g.land!=2:return check(false,"blocked step "+label)
	return check(false,"timeout "+label)

func map_pick(n,method):
	if not check(g.mode=="walk" and not g.road,"idle before map"):return false
	if method==1:g.mouse(g.panel.corner(0).get_center(),true)
	else:g.keyboard(KEY_M)
	if not check(g.mode=="atlas" and g.index==0,"open M"):return false
	match method:
		0:
			if n<12:
				for i in int(n/2):g.keyboard(KEY_DOWN)
				if n%2:g.keyboard(KEY_RIGHT)
			else:
				for i in 15-n:g.keyboard(KEY_LEFT)
			if not check(g.index==n,"cursor "+str(n)):return false
			g.keyboard(KEY_E if n%2 else KEY_ENTER)
		1:g.mouse(st.option(n).get_center(),true)
		2:
			var d=st.DESTS[n]
			g.mouse(st.marker(Vector2(d[1],d[2])),true)
	return check(g.mode!="atlas","select map option "+str(n))

func atlas():
	g.keyboard(KEY_M)
	g.keyboard(KEY_UP)
	check(g.index==13,"up wraps")
	g.keyboard(KEY_RIGHT)
	g.keyboard(KEY_DOWN)
	check(g.index==0,"down wraps")
	await snap("atlas")
	g.keyboard(KEY_M)
	if not check(g.mode=="walk","M closes chart"):return false
	if not map_pick(11,0):return false
	check(g.following and not g.road.is_empty(),"auto-run")
	g.tick(.04,Vector2.RIGHT)
	if not check(g.road.is_empty() and not g.following,"manual movement stops route"):return false
	# Visit every destination by keys, by its list entry, and by its map pin.
	for method in 3:
		for i in 12:
			var d=st.DESTS[i]
			var dest=Vector2(d[1],d[2])
			if not map_pick(i,method):return false
			if not check(g.following and not g.road.is_empty(),"auto-route "+str([i,method])):return false
			if not arrive(d[0]):return false
			if not check(g.mode=="walk" and g.pos.distance_to(dest)<1.,"destination "+str([i,method])):return false
			map_visits[method]+=1
			if method==0:
				for person in st.rows:
					if not check(dest.distance_to(person[2])>14.,"arrival overlaps "+person[1]):return false
				journeys+=1
				if i in [3,7,9,11]:
					g.clean=true
					await snap("district_"+str(i))
					g.clean=false
	return true

func inventory():
	var body=load("res://xianxia/standing.png")
	var head=load("res://xianxia/portrait.png")
	if not check(body and body.get_size()==Vector2(1600,1120) and head and head.get_size()==Vector2(2560,1280),"200 costumes and portraits"):return false
	if not check(st.rows.size()==24 and st.PEOPLE.size()==24 and st.DAY.size()==24 and st.NIGHT.size()==24 and st.AGAIN.size()==24,"24 townspeople"):return false
	if not check(st.DESTS.size()==12 and st.RUNS.size()==3 and st.DELIVERY.size()==3,"city content"):return false
	var ids=[]
	for obj in g.objects():
		if obj[2].begins_with("local"):ids.append(obj[2])
	check(ids.size()==24,"24 interaction anchors")
	for n in 24:
		var r=st.rows[n]
		var id="local"+str(n)
		if not check(ids.count(id)==1 and r[0]==25+n and st.portrait(r[1])==25+n and g.visible_npc(r) and r in g.residents(),"character "+id):return false
		if not check(g.paths[2].free_at(r[2]) and st.object(n) in g.objects(),"registered location "+id):return false
	for i in 3:
		if not check(st.RUNS[i][1]==ROUTES[i] and st.DELIVERY[i].size()==4 and st.RUNS[i][2]==PRIZES[i],"delivery schema "+str(i)):return false
	return true

func dialogue(n,texts):
	if not check(g.mode=="talk" and st.current==n and g.page==0,"speaker "+str(n)):return false
	if not check(g.lines.size()==texts.size() and not texts.is_empty(),"pages "+str(n)):return false
	for i in texts.size():
		var text=texts[i]
		var speaker="阿禾" if text.begins_with("~") else st.PEOPLE[n][0]
		var spoken=text.trim_prefix("~")
		if not check(g.lines[i]==[speaker,spoken] and not spoken.is_empty() and spoken.length()<=48,"line "+str(n)+"/"+str(i)):return false
	return true

func close_chat():
	for i in 16:
		if g.mode!="talk":break
		if i%2:g.mouse(Vector2(568,542),true)
		else:g.keyboard(KEY_E)
	return check(g.mode=="walk" and st.current==-1 and not g.save_error,"finish dialogue")

func deliver():
	# Talking to the second person first cannot activate an errand. A read
	# midway through a new conversation must return to the prior checkpoint.
	for i in 3:
		var early=ROUTES[i][1]
		g.pursue(st.object(early))
		if not arrive("early") or not dialogue(early,st.DAY[early]) or not close_chat():return false
		if not check(stages()==[0,0,0] and balance()==original,"skipped stop"):return false
	g.save()
	var last_save=g.pos
	if not map_pick(12,1) or not arrive("interrupted") or not dialogue(0,st.DELIVERY[0][0]):return false
	g.keyboard(KEY_E)
	g.refresh_slots()
	g.start(0,false)
	if not check(g.mode=="walk" and g.pos.distance_to(last_save)<.05 and st.current==-1 and stages()==[0,0,0] and balance()==original,"unfinished dialogue is not a delivery"):return false
	saved+=1
	for turn in 4:
		for i in 3:
			var n=ROUTES[i][turn]
			var before=stages()
			var cash=balance()
			if not check(before[i]==turn and st.target(i)==n and st.job(n)==i,"target "+str([i,turn])):return false
			if not map_pick(12+i,(turn+i)%2) or not arrive("delivery"):return false
			if not dialogue(n,st.DELIVERY[i][turn]):return false
			if not check(stages()==before and balance()==cash,"no early payment"):return false
			if turn==0:
				g.tick(1.2)
				await snap("delivery_"+str(i))
			if not close_chat():return false
			before[i]+=1
			if not check(stages()==before,"only selected job advanced"):return false
			if turn==3:
				cash[0]+=56
				cash[1]+=16
				cash[2].append(PRIZES[i])
				if not check(st.target(i)==-1,"completed job has no target"):return false
			st.finish()
			if not check(balance()==cash and stages()==before,"single payment"):return false
			stops+=1
		if turn==1:
			if not await reread():return false
	if not await reread(true):return false
	g.keyboard(KEY_M)
	await snap("completed")
	g.keyboard(KEY_ESCAPE)
	for i in 3:
		if not map_pick(12+i,1):return false
		if not check(g.mode=="walk" and not g.road and st.target(i)==-1,"closed entry "+str(i)):return false
	return paid_once()

func paid_once():
	var cash=balance()
	var good=stages()==[4,4,4] and cash[0]==original[0]+168 and cash[1]==original[1]+48 and cash[2].size()==original[2].size()+3
	for item in PRIZES:good=good and cash[2].count(item)==1
	return check(good and g.voyage.state.journal.is_empty() and g.voyage.state.event=="reunion","rewards and main story")

func residents():
	for dark in [false,true]:
		if dark:
			g.keyboard(KEY_T)
			for j in 15:g.tick(.09)
			if not await reread():return false
		if not check(g.voyage.state.night==dark and is_equal_approx(g.night_blend,float(dark)),"time of day"):return false
		for n in 24:
			var obj=st.object(n)
			g.pursue(obj)
			if not arrive(obj[2]):return false
			if not check(g.pos.distance_to(obj[0])<=g.reach(obj),"within reach "+obj[2]):return false
			var lines=st.NIGHT[n] if dark else st.DAY[n]
			if not dialogue(n,lines):return false
			if dark:night_seen+=1
			else:day_seen+=1
			if (dark and n==15) or (not dark and n==6):
				g.tick(1.3)
				await snap("resident_"+str(n))
			if not close_chat():return false
			# Visit again at the same hour from the actual stopping point.
			g.keyboard(KEY_E)
			var again=st.LATE[n] if dark else st.AGAIN[n]
			if not check(again not in lines,"new second-visit line"):return false
			if not dialogue(n,[again]) or not close_chat():return false
			if not paid_once():return false
	g.mouse(g.panel.field_button(2).get_center(),true)
	for j in 13:g.tick(.09)
	return check(not g.voyage.state.night and g.night_blend<.01,"morning via mouse")

func indoor(i,inside):
	if not g.view.has_method("frame_scene"):return true
	g.view.frame_scene()
	var stage=g.view.stage
	for j in 3:
		var roof=stage.studio_roofs[j]
		if not check(roof and roof.visible!=(inside and i==j),"roof "+str([i,j,inside])):return false
	return check(stage.width<390. if inside else stage.width>390.,"interior lens")

func storefronts():
	for i in 3:
		var x=g.houses.SHOPS[i][1]
		for y in [270,230,173,230,270]:
			var goal=Vector2(x+28 if y==173 else x,y)
			g.navigate(goal)
			if not arrive("shop "+str(i)):return false
			if not check(g.pos.distance_to(goal)<1. and g.mode=="walk","door "+str([i,y])):return false
			for j in 8:g.tick(.075)
			if y==230:
				if g.view.has_method("frame_scene"):
					g.view.frame_scene()
					if not check(g.view.stage.studio_roofs[i].visible,"opaque street roof "+str(i)):return false
				continue
			if not indoor(i,y==173):return false
			if y==173:
				g.clean=true
				await snap("shop_"+str(i))
				g.clean=false
		shops+=1
	return true

func exercise():
	if not await boot():return
	var data={"version":1,"land":2,"x":86,"y":409,"step":16,"reply":0,"hits":3,"heard":31,"herbs":7,"best":5}
	if not check(g.valid(data) and g.latest==-1,"clean legacy slot"):return
	g.snapshots[0]=data
	g.start(0,false)
	g.save()
	original=balance()
	if not inventory():return
	if not await atlas():return
	if not await deliver():return
	if not await residents():return
	if not await storefronts():return
	g.save()
	if not await reread():return
	paid_once()

func run():
	if scene=="":scene="res://diorama/game.tscn"
	if output!="" and DirAccess.make_dir_recursive_absolute(output)!=OK:
		check(false,"cannot create capture directory")
		output=""
	await exercise()
	check(journeys==12 and map_visits==[12,12,12] and stops==12 and day_seen==24 and night_seen==24 and shops==3 and saved==5,"incomplete coverage")
	if is_instance_valid(g):
		g.queue_free()
		await process_frame
	for suffix in ["1.json","1.json.writing"]:
		var f=prefix+suffix
		if FileAccess.file_exists(f):check(DirAccess.remove_absolute(ProjectSettings.globalize_path(f))==OK,"clean test slot")
	print("CITY destinations=",journeys," map_visits=",map_visits," deliveries=",stops," day=",day_seen," night=",night_seen," shops=",shops," reloads=",saved," shots=",shots," checks=",checks," failures=",failures)
	quit(1 if failures else 0)

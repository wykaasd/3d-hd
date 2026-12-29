extends "res://pixel/adventure.gd"

const Journey=preload("res://river/route.gd")
const Desk=preload("res://river/desk.gd")
const Practice=preload("res://river/practice.gd")
var voyage=Journey.new()
var desk=Desk.new()
var practice=Practice.new()
var task={}
var tracking=-1
var duel
var queued_choice=""
var reward_note=""
var report={}
var night_blend=0.
var last_chapter=0
var seal_choice=""
var stage_actor=[]
var secrets=[]
var village=preload("res://river/village.gd").new()
var sights=preload("res://river/sights.gd").new()
var streets=preload("res://river/streets.gd").new()
var houses=preload("res://river/houses.gd").new()
var daily=preload("res://river/daily.gd").new()
var lookout=preload("res://river/lookout.gd").new()
var extra_run=false

func _ready():
	if not has_meta("testing"):slot_prefix="user://qingxi_river_"
	panel=preload("res://river/panels.gd").new()
	voyage.restore({},0)
	super()
	voyage.setup(paths)
	voyage.refresh(0)
	desk.setup(self)
	practice.setup(self)
	village.setup(self)
	sights.setup(self)
	streets.setup(self)
	houses.setup(self)
	daily.setup(self,streets)
	lookout.setup(self)
	for chest in Journey.TREASURES:
		var p=paths[chest[0]].safe(chest[1])
		secrets.append([chest[0],p,chest[2]])
	if voyage.fault:push_error(voyage.fault)
	if not test_mode:get_window().title="青溪初晓 · 归潮篇 · 像素"

func read_path(n):
	var file=file_path(n)
	if not test_mode and not FileAccess.file_exists(file):
		return "user://qingxi_pixels_%d.json"%(n+1)
	return file

func valid(data):
	if not super(data):return false
	if not voyage.valid(data.get("voyage",{})):return false
	if int(data.land)==4 and not data.get("voyage",{}).get("flags",{}).has("airborne"):return false
	return true

func enrich_save(data):
	houses.enrich(data)
	voyage.state.visits|=1<<land
	if step==16 and voyage.state.ally=="":
		voyage.state.ally="stone" if reply==0 else "zhu"
		voyage.refresh(reply)
	data.voyage=voyage.state.duplicate(true)

func start(n,fresh):
	houses.reset()
	streets.reset()
	var data={} if fresh else snapshots[n]
	voyage.restore(data.get("voyage",{}),int(data.get("reply",0)))
	if int(data.get("step",0))==16 and voyage.state.ally=="":
		voyage.state.ally="stone" if int(data.get("reply",0))==0 else "zhu"
	night_blend=float(voyage.state.night)
	daily.reset()
	tracking=-1
	task={}
	stage_actor=[]
	report={}
	after=""
	super(n,fresh)
	sights.crossing=float(pos.y>790)
	update_cast()
	houses.restore(data)

func relocate(zone,point):
	if houses.current>=0:houses.reset()
	super(zone,point)
	sights.crossing=float(pos.y>790)
	update_cast()

func current():
	if tracking>=0:return voyage.side_task(tracking)
	if step==16:return voyage.active
	return {}

func zone_of(ev):
	return voyage.places[ev.site][0]

func point_of(ev):
	return voyage.places[ev.site][1]

func update_cast():
	stage_actor=[]
	if step==16 and voyage.active and zone_of(voyage.active)==land:
		var actor_name=voyage.active.get("actor","")
		if actor_name in Journey.FACES:
			stage_actor=[Journey.FACES[actor_name],actor_name,point_of(voyage.active),1]
	var spot=paths[land].landing(pos,occupied_feet())
	if spot!=pos:
		pos=spot
		recenter()

func occupied_feet()->PackedVector2Array:
	# Walking townsfolk yield via streets.stand(). Only reserve stationary feet.
	var feet:=super()
	if stage_actor:feet.append(stage_actor[2])
	return feet

func visible_npc(row):
	if row[0]>=25:return true
	if stage_actor and (row[1]==stage_actor[1] or row[2].distance_to(stage_actor[2])<18.):return false
	return super(row)

func residents():
	return C.CAST[2]+streets.rows if land==2 else C.CAST[land]

func destination():
	if not echo() and current():return zone_of(current())
	return super()

func quest():
	if not echo() and current():
		return ("托付 · " if tracking>=0 else "")+current().task
	if step==16 and not echo() and voyage.fault:return voyage.fault
	return super()

func title_line():
	if step<16:return "第一章" if step<9 else "第二章"
	return voyage.chapter(voyage.active) if voyage.active else "山河游历"

func goal():
	if not echo() and current() and zone_of(current())==land:
		var e=current()
		return [point_of(e),e.task,"job"+e.id]
	return super()

func objects():
	var rows=super()
	if not voyage.state.flags.has("airborne"):
		rows=rows.filter(func(o):return o[2]!="gate4")
	if step==16 and not echo() and tracking>=0 and voyage.active and zone_of(voyage.active)==land:
		rows.append([point_of(voyage.active),voyage.active.task,"job"+voyage.active.id])
	for i in Journey.QUESTS.size():
		if not voyage.side_open(i,step,heard) or (not echo() and tracking==i):continue
		var side=voyage.side_task(i)
		if side and zone_of(side)==land:rows.append([point_of(side),"托付 · "+side.task,"job"+side.id])
	if step>=1:
		for i in secrets.size():
			if secrets[i][0]!=land or voyage.state.treasure&(1<<i):continue
			rows.append([secrets[i][1],"拾取 · "+secrets[i][2],"loot"+str(i)])
	if village.can_plant() and land==1:rows.append([village.PLOT,"照看百草圃","garden"])
	sights.objects(rows)
	if land==2:
		streets.objects(rows)
		houses.objects(rows)
	return rows

func person_target(item:Array)->bool:
	if item[2].begins_with("local"):return true
	if item[2].begins_with("job") and stage_actor and stage_actor[2]==item[0]:return true
	return super(item)

func reach(item):
	if item[2].begins_with("door"):return 29.
	if item[2].begins_with("job"):return 41.
	return super(item)

func nearby():
	var tar=goal()
	if tar and tar[2].begins_with("job") and can_interact(tar,pos):return tar
	if land==2 and streets.last>=0 and age<1.1 and not walking:
		var previous=streets.object(streets.last)
		if can_interact(previous,pos):return previous
	return super()

func activate(item):
	var id=item[2]
	if id.begins_with("door"):
		houses.enter(int(id.substr(4)))
		return
	if id.begins_with("local"):
		streets.meet(int(id.substr(5)))
		return
	if id.begins_with("vista"):
		sights.enter(int(id.substr(5)))
		return
	if id.begins_with("skiff"):
		sights.embark(int(id.substr(5)))
		return
	if id=="garden":
		village.open_plot()
		return
	if id=="gate4" and not voyage.state.flags.has("airborne"):
		toast("船还没开，先等归雁门的船票。")
		return
	if id.begins_with("loot"):
		clear_route()
		var i=int(id.substr(4))
		if voyage.state.treasure&(1<<i):return
		voyage.state.treasure|=1<<i
		if i>=9:voyage.state.marks["cache_"+"abc"[i-9]]=true
		voyage.state.cash+=30+i*3
		voyage.state.xp+=8
		var brew=voyage.state.potions<9
		if brew:voyage.state.potions+=1
		save()
		mix.fx("chime")
		if not save_error:toast("%s · 铜钱 +%d　修为 +8%s"%[secrets[i][2],30+i*3,"　药散 +1" if brew else ""])
		return
	if id.begins_with("job"):
		var selected={}
		if step==16 and voyage.active and id=="job"+voyage.active.id:selected=voyage.active
		for i in Journey.QUESTS.size():
			var side=voyage.side_task(i)
			if side and id=="job"+side.id and voyage.side_open(i,step,heard):selected=side
		if selected and land==zone_of(selected) and can_interact(item,pos):begin_task(selected)
		return
	super(item)

func begin_task(e):
	clear_route()
	listening=-1
	tracking=e.get("side",-1)
	task=e
	queued_choice=""
	report={}
	seal_choice=""
	reward_note=""
	extra_run=false
	direction=1 if stage_actor and pos.x>stage_actor[2].x else 2
	if not e.get("lines",[]).is_empty():talk(e.lines,"event_intro")
	else:run_task()

func finish_talk():
	if streets.current>=0:
		set_mode("walk")
		streets.finish()
		return
	match after:
		"event_intro":run_task()
		"event_outro":finish_task()
		"event_replay":
			set_mode("desk")
			desk.restore_index()
		_:
			super()
			update_cast()

func run_task():
	match task.kind:
		"talk","ending","search":outro()
		"night":
			if not voyage.state.night:
				set_mode("walk")
				toast("等月亮升起再来 · 按 T 或点左侧日月换时辰")
			else:outro()
		"choice":pick_one("event_pick")
		"flight":
			set_mode("passage")
			mix.fx("jade")
		"battle":start_duel()
		"knock","seal","letter","brew","breath":
			set_mode("practice")
			practice.begin(task)
		_:
			set_mode("walk")
			toast("无法识别的事件 · "+task.id)

func options():
	if after=="event_pick":return [task.choices[0].text,task.choices[1].text]
	return super()

func decide(i):
	if after=="event_pick":
		var opt=task.choices[i]
		queued_choice=opt.flag
		outro(opt.get("lines",[]))
	else:super(i)

func outro(intro=[]):
	var content=intro+task.get("after",[])
	if content:talk(content,"event_outro")
	else:finish_task()

func finish_task():
	var s=voyage.state
	var from_level=voyage.level()
	var from_cash=s.cash
	var prev_power=s.power
	if seal_choice!="" and not task.has("side"):s.stamp=seal_choice
	if queued_choice!="":s.flags[queued_choice]=true
	if task.kind=="battle" and report:
		s.battles+=1
		s.rounds+=int(report.turns)
		if not s.assist:s.potions=maxi(0,s.potions-int(report.used))
	if task.has("neighbor"):
		s.neighbors[task.neighbor]=true
		s.cash+=30
		s.xp+=12
		reward_note="借影试心 · 修为 +12"
	elif task.has("side"):
		var done=voyage.gain_side(task.side)
		reward_note=("完成托付 · "+Journey.QUESTS[task.side][4]) if done else "托付 · "+task.title
		if done:tracking=-1
	else:
		last_chapter=int(task.chapter)
		voyage.end_event(task,reply)
		if task.get("reward","")!="":reward_note="收下 · "+str(task.reward)
	if s.cash>from_cash:reward_note+="　铜钱 +%d"%(s.cash-from_cash)
	if s.power>prev_power:reward_note+="　剑与衣升至 +%d"%s.power
	if voyage.level()>from_level:reward_note+="　突破 · "+Journey.RANKS[voyage.level()-1]
	set_mode("walk")
	if task.kind=="flight":relocate(4,C.R.ENTRY)
	else:save()
	update_cast()
	if not task.has("side") and task.kind=="ending":
		mix.coda()
		set_mode("credits")
	elif not task.has("side") and not task.has("neighbor") and voyage.active and int(voyage.active.chapter)!=last_chapter:
		mix.fx("finish")
		set_mode("leaf")
	elif reward_note.strip_edges()!="":
		mix.fx("chime")
		if not save_error:toast(reward_note.strip_edges())
	else:mix.fx("page")
	task={}
	report={}
	after=""

func start_duel():
	set_mode("battle")
	duel=load("res://river/battle/duel.gd").new()
	add_child(duel)
	duel.finished.connect(battle_result,CONNECT_ONE_SHOT)
	var stats=voyage.stats(extra_run)
	stats.sound=not muted and not test_mode
	duel.begin(task.arg,stats)

func battle_result(result):
	report=result
	duel.queue_free()
	duel=null
	if report.fled:
		set_mode("walk")
		toast("退出试炼" if extra_run else "已撤回 · 整备后可以再战")
		return
	if report.won:
		if extra_run:
			set_mode("walk")
			toast("试炼通过 · %d 回合　练习不消耗药物"%int(report.turns))
			return
		outro()
	else:
		voyage.state.tries+=1
		set_mode("defeat")

func spar(enemy):
	extra_run=true
	task={"kind":"battle","arg":enemy,"id":"practice"}
	start_duel()

func change_hour():
	voyage.state.night=not voyage.state.night
	save()
	mix.fx("bell",.8 if voyage.state.night else 1.2)
	if not save_error:toast("入夜 · 留意水边的灯火" if voyage.state.night else "天明 · 山路已亮")

func keyboard(code):
	if mode=="atlas" and land==2 and streets.keyboard(code):return
	if code==KEY_N:
		change("sound")
		if duel:duel.sound=not muted and not test_mode
		return
	if code==KEY_F:change("screen");return
	if mode=="lookout":lookout.keyboard(code);return
	if mode=="walk" and code==KEY_Y and lookout.available():lookout.enter();return
	if mode=="inside":houses.keyboard(code);return
	if mode=="addresses":houses.browse(code);return
	if land==2 and code==KEY_L and mode in ["atlas","walk"]:
		houses.open_list()
		return
	if mode in ["vista","skiff"]:
		if code==KEY_H:clean=not clean
		elif code==KEY_T and mode=="vista":change_hour()
		elif code in [KEY_E,KEY_SPACE,KEY_ENTER,KEY_KP_ENTER,KEY_ESCAPE]:confirm()
		return
	if mode=="battle":return
	if mode=="garden":
		village.garden.keyboard(code)
		return
	if mode=="desk":
		desk.keyboard(code)
		return
	if mode=="practice":
		practice.keyboard(code)
		return
	if mode=="walk":
		match code:
			KEY_B:
				if village.can_plant():village.open_plot();return
			KEY_R:village.visit();return
			KEY_J,KEY_I:desk.open(0);return
			KEY_Q:desk.open(1);return
			KEY_T:change_hour();return
			KEY_G:
				if tracking>=0:
					clear_route()
					tracking=-1
					toast("已切回主线")
				else:desk.open(2)
				return
	if mode=="book" and code in [KEY_J,KEY_I]:desk.open(0);return
	if mode=="defeat":
		if code==KEY_1:start_duel();return
		if code==KEY_2:
			voyage.state.assist=true
			start_duel()
			return
		if code==KEY_3:back();return
	super(code)

func confirm():
	match mode:
		"inside":houses.confirm()
		"addresses":houses.travel()
		"vista":set_mode("walk")
		"skiff":sights.moor()
		"neighbor":village.accept()
		"chapter":
			if step==16:
				set_mode("walk")
				toast("第三章 · "+voyage.chapters[0]+"　　Tab 循路")
			else:super()
		"leaf":set_mode("walk")
		"desk":desk.confirm()
		"practice":practice.confirm()
		"defeat":start_duel()
		"passage":
			if age>.48:outro()
		"credits":
			set_mode("walk")
			toast("家书已寄 · J 整备　Q 托付　U 听山")
		"battle":return
		_:super()

func back():
	if mode=="lookout":lookout.keyboard(KEY_ESCAPE);return
	if mode=="inside":houses.back();return
	if mode=="addresses":houses.close_list();return
	if mode in ["passage","credits","leaf","vista","skiff"]:confirm();return
	if mode=="battle" or (mode=="choose" and after=="event_pick"):return
	if mode=="walk" and tracking>=0 and not road and listening<0:
		tracking=-1
		toast("已切回主线")
		return
	if mode in ["desk","practice","defeat","garden","neighbor"]:
		set_mode("walk")
		return
	super()

func mouse(p,pressed):
	if mode=="lookout":
		if pressed:lookout.mouse(p)
		return
	if mode=="walk" and pressed and not clean and lookout.available() and Rect2(220,179,153,39).has_point(p):
		lookout.enter()
		return
	if mode=="inside" or mode=="addresses":
		if pressed:
			if mode=="inside":houses.mouse(p)
			else:houses.list_click(p)
		return
	if land==2 and pressed and ((mode=="walk" and not clean and houses.OPEN.has_point(p)) or (mode=="atlas" and houses.MAP_BUTTON.has_point(p))):
		houses.open_list()
		return
	if mode=="atlas" and land==2 and pressed and streets.click(p):return
	if mode=="battle":return
	if mode=="garden":village.garden.mouse(p,pressed);return
	if mode=="neighbor":
		if pressed:
			if village.ACCEPT.has_point(p):village.accept()
			else:back()
		return
	if mode=="practice":practice.mouse(p,pressed);return
	if mode=="desk":desk.mouse(p,pressed);return
	if mode in ["passage","credits","leaf","vista","skiff"]:
		if pressed:confirm()
		return
	if mode=="defeat":
		if pressed:
			for i in 3:
				if panel.retry_box(i).has_point(p):keyboard(KEY_1+i)
		return
	if pressed and not clean:
		if mode=="walk":
			if village.FIELD.has_point(p) and village.can_plant():village.open_plot();return
			if village.SOCIAL.has_point(p) and village.nearby():village.visit();return
			for i in 3:
				if panel.field_button(i).has_point(p):
					keyboard([KEY_J,KEY_Q,KEY_T][i])
					return
			if tracking>=0 and panel.UNTRACK.has_point(p):keyboard(KEY_G);return
		elif mode=="book" and panel.BAG.has_point(p):desk.open(0);return
	super(p,pressed)

func _input(ev):
	if paused:return
	if mode=="desk" and ev is InputEventMouseButton and ev.pressed and ev.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
		desk.select(index+(1 if ev.button_index==MOUSE_BUTTON_WHEEL_DOWN else -1))
		return
	super(ev)

func tick(dt,move=ZERO,run=false):
	if slot>=0 and mode not in ["pause","title"]:voyage.state.hours+=dt
	daily.tick(dt)
	night_blend=move_toward(night_blend,float(voyage.state.night),dt*.87)
	super(dt,move,run)
	if mode=="inside":houses.tick(dt,move,run)
	elif mode=="walk" and land==2:houses.track_studio()
	sights.tick(dt)
	if mode=="practice":practice.tick(dt)
	elif mode=="garden":village.garden.tick(dt)
	elif mode=="passage" and age>=9.8:outro()
	elif mode=="skiff" and age>=sights.PASSAGE:sights.moor()

func _draw():
	if mode=="inside":
		draw_set_transform(Vector2.ZERO,0.,Vector2.ONE)
		houses.paint()
		if fade>0.:draw_rect(Rect2(0,0,1280,720),Color(.035,.062,.112,clampf(fade*2.,0.,1.)))
		return
	super()
	if mode=="addresses":houses.list_draw()

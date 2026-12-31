extends Node

const Run = preload("res://core/run.gd")
const Ink = preload("res://ui/ink.gd")
const Audio = preload("res://sound/ambient.gd")
const Board = preload("res://ui/board.gd")
const MAPS = preload("res://world/passages.gd").NAMES
const RoadHud=preload("res://ui/roads.gd")
var tour:=preload("res://world/journey.gd").new()
var roads:RoadHud
const SLOT = ["一","二","三"]
const TRAIL_PAGE = 6
var run
var field
var ink
var board
var audio
var music
var atlas
var mode := "title"
var parent_page := "title"
var overlay_origin := "title"
var menu: Array = []
var focus := 0
var first := 0
var pager := 0
var sheet := 0
var items: Array = []
var board_active := false
var browse := false
var live_map := false
var walking := ""
var toast := ""
var toast_time := 0.0
var foot_time := 0.0
var age := 0.0
var theatre := 0.0
var auto_time := -1.0
var auto_filename := ""
var hover_tip := ""
var whisper := false
var scroll_text := 0
var current_goal := ""
var enabled := false
var volume := 7
var low_motion := false
var pocket = ""
var qa_mode:=false
var slots:Dictionary={}
var leaving:=false
var old_scene := ""
var cfg := ConfigFile.new()
var slot_to_write:=""
var ledger_rows: Array = []
var trail_page:=0
var last_confirm:=0
var saved_sel:=0
var saved_first:=0
var pad_dir:=Vector2.ZERO
var focused_board:=false

func _ready():
	process_mode=Node.PROCESS_MODE_ALWAYS
	Engine.max_fps=60
	get_tree().auto_accept_quit=false
	qa_mode=OS.get_cmdline_user_args().has("--verify")
	atlas=JSON.parse_string(FileAccess.get_file_as_string("res://world/index.json")).maps
	run=Run.new()
	if qa_mode:run.root="user://review/"
	if not qa_mode and cfg.load("user://settings.cfg")==OK:
		volume=clampi(int(cfg.get_value("play","sound",7)),0,10)
		low_motion=bool(cfg.get_value("play","reduced",false))
		if bool(cfg.get_value("play","full",false)):DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	audio=Audio.new()
	add_child(audio)
	audio.volume(volume/10.0)
	music=load("res://score/director.gd").new()
	add_child(music)
	music.volume=clampi(int(cfg.get_value("play","music",5)),0,10)
	music.quiet=bool(cfg.get_value("play","mute",false))
	if music.quiet:audio.volume(0.)
	var layer=CanvasLayer.new()
	add_child(layer)
	ink=Ink.new()
	ink.host=self
	layer.add_child(ink)
	ink.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ink.mouse_filter=Control.MOUSE_FILTER_IGNORE
	board=Board.new()
	layer.add_child(board)
	board.position=Vector2(23,13)
	board.size=Vector2(990,630)
	board.hide()
	board.chosen.connect(board_choice)
	board.hovered.connect(board_tip)
	roads=RoadHud.new()
	roads.tour=tour
	layer.add_child(roads)
	roads.paper.connect(func():audio.play("paper"))
	roads.pause.connect(back)
	roads.local_map.connect(toggle_view)
	tour.departed.connect(_leave_story)
	tour.returned.connect(_resume_story)
	tour.crossed.connect(_crossing)
	title()
	enabled=true
	var harness="res://tests/full_run.gd" if OS.get_cmdline_user_args().has("--campaign") else "res://tests/playback.gd"
	if OS.get_cmdline_user_args().has("--buttons"):harness="res://tests/controls.gd"
	if qa_mode and ResourceLoader.exists(harness):
		var robot=load(harness).new()
		add_child(robot)
		robot.call_deferred("go",self)

func prefs():
	if qa_mode:return
	cfg.set_value("play","sound",volume)
	cfg.set_value("play","mute",music.quiet)
	cfg.set_value("play","music",music.volume)
	cfg.set_value("play","reduced",low_motion)
	cfg.set_value("play","full",DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN)
	cfg.save("user://settings.cfg")

func title():
	roads.clear()
	if field:
		field.queue_free()
		field=null
	board.hide()
	enabled=true
	board_active=false
	browse=false
	walking=""
	toast_time=0.
	mode="title"
	overlay_origin="title"
	audio.stage(1,"雨")
	music.cue("jade")
	refresh_slots()
	show_menu("title")

func refresh_slots():
	slots.clear()
	for which in ["auto","1","2","3"]:
		refresh_slot(which)

func refresh_slot(which:String):
	var r=run.read_slot(which)
	if not r.is_empty():slots[which]=r.data.name+"   "+str(r.date).substr(5,11)+("  备份" if r.backup else "")
	else:slots.erase(which)

func row(id:String,label:String,hint:String="",disabled:=false):
	menu.append({"id":id,"label":label,"tip":hint,"disabled":disabled})

func show_menu(which:String):
	if mode=="play":
		saved_sel=focus
		saved_first=first
		overlay_origin="play"
		auto_time=-1.
		focused_board=false
		if field:_remember_position()
	if which in ["pause","title","dead","ending"]: overlay_origin=which
	parent_page=mode
	roads.hide()
	mode=which
	menu=[]
	first=0
	sheet=0
	focus=0
	board.hide()
	hover_tip=""
	ink.clear_hits()
	match which:
		"title":
			if slots.has("auto"):row("load:auto","再续前缘",slots.auto)
			row("new","初入蜀中","从青石山道启程")
			row("tour","游历宗门","一座山门，六处地界可徒步往来")
			row("records","读取存档","自动记录与三个手动位置")
			row("help","操作指引")
			row("settings","声音与画面")
			row("exit","退出游戏")
		"new":
			row("back","保留原进度")
			row("fresh","另起一局","覆盖自动记录，保留手动存档")
		"pause":
			row("resume","返回游戏","Esc")
			row("ledger","药簿与物证","Tab")
			row("history","重读见闻","L")
			row("save","写入存档","三个手动位置")
			row("records","读取存档")
			row("chapters","回到节点","章首、清晨与战斗阶段")
			row("settings","声音与画面")
			row("help","操作指引")
			row("title","返回题屏","保留当前进度")
		"settings":
			row("vol:1","环境与音效加一格","目前 %d / 10"%volume)
			row("vol:-1","环境与音效减一格","目前 %d / 10"%volume)
			row("music:1","配乐加一格","目前 %d / 10"%music.volume)
			row("music:-1","配乐减一格","目前 %d / 10"%music.volume)
			row("quiet","一键静音" if not music.quiet else "恢复声音")
			row("motion","低动态　"+("开" if low_motion else "关"),"减少界面动画、雨丝与闪光")
			row("full","切换全屏","F11")
			row("back","返回")
		"records","save":
			refresh_slots()
			if which=="records":row("load:auto","最近进度",slots.get("auto","尚无记录"),not slots.has("auto"))
			for i in 3:
				var id=str(i+1)
				row(("load:" if which=="records" else "write:")+id,"存档 "+SLOT[i],slots.get(id,"空白"),which=="records" and not slots.has(id))
			row("back","返回")
		"overwrite":
			row("back","返回游戏" if overlay_origin=="play" else "返回存档列表")
			row("really","覆盖存档 "+SLOT[int(slot_to_write)-1],slots.get(slot_to_write,""))
		"dead":
			if run.s.VAR_SUSPICION>=100:
				row("before","退回上一步","改变这次选择")
			row("retry","重回最近节点",run.retry.get("name","章首"))
			row("chapters","回到章节")
			row("records","读取存档")
			row("title","返回题屏")
		"ending":
			row("chapters","重会故人","可回分歧或赴约前再试")
			row("history","重读见闻")
			row("title","返回题屏")
		"chapters":
			trail_page=0
			if not run.retry.is_empty():row("retry","最近的节点",run.retry.name)
			if not run.trail.is_empty():row("trail","历次节点","晨档与试炼　共 %d 处"%run.trail.size())
			for k in run.markers.keys():
				# 「赴约」与第四幕开头是同一个落点。
				if k=="赴约" and run.markers.has("第四幕"):continue
				var label:String=run.markers[k].name
				row("mark:"+k,"第四幕 · 赴约" if k=="第四幕" else k,label.trim_prefix(k+" · "))
			row("back","返回")
		"trail":
			var n:int=run.trail.size()
			var count=ceili(float(n)/TRAIL_PAGE)
			var start=n-1-trail_page*TRAIL_PAGE
			for i in range(start,maxi(-1,start-TRAIL_PAGE),-1):
				var item=run.trail[i]
				var act:String=item.name.get_slice(" · ",0)
				var summary=act
				if item.has("risk"):summary+="　疑心 %s / 100"%item.risk
				row("past:"+str(i),item.name.trim_prefix(act+" · "),summary)
			var page_tip="第 %d / %d 页"%[trail_page+1,count]
			row("trailpage:-1","上一页","Q　较晚的节点",trail_page<=0)
			row("trailpage:1","下一页","R　较早的节点",trail_page+1>=count)
			row("back","返回节点列表",page_tip)
		"help","ledger","history","details":
			make_pages(which)
			row("prev","上一页")
			row("next","下一页")
			row("back","返回")
	if not menu.is_empty() and menu[0].get("disabled",false):move_focus(1)
	ink.queue_redraw()

func start_screen(restore:bool=false):
	roads.clear()
	ink.clear_hits()
	mode="play"
	board_active=false
	board.hide()
	browse=false
	walking=""
	toast_time=0.
	hover_tip=""
	age=0.
	foot_time=0.
	focused_board=false
	auto_time=-1.
	if run.fail_msg!="":
		music.cue("")
		audio.play("soul")
		show_menu("dead")
		return
	if not str(run.s.ending).is_empty():
		audio.stage(1,"晨")
		music.cue("jade")
		audio.play("end")
		show_menu("ending")
		return
	var page=run.v
	var change=not field or field.map_number!=page.map
	if not field:
		field=load("res://world/field.gd").new()
		add_child(field)
	field.low_motion=low_motion
	var journey=change and field.map_number!=0 and not restore
	if restore or field.map_number==0:
		field.enter_map(page.map,page.get("spawn","A"))
		if restore and run.last_position.size()==3:field.restore_position(run.last_position)
	else:
		field.overview(false)
		field.cancel_walk()
		if journey:field.select_region(page.map)
	field.set_stage(page.at,page.get("cast",[]),str(page.get("fx","")),str(page.get("cue","")))
	if journey and not page.remote:field.goto_point(page.get("spawn","A"))
	audio.stage(page.map,str(page.get("fx","")))
	music.cue("blood" if page.act=="第四幕" else ("kiln" if page.act in ["第二幕","第三幕"] or (page.act=="第一幕" and page.get("fx","")=="夜") else "jade"))
	board_active=page.has("board")
	if board_active:
		if "low_motion" in board:board.low_motion=low_motion
		board.present(page.board,page.actions)
		board.show()
	if page.get("auto_ms",0)>0:auto_time=float(page.auto_ms)/1000.0
	items=run.visible_actions()
	focus=0
	first=0
	pager=0
	while focus<items.size()-1 and items[focus].get("disabled",false):focus+=1
	keep_visible()
	ink.set_text(page)
	if not run.write_ok:status_message("自动记录写入失败，请检查存档目录")
	run.last_position=field.position_data()
	tour.bind(field,page.map,page.at)
	if restore and not page.remote and not run.excursion.is_empty():tour.restore(run.excursion)
	roads.visible=can_explore()
	if old_scene!=page.act or change or restore:
		theatre=0. if low_motion else 1.6
		old_scene=page.act
	ink.queue_redraw()

func large()->bool:
	return board_active or items.size()>5 or (not run.v.is_empty() and (str(run.v.get("status","")).length()>45 or run.v.get("remote",false) and items.size()>3))

func limit()->int:
	if mode!="play":return 9
	return 10 if large() else 4

func keep_visible():
	if focus<first:first=focus
	if focus>=first+limit():first=focus-limit()+1
	first=clampi(first,0,maxi(0,(items.size() if mode=="play" else menu.size())-limit()))

func focus_list():
	if focused_board:board.clear_pointer()
	focused_board=false
	hover_tip=""

func move_focus(by:int):
	if mode=="play":focus_list()
	var a=items if mode=="play" else menu
	if a.is_empty():return
	if mode=="play" and pager<ink.text_pages.size()-1:
		flip_page(by)
		return
	focus=posmod(focus+by,a.size())
	keep_visible()
	audio.play("move")
	ink.queue_redraw()

func scroll_choices(dir:int):
	if mode=="trail":
		command("trailpage:"+str(dir))
		return
	if mode in ["help","history","ledger","details"]:
		command("prev" if dir<0 else "next")
		return
	var n=items.size() if mode=="play" else menu.size()
	if n<=limit():move_focus(dir)
	else:
		focus_list()
		first=clampi(first+dir*limit(),0,n-limit())
		focus=first
		audio.play("paper")
	ink.queue_redraw()

func flip_page(dir:int):
	pager=clampi(pager+dir,0,maxi(0,ink.text_pages.size()-1))
	audio.play("paper")
	ink.queue_redraw()

func can_act(a:Dictionary)->bool:
	if tour.active:return false
	return bool(run.v.remote) or field.near(str(a.get("at",run.v.at)))

func current_target()->String:
	if tour.active:return tour.goal if tour.goal_map==field.map_number and field.terrain.anchors.has(tour.goal) else tour.nearest_pin()
	if focus<items.size() and not items[focus].get("disabled",false):
		return items[focus].get("at",run.v.at)
	return run.v.at

func can_route(at:String)->bool:
	if tour.active:return field.terrain.anchors.has(at)
	if mode!="play" or board_active or run.v.remote:return false
	if not atlas[run.v.map-1].points.has(at):return false
	return at==run.v.at or action_at(at)>=0

func action_at(at:String)->int:
	# 井边取巾、方凳验鞋等可并行的目标，抵达后应选中该处行动。
	for offset in items.size():
		var i=(focus+offset)%items.size()
		if items[i].get("at",run.v.at)==at and not items[i].get("disabled",false):return i
	return -1

func travel(at:String):
	if not can_route(at):return
	if tour.active:
		if browse:toggle_view()
		tour.go(field.map_number,at)
		return
	var target_index=action_at(at)
	if target_index>=0:
		focus=target_index
		keep_visible()
	if field.near(at):
		field.cancel_walk()
		walking=""
		status_message("已到"+point_label(at)+"，选择行动。",1.4)
		return
	if field.destination!=at:audio.play("open")
	field.goto_point(at)
	walking=at
	if field.destination=="":
		walking=""
		status_message("暂时不能从这里过去。请先回到路面。")

func point_label(at:String)->String:
	return atlas[field.map_number-1].points.get(at,{}).get("label",at)

func select_action(id:String):
	if mode!="play" or browse or tour.active or roads.chart or tour.talking:return
	if pager<ink.text_pages.size()-1:
		flip_page(1)
		return
	var a=run.choice(id)
	if a.is_empty():return
	var idx=items.find(a)
	if idx!=-1:
		focus=idx
		keep_visible()
	if a.get("disabled",false):
		audio.play("cancel")
		status_message(str(a.get("tip","条件未齐")))
		return
	if not can_act(a):
		travel(str(a.get("at",run.v.at)))
		return
	var old_s:int=run.s.VAR_SUSPICION
	if not run.commit(id,field.position_data()):return
	var name:String=str(a.label)
	var sfx="confirm"
	for p in [["敲","knock"],["叩","knock"],["拨","lock"],["闩","lock"],["推","lock"],["烟","poison"],["服","poison"],["毒","poison"],["火","flame"],["弩","shot"],["射","shot"],["击","hit"],["针","shot"],["签","paper"],["账","paper"],["走到","step"],["铃","bell"],["拆","hit"],["示弱","soul"]]:
		if p[0] in name:
			sfx=p[1]
			break
	if id.begins_with("move_") or id in ["up","down","left","right","east","west","south","north"]:sfx="step"
	if old_s<81 and run.s.VAR_SUSPICION>=81 or old_s<51 and run.s.VAR_SUSPICION>=51:sfx="alert"
	audio.play(sfx)
	start_screen()

func board_choice(id:String):
	if mode=="play" and board_active:select_action(id)
func board_tip(tip:String):
	hover_tip=tip
func confirm():
	if mode!="play":
		if not menu.is_empty() and not menu[focus].get("disabled",false):command(menu[focus].id)
		return
	if pager<ink.text_pages.size()-1:
		flip_page(1)
	elif board_active and focused_board and board.accept_cell():pass
	elif focus<items.size():select_action(items[focus].id)

func pad_key(e:InputEventJoypadButton)->int:
	return {JOY_BUTTON_A:KEY_ENTER,JOY_BUTTON_X:KEY_SPACE,JOY_BUTTON_Y:KEY_TAB,JOY_BUTTON_B:KEY_ESCAPE,JOY_BUTTON_START:KEY_ESCAPE,JOY_BUTTON_DPAD_LEFT:KEY_LEFT,JOY_BUTTON_DPAD_RIGHT:KEY_RIGHT,JOY_BUTTON_DPAD_UP:KEY_UP,JOY_BUTTON_DPAD_DOWN:KEY_DOWN,JOY_BUTTON_LEFT_SHOULDER:KEY_Q,JOY_BUTTON_RIGHT_SHOULDER:KEY_R}.get(e.button_index,0)

func _input(e:InputEvent):
	if not enabled or leaving:return
	if mode in ["play","tour"] and _tour_input(e):
		get_viewport().set_input_as_handled()
		return
	if e is InputEventMouseMotion:
		var hit=ink.hit_at(e.position)
		ink.hot=hit
		if hit.begins_with("select:"):
			focus=int(hit.get_slice(":",1))
			focus_list()
		elif mode!="play":
			for i in menu.size():
				if menu[i].id==hit:focus=i
		ink.queue_redraw()
		return
	if e is InputEventMouseButton:
		if not e.pressed:return
		if e.button_index==MOUSE_BUTTON_RIGHT:back()
		elif e.button_index==MOUSE_BUTTON_WHEEL_UP and not (mode=="play" and browse):scroll_choices(-1)
		elif e.button_index==MOUSE_BUTTON_WHEEL_DOWN and not (mode=="play" and browse):scroll_choices(1)
		elif e.button_index==MOUSE_BUTTON_LEFT:
			var hit:String=ink.hit_at(e.position)
			if hit!="":
				command(hit)
				get_viewport().set_input_as_handled()
		return
	var key:=0
	if e is InputEventKey and e.pressed and not e.echo:key=e.keycode
	elif e is InputEventJoypadButton and e.pressed:key=pad_key(e)
	else:return
	if key==KEY_F11:command("full")
	elif key==KEY_ESCAPE:back()
	elif mode!="play":
		match key:
			KEY_TAB,KEY_L,KEY_I:
				if mode in ["history","ledger","details"]:back()
			KEY_UP,KEY_W:move_focus(-1)
			KEY_DOWN,KEY_S:move_focus(1)
			KEY_LEFT,KEY_Q,KEY_PAGEUP:scroll_choices(-1)
			KEY_RIGHT,KEY_R,KEY_PAGEDOWN:scroll_choices(1)
			KEY_ENTER,KEY_KP_ENTER,KEY_SPACE,KEY_E:confirm()
			KEY_K:
				if mode=="ledger" and run.s.get("facts",{}).has("看窑铁牌"):audio.play("knock")
	elif browse:
		if key==KEY_B:toggle_view()
		elif key==KEY_M:command("mapstyle")
		elif key==KEY_G:travel(current_target())
	elif key in [KEY_ENTER,KEY_KP_ENTER,KEY_E]:confirm()
	elif key in [KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT,KEY_SPACE] or (board_active and key in [KEY_W,KEY_A,KEY_S,KEY_D]):
		var direction={KEY_UP:"up",KEY_DOWN:"down",KEY_LEFT:"left",KEY_RIGHT:"right",KEY_SPACE:"wait",KEY_W:"up",KEY_S:"down",KEY_A:"left",KEY_D:"right"}[key]
		var keys=run.v.get("keys",{})
		if keys.has(direction):select_action(keys[direction])
		elif direction=="wait":confirm()
		elif board_active and (key in [KEY_W,KEY_A,KEY_S,KEY_D] or Input.is_key_pressed(KEY_SHIFT)):
			var delta={ "up":Vector2i.UP, "down":Vector2i.DOWN, "left":Vector2i.LEFT, "right":Vector2i.RIGHT }[direction]
			focused_board=board.navigate(delta.x,delta.y)
		else:
			move_focus(-1 if direction in ["up","left"] else 1)
	elif key>=KEY_0 and key<=KEY_9:
		var i=first+(key-KEY_1 if key!=KEY_0 else 9)
		if i<items.size() and i<first+limit():select_action(items[i].id)
	else:
		match key:
			KEY_B:toggle_view()
			KEY_TAB:show_menu("ledger")
			KEY_L:show_menu("history")
			KEY_I:show_menu("details")
			KEY_F1:show_menu("help")
			KEY_F5:command("write:1")
			KEY_F9:command("load:1")
			KEY_Q,KEY_PAGEUP:scroll_choices(-1)
			KEY_R,KEY_PAGEDOWN:scroll_choices(1)
			KEY_P:flip_page(-1)
			KEY_G:travel(current_target())
			KEY_Z:move_focus(-1)
			KEY_X:move_focus(1)
	get_viewport().set_input_as_handled()

func _process(dt:float):
	if not enabled or leaving:return
	music.duck=mode not in ["title","ending","play","tour"]
	age+=dt
	toast_time=maxf(0.,toast_time-dt)
	ink.queue_redraw()
	if mode not in ["play","tour"]:return
	roads.visible=can_explore() and not browse
	roads.refresh(dt)
	if roads.chart:return
	theatre=maxf(0.,theatre-dt)
	if auto_time>0:
		auto_time-=dt
		if auto_time<=0 and pager==ink.text_pages.size()-1:
			# 茶棚片尾定时推进，鼠标悬停「略过」不等于选择略过。
			for a in items:
				if not a.get("disabled",false):
					select_action(a.id)
					break
	if mode not in ["play","tour"] or board_active:return
	var d=Vector2.ZERO
	if tour.active or not run.v.remote:
		d=Vector2(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W)))
		if not Input.get_connected_joypads().is_empty():
			var j=Input.get_connected_joypads()[0]
			var stick=Vector2(Input.get_joy_axis(j,JOY_AXIS_LEFT_X),Input.get_joy_axis(j,JOY_AXIS_LEFT_Y))
			if stick.length()>.20:d=stick
	if d.length_squared()>.001:walking=""
	# 只移动地标光圈，人物仍在剧情指定的位置。
	var prev=field.point
	var sprint=Input.is_key_pressed(KEY_SHIFT)
	if tour.active:
		if not browse:tour.drive(d,dt,sprint)
	else:
		var target=walking if walking!="" else current_target()
		field.highlight(run.v.at if run.v.remote else target)
		tour.drive(d,dt,sprint,can_explore() and not browse)
	if walking!="" and field.destination=="":
		if field.near(walking):
			audio.play("open")
			status_message("已抵达 · "+point_label(walking),1.4)
		else:status_message("前路受阻，靠近地标后再试。")
		walking=""
	if field.point.distance_to(prev)>.0001:
		foot_time-=dt
		if foot_time<=0:
			foot_time=.2 if sprint or walking!="" else .32
			audio.play("step")
	else:foot_time=0.

func _notification(code):
	if code==NOTIFICATION_WM_CLOSE_REQUEST and not leaving:finish()
	if code==NOTIFICATION_WM_WINDOW_FOCUS_OUT and mode=="play" and enabled and not qa_mode:show_menu("pause")

func finish(exit_code:int=0):
	leaving=true
	if field and not tour.standalone and run.s.ending.is_empty() and run.fail_msg=="":
		_remember_position()
		run.save("auto")
	if audio:audio.queue_free()
	if music:music.queue_free()
	if field:field.queue_free()
	await get_tree().create_timer(.38).timeout
	get_tree().quit(exit_code)

func make_pages(which:String):
	ledger_rows=[]
	if which=="details":
		var v=run.v
		ledger_rows.append([v.act,v.title+"    /    "+MAPS[v.map-1]+" · "+point_label(v.at)])
		for pair in [["眼前",v.get("goal","")],["现况",v.get("status","")],["刚才",run.s.note]]:
			if str(pair[1])!="":ledger_rows.append(pair)
		if v.has("board"):ledger_rows.append(["格局",v.board.get("legend","")])
		for a in items:
			var prefix="不可选" if a.get("disabled",false) else ("此地" if can_act(a) else point_label(a.get("at",v.at)))
			ledger_rows.append([prefix,a.label+("　"+a.tip if str(a.get("tip",""))!="" else "")])
	elif which=="help":
		ledger_rows=[
			["寻路","WASD 移动，Shift 跑步。点带箭头的选项，或按 G 前往选中行动的地点。B 打开卷轴，M 切换实景，可点选高亮地标。B 或 Esc 返回，抵达后再按 E 确认。"],
			["游历","六处地界可以直接走通。N 看全宗，H 收起标记，M 切换斜视。选中地标后按 Enter 沿路走，WASD 随时接管。F 循路，C 交谈，G 返回主线。"],
			["选择","用鼠标或数字键点选。↑ ↓ 选项，Enter 确认。滚轮或 Q / R 换组选项。长页先翻完对白再作选择。"],
			["棋盘","点亮格或选指令。方向键按机关走格，空格等待一拍。战斗先选落点再出招。手柄方向键、A 确认、B 返回、X 等待。"],
			["药簿","Tab 看物证和战备，L 重读见闻，I 查看当前所有行动的说明。按住 V 查看怀疑读数。51 起留意，81 起重查，任意一笔满百都会提前夺舍。"],
			["存档","行动后自动记录。F5 写入第一格，F9 读取。Esc → 回到节点 → 历次节点可选清晨和试炼，回退会删去后续节点。要留住另一条路，请先手动存档。"],
			["血夜","失手可从当前战斗阶段重试。按 P 查看上一页对白，难辨的行动可用鼠标悬停查看注释。F11 切换全屏。"]]
	elif which=="history":
		for i in range(run.entries.size()-1,-1,-1):ledger_rows.append(run.entries[i])
		if ledger_rows.is_empty():ledger_rows.append(["山道","还没有记下什么。"])
	else:
		var s=run.s
		ledger_rows.append(["行迹",str(run.v.get("act",""))+"　"+str(run.v.get("status",""))+"　"+str(run.v.get("goal",""))])
		var loot=[]
		for k in s.bag:
			if int(s.bag[k])>0:loot.append(str(k)+" ×"+str(s.bag[k]))
		ledger_rows.append(["随身","　".join(loot) if not loot.is_empty() else "布袋里还没装进东西。"])
		var facts=[]
		for k in s.facts:
			var f=s.facts[k]
			if f is bool and not f:continue
			if f is Array or f is Dictionary: continue
			facts.append(str(k)+(" · "+str(f) if f is String else ""))
		ledger_rows.append(["物证","　".join(facts) if not facts.is_empty() else "尚无可核对的证词。"])
		if s.index>=1:
			var ready=[]
			for k in Run.KIT:
				if s[k]:ready.append(Run.KIT[k])
			ledger_rows.append(["战备","　".join(ready) if not ready.is_empty() else "尚未备好。"])
		if s.bag.get("十两汇票存根",0)>0:ledger_rows.append(["存根","青羊渡　粥棚　挑水的娘。十两安家银交驿寄出，谭祥贵作保。"])
		if s.facts.has("看窑铁牌"):ledger_rows.append(["饭号","两轻一重　短　短　长。按 K 重听。"])
		if s.facts.has("黑血碎布"):ledger_rows.append(["窑边","脚箍和残布把押货的谎话撕开了一道口。铁牌已经收好。"])
		if s.facts.has("夺舍手记"):ledger_rows.append(["字帖","手记中仿写的「自领」和存根写的「寄往青羊渡」互相抵触。"])
		for m in run.marks:ledger_rows.append(["疑心",m])
	ink.paginate_ledger(ledger_rows)

func close_overlay():
	mode="play"
	roads.visible=can_explore() and not browse
	focus=clampi(saved_sel,0,maxi(0,items.size()-1))
	first=saved_first
	ink.clear_hits()
	board.visible=board_active
	hover_tip=""
	ink.queue_redraw()

func back():
	audio.play("cancel")
	match mode:
		"title","ending","dead":return
		"tour":
			if browse:toggle_view()
			else:title()
		"play":
			if browse:
				toggle_view()
			elif walking!="":
				field.cancel_walk()
				walking=""
			else:show_menu("pause")
		"pause":close_overlay()
		"overwrite":
			if overlay_origin=="play":close_overlay()
			else:show_menu("save")
		"trail":show_menu("chapters")
		_:
			if overlay_origin=="play":close_overlay()
			else:show_menu(overlay_origin)

func status_message(line:String,duration:=2.4):
	toast=line
	toast_time=duration

func toggle_view():
	if not can_explore() or roads.chart:return
	if not browse and (field.world.lane_name(field.point)!="" or field.world.district(field.point)!=field.map_number):
		roads.toggle_chart()
		return
	browse=not browse
	roads.visible=not browse
	live_map=false
	if browse:ink.prepare_overview()
	ink.clear_hits()
	field.overview(browse,true)
	ink.queue_redraw()
	audio.play("paper")

func command(key:String):
	if leaving:return
	var op=key.get_slice(":",0)
	var arg=key.substr(op.length()+1) if key.length()>op.length() else ""
	match op:
		"action":select_action(arg)
		"select":
			if mode=="play" and arg.is_valid_int() and int(arg)<items.size():select_action(items[int(arg)].id)
		"tour":_tour_start()
		"world":
			if can_explore():roads.toggle_chart()
		"new":
			if slots.has("auto"):show_menu("new")
			else:command("fresh")
		"fresh":
			run.fresh()
			audio.play("open")
			start_screen(true)
		"load":
			if run.resume(arg):
				start_screen(true)
				status_message("主档不可用，已从备份恢复" if run.recovered.has(arg) else "已读入这段旧事")
			else:status_message("这份记录暂时无法读取。")
		"write":
			if mode=="play":_remember_position()
			refresh_slot(arg)
			slot_to_write=arg
			if slots.has(arg):show_menu("overwrite")
			else:command("really")
		"really":
			var success=run.save(slot_to_write)
			if success and mode!="play":close_overlay()
			status_message("已写入存档 "+SLOT[int(slot_to_write)-1] if success else "未能写入，请检查存档目录")
			audio.play("paper")
		"trailpage":
			var page=clampi(trail_page+int(arg),0,ceili(float(run.trail.size())/TRAIL_PAGE)-1)
			if page!=trail_page:
				trail_page=page
				show_menu("trail")
		"before","retry","mark","past":
			var d={}
			match op:
				"before":d=run.before
				"retry":d=run.retry
				"mark":d=run.markers.get(arg,{})
				"past":d=run.past_node(int(arg))
			if not d.is_empty():
				run.retry_from(d)
				start_screen(true)
				if run.write_ok:status_message("回到 "+d.name)
			else:status_message("这处节点暂时无法读取。")
		"resume":close_overlay()
		"back":back()
		"warp":
			if mode=="play":travel(current_target())
		"route":
			if browse:travel(arg)
		"book":show_menu("ledger")
		"prev","next":
			sheet=posmod(sheet+(1 if op=="next" else -1),maxi(1,ink.pages.size()))
			audio.play("paper")
		"flip":flip_page(1)
		"prevtext":flip_page(-1)
		"scroll":scroll_choices(int(arg))
		"bird":toggle_view()
		"mapstyle":
			if mode in ["play","tour"] and browse:
				live_map=not live_map
				ink.clear_hits()
				ink.queue_redraw()
				audio.play("paper")
		"quiet","vol","music","motion","full":
			if op=="vol":volume=clampi(volume+int(arg),0,10)
			elif op=="music":music.volume=clampi(music.volume+int(arg),0,10)
			elif op=="quiet":music.quiet=not music.quiet
			elif op=="motion":low_motion=not low_motion
			else:DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN)
			if "low_motion" in board:board.low_motion=low_motion
			if field:field.low_motion=low_motion
			audio.volume(0. if music.quiet else volume/10.)
			prefs()
			if mode=="settings":
				var i=focus
				show_menu("settings")
				focus=i
		"title":
			if mode=="pause" and not run.save("auto"):
				status_message("自动存档失败，已保留当前进度。请检查存档目录。")
			else:title()
		"exit":finish()
		_:show_menu(op)
	if op not in ["action","select","exit","warp","route","prev","next","scroll","back","flip","bird","prevtext"]:audio.play("move")
	ink.queue_redraw()

func can_explore() -> bool:
	return mode=="tour" or (mode=="play" and not board_active and not run.v.get("remote",false) and auto_time<=0.)

func _tour_start() -> void:
	# Entering directly from the title never calls Run.fresh or Run.save.
	mode="tour"
	board_active=false
	ink.clear_hits()
	browse=false
	live_map=false
	walking=""
	field=load("res://world/field.gd").new()
	add_child(field)
	field.low_motion=low_motion
	field.enter_map(1,"A")
	field.set_stage("A",[],"晨","")
	tour.bind(field)
	roads.show()
	audio.stage(1,"晨")
	music.cue("jade")
	ink.daylight=true

func _remember_position() -> void:
	if tour.standalone:return
	run.excursion=tour.snapshot()
	if not tour.active:run.last_position=field.position_data()

func _leave_story() -> void:
	if mode!="play":return
	run.last_position=field.position_data()
	tour.story_pin=current_target()
	walking=""
	ink.clear_hits()
	theatre=0.

func _resume_story() -> void:
	if mode!="play":return
	run.excursion={}
	run.last_position=field.position_data()
	var v=run.v
	field.set_stage(v.at,v.get("cast",[]),v.get("fx",""),v.get("cue",""))
	field.highlight(current_target())
	ink.set_text(v)
	ink.clear_hits()
	audio.stage(v.map,v.get("fx",""))
	audio.play("open")
	music.cue("blood" if v.act=="第四幕" else ("kiln" if v.act in ["第二幕","第三幕"] or v.get("fx","")=="夜" else "jade"))
	roads.show_note("已回主线　"+point_label(tour.story_pin))

func _crossing(region:int,light:String) -> void:
	ink.daylight=region in [1,2,4] and light!="夜"
	ink.clear_hits()
	audio.stage(region,light)
	music.cue("blood" if region==6 else ("kiln" if region in [3,5] else "jade"))
	if mode=="play":_remember_position()

func _tour_input(e:InputEvent) -> bool:
	if not can_explore():return false
	if e is InputEventMouse:
		if browse:return false
		if roads.mouse(e):return true
		if tour.active:
			if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_RIGHT:back()
			return true
		return false
	var k:=0
	if e is InputEventKey and e.pressed and not e.echo:k=e.keycode
	elif e is InputEventJoypadButton and e.pressed:k=pad_key(e)
	else:return false
	if k==KEY_F11:return false
	if k==KEY_N and browse:toggle_view()
	if not browse and roads.key(k):
		if tour.talking:walking=""
		return true
	if not tour.active:return false
	match k:
		KEY_ESCAPE:back()
		KEY_B:toggle_view()
		KEY_M:
			if browse:command("mapstyle")
		KEY_G:
			if browse:toggle_view()
			tour.home()
		KEY_F5:
			if mode=="play":command("write:1")
		KEY_F9:
			if mode=="play":command("load:1")
		KEY_F1:
			if mode=="play":show_menu("help")
	return true

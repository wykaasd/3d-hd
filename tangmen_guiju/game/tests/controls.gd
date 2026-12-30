extends Node
## 通过窗口的输入队列回归键鼠操作。每轮使用独立的临时档位。
var g
var trouble=[]
var total=0
func key(k:int):
	for b in [true,false]:
		var ev=InputEventKey.new()
		ev.keycode=k
		ev.pressed=b
		get_viewport().push_input(ev,true)
	await frame()
func click(p:Vector2):
	var motion=InputEventMouseMotion.new()
	motion.position=p
	motion.global_position=p
	get_viewport().push_input(motion,true)
	for down in [true,false]:
		var ev=InputEventMouseButton.new()
		ev.pressed=down
		ev.button_index=MOUSE_BUTTON_LEFT
		ev.position=p
		ev.global_position=p
		get_viewport().push_input(ev,true)
	await frame()
func frame():
	await get_tree().process_frame
	await get_tree().process_frame
func check(ok:bool,flag:String):
	total+=1
	if not ok:
		trouble.append(flag)
		print("INPUT FAIL ",flag," ",g.mode," ",g.run.v.get("title",""))
func press(goal:String):
	for entry in g.ink.hits:
		if entry[1]==goal:
			await click(entry[0].get_center())
			return
	check(false,"missing "+goal)

func go(host):
	g=host
	var path=OS.get_environment("TANG_TEST_DIR")
	g.run.root="user://input_"+str(Time.get_ticks_usec())+"/"
	g.title()
	await frame()
	check(g.mode=="title","title")
	if not path.is_empty():get_viewport().get_texture().get_image().save_png(path.path_join("new_game.png"))
	await press("settings")
	check(g.mode=="settings","settings")
	await press("quiet")
	check(g.music.quiet,"mute")
	await press("quiet")
	await press("motion")
	check(g.low_motion and g.board.low_motion,"reduce")
	await press("motion")
	await key(KEY_ESCAPE)
	await press("new")
	check(g.mode=="play" and g.run.s.turn==0,"start")
	await key(KEY_I)
	check(g.mode=="details" and g.ink.pages.size()>0,"details")
	await key(KEY_I)
	await key(KEY_TAB)
	check(g.mode=="ledger","ledger")
	await key(KEY_ESCAPE)
	await key(KEY_B)
	check(g.browse and not g.live_map,"overview")
	if not path.is_empty():get_viewport().get_texture().get_image().save_png(path.path_join("scroll.png"))
	await key(KEY_M)
	check(g.browse and g.live_map and g.run.s.turn==0,"real_map")
	if not path.is_empty():get_viewport().get_texture().get_image().save_png(path.path_join("real_map.png"))
	await press("mapstyle")
	check(g.browse and not g.live_map,"back_to_scroll")
	await key(KEY_E)
	await key(KEY_1)
	check(g.browse and g.run.s.turn==0,"overview_no_commit")
	g.command("route:B")
	check(g.walking=="" and not g.can_route("B"),"overview_locked")
	await key(KEY_B)
	await press("select:0")
	check(g.run.s.turn==1,"read")
	await key(KEY_F5)
	check(not g.run.read_slot("1").is_empty(),"save")
	await key(KEY_1)
	check(g.run.s.turn==2,"advance")
	await key(KEY_F5)
	check(g.mode=="overwrite" and g.run.read_slot("1").data.s.turn==1,"overwrite_guard")
	await key(KEY_ESCAPE)
	check(g.mode=="play" and g.run.s.turn==2,"cancel_overwrite")
	await key(KEY_F9)
	check(g.run.s.turn==1,"reload")
	await key(KEY_E)
	await key(KEY_B)
	var aim=g.field.terrain.target("B")
	var pin=g.ink.map_position(aim)
	check(g.ink.hit_at(pin)=="route:B","scroll_marker")
	await click(pin)
	check(g.browse and g.walking=="B","overview_route")
	if not path.is_empty():get_viewport().get_texture().get_image().save_png(path.path_join("scroll_route.png"))
	await key(KEY_M)
	var live_pin=g.ink.map_position(aim)
	check(g.live_map and g.ink.hit_at(live_pin)=="route:B" and g.walking=="B","real_marker")
	await click(live_pin)
	check(g.browse and g.walking=="B" and g.run.s.turn==2,"real_route")
	await key(KEY_ESCAPE)
	check(g.walking=="B" and g.run.s.turn==2,"walk_only")
	for i in 450:
		if g.walking=="":break
		await get_tree().process_frame
	check(g.field.near("B") and g.run.s.turn==2,"arrival")
	await key(KEY_F5)
	await press("really")
	check(g.run.read_slot("1").data.pos==g.field.position_data(),"save_position")
	await key(KEY_F9)
	check(g.run.s.turn==2 and g.field.near("B"),"load_position")
	await key(KEY_ENTER)
	check(g.run.s.turn==3,"manual_confirmation")
	var seq=load("res://opening/replay.gd").new().prologue()
	for i in range(3,19):
		var a=g.run.choice(seq[i])
		if a.is_empty():check(false,"missing step "+str(i));break
		if not g.can_act(a):
			g.select_action(a.id)
			for j in 200:
				if g.field.destination=="":break
				g.field.drive(Vector2.ZERO,.19,true)
		g.pager=g.ink.text_pages.size()-1
		g.select_action(a.id)
	await frame()
	check(g.board_active and g.run.s.turn==19,"bamboo")
	var n=g.run.s.turn
	await key(KEY_D)
	var selected=g.focused_board
	await key(KEY_X)
	check(selected and not g.focused_board and g.hover_tip=="" and g.run.s.turn==n,"grid_to_action")
	for p in g.board._links:
		if g.board._links[p].get("id","")!="cast3":continue
		await click(g.board.position+g.board._plot.position+(Vector2(p)+Vector2(.5,.5))*g.board._step)
		break
	check(g.run.s.turn==n+1,"grid_click")
	await key(KEY_RIGHT)
	check(g.run.s.turn==n+2,"grid_right")
	await key(KEY_ESCAPE)
	await press("settings")
	await press("motion")
	await key(KEY_ESCAPE)
	await key(KEY_ESCAPE)
	check(g.mode=="play" and g.board.visible and g.board.low_motion and g.field.low_motion,"resume")
	await key(KEY_L)
	check(g.mode=="history" and g.ink.pages.size()>1,"history")
	await key(KEY_RIGHT)
	check(g.sheet==1,"page")
	await key(KEY_L)
	await key(KEY_ESCAPE)
	await press("title")
	await press("load:auto")
	check(g.mode=="play" and g.run.s.turn==n+2 and g.board_active,"resume_auto")
	await key(KEY_ESCAPE)
	await press("chapters")
	await press("trail")
	await press("past:0")
	check(g.mode=="play" and g.run.s.turn==0 and g.field.near("A"),"past_node")
	check(g.run.read_slot("1").data.s.turn==2,"manual_survives_rewind")
	print("INPUT ",total," errors ",trouble)
	g.finish(0 if trouble.is_empty() else 1)

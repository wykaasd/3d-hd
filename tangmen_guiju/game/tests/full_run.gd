extends Node
# 从操作菜单中的 id 逐步重放。仅在显式传入 --verify --campaign 时运行，与玩家存档分目录。
var g
var r
var path_to=""
var on_gpu=false
var os_args=OS.get_cmdline_user_args()
var stepno:=0
var walks:=0
var boards:=0
var visited={}
var saves:=0
var branch:="A"
var alerts=[]
var seen={}
var max_sheet=0
var actions_total=0
var graph:Dictionary={}
var missing=[]
var longtips=[]
var logs=[]
var trace=[]
var autos=0
var checkpoints={}
var scenes={}
var fail=false
var overs=0
var widest=0
var wait_steps=0

func image_at(tag:String):
	if not on_gpu:return
	g.theatre=0.0
	g.toast_time=0.
	await get_tree().process_frame
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(path_to.path_join(tag+".png"))

func error(msg):
	print("INTEGRATION FAILURE ",branch," ",stepno," ",msg)
	fail=true

func check_keys():
	var available=g.items.filter(func(a):return not a.get("disabled",false))
	if available.is_empty():error("NO BUTTON "+str(r.v.title))
	var info=r.v
	var board=info.get("board",{})
	var ids:={}
	for a in info.actions:
		var at=a.get("at",info.at)
		if not g.atlas[info.map-1].points.has(at):error("MAP "+str(info.map)+"/"+str(at))
		if ids.has(a.id):error("DUP "+a.id)
		ids[a.id]=false
		if a.get("hidden",false):continue
		var row=info.title+" / "+a.label
		if g.ink.tw(a.label,16)>432 and not row in missing:missing.append(row)
		if str(a.get("tip","")).length()>(108 if g.large() else 52) and not row in longtips:longtips.append(row)
	for c in board.get("cells",[]):
		if c.has("id") and c.id!="":ids[c.id]=true
	for a in info.actions:
		if a.get("hidden",false) and not a.get("disabled",false) and not ids[a.id]:error("HIDDEN "+a.id)
	if g.ink.stat.size()>(3 if g.large() else 1) or g.ink.goals.size()>(2 if g.large() else 1):
		overs+=1
		g.show_menu("details")
		if g.ink.pages.is_empty():error("DETAILS")
		g.back()
	widest=maxi(widest,info.actions.size())
	max_sheet=maxi(max_sheet,g.ink.text_pages.size())

func hit(id:String)->void:
	if fail:return
	var v:Dictionary=r.v
	var a:Dictionary=r.choice(id)
	if g.mode!="play" or a.is_empty() or a.get("disabled",false):
		error(["ACTION",id,g.mode,v.get("title",""),r.s.local.get("phase",""),r.s.get("note",""),g.items.map(func(q):return q.id)])
		return
	check_keys()
	if fail:return
	if g.board_active:boards+=1
	var old=int(r.s.turn)
	trace.append([v.act,v.title,v.map,a.get("at",v.at),v.get("status",""),a.label,r.s.VAR_SUSPICION,r.s.local.get("day",0),v.get("goal",""),v.remote,v.get("speaker","")])
	var scene=v.act+" "+v.title
	if not scenes.has(scene):scenes[scene]=1
	var snapshot=r.snap()
	if stepno%59==0 or (v.get("checkpoint","")!="" and not checkpoints.has(v.checkpoint)):
		checkpoints[v.get("checkpoint","")]=true
		r.testing=false
		r.last_position=g.field.position_data()
		if not r.save("roundtrip"):error("SAVE")
		var old_s=r.s.duplicate(true)
		var old_v=r.v.duplicate(true)
		if not r.resume("roundtrip") or r.s!=old_s or r.v!=old_v:error("ROUNDTRIP "+scene)
		r.testing=true
		saves+=1
		if fail:return
	while g.pager<g.ink.text_pages.size()-1:g.flip_page(1)
	if id=="ledger" and not r.choice("shoe").is_empty():
		g.command("bird")
		g.command("route:I")
		if g.items[g.focus].id!="shoe" or g.current_target()!="I" or r.s.turn!=old:error("WRONG ROUTE CHOICE")
		g.command("route:B")
		g.command("bird")
	if not g.can_act(a):
		g.select_action(id)
		if r.s.turn!=old:error(["PREMATURE",scene]);return
		var at=a.get("at",v.at)
		var name=str(g.field.map_number)+":"+str(at)
		visited[name]=true
		walks+=1
		for i in 155:
			if g.field.destination=="" and g.can_act(a):break
			g.field.drive(Vector2.ZERO,.16,true)
		if not g.can_act(a):
			error(["PATH",name,g.field.position_data(),v.title,id])
			return
	if r.s.turn!=old:error("DOUBLE "+scene);return
	if (stepno%25)==0:
		var unknown:bool=r.commit("__illegal__",[])
		if unknown or r.s.turn!=old:error("FORGED");return
	if id=="tea0":
		# 即使光标留在「略过」，自动续播也只应推到下一页。
		g.focus=1
		g._process(4.)
		if r.choice("tea1").is_empty():error("TEA AUTO SKIP")
	else:g.select_action(id)
	stepno+=1
	if r.s.turn!=old+1 or g.mode=="dead":
		error(["FAILED",id,v.title,r.fail_msg,r.s.note, r.s.VAR_SUSPICION])
	if stepno%150==0:print("POINT ",branch," ",stepno," ",scene)
	if not r.s.ending.is_empty():return
	if r.v.get("checkpoint","")!="":
		logs.append([r.s.turn,r.v.act,r.v.checkpoint,r.s.VAR_SUSPICION,r.s.VAR_TRUST_GU,r.s.VAR_KARMA_TAN])

func act_route(keys:Array):
	var previous=""
	for id in keys:
		if fail:return
		var phase=r.s.local.get("phase",r.s.local.get("mode",""))
		if on_gpu and not r.v.is_empty():
			var act=r.v.act
			var label=act+"_"+str(r.v.map)+"_"+("board" if g.board_active else "story")
			if phase in ["pool","duel","mind","path","study","trial","enter","plan","office","rain","results","all","attack"]:label=phase
			if not seen.has(label):
				seen[label]=true
				await image_at("route_"+branch+"_"+label)
		if stepno%40==0:await get_tree().process_frame
		hit(str(id))
		previous=id

func check_trail():
	var dawns:=[]
	var previous:=-1
	var target:=-1
	for i in r.trail.size():
		var data=r.past_node(i)
		if data.is_empty() or data.s.turn<=previous:
			error(["BAD NODE",i])
			return
		previous=data.s.turn
		if data.s.index==1 and data.s.local.phase=="dawn":
			dawns.append(data.s.local.day)
			if data.s.local.day==16:target=i
	if dawns!=range(3,31) or target<0:
		error(["CALENDAR",dawns])
		return
	g.show_menu("pause")
	g.command("chapters")
	g.command("trail")
	while not g.menu.any(func(a):return a.id=="past:"+str(target)):
		var old_page=g.trail_page
		g.scroll_choices(1)
		if old_page==g.trail_page:
			error("PAST NODE UNREACHABLE")
			return
	g.command("past:"+str(target))
	if g.mode!="play" or r.s.local.day!=16 or r.retry.s!=r.s or r.trail.size()!=target+1 or r.markers.has("赴约"):
		error("PAST NODE REWIND")
	g.show_menu("ledger")
	if g.ink.pages.is_empty():error("EMPTY LEDGER")
	g.back()

func go(game):
	g=game
	r=g.run
	path_to=OS.get_environment("TANG_TEST_DIR")
	if path_to.is_empty():path_to=ProjectSettings.globalize_path("user://review")
	DirAccess.make_dir_recursive_absolute(path_to)
	on_gpu=DisplayServer.get_name()!="headless"
	r.root="user://integration/"
	r.testing=true
	var routes=["A","B","C","D"]
	if on_gpu:routes=["A"]
	for opt in os_args:
		if opt.begins_with("--line="):routes=[opt.substr(7)]
	var O=load("res://opening/replay.gd").new()
	var M=load("res://middle/replay.gd")
	var F=load("res://finale/replay.gd")
	for b in routes:
		branch=b
		logs=[]
		trace=[]
		var begin=stepno
		g.command("fresh")
		if "--middle" in os_args:
			# 独测中篇从第零步开始，勿把占位序章也记成第零步的可用节点。
			r.trail.clear()
			r.markers.clear()
			r.s.VAR_SUSPICION=20;r.s.VAR_KARMA_TAN=2;r.s.VAR_TRUST_GU=35
			r.s.bag={"十两汇票存根":1};r.s.index=1;r.s.local={}
			r.parts[1].apply(r.s,"_start");r.update_view();r.checkpoint(true)
			g.start_screen(true)
		else:
			var early=O.campaign()
			await act_route(early)
			if fail:break
			if r.s.index!=1 or r.s.VAR_SUSPICION!=20 or r.s.VAR_KARMA_TAN!=2 or r.s.VAR_TRUST_GU!=35:
				error(["EARLY HANDOFF",r.s.index,r.s.VAR_SUSPICION,r.s.VAR_KARMA_TAN,r.s.VAR_TRUST_GU,r.s.bag]);break
		var mid=M.route("C" if b=="D" else b)
		await act_route(mid)
		if fail:break
		var sm:Dictionary=r.s
		print("DOOR ",b," ",sm.VAR_SUSPICION," ",sm.VAR_TRUST_GU," ",sm.VAR_KARMA_TAN," ",sm.FLAG_ROUTE_ALLY," ",sm.rescued)
		if sm.index!=2 or sm.VAR_SUSPICION!={"A":77,"B":69,"C":0,"D":0}[b] or sm.VAR_TRUST_GU!={"A":50,"B":40,"C":30,"D":30}[b] or sm.FLAG_ROUTE_ALLY!=(b=="A") or sm.rescued!=(b=="B") or not sm.ITEM_CULT_TALISMAN:
			error("MID HANDOFF "+r.v.title);break
		var end=F.actions(r.s,b!="D")
		if end.is_empty():error("EMPTY FINALE");break
		await act_route(end)
		if fail:break
		if g.mode!="ending" or r.s.ending!=("孤身苟道" if b=="D" else "仙凡殊途") or r.s.cage_saved!=(b=="C"):
			error(["ENDING",g.mode,r.s.ending,r.s.cage_saved]);break
		if not r.markers.has_all(["抉择","赴约","第四幕","第五幕"]):error(["CHECKPOINTS",r.markers.keys()]);break
		await image_at("ending_"+b)
		graph[b]={"steps":stepno-begin,"ending":r.s.ending,"cage":r.s.cage_saved,"rescued":r.s.rescued,"marks":r.markers.keys(),"events":logs}
		var f=FileAccess.open(path_to.path_join("steps_"+b+".json"),FileAccess.WRITE)
		f.store_string(JSON.stringify(trace))
		f.close()
		print("END ",b," ",r.s.ending," ",stepno-begin," ",r.markers.keys())
		g.command("mark:赴约")
		if r.s.index!=2 or r.s.ending!="" or not r.s.ITEM_CULT_TALISMAN:error("REWIND")
		check_trail()
		g.command("mark:抉择")
		if r.s.index!=1 or r.s.VAR_TRUST_GU!=35 or not r.choice("hide").has("label"):error("BRANCH REWIND")
		if fail:break
	var result={"routes":graph,"failed":fail,"inputs":stepno,"walks":walks,"places":visited.size(),"boardSteps":boards,"saveChecks":saves,"scenes":scenes.size(),"longActions":missing,"longTips":longtips,"longStatus":overs,"peakOptions":widest,"peakPages":max_sheet}
	print("FULL ",not fail," ",stepno," ",walks," ",boards," ",saves," ",scenes.size()," ",missing.size()," ",longtips.size()," ",overs)
	var dest=path_to.path_join(("gpu" if on_gpu else "shell")+("_provisional" if "--middle" in os_args else "_full")+".json")
	var file=FileAccess.open(dest,FileAccess.WRITE)
	file.store_string(JSON.stringify(result,"  "))
	file.close()
	r.testing=true
	g.finish(1 if fail else 0)

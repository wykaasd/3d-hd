extends SceneTree
## 只从新档起步。沿主控、物理地图和三个章节的公开接口验交接，禁用真实存档写盘。
const Run = preload("res://core/run.gd")
const Field = preload("res://world/field.gd")
const Board = preload("res://ui/board.gd")
const First = preload("res://opening/replay.gd")
const Middle = preload("replay.gd")
const Last = preload("res://finale/replay.gd")
const START = {"doses":["full","full","half","half","half","half","half"],"favors":3}
var fail:=false
var actions:=0
var moves:=0
var checks:=0
var boards:=0
var seen:Dictionary={}
var field
var board
var ink
var wide:=false
var board_active:=false
var overflow:Dictionary={}
var pages:=0

func large() -> bool:
	return wide

func audit_ui(run,v:Dictionary) -> void:
	var visible:Array=run.visible_actions()
	board_active=v.has("board")
	wide=board_active or visible.size()>5 or str(v.get("status","")).length()>45 or (v.get("remote",false) and visible.size()>3)
	ink.set_text(v)
	pages=maxi(pages,ink.text_pages.size())
	if ink.stat.size()>(3 if wide else 1):overflow[v.status]="status"
	if ink.goals.size()>(2 if wide else 1):overflow[v.goal]="goal"
	for a in visible:
		if ink.tw(a.label,16)>432:overflow[a.label]="label"
		var tip:String=a.get("tip","")
		if tip.length()>(108 if wide else 52):overflow[tip]="tip"

func _initialize() -> void:
	call_deferred("test_all")

func ensure(ok:bool,message:String) -> bool:
	if not ok and not fail:
		push_error(message)
		fail=true
	return ok

func through(run,ids:Array) -> bool:
	for key in ids:
		var v:Dictionary=run.v
		if not ensure(not v.is_empty(),"empty view before "+key):return false
		var option:Dictionary=run.choice(key)
		if not ensure(not option.is_empty() and not option.get("disabled",false),"invalid %s / %s after %d, menu: %s"%[v.title,key,actions,v.actions]):return false
		if field.map_number!=v.map: field.enter_map(v.map,v.get("spawn","A"))
		field.set_stage(v.at,v.get("cast",[]),v.get("fx",""),v.get("cue",""))
		if run.s.index==1:
			audit_ui(run,v)
			if v.has("board"):
				board.present(v.board,v.actions)
				boards+=1
			if v.has("checkpoint") or run.s.turn%41==0:
				var record:Dictionary=bytes_to_var(var_to_bytes(run.snap()))
				if not ensure(run.rewind(record) and run.v==v,"checkpoint view changed at "+v.title):return false
				checks+=1
		if not v.remote:
			var target:String=option.get("at",v.at)
			if not ensure(field.terrain.anchors.has(target),"no anchor "+target):return false
			if not field.near(target):
				field.goto_point(target)
				var frames:=0
				while not field.way.is_empty() and frames<640:
					field.drive(Vector2.ZERO,.10,false)
					frames+=1
				if not ensure(field.near(target),"unreachable %s / %s from %s" % [v.map,target,field.position_data()]):return false
				moves+=1
			if run.s.index==1:
				if not seen.has(v.map):seen[v.map]=[]
				if not target in seen[v.map]:seen[v.map].append(target)
		if not ensure(run.commit(key,field.position_data()),"rejected "+key):return false
		if not ensure(run.fail_msg=="" and run.s.VAR_SUSPICION<100,"failed at "+v.title+" "+run.fail_msg):return false
		actions+=1
	return true

func complete(branch:String,save_cage:bool) -> void:
	var run:=Run.new()
	run.testing=true
	run.fresh()
	var start:=START.duplicate(true)
	if branch=="B": start.fort="keep"
	if not through(run,First.new().route(start)):return
	var entry:=[run.s.VAR_SUSPICION,run.s.VAR_TRUST_GU,run.s.VAR_KARMA_TAN]
	if not ensure(run.s.index==1 and entry==[20,35,2],"opening sent %s, wanted [20,35,2]"%str(entry)):return
	var route:=Middle.route(branch)
	if branch in ["A","B"]:
		var coach:=route.find("coach")
		if not ensure(coach>=0,"missing coach"):return
		var side:="armor letter cloth answer finish" if branch=="A" else "umbrella inside right right right right right right turn view1 buy leave armor moss lining answer finish"
		route=route.slice(0,coach)+Middle.split_ids(side)+route.slice(coach)
	if not through(run,route):return
	if not ensure(run.s.facts.has("七碗试药") and run.s.facts.get("裂甲回信","")=={"A":"空心镖壳","B":"夜白苔","C":""}[branch],"lost chapter history"):return
	if not ensure(run.s.index==2 and run.v.act=="第四幕" and run.s.facts["中篇日账"].size()==28 and run.markers.has("抉择") and run.markers.has("赴约"),"missing transition or markers"):return
	var snapshot:Dictionary=run.markers["抉择"]
	if not ensure(snapshot.s.local.phase=="decision" and not snapshot.s.facts.has("二幕选边"),"fork recorded too late"):return
	if not ensure(run.s.FLAG_ROUTE_ALLY==(branch=="A") and run.s.rescued==(branch=="B") and not run.s.cage_saved,"bad Gu handoff"):return
	var receipt:Dictionary=run.s.facts["赴约"]
	var inputs:Array=Last.actions(run.s,save_cage)
	if not ensure(inputs.size()>0,"no final inputs"):return
	var roll:=inputs.find("skip_credits")
	if not ensure(roll>=0,"no credits in replay") or not through(run,inputs.slice(0,roll)):return
	var bag:Dictionary=run.s.bag.duplicate(true)
	if not through(run,["credits","next_leaf"]):return
	if not ensure(run.v.title=="七碗试药" and "药印 5" in run.v.text,"lost dose history"):return
	if not through(run,["next_leaf"]):return
	if branch in ["A","B"] and not ensure(("镖壳" if branch=="A" else "白苔") in run.v.text,"missing armor ending"):return
	if not through(run,["next_leaf"]):return
	if not ensure(run.v.title=="出蜀行囊" and run.s.bag==bag,"ending inventory changed"):return
	if not through(run,inputs.slice(roll)):return
	var ending := "孤身苟道" if branch=="C" and not save_cage else "仙凡殊途"
	if not ensure(run.s.ending==ending and run.s.cage_saved==(branch=="C" and save_cage),"unexpected ending "+run.s.ending):return
	print("core / ",branch," ",receipt["顾"],", S/T/K ",receipt.S,"/",receipt.T,"/",receipt.K," → ",run.s.ending," (cage ",run.s.cage_saved,")")
	run.retry_from(snapshot)
	if not ensure(run.s.index==1 and not run.choice("tell").is_empty() and not run.choice("hide").is_empty() and not run.s.rescued and not run.s.ITEM_CULT_TALISMAN,"bad retry state"):return

func test_all() -> void:
	ink=load("res://ui/ink.gd").new()
	ink.host=self
	ink._ready()
	field=Field.new()
	root.add_child(field)
	board=Board.new()
	board.size=Vector2(990,630)
	root.add_child(board)
	for branch in ["A","B","C"]:
		if not fail:complete(branch,true)
	if not fail:complete("C",false)
	ink.free()
	print("middle UI: max pages=",pages," overflows=",overflow.size()," ",overflow)
	ensure(pages>0,"no dialogue pages measured")
	ensure(overflow.is_empty(),"chapter UI text exceeded the host panel")
	board.free()
	field.free()
	print("middle / core ", "FAIL" if fail else "PASS"," commits=",actions," walks=",moves," boards=",boards," snapshots=",checks," POIs=",seen)
	quit(1 if fail else 0)

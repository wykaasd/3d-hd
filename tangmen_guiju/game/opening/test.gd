extends SceneTree
const Game = preload("res://opening/module.gd")
const Replay = preload("res://opening/replay.gd")
const ANCHORS := {1:"ABCDEFGHIJKLM",2:"ABCDEFGHIJKLMNO",4:"ABCDEFGHIJKLMN"}
var game = Game.new()
var scripts = Replay.new()
var inputs := 0
var seen := {}
var ok := true
var most := 0
var choices_seen:={}
var checkpoint:={}
var clicks:={}
var active_boards:=0
var forked:=0

func initial() -> Dictionary:
	var s := {"local":{},"facts":{},"bag":{},"VAR_SUSPICION":0,"VAR_TRUST_GU":-20,
		"VAR_KARMA_TAN":0,"FLAG_ROUTE_ALLY":false,"note":"","failed":"","next":false,
		"rescued":false,"cage_saved":false,"ending":""}
	for item in ["ITEM_POISON_MELT","ITEM_POISON_SWAP","ITEM_POISON_YANG","ITEM_MECH_TRAP","ITEM_MECH_NEEDLE","STATE_CHANGCHUN_LV4","ITEM_CULT_TALISMAN"]:
		s[item]=false
	game.apply(s,"_start")
	return s

func require(value: bool, reason: String) -> bool:
	if not value and ok:
		ok=false
		printerr("FAIL: ",reason)
	return value

func inspect_view(s: Dictionary, id: String) -> bool:
	var original := JSON.stringify(s)
	var v: Dictionary=game.view(s)
	var phase: String=s.local.phase
	if not require(not v.is_empty(),phase+" empty view"):
		return false
	if not require(original==JSON.stringify(s),phase+" view modified state"):
		return false
	seen[phase]=true
	if phase=="p.valley" and not require(v.get("fx","")=="暮","arrival in evening light"): return false
	if phase=="p.lock" and not require(v.get("fx","")=="夜","night after the gate closes"): return false
	if not require(v.act in ["序章","第一幕"] and ANCHORS.has(v.map) and v.at.length()==1 and ANCHORS[v.map].contains(v.at),phase+" invalid map/at"):
		return false
	var names := {}
	var hidden:=[]
	var visible := 0
	if not require(v.title!="" and v.goal!="" and v.text!="" and v.speaker in ["","唐明伟","三师弟","顾嘉诚","谭祥贵","残魂"],phase+" metadata "+str(v)): return false
	if not require(v.get("fx","") in ["","毒","火","魂","夜","雨","血","晨","暮"] and v.get("cue","") in ["","汗","！","怒","……","？"],phase+" cue/fx"): return false
	if not checkpoint.has(phase):
		checkpoint[phase]=s.duplicate(true)
	for action in v.actions:
		if not require(not names.has(action.id) and action.id!="" and action.label!="",phase+" duplicate or empty action "+str(action)):
			return false
		names[action.id]=not action.get("disabled",false)
		if action.get("hidden",false) and names[action.id]: hidden.append(action.id)
		if names[action.id]:
			var code: String=phase+"::"+action.id
			if not choices_seen.has(code): choices_seen[code]=s.duplicate(true)
			if id==action.id: clicks[code]=true
		if not action.get("hidden",false) and names[action.id]:
			visible+=1
		if not require(ANCHORS[v.map].contains(action.get("at",v.at)),phase+" invalid action.at"):
			return false
	most=maxi(most,visible)
	if not require(visible>0,phase+" no visible enabled option"):
		return false
	for key in v.get("keys",{}):
		if not require(names.has(v["keys"][key]),phase+" unbound key "+key):
			return false
	if v.has("board"):
		active_boards+=1
		var board: Dictionary=v.board
		var columns: int=board.rows[0].length()
		var occupied := {}
		for row in board.rows:
			if not require(row.length()==columns and columns<=32 and board.rows.size()<=22,phase+" irregular board "+str(board.rows)):
				return false
		for c in board.cells:
			var point := Vector2i(c.x,c.y)
			if not require(c.x>=1 and c.y>=1 and c.x<=columns and c.y<=board.rows.size() and not occupied.has(point),phase+" duplicate or invalid tile "+str(point)):
				return false
			occupied[point]=true
			if not require(board.rows[c.y-1][c.x-1]!=" ",phase+" transparent tile "+str(c)): return false
			hidden.erase(c.get("id",""))
			if not require(not c.has("id") or names.has(c.id),phase+" unbound cell "+str(c)):
				return false
	if not require(hidden.is_empty(),phase+" unbound hidden "+str(hidden)): return false
	return require(names.get(id,false), "%s expected '%s' got %s after %d actions" % [phase,id,str(names.keys()),inputs])

func play(s: Dictionary, actions: Array) -> Dictionary:
	for id in actions:
		if not ok or not inspect_view(s,id): break
		s.note=""
		var p: String=s.local.phase
		var before_k: int=s.VAR_KARMA_TAN
		var before_s: int=s.VAR_SUSPICION
		game.apply(s,id)
		inputs+=1
		if not ok: break
		var target_t: int=35 if s.local.done.has("G07") else (25 if s.local.done.has("G06") else -20)
		var k: int=int(s.local.done.has("T01"))+int(s.local.done.has("T02"))+int(s.local.done.has("T03"))
		if not require(s.VAR_TRUST_GU==target_t and s.VAR_KARMA_TAN==k,p+" relation drift"): break
		if not require(not s.FLAG_ROUTE_ALLY and s.local.level<=3,p+" premature branch or fourth layer"): break
		if not require(before_k==k or (id=="give" and p.begins_with("t.")),p+" repeated kindness"): break
		if not require(before_s==s.VAR_SUSPICION or p in ["r.submit","n.sneak"],p+" unlisted suspicion"): break
		for field in s:
			if field.begins_with("ITEM_") or field.begins_with("STATE_"):
				if not require(not s[field],p+" premature "+field): break
		if s.failed!="": break
	return s

func check_prologue() -> void:
	for extra in [false,true]:
		var s:=play(initial(),scripts.prologue(extra))
		if not ok: return
		require(s.local.phase=="a.dawn" and s.local.day==1,"first morning")
		require(s.VAR_TRUST_GU==-20 and s.VAR_SUSPICION==0 and s.VAR_KARMA_TAN==0 and not s.FLAG_ROUTE_ALLY,"prologue globals")
		require(s.bag=={"十两汇票存根":1} and s.facts.get("门下死蝎",false),"receipt & scorpion")
		require(s.local.pro.spent==[true,true],"both unloaded")
		if extra:
			require(s.local.pro.hits==[1,1] and s.local.pro.tries==3 and s.local.pro.pavilion,"optional branches")
		var old:=JSON.stringify(s)
		for invalid in ["_start","sign","receipt","pin","dawn",""]:
			game.apply(s,invalid)
		require(old==JSON.stringify(s),"stale inputs after check-in")
	if ok: print("P01–P07 OK · two routes, address retries, misfires, both flanks, return paths, receipt")

func check_routes() -> void:
	for o in [{},{"extra":true,"fort":"moss","miss2":2,"miss4":2},{"fort":"skip","favors":0},{"fort":"keep","favors":2},{"extra":true,"fort":"abandon","favors":5}]:
		var path: Array=scripts.route(o)
		var s:=play(initial(),path)
		if not ok: return
		if not require(s.next and s.failed=="" and s.local.phase=="e.end","chapter end"): return
		var expected: Dictionary={"十两汇票存根":1}
		var f: String=o.get("fort","shell")
		if f=="shell": expected["空心镖壳"]=1
		if f=="moss": expected["夜白苔"]=1
		if f=="keep": expected["半枚铜筹"]=1
		require(s.bag==expected,"fort bag "+str(s.bag))
		require(s.facts.get("黑市引路",false)==(f in ["shell","moss","keep"]),"fort unlock")
		require(s.facts.has_all(["引铃砂废封","七封引铃砂","藏票","解寒守密","外堡公差已销","固本汤蚀釉","备饭三份","试铃已验","六罐一碗","诀后缺页","需后文","一影双声","缺右跟","子时循铃","第三层就够"]),"evidence chain")
		require(s.local.fort.is_empty() and s.local.doses.size()==7 and s.local.level==3,"end cleanup")
		var record:Dictionary=s.facts["七碗试药"]
		require(record.doses==s.local.doses and record.mark==s.local.mark and record.body==s.local.body and record.used_powder==s.local.used_powder,"seven doses lost")
		require(s.facts.has("伞骨对齿")==(f in ["shell","moss"]),"stall lock history")
		require(s.VAR_TRUST_GU==35 and s.VAR_SUSPICION==5+10*(o.get("miss2",0)+o.get("miss4",0)),"correct route state")
		print("Route ",o," ",path.size()," actions. Health ",s.local.body," mark ",s.local.mark," S/T/K=",s.VAR_SUSPICION,"/",s.VAR_TRUST_GU,"/",s.VAR_KARMA_TAN," bag ",s.bag)

func _initialize() -> void:
	check_prologue()
	check_routes()
	if ok: check_doses()
	if ok: check_failures()
	if ok: check_lantern()
	if ok: check_forks()
	if ok: check_roundtrips()
	print("opening: ",inputs," inputs / ",seen.size()," views / peak options ",most," / ", "OK" if ok else "FAILED")
	quit(0 if ok else 1)


func repeated(id: String) -> Array:
	return [id,id,id,id,id,id,id]

func check_doses() -> void:
	var variants:=[
		["full",false,12,14,0,1], ["full",true,12,10,0,2],
		["half",true,12,3,28,4], ["purge",true,1,0,63,0],
		["half",false,12,7,28,6]
	]
	for x in variants:
		var o:={"doses":repeated(x[0]),"powder":x[1],"favors":x[5],"fort":"skip","extra":not x[1]}
		var s:=play(initial(),scripts.route(o))
		if not ok:return
		if not require(s.next and s.failed=="" and [s.local.body,s.local.mark,s.VAR_SUSPICION]==x.slice(2,5),"dose "+str(x)):return
		if not require(s.local.used_powder==x[1] and not s.local.powder and s.facts.has("未拆的解毒散")!=x[1],"powder exactly once"):return
		if not require(s.VAR_KARMA_TAN==int((x[5]&1)!=0)+int((x[5]&2)!=0)+int((x[5]&4)!=0),"karma mask "+str(x[5])):return
		if not require(s.local.today.tried.size()==2 and s.local.today.slots.size()==3,"both bowls and counters"):return
		if x[0]=="purge":
			if not require(s.local.lantern.air==0,"zero breath route"):return
		for day in range(1,8):
			for code in ["A02","A03","A04","A05"]:
				if not require(s.local.done.has(code+"_"+str(day)),"missing daily "+code):return
		var previous:=JSON.stringify(s)
		for key in ["morning","use","save","put","give","back","_start"]:
			game.apply(s,key)
		if not require(JSON.stringify(s)==previous,"post-chapter rewards"):return
	print("All full, all half, all purge · powder used/kept, zero breath, three wrist reactions and all 8 favour masks OK")

func check_failures() -> void:
	var d7:=["half","full","purge","full","full","full","purge"]
	var deaths:=[
		[{"doses":repeated("full"),"miss2":10},"D",2,9,4,2],
		[{"doses":repeated("full"),"miss4":10},"C",4,12,8,4],
		[{"doses":d7,"miss2":4,"miss4":5},"J",7,11,5,6]
	]
	for x in deaths:
		var s:=play(initial(),scripts.route(x[0]))
		if not ok:return
		var q: Dictionary=s.local
		if not require(not s.next and s.failed.contains("提前夺舍") and s.VAR_SUSPICION==100,"X01"):return
		if not require(q.phase=="x.end" and [q.death_at,q.day,q.body,q.mark,q.doses.size()]==x.slice(1),"X01 values "+str(x)):return
		if not require(not q.done.has("N05") and not s.facts.has("备饭三份") and not q.has("used_powder"),"events after death"):return
		if q.day==7 and not require(q.powder and q.today.old_s==91 and not q.done.has("A04_7"),"seventh dose fatal ordering"):return
		var old:=JSON.stringify(s)
		for id in ["retreat","morning","full","retry","_start","use","sleep"]:game.apply(s,id)
		if not require(old==JSON.stringify(s),"death irreversible without host rewind"):return
		var v: Dictionary=game.view(s)
		if not require(v.actions.size()==1 and v.actions[0].id=="retreat" and v.at==x[1],"X01 preview"):return
	print("X01 · D/C/J cutoff at 100, no extra rewards, 91→100 on day seven OK")

func check_lantern() -> void:
	var s: Dictionary=checkpoint["n.sneak"].duplicate(true)
	var l: Dictionary=s.local.lantern
	if not require(l.air==2 and l.time==0 and s.local.day==2,"initial breath"):return
	play(s,["brace","brace","brace"])
	if not require(l.time==0 and l.air==2 and l.brace,"brace toggle"):return
	play(s,["up","down","up","down","up","right"])
	if not ok:return
	if not require(s.local.phase=="n.knock" and l.air==1 and l.i==0 and l.time==0 and not l.warn,"failed patrol reset/air"):return
	var risk: int=s.VAR_SUSPICION
	play(s,["retry","exit","enter","up","brace","right","up"])
	if not require(s.local.phase=="n.voices" and l.air==0 and s.VAR_SUSPICION==risk,"breath clears exposure"):return
	var safe: Dictionary=checkpoint["n.sneak"].duplicate(true)
	play(safe,["wait","wait","wait","up","down"])
	if not require(safe.local.lantern.warn==false and safe.local.lantern.i==0,"safe break"):return
	var light: Dictionary=checkpoint["n.sneak"].duplicate(true)
	play(light,["wait","toggle","up","right"])
	if not require(light.local.phase=="n.knock","bright lantern ignores sweep schedule"):return
	print("Lantern · shade/light, backing out, first exposure, breath/exit/retry semantics OK")

func check_forks() -> void:
	# Every new public button on a tested screen is executed at least once.
	# Short retries feed newly discovered buttons back into the work list.
	var pending:=true
	while ok and pending:
		pending=false
		for code in choices_seen.keys():
			if code in clicks: continue
			var origin: Dictionary=choices_seen[code]
			var s: Dictionary=origin.duplicate(true)
			var id: String=code.get_slice("::",1)
			var previous:=JSON.stringify(s)
			game.apply(s,"__absent_in_every_menu__")
			if not require(previous==JSON.stringify(s),"absent button accepted at "+code):return
			play(s,[id])
			if not ok:return
			forked+=1
			pending=true
			if s.next or s.failed!="":continue
			var nxt: Dictionary=game.view(s)
			if not require(nxt.has("actions") and not nxt.actions.is_empty(),"dead button after "+code):return
			var candidates: Array=nxt.actions.filter(func(a):return not a.get("disabled",false) and not a.get("hidden",false))
			if not require(not candidates.is_empty(),"no enabled visible button after "+code):return
			var candidate: String=candidates[0].id
			var register: String=s.local.phase+"::"+candidate
			var existed: bool=clicks.has(register)
			if not inspect_view(s,candidate):return
			if not existed: clicks.erase(register)
			if not require(forked<1600,"unbounded button growth"):return
	if not require(choices_seen.size()==clicks.size(),"unexercised buttons"):return
	print("Coverage · ",clicks.size()," distinct phase/input pairs, ",forked," additional forks, ",active_boards," board checks OK")

func normalized(value):
	if value is Dictionary:
		var result:={}
		for k in value:
			if not require(k is String,"non-string save key "+str(k)):return null
			result[k]=normalized(value[k])
		return result
	if value is Array:
		var result:=[]
		for v in value: result.append(normalized(v))
		return result
	if value is float: return int(value)
	if value==null or value is String or value is int or value is bool: return value
	require(false,"non-serializable local state "+str(value))
	return null

func check_roundtrips() -> void:
	for code in choices_seen:
		var source: Dictionary=choices_seen[code]
		if not require(normalized(source)==source,"state types at "+code):return
		var s: Dictionary=normalized(JSON.parse_string(JSON.stringify(source)))
		if not require(s==source and game.view(s)==game.view(source),"save roundtrip "+code):return
		var original:=source.duplicate(true)
		var id: String=code.get_slice("::",1)
		game.apply(original,id)
		game.apply(s,id)
		if not require(original==s,"continuation after restored "+code):return
	print("JSON · ",choices_seen.size()," saved inputs reproduced next state OK")

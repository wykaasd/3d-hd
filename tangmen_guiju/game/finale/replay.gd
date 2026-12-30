extends RefCounted
## 在终章入口用 actions(run.s, 是否救西笼) 取得纯 action.id 数组。这里只复制输入并回放公开界面。
## 动态演示也可逐步调用 choose(run.s, run.v, ...)；不负责大地图自动移动或越过地标。
const Chapter = preload("res://finale/module.gd")
const T = preload("res://finale/kit.gd")

static func _pool(s: Dictionary, v: Dictionary, save_cage: bool) -> String:
	var l: Dictionary = s.local
	var b: Dictionary = l.b
	if b.panel=="risk": return "accept"
	if b.panel=="cage": return "free" if b.pin else "pin"
	if b.panel!="": return "back"
	if not T.both(s) and save_cage:
		var route := [[12,18,"guard"],[8,18,"guard"],[7,17,"cage"],[10,18,"guard"],[13,17,"guard"],[13,15,"pry"]]
		var row: Array = route[mini(b.turn-1,5)]
		var aim := T.cell(row[0],row[1])
		if b.p!=aim: return T.move_id(aim)
		if b.turn>=6:
			if T.allowed(v,"melt"): return "melt"
			if T.allowed(v,"unhook"): return "unhook"
		return row[2]
	if T.allowed(v,"spring"): return "spring"
	if T.allowed(v,"melt"): return "melt"
	if T.allowed(v,"unhook"): return "unhook"
	if b.trap or b.melt:
		if b.p!=T.cell(16,15): return "move_16_15"
		return "guard"
	if b.turn==1: return "west" if b.p==T.cell(13,18) else "move_13_18"
	if b.p!=T.cell(13,15): return "move_13_15"
	return "pry"

static func _duel(s: Dictionary, v: Dictionary) -> String:
	var b: Dictionary = s.local.b
	if b.panel=="combo": return "left_cut"
	if b.panel=="risk": return "accept"
	if b.panel!="": return "back"
	if b.tab=="gu":
		if T.allowed(v,"spike") and not b.broken: return "spike"
		if T.allowed(v,"shoot"): return "shoot"
		return "brace"
	if T.allowed(v,"needle"): return "needle"
	if b.steps==4:
		if b.p==T.F:
			if s.rescued and b.turn==2: return "move_16_11"
			return "move_15_10"
		var locks := [b.lock_col]
		if b.turn%3==0: locks.append(b.prev_col)
		for target in [T.cell(16,10),T.cell(15,9),T.cell(17,9)]:
			if T.col(target) not in locks and T.allowed(v,T.move_id(target)): return T.move_id(target)
	if b.turn==1 and b.stop==0: return "hold"
	if T.allowed(v,"cut") and b.turn%2==1: return "cut"
	if T.allowed(v,"knife"): return "knife"
	if T.allowed(v,"shoot"): return "shoot"
	return "brace"

static func _mind(s: Dictionary, v: Dictionary, method: String) -> String:
	var b: Dictionary = s.local.b
	match b.panel:
		"ask": return "feign" if b.turn==3 else ("expose" if b.turn==1 and not s.STATE_CHANGCHUN_LV4 else "coax")
		"result": return "pulse"
		"core":
			for pick in [method,"flow","yang","seal","borrow"]:
				if T.allowed(v,pick): return pick
		"invoke": return "finish"
		"borrow": return "bind%d"%b.sort_step
		"miss": return "redo"
	if b.turn==3:
		return "imprint" if b.p==T.cell(16,3) else "move_16_3"
	if s.STATE_CHANGCHUN_LV4: return "double" if not b.locked else "center"
	if b.turn==1: return "root" if b.p==T.cell(14,4) else "move_14_4"
	return "bowl" if b.p==T.cell(18,4) else "move_18_4"

static func choose(s: Dictionary, v: Dictionary, save_cage: bool=true, method: String="auto") -> String:
	if s.local.is_empty() or s.get("ending","")!="" or s.get("failed","")!="": return ""
	var l: Dictionary = s.local
	match l.mode:
		"pool": return _pool(s,v,save_cage)
		"duel": return _duel(s,v)
		"mind": return _mind(s,v,method)
		"key": return "left"
		"leaf": return "join" if l.face else "flip"
		"breathe": return "breath%d"%l.breath
		"rubbing": return "match" if l.angle==2 else "turn"
		"ropes": return "rope%d"%l.signal_i
		"checks": return "close" if l.checks.size()==3 else "tick%d"%l.checks.size()
		"roll": return "skip_credits"
		"path":
			var w: Dictionary = l.walk
			if T.living(s):
				if w.x==6 and not l.dose: return "give" if w.y==4 else "walk_up"
				if w.x==8 and not w.knocked: return "knock" if w.y==4 else "walk_up"
			elif w.x==8 and not w.stone: return "stone" if w.y==4 else "walk_up"
			if w.y!=5: return "walk_down" if w.y==4 else "walk_up"
			return "east_exit" if w.x==13 else "walk_right"
	for a in v.actions:
		if not a.get("disabled",false) and not a.get("hidden",false): return a.id
	return ""

static func actions(start: Dictionary, save_cage: bool=true, method: String="auto") -> Array:
	var s := start.duplicate(true)
	var mod := Chapter.new()
	if s.local.is_empty(): mod.apply(s,"_start")
	var inputs := []
	for i in 330:
		if s.get("ending","")!="": return inputs
		if s.get("failed","")!="": break
		var v := mod.view(s)
		var id := choose(s,v,save_cage,method)
		if not T.allowed(v,id):
			push_error("终章回放第 %d 步 %s / %s 不可用。"%[i+1,v.title,id])
			return []
		inputs.append(id)
		mod.apply(s,id)
	push_error("终章回放未结束。"+str(s.get("failed","")))
	return []

extends RefCounted
## Shared builders. A view only owns fresh dictionaries. No UI state or mutable
## game data is stored on a module instance, including during a partial puzzle.
const ME := "三师弟"
const SHI := "唐明伟"
const TAN := "谭祥贵"
const GU := "顾嘉诚"
const SOUL := "残魂"
const DIG := ["零","一","二","三","四","五","六","七","八","九","十","十一","十二"]
const GOLD := "#FFD681"
const TEAL := "#83E5CD"
const PINK := "#FF9991"
const ICE := "#94D6FF"
const DIM := "#B9B6A6"
const VIOLET := "#D4B4FE"
const DIR := {"up":Vector2i.UP, "right":Vector2i.RIGHT, "down":Vector2i.DOWN, "left":Vector2i.LEFT}
const ARROW := {"up":"北", "right":"东", "down":"南", "left":"西"}
const WIND := ["北","东","南","西"]

func page(q: Dictionary, anchor: String, title: String, who: String, text: String, choices: Dictionary, opts: Dictionary = {}) -> Dictionary:
	var v := {
		"act":"序章" if q.day == 0 else "第一幕", "title":title, "map":q.map,
		"at":anchor, "speaker":who, "text":text, "actions":[],
		"goal":"", "status":"", "cast":[],
	}
	if who in [SHI,TAN,GU]:
		v.cast.append(who)
	v.merge(opts, true)
	if not v.has("fx"):
		if q.watch == "夜":
			v.fx = "夜"
		elif q.watch == "黄昏":
			v.fx = "暮"
		elif q.watch == "清晨":
			v.fx = "晨"
		elif q.map == 1:
			v.fx = "晨"
	if q.day > 0:
		var prefix := "第%s日 · %s" % [DIG[q.day], q.watch]
		v.status = prefix + ("　" + v.status if not v.status.is_empty() else "")
	for key in choices:
		var value = choices[key]
		if value is Dictionary:
			add(v,key,value.label,value)
		elif value is Array:
			add(v,key,value[0],{"tip":value[1]})
		else:
			add(v,key,value)
	return v

func add(v: Dictionary, id: String, label: String, extra: Dictionary = {}) -> void:
	var a := {"id":id, "label":label}
	a.merge(extra, true)
	v.actions.append(a)

func link_key(v: Dictionary, direction: String, action_id: String) -> void:
	if not v.has("keys"):
		v["keys"] = {}
	v["keys"][direction] = action_id

func grid(v: Dictionary, rows: Array, legend: String, origin: Array = []) -> void:
	v.board = {"rows":rows,"legend":legend, "cells":[]}
	if origin.size()==2:
		v.board.origin=origin.duplicate()
	v.remote = true

func tile(v: Dictionary, x: int, y: int, text: String, tint: String = GOLD, id: String = "") -> void:
	var c := {"x":x, "y":y, "text":text, "color":tint}
	if id != "":
		c.id = id
	v.board.cells.append(c)

func walk_options(v: Dictionary, pos: Vector2i, moves: Array, show: bool = true) -> void:
	for dir in moves:
		var dest: Vector2i = pos + DIR[dir]
		add(v,dir,"向%s一步" % ARROW[dir], {"hidden":not show})
		link_key(v,dir,dir)
		tile(v,dest.x,dest.y,ARROW[dir],ICE,dir)

func wait_option(v: Dictionary, label: String = "等一拍") -> void:
	add(v,"wait",label)
	link_key(v,"wait","wait")

func once(q: Dictionary, key: String) -> bool:
	if q.done.has(key):
		return false
	q.done[key]=true
	return true

func record_day(q: Dictionary, event: String) -> void:
	q.done["%s_%d" % [event,q.day]] = true

func start_day(q: Dictionary, day: int) -> void:
	q.day = day
	q.watch = "清晨"
	q.map = 2
	q.phase = "a.dawn"
	q.today = {}

func afternoon(q: Dictionary) -> void:
	q.watch = "午后"
	q.phase = ["", "g.jars", "t.offer", "a.ash", "t.offer", "f.gate", "t.offer", "a.match"][q.day]

func evening(q: Dictionary) -> void:
	q.watch = "酉时"
	q.phase = "a.cushion"

func night(q: Dictionary) -> void:
	q.watch = "夜"
	q.phase = ["", "n.lamp", "n.lamp", "g.wake", "n.lamp", "e.sew", "g.kick", "e.coin"][q.day]

func tier(n: int) -> String:
	return "照常" if n <= 50 else ("留意" if n <= 80 else ("重查" if n < 100 else "满百"))

func breath_limit(q: Dictionary) -> int:
	return 0 if q.body < 4 else (1 if q.body < 8 else 2)

func dose_status(s: Dictionary, q: Dictionary) -> String:
	return "体质 %d　药印 %d　%s" % [q.body,q.mark,tier(s.VAR_SUSPICION)]

func raise_suspicion(s: Dictionary, q: Dictionary, amount: int, source: String, where: String) -> bool:
	var before: int = s.VAR_SUSPICION
	var after := clampi(before + amount, 0, 100)
	s.VAR_SUSPICION = after
	q.recent.append("%s %d→%d" % [source,before,after])
	if q.recent.size() > 3:
		q.recent.pop_front()
	if after == 100:
		q["death_at"]=where
		q.phase="x.end"
		s.note="怀疑满百　" + " / ".join(q.recent)
		s.failed="提前夺舍 · %s\n唐明伟「本还想让你安安生生多吃几天饱饭。」\n%s" % [source," / ".join(q.recent)]
		return false
	return true

func goodwill(s: Dictionary, q: Dictionary, key: String, proof: String) -> void:
	if once(q,key):
		s.facts[proof] = true
		s.VAR_KARMA_TAN = clampi(s.VAR_KARMA_TAN + 1,0,3)

func pouch(s: Dictionary, name: String, amount: int) -> void:
	var total: int = int(s.bag.get(name,0)) + amount
	if total > 0:
		s.bag[name] = total
	else:
		s.bag.erase(name)

func dead_view(q: Dictionary) -> Dictionary:
	return page(q,q.death_at,"提前夺舍",SHI,
		"「本还想让你安安生生多吃几天饱饭。」黑手套一落，两簇绿火钻进脚下。少年背起双手，开口竟是师父的声音。\n「筋骨糙是糙了点……好歹能动弹了。」",
		{"retreat":"退一步"}, {"remote":true,"fx":"魂","cue":"！","status":"怀疑满百"})

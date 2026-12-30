extends RefCounted
## 无节点、无全局变量。母图位置压成 y * 32 + x，只有棋盘输出使用裁切后的局部坐标。
const A := 688
const B := 592
const C := 551
const D := 569
const E := 464
const F := 397
const G := 403
const H := 357
const I := 379
const J := 304
const K := 208
const L := 141
const M := 147
const N := 80
const WEST := 461
const EAST := 467
const HERO := "#FCE1A1"
const FRIEND := "#8BEAC7"
const FOE := "#FF947A"
const DANGER := "#FFA269"
const PATH := "#B0D2DC"
const ASH := "#ACB3C5"
const DREAM := "#9FDFC4"
const SIDES := [-1, 1, -32, 32]
const MOVE_WORDS := ["left","right","up","down"]

static func cell(x: int, y: int) -> int:
	return y * 32 + x

static func col(t: int) -> int:
	return t % 32

static func row(t: int) -> int:
	return t >> 5

static func xy(t: int) -> String:
	return "(%d,%d)" % [col(t), row(t)]

static func dist(a: int, b: int) -> int:
	return absi(col(a)-col(b)) + absi(row(a)-row(b))

static func both(s: Dictionary) -> bool:
	return bool(s.FLAG_ROUTE_ALLY) or bool(s.rescued)

static func living(s: Dictionary) -> bool:
	return both(s) or bool(s.cage_saved)

static func change(s: Dictionary, item: String, amount: int = 1) -> void:
	var count := maxi(0, int(s.bag.get(item,0)) + amount)
	if count == 0:
		s.bag.erase(item)
	else:
		s.bag[item] = count

static func spend(s: Dictionary, key: String, item: String) -> void:
	# 实物布尔位和主控行囊里若有的显示数只核销一次，不从安装位再领。
	s[key] = false
	if s.bag.has(item):
		change(s, item, -1)

static func action(id: String, label: String, tip: String = "", disabled: bool = false) -> Dictionary:
	var r := {"id":id, "label":label}
	if tip != "":
		r.tip = tip
	if disabled:
		r.disabled = true
	return r

static func page(title: String, at: String, goal: String, speaker: String, text: String, choices: Array, fx: String = "夜", cast: Array = []) -> Dictionary:
	return {"act":"第四幕","title":title,"map":6,"at":at,"goal":goal,"speaker":speaker,
		"text":text,"actions":choices,"fx":fx,"cue":"","status":"","cast":cast,"remote":true}

static func risk(title: String, at: String, text: String, label: String, fx: String = "血") -> Dictionary:
	var v := page(title,at,"这一步将改变后面的局面","三师弟",text,[
		action("back","先收手","回到原位，不消耗行动或物品。"),action("accept",label)
	],fx)
	v.cue = "！"
	return v

static func allowed(v: Dictionary, id: String) -> bool:
	for a in v.actions:
		if a.id == id:
			return not bool(a.get("disabled",false))
	return false

static func lines(s: Dictionary, title: String, at: String, cast: Array, lines_in: Array, after: String, fx: String = "夜", map_no: int = 6) -> void:
	# 每行依次是发言人、对白、气泡、特效、确认文字、可选的挡镖落格。翻页不重复提交剧情成果。
	var l: Dictionary = s.local
	l.mode = "talk"
	l.talk = {"title":title,"at":at,"cast":cast.duplicate(),"lines":lines_in.duplicate(true),
		"i":0,"after":after,"fx":fx,"map":map_no}

static func talk(s: Dictionary) -> Dictionary:
	var t: Dictionary = s.local.talk
	var line: Array = t.lines[t.i]
	var id := "say_%s_%s" % [t.after,t.i]
	var v := page(t.title,t.at,"",line[0],line[1],[action(id, line[4] if line.size()>4 else "继续")],
		line[3] if line.size()>3 else t.fx,t.cast.duplicate())
	v.cue = line[2] if line.size()>2 else ""
	v.map = t.map
	return v

static func advance(s: Dictionary) -> void:
	var t: Dictionary = s.local.talk
	t.i += 1
	if t.i >= t.lines.size():
		s.local.mode = t.after
		s.local.erase("talk")

static func tile(q: int) -> int:
	if q <= 0:
		return 0
	var x := col(q)
	var y := row(q)
	if y >= 1 and y <= 6 and x >= 6 and x <= 27:
		if y <= 2 and (x <= 8 or x >= 25):
			return 0
		if y in [3,4] and x in [11,21]:
			return -1
		return 4
	if y >= 9 and y <= 13 and ((x >= 3 and x <= 7) or (x >= 25 and x <= 29)):
		return 3
	if (y == 8 and x >= 14 and x <= 18) or (y >= 9 and y <= 12 and x >= 8 and x <= 24):
		return 2
	if y == 16 and x in [12,20]:
		return -1
	if (y >= 13 and y <= 19 and x >= 10 and x <= 22) or (y >= 15 and y <= 18 and x >= 4 and x <= 28) or (y in [20,21] and x >= 15 and x <= 17):
		return 1
	return 0

static func step_cost(p: int, to: int, phase: int) -> int:
	if dist(p,to)!=1:
		return 0
	var h := tile(p)
	var k := tile(to)
	if h <= 0 or k <= 0:
		return 0
	if phase == 1 and (k != 1 or h != 1 or to == A):
		return 0
	if phase == 2 and (k == 4 or h == 4 or to == A):
		return 0
	if phase == 3 and (k != 4 or h != 4):
		return 0
	if h == k:
		return 1
	if phase == 2:
		var smaller := mini(p,to)
		if (smaller in [F,G] and absi(p-to)==32) or (smaller in [H+2,I-3] and absi(p-to)==1):
			return 2
	return 0

static func reachable(start: int, phase: int, obstacles: Array, steps: int) -> Dictionary:
	# 在最多四点的代价桶里松弛。桥阶耗 2，普通地面耗 1。
	var result := {start:0}
	var buckets := []
	for i in range(steps+1):
		buckets.append([])
	buckets[0].append(start)
	for i in range(steps):
		for p in buckets[i]:
			if result[p] != i:
				continue
			for shift in SIDES:
				var q: int = p + shift
				if q in obstacles:
					continue
				var cost := step_cost(p,q,phase)
				if cost == 0 or cost+i > steps or cost+i >= result.get(q,99):
					continue
				result[q] = cost+i
				buckets[cost+i].append(q)
	result.erase(start)
	return result

static func chase(start: int, end: int, blocked: Array) -> Array:
	# 按距目标较近者优先、同距横向先、最后西东北南的固定邻序求出最短路。
	var prev := {start:0}
	var todo := [start]
	var i := 0
	while i < todo.size() and not prev.has(end):
		var p: int = todo[i]
		i += 1
		var first := []
		var other := []
		for shift in SIDES:
			var q: int = p + shift
			if prev.has(q) or q in blocked or step_cost(p,q,1)==0:
				continue
			if dist(q,end) < dist(p,end):
				first.append(q)
			else:
				other.append(q)
		for q in first+other:
			prev[q] = p
			todo.append(q)
	var path: Array = []
	if prev.has(end):
		var q := end
		while q != start:
			path.push_front(q)
			q = prev[q]
	return path

static func sight(a: int, b: int, soul: bool = false) -> bool:
	# 中心线与开格内部相交才挡。擦过墙角不上锁，斜线也不会穿柱。
	var ax := float(col(a))
	var ay := float(row(a))
	var dx := float(col(b))-ax
	var dy := float(row(b))-ay
	for q in ([cell(11,3),cell(11,4),cell(21,3),cell(21,4)] if soul else [cell(12,16),cell(20,16)]):
		var u := col(q)-ax
		var v := row(q)-ay
		if (dx == 0 and absf(u) >= 0.5) or (dy == 0 and absf(v) >= 0.5):
			continue
		var lo := 0.0
		var hi := 1.0
		if dx != 0:
			lo = maxf(lo,u/dx-0.5/absf(dx))
			hi = minf(hi,u/dx+0.5/absf(dx))
		if dy != 0:
			lo = maxf(lo,v/dy-0.5/absf(dy))
			hi = minf(hi,v/dy+0.5/absf(dy))
		if hi-lo > 0.00001:
			return false
	return true

static func blood(q: int) -> bool:
	return row(q)==15 and col(q)>=10 and col(q)<=22 and col(q) not in [13,16,19]

static func move_id(q: int) -> String:
	return "move_%d_%d" % [col(q),row(q)]

static func dest(id: String) -> int:
	var bits := id.split("_")
	return cell(int(bits[1]),int(bits[2]))

static func movement(v: Dictionary, phase: int, here: int, moves: Dictionary, signs: Dictionary, hazards: Array, legend: String, texts: Dictionary = {}) -> void:
	var crop := Rect2i(4,13,25,9) if phase==1 else (Rect2i(3,8,27,14) if phase==2 else Rect2i(6,1,22,6))
	var rows := []
	var pins := []
	var keys := {}
	for y in range(crop.position.y, crop.end.y):
		var chars := ""
		for x in range(crop.position.x, crop.end.x):
			var q := cell(x,y)
			var t := tile(q)
			if t == 0 or (phase==1 and t>1):
				chars += " "
				continue
			if t == -1 or q==A:
				chars += "#"
				continue
			var danger := q in hazards
			chars += "~" if danger else "."
			if not moves.has(q) and not signs.has(q):
				continue
			var mark: Array = signs.get(q,["·",PATH])
			var pin := {"x":x-crop.position.x+1,"y":y-crop.position.y+1,"text":mark[0],"color":mark[1]}
			if moves.has(q):
				var mid := move_id(q)
				pin.id = mid
				var a := action(mid,"移至 "+xy(q),"耗 %d 步  %s" % [moves[q], texts.get(q,"危险格" if danger else "可落脚")])
				a.hidden = true
				a.move_cost = moves[q]
				v.actions.append(a)
				var ix := SIDES.find(q-here)
				if ix >= 0:
					keys[MOVE_WORDS[ix]] = mid
			pins.append(pin)
		rows.append(chars)
	v.keys = keys
	v.board = {"rows":rows,"cells":pins,"legend":legend,"origin":[crop.position.x,crop.position.y]}
	v.remote = true

static func walk(l: Dictionary, id: String, cost: int, actor: String = "p", points: String = "steps", origin: String = "from_p") -> bool:
	if id == "undo":
		l[actor] = l[origin]
		l[points] = 4
		return true
	if not id.begins_with("move_"):
		return false
	var p := dest(id)
	l[actor] = p
	l[points] -= cost
	return true

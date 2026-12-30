extends RefCounted
## 不保存节点引用。一个请求创建一个控制器，只在 apply 时改写存档。
const GOLD = "#f3d687"
const MINT = "#8cdabb"
const RED = "#ff937a"
const VIOLET = "#d6afff"
const SLATE = "#b7c7d5"
const WHITE = "#fff3d2"
const AZURE = "#84c7ee"
const DIRS = {"up":[0,-1,"北"], "right":[1,0,"东"], "down":[0,1,"南"], "left":[-1,0,"西"]}
const ABC = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
const HERO = "三师弟"
const MASTER = "唐明伟"
const GU = "顾嘉诚"
const TAN = "谭祥贵"
var s: Dictionary
var m: Dictionary
var v: Dictionary = {}

func attach(state: Dictionary) -> void:
	s = state
	m = state.local

func go(which: String) -> void:
	m.phase = which
	m.line = 0

func shift(section: String, which: String) -> void:
	m.part = section
	go(which)

func note(text: String) -> void:
	s.note = text

func advance_dialog(lines: Array, next_phase: String) -> void:
	if int(m.line) + 1 < lines.size():
		m.line += 1
	else:
		go(next_phase)

func intro(grid_id: int, spot: String, title: String, text: String, goal: String = "", remote: bool = true) -> void:
	v = {
		"act": "第二幕" if m.day == 0 else "第三幕", "map": grid_id, "at": spot,
		"title": title,"text": text,"goal": goal,"speaker":"","cast":[],
		"actions":[], "remote":remote, "fx":"晨" if m.day == 0 else "",
		"status":"望日 · 毒窑空人" if m.day == 0 else ("第 %d 日 · 偷天换日" % m.day)
	}

func talk(who: String, cue: String = "", fx: String = "", cast_list: Array = []) -> void:
	v.speaker = who
	if cue != "": v.cue = cue
	if fx != "": v.fx = fx
	if cast_list.size() > 0:
		v.cast = cast_list.duplicate()
	elif who not in ["", HERO, "残魂"]:
		v.cast = [who]

func add(key: String, text: String, tip: String = "", at: String = "", disabled: bool = false, hidden: bool = false) -> void:
	var option := {"id":key, "label":text}
	if tip != "": option.tip = tip
	if at != "": option.at = at
	if disabled: option.disabled = true
	if hidden: option.hidden = true
	v.actions.append(option)

func dialogue(grid_id: int, spot: String, title: String, lines: Array, cast_list: Array, fx: String = "夜", last: String = "继续") -> void:
	var i := int(m.line)
	var item: Array = lines[i]
	intro(grid_id,spot,title,item[1])
	talk(item[0],item[2] if item.size()>2 else "",item[3] if item.size()>3 else fx,cast_list)
	add("more", last if i == lines.size()-1 else "继续")

func board(rows: Array, legend: String) -> void:
	v.board = {"rows":rows.duplicate(),"cells":[],"legend":legend,"letters":true}
	v.remote = true

func cell(x: int, y: int, text: String, color: String = WHITE, action: String = "") -> void:
	var d := {"x":x,"y":y,"text":text,"color":color}
	if not action.is_empty(): d.id = action
	v.board.cells.append(d)

func mark(coord: String, text: String, color: String = WHITE, action: String = "") -> void:
	cell(1+ABC.find(coord.left(1)),int(coord.substr(1)),text,color,action)

func shortcut(direction: String, action: String) -> void:
	if not v.has("keys"): v.keys = {}
	v.keys[direction] = action

func xy(x: int, y: int) -> String:
	if x < 1 or x > ABC.length() or y < 1: return ""
	return ABC[x-1]+str(y)

func step_from(coord: String, direction: String) -> String:
	var d: Array = DIRS[direction]
	return xy(ABC.find(coord.left(1))+1+int(d[0]),int(coord.substr(1))+int(d[1]))

func grid_moves(loc: String, passable: Array, labels: Dictionary = {}, hints: Dictionary = {}) -> void:
	for key in DIRS:
		var dest := step_from(loc,key)
		if dest.is_empty() or not passable.has(dest): continue
		add(key,DIRS[key][2]+" · "+str(labels.get(dest,dest)),str(hints.get(dest,"走到 "+dest)))
		shortcut(key,key)
		var found := false
		for c in v.board.cells:
			if xy(c.x,c.y) == dest:
				c.id = key
				found = true
		if not found: mark(dest,DIRS[key][2],SLATE,key)

func signed_value(value: int) -> String:
	if value == 0: return "±0"
	if value < 0: return "−"+str(-value)
	return "+"+str(value)

func tier(n: int) -> int:
	return 2 if n > 80 else (1 if n > 50 else 0)

func suspicion(why: String, amount: int) -> bool:
	# 所有加减值只经此处。封顶输入优先于同一动作的奖励、部署和剧情。
	if s.VAR_SUSPICION >= 100: return false
	var before: int = s.VAR_SUSPICION
	var after := clampi(before+amount,0,100)
	s.VAR_SUSPICION = after
	m.peak = maxi(int(m.get("peak",0)),after)
	var entry := "%s %s → %d" % [why,signed_value(amount),after]
	m.last_s.append(entry)
	if m.last_s.size() > 3: m.last_s.pop_front()
	if m.day >= 3 and m.has("journal"): m.journal.append(entry)
	if after == 100:
		s.facts["提前夺舍·最后三笔"] = m.last_s.duplicate()
		note("怀疑已满，唐明伟提前动手。"+"　".join(m.last_s))
		return false
	return true

func karma(stamp: String) -> void:
	if s.facts.get(stamp,false): return
	s.facts[stamp] = true
	s.VAR_KARMA_TAN = mini(3,int(s.VAR_KARMA_TAN)+1)

func trust(change: int) -> void:
	s.VAR_TRUST_GU = clampi(int(s.VAR_TRUST_GU)+change,-20,100)

func item(name: String, count: int = 1) -> void:
	s.bag[name] = maxi(0,int(s.bag.get(name,0))+count)
	if s.bag[name] == 0: s.bag.erase(name)

func evidence(name: String) -> void:
	if not s.facts.get(name,false):
		item(name)
		s.facts[name] = true

func rhythm(key: String) -> bool:
	# 左轻、右重。敲错重来，不从最后一拍偷接。
	m.beat += "轻" if key == "light" else "重"
	if not "轻轻重".begins_with(m.beat):
		m.beat = ""
		note("铁壁只回了空响。想想灶间那只碗，先轻轻两下。")
		return false
	return m.beat == "轻轻重"

func beat_options() -> void:
	add("light","轻叩 · 短")
	add("heavy","重叩 ━ 长")
	v.text += "\n已敲　"+("还没落指" if m.beat == "" else m.beat)

# 两条路线共用同一台拆弩盘。联手免费，独行要先排一整昼。
func lesson() -> void:
	var n: int = m.lesson
	var tips := ["先把回轮卡死。若先摘响线，余劲一放，铃就会叫。","回轮已锁。让响线离开铃舌，移到空钉上。","线轮俱静。现在才轮到上头的主簧。"]
	intro(2,"L","拆弩 · 销、线、簧",tips[n],"按住轮，移开线，最后提簧")
	talk(GU if s.FLAG_ROUTE_ALLY else HERO,"","夜" if m.day == 0 else "晨")
	board(["#..","...","#.#"],"A2 短销　B2 回轮　C2 响线　C1 空钉　B1 主簧")
	mark("B3","我",GOLD)
	mark("B1","簧",VIOLET,"spring")
	mark("C1","挂" if n>1 else "钉",MINT if n>1 else SLATE)
	mark("B2","锁" if n else "轮",MINT if n else WHITE)
	if n == 0:
		mark("A2","销",GOLD,"pin")
		add("pin","短销移入回轮","从 A2 横推到 B2")
	if n<2:
		mark("C2","线",RED,"wire")
		add("wire","把响线挑到空钉","从 C2 提起，挂上 C1")
	add("spring","提起主簧","B1 是整架机关的最后一处受力点")

func learn(key: String) -> bool:
	if key != ["pin","wire","spring"][m.lesson]:
		m.lesson = 0
		note("铃响！退销复装，先让它动不了，再让它叫不出声。")
		return false
	m.lesson += 1
	if m.lesson < 3: return false
	if s.FLAG_ROUTE_ALLY:
		m.learned = true
		s.facts["会拆机"] = true
	return true

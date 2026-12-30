extends RefCounted
## 第一战。只在确认行动后推进谭、链、地面、水锁，解除牵命扣优先于一切轮末伤害。
const T = preload("res://finale/kit.gd")
const CHAINS := [526,558,530,562] # (14,16),(14,17),(18,16),(18,17)
const NAME := "铁骨毒傀 · 谭祥贵"

static func begin(s: Dictionary) -> void:
	var l: Dictionary = s.local
	l.mode = "pool"
	l.b = {"p":T.B,"from_p":T.B,"steps":4,"turn":1,"hp":100,"tan":T.E,"teeth":2,
		"iron":100,"melt":false,"trap":false,"stop":0,"net":0,"plates":[T.WEST,T.EAST],
		"net_stock":true,"chains":[],"panel":"","pending":"","pin":false,"why":""}
	l.cp = "月圆血室 · 下池"
	l.cage = "empty" if T.both(s) else "bound"
	l.darts = false

static func _forecast(b: Dictionary, target: int = 0) -> Dictionary:
	var q: int = b.tan
	var netted := false
	var path: Array = []
	if b.net == 0 and b.stop == 0:
		var goal: int = b.p if target==0 else target
		var closed: Array = b.chains.duplicate()
		if target!=0:
			closed.append(b.p)
		var steps := T.chase(q,goal,closed)
		for step in steps:
			if step==b.p or path.size()>=3:
				break
			q = step
			path.append(q)
			if q in b.plates:
				netted = true
				break
	var hit: bool = (b.net==0 and b.stop==0 and not netted and T.dist(q,b.p)==1)
	return {"q":q,"netted":netted,"hit":hit,"path":path}

static func _loss(b: Dictionary, aim: Dictionary, guard: bool = false) -> Dictionary:
	var details := {}
	if aim.hit:
		details["铁掌"] = 9 if guard else 18
	if b.turn%2==1 and b.stop==0 and b.p in CHAINS:
		details["落链"] = 5 if guard else 10
	if T.blood(b.p):
		details["血槽"] = 12
	if b.turn%2==0 and b.p==T.B:
		details["脚弩"] = 8 if guard else 15
	if T.dist(aim.q,b.p)<=2 and not b.melt:
		details["尸毒"] = 8
	return details

static func _show_loss(damage: Dictionary) -> String:
	var parts := PackedStringArray()
	for k in damage:
		parts.append("%s−%d" % [k,damage[k]])
	return "、".join(parts) if parts.size() else "无伤"

static func _total(damage: Dictionary) -> int:
	var n := 0
	for v in damage.values():
		n += int(v)
	return n

static func _status(l: Dictionary) -> String:
	var b: Dictionary = l.b
	var list := ["第 %d 轮"%b.turn,"气血 %d"%b.hp,"步 %d/4"%b.steps,"锁牙 %d  铆 %d"%[b.teeth,b.iron]]
	if b.stop>0: list.append("瘫痪 %d"%b.stop)
	if b.net>0: list.append("网缚 %d"%b.net)
	if l.cage=="bound": list.append("西笼余 %d 轮"%(4-b.turn))
	if l.cage=="saved": list.append("顾已脱险")
	if l.cage=="dead": list.append("西笼已淹")
	return " · ".join(list)

static func _panel(l: Dictionary) -> Dictionary:
	var b: Dictionary = l.b
	if b.panel=="cage":
		var label := "先压旁销，再断主索。反了会牵动水锁。" if not b.pin else "旁销已压住。刀背顶住索头，我数到三你就割！"
		var v := T.page("倒悬囚笼","C","两步共用一次行动","顾嘉诚",label,[
			T.action("pin","压住旁销" if not b.pin else "旁销已压稳","先固定水锁。",b.pin),
			T.action("free","割断主索","旁销固定后才能断索。"),T.action("back","暂时松手","不消耗行动。")],"血",["顾嘉诚"])
		v.cue = "！"
		return v
	if b.panel=="risk":
		return T.risk("水锁将合","C",b.why,"仍然出手，放弃救人")
	if b.panel=="rules":
		return T.page("看窑铁牌 · 两轻一重","B","查阅不会消耗行动。","三师弟",
			"足下白圈是血槽缺口。离青色「网」四格内敲饭号，诱他踩上去。锁足后贴身解两次扣。失手可扳东侧「杆」落备用网，或贴身撬铆四次。\n铁链单轮落下，双轮封路。站铜环会中脚弩。",[T.action("back","收起铁牌")],"血")
	return {}

static func view(s: Dictionary) -> Dictionary:
	var l: Dictionary = s.local
	var b: Dictionary = l.b
	if b.panel!="":
		var w := _panel(l)
		w.status = _status(l)
		return w
	var p: int = b.p
	var d := T.dist(p,b.tan)
	var hints := {}
	var moves := T.reachable(p,1,b.chains+[b.tan],b.steps)
	var aim := _forecast(b)
	var loss := _loss(b,aim)
	var lines := "谭将至 %s，%s。" % [T.xy(aim.q),"踏入捕网" if aim.netted else _show_loss(loss)]
	var goal := "卸掉两颗锁牙，或把铁铆撬到零。"
	var choices := []
	if l.cage=="bound":
		goal = "救西笼须在第三轮内到 (7,17)，制伏谭会提前封笼。"
		if p==T.C:
			choices.append(T.action("cage","打开西笼","先压旁销，再割绳。用一次行动。"))
		else:
			lines += " 沿第18行向西走，到笼下再向北。"
	if s.ITEM_MECH_TRAP and p==T.B:
		choices.append(T.action("spring","踩反齿 · 不耗行动","卸一牙、定身两轮，收起封路链。上坛还会反弹。"))
	if s.ITEM_POISON_MELT:
		var clear := d<=4 and T.sight(p,b.tan)
		choices.append(T.action("melt","投化筋散"+(" · 断内扣" if clear else " · 需近至四格"),
			"命中卸一牙，封尸毒，停本次敌动。石柱挡线。",not clear))
	if d==1:
		if b.melt or b.net>0 or (b.trap and b.stop<2):
			choices.append(T.action("unhook","抽掉牵命扣" if b.teeth==1 else "解开第一颗锁牙","卸一牙。最后一牙先于所有轮末伤害。"))
		if not (b.trap and b.stop>=2):
			choices.append(T.action("pry","架刀撬铆 · 25","铆耐久 −25。拆完前照常受铁掌与尸毒。"))
		else:
			lines += " 反齿咬手，下一轮才能撬。"
	for plate in b.plates:
		if T.dist(p,plate)<=4 and p!=plate:
			var lure := _forecast(b,plate)
			choices.append(T.action("west" if plate==T.WEST else "east","敲饭号 · 引至"+("西板" if plate==T.WEST else "东板"),
				"本轮改追压板。预计到 %s，%s。" % [T.xy(lure.q),"踩网停掌" if lure.netted else _show_loss(_loss(b,lure))],b.net>0 or b.stop>0))
	if p==T.D and b.net_stock:
		choices.append(T.action("net","拉分流杆 · 再落一网","立即锁足，随后可解扣两轮。仅此一次。"))
	for side in [14,18]:
		for q in b.chains:
			if T.col(q)==side and T.dist(p,q)==1:
				choices.append(T.action("cut%d"%side,"劈开%s链"%("西" if side==14 else "东"),"打开同侧两格，下一次落链会重新封路。"))
				break
	if d==1 or (d<=6 and T.sight(p,b.tan)):
		choices.append(T.action("strike","短刀 · 5" if d==1 else "袖镖 · 5","霸体挡下大半力道，铁铆耐久 −5。"))
	choices.append(T.action("guard","抱架等一轮","减半直接伤害。预计"+_show_loss(_loss(b,aim,true))+"。"))
	if b.steps<4:
		choices.append(T.action("undo","撤销本次走位","退回本轮未出招前的格子，不撤回已触发的机关。"))
	choices.append(T.action("rules","查看铁牌与机关","重温二师兄教的解扣法。"))
	if b.net>0: lines+=" 捕网尚能锁住他 %d 轮，贴身解扣。"%b.net
	elif b.turn==1 and b.steps==4 and l.cage!="bound": lines+=" 沿第18行西行三格，可敲牌引他踩网。"
	var v := T.page(NAME,"B",goal,"",lines,choices,"血",["谭祥贵"])
	v.status = _status(l)
	var signs := {}
	var danger := []
	for x in range(4,29):
		for y in range(13,20):
			var q := T.cell(x,y)
			if T.tile(q)!=1: continue
			if not b.melt and T.dist(q,b.tan)<=2:
				danger.append(q)
				signs[q] = ["○",T.DANGER]
				hints[q] = "尸毒范围，以敌人最终站位为准"
			if T.blood(q):
				danger.append(q)
				signs[q] = ["毒",T.FOE]
				hints[q] = "血槽 −12"
			elif y==15 and x in [13,16,19]:
				signs[q] = ["◇",T.FRIEND]
	if b.turn%2==1 and not b.stop:
		for q in CHAINS:
			danger.append(q)
			signs[q] = ["×",T.DANGER]
	if b.turn%2==0:
		danger.append(T.B)
	for q in b.chains:
		signs[q] = ["锁",T.ASH]
	for q in b.plates:
		signs[q] = ["网",T.FRIEND]
	signs[T.B] = ["弩",T.FOE] if b.turn%2==0 else ["环",T.HERO]
	signs[T.C] = ["救",T.HERO] if l.cage=="bound" else ["笼",T.ASH]
	if b.net_stock: signs[T.D] = ["杆",T.FRIEND]
	signs[b.tan] = ["谭",T.FOE]
	signs[p] = ["我",T.HERO]
	T.movement(v,1,p,moves,signs,danger,"我 %s  · 可达  ○ 尸毒  × 落链  ◇ 血槽缺口  网 捕网  /  走后点技能"%T.xy(p),hints)
	v.keys.wait = "guard"
	return v

static func _die_in_cage(s: Dictionary) -> void:
	s.local.cage = "dead"
	s.facts["顾嘉诚死于西笼"] = true
	s.note = "两声铁响。顾剪断脚边副线。顾嘉诚死于西笼。"

static func apply(s: Dictionary, id: String, cost: int) -> void:
	var l: Dictionary = s.local
	var b: Dictionary = l.b
	if T.walk(b,id,cost): return
	match id:
		"back":
			b.panel = ""
			b.pin = false
			b.pending = ""
			return
		"rules","cage":
			b.panel = id
			return
		"pin":
			b.pin = true
			s.note = "铜销压进水槽。顾点了一下头。"
			return
		"free":
			if not b.pin:
				s.note = "空铃一响。先压旁销！本次未耗行动。"
				return
			b.panel = ""
			l.cage = "saved"
			s.cage_saved = true
			s.facts["西笼断索"] = true
			s.note = "割索，拖进干龛，合上挡水板。顾已昏迷，只能等你回来。"
		"accept":
			id = b.pending
			b.pending = ""
			b.panel = ""
			_die_in_cage(s)
	var ends: bool = (id in ["spring","melt","unhook"] and b.teeth==1) or (id=="pry" and b.iron<=25) or (id=="strike" and b.iron<=5)
	if l.cage=="bound" and (ends or (b.turn>=3 and id!="spring")):
		b.panel = "risk"
		b.pending = id
		b.why = "转坛就会封死西笼。顾嘉诚还在里面。先停手，还来得及赶过去。" if ends else "第三轮将结束。你若不在西笼松绑，水锁会淹死顾嘉诚。"
		return
	var target := 0
	match id:
		"spring":
			T.spend(s,"ITEM_MECH_TRAP","密室暗改机括")
			b.trap = true
			b.teeth -= 1
			b.stop = 2
			b.chains.clear()
			l.spring = true
			s.facts["下池反齿"] = true
			s.note = "短簧倒响，第一颗锁牙飞进墙里。还可出手。"
			if b.teeth>0: return
		"melt":
			T.spend(s,"ITEM_POISON_MELT","化筋散")
			b.teeth -= 1
			b.melt = true
			b.stop = maxi(b.stop,1)
			s.facts["化筋封毒"] = true
			s.note = "药雾沿三道补线钻进去。外甲没裂，内扣松了。"
		"unhook": b.teeth -= 1
		"pry": b.iron = maxi(0,b.iron-25)
		"strike": b.iron = maxi(0,b.iron-5)
		"net":
			b.net_stock = false
			b.net = 3
		"west": target = T.WEST
		"east": target = T.EAST
		"cut14","cut18":
			var x := int(id.right(2))
			b.chains.erase(T.cell(x,16))
			b.chains.erase(T.cell(x,17))
	if b.teeth==0 or b.iron==0:
		_finish(s)
		return
	var aim := _forecast(b,target)
	var damage := _loss(b,aim,id=="guard")
	b.tan = aim.q
	b.net = 2 if aim.netted else maxi(0,b.net-1)
	if aim.netted: b.plates.erase(aim.q)
	b.chains.clear()
	if b.turn%2==1 and b.stop==0:
		for q in CHAINS:
			if q!=b.p and q!=b.tan: b.chains.append(q)
	b.stop = maxi(0,b.stop-1)
	b.hp = maxi(0,b.hp-_total(damage))
	var msg := "谭至 %s，%s。%s" % [T.xy(b.tan),"捕网已锁足" if aim.netted else "拖链停步",_show_loss(damage)]
	s.note = (str(s.get("note",""))+" "+msg).strip_edges()
	if b.hp==0:
		s.failed = "下池倒地 · "+_show_loss(damage)+"。铁掌贴身才发，踩网仍有尸毒。沿第18行引他踏板。"
		return
	b.turn += 1
	b.steps = 4
	b.from_p = b.p

static func _finish(s: Dictionary) -> void:
	var l: Dictionary = s.local
	var b: Dictionary = l.b
	var k: int = clampi(s.VAR_KARMA_TAN,0,3)
	var hit: int = [35,15,0,0][k]
	var left := maxi(1,b.hp-hit)
	l.hp = clampi(left+25,55,100)
	l.darts = k==3
	s.facts["制伏谭祥贵"] = true
	s.facts["下池轮数"] = b.turn
	s.facts["挡镖因果"] = k
	s.facts["谭祥贵挡镖"] = k>=2
	s.facts["止血后气血"] = l.hp
	var tale := []
	if b.trap and b.melt:
		tale.append(["唐明伟","老大，按……","！","血"])
		tale.append(["","地索才收紧，药包就撞进了内扣。两颗锁牙一前一后落地。师父的第二声令没来得及出口。"])
	else:
		tale.append(["","牵命扣开了。铜环收索，谭祥贵踉跄着退到升板。石榻上，唐明伟悄悄错开右袖。"])
	if l.cage=="dead":
		tale.append(["","西笼的水已漫过横梁。被顾剪断的副线落在你脚边，水下再没有敲击声。顾嘉诚死于西笼。","……","雨"])
	if k>=2:
		tale.append(["","他抬起右脚，停住，落回原处。肩膀卡了两下，又一次横在你与石榻之间。","……","血","继续","stall"])
		tale.append(["谭祥贵","快……走……","……","血","继续","voice"])
		tale.append(["","毒镖沿正中一线南下。大师兄猛地转身，替你挡住了这一镖。六点紫火在他的背甲上散开。","！","毒","继续","shield"])
		if k==3:
			tale.append(["","他扯落袖线，回镖钉死师父的发射簧。拳背叩在铜环上。轻、轻、重。那晚窑里没响的第三声，补齐了。","……","血","继续","jam"])
	else:
		tale.append(["","谭祥贵被丝线牵开，毒镖正中左肩。气血 −35，至少留 1。" if k==0 else "大师兄拽回袖线，镖尖擦石偏低，只伤了腿。气血 −15，至少留 1。","！","毒","继续","miss" if k==0 else "leg"])
	tale.append(["","牵命线断开，师兄最后一口气也散了。他手里还攥着一小截麻绳。","……"])
	tale.append(["唐明伟","他死在窑里那天，我留了他一口气。你倒好，尽给我添事。"])
	tale.append(["三师弟","那口气，他用完了。轮到您了。","","血","用干药布止血"])
	l.erase("b")
	T.lines(s,"最后一响","B",["谭祥贵","唐明伟"],tale,"stairs","血")

# 局部沿 J→E→B 一列，逐拍落格。字泡跟随谭的位置，与主控默认的主角气泡分开。
static func last_dart(v: Dictionary, pose: String) -> void:
	var width := 11
	var panels := []
	for y in range(9,19):
		var row := ""
		for x in range(11,11+width):
			var q := T.cell(x,y)
			row += "#" if T.tile(q)<0 else ("~" if T.blood(q) else ".")
		panels.append(row)
	var x_tan := 7 if pose in ["miss","leg"] else 6
	var pins := [{"x":6,"y":1,"text":"唐","color":T.FOE},{"x":x_tan,"y":6,"text":"谭","color":T.FRIEND},{"x":6,"y":10,"text":"我","color":T.HERO}]
	var note := "袖口微动，镖道正对着铜环。"
	if pose=="voice":
		var chars := ["快","…","…","走","…","…"]
		for i in 6: pins.append({"x":x_tan-2+i,"y":5,"text":chars[i],"color":T.HERO})
		note="谭先迈了一步，又退回原位。"
	elif pose=="stall":
		pins.append({"x":6,"y":5,"text":"…","color":T.HERO})
		pins.append({"x":7,"y":6,"text":"锁","color":T.ASH})
	elif pose=="jam":
		for y in range(2,6): pins.append({"x":6,"y":y,"text":"↑","color":T.FRIEND})
		pins.append({"x":7,"y":1,"text":"钉","color":T.HERO})
		note="封住首发追魂镖。若唐无法行动，留待下次。"
	else:
		for y in range(2,6 if pose=="shield" else 10):
			pins.append({"x":6,"y":y,"text":"↓","color":T.FOE})
		if pose=="shield":
			for mark in [[4,5],[5,5],[7,5],[8,5],[5,6],[7,6]]:
				pins.append({"x":mark[0],"y":mark[1],"text":"✦","color":"#D7A8EF"})
			note="这一镖，没能越过他。"
		elif pose=="leg": note="镖尖偏低，擦过腿。"
		else: note="铜环正中，避无可避。"
	v.board={"origin":[11,9],"rows":panels,"cells":pins,"legend":note}

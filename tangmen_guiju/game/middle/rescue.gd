extends "ledger.gd"
## 独行三夜。每次锁入当夜材料，前夜已提交的车、塞和线分别由进度恢复。
const WALK = ["B1","C1","D1","A2","B2","C2","D2","E2","F2","B3","C3","E3","B4","C4"]
const ESCAPE = ["F2","E2","D2","D1","C1","B1","B2","A2"]
const SAVED = [
	[GU,"先卡住……土包子。你一趟背不走两具。"],
	[HERO,"省点力气骂我。你得告诉我，他把大师兄搬哪儿去了。"],
	[GU,"下头。每到饭点就敲墙。我回一声，他就不敲了。","……"],
	["","你把伤臂用蜕衣裹紧。顾的右手还勾着一截引线，左手却把那枚扣销放在了你掌心。"]
]

func render() -> Dictionary:
	match m.phase:
		"depart":
			intro(2,"C","毒窖救二师兄 · "+STAGES.rescue[m.round-1],"窑门里那条明线是饵。走运渣斗，沿机括图找坑底东壁上的三道短齿。","回后栅，带上半截弩臂",false)
			add("out","从后栅到运渣斗")
		"crank":
			intro(3,"G","废药坑 · 下斗","上次拉开的斗索还在。窑门没有一丝亮，坑底东边倒有几道刻痕。","乘绞盘到坑底",false)
			add("crank","放低运渣斗")
		"handle":
			intro(3,"H","东壁 · 三道齿","机括图上，三个定位齿是左、右、左。","靠近东侧把",false)
			add("handle","摸出暗把")
		"teeth":
			intro(3,"H","坑底 · 东侧把","把手只有两向，错一齿便弹回。按图拉动三次。","机括图　左　右　左")
			board(["..."],"三枚白齿全露，打开下窖侧门。")
			for i in 3:
				cell(i+1,1,m.input[i] if i<m.input.length() else "齿",MINT if i<m.input.length() else GOLD)
			add("port","向左拉")
			add("star","向右拉")
		"cellar": cellar_view()
		"wrap": dialogue(3,"H","伤臂 · 别动右手",SAVED,[GU],"夜","从左边把人背起")
		"carry":
			intro(2,"L","运渣斗 · 柴棚","井钩下还有半块旧药筐。避过丹房，从井台绕到柴棚，拨开空筐，才放得下一个人。","背到柴棚再安置。今晚怀疑 +8",false)
			v.spawn="C"
			add("shelter","拨开药筐，安置顾嘉诚","提交第三夜后才算救出。")
		"retreat": exit_view()
	if m.phase not in ["retreat","wrap","carry"]: add("retreat","撤出现场","用掉当夜，怀疑 +2。留存前夜进度。")
	footer()
	if m.phase=="cellar": v.fx="毒"
	return v

func start_board() -> void:
	m.pos="A2"
	m.cart="C3" if m.round==1 else "C2"
	m.water=0 if m.round==3 else 2
	m.plug=m.round==3
	m.secure=2 if m.round==3 else 0
	m.carry=false
	m.unlocked=false
	m.wrapped=false
	go("cellar")

func goal_text() -> String:
	if m.round==1:
		return "压住了。经 B 列返回 A2 升斗。" if m.cart=="C2" else "从 C4 向北推车，让它压在 C2。"
	if m.round==2:
		if m.secure==2: return "响线已经系牢，沿北廊回 A2。"
		if m.water>0: return "E3 拔塞后等两拍，等线轮全部露出。"
		return "回 E2，先用弩臂卡轮，再用银丝系线。"
	if m.carry: return "背顾经 E2、D2、D1、C1、B1、B2 回 A2。"
	if m.wrapped: return "回 F2 重新背起，往北绕，不能碰 C2。"
	return "绕北廊到 F2，卸下脚镣，用蜕衣包扎。"

func cellar_view() -> void:
	var p: String = m.pos
	var message: String
	if m.round==1: message = "门板须有两人重。你踩不动它，旧药车却能压住。推错了去 B2 拉索。"
	elif m.round==2:
		message = "水下藏线。提前开镣会触铃。"+("第一次实响另加 3 怀疑。" if not m.bell else "警针已落，不再加怀疑。")
		if m.plug: message += "　水位 %d 格" % m.water
	else: message = "顾的右臂已不能动。"+("走北廊，别踩压板。" if m.carry else "线轮已静，先开镣，再固定伤臂。")
	intro(3,"H","毒窖 · 第 %d 夜 · %s" % [m.round,p],message,goal_text())
	board(["#...##","..~..." if m.carry else "......","#..#.#","#..###"],"A2 升斗　B2 复位索　C2 压板　D2 门　E3 水塞　F2 脚镣")
	var markers := {"A2":"斗","B2":"索","C2":"板","D2":"开" if m.cart=="C2" else "闩","F2":"镣" if m.carry else "顾","E3":"干" if m.water==0 else "水"}
	markers[m.cart]="压" if m.cart=="C2" else "车"
	markers[p]="背" if m.carry else "我"
	for loc in markers:
		var c := GOLD if loc==p else (RED if loc=="D2" and m.cart!="C2" else (AZURE if loc=="E3" else MINT))
		mark(loc,markers[loc],c)
	if p=="A2" and ((m.round==1 and m.cart=="C2") or (m.round==2 and m.secure==2) or m.carry):
		add("lift","拉斗，回前院","当晚步骤已完成。")
	if m.round==1 and m.cart!="C2":
		if p=="B2": add("reset_cart","拉索复位药车")
		for dir in DIRS:
			if step_from(p,dir)==m.cart and step_from(m.cart,dir) in ["C2","C4"]:
				add("push","向"+DIRS[dir][2]+"推车","把药车向前推一格。")
				shortcut(dir,"push")
				for c in v.board.cells:
					if xy(c.x,c.y)==m.cart: c.id="push"
	if m.round==2:
		if p=="E3" and not m.plug: add("drain","拔开水塞")
		if p=="E3" and m.plug and m.water>0:
			add("wait","守着水塞等一拍")
			shortcut("wait","wait")
		if p=="E2" and m.water==0:
			if m.secure==0: add("brace","用半截弩臂卡线轮")
			if m.secure==1:
				add("tie","用银丝系住响线")
				add("remove","先抽回弩臂","未系线就抽，响铃。")
		if p in ["E2","F2"] and m.secure!=2:
			add("alarm","直接开镣","有张线，可能触铃。")
	if p=="F2" and m.round==3 and not m.carry:
		if m.get("wrapped",false): add("again","把人重新背起")
		elif not m.unlocked: add("unlock","先卸脚镣")
		else: add("wrap","用蜕衣裹住右臂")
	if m.carry and p in ["B2","D2"]:
		add("stumble","抄近路跨 C2","压板上承不了三人的重量，失足须退回 F2 重背。")
		shortcut("left" if p=="D2" else "right","stumble")
		for pin in v.board.cells:
			if pin.x==3 and pin.y==2: pin.id="stumble"
	var walk := ESCAPE.duplicate() if m.carry else WALK.duplicate()
	walk.erase(m.cart)
	if m.cart!="C2" or m.round==1: walk.erase("D2")
	grid_moves(p,walk)

func bell() -> void:
	if not m.bell:
		if not suspicion("毒窖响铃",3):return
		m.bell=true
	m.pos="D1"
	m.water=2
	m.plug=false
	m.secure=0
	note("水底铜铃连响两声，退回北廊。水塞复位，车还压着门。")

func play(key: String) -> void:
	if handle_exit(key):return
	match m.phase:
		"depart":go("crank")
		"crank":go("handle")
		"handle":go("teeth")
		"teeth":
			m.input+="左" if key=="port" else "右"
			if not "左右左".begins_with(m.input):
				m.input=""
				note("定位齿弹了回去，看图再拉。")
			elif m.input=="左右左":start_board()
		"cellar":
			if key in DIRS: m.pos=step_from(m.pos,key)
			if key=="wait" and m.plug and m.water>0: m.water-=1
			match key:
				"push":
					var before: String = m.cart
					m.cart = "C2" if m.pos=="C4" else "C4"
					m.pos=before
					note("白闩已退。第一夜先回去，明夜带银丝。" if m.cart=="C2" else "车卡在墙脚了。回 B2 拉复位索。")
				"reset_cart": m.cart="C3"
				"drain": m.plug=true
				"brace": m.secure=1
				"tie":
					m.secure=2
					note("没有回弹声。留着弩臂，先回 A2。")
				"alarm","remove": bell()
				"unlock": m.unlocked=true
				"wrap":
					m.wrapped=true
					go("wrap")
				"again": m.carry=true
				"stumble":
					m.pos="F2"
					m.carry=false
					note("旧车底下一沉！你托住他的肩，退回 F2。背起后由 D2 转北。")
				"lift":
					if m.carry: go("carry")
					else:
						m.back_to="C"
						night_done()
		"wrap":
			if m.line==SAVED.size()-1:
				m.carry=true
				go("cellar")
			else: m.line+=1
		"carry": night_done()

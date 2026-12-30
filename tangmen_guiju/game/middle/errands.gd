extends "ledger.gd"
## 昼格。日常差事首次手作，此后可按已学的摆法重做，仍需到岗且逐日扣 AP。
const Market = preload("res://opening/market.gd")
const HANDS = {
	"duty":["门柱有一道长刻痕。把炉口转到同一刻度，再把木签交给师父。",["转到短刻","转到长刻"],"2"],
	"sign":["转到和门柱相同的长刻。把木签压在炉口下，报今夜续炉。",["转到短刻","转到长刻"],"2"],
	"copy":["名字要跟旧收条一模一样。右边还是缺那一笔。",["右边少一笔","把字补全"],"1"],
	"shade":["蚀月藤缠着霜绒。竹篓上的叶脉记号是明、暗、明。",["摘亮叶","摘暗叶"],"121"],
	"sun":["两只花筛都得晒到光。先把左筛推入空格，再从另一边补上右筛。",["左筛移入光格","右筛移入光格"],"12"],
	"stock":["三只退库盒，左边垫蜕衣，中间盛素囊，右边封脂。顺着盖上的细线，从左向右收。",["取蜕衣","取素囊","取封脂"],"123"],
	"scrap":["旧锁里还有银丝。先压轴心，再卸锁舌，簧片才不会弹入草里。",["卸锁舌","压住轴心"],"21"],
	"ash":["头一格尽是柴梗，第二格才是能遮光的沉灯灰。",["拉第一格","拉第二格"],"2"],
	"window":["潮气从左窗钻进来。先左后中，最后把右边缝隙也封上。",["贴左窗","贴中窗","贴右窗"],"123"]
}

func familiar() -> bool:
	if m.which in ["duty","sign"]: return m.did.has("duty") or m.did.has("sign")
	return m.did.has(m.which)

func market_options() -> void:
	intro(4,"A","外堡 · 回谷车","针坯和照魄砂已经捆在车辕上。车夫正给骡子喂最后一把豆饼。","搭车回谷，酉时漏卯 +4",false)
	add("coach","带货上车","上车才结算公差，扣两昼格。")
	if not s.facts.get("黑市引路",false): return
	add("umbrella","西街 · 再访修伞摊","余筹 %d。可查两匣余货，不另扣时辰。"%amount("半枚铜筹"),"D")
	if s.facts.has("裂甲回信"): return
	v.text+="\n鼓楼上，那副钉死的裂甲又挂出了「三十刀合格」的红纸。"
	add("armor","鼓楼 · 看看那副裂甲","有空心镖壳或夜白苔就能帮上忙。","J")

func armor_view() -> void:
	match m.phase:
		"armor":
			intro(4,"J","三颗钉","唐铮钉的甲还在。第七刀劈开的口子糊平了，三颗钉子都让人刷了新漆。试甲的告示下，添了两个陌生的名字。","先看仔细，动手前都能收回")
			if amount("空心镖壳")>0: add("letter","给试甲人递封信","把七道刀印拓在纸上，卷进镖尾。")
			if amount("夜白苔")>0: add("moss","用夜白苔验甲","沾上阴毒药气，白苔会变黑。")
			add("later","先回车边","还可以去西街找修伞人。")
		"letter":
			intro(4,"J","檐下的传签筒","三根竹筒都从鼓楼通往街下，字牌让雨泡烂了。隔壁药行的童子说，伤棚刚派人送来一篓沾着止血散的旧布。","把裂甲拓片送进伤棚")
			add("soot","朝沾着煤灰的那根听听")
			add("cloth","投进缠着药布的那根","确认送信，交出空心镖壳。")
			add("rope","顺着湿麻绳往下看")
			add("back","先把镖壳收回来")
		"moss":
			intro(4,"J","藤缝里的白霜","唐铮当日连挨七刀都没喊疼。你掀开甲里，贴肉的旧藤上结着一层白霜。新糊的红纸还泛着潮。","查清哪一层动过药")
			add("paper","擦一擦新贴的红纸")
			add("nail","擦一擦新漆的钉头")
			add("lining","把苔压在旧藤白霜上","确认取样，耗去一份夜白苔。")
			add("back","先把白苔收好")
		"answer":
			var letter:bool=m.proof=="空心镖壳"
			intro(4,"G","伤棚 · 两张饭牌","唐铮正拿一只空镖壳敲桌沿。「小兄弟，画这七刀的人，连我那三颗歪钉子都画进去了。」" if letter else "唐铮从你手里接过那撮黑苔，又取一条旧甲里子来比。布头还粘着同样的白霜。「怪不得，脱了甲我才晓得疼。」","去伤棚找唐铮",false)
			v.cast=["唐铮"]
			add("answer","问那两个新来的可还在")
		"reply":
			intro(4,"G","伤棚 · 两张饭牌","他俩把甲往木桩上一套，第七刀，刀尖进了木头。\n这回有二十双眼睛瞧着。瞧见门口那两张饭牌没有？明儿起，他俩跟我去码头扛包。")
			talk("唐铮")
			add("finish","替他把两张饭牌从墙上摘下来")

func render() -> Dictionary:
	var k := str(m.which)
	var row: Array = DAY[k]
	match m.phase:
		"target":
			intro(2,row[3],"昼 · "+row[0],row[4],day_forecast(k),false)
			if HANDS.has(k) and familiar():
				add("repeat","依上次做法办妥","仍花 1 昼格。"+day_forecast(k))
			add("begin",str({"learn":"摊开机括图，摆好旧弩","listen":"裁纸拓下弩匣凹槽","meal":"从旧方凳取碗","market":"领跑腿牌，带空匣出谷"}.get(k,"亲手来做")))
			add("cancel","换件事情做","未提交，仍可重新安排。")
		"hands":
			var hand: Array = HANDS[k]
			intro(2,row[3],row[0],hand[0],day_forecast(k))
			var count: int = hand[1].size()
			board([".".repeat(count)],"点选物件，次序错了可重新摆放。")
			for i in count:
				var key := str(i+1)
				var text: String = hand[1][i]
				var picked := str(m.input).contains(key)
				var short_labels: Dictionary = {
					"duty":["短","长"],"sign":["短","长"],"copy":["缺","全"],"shade":["明","暗"],
					"sun":["左","右"],"stock":["衣","囊","脂"],"scrap":["舌","轴"],"ash":["一","二"],"window":["左","中","右"]}
				cell(i+1,1,short_labels[k][i],MINT if picked else GOLD,"do"+key)
				add("do"+key,text)
			v.text += "\n已完成 %d / %d" % [m.input.length(),hand[2].length()]
			add("cancel","暂放回去")
		"learn": lesson()
		"gate":
			intro(2,"C","手里的"+("弩匣拓形" if k=="listen" else "半碗饭"),"毒窑还锁着。能运渣的绞盘，想来也能运别的。","经后栅到运渣斗",false)
			add("out","提起栅门下栓")
		"arrival":
			var find_gu := k=="listen"
			intro(3,"C" if find_gu else "G","斗链卡槽" if find_gu else "碗底的回响","斗壁上留着半条漆黑的刮痕。试试用井里听过的两短一长叩它。" if find_gu else "窑下的缝刚够送进一只碗。把缺口朝外。","检查弩臂" if find_gu else "送饭给谭祥贵",false)
			add("listen_in" if find_gu else "feed","拽一拽斗链" if find_gu else "把饭碗送进窑缝")
		"chain":
			intro(3,"C","谁在毒窖里？","半截弩臂和拓纸吻合。再拉一遍，听窑下有没有回应。" if m.matched else "链条在第三个环上卡了一下。按两短一长试试。","轻、轻、重")
			beat_options()
		"match":
			intro(3,"C","半截弩臂","第三个铁环下卡着一截断弩。取下拓形，缺口在左。")
			add("wrong","用纸背去贴")
			add("align","用正面叠合缺口")
		"feed":
			intro(3,"G","柴米之事","碗沿越过门缝，窑里安静了一瞬。","退一步，等两拍。")
			if m.turn==0: add("step","退一步")
			else:
				add("wait","等一拍 · %d/2" % m.turn)
				shortcut("wait","wait")
		"street":
			intro(4,"E","南街 · 交运空匣","谷里有公差，铁作行也认这块跑腿牌。公货不经过黑市，换回的东西还得瞒过晚点名。","从外堡南街西口入市",false)
			add("street","出示跑腿牌")
		"box":
			intro(4,"M","南街 · 匣架","匣架空了一格，柜上只收空匣。把空匣推进去，格子底下便会吐出一张凭据。","交空匣，领取货票",false)
			add("box","按空匣入格")
		"window":
			intro(4,"N","南街 · 货窗","货票上写着两件东西。一匣空针坯，一份能照出魂影的砂。","换得针坯与照魄砂各一",false)
			add("collect","递票取货")
		"coach": market_options()
		"umbrella":
			v=Market.new().present(s,m.stall)
			v.act="第三幕"
			v.goal=v.status if v.status!="" else "验货后可回车边"
			v.remote=true
		"armor","letter","moss","answer","reply": armor_view()
	footer()
	return v

func play(key: String) -> void:
	var k := str(m.which)
	if key=="cancel":
		m.who=DAY[k][3]
		shift("plan","day")
		return
	match m.phase:
		"target":
			if key=="repeat":
				day_done(k)
				return
			if k in ["listen","meal"]:
				m.matched=false
				go("gate")
			elif k=="market": go("street")
			elif k=="learn": go("learn")
			else: go("hands")
		"hands":
			var wanted: String = HANDS[k][2]
			m.input += key.right(1)
			if wanted == m.input: day_done(k)
			elif not wanted.begins_with(m.input):
				m.input=""
				note("手上次序不对，放回原处再来。")
		"learn":
			if learn(key): day_done(k)
		"gate": go("arrival")
		"arrival":
			m.turn=0
			go("chain" if k=="listen" else "feed")
		"chain":
			if rhythm(key):
				m.beat=""
				if m.matched:
					day_done(k)
					m.who="C"
				else: go("match")
		"match":
			if key=="align":
				m.matched=true
				go("chain")
			else: note("拓纸翻反了，缺口在左。")
		"feed":
			m.turn+=1
			if m.turn>=3:
				day_done(k)
				m.who="C"
		"street": go("box")
		"box": go("window")
		"window": go("coach")
		"coach":
			if key=="umbrella":
				if not m.has("stall"): m.stall=Market.revisit(s)
				go("umbrella")
			elif key=="armor": go("armor")
			else:
				m.erase("stall")
				day_done(k)
		"umbrella":
			if key=="leave":
				m.stall.phase="m.stall"
				go("coach")
			else: Market.new().act(s,m.stall,key)
		"armor": go("coach" if key=="later" else key)
		"letter","moss":
			if key=="back": go("armor")
			elif key in ["cloth","lining"]:
				m.proof="空心镖壳" if key=="cloth" else "夜白苔"
				item(m.proof,-1)
				note("竹筒里一声轻响，镖壳滑下楼去。" if key=="cloth" else "白苔从根到尖乌了一片，连白霜一起裹好。")
				go("answer")
			else:
				note({"soot":"筒里传来打铁声，下面是铁铺。","rope":"顺绳望去，水边有人正往船上搬货。",
					"paper":"苔尖只有红纸的颜色。试试贴身那一面。","nail":"钉头的漆是新刷的。要找当日贴过肉的地方。"}[key])
		"answer": go("reply")
		"reply":
			s.facts["裂甲回信"]=m.proof
			m.journal.append("替试甲人送信" if m.proof=="空心镖壳" else "验出甲里药霜")
			m.erase("proof")
			go("coach")

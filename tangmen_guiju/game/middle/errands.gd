extends "ledger.gd"
## 昼格。日常差事首次手作，此后可按已学的摆法重做，仍需到岗且逐日扣 AP。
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
		"coach":
			intro(4,"A","最后一趟回谷车","车夫已经在抽鞭子了。货齐，回去赶不上交差了。","酉时漏卯，怀疑 +4",false)
			add("coach","带货上车")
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
		"coach": day_done(k)

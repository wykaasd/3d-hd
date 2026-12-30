extends "common.gd"
## 六格固定行动。每道机关先解后还原，失误只按房间计痕。
const DOORS = {"scale":"D","vent":"E","sand":"F"}
const TITLES = {"scale":"药斗认秤","vent":"引瘴归瓮","sand":"左手印"}
const FROOM = {"scale":"vent","vent":"sand","sand":"desk"}
const BROOM = {"sand":"vent","vent":"scale","scale":"stairs"}
const SAND = ["B5","B4","C4","C3","B3","B2","C2","D2","D1"]
const REFLECT = ["D4","C4","C3","D3","D2","C2","B2"]
const TILES = ["B5","B4","C4","D4","B3","C3","D3","B2","C2","D2","D1"]
const VENT = ["B4","C4","D4","E4","A5","B5","C5","D5","E5","A6","B6","C6","D6","E6"]
const SWITCHES = {"B4":6,"C5":7,"D4":3}
const ROUTE = ["E5","E6","D6","C6","B6","B5","B4","B5","C5","D5","D4","E4"]
const REVERSE = ["E4","D4","D5","C5","B5","B4","B5","B6","C6","D6","E6","E5"]
const TOOLS = {"paper":["H","取收条、账纸与炭条"],"hook":["O","解下井钩"],"clip":["K","取晒药夹"],"case":["G","对照空弩匣的凹槽"]}
const WORDS = [
	[HERO,"墨字是师父的。唐明伟自记，毒已入髓，黑蚕丝只能束住左臂。附我身中那人，肉身虽毁，尚能授法。"],
	[HERO,"“谭祥贵，无灵根。筋骨能受药，留一分听令，炼铁骨毒傀。”","！","毒"],
	[HERO,"“顾嘉诚，无灵根，手巧。三徒，下等伪灵根。试引气有应，可作炉鼎。”"],
	["残魂","朱字：吾乃修仙之人。下个望夜亥正，血室引魂。你夺他身，我借你养伤。待我复原，另择肉身。","……","魂"],
	[HERO,"又是墨字。易身之后，家书仍须照寄。银数照旧。‘领’字右边少一笔，切记。"],
	["","你抽出收条，压在手记最后一行。两列歪字一模一样，连顿笔留下的墨团都在同一处。滴漏落了一声。","……"],
	[HERO,"我以为他真嫌我笨。原来叫我写那十遍，是给他描的。"]
]
const AFTER = [
	["","第三滴落下。残符浮起一寸，纸背冷焰照出一只漆黑的手。你收住气，符又落回桌面。","！","魂"],
	[HERO,"修仙……真有人能把身子丢了，还活着。"],
	[HERO,"到下个月，他拿我的手给家里写信。娘认得这个字，她会信的。","……"]
]
const FRIEND = [
	["","顾嘉诚把手按上同一幅图，也依着漏声吐气三回。纸符一动不动。他退开一步，卸下弩上的响箭。"],
	[GU,"我爹给仙师磕过三天头。我还笑他钱多。……居然真有。","！"],
	[GU,"那东西能从一个人身上搬到另一个人身上。你叫我一弩射穿谁？射穿你？"],
	[HERO,"所以得等它出来。你能把这间屋里的线，倒过来接么？"],
	[GU,"能。先找找，哪根还拴着大师兄。"]
]
const ALONE = [
	["","你把空蒲团往旁边挪了一格。顾嘉诚的名字正压在窑道图那一圈排水孔旁。铜尺滚到地上，两短一长。"],
	[HERO,"他来找我那晚，是真打算把我也带出去。","……"],
	[HERO,"得先听听，井底还有没有人应我。"]
]

func team() -> Array:
	return [GU] if s.FLAG_ROUTE_ALLY else []

func render() -> Dictionary:
	match m.phase:
		"leave":
			intro(2,"B","偷天换日 · 两日","“外堡留了两日的药。第三天鸡叫，我要在桌上瞧见你抄的字。别进我屋替我收拾，你记不住东西原来放在哪儿。”","到谷门送师父离谷",false)
			talk(MASTER,"","晨")
			v.spawn = "O"
			v.checkpoint = "第三幕 · 离谷两日"
			add("send","收起字帖，目送药车出谷")
		"tools":
			var missing: Array = []
			for k in TOOLS:
				if (k!="case" or not s.FLAG_ROUTE_ALLY) and not m.tools.has(k): missing.append(k)
			var hint := "顾压住门纸，你用夹子。师父左手按锁两回，右手才收钥匙。" if s.FLAG_ROUTE_ALLY else "师父说顾回外堡送弩去了。可顾铺上还放着他的弩匣。"
			intro(2,TOOLS[missing[0]][0] if not missing.is_empty() else "D","门纸与内闩",hint+"\n带上能照原样放回去的东西。","备齐工具，从药庐月门入内",false)
			for k in missing: add(k,TOOLS[k][1],"不另耗时",TOOLS[k][0])
			if missing.is_empty(): add("seal","用晒药夹托住封纸","","D")
			v.fx = "晨"
		"door":
			intro(2,"D","月门 · 不能碰蜡","封纸已夹到门背。锁舌在门板里面，外头一根弯钩正好够到它。")
			add("bar","用井钩提起内闩")
		"threshold":
			intro(5,"A","月门内槛","门后悬一排药秤。西阁地上有两行脚印，一行进去，一行原样退回。","登西梯，留下回来的路",false)
			add("study","找药斗和秤钩")
		"room":
			var room := str(m.room)
			var text: String = {"scale":"三只药斗静止。帘后露出一小截刻槽。门框上是一排黑针。","vent":"风沿铜管进来。想下去，得先把瘴气全引进东边那只瓮。","sand":"九块毒砂砖。铜镜里有一只漆黑的手，和平日见到的那只相反。"}[room]
			if m.returning: text = "退回去，把这间屋照原样摆好。错过的警针收不回来，但还能避免新的痕迹。"
			intro(5,DOORS[room],TITLES[room],text,"靠近机关"+("，从里面落闩" if m.returning else "，先看再动"),false)
			if room=="sand":
				if not m.returning: v.checkpoint = "第三幕 · D2 踏砂前"
				elif s.VAR_SUSPICION+4*m.traces.size()<100: v.checkpoint = "第三幕 · D2 账室撤离前"
			add("inside",("落下安全闩" if m.returning else "查看机关"))
		"puzzle":
			match m.room:
				"scale": scales_view()
				"vent": pipes_view()
				"sand": sand_view()
			add("restart","拉环复位","本房退回起点。不会消除药痕。")
			add("guide","收起磨痕" if m.help else "察看磨痕","不走拍。不知道下一步时可以看机关留下的痕迹。")
			if m.returning: add("leave_dirty","不复原便离开","需再次确认。本房会留下药痕。")
		"warn":
			intro(5,DOORS[m.room],"药痕 · 留下证据","师父回来一看便知有人动过这里。"+("这间已有警针，痕迹不重复计。" if m.traces.has(m.room) else "D3 怀疑会增加 4。"))
			add("stay","我再试一遍")
			add("accept","确认留下痕迹")
		"desk_entry":
			intro(5,"G","账室 · 两排针孔","砂砖后的内闩松了。一叠抄账纸压在两排针孔上，手记夹在中间。","到西阁账匣，进内室",false)
			add("desk","掀开账室内闩")
		"desk","drawer","names","plan","beam":
			desk_view()
		"words":
			dialogue(5,"G","一张练了几十遍的收条",WORDS,team(),"夜","把残卷摊在灯下")
		"breath":
			intro(5,"G","三滴水 · 试符","残卷的第一张图与那本吐纳诀开头相同。跟着漏声一滴一吐。","试符不消耗符，也不增加功力")
			board(["..."],"逐格随漏声吐气，已经亮起的格子表示完成。")
			for n in 3: cell(n+1,1,"息" if n<m.breathe else "滴",MINT if n<m.breathe else SLATE,"exhale")
			add("exhale","随第 %d 滴水吐气" % (m.breathe+1))
			v.fx = "魂"
		"truth":
			dialogue(5,"G","下一个望夜",AFTER+(FRIEND if s.FLAG_ROUTE_ALLY else ALONE),team(),"魂","原路撤回，三房复原")
		"stairs":
			intro(5,"C","西阁 · 留条退路","三道机关已经过了一遍。书阁南沿有一架折梯，从上面就能解开搭扣。","放下书梯，退回月门",false)
			add("ladder","解开搭扣，放下书梯")
		"reseal":
			intro(5,"A","月门 · 夹纸","门纸留在夹子上。借旧折痕，左角对上锁扣，右角压回门框。","由南廊回月门，贴回原来的纸",false)
			add("reseal","沿旧折痕复封")
		"rope":
			intro(2,"M","月门外 · 吊梯","从上层放下这架吊梯，就能从柴棚直接上来。以后进药庐施工要走灰道。","从月门旁放梯",false)
			v.spawn = "D"
			add("rope","松开棘轮，放下吊梯")
		"home":
			intro(2,"H","十个领字","回到铺位，你照旧抄到第十遍。明早鸡叫以前，把字帖留在桌上。","照着原来的收条收笔",false)
			var future := mini(100,s.VAR_SUSPICION+4*m.traces.size())
			if future<100: v.checkpoint="第三幕 · D2 交字帖前"
			else: v.goal="返谷即满百。可退回第三幕开头重破机关。"
			add("crooked","仍旧故意少写一笔","三房共 %d 处痕迹，次晨每处怀疑 +4，结至 %d。" % [m.traces.size(),future])
	if m.phase not in ["leave","tools"]:
		v.fx = "夜" if m.returning or m.get("room","")=="vent" else "晨"
		if m.phase in ["words","truth","breath"]: v.fx = "魂"
		if m.phase=="puzzle": v.fx = "毒"
		if s.FLAG_ROUTE_ALLY and v.map==5: v.cast = [GU]
	var phase := "辰"
	if m.day==1:
		if m.phase in ["room","puzzle"]: phase="午" if m.room=="scale" else "夜"
	elif m.returning: phase = "夜"
	elif m.phase not in ["room","puzzle"]: phase = "午"
	var periods := {"辰":"昼 2/2　夜 1/1","午":"昼 1/2　夜 1/1","夜":"昼 0/2　夜 1/1"}
	v.status = "D%d · %s　%s　药痕 %d/3" % [m.day,phase,periods[phase],m.traces.size()]
	return v

func enter_room(which: String) -> void:
	m.room = which
	if which == "sand" and not m.returning: m.day = 2
	if which == "desk":
		go("desk_entry")
	elif which=="stairs":
		go("stairs")
	else:
		go("room")

func reset_room() -> void:
	m.help = int(m.mistakes.get(m.room,0))>=2
	m.guided_step = 0
	match m.room:
		"scale":
			m.hooks = [5,2,3,0,0] if m.returning else [2,3,5,0,0]
			m.drapes = m.returning
			m.hand = 0
			m.pos = "A3" if m.returning else "E5"
		"vent":
			m.pos = "E4" if m.returning else "E5"
			m.pipes = 0 if m.returning else 2
			m.wind = m.returning
			m.mirror = false
		"sand":
			m.pos = "D1" if m.returning else "B5"
			m.mirror = m.returning
			m.index = 0

func smear() -> bool:
	if m.traces.has(m.room): return false
	m.traces.append(m.room)
	return true

func mistake(text: String) -> void:
	m.mistakes[m.room] += 1
	var fresh := smear()
	reset_room()
	note(text+(" 留痕，返谷 +4。" if fresh else " 药痕不再增加。")+(" 逐步指引已亮。" if m.help else ""))

func room_won() -> void:
	var old: String = m.room
	var text: String
	if m.returning: text = "已复原。"
	else: text = {"scale":"三杆齐平，毒针缩回门框。","vent":"瘴气流入黑瓮，瓮底露出一圈暗梯。","sand":"第七声木扣落定，门槛松开。"}[old]
	note(TITLES[old]+" · "+text)
	enter_room(BROOM[old] if m.returning else FROOM[old])

func scales_view() -> void:
	var want := [2,3,5,0,0] if m.returning else [5,2,3,0,0]
	var done: bool = m.hooks==want and m.hand==0
	var expl := "揭开挡尘帘，拿起一斗，再点空钩挂下。E 是空钉。"
	if m.drapes: expl = "坠铁刻槽依次为五、二、三。每次只能提一只斗，空钩才可挂。"
	if m.returning: expl = "入门时从左至右是二、三、五、空。回摆齐，合帘，再拔内闩。"
	if s.FLAG_ROUTE_ALLY: expl += " 顾可临时托一只。"
	if m.help:
		expl += "\n"+hook_hint(want)
	intro(5,"D","药斗认秤 · "+("退" if m.returning else "入"),expl,"手中 "+("空" if m.hand==0 else str(m.hand))+"　站在秤下，点斗拿放")
	board(["#...#",".....",".....",".....","....."],"B、C、D 秤钩，E 备用。点物后沿第三行就位。E3 验秤，E5 拔闩。")
	if not s.FLAG_ROUTE_ALLY: mark("A2","闩",SLATE)
	mark("E4","验",SLATE)
	for k in 3: cell(k+2,1,str([5,2,3][k]) if m.drapes else "帘",MINT if m.drapes else SLATE)
	for k in (5 if s.FLAG_ROUTE_ALLY else 4):
		var val := int(m.hooks[k])
		var label := "顾" if k==4 else ABC[k+1]
		var usable: bool = ((val==0) != (m.hand==0)) and m.drapes
		var id := "hook"+str(k)
		if usable: add(id,("移到 "+label if m.hand!=0 else "提起 "+label+" · "+str(val)))
		cell(1 if k==4 else k+2,2,("顾" if k==4 and val==0 else ("空" if val==0 else str(val))),MINT if val==want[k] else GOLD,id if usable else "")
	mark(m.pos,"我",GOLD)
	if not m.drapes and not m.returning: add("show","从第三行逐一掀帘")
	elif m.returning and m.drapes: add("cover","合三帘","仅能在各斗归位，双手空出时合帘。","",not done)
	elif m.returning and done: add("check","退回 E5 拔内闩")
	else: add("check","在 E3 拉验秤索","错拉会留下警针。")

func hook_hint(goal: Array) -> String:
	if not m.drapes: return "拔闩离开。" if m.returning else "先掀帘。"
	if m.hand:
		var target := goal.find(m.hand)
		if m.hooks[target]!=0: target = m.hooks.find(0)
		return "挂到 "+("顾的弩臂" if target==4 else ABC[target+1])+"。"
	for i in 3:
		if m.hooks[i]==0:
			var source: int = m.hooks.find(goal[i])
			return "从"+("顾的弩臂" if source==4 else ABC[source+1])+"提斗，移至 "+ABC[i+1]+"。"
	for i in 3:
		if m.hooks[i]!=goal[i]: return "先把 "+ABC[i+1]+" 上的斗移到 E。"
	return "合帘复位。" if m.returning else "三杆齐平，拉索。"

func play_scales(key: String) -> void:
	if key.begins_with("hook"):
		var idx := int(key.substr(4))
		var old := int(m.hooks[idx])
		m.hooks[idx] = m.hand
		m.hand = old
		m.pos = "A3" if idx==4 else ABC[idx+1]+"3"
	elif key=="show":
		m.pos="E3"
		m.drapes = true
	elif key=="cover":
		m.pos="E5"
		m.drapes = false
	elif m.returning and not m.drapes and m.hand==0 and m.hooks==[2,3,5,0,0]: room_won()
	elif not m.returning and m.hooks==[5,2,3,0,0] and m.hand==0 and m.drapes: room_won()
	else: mistake("黑针击瓷，秤房复位。")

func pipes_view() -> void:
	var hint := "B4 左板转左与中，D4 右板转中与右。C5 转三管。"
	if not m.mirror and not s.FLAG_ROUTE_ALLY: hint = "E4 有铜镜，可以看清板下连杆。铜管通成一横，黑瓮才接得住毒瘴。"
	if m.returning: hint = "E4 关风再走。还原成横、竖、横，回到 E5。"
	if m.wind: hint = "风还开着，关闭后跷板才解锁。"
	if m.help:
		var route: Array = REVERSE if m.returning else ROUTE
		if m.wind: hint = "先关闭风闸。"
		elif m.guided_step<0: hint = "偏离了磨痕。拉环复位可重新循迹。"
		elif m.guided_step+1<route.size(): hint += " 下一格 "+route[m.guided_step+1]+"。"
		else: hint = "回摆完成，收闩。" if m.returning else "三管已通，拉闸。"
	intro(5,"E","引瘴归瓮 · "+m.pos,hint,"仅进板时转管。绕第六行走，C4 是泄毒口")
	board(["#####","##铃##",".....","#.~..",".....","....."],"左 B4　中 C5　右 D4。踩“泄”或错误开闸会响铃。")
	mark("A3","源",VIOLET)
	mark("E3","瓮",MINT)
	for i in 3:
		var vert := (int(m.pipes)&(4>>i))!=0
		cell(i+2,3,"│" if vert else "─",VIOLET if vert else MINT)
	var labels := {"B4":"左","C4":"泄","D4":"右","E4":"闸","C5":"中","E5":"入"}
	for p in labels: mark(p,labels[p],RED if p=="C4" else AZURE)
	for c in v.board.cells:
		if xy(c.x,c.y)==m.pos:
			c.text = "我"
			c.color = GOLD
	if not labels.has(m.pos): mark(m.pos,"我",GOLD)
	if m.wind: add("shut","关风，解跷板")
	else:
		if m.pos=="E4":
			if not m.mirror: add("reflect","用铜镜照板下")
			if not m.returning: add("check","开闸验风","错开会留下一枚药痕。")
		if m.pos=="E5" and m.returning: add("check","收回风室内闩","检查是否回到横、竖、横。")
		grid_moves(m.pos,VENT,{},{"C4":"泄毒口，踏上会立刻响铃。"})

func play_pipes(key: String) -> void:
	if key=="shut": m.wind = false
	elif key=="reflect":
		m.mirror = true
		note("左板牵左中，右板牵中右，中板一动三管都转。")
	elif key=="check":
		if m.pipes==(2 if m.returning else 0): room_won()
		else: mistake("铜管不齐，蜂铃响了。")
	else:
		var route: Array = REVERSE if m.returning else ROUTE
		m.pos = step_from(m.pos,key)
		if m.pos=="C4":
			mistake("脚下是泄毒口！")
			return
		m.pipes = int(m.pipes)^int(SWITCHES.get(m.pos,0))
		if m.guided_step>=0 and m.guided_step+1<route.size() and route[m.guided_step+1]==m.pos: m.guided_step += 1
		else: m.guided_step = -1

func sand_view() -> void:
	var hint := "铜镜积了一层水汽。实物缺口在左边，镜里却在右边。"
	if m.mirror:
		hint = "门外缺角在左，镜中在右。镜里那只黑手套戴在右手上。按脚印数字依次走。" if not m.returning else "退路安全闩已压住。倒走刚才的足印，回到 B5 拉绳重新铺砂。"
		if s.FLAG_ROUTE_ALLY and not m.returning: hint = "师父那只手套，几时换到右手去了？镜中数字照着走，左右要翻回来。"
		if m.help: hint += " 下一格 "+SAND[(7-m.index) if m.returning else (1+m.index)]+"。" if m.index<8 else "拉绳。"
	intro(5,"F","左手印 · "+m.pos,hint,"左为脚下，右为镜中。入 B5，出 D1" if not m.returning else "倒序返回，序号从七到一")
	board(["###. ###.","#... #...","#... #...","#... #...","#.## #.##"],"左边九砖的列为 B、C、D。一步一扣，踩错弹回。")
	if m.mirror:
		for i in 7:
			var printed: String = REFLECT[i]
			var p: String = SAND[i+1]
			cell(6+ABC.find(printed.left(1)),int(printed.substr(1)),str(i+1),VIOLET)
			if (not m.returning and i+1<m.index) or (m.returning and i+1<8-m.index):
				mark(p,str(i+1),MINT)
		if m.pos!="B5": mark("B5","入",MINT)
		if m.pos!="D1": mark("D1","出",MINT)
	mark(m.pos,"我",GOLD)
	if not m.mirror: add("wipe","抹开镜面水汽")
	elif m.index==8: add("pull","B5 拉绳，重新铺砂")
	else: grid_moves(m.pos,TILES)

func play_sand(key: String) -> void:
	if key=="wipe": m.mirror = true
	elif key=="pull": room_won()
	else:
		var dest := step_from(m.pos,key)
		var idx: int = 7-m.index if m.returning else 1+m.index
		if dest!=SAND[idx]:
			mistake("紫砂喷起，门槛把人弹回原处。")
			return
		m.pos = dest
		m.index += 1
		if not m.returning and m.index==8: room_won()

func desk_view() -> void:
	var msg := "先拿残卷、拓人名与暗线。图上的梁底暗扣藏着第四件东西。"
	var options: Array = [["drawer","A3 · 拉底抽","残卷"],["names","C3 · 揭双层账页","手记"],["plan","E3 · 掀案板","机括图"],["beam","E4 · 查看梁底","残符"]]
	intro(5,"G","账室 · 四件证物",msg,"已放入纸夹 %d/4　取齐后在灯下核对收条" % m.desk.size())
	board(["#####",".....",".....","....."],"第 3、4 行可走。选择案位即沿案前移动，向北调查。")
	for entry in options:
		var idx := options.find(entry)
		var have: bool = m.desk.has(entry[0])
		var on: bool = m.phase=="desk" and not have
		cell([1,3,5,5][idx],[3,3,3,4][idx],entry[2],MINT if have else GOLD,entry[0] if on else "")
		if on: add(entry[0],entry[1])
	match m.phase:
		"desk":
			if m.desk.size()==4: add("bundle","C3 · 把收条和手记叠在灯下")
		"drawer":
			v.text = "按秤杆齐平时从左到右的刻槽数，点开三齿。抽页后以等厚白纸补回。\n已按　"+m.input
			for n in ["2","3","5"]: add("n"+n,n+" 道槽")
		"names":
			v.text = "双层账页藏在第二排针孔下。请从左到右，用炭条擦出三列。\n谭祥贵　　　顾嘉诚　　　三徒\n已拓 %d 列" % m.input.length()
			for n in 3: add("n"+str(n),["谭祥贵","顾嘉诚","三徒"][n])
		"plan":
			v.text = "把三段暗线都拼成横向，再压下拓纸。图上有窑下排水孔、前院灰道、密室伏弩。"
			for i in 3:
				var name: String = ["左","中","右"][i]
				var sign_text: String = "竖" if int(m.drawing)&(4>>i) else "横"
				add("flip"+str(i),name+" · "+sign_text+"　转动")
			add("rub","三横拓图")
		"beam":
			v.text = "图上左扣先下，右扣后提。厚度相同的空白纸留在梁内。"
			if m.input=="": add("left","压住左扣")
			add("right","用晒药夹提右扣")
	if m.phase!="desk": add("desk","放下，回到账案")

func desk_done() -> void:
	m.desk.append(m.phase)
	note("收入纸夹："+{"drawer":"《长春功》残卷","names":"夺舍手记拓本","plan":"密室机括图","beam":"残缺火球符"}[m.phase])
	go("desk")

func play_desk(key: String) -> void:
	if key=="desk":
		go("desk")
		return
	match m.phase:
		"desk":
			if key=="beam" and not m.desk.has("plan"):
				note("梁里有风，得先看机括图。")
			elif key=="bundle":
				for name in ["《长春功》残卷","夺舍手记","密室机括图"]: evidence(name)
				s.ITEM_CULT_TALISMAN = true
				s.facts["账室四件"] = true
				go("words")
			else:
				m.input = ""
				m.drawing = 2
				go(key)
		"drawer","names":
			var correct := "523" if m.phase=="drawer" else "012"
			m.input += key.right(1)
			if not correct.begins_with(m.input):
				m.input = ""
				note("空扣弹回。回到第一道，从左往右。")
			elif m.input==correct: desk_done()
		"plan":
			if key!="rub": m.drawing = int(m.drawing)^(4>>int(key.right(1)))
			elif m.drawing==0: desk_done()
			else: note("线没有接通。把竖着的铜片转横。")
		"beam":
			if key=="left": m.input = "L"
			elif m.input=="L": desk_done()
			else: note("右扣弹回，先压左边。")

func play(key: String) -> void:
	match m.phase:
		"leave": go("tools")
		"tools":
			if key=="seal": go("door")
			else:
				m.tools.append(key)
				if key=="case": note("匣里空了一条弩臂的位置。记下轮廓。")
		"door": go("threshold")
		"threshold": enter_room("scale")
		"room":
			reset_room()
			go("puzzle")
		"puzzle":
			match key:
				"restart": reset_room()
				"guide": m.help = not m.help
				"leave_dirty": go("warn")
				_:
					if m.room=="scale": play_scales(key)
					elif m.room=="vent": play_pipes(key)
					else: play_sand(key)
		"warn":
			if key=="stay": go("puzzle")
			else:
				smear()
				enter_room(BROOM[m.room])
		"desk_entry": go("desk")
		"desk","drawer","names","plan","beam": play_desk(key)
		"words":
			m.breathe = 0
			advance_dialog(WORDS,"breath")
		"breath":
			m.breathe += 1
			if m.breathe==3: go("truth")
		"truth":
			var lines: Array = AFTER+(FRIEND if s.FLAG_ROUTE_ALLY else ALONE)
			if m.line+1==lines.size():
				m.returning = true
				enter_room("sand")
			else: m.line += 1
		"stairs":
			s.facts["书梯"] = true
			go("reseal")
		"reseal": go("rope")
		"rope":
			s.facts["吊梯"] = true
			go("home")
		"home":
			s.facts["药痕"] = m.traces.duplicate()
			m.day = 3
			shift("plan","return")

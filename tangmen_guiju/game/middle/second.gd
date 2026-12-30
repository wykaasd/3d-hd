extends "common.gd"
## D0。门闩与泥印互不依赖。选择前布尔默认值不能触发顾的单人过场。
const BREAKFAST = [
	["","木勺碰碗两轻一重。三碗粥端上桌，顾嘉诚取走一碗，师父戴黑蚕丝手套的左手按住了第三只。"],
	[MASTER,"祥贵替我押药去绵州了。那孩子嘴笨，路上少不得吃亏。我多给了他二钱银子。"],
	[GU,"他连我这半碗都要刮干净，今儿舍得空着肚子走？","？"],
	[MASTER,"你倒惦记他。等他挣回脚钱，你替他算账。老三，少熬一碗，谷里米贵。"],
	["","师父把碗扣到桌角，沿着井边的泥径往后山去了。"],
	[HERO,"是，师父。那二钱……记哪本账上？"],
	[MASTER,"你自己的安家银都还不会领，倒来管我的账。先把“领”字再写十遍。"],
	[HERO,"半个时辰前才封的谷门，押货的车从哪儿出去？且去验验蜡，再比一比泥里的鞋印。","……"]
]
const CONFRONT = [
	["","顾嘉诚从柴棚赶过来，抢先一步挡在井边，一只带棘齿的脚箍砸在井沿。"],
	[GU,"土包子，我问你。大师兄押的什么货，得给货留一截脚脖子？","？"],
	["","你袖里的碎布挂在箍齿上。顾嘉诚拿自己的弩套贴上去，三道补线，针脚一针不差。","……"],
	[GU,"上个月我嫌弩套补得丑。他拆了又缝，缝了又拆。就这三道。他说山里走夜路，摸得出来。"],
	["","脚箍咬合两声。顾嘉诚举起弩，直指后山。","怒"],
	[GU,"这箍往里收一齿，骨头就得错一寸。活人早疼死了。师父还要我做四只，说是炼铁骨傀用。","怒"],
	[HERO,"你确定是他？拿错一步，咱俩也得下去。"],
	[GU,"我不知道。我要下去认。哪怕里头只剩一只手，还晓得替人补东西，我也得把他带上来。"],
	["","顾嘉诚压下弩口，倒转弩柄，把弩放到你们两人中间。"],
	[GU,"寒毒那回，你替我把了脉，没替我报丧。今儿也别报。你说实话，我去盯唐明伟。真是他干的，这门户我来清。","！"]
]
const CAPTURE = [
	["","你将铁牌缝回腰带。二更过半，顾嘉诚一个人到了窑门外。他不知道运渣斗能绕开正门。"],
	["","顾嘉诚拔出短销，摘下第一根响线。门后，一只漆黑的左手隔着栅栏拉动第二根。"],
	["","弩弦压住铃声。顾嘉诚右臂中弩，跪在斗沿，折下一截弩臂塞进链槽。","！","血"],
	[MASTER,"我叫你做四只，你倒急着来试第五只。留着这双手，月圆还有用。","","血"],
	["","师父把顾嘉诚拖下窑侧暗梯，扣住脚镣。铁壁传来两短一长。百毒谷前院的井桶跟着颤了三下。","……","夜"]
]
const PATH = ["A4","B4","B3","C3","D3","E3","F3","F2","G2"]
const ROUTE = {"A4":"B4","B4":"B3","B3":"C3","C3":"D3","D3":"E3","E3":"F3","F3":"F2","F2":"G2"}

func render() -> Dictionary:
	match m.phase:
		"start":
			intro(2,"O","毒窑空人 · 三只饭碗","天刚发白。米缸见底，锅里还剩三碗稀粥。","到井边饭桌，照常摆三副碗筷",false)
			v.checkpoint = "第二幕 · 毒窑空人"
			v.cast = [GU,MASTER]
			add("serve","把第三只碗也摆上")
		"breakfast":
			dialogue(2,"O","押货的人没来吃饭",BREAKFAST,[GU,MASTER],"晨","查一查押货的事")
		"yard": yard()
		"stool":
			intro(2,"I","碗底还热","锅底刮出小半碗，碗沿缺了一角。方凳上那道浅坑，是他半夜回来摸碗留下的。","去方凳扣好碗，或把粥送回灶间",false)
			add("bowl","放到旧方凳上")
			add("pour","倒回米缸","不记因果，离谷前还可以改主意。","N")
		"bowl":
			intro(2,"I","缺口朝外","方凳北面贴墙。大师兄从南边摸过来，先摸着缺口，才知道饭还给他留着。","把碗沿缺口转向南边，扣好盖子")
			board(["#墙#","...","#.#"],"上北下南。点碗旋转，按合盖检查。")
			mark("B2",["↑","→","↓","←"][m.turn],GOLD,"turn")
			mark("B3","我",MINT)
			add("turn","把碗转九十度")
			add("cover","缺口朝外，盖上碗")
			add("cancel","把碗拿回来")
		"wax":
			intro(2,"B","封蜡 · 半朵梅","门簿上，今晨的出谷木签一枚也没少。把门闩内外两截蜡纹推到一起，看花瓣还对不对得上。","左、右各向中央推一格")
			board(["...."],"两段蜡纹合成一朵梅，才知门闩有没有动。")
			if not m.left_wax: add("left_wax","左片向右推")
			if not m.right_wax: add("right_wax","右片向左推")
			cell(2 if m.left_wax else 1,1,"半梅",MINT if m.left_wax else GOLD,"" if m.left_wax else "left_wax")
			cell(3 if m.right_wax else 4,1,"半梅",MINT if m.right_wax else GOLD,"" if m.right_wax else "right_wax")
		"mud":
			intro(2,"C","泥径 · 鞋跟缺了一角","井水洗出一串泥脚印，到了后栅，双印变成一道拖痕。鞋尖应朝着北边栅门。","转动鞋样。缺口重合后按下鞋底")
			board(["#.#","...","#.#"],"北边是后栅。鞋面箭头朝向脚尖，右跟留有缺口。")
			mark("B1","栅",MINT)
			mark("B2",["↓","←","↑","→"][m.turn],GOLD,"turn")
			mark("B3","井",AZURE)
			add("turn","鞋样顺时针转九十度")
			add("compare","压住鞋样比右跟")
		"hook":
			intro(2,"O","二更 · 只剩一盏灯","丹房窗里只剩一盏灯。你把领银收条夹回十两汇票存根，井绳上挂着那只长钩。","井边取钩",false)
			v.checkpoint = "第二幕 · D0 夜探前"
			add("hook","从井绳解下长钩")
		"gate":
			intro(2,"C","后栅 · 下闩","上闩封着蜡。透过木缝，能看见下面那根闩只卡住了一头。","从内侧提起下栓",false)
			add("enter","井钩穿缝，提下栓")
		"turnstile":
			intro(3,"B","四拍栈道","远处的窑门只留一线橙光。水轮一转四响，先听拍子。木鸢的扫光打不进芦席棚。","靠近栈板闸，查水轮的缺齿",false)
			add("cross","踏上栈板","每次走格或等待才走一拍。查看提示不走拍。")
		"trail": trail()
		"pit":
			intro(3,"G","废药坑 · 白灰石","过了木鸢的扫光，白灰石旁斜着一柄竹耙。药渣里露出方方的一角。","到坑边捡起竹耙",false)
			add("rake","拾起竹耙，探向灰底")
		"rake":
			intro(3,"G","废药坑 · 方棱","灰里露出一道方棱。竹耙从最下格伸入，钩住中间那道棱，再上拉。","用竹耙取出重物")
			board([".","." ,"."],"上为坑沿，下为淤泥。先对准再拉。")
			cell(1,1,"沿",SLATE)
			cell(1,2,"耙" if m.aimed else "棱",GOLD,"aim" if not m.aimed else "pull")
			cell(1,3,"泥" if m.aimed else "耙",SLATE)
			if not m.aimed: add("aim","竹耙向上移一格")
			add("pull","向上拉")
		"evidence":
			intro(3,"G","断铆钉","铁牌反刻着“谭祥贵”。一截布缠在断铆钉上。" if m.flipped else "一面铁牌，刻的是看窑人的名字。转一转，背面有东西钩着。","两件证物都要带回")
			if not m.flipped: add("flip","翻到牌背，转向断铆")
			else: add("cloth","挑开断铆上的黑布")
		"slit":
			var clue: Array = ["黑血碎布上有三道补线。窑门被铆死，门缝下有一道湿痕。","白巾贴在窑缝下。听，门里有东西拖过。","一声拖链。白巾上还没有血。"]
			intro(3,"L","窑缝 · 门里有人",clue[m.look],"沿窑门外侧绕到窑缝，压巾后等两拍",m.look>0)
			add("press" if m.look==0 else "wait","把白巾压在缝下" if m.look==0 else "再等一拍")
			if m.look>0: shortcut("wait","wait")
		"knock":
			intro(3,"L","被截断的第三声","黑滴从门里渗出来，与布上的血一样。师兄听得懂灶间的饭号。两轻一重。","可以敲饭号，也可直接离开")
			beat_options()
			add("silent","别惊动里头","离开后不能再补这次饭号。铁牌留在身上。")
		"answer":
			intro(3,"L","第二下","门内回了两声轻响。第三声还没来得及落下，铁链猛地绷直，整扇门响了一声。")
			talk("","……","夜")
			add("promise","师兄，别撞。我记住这道门了。")
		"bucket":
			intro(3,"M","运渣斗 · 回程","牌、布和窑缝的血都对上了。石梯下方的绞盘还连着斗索。门封没动，斗索却磨得发亮。","去绞盘解开运渣斗，窑门仍旧锁死",false)
			add("ride","松绞盘，接通卸炭道")
		"unload":
			intro(3,"N","卸炭门 · 旧闩","斗索绕过了巡灯。你把井钩插进卸炭门的旧闩，往上一挑，露出一条能直回门坪的缝。","沿斗索通道到西侧卸炭门",false)
			add("back","挑开旧闩，退回前院")
		"well":
			intro(2,"O","有人拦在井台前","你才把井钩挂回去，一只半成的脚箍便横在面前。箍上打的麻绳结，你认得。","到井边见二师兄",false)
			v.spawn = "C"
			v.cast = [GU]
			add("face","听顾嘉诚说完")
		"face":
			dialogue(2,"O","这件事我管定了",CONFRONT,[GU],"夜","给他一个答复")
		"decision":
			intro(2,"O","证物在谁手里","牌还在你腰带里。他已经认出了布，没认出残缺的铆钉。","确认前可以收回决定")
			talk(HERO,"……","夜",[GU])
			add("tell","口述 · 我说，你听。","别问我证物藏哪儿。只凭口述，请他相信你。")
			add("badge","验验这道断铆。","铁牌是证物。验过仍旧收回。")
			add("hide","隐瞒 · 布在沟里捡的。","窑里没人。不跟他分工，他会一个人去认。")
		"badge":
			intro(2,"O","脚箍 · 断口相合","牌背缺一枚铆钉。把断口转向脚箍的东齿，再把牌按入凹槽。","验牌不会交出铁牌")
			board(["...",".#."],"铁牌的缺口须朝右，与东齿相合。")
			mark("B1",["↑","→","↓","←"][m.turn],GOLD,"turn")
			mark("C1","齿",MINT,"fit")
			add("turn","顺时针转九十度")
			add("fit","把铁牌插入凹口")
			add("cancel","收回铁牌")
		"ally":
			intro(2,"O","背靠背","断口合得上。牌你留着。你去查药庐，我看着那只黑手套。" if m.by_badge else "那晚你有一百个机会把我供出去。你说的话，我信。你查药庐，我盯人。","联手后免费学拆机，每七日能请顾盯梢一次")
			talk(GU,"！","夜",[GU])
			add("join","说定了，你我一人一头。","确认联手，此后不可反悔。")
			add("cancel","先不定")
		"solo":
			intro(2,"O","井底的回声","你怕，我懂。你可别拦我。","他会独自去查。隐瞒后仍有营救机会")
			talk(GU,"……","夜",[GU])
			add("cancel","且慢，我还有话说。")
			add("alone","把铁牌缝回腰带","确认独自隐忍，不再分工。")
		"shed":
			intro(2,"L","拆弩 · 顾嘉诚","我没给你送什么好东西。这把坏弩是叫你拆的。","在柴棚学拆机",false)
			talk(GU,"","夜")
			add("teach","摆开废弩")
		"lesson": lesson()
		"white":
			intro(2,"L","井钩上的白绳","先让它动不了，再让它叫不出声。最后才轮到你拆它的骨头。要我盯人，就系上白绳。","每周一次，抵当夜基础怀疑 4 点，不抵失误")
			talk(GU,"","夜")
			add("rest","收好短销，回屋等天亮")
		"capture":
			dialogue(3,"J","同夜 · 毒窑门外",CAPTURE,[GU,MASTER],"夜","天快亮了")
			v.spawn = "J"
	if m.phase not in ["start","breakfast","yard","wax","mud","stool","bowl"] and v.get("fx","") == "晨":
		v.fx = "夜"
	return v

func yard() -> void:
	var report := "谷门　"+("封蜡未断" if m.wax else "待查")+"　足迹　"+("朝后山" if m.mud else ("已有鞋样" if m.shoe else "缺鞋样"))
	var target := "B" if not m.wax else ("I" if not m.shoe else ("O" if not m.wet else ("C" if not m.mud else "H")))
	intro(2,target,"查一查押货的事",report+"\n三碗粥只动了两碗。谭的旧方凳还在，凳底垫着他补过的鞋样。","验门、验足印。等到二更前还能另留一碗粥",false)
	if not m.wax: add("ledger","读今晨车马簿，查封蜡","谷口铁门","B")
	if not m.shoe: add("shoe","取下方凳底的鞋样","右脚跟缺了一角。","I")
	if not m.wet: add("towel","去井边打湿白巾","泥印干了，得先擦一擦。","O")
	if not m.mud and m.shoe and m.wet: add("trace","到后栅擦开泥印","","C")
	if not m.porridge: add("porridge","刮出锅底的粥，给师兄留一碗","把缺口朝外，扣在旧方凳上。","N")
	if m.wax and m.mud: add("nightfall","回铺藏好收条，等到二更","入夜后不能再补留晨粥。","H")

func danger(p: String, t: int) -> bool:
	return (p in ["C3","F2"] and t%4>=2) or (p == "E3" and t%4 in [1,2])

func trail() -> void:
	var t: int = m.t
	var r := (t+1)%4
	var hazard := ("C3、F2 起瘴" if r>=2 else "两处瘴停")+"，"+("木鸢扫 E3" if r in [1,2] else "棚挡扫光")
	var message := "下一拍 "+str(r)+"　"+hazard+"。"
	if m.help:
		var dest: String = ROUTE.get(m.pos,"")
		message += "　落脚建议　"+("原地等一拍" if danger(dest,t+1) else dest)
	intro(3,"B","过栈道 · 四拍水轮",message,"到东北角 G2 拿铁牌。走与等都推进一拍")
	v.status = "二更 · 水轮 %d → %d　退点 %s" % [t%4,r,m.safe]
	v.fx = "毒" if r>=2 else "夜"
	# 与落脚判定同源，常态木板不能被通用棋盘误报成危险。
	var row2 := "###.." + ("~" if danger("F2",t+1) else ".") + "."
	var row3 := "#." + ("~" if danger("C3",t+1) else ".") + "." + ("~" if danger("E3",t+1) else ".") + ".#"
	board(["######窑",row2,row3,"..#####"],"红与紫预示下一拍的扫光和毒瘴，青字安全。D3 石棚避光。")
	mark("D2" if r in [0,3] else "E2","鸢",RED)
	var hints := {}
	for p in PATH:
		var symbol: String = {"A4":"入","C3":"板","D3":"棚","E3":"板","F2":"板","G2":"坑"}.get(p,"·")
		var color := MINT if p in ["D3","A4","G2"] else SLATE
		if danger(p,t+1):
			symbol = "扫" if p=="E3" else "瘴"
			color = RED if p=="E3" else VIOLET
			hints[p] = "危险！退回 "+m.safe+("，怀疑 +3" if m.hits<2 else "，不再加怀疑")
		if p==m.pos:
			symbol = "我"
			color = GOLD
		mark(p,symbol,color)
	grid_moves(m.pos,PATH,{},hints)
	add("wait","等一拍",hints.get(m.pos,"脚下安全"))
	shortcut("wait","wait")
	add("guide","收起落脚提示" if m.help else "察看白钉磨痕","只看下一步，不推进水轮。")

func start_study() -> void:
	m.day = 1
	m.traces = []
	m.mistakes = {"scale":0,"vent":0,"sand":0}
	m.tools = []
	m.desk = []
	m.help = false
	shift("study","leave")

func play(key: String) -> void:
	match m.phase:
		"start": go("breakfast")
		"breakfast": advance_dialog(BREAKFAST,"yard")
		"yard":
			match key:
				"ledger": go("wax")
				"porridge": go("stool")
				"shoe":
					m.shoe = true
					note("右跟缺了一角，泥里认得出来。")
				"towel":
					m.wet = true
					note("井水浸透了白巾。")
				"trace":
					m.turn = 0
					go("mud")
				"nightfall":
					s.facts["记得饭号"] = true
					go("hook")
		"stool":
			m.turn=0
			go("bowl" if key=="bowl" else "yard")
		"bowl":
			if key=="cancel": go("stool")
			elif key=="turn": m.turn=(m.turn+1)%4
			elif m.turn!=2: note("碗口还朝着墙角。")
			else:
				m.porridge = true
				karma("D0 留粥")
				note("碗底两轻一重。这是大师兄的饭号。")
				go("yard")
		"wax":
			m[key] = true
			if m.left_wax and m.right_wax:
				m.wax = true
				note("梅花完整。谷门昨夜封上后，一次也没开过。")
				go("yard")
		"mud":
			if key == "turn": m.turn = (m.turn+1)%4
			elif m.turn == 2:
				m.mud = true
				note("右跟吻合，鞋印朝北。师兄去了后山。")
				go("yard")
			else: note("右跟缺口还没对上。")
		"hook": go("gate")
		"gate": go("turnstile")
		"turnstile":
			m.t = 0
			m.pos = "A4"
			m.safe = "A4"
			go("trail")
		"trail":
			if key == "guide":
				m.help = not m.help
				return
			m.t += 1
			if key != "wait": m.pos = step_from(m.pos,key)
			if danger(m.pos,m.t):
				var hit: String = "木鸢扫中" if m.pos=="E3" else "踩中毒瘴"
				m.hits += 1
				if m.hits<=2 and not suspicion(hit,3): return
				m.pos = m.safe
				m.t = 0
				m.help = true
				note(hit+"！"+("怀疑 +3，" if m.hits<=2 else "警签已尽，")+"沿护索退回 "+m.safe+"。")
			elif m.pos=="D3": m.safe = "D3"
			elif m.pos=="G2":
				m.aimed = false
				go("pit")
		"pit": go("rake")
		"rake":
			if key == "aim": m.aimed = true
			elif m.aimed:
				evidence("看窑铁牌")
				m.flipped = false
				go("evidence")
			else: note("只耙到灰。中央还有一道方棱。")
		"evidence":
			if key == "flip": m.flipped = true
			else:
				evidence("黑血碎布")
				m.look = 0
				go("slit")
		"slit":
			m.look += 1
			if m.look>=3:
				s.facts["窑缝黑血"] = true
				m.beat = ""
				go("knock")
		"knock":
			if key == "silent": go("bucket")
			elif rhythm(key):
				karma("D0 敲饭号")
				go("answer")
		"answer": go("bucket")
		"bucket":
			s.facts["运渣斗"] = true
			go("unload")
		"unload":
			s.facts["卸炭门"] = true
			go("well")
		"well": go("face")
		"face": advance_dialog(CONFRONT,"decision")
		"decision":
			if key == "tell":
				if s.VAR_TRUST_GU >= 20:
					m.by_badge = false
					go("ally")
				else: note("顾嘉诚：要我拿命跟你赌，给我看一样硬东西。")
			elif key == "badge":
				m.turn = 0
				go("badge")
			else: go("solo")
		"badge":
			if key == "cancel": go("decision")
			elif key == "turn": m.turn = (m.turn+1)%4
			elif m.turn==1:
				m.by_badge = true
				go("ally")
			else: note("断铆还没咬住东边那颗齿，取回重摆。")
		"ally","solo":
			if key == "cancel":
				go("decision")
				return
			var together := key == "join"
			s.FLAG_ROUTE_ALLY = together
			s.facts["二幕选边"] = "联手" if together else "隐瞒"
			trust(15 if together else -5)
			if together: go("shed")
			else:
				s.facts["毒窖结局"] = "被擒"
				go("capture")
		"shed":
			m.lesson = 0
			go("lesson")
		"lesson":
			if learn(key): go("white")
		"white": start_study()
		"capture":
			if m.line+1==CAPTURE.size(): start_study()
			else: m.line += 1

extends RefCounted
## 搜检和返程。所有跨区动作都由主控确认已经抵达当前 POI 后提交。
const T = preload("res://finale/kit.gd")
const Farewell = preload("res://finale/farewell.gd")
const LOOT := ["黑套与试药簿","完整《长春功》","暖阳宝玉","低阶储物袋","升仙令线索","延寿灵药"]
const BREATH := ["沉息","引气","收掌"]
const BELLS := ["后山","丹房","通铺"]
const TICKS := ["人已出","证在身","药已封"]
const GOALS := {
	"stone":[6,"J","血室 · 白石榻","走到石榻旁，翻开唐明伟留下的黑手套。","雨声小了。地上的血槽不再沸腾。先搜衣，后开袋。最后一枚退锁还藏在石榻下。","用刀背挑开黑套"],
	"down":[6,"F","原路下坛","由西阶返回下池。","铜簧已经断了。越过两道熄灭的烛影，阶下还留着一串沉重的脚印。","跨下西血阶"],
	"tan":[6,"E","最后一班守夜","翻正大师兄的铁牌。","手掌里还缠着三道粗麻线。腰牌朝下，像是忘了交班。","解下麻绳和弟子牌"],
	"check_c":[6,"C","西笼 · 余水","沿西侧安全缺口到西笼。","",""],
	"ring":[6,"B","回到铜环","沿第十八行走回铜环。","你把最后一道铁索拨到墙边。手套、试药簿、炉鼎签，三样东西都在。","收起散落的行装"],
	"home_a":[6,"A","从里面开门","向南三格，拨开石闸。","闩在里侧。你也能碰到它了。","从里侧拨闩"],
	"entry_05":[5,"N","药庐 · 门背","过石门回药庐。","两声轻，一声重。门开了。门背那道血线也暗下去。","沿第十六列南行"],
	"rail":[5,"K","药庐 · 总轨","在总轨收起响线。","连弩尾齿已哑。把总轨扳回空位，免得下一个进来的人踩响。","切断牵傀线"],
	"desk":[5,"M","字帖","取走唐明伟临你的字帖。","满页歪歪斜斜的『领』。末笔的墨迹将将干透。","卷起三徒字帖"],
	"seal_h":[5,"H","暗阶锁板","封住灰道，再从月门出去。","墙内的冷风直通前院，石楔悬在暗阶上。","放下石楔"],
	"leave_05":[5,"A","月门内槛","离开药庐。","灯芯在水里沉下去，剩余的影子也都没了。","推开月门"],
	"entry_02":[2,"D","前院 · 月门","穿过檐廊踏步，回到交差桌。","天边已经泛白。你认得每一块青砖。","沿檐廊向西"],
	"slip":[2,"J","青羊渡回单","查交差桌第二屉。","一角油纸压在秤砣底下。青羊渡的红戳被水洇掉了一半。","抽出签收回单"],
	"bag":[2,"B","铁门内侧","循北阶下去，沿旧药路向西出谷。","门边的寄物筐里还压着顾家那只掉金的旧盏，旁边是一截备用弩柄。","取回顾的旧包"],
	"outer":[4,"A","外堡 · 雨棚外沿","不入闹市，从外沿上山。","天还没大亮。外堡城门半掩，来问话的人就快到了。","上青石山道"]
}

static func begin(s: Dictionary) -> void:
	var l: Dictionary = s.local
	l.five = true
	l.cp = "焚谷出蜀 · 返身"
	l.mode = "stone"
	l.loot = 0
	l.face = false
	l.angle = 0
	l.breath = 0
	l.signal_i = 0
	l.checks = []
	l.carry = false
	l.dose = false
	l.gate = ""

static func _companions(s: Dictionary) -> Array:
	return ["顾嘉诚"] if T.both(s) else []

static func _scene(s: Dictionary, title: String, at: String, goal: String, text: String, actions: Array, map_no: int = 6, fx: String = "晨", who: String = "") -> Dictionary:
	var v := T.page(title,at,goal,who,text,actions,fx,_companions(s))
	v.map = map_no
	if s.local.get("carry",false):
		v.status = "背着顾嘉诚 · 经大路出谷"
	return v

static func _travel(s: Dictionary) -> Dictionary:
	var l: Dictionary = s.local
	var data: Array = GOALS[l.mode]
	var label: String = data[5]
	var msg: String = data[4]
	if l.mode=="check_c":
		msg = "检修龛的挡水板卡住了。板后传来断断续续的咳嗽。" if s.cage_saved else "笼底积着黑水。那截断弩被水推到铁条边。"
		label = "抬起挡板" if s.cage_saved else "扳杆放水"
	if l.mode=="bag" and l.carry: msg+=" 你背紧他，腾出一只手取包。"
	if l.mode=="slip" and l.carry: msg="你把顾放在桌边坐稳。"+msg
	if l.mode=="outer" and s.cage_saved: msg="外哨车夫扶稳车尾。你把顾的右腿固定好，推着运药车走上青石山道。"
	if l.mode=="outer" and s.facts.has("裂甲回信"):
		msg+="\n码头上，两个年轻人正跟着唐铮卸货。一个肩上还搭着那件旧甲，拆了藤条，改成了垫肩。"
	var v := _scene(s,data[2],data[1],data[3],msg,[T.action("go_"+l.mode,label)],data[0],"晨" if data[0] in [1,2,4] else "雨")
	v.remote = false
	if l.mode in ["entry_05","entry_02","outer"]: v.spawn = data[1]
	return v

static func _loot_page(s: Dictionary) -> Dictionary:
	var l: Dictionary = s.local
	var a := []
	var text := ""
	var title: String = LOOT[mini(l.loot,5)]
	match l.mode:
		"key":
			text="一枚半截铜钥从空套里滚进铜环。左边一齿是亮的，右边全是锈。"
			a = [T.action("right","往右转"),T.action("left","往左转一格")]
		"leaf":
			text="夹板已翻面，断行与总诀首行正对。" if l.face else "木板底下压着反字。把残卷摊在旁边，断口朝向相反。"
			a = [T.action("flip","翻转夹板"),T.action("join","拼合残卷")]
		"gem":
			text="内襟第二条缝线后，有一块仍然发热的东西。"
			a=[T.action("jade","隔布取玉")]
		"bag_open":
			text="灰袋倒过来，一粒砂都没有。袋口那道浅纹，像极了完整功法的引气图。"
			a=[T.action("palm","翻到引气入掌"),T.action("shake","再倒一次")]
		"breathe":
			text="用返身时余下的一线气息。口诀是「沉息，引气，收掌」。已行 %d / 3 拍。"%l.breath
			for i in [1,2,0]: a.append(T.action("breath%d"%i,BREATH[i]))
		"thread":
			text="原主已死。灰袋口亮起一线细纹，掌心正暖。"
			a=[T.action("thread","点袋口浅纹")]
		"stow":
			text="袋内浮出六格浅青的光。先拿一件小物试试。"
			a=[T.action("stow","放入黑蚕丝手套")]
		"fetch":
			text="一声轻响，迟了半拍才落到底。黑手套已在袋中。"
			a=[T.action("fetch","取回手套作证")]
		"rubbing":
			text="袋底的信笺只留了半枚山印。纸上裂口向下，旧拓的断口向%s。"%["下","左","上","右"][l.angle]
			a=[T.action("turn","旧拓右转九十度"),T.action("match","将两个撕口合拢")]
		"bottle":
			text="袋外夹层硌着手。摸上去，像个拇指大的白瓷瓶。"
			a=[T.action("bottle","顶出瓷瓶，抹去蜡封")]
		"unlock":
			title="退锁"
			text="能给本家看的和不能见人的，分两包收好。榻下的退锁已经露出来。"
			a=[T.action("unlock","扳开退锁")]
	var v := _scene(s,title,"J","石榻搜检　%d / 6"%l.loot,text,a,6,"魂" if l.mode in ["thread","stow","fetch"] else "雨")
	v.status = "物证须留 · 记名纸须毁"
	if l.mode in ["stow","fetch","rubbing"]:
		var cells := []
		if l.mode=="fetch": cells.append({"x":1,"y":1,"text":"套","color":T.HERO})
		if l.mode=="rubbing":
			cells.append({"x":1,"y":1,"text":"↓","color":T.HERO})
			cells.append({"x":2,"y":1,"text":["↓","←","↑","→"][l.angle],"color":T.FRIEND})
		v.board = {"rows":["...","..."],"cells":cells,"legend":"信笺与旧拓的断口要相向。" if l.mode=="rubbing" else "低阶储物袋 · 六格，不能收活物"}
	return v

static func _office(s: Dictionary) -> Dictionary:
	var l: Dictionary = s.local
	match l.mode:
		"verify":
			var v := _scene(s,"笼中人","C","查清顾嘉诚的情况。","" if not s.cage_saved else "抓住我的衣领。",[],6,"雨")
			if s.cage_saved:
				v.text = ["挡板翻开，衣襟还在起伏。","气息很浅，人还在。","别放我下地……右腿使不上劲了。"][l.signal_i]
				v.actions = [T.action("save%d"%l.signal_i,["查气息","扶起顾","背人出龛"][l.signal_i])]
				if l.signal_i==2: v.speaker="顾嘉诚"
			else:
				v.text = ["积水退了，铁箍上露出一串磨损的字。","第五副。顾嘉诚。","你等到檐水落了三滴，腕下始终没有动静。"][l.signal_i]
				v.actions = [T.action("check%d"%l.signal_i,["核对脚箍号","摸脉","取弟子牌与断弩"][l.signal_i])]
			return v
		"receipt":
			return _scene(s,"骑缝印","J","认清收讫凭证。","回单上印着半枚红戳。你身上还留着师兄替你作保的那半枚。",[
				T.action("receipt","拼起存根和回单"),T.action("read","只看汇票存根")],2)
		"paper":
			return _scene(s,"六个名字","J","留证，抹去炉鼎的名字。","六张写着你名字的罐纸，一本记了十一条性命的试药簿。字帖已经在你袖中。",[
				T.action("paper","揭六张罐纸，与字帖封进纸匣"),T.action("ledger","再看一眼试药簿")],2)
		"ropes":
			var a := []
			for i in 3:
				a.append(T.action("rope%d"%i,BELLS[i]+(" · 已空" if i<l.signal_i else " · 拉索"),"按值牌先后叫人，等外哨回梆。",i<l.signal_i))
			return _scene(s,"空谷报更","J","后山 → 丹房 → 通铺。听到应梆再拉下一根。","湿透的绳尾排成一列。还有 %d 处未得到外哨回信。"%(3-l.signal_i),a,2)
		"checks":
			var a := []
			for i in 3:
				var has: bool = i in l.checks
				a.append(T.action("tick%d"%i,("已查 · " if has else "查看 · ")+TICKS[i],"",has))
			a.append(T.action("close","落防火石板，出闸","三处核验完成才能离谷。出去后不能折返。",l.checks.size()<3))
			return _scene(s,"最后一道门","B","出门后不再入谷。","三块值牌都翻在空面。再查一遍随身的东西，免得火起了才后悔。",a,2)
	return {}

static func view(s: Dictionary) -> Dictionary:
	var m: String = s.local.mode
	if GOALS.has(m): return _travel(s)
	if m in ["verify","receipt","paper","ropes","checks"]: return _office(s)
	if m in ["key","leaf","gem","bag_open","breathe","thread","stow","fetch","rubbing","bottle","unlock"]: return _loot_page(s)
	return Farewell.view(s)

static func _loot(s: Dictionary, id: String) -> void:
	var l: Dictionary = s.local
	match id:
		"right": s.note="锈齿卡住，向左试试。"
		"left":
			for item in ["黑蚕丝手套","试药簿原件","三徒炉鼎签"]: T.change(s,item)
			s.facts["榻底物证"] = true
			l.loot=1
			l.mode="leaf"
			s.note="石匣打开。黑套、试药簿另收，炉鼎签单放。"
		"flip": l.face=not l.face
		"join":
			if not l.face:
				s.note="两行字背对着，板下还藏着一面。"
				return
			T.change(s,"《长春功》残卷",-1)
			T.change(s,"完整《长春功》")
			s.facts["完整《长春功》"]=true
			l.loot=2
			T.lines(s,"总诀首行","J",[],[["三师弟","怪不得练不下去，他单把教人收功护脉的那一页撕下来藏这儿了。","！"]],"gem","晨")
		"jade":
			T.change(s,"暖阳宝玉")
			s.facts["暖阳宝玉"] = true
			l.loot=3
			T.lines(s,"暖阳宝玉","J",[],[["","琥珀光沿手套绕了半圈，在四处断开。下等伪灵根。玉能缓一回寒气，却改不了人的根骨。","……"]],"bag_open","晨")
		"shake": s.note="袋子倒空了，暗纹仍紧闭着。"
		"palm": l.mode="thread" if s.STATE_CHANGCHUN_LV4 else "breathe"
		"breath0","breath1","breath2":
			if int(id.right(1))!=l.breath:
				l.breath=0
				s.note="气息走岔。先沉下去，再引气，最后收掌。"
			else:
				l.breath+=1
				if l.breath==3: l.mode="thread"
		"thread":
			T.change(s,"低阶储物袋")
			s.facts["低阶储物袋"] = true
			l.mode="stow"
		"stow":
			T.change(s,"黑蚕丝手套",-1)
			l.mode="fetch"
		"fetch":
			T.change(s,"黑蚕丝手套")
			l.loot=4
			l.mode="rubbing"
		"turn": l.angle=(l.angle+1)%4
		"match":
			if l.angle!=2:
				s.note="山纹还差半枚。两处裂口应当上下相对。"
				return
			T.change(s,"升仙令线索")
			s.facts["升仙令线索"]="蜀道以北渡口 · 半枚缺角山印"
			l.loot=5
			T.lines(s,"半枚山纹","J",[],[["","『升仙令』。持令之人出了蜀道往北，到渡口换客船，向船家验那半枚缺角山印。"],["三师弟","北边渡口……这趟路，我自己去闯。"]],"bottle","晨")
		"bottle":
			T.change(s,"延寿灵药")
			s.facts["取延年丸"]=true
			l.loot=6
			T.lines(s,"延年丸","J",[],[["","白瓷瓶里只有一粒药。瓶底写着『凡人可服。培元补寿，不可拔奇毒、续死脉』。","……"]],"unlock","晨")
		"unlock":
			l.mode="down"
			s.facts["石榻搜检完成"]=true

static func _travel_next(s: Dictionary) -> void:
	var l: Dictionary = s.local
	match l.mode:
		"stone": l.mode="key"
		"down": l.mode="tan"
		"tan":
			T.change(s,"谭祥贵弟子牌")
			s.facts["翻正铁牌"]=true
			var high: bool = s.facts.get("谭祥贵挡镖",false)
			T.lines(s,"铁牌翻正","E",_companions(s),[
				["","你把那枚替你挡下的袖镖从背甲拔出来，裹进黑手套。三道补线还在，师兄的手松了。" if high else "你解开麻绳，替他合上双手。守夜的牌子翻到正面。","……"],
				["三师弟","大师兄，保单上那半枚骑缝印我还贴身收着，你安心走吧。" if high else "大师兄，往后用不着再替他守夜看门了。"]],"ring" if T.both(s) else "check_c","雨")
		"check_c":
			l.signal_i=0
			l.mode="verify"
		"ring": l.mode="home_a"
		"home_a": l.mode="entry_05"
		"entry_05": l.mode="rail"
		"rail": l.mode="desk"
		"desk":
			T.change(s,"三徒字帖")
			l.mode="seal_h"
		"seal_h":
			s.facts["灰道封闭"]=true
			l.mode="leave_05"
		"leave_05": l.mode="entry_02"
		"entry_02": l.mode="slip"
		"slip":
			l.carry=false
			l.mode="receipt"
		"bag":
			s.facts["旧药盏"]=true
			l.mode="checks"
			l.cp="焚谷出蜀 · 铁门内"
		"outer": Farewell.pavilion(s)

static func apply(s: Dictionary, id: String) -> void:
	var l: Dictionary = s.local
	if GOALS.has(l.mode):
		_travel_next(s)
		return
	match l.mode:
		"verify":
			l.signal_i+=1
			if l.signal_i==3:
				l.carry=s.cage_saved
				if s.cage_saved:
					s.facts["背出顾嘉诚"]=true
					T.lines(s,"再背一程","C",["顾嘉诚"],[["三师弟","抓稳了，这趟我只背你一个出去。"]],"ring","雨")
				else:
					T.change(s,"顾嘉诚弟子牌")
					T.change(s,"断弩")
					s.facts["验明西笼身份"]=true
					T.lines(s,"没有第三声","C",[],[["三师弟","二师兄……刚才那两声敲铁条的动静，我听见了。","……"]],"ring","雨")
		"receipt":
			if id=="read":
				s.note="存根只证明银子交给了驿柜，不能证明已经收到。"
				return
			T.change(s,"青羊渡签收回单")
			s.facts["青羊渡收讫"]=true
			T.lines(s,"骑缝印","J",_companions(s),[["","两半红戳终于合圆。青羊渡，收讫足银十两。旁边一枚沾着灶灰的指印，是娘的。","……"]],"paper","晨",2)
		"paper":
			if id=="ledger":
				s.note="前几页是私拆封镖的旧案，往后翻，整整十一个名字。"
				return
			T.change(s,"三徒字帖",-1)
			s.facts["罐纸入槽"]=6
			l.signal_i=0
			l.mode="ropes"
		"ropes":
			if int(id.right(1))!=l.signal_i:
				s.note="上一个值位还没收梆。先拉"+BELLS[l.signal_i]+"那根。"
				return
			s.note=BELLS[l.signal_i]+"传回应梆，值牌翻至「空」。"
			l.signal_i+=1
			if l.signal_i==3:
				l.mode="bag"
				l.carry=s.cage_saved
				s.facts["三处已空"]=true
		"checks":
			if id=="close":
				l.carry=false
				l.gate="仙凡殊途" if T.living(s) else "孤身苟道"
				l.mode="outside"
				s.facts["防火石板落下"]=true
			else:
				var i := int(id.right(1))
				l.checks.append(i)
				s.note=["三处都回了梆，谷里已空。","试药簿与黑手套封在油布里。","废瓮、毒窑、灰道都已封住。"][i]
		"key","leaf","gem","bag_open","breathe","thread","stow","fetch","rubbing","bottle","unlock": _loot(s,id)
		_: Farewell.apply(s,id)

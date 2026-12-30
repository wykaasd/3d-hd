extends RefCounted
## 第三战。所有窗口是回合状态，读档、暂停和反复看证物都不进计时。
const T = preload("res://finale/kit.gd")
const THROAT := 112 # (16,3)
const TITLE := "识海夺舍"
const TESTS := ["饿","愧","命"]
const STRIKE := [15,20,25]
const TEMPT := [
	"可怜见的，你老娘在青羊渡粥棚苦等了三天，一文钱也没领到手。把身子让给本座，我亲自替你把十两银子送到她手上。",
	"你那傻师兄胸口还吊着最后一口气呢。只要你缩到识海角落里别动弹，本座顺手便把那口活气还给他。",
	"瞧，连你写字爱少一笔的毛病本座都替你记着。撒手歇着吧，你娘年年都有银子花，两位师兄也能全须全尾地活着。"]
const EVIDENCE := [
	"手里的存根写着『已交驿，脚钱谷里出』，只证明寄出。它给我的新单子却填了『三徒自领』。错在收银人。把真单留在自己手里，嘴上顺它一句。",
	"假的三声都一样重　━ ━ ━。拿铁牌再敲灶间的饭号　╴╴ ━。大师兄听得懂。别追那道假影，只需骗它再靠近一步。",
	"纸上『领』字右边少一笔。他只学会了写错，却不知道我为什么手抖。两枚真印藏好，站到裂隙下方 (16,3)，把假的手印给它。"]
const TAKE := {
	"yang":["纯阳烈火散","收影点火","火印与胸前药包一同消耗，烧它按在纸上的影子。"],
	"seal":["残缺火球符","补最后一笔","消耗一张符，借它灌入的灵力催火，不要求修为。"],
	"flow":["长春功第四层","长春逆冲","保留修为、灵药和符纸。第四道气线逆冲白核。"]}
const BORROW := ["扣住假印","翻回真契","压上魂指"]

static func intro(s: Dictionary) -> void:
	var tale := [["","最后一口气断在半截。三点幽绿的火从唐明伟掌中冒出，忽地凝成人形，撞入你的眉心。","！","魂"],
		["残魂","废物老东西，连半寸药刀都躲不过。死得好，省得本座还要分你一半身子！","怒","魂"]]
	if T.both(s):
		tale.append_array([["","弩身穿过绿火，砸碎了身后的青口罐。顾用肩接住你，背靠石榻，弩臂向外。","！","血"],
			["顾嘉诚","见鬼，根本碰不着这团鬼火！土包子，外头这副身子二师兄替你守死了，你自个儿在里头给我争口气爬回来！","怒","血"]])
	else:
		tale.append(["三师弟","先把腰带扣死……绕过榻脚，再紧一圈。千万别栽进底下水池里。","……","血"])
	tale.append(["","红色从眼前褪尽。白榻倒悬，两块残碑上有着和铁柱一样的缺口。黑暗里，只有一只执笔的手。","……","魂","沉入识海"])
	T.lines(s,TITLE,"J",["顾嘉诚"] if T.both(s) else [],tale,"mind_gate","魂")

static func begin(s: Dictionary, redo: bool=false) -> void:
	var l: Dictionary = s.local
	l.mode = "mind"
	l.b = {"turn":1,"p":T.K,"from_p":T.K,"steps":4,"heart":100,"l":false,"m":false,"ward":T.both(s),
		"locked":false,"trust":0,"choice":"","panel":"","prev":"","redo":redo,"missing":"",
		"reply":"","outcome":"","reaction":"","invoke":"","sort_step":0,"miss":0}
	if not redo: l.cp = "月圆血室 · 识海"

static func _billow(b: Dictionary) -> bool:
	return T.row(b.p)==T.row(b.from_p) and b.p not in [T.K,T.L,T.M]

static func _loss(b: Dictionary, reply: String) -> int:
	var hit: int = STRIKE[b.turn-1]
	if b.choice=="center": hit-=15
	if reply=="expose": hit-=10
	if reply=="yield": hit+=10
	return maxi(0,hit)+(22 if _billow(b) and not b.ward else 0)

static func _status(b: Dictionary) -> String:
	var p := "实" if b.l else "空"
	var q := "实" if b.m else "空"
	return "第 %d/3 轮  心神 %d　存根 %s · 饭号 %s　绿手 %d/2%s" % [b.turn,b.heart,p,q,b.trust,"　守身 1" if b.ward else ""]

static func _where(b: Dictionary) -> String:
	if b.turn==3: return "移到执笔手正下方 (16,3)，拿假印骗它近身。"
	if b.l and b.m: return "双锚已亮。守心，等它再靠近。"
	if not b.l: return "走到 (14,4) 叩西锚。嘴上让步，别给出真存根。"
	return "走到 (18,4) 叩东锚。藏好饭号。"

static func _ask(b: Dictionary) -> Dictionary:
	var a := []
	if b.turn==3:
		a = [T.action("feign","假意崩溃示弱","把假印压在纸上，绿手靠近一圈。心神 −%d。"%_loss(b,"feign")),
			T.action("resist","运功硬顶","它会退回裂隙。心神 −%d。"%_loss(b,"resist")),
			T.action("surrender","当真让出姓名","会失去肉身。")]
	else:
		a = [T.action("coax","求它捎银子" if b.turn==1 else "让它叫师兄应一声","假意让步。绿手 +1，心神 −%d。"%_loss(b,"coax")),
			T.action("expose","指出『自领』" if b.turn==1 else "戳破假饭号","省 10 点冲击，绿手不靠近。心神 −%d。"%_loss(b,"expose")),
			T.action("yield","把真存根给它验" if b.turn==1 else "追进假影","那一枚记忆会暗下，四层锁印可保。心神 −%d。"%_loss(b,"yield"))]
	a.append(T.action("proof","对照手里的证物"))
	a.append(T.action("rethink","收回答话，重选走位","本轮意念尚未提交。"))
	var cost := _loss(b,"coax")
	var note := "让步预计 −%d。"%cost if b.turn<3 else "本轮冲击 −%d。"%cost
	if _billow(b): note+="横浪由顾拦下。" if b.ward else "已含横浪 22。"
	return T.page("神识冲击 · "+TESTS[b.turn-1],"K",note,"残魂",TEMPT[b.turn-1],a,"魂",["残魂"])

static func _panel(s: Dictionary) -> Dictionary:
	var b: Dictionary = s.local.b
	match b.panel:
		"proof":
			var note: String = EVIDENCE[b.turn-1]
			if b.turn==2 and s.ITEM_POISON_YANG:
				note+=" 照魄砂里，纸上的师兄没有影子。"
			return T.page("藏在袖中的真东西","K","查证不会推进冲击。","三师弟",note,[T.action("back","合起掌心")],"魂")
		"ask": return _ask(b)
		"surrender":
			return T.risk("交出姓名","K","这次交出去的会是真印。它将取代你，夺舍即成。","交出真的姓名","魂")
		"result":
			return T.page("识海外 · "+["一轻","二轻","一重"][b.turn-1],"J",b.outcome,"三师弟",b.reply+"\n"+b.reaction,
				[T.action("pulse","听下一声" if b.turn<3 else "看它的手")],"血",["顾嘉诚"] if T.both(s) else [])
		"miss":
			return T.page("它没有按下手印","K","还有一次收笔重写的机会。","三师弟",b.missing+" 不能逼它，得哄它自己靠过来。",
				[T.action("redo","收笔重写","回到 K，恢复心神，清空双锚与绿手。实物不扣。")],"魂")
		"core":
			var a := []
			for k in ["flow","yang","seal"]:
				if (k=="seal" and s.ITEM_CULT_TALISMAN) or (k=="flow" and s.STATE_CHANGCHUN_LV4) or (k=="yang" and s.ITEM_POISON_YANG):
					a.append(T.action(k,TAKE[k][1]+" · "+TAKE[k][0],TAKE[k][2]))
			if a.is_empty():
				a.append(T.action("borrow","借它的火","三道收契指令都要排对。心神 −20。"))
			var v := T.page("第四根手指","N","白核压纸。现在只有一次出手机会。","三师弟","最后这笔，是我留给自己的。我的命，我自己领。",a,"魂",["残魂"])
			v.cue = "！"
			return v
		"invoke":
			var t: Array = TAKE[b.invoke]
			return T.page("印在纸上的白核","N","只用这一招，其余资源留下。","",t[2],
				[T.action("finish",t[1]+"，灭魂"),T.action("back","换一种手段")],"魂",["残魂"])
		"borrow":
			var options := []
			for i in [2,0,1]:
				options.append(T.action("bind%d"%i,BORROW[i]))
			return T.page("借火 · 第 %d 道"%(b.sort_step+1),"N","先扣假印，再翻真契，最后压魂指。","",
				"让契书上的名字换回施术的人。"+("已错一次，最后一次重排。" if b.miss else "错序可以重排一次。"),options,"魂")
	return {}

static func view(s: Dictionary) -> Dictionary:
	var b: Dictionary = s.local.b
	if b.panel!="":
		var page := _panel(s)
		page.status = _status(b)
		return page
	var a := []
	for q in [T.L,T.M]:
		if T.dist(b.p,q)<=1 and not (b.l if q==T.L else b.m):
			a.append(T.action("root" if q==T.L else "bowl","叩西锚 · 藏存根" if q==T.L else "叩东锚 · 藏饭号","留住只有自己知道的记忆。随后答话。"))
	if s.STATE_CHANGCHUN_LV4 and not b.locked:
		a.append(T.action("double","内息双叩 · 第四层","补齐双印并锁住，仍可使用逆冲。"))
	if b.turn==3:
		a.append(T.action("imprint","摊开假契 · 直接答话","不运功，第三道冲击为 25。真印仍在掌中。"))
	a.append(T.action("center","守心 · 冲击减 15","本轮不再叩锚。横浪另算。"))
	a.append(T.action("proof","查证物与节拍"))
	a.append(T.action("swing","挥刀试探","试着碰一碰魂影，不耗行动。"))
	if b.steps<4: a.append(T.action("undo","撤回本轮走位"))
	var where := _where(b)
	if s.STATE_CHANGCHUN_LV4 and not b.locked and b.turn<3: where="第四层可在原地双叩，第三轮到 (16,3)。"
	var v := T.page(TITLE+" · "+TESTS[b.turn-1],"K",where,"残魂",TEMPT[b.turn-1],a,"魂",["残魂"])
	v.status = _status(b)
	var marks := {T.L:["实" if b.l else "西",T.FRIEND],T.M:["实" if b.m else "东",T.FRIEND],T.K:["心",T.HERO],
		T.N:["魂",T.FOE],THROAT:["印",T.HERO]}
	var danger := []
	for x in range(6,28):
		var q := T.cell(x,T.row(b.from_p))
		if q not in [T.L,T.M,T.K,T.N] and T.tile(q)==4:
			danger.append(q)
	marks[b.p] = ["我",T.HERO]
	var moves := T.reachable(b.p,3,[T.N],b.steps)
	T.movement(v,3,b.p,moves,marks,danger,"我 %s　余 %d 步　横浪 −22　心、西、东免浪　印 是第三轮落点"%[T.xy(b.p),b.steps])
	return v

static func _fail(s: Dictionary, why: String) -> void:
	s.failed = "夺舍 · "+why+" 你的左手捡起黑套。『往后家里的银子，老夫替你寄。』"

static func _answer(s: Dictionary, id: String) -> void:
	var b: Dictionary = s.local.b
	var loss := _loss(b,id)
	var ward: bool = _billow(b) and b.ward
	if ward: b.ward = false
	b.heart = maxi(0,b.heart-loss)
	if b.heart==0:
		_fail(s,"心神耗尽。换一行落脚，或在三座白锚上躲开横浪。")
		return
	if b.choice=="root": b.l = true
	if b.choice=="bowl": b.m = true
	if b.choice=="double":
		b.locked = true
		b.l = true
		b.m = true
	if id=="coax" or id=="feign":
		b.trust = mini(2,b.trust+1)
	if id=="yield" and not b.locked:
		if b.turn==1: b.l = false
		else: b.m = false
	match id:
		"coax": b.reply = "我熬不住了……求您替我把银子捎回去吧。" if b.turn==1 else "只要能救大师兄，我换……您先叫他应我一声。"
		"expose": b.reply = "领银子的是我娘，单子上怎会写我自领？" if b.turn==1 else "胡说，大师兄敲碗唤饭，头两下从来都是轻的！"
		"yield": b.reply = "这份是真的。你收着。" if b.turn==1 else "大师兄，是我……等等我！"
		"feign": b.reply = "我不想死……你写吧。你替我活。"
		"resist": b.reply = "休想！"
	var gu := ["顾用脚顶住滑向榻脚的断链。轻。","顾用弩臂撑住坠下的铜架。又一轻。","顾用手垫住你的后脑。重。『土包子，起来刷碗了！』"]
	var alone := ["腰带拉紧，挡住翻滚的身体。","铜扣松了一齿，打在榻脚。","最后一截绳结卡住了。"]
	b.reaction = gu[b.turn-1] if T.both(s) else alone[b.turn-1]
	b.outcome = "本轮心神 −%d，余 %d。%s" % [loss,b.heart,"顾抵掉了横浪。" if ward else ""]
	if b.turn==3:
		var need := []
		if not (b.l and b.m): need.append("真印没凑齐")
		if b.trust<2: need.append("它还怕你，头两轮至少要顺它一次")
		if id!="feign": need.append("最后一答要装作崩溃")
		if b.p!=THROAT: need.append("要停在裂隙南邻 (16,3)")
		b.missing = "。".join(need)
	b.panel = "result"

static func _pulse(s: Dictionary) -> void:
	var b: Dictionary = s.local.b
	if b.turn<3:
		b.turn += 1
		b.steps = 4
		b.from_p = b.p
		b.choice = ""
		b.panel = ""
		return
	if b.missing!="":
		if b.redo: _fail(s,b.missing+"。")
		else: b.panel = "miss"
		return
	b.panel = "core"
	T.lines(s,"吞噬","N",["残魂"],[
		["","你扔下笔，双膝落地，一只手按住写错的名字。黑袖里探出三根绿指。","……"],
		["残魂","这就对了。只差个手印。"],
		["","第四根指头终于压在纸上。指节里那点白光一露，两枚真印便从左右合拢，锁住了它的手腕。","！"]],"mind","魂")

static func _burn(s: Dictionary, method: String) -> void:
	var b: Dictionary = s.local.b
	var tale := []
	match method:
		"yang":
			T.spend(s,"ITEM_POISON_YANG","纯阳烈火散")
			tale = [["三师弟","药伤不着鬼。我烧的是你摁在纸上的影子。"],
				["","纸翻过来。照魄砂里先起了火，沿着四根指头反爬而上。白核炸开，魂火变成一圈飞灰。","！","火"]]
		"seal":
			T.spend(s,"ITEM_CULT_TALISMAN","残缺火球符")
			tale = [["","符角补住缺笔。你借它灌进来的灵力，夺笔，往下一捺。","！"],
				["","白核吞下残符。赤白火球从里面透纸而出，将整团绿火烧空。","！","火"]]
		"flow":
			tale = [["三师弟","你教我的，是怎么让气进来。"],
				["","你扣紧它的手腕。下、上、平。第四道气线从白核里透出，木青转为炽白，执笔手烧成了灰。","！","火"],
				["三师弟","出去的路，我自己试过了。"]]
		"borrow":
			b.heart -= 20
			tale = [["","你扣着它的指头按进受让人一栏。两道绿火急转，魂契烧尽了立契的人。","！","火"]]
	s.facts["诛魂手段"] = TAKE[method][0] if TAKE.has(method) else "借火"
	s.facts["返身心神"] = b.heart
	s.facts["收笔重写"] = b.redo
	tale.append(["","『领』字的最后一笔终于写完。纸灰落下，白石榻浮了上来。先是一口气，随后才听见雨声。","……","雨"])
	if T.both(s):
		tale.append_array([["顾嘉诚","……说话！现在里头装的是谁？","！","血"],
			["三师弟","上回那只碗……刷干净了么？","……","雨"],
			["顾嘉诚","呸，里外三遍！怎么着，还想叫小爷替你舔干净不成？","……","雨","撑起身子"]])
	else:
		tale.append(["","你解开拴在铜托上的腰带，一只手扶住榻沿，自己站了起来。","……","雨","起身"])
	s.local.erase("b")
	T.lines(s,"一笔归身","J",["顾嘉诚"] if T.both(s) else [],tale,"loot_gate","魂")

static func apply(s: Dictionary, id: String, cost: int) -> void:
	var b: Dictionary = s.local.b
	if T.walk(b,id,cost): return
	match id:
		"proof":
			b.prev = b.panel
			b.panel = "proof"
		"back":
			if b.panel=="proof": b.panel = b.prev
			elif b.panel=="invoke": b.panel="core"
			else: b.panel="ask"
		"swing": s.note="刀刃从绿火里穿了过去。打不到执笔的手。"
		"root","bowl","double","center","imprint":
			b.choice = id
			b.panel = "ask"
		"rethink":
			b.choice = ""
			b.panel = ""
		"surrender": b.panel = "surrender"
		"accept": _fail(s,"你交出了真的姓名。")
		"coax","expose","yield","feign","resist": _answer(s,id)
		"pulse": _pulse(s)
		"redo": begin(s,true)
		"seal","flow","yang":
			b.invoke = id
			b.panel = "invoke"
		"finish": _burn(s,b.invoke)
		"borrow":
			if b.heart<21: _fail(s,"借火须留二十一点心神。先拆穿一次假话，再示弱。")
			else: b.panel="borrow"
		"bind0","bind1","bind2":
			if int(id.right(1))!=b.sort_step:
				b.sort_step = 0
				b.miss += 1
				if b.miss>=2: _fail(s,"魂契反噬。")
				else: s.note="纸契卷起。先扣印，再翻契，末按指。"
			else:
				b.sort_step += 1
				if b.sort_step==3: _burn(s,"borrow")

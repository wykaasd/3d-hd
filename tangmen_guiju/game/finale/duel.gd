extends RefCounted
## 第二战。开场依次检查铜喉、西簧、西窗。伤员只有一次左手弩。
const T = preload("res://finale/kit.gd")
const NAME := "鬼手药师 · 唐明伟"

static func begin(s: Dictionary) -> void:
	var l: Dictionary = s.local
	var swapped: bool = s.ITEM_POISON_SWAP
	l.swapped = swapped
	l.b = {"turn":1, "p":T.F, "from_p":T.F, "steps":4, "hp":l.hp, "gu":T.F+1, "from_gu":T.F+1,
		"gu_steps":4, "gu_hp":100 if s.FLAG_ROUTE_ALLY else 0, "tab":"p","done":[],
		"boss":100, "smoke":not swapped, "stop":2 if swapped else 0, "broken":false,
		"prev_col":13,"lock_col":13,"shield_break":0,"knife_open":0,"pause_dart":false,
		"lantern":true,"spike":true,"return_cd":0,"intercept":0,"left_shot":not s.FLAG_ROUTE_ALLY and s.rescued,
		"left_spent":false, "cover":[], "breath":[], "panel":"", "pending":"", "why":""}
	var tale := [
		["","唐明伟托起乌黑左臂，拍下兽首。六只青口罐的塞子一齐抖动。第一响、第二响……第六响。"],
		["唐明伟","早课上为师可教过你，闻见甜腥气千万别往肺里吸。我这七绝烟，沾上一口就够送命了。"]]
	if swapped:
		T.spend(s,"ITEM_POISON_SWAP","掉包毒囊")
		s.facts["七绝烟反吸"] = true
		tale.append_array([
			["","第七声，噗。兽首只吐出一小团白絮。唐明伟又拍了一次。","？"],
			["三师弟","师父，怎么哑了？您老人家再使点劲拍啊。"],
			["","白絮忽地倒卷！药庐铜喉旁路一开，麻雾从东烟口倒灌进他左掌。他右膝砸在白石榻前。","！","毒"],
			["唐明伟","怎么可能……那毒囊入槽前我亲手过过秤，分毫不差！","！"],
			["三师弟","是分毫不差啊。素囊分量轻，徒儿特地抹了一层封脂配平。您教的，少一钱也得补齐。"],
			["","七绝烟彻底哑火。你没有掉血，唐明伟两轮不能发镖、运功。","……","血","看西踏簧"]])
	else:
		l.b.hp -= 20
		tale.append_array([
			["","第七声炸开。乌紫的烟灌满整座血室。你捂住口鼻，还是咽进了第一口。气血 −20，剩 %d。"%l.b.hp,"！","毒"],
			["三师弟","每发一轮追魂镖，他都得靠掌心那根铜管抽一口气缓劲。前两轮要避烟，先看他几时换气。","","毒","看西踏簧"]])
	T.lines(s,"七绝烟","F",["唐明伟"],tale,"spring_choice","毒")

static func _window(s: Dictionary, fire: bool) -> void:
	var l: Dictionary = s.local
	var b: Dictionary = l.b
	var tale := []
	var cast := ["唐明伟"]
	if fire:
		if s.ITEM_MECH_TRAP: T.spend(s,"ITEM_MECH_TRAP","密室暗改机括")
		l.spring = false
		s.facts["西簧回弹"] = true
		b.boss -= 30
		b.stop += 1
		tale.append(["","短簧先响，长簧随后。石榻一沉，反弩从底下钻出，钉住唐明伟的袖子。唐气血 −30，连同麻痹共停手 %d 轮。"%b.stop,"！","血"])
	elif s.ITEM_MECH_TRAP:
		T.spend(s,"ITEM_MECH_TRAP","密室暗改机括")
		s.facts["熄掉西簧"] = true
	if T.both(s):
		cast.append("顾嘉诚")
		tale.append_array([
			["","排烟窗响了三下。第四下还没响，弩钉已打穿窗框！顾嘉诚踹开木格，借斜索越过西桥。","！","雨"],
			["顾嘉诚",("三师弟！" if s.VAR_TRUST_GU>=50 else "喂，土包子！")+"低头！"],
			["顾嘉诚","唐明伟！你叫我打那四副铁脚箍的时候，我问过你为什么里头非得衬一层麻布！","怒"],
			["唐明伟","蠢话，磨破了皮肉漏了血气，岂不坏了老夫的药傀？"],
			["顾嘉诚","放你的狗屁！那三道回针线，是大师兄怕弩套磨破我的手，一针一针替我缝出来的！","怒"],
			["顾嘉诚","唐门规矩，暗器只杀外敌，不害同门！你连大师兄都下得去手，也配做我师父？","怒","血"]])
		if s.FLAG_ROUTE_ALLY:
			tale.append(["顾嘉诚","你看管子，我看他手。打到他只剩三成气，你我一起动手！","","血","并肩迎战"])
		else:
			tale.append(["顾嘉诚","右手还不能动，左手只上得了这一发。要我截镖就喊，没喊，我替你留到最后。","……","血","看准回气空档"])
	elif s.cage_saved:
		tale.append_array([
			["","窗纸封得严严实实。底下只传来水拍挡板的声音。","……","雨"],
			["唐明伟","为了救个没灵根的废物，把你自个儿的退路都堵死了。"],
			["三师弟","只要够他平平安安躺着，这条路就没白走。","","血","独自迎战"]])
	else:
		tale.append_array([
			["","一响，两响，三响。第四响只是一截断弩臂，撞在窗外的石头上。你让出的那块地方，空着。","……","雨"],
			["唐明伟","那小子断气前还在拨老夫的弦……你们师兄弟倒真是一个模子教出来的。"],
			["三师弟","是啊，拜您所赐，我们都摸清你数到第几声要换气了。","","血","独自迎战"]])
	T.lines(s,"西窗第四响","F",cast,tale,"duel","血")

static func _ward(b: Dictionary) -> bool:
	return not b.broken and b.turn>b.stop and b.turn%2==1 and b.shield_break!=b.turn

static func _columns(b: Dictionary) -> Array:
	var cols := [b.lock_col]
	if b.turn%3==0 and b.prev_col!=b.lock_col: cols.append(b.prev_col)
	return cols

static func _shot_visible(q: int) -> bool:
	return T.row(q)<16 or T.col(q) not in [12,20]

static func _smoke(q: int) -> bool:
	return T.col(q)>=17 and T.col(q)<=22 and T.row(q) in [10,11,12]

static func _falls(q: int) -> bool:
	return T.col(q) in [14,15,16] and T.row(q) in [9,10]

static func _shot(b: Dictionary, x: int) -> String:
	var first: String = ""
	for actor in ["p","gu"]:
		if actor=="gu" and b.gu_hp<=0: continue
		if T.col(b[actor])!=x or not _shot_visible(b[actor]): continue
		if first=="" or T.row(b[actor]) < T.row(b[first]):
			first = actor
	return first

static func _cancel(l: Dictionary) -> String:
	var b: Dictionary = l.b
	if b.turn<=b.stop: return "药力未退" if b.turn<=2 and l.get("swapped",false) else "机关钉袖"
	if b.pause_dart: return "子母针打断"
	if l.darts: return "大师兄卡住弩簧"
	return ""

static func _risk(l: Dictionary, who: String) -> int:
	var b: Dictionary = l.b
	var n := 0
	var pos: int = b[who]
	if _cancel(l)=="" and T.col(pos) in _columns(b) and b.intercept!=T.col(pos) and _shot(b,T.col(pos))==who:
		n += 10 if who in b.cover else 20
	if b.smoke and who not in b.breath:
		if b.turn<=2: n+=8
		if _smoke(pos): n+=15
	if T.blood(pos): n+=12
	return n

static func _status(l: Dictionary) -> String:
	var b: Dictionary = l.b
	var bits := ["第 %d 轮"%b.turn,"我 %d"%b.hp,"唐 %d"%b.boss]
	if b.gu_hp>0: bits.append("顾 %d"%b.gu_hp)
	if b.turn<=b.stop: bits.append("停手 %d 轮"%(b.stop-b.turn+1))
	elif b.broken: bits.append("已破功")
	elif _ward(b): bits.append("毒衣反伤")
	else: bits.append("回气")
	if b.smoke and b.turn<=2: bits.append("烟 %d 轮"%(3-b.turn))
	return " · ".join(bits)

static func _panel(l: Dictionary) -> Dictionary:
	var b: Dictionary = l.b
	match b.panel:
		"risk":
			return T.risk("毒衣反震","J",b.why,"执意出手")
		"guide":
			return T.page("追魂镖 · 铜管","F","读完即可回到当前落点。","三师弟",
				"实线锁定轮初所在列，第三轮起逢三再锁上一列。奇数轮反伤 18，偶数轮回气。趁回气放针或贴身割管。近刀 25，袖镖 12。\n西桥头可射断吊灯，东楼转风轮清烟。",[T.action("back","看清了")],"毒")
		"combo":
			var v := T.page("留半寸","J","护体已乱。选一侧白线，递进最后一刀。","顾嘉诚","现在！",
				[T.action("left_cut","递刀 · 左线"),T.action("right_cut","递刀 · 右线"),T.action("trace","先看弩线")],"血",["顾嘉诚","唐明伟"])
			v.cue = "！"
			_white_lines(v,b)
			return v
		"trace":
			return T.page("弩线","J","左右两侧都可收线，无需抢拍。","", "弩钉牵住左臂，手肘一抬，肋下就露出半寸。你只要把刀递进去。" if not b.left_spent else "顾已经射过左手弩。旧线还缠在铜管上，反手一扯，一样能腾出半寸来。",
				[T.action("back","回到白线")],"血",["顾嘉诚","唐明伟"])
	return {}

static func view(s: Dictionary) -> Dictionary:
	var l: Dictionary = s.local
	var b: Dictionary = l.b
	if l.mode=="spring_choice":
		if s.ITEM_MECH_TRAP and not l.spring:
			return T.page("西踏簧","F","总轨还压着一枚反齿。","三师弟","下池没踩过的机关，眼下还能从上坛引发一次。错过就再也够不着了。",
				[T.action("release","补踩反齿","伤唐 30%，并使他多停一轮。"),T.action("leave","放弃西簧")],"血")
		return T.page("西踏簧","F","西窗外有动静。","", "回轮在脚下轻震，西簧绷紧了。" if l.spring else "铜管后传来两道不同的呼吸。西窗的锁扣突然一响。",
			[T.action("window","松开回轮" if l.spring else "看向西窗")],"血")
	if b.panel!="":
		var v := _panel(l)
		v.status = _status(l)
		return v
	var actor: String = b.tab
	var hero := actor=="p"
	var p: int = b[actor]
	var steps: int = b.steps if hero else b.gu_steps
	var opp: String = "gu" if hero else "p"
	var blocked := [T.J]
	if not hero or b.gu_hp>0: blocked.append(b[opp])
	var moves := T.reachable(p,2,blocked,steps)
	var shield := _ward(b)
	var apart := T.dist(p,T.J)
	var can_hit := apart<=6 and T.sight(p,T.J)
	var actions := []
	if b.gu_hp>0 and opp not in b.done:
		actions.append(T.action("swap","换顾嘉诚先动" if hero else "换三师弟先动","两个人各自有 4 步和 1 次行动，走过的步数各自保留。"))
	if hero and s.ITEM_MECH_NEEDLE:
		actions.append(T.action("needle","子母针 · "+("待回气" if shield else ("40" if can_hit else "射程 6")),
			"白线时耗一匣，破功并打断当轮追魂镖。",shield or not can_hit))
	if hero and apart==1 and not b.broken:
		actions.append(T.action("cut","割断回气管","不受反伤，永久破功。回气近击后，下一轮仍可趁缝切断。",shield and b.knife_open!=b.turn))
	if not hero and b.spike:
		actions.append(T.action("spike","反钉蛇口 · 10","先破功后扣血，一场一次。",not can_hit))
	if can_hit:
		var warning := " · 仅 5，反 18" if shield else ""
		if hero and apart==1:
			actions.append(T.action("knife","近身药刀"+(warning if shield else " · 25"),"近身刺向唐明伟。"))
		var normal := "袖镖" if hero else "穿簧燕"
		var dmg := 12 if hero else 15
		actions.append(T.action("shoot",normal+(warning if shield else " · %d"%dmg),"射程 6，不穿硬柱。"))
	if b.lantern and (p==T.cell(8,11) or (T.tile(p)==3 and T.dist(p,T.H)<=6)):
		actions.append(T.action("lamp","射落西吊灯","灯下六格敌我各损 30，不反伤。"))
	if p==T.I and b.smoke:
		actions.append(T.action("wind","转动回风轮","薄雾与余烟立刻散尽。"))
	if b.intercept==0 and (b.left_shot or (not hero and b.turn>b.return_cd)):
		for x in _columns(b):
			if b.left_shot or absi(x-T.col(b.p))<=4:
				var desc := "左手弩" if b.left_shot else "回头雁"
				actions.append(T.action("guard_%d"%x,"%s · 截第 %d 列"%[desc,x],
					"仅一次，不费行动，发射时破功。" if b.left_shot else "阻挡这一列，令下轮回气。冷却一轮。",_cancel(l)!=""))
	if b.left_shot and b.intercept!=0:
		actions.append(T.action("unreserve","收回截镖指令","保留伤员的最后一弩。"))
	if b.smoke:
		actions.append(T.action("hold","屏息","本轮免薄雾与余烟，不能防镖。"))
	actions.append(T.action("brace","抱架等候","本轮镖伤减半。等候不会减免烟毒。"))
	if steps<4:
		actions.append(T.action("undo","撤回走位","退到本轮此人起点。",b["from_p" if hero else "from_gu"] in blocked))
	actions.append(T.action("guide","查看出招规律"))
	var cols := _columns(b)
	var line := _cancel(l)
	if line=="": line = "镖锁 %d"%cols[0]+("、%d 列"%cols[1] if cols.size()>1 else " 列")
	if b.intercept>0: line+="，已护 %d 列"%b.intercept
	var hint := "毒衣反 18。移开镖线，等回气。" if shield else "掌心白线已露，可破功。"
	if b.broken: hint="毒衣已破，近身一刀削 25。"
	elif b.knife_open==b.turn: hint="上一刀挑开缝隙！贴身割管。"
	if b.turn<=b.stop: hint="唐动不了！趁现在出手。"
	var text := "%s %s　余 %d 步。%s。若停在此，轮末损 %d。%s"%["三师弟" if hero else "顾嘉诚",T.xy(p),steps,line,_risk(l,actor),hint]
	var v := T.page(NAME,"F","压到三成后接顾的弩线。" if T.both(s) else "独自杀唐。割断铜管，避开镖线。","",text,actions,"毒" if b.smoke else "血",["顾嘉诚","唐明伟"] if T.both(s) else ["唐明伟"])
	v.status = _status(l)
	var marks := {T.J:["唐",T.FOE],T.F:["簧",T.ASH],T.G:["烟",T.ASH],T.I:["风",T.FRIEND]}
	if b.lantern: marks[T.H] = ["灯",T.HERO]
	for q in [T.cell(8,11),T.cell(7,11),T.cell(24,11),T.cell(25,11),T.cell(13,13),T.cell(19,13)]:
		marks[q] = ["阶",T.FRIEND]
	var danger := []
	var tips := {}
	for y in range(8,22):
		for x in range(3,30):
			var q := T.cell(x,y)
			if T.tile(q)<=0 or q==T.J: continue
			if (b.smoke and _smoke(q)) or T.blood(q):
				danger.append(q)
				marks[q] = ["○",T.DANGER]
				tips[q] = "余烟 −15" if _smoke(q) else "血槽 −12"
			if x in cols and _shot_visible(q) and _cancel(l)=="":
				var defended: bool = x==b.intercept
				marks[q] = ["↓",T.FRIEND if defended else T.FOE]
				if not defended: danger.append(q)
				tips[q] = "拦截" if defended else "追魂镖 −20"
	marks[b.p] = ["我",T.HERO]
	if b.gu_hp>0: marks[b.gu] = ["顾",T.FRIEND]
	T.movement(v,2,p,moves,marks,danger,"· 可走　↓ 镖线　○ 毒　阶 跨层耗 2 步　灯 西索　风 东轮",tips)
	v.keys.wait = "brace"
	return v

static func _hurt(s: Dictionary, who: String, damage: int, why: String) -> void:
	var b: Dictionary = s.local.b
	if who=="p":
		b.hp = maxi(0,b.hp-damage)
		if b.hp==0:
			s.failed = "白石榻前倒地 · %s。轮初锁列，落脚再判命中。看清白线再出刀。"%why
	else:
		b.gu_hp = maxi(0,b.gu_hp-damage)
		if b.gu_hp==0:
			s.facts["顾退到窗下"] = true
			s.note = "顾退至窗下包扎，还能收最后一线。"

static func _fall(s: Dictionary, via: String) -> void:
	var l: Dictionary = s.local
	var b: Dictionary = l.b
	var tale := []
	if T.both(s):
		var bow := "顾猛收旧线，铜管带起那条左臂。" if b.left_spent else "顾的弩钉擦过你的肩，带得乌黑左臂向外一偏。"
		tale.append(["",bow+"你反握药刀，贴着%s侧白线，从下往上递进半寸。"%via,"！","血"])
		tale.append(["","铜管断裂，最后一圈毒光倒着崩开。弩弦还在颤。","","毒"])
		tale.append(["顾嘉诚","大师兄，把牵命绳撒开吧。底下有我跟老三接着！","……","血"])
		s.facts["同门合击"] = via
		if b.left_shot:
			b.left_shot = false
			s.facts["左手弩"] = "合击"
	else:
		tale.append(["","唐明伟又去够兽首。你一脚踩住他的手，药刀顺着衣襟递进去。","！","血"])
		tale.append(["唐明伟","你个泥腿子……就不怕死？"])
		tale.append(["三师弟","怕得要命。所以那六只药罐上的名字，我睁着眼写了整整一宿。"])
	tale.append(["","第七个烟口漏出一声空风。唐明伟跪倒在石榻边，右手从黑套旁垂下。","","血","收刀"])
	l.hp = b.hp
	s.facts["上坛轮数"] = b.turn
	s.facts["收刀气血"] = b.hp
	s.facts["唐明伟伏诛"] = true
	l.erase("b")
	T.lines(s,"留半寸" if T.both(s) else "收刀","J",["唐明伟","顾嘉诚"] if T.both(s) else ["唐明伟"],tale,"soul_intro","血")

static func _wound(s: Dictionary, damage: int) -> bool:
	var b: Dictionary = s.local.b
	var floor_hp := 30 if T.both(s) else 0
	b.boss = maxi(floor_hp,b.boss-damage)
	if b.boss>floor_hp: return false
	if T.both(s):
		b.panel = "combo"
		b.closing = _closing(b.p,b.gu if b.gu_hp>0 else 0)
		s.note = "顾拉紧弩线。你沿白线滑到榻边。" if b.closing.size()>1 else "唐气血仅余三成。顾拉紧了弩线。"
	else:
		_fall(s,"")
	return true

static func _enemy(s: Dictionary) -> void:
	var l: Dictionary = s.local
	var b: Dictionary = l.b
	var report := []
	var cause := _cancel(l)
	if cause!="":
		if b.turn>b.stop and not b.pause_dart and l.darts:
			l.darts = false
			s.facts["谭卡追魂镖"] = true
		report.append(cause)
	else:
		for x in _columns(b):
			if x==b.intercept:
				if b.left_shot:
					b.left_shot = false
					b.left_spent = true
					b.broken = true
					s.facts["左手弩"] = "截镖"
				else:
					b.return_cd = b.turn+1
					b.shield_break = b.turn+1
				report.append("顾截第 %d 列"%x)
				continue
			var victim := _shot(b,x)
			if victim=="":
				report.append("第 %d 列镖空"%x)
				continue
			var amount := 10 if victim in b.cover else 20
			_hurt(s,victim,amount,"追魂镖第 %d 列 −%d"%[x,amount])
			if b.hp==0: return
			report.append(("你" if victim=="p" else "顾")+"中镖 −%d"%amount)
	for person in ["p","gu"]:
		if person=="gu" and b.gu_hp<=0: continue
		var fields := []
		if b.smoke and person not in b.breath:
			if b.turn<=2: fields.append(["七绝烟",8])
			if _smoke(b[person]): fields.append(["余烟",15])
		if T.blood(b[person]): fields.append(["血槽",12])
		for field in fields:
			var source := "%s −%d"%field
			report.append(("你" if person=="p" else "顾")+source)
			_hurt(s,person,field[1],source)
			if b.hp<=0: return
			if person=="gu" and b.gu_hp==0: break
	s.note = (str(s.get("note",""))+" "+"，".join(report)+"。").strip_edges()
	b.turn += 1
	b.prev_col = b.lock_col
	b.lock_col = T.col(b.p)
	b.intercept = 0
	b.pause_dart = false
	b.tab = "p"
	b.steps = 4
	b.gu_steps = 4
	b.from_p = b.p
	b.from_gu = b.gu
	b.done.clear()
	b.breath.clear()
	b.cover.clear()

static func apply(s: Dictionary, id: String, cost: int) -> void:
	var l: Dictionary = s.local
	var b: Dictionary = l.b
	if l.mode=="spring_choice":
		_window(s,l.spring or id=="release")
		return
	var actor: String = b.tab
	var hero := actor=="p"
	if T.walk(b,id,cost,actor,"steps" if hero else "gu_steps","from_p" if hero else "from_gu"): return
	if id=="left_cut" or id=="right_cut":
		b.boss = 0
		_fall(s,"左" if id=="left_cut" else "右")
		return
	if id=="back":
		b.panel = "combo" if b.panel=="trace" else ""
		b.pending = ""
		return
	if id in ["trace","guide"]:
		b.panel = id
		return
	if id=="swap":
		b.tab = "gu" if hero else "p"
		return
	if id=="unreserve":
		b.intercept = 0
		return
	if id.begins_with("guard_"):
		b.intercept = int(id.get_slice("_",1))
		if b.left_shot:
			s.note = "已约好截第 %d 列。若敌招先被打断，此弩不耗。"%b.intercept
			return
	var ward := _ward(b)
	var hp: int = b.hp if hero else b.gu_hp
	if id=="accept":
		id = b.pending
		b.panel = ""
		b.pending = ""
	elif id in ["shoot","knife"] and ward and hp<=18:
		b.panel = "risk"
		b.pending = id
		b.why = "毒衣先反震 18，你会当场倒下。要拿命换这一刀吗？" if hero else "反震会逼顾退到窗边，本场无法再移动弩手。"
		return
	elif id=="lamp" and ((b.gu_hp>0 and _falls(b.gu)) or _falls(b.p)):
		b.panel = "risk"
		b.pending = id
		b.why = "同伴还在吊灯投影里，灯落时会一并受 30 点伤。"
		return
	var damage := 0
	match id:
		"hold": b.breath.append(actor)
		"brace": b.cover.append(actor)
		"spike":
			b.broken = true
			b.spike = false
			damage = 10
			s.note = "反钉蛇口。铜管不再回气，毒衣已破。"
		"cut":
			b.broken = true
			s.note = "割断回气管，护体毒功已废。"
		"needle":
			T.spend(s,"ITEM_MECH_NEEDLE","淬毒子母针")
			s.facts["子母针中穴"] = true
			b.broken = true
			b.pause_dart = true
			damage = 40
			s.note = "他夹住母针，子针已没入铜管。毒功废，追魂镖断。"
		"knife","shoot":
			if ward:
				_hurt(s,actor,18,"毒衣反震 −18")
				if b.hp==0: return
				damage = 5
				s.note = "毒衣反震 −18。"
			else:
				damage = 25 if id=="knife" else (12 if hero else 15)
				if id=="knife": b.knife_open = b.turn+1
		"lamp":
			b.lantern = false
			damage = 30
			for person in ["p","gu"]:
				if person=="gu" and b.gu_hp==0: continue
				if _falls(b[person]):
					_hurt(s,person,30,"吊灯坠落 −30")
					if b.hp==0: return
			s.facts["西灯坠地"] = true
			s.note = "灯架砸下，火光一灭。"
		"wind":
			b.smoke = false
			s.facts["东轮排烟"] = true
			s.note = "转动风轮，血室积烟散尽。"
	if damage>0:
		if _wound(s,damage): return
		s.note = (str(s.get("note",""))+" 唐 −%d。"%damage).strip_edges()
	b.done.append(actor)
	# 顾先动且反震退场时，三师弟仍应拥有本轮行动。
	if b.done.size()==1 and (b.gu_hp>0 or not hero):
		b.tab = "gu" if hero else "p"
		return
	_enemy(s)


# 白线收束先算最短可走路径。顾若正堵在唯一桥口，收弩让位，然后再走。
static func _closing(start: int, guard: int) -> Array:
	var by_cost := []
	for i in 80: by_cost.append([])
	var prev := {start:0}
	var cost := {start:0}
	by_cost[0].append(start)
	for i in 80:
		for p in by_cost[i]:
			if cost[p]!=i: continue
			if T.dist(p,T.J)==1:
				var route := [p]
				while route[0]!=start: route.push_front(prev[route[0]])
				return route
			for d in T.SIDES:
				var q: int=p+d
				if q==T.J or q==guard: continue
				var weight := T.step_cost(p,q,2)
				var total := i+weight
				if weight==0 or total>=80 or total>=cost.get(q,80): continue
				cost[q]=total
				prev[q]=p
				by_cost[total].append(q)
	return [] if guard==0 else _closing(start,0)

static func _white_lines(v: Dictionary, b: Dictionary) -> void:
	var pieces := {}
	var route: Array=b.get("closing",[b.p])
	for q in route: pieces[q]=["·",T.PATH]
	if b.gu_hp>0 and b.gu not in route: pieces[b.gu]=["顾",T.FRIEND]
	elif b.gu_hp==0: pieces[T.H]=["弩",T.FRIEND]
	pieces[T.J]=["唐",T.FOE]
	pieces[route.back()]=["我",T.HERO]
	# 两个点分别在白榻斜后方，避免盖住实际递刀人的符号。
	pieces[T.J-33]=["左",T.HERO]
	pieces[T.J-31]=["右",T.HERO]
	if route.size()>1 and route[0] not in [T.J-33,T.J-31]: pieces[route[0]]=["起",T.ASH]
	T.movement(v,2,route.back(),{},pieces,[],"起  起步　·  滑步收线，免伤　点左、右任一白线递刀")
	for pin in v.board.cells:
		if pin.text=="左": pin.id="left_cut"
		if pin.text=="右": pin.id="right_cut"

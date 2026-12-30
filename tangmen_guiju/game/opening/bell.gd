extends "res://opening/common.gd"
## N04 & N05. Proof comes from a repeatable comparison, never a passive film.
const SEALS := [Vector2i(1,1),Vector2i(3,1),Vector2i(5,1),Vector2i(1,3),Vector2i(3,3),Vector2i(5,3),Vector2i(7,2)]
const SEATS := ["灶房","前院","守窑人"]
const COUNTER := {"step":"踩住铃舌","hold":"扣腕","release":"收手"}
const ANSWER := [
	"好在药喝得少……铃声一停，这只手还听我自个儿使唤。",
	"这手扬起来的架势……跟每天白天乖乖伸出去让他搭脉时一模一样！",
	"好险……刚才但凡慢半拍踩住铃舌，我自个儿就把门闩替他拉开了！"
]
const PROBLEM := [
	"右手刚一抬，左手便按得住了。趁铃声散尽，收回手。",
	"掌心往上翻。要像搭脉那样扣住手腕，再往回收。",
	"一步。脚自己挪到了门边，右手伸向门闩。铃舌从桌板滚到脚下，磕着砖，还在响。"
]

func _kind(q: Dictionary) -> int:
	return 0 if q.mark<=5 else (1 if q.mark<=9 else 2)

func _stitches(q: Dictionary,t: Dictionary) -> Dictionary:
	var v:=page(q,"H","十两存根 · 背衬",ME,"我把药单抄件垫在存根底下。透着光，能看见三点在上，三点在下，右边孤零零还有一点。位置不能抄错。",
		{},{"status":"旧票封记 %d/7"%t.dots.size()})
	grid(v,[".....  ","     ..",".....  "],"逐点按下透光处，七印俱全才能缝。次序不限。")
	var first:=true
	for i in 7:
		var pt: Vector2i=SEALS[i]
		if i in t.dots:
			tile(v,pt.x,pt.y,"印",TEAL)
		else:
			var id: String="dot"+str(i+1)
			tile(v,pt.x,pt.y,DIG[i+1],GOLD,id)
			add(v,id,"描第%s道封记"%DIG[i+1],{"hidden":not first})
			first=false
	add(v,"stitch","缝回原针眼")
	return v

func _comparison(q: Dictionary,t: Dictionary) -> Dictionary:
	var old: bool=t.which=="old"
	var v:=page(q,"H","一枚钱，两只碗",ME,"同一枚铜钱，同一根试铃舌。两只碗只有一点不一样。碰碗沿时，要把右手攥紧。",{},
		{"status":"试过 %d/2　药印 %d"%[t.tried.size(),q.mark]})
	grid(v,[". . .",". . ."],"左手边旧饭碗，右手边三号药碗。钱放在碗里，铃舌轻磕碗沿。")
	for id in ["old","drug"]:
		var x:=1 if id=="old" else 5
		var name: String="旧饭碗" if id=="old" else "三号药碗"
		var selectable: bool=q.phase=="e.compare" and not id in t.tried
		tile(v,x,1,"饭" if id=="old" else "药",TEAL if id in t.tried else GOLD,id if selectable else "")
		tile(v,x,2,"验" if id in t.tried else ("钱" if id==t.which else ("净" if id=="old" else "黑")),ICE,id if selectable else "")
		if selectable: add(v,id,"把钱放进"+name)
	tile(v,3,1,"铃",VIOLET,"tap" if q.phase=="e.tap" else "")
	if t.which=="": tile(v,3,2,"钱")
	if q.phase=="e.tap":
		v.text="旧饭碗内壁净得能映人，缺口磨得圆溜溜。" if old else "三号药碗，黑点在釉底下。刮不掉，刷不掉。"
		add(v,"tap","轻磕碗沿")
	elif q.phase=="e.fist":
		v.text="叮。铜钱在碗里跳了一下，脆生生的一声。" if old else "笃。碗响得闷，门外那颗铜铃倒跟着响了。右腕和碗底同时亮起一根细线。"
		if not old: v.fx="魂"
		add(v,"fist","攥紧右拳")
	elif t.tried.size()==2:
		v.text="只换了碗，钱和铃舌都没动过。叫我伸手的东西，就在三号碗里。"
		add(v,"wrap","用布裹住铃舌，收入衣包")
	return v

func _wrist(q: Dictionary,t: Dictionary) -> Dictionary:
	var level:=_kind(q)
	var stage: int=t.grips.size()-1
	var line: String=PROBLEM[stage]
	if stage==level: line="不对……我心里明明使劲攥着拳头，这五根指头怎么自己松开了！\n"+line
	var v:=page(q,"H","谁在替我伸手",ME,line,{},{"status":"药印 %d　铃声未歇"%q.mark,"fx":"魂","cue":"！"})
	grid(v,["..","..",".."],"门在南，床在西。踩铃止声，扣腕压手，随后收回。尝试不会耗时。",[8,21])
	tile(v,1,1,"碗",VIOLET)
	tile(v,2,3,"闩",PINK)
	var at_door: bool=level==2
	tile(v,2 if at_door else 1,2,"我",ICE)
	tile(v,1,3,"铃",GOLD,"step" if "step" in t.grips else "")
	for a in ["release","hold","step"]:
		if a in t.grips or a=="release": add(v,a,COUNTER[a])
	return v

func _slots(q: Dictionary,t: Dictionary) -> Dictionary:
	var v:=page(q,"H","给守窑人备饭",ME,"这块薄木片是明早的饭单，带去灶上领米用。凭这个可开不了栅门。把背面的三只槽拨满，别少了守窑人的。",
		{},{"status":"木筹 %d/3"%t.slots.size()})
	grid(v,["灶 院 窑",". . ."],"每格一份。木筹齐了再收碗。")
	for i in 3:
		if i in t.slots:
			tile(v,1+i*2,2,"筹",TEAL)
		else:
			var id: String="meal"+str(i+1)
			add(v,id,"给"+SEATS[i]+"拨一筹")
			tile(v,1+i*2,2,"空",GOLD,id)
	add(v,"cover","盖住药碗")
	return v

func present(_s: Dictionary,q: Dictionary) -> Dictionary:
	var t: Dictionary=q.today
	match q.phase:
		"e.sew":
			return page(q,"H","缝在十两后头",ME,"公账销了。要叫人搜见这张抄件，恐怕我的账也得销。\n床头包袱里，还有半股线。",{"thread":"查衣包，取针线"})
		"e.lining":
			return page(q,"H","贴身的票",ME,"上山时破了的衣角，缝进去一张汇票存根，正好还能藏张纸。",{"lining":"翻开十两存根的背衬"})
		"e.dots": return _stitches(q,t)
		"e.hush":
			return page(q,"H","七封，谁领的",ME,"我寄回家那十两银子，账簿上都写清了名姓。怎么百毒谷上月提走整整七封引铃砂，领货人那一栏反倒空着没落名？\n线断了。门外的脚步也停了。",
				{"listen":"拢衣听门"},{"cue":"……"})
		"e.coin":
			return page(q,"H","最后一枚钱",ME,"在门口垫块砖，把床头的桌板拉出来。缺口饭碗底下，还有我进谷那天压的一文钱。",{"coin":"朝北翻碗，取一文钱"},{"status":dose_status(_s,q)})
		"e.compare","e.tap","e.fist": return _comparison(q,t)
		"e.wrist": return _wrist(q,t)
		"e.take":
			var msg: String="钱响了，手却还好好地攥着。" if t.which=="old" else ANSWER[_kind(q)]
			if t.which=="drug" and q.mark==0: msg+="\n我身上连药印都没了，握住碗沿，还是叫它牵了一下。"
			return page(q,"H","铃停了",ME,msg,{"take":"退回床头，取回铜钱" if t.which=="drug" and _kind(q)==2 else "取回同一枚铜钱"})
		"e.call":
			return page(q,"H","隔门",SHI,"老三，明早起早些，灶上的饭你来做。",{"ask":"师父，熬几个人的？"},{"cast":[]})
		"e.order":
			return page(q,"H","照旧",SHI,"照旧。\n门底下滑进来一面薄木牌。",{"step":"走到床东，朝南应门"},{"cast":[]})
		"e.answer":
			var v:=page(q,"H","门槛上的木牌",ME,"是。",{"pick":"隔门拾起后山差牌"})
			grid(v,["床.","#."],"站在 (9,22)，差牌在南边门槛内。",[8,22])
			tile(v,2,1,"我")
			tile(v,2,2,"牌",GOLD,"pick")
			return v
		"e.plaque":
			return page(q,"H","后山差牌",ME,"给守窑人备饭。\n三个字挤在最末一行。饭还照常给他备着，那晚走进栅门的那个人，如今在哪儿？",{"flip":"回床，翻看差牌背面"})
		"e.slots": return _slots(q,t)
		"e.paper":
			return page(q,"H","留着这两张纸",ME,"存根是大师兄画的押。另一张，是我写歪了的收条。一张硌在心口，一张贴着肚皮。\n他问起了，就说我字丑，还没学会。",{"hide":"收好存根与副据"})
		"e.end":
			return page(q,"H","三只饭碗",ME,"三只饭碗摞在一处，最上头一只缺了个口。第三声瓷响里，夹着北栅滑闩的声音。\n明早头一件事，先看大师兄端碗的手还稳不稳。",{"morning":"吹灯 · 明早去灶间"},{"goal":"备饭三份，待天亮"})
	return {}

func act(s: Dictionary,q: Dictionary,id: String) -> void:
	var t: Dictionary=q.today
	match q.phase:
		"e.sew": q.phase="e.lining"
		"e.lining":
			t["dots"]=[]
			q.phase="e.dots"
		"e.dots":
			if id=="stitch":
				if t.dots.size()<7:
					s.note="对照药单，背衬上还有 %d 处透光。"%(7-t.dots.size())
				else:
					s.facts["藏票"]=true
					once(q,"N04")
					q.phase="e.hush"
			else: t.dots.append(int(id.right(1))-1)
		"e.hush": q.phase="n.sleep"
		"e.coin":
			t["which"]=""
			t["tried"]=[]
			q.phase="e.compare"
		"e.compare":
			if id=="wrap":
				s.facts["试铃已验"]=true
				q.phase="e.call"
			else:
				t["which"]=id
				q.phase="e.tap"
		"e.tap": q.phase="e.fist"
		"e.fist":
			if t.which=="old": q.phase="e.take"
			else:
				t["grips"]=Array(["step","hold","release"].slice(2-_kind(q)))
				q.phase="e.wrist"
		"e.wrist":
			if id!=t.grips[0]: s.note="还差一步。先"+COUNTER[t.grips[0]]+"。"
			else:
				t.grips.pop_front()
				if t.grips.is_empty(): q.phase="e.take"
		"e.take":
			t.tried.append(t.which)
			t["which"]=""
			q.phase="e.compare"
		"e.call": q.phase="e.order"
		"e.order": q.phase="e.answer"
		"e.answer": q.phase="e.plaque"
		"e.plaque":
			t["slots"]=[]
			q.phase="e.slots"
		"e.slots":
			if id=="cover":
				if t.slots.size()==3:
					s.facts["备饭三份"]=true
					q.phase="e.paper"
				else:
					for i in 3:
						if i not in t.slots:
							s.note="还空着一个饭位。"+SEATS[i]+"那份没拨。"
							break
			else: t.slots.append(int(id.right(1))-1)
		"e.paper": q.phase="e.end"
		"e.end":
			if once(q,"N05"):
				# 切幕会清空 q；七碗只作行记，不能带出试药属性或再服解毒散。
				s.facts["七碗试药"]={"doses":q.doses.duplicate(),"body":q.body,"mark":q.mark,"used_powder":q.used_powder}
				s.next=true

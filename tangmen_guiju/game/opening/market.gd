extends "res://opening/common.gd"
## F03-F05. Refusing, pausing the tray or leaving a stall is reversible
## until the F06 ticket. Neither the relief nor the token can be farmed.
const ZHENG := "唐铮"
const WAX := ["开锁","松弦","息鸣"]
const SEAL := ["骨锁","筋弦","鸣铃"]
const ICON := ["锁","弦","鸣"]
const TRAY := ["锁弦鸣","入鸣出","弦锁弦"]
const STALL := ["空心镖壳","夜白苔"]
const STOCK := ["暗器匣","药材匣"]
const TEETH := [
	Vector2i(3,1),Vector2i(4,1),Vector2i(5,2),Vector2i(5,3),
	Vector2i(5,4),Vector2i(4,5),Vector2i(3,5),Vector2i(2,5),
	Vector2i(1,4),Vector2i(1,3),Vector2i(1,2),Vector2i(2,1)]
const PAUSE := ["m.tray","m.wax","m.walk","m.press","m.loose","m.deliver"]
const LEAVE := ["m.stall","m.dial","m.stock","m.examine"]
const CLUES := ["七道白印，第七道从内层透出来。账面上盖的却是「三十刀，合格」。", "护腕翻过来，夹缝里缝着一张药衣。借骨丸，先催鸣，次绷筋，末锁骨。"]
const DESCRIPTIONS := ["镖尾中空，刚好塞得下一卷细纸条。哪天百毒谷铁门锁死了，兴许能靠它往外递个信儿。","一沾上阴损霸道的药气就会发黑，拿它去蹭罐底验毒，总比拿自己的舌头试药稳妥。"]

func _wax(q: Dictionary, f: Dictionary) -> Dictionary:
	var text: String="药衣写着「先催鸣，次绷筋，末锁骨」。底下三片药蜡，分别抵消三道纹路。\n"
	text+= "手上是%s蜡，往相应的纹路上按。"%WAX[f.hand] if f.hand>=0 else "先取一片药蜡，再点对应的图纹。"
	var v:=page(q,"H","药蜡配纹",ME,text,{},{"status":"压住 %d/3 道纹"%f.pairs.size()})
	grid(v,[". . .","     ",". . ."],"上排是护腕的三道纹，下排是药蜡。点选相当于拾起，再点上排即放下。")
	for j in 3:
		var k: int=[2,0,1][j]
		var wax: String="wax"+str(j)
		var rune: String="rune"+str(k)
		var active_wax: bool=j not in f.pairs and f.hand<0
		var active_rune: bool=k not in f.pairs and f.hand>=0
		if active_wax: add(v,wax,"取"+WAX[j]+"蜡")
		if active_rune: add(v,rune,"压"+SEAL[k]+"纹")
		tile(v,1+2*j,1,ICON[k],TEAL if k in f.pairs else VIOLET,rune if active_rune else "")
		tile(v,1+2*j,3,"合" if j in f.pairs else WAX[j][0],DIM if j in f.pairs else (TEAL if j==f.hand else GOLD),wax if active_wax else "")
	if f.hand>=0: add(v,"drop","放回药蜡")
	return v

func _route(q: Dictionary, f: Dictionary) -> Dictionary:
	var v:=page(q,"H","退药，从末往初",ME,"掌心大小的旧药盘，三道纹分出七只药格。入、出各一，途中只能过三格。\n原药先催鸣，次绷筋，末锁骨。退药就倒过来走。",{},
		{"status":"入盏 %d/3　下一步 · %s"%[f.trace.size(),_wanted(f)]})
	grid(v,TRAY.duplicate(),"沿上下左右推。锁 → 弦 → 鸣 → 出。错步退回原格，不消耗药蜡。")
	var pos:=Vector2i(f.x,f.y)
	for y in range(1,4):
		for x in range(1,4):
			var p:=Vector2i(x,y)
			var icon: String=TRAY[y-1][x-1]
			if p==pos:
				tile(v,x,y,"我")
				continue
			var passed: bool=(10*y+x) in f.trace or icon=="入"
			var key: String=""
			if (p-pos) in DIR.values():
				key=DIR.find_key(p-pos)
				add(v,key,"向"+ARROW[key]+" · "+icon)
				link_key(v,key,key)
			tile(v,x,y,icon,DIM if passed else (TEAL if icon=="出" else ICE),key)
	if not f.trace.is_empty(): add(v,"reset","退回入口重排")
	return v

func _wanted(f: Dictionary) -> String:
	return ICON[f.trace.size()] if f.trace.size()<3 else "出"

func _push(s: Dictionary, q: Dictionary, f: Dictionary, id: String) -> void:
	if id=="reset":
		_clear_path(f)
		return
	var target: Vector2i=Vector2i(f.x,f.y)+DIR[id]
	var mark: String=TRAY[target.y-1][target.x-1]
	if _wanted(f)!=mark or (10*target.y+target.x) in f.trace:
		s.note="药蜡弹回。下一格该找「"+_wanted(f)+"」。"
		return
	f["x"]=target.x
	f["y"]=target.y
	if mark=="出":
		f["press"]=0
		q.phase="m.press"
	else:
		s.note=WAX[f.trace.size()]+"蜡滑入煎盏。"
		f.trace.append(10*target.y+target.x)

func _clear_path(f: Dictionary) -> void:
	f["x"]=1
	f["y"]=2
	f["trace"]=[]

func _press(q: Dictionary, f: Dictionary) -> Dictionary:
	var v:=page(q,"H","煎盏压纹",ME,"盏盖一扣，护腕上的灰纹跟着一缩。一拍压下去一道，手松了还可以接着压。",
		{"press":"合盏 · 压下一道纹","loose":"松手看火"},{"fx":"火","status":"已熄 %d/3"%f.press})
	grid(v,[". . ."],"点盏盖或选合盏，每次推进一拍。")
	for i in 3:
		tile(v,1+2*i,1,"熄" if i<f.press else ICON[i],DIM if i<f.press else GOLD,"press")
	return v

func _dial(q: Dictionary, f: Dictionary) -> Dictionary:
	var v:=page(q,"D","第七根伞骨",ME,"伞柄一圈十二齿。铜筹的第七根骨有个豁口。左右转动，把断齿送到七，再合上铜筹。",
		{"left":"逆转一齿","right":"顺转一齿","turn":"按下铜筹"},{"status":"断齿 %d / 12　刻痕 7"%f.tooth})
	grid(v,[" ... ",".   .",".....",".   ."," ... "],"上方为一，顺时针到十二。断齿贴合第七道刻痕时按「合」。")
	for i in 12:
		var p: Vector2i=TEETH[i]
		var selected: bool=i==f.tooth-1
		tile(v,p.x,p.y,"断" if selected else str(i+1),GOLD if selected else (TEAL if i==6 else DIM))
	tile(v,2,3,"左",ICE,"left")
	tile(v,3,3,"合",GOLD,"turn")
	tile(v,4,3,"右",ICE,"right")
	link_key(v,"left","left")
	link_key(v,"right","right")
	return v

static func left(s: Dictionary, index: int) -> int:
	return 0 if s.facts.get("已兑"+STALL[index],false) else 1

static func can_trade(s: Dictionary, index: int) -> bool:
	return s.facts.get("黑市引路",false) and s.bag.get("半枚铜筹",0)>0 and left(s,index)==1

## 重访沿用第一次进街的锁、匣与交易规则；只在当次外堡行程里保留拨到一半的齿位。
static func revisit(s: Dictionary) -> Dictionary:
	var opened: bool=s.facts.get("伞骨对齿",false) or s.facts.has("已兑空心镖壳") or s.facts.has("已兑夜白苔")
	return {"phase":"m.stall","map":4,"watch":"午后","day":0,"fort":{"tooth":1,"opened":opened}}

func _stock(s: Dictionary,q: Dictionary) -> Dictionary:
	var count: int=s.bag.get("半枚铜筹",0)
	var v:=page(q,"D","伞腹两只匣","","修伞人「唐铮的朋友，验货随意。给一筹，取一件。铜筹在你手里，生意就永远在。」\n两只匣都能先看。",{},
		{"status":"余筹 %d　每匣耗一筹"%count})
	for i in 2:
		add(v,"view"+str(i),STOCK[i]+" · "+STALL[i]+" ×"+str(left(s,i)))
	return v

func _investigate(q: Dictionary,f: Dictionary) -> Dictionary:
	var v:=page(q,"G","七刀的甲","","唐铮「才砍到第七刀藤甲就从里头裂了，第八刀下去就得劈在活人骨头上……管事账上倒敢填足三十刀合格！」",
		{},{"cast":[ZHENG],"status":"查验 %d/2"%f.clues.size()})
	if 0 not in f.clues: add(v,"armor","向西查七道刀印")
	if 1 not in f.clues: add(v,"bracelet","向东查翻开的护腕")
	if f.clues.size()==2:
		v.text="三师弟「你吞了借骨丸强撑？这药劲一散，再硬挨一轮就得抬进棺材里了。」\n唐铮「废话少说，替我把反噬压住一炷香，够我抡锤钉上三颗钉子就行。开个价吧！」"
		add(v,"deal","替他压一阵")
	add(v,"decline","不沾这事")
	return v


func _page(s: Dictionary,q: Dictionary,f: Dictionary) -> Dictionary:
	match q.phase:
		"m.yard":
			return page(q,"F","武堂 · 试甲手","","两名武生各收一条凳，把伤棚门关上了。一个扛着半副藤甲的汉子跪倒在地，横臂把剩下半副又拖回怀里。\n「唐铮！饭牌都摘了，还占着道做什么！」",
				{"closer":"去伤棚看看","leave":"先离开夹道"},{"cue":"！","cast":[ZHENG]})
		"m.armor":
			return page(q,"G","七，三十","","唐铮「二十八岁，唐门旁支，吃了十年试甲饭。穿上，挨足三十下钝刀，拿钱。今天第七下甲就裂了，教头让两个新来的接着试。」\n他把藤甲一掰，两片各倒向一边。",
				{"kneel":"蹲下验甲","decline":"不沾这事"},{"cast":[ZHENG]})
		"m.investigate": return _investigate(q,f)
		"m.clue":
			return page(q,"G","裂甲" if f.current==0 else "药衣",ME,CLUES[f.current]+(" 灰纹沿着护腕倒走了三圈。牙关磕了三下。" if f.current==1 else ""),
				{"back":"把东西放回去","decline":"不沾这事"},{"cast":[ZHENG],"fx":"毒" if f.current==1 else ""})
		"m.refuse":
			return page(q,"G","把甲翻过来","","唐铮「不帮忙也不怪你……走之前劳驾搭把手把这副甲翻个面，好叫后头领甲的小子瞧清楚，里头的夹缝早烂透了。」",
				{"flip":"翻过裂甲，回街上"},{"cast":[ZHENG],"cue":"……"})
		"m.bargain":
			return page(q,"G","一炷香，一条门路",ME,"银子我不要。我想要一条私下拿药材的门路，账簿上不能留我的名字。\n唐铮「痛快，依你！废药盘在东边第三根柱子底下。」",{"agree":"记住药衣，去旧药盘"},{"cast":[ZHENG]})
		"m.resume":
			return page(q,"H" if not f.get("ready",false) else "G","接着履约",ME,"药盏扣着盖，一滴没洒。交到他手里才算清账。" if f.get("ready",false) else "蜡片还在盘底，摆好的没动。趁人还没散，接着来。",
				{"resume":"接着做","leave":"先回街上"})
		"m.tray":
			return page(q,"H","靶后廊 · 旧药盘",ME,"锈印底下，四个小字。退药，逆走。盘底的蜡边角还齐整。",{"tray":"朝北开盘，取出三片药蜡"})
		"m.wax": return _wax(q,f)
		"m.walk": return _route(q,f)
		"m.press": return _press(q,f)
		"m.loose": return page(q,"H","火没灭",ME,"剩 %d 道灰纹。手一松，煎盏还在火上。"%(3-f.press),{"resume":"继续合盏"})
		"m.deliver":
			return page(q,"G","趁热交盏",ME,"向虎狼药借来的力气迟早得还，今儿替你压下去，明早醒过来骨头缝里照样疼得钻心。",
				{"deliver":"把药盏交给唐铮"},{"cast":[ZHENG],"goal":"回伤棚交盏"})
		"m.pain":
			return page(q,"G","还能觉着疼","","唐铮「能觉着疼才好！上回试甲连挨了七记钝刀，我居然一刀都没觉得疼，那会儿还傻乎乎当是新甲结实呢。」\n瓷盏落地。他一把抄起锤子，撑直了腰。护腕上只剩一道灰线。",
				{"carry":"往后退一步，让他扛甲过去"},{"cast":[ZHENG],"cue":"！"})
		"m.post":
			return page(q,"J","三颗钉","","唐铮把裂甲扛到告示架前，正对着那两个刚领了新甲的学徒。夹道里的刀声停了。",{"listen":"站到廊下，听锤响"},{"cast":[ZHENG],"goal":"去告示架接应唐铮"})
		"m.hammer":
			return page(q,"J","三声锤响","","咚。咚。咚。藤甲裂口朝外，钉在「三十刀合格」几个字上。两个学徒解下新甲。\n唐铮「烂甲钉在明面上，叫往后穿甲的兄弟都长个心眼，这才算数！」",
				{"ask":"当众钉教头的甲，你不怕他算账？"},{"cast":[ZHENG],"cue":"！"})
		"m.token":
			return page(q,"J","半枚铜筹","","唐铮「连吃饭的腰牌都给我摘了，他们还能拿什么扣我的饷？」\n他扛锤指了指街角。「去西街修伞摊找第七根伞骨，报我唐铮的名号。」",
				{"street":"接稳铜筹，回集市街"},{"cast":[ZHENG],"status":"黑市引路　余筹一枚"})
		"m.stall":
			return page(q,"D","西街修伞摊",ME,"唐铮让我来，修第七根伞骨。\n摊主把一把断齿的纸伞递了出来。",{"inside":"看两只匣子" if f.opened else "接过伞柄"})
		"m.dial": return _dial(q,f)
		"m.stock": return _stock(s,q)
		"m.examine":
			var i: int=f.goods
			var a:={}
			if can_trade(s,i): a.buy="确认花一筹换"+STALL[i]
			a.back="放回原匣"
			return page(q,"D",STALL[i],ME,DESCRIPTIONS[i],a,{"status":"存货 %d　余筹 %d"%[left(s,i),s.bag.get("半枚铜筹",0)]})
	return {}

func present(s: Dictionary,q: Dictionary) -> Dictionary:
	var v:=_page(s,q,q.fort)
	if q.phase in PAUSE: add(v,"pause","先放下，保留进度")
	if q.phase in LEAVE: add(v,"leave","收筹离摊" if s.bag.get("半枚铜筹",0)>0 else "离开修伞摊")
	return v

func _street(q: Dictionary, f: Dictionary, land: String) -> void:
	q.phase="f.hub"
	f["land"]=land

func act(s: Dictionary,q: Dictionary,id: String) -> void:
	var f: Dictionary=q.fort
	if id=="pause":
		f["frozen"]=q.phase
		_street(q,f,"G" if f.ready else "H")
		return
	if id=="decline":
		q.phase="m.refuse"
		return
	if id=="leave":
		_street(q,f,"D" if q.phase in LEAVE else ("F" if q.phase=="m.yard" else ("G" if f.get("ready",false) else "H")))
		return
	match q.phase:
		"m.yard": q.phase="m.armor"
		"m.armor":
			f["met"]=true
			f["clues"]=[]
			q.phase="m.investigate"
		"m.investigate":
			if id=="deal": q.phase="m.bargain"
			else:
				f["current"]=int(id=="bracelet")
				f.clues.append(f.current)
				q.phase="m.clue"
		"m.clue": q.phase="m.investigate"
		"m.refuse": _street(q,f,"G")
		"m.bargain":
			once(q,"F03")
			f["deal"]=true
			f["ready"]=false
			q.phase="m.tray"
		"m.resume": q.phase=f.frozen
		"m.tray":
			f["hand"]=-1
			f["pairs"]=[]
			q.phase="m.wax"
		"m.wax":
			if id=="drop": f["hand"]=-1
			elif id.begins_with("wax"): f["hand"]=int(id.right(1))
			else:
				var i:=int(id.right(1))
				if i==f.hand:
					f.pairs.append(i)
					s.note=WAX[i]+"蜡压住了"+SEAL[i]+"。同纹格都亮了。"
					if f.pairs.size()==3:
						_clear_path(f)
						q.phase="m.walk"
				else: s.note="蜡片弹回。"+SEAL[i]+"该用"+WAX[i]+"蜡。"
				f["hand"]=-1
		"m.walk": _push(s,q,f,id)
		"m.press":
			if id=="loose":
				q.phase="m.loose"
				return
			f["press"]+=1
			if f.press==3:
				f["ready"]=true
				q.phase="m.deliver"
		"m.loose": q.phase="m.press"
		"m.deliver":
			if f.ready and once(q,"F04"):
				f["helped"]=true
				f["ready"]=false
				q.phase="m.pain"
		"m.pain": q.phase="m.post"
		"m.post":
			if once(q,"F05"):
				s.facts["黑市引路"]=true
				pouch(s,"半枚铜筹",1)
				f["tooth"]=1
				f["opened"]=false
			q.phase="m.hammer"
		"m.hammer": q.phase="m.token"
		"m.token": _street(q,f,"J")
		"m.stall": q.phase="m.stock" if f.opened else "m.dial"
		"m.dial":
			if id=="turn":
				if f.tooth==7:
					f["opened"]=true
					s.facts["伞骨对齿"]=true
					q.phase="m.stock"
					s.note="嗒。断齿进了槽，伞腹透出一点橙光。"
				else: s.note="空响。断齿还没卡进第七道刻痕。"
			else: f["tooth"]=1+posmod(f.tooth-1+(1 if id=="right" else -1),12)
		"m.stock":
			f["goods"]=int(id.right(1))
			q.phase="m.examine"
		"m.examine":
			var i: int=f.goods
			if id=="buy" and can_trade(s,i):
				pouch(s,"半枚铜筹",-1)
				pouch(s,STALL[i],1)
				s.facts["已兑"+STALL[i]]=true
				s.note="把"+STALL[i]+"藏进包袱。铜筹留在了匣里。"
			q.phase="m.stock"

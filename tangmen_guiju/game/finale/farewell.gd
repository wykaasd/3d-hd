extends RefCounted
## 第五幕闸外，山亭与茶棚。顾活着就能应门，能否助战沿用第四幕判定。
const T = preload("res://finale/kit.gd")
const FLAME := ["三徒炉鼎签"]
const SCENE := "晨雾山亭"
const ASIDE := [
	["暴雨才停，檐水敲着空缸。邻桌的青衣驿卒把一封汇单压在半张路引下。你把茶钱压在粗陶碗底。",3,4,6,4,3000],
	["你行至桌前。他退上檐外的垫脚石，让出窄道。山风掀起汇单，你顺手按住纸角。",5,4,6,5,3000],
	["衣摆交错，一点微绿从旧药囊的布缝里漏出来。汇单翻过半枚驿戳，碗盖轻轻一碰。",6,4,6,5,1000],
	["你向东走出茶棚。他收好路引，负着行囊向西走去。檐水滴碎了水洼里的云。",9,4,3,4,4000]]

static func _gate(s: Dictionary, text: String, actions: Array, fx: String="晨") -> Dictionary:
	var v := T.page("铁门外 · 回火闸","B","为活人抹去名字，为死人留下证据。","",text,actions,fx,
		["顾嘉诚"] if T.living(s) and not s.cage_saved else [])
	v.map = 2
	if s.cage_saved: v.status="顾嘉诚 · 右腿已固定在药车上"
	return v

static func pavilion(s: Dictionary) -> void:
	var l: Dictionary = s.local
	l.mode = "path"
	l.walk = {"x":2,"y":5,"arrived":false,"taught":false,"knocked":false,"followed":false,"took_leave":false,"stone":false,"gu_x":5}

static func _road(l: Dictionary, x: int, y: int) -> bool:
	var w: Dictionary = l.walk
	if not ((x>=1 and x<=13 and y==5) or (x>=5 and x<=8 and y>=4 and y<=6)): return false
	if l.gate=="仙凡殊途":
		if not w.knocked and x==5 and y==4: return false
		if w.knocked and not w.took_leave and x==1: return false
		if not l.dose and x>6: return false
		if not w.knocked and x>8: return false
	return true

static func _path(s: Dictionary) -> Dictionary:
	var l: Dictionary = s.local
	var w: Dictionary = l.walk
	var alive := T.living(s)
	var a := []
	var keys := {}
	var goal := "沿石阶向东走，进亭避一避雨。"
	var text := "雨线已稀，石阶上还淌着水。"
	if w.arrived:
		if alive and not l.dose:
			goal="到 (6,4)，站在顾东边，把药塞进他手里。"
			text="他的右腿架在车板上，手里还攥着那截断弩柄。" if s.cage_saved else "顾停在西柱旁。你袖里那只瓷瓶，碰在弩柄上当啷一响。"
		elif alive and not w.knocked:
			goal="往东柱 (8,4) 去，叩一遍给他听。"
			text="亭里滴着水。顾在西柱留了半步，示意你过去。"
		else:
			goal="东行到 (13,5) 出蜀。"
			text="雾隔着两根亭柱。往东，鞋底踩进了湿土。" if alive else "亭里空着。东柱下 (8,4) 有块干石。"
	if alive and w.arrived and not l.dose and w.x==6 and w.y==4:
		a.append(T.action("give","把白瓷瓶塞进他手里","将唯一一瓶延寿灵药交给顾嘉诚。"))
	if alive and w.taught and not w.knocked and w.x==8 and w.y==4:
		a.append(T.action("knock","朝东柱叩门","轻、轻、重。"))
	if not alive and not w.stone and w.x==8 and w.y==4:
		a.append(T.action("stone","在干石上摊开包袱","摸出两枚腰牌。"))
	if w.x==13:
		a.append(T.action("east_exit","走出蜀中","离开后不再折返。想回望，可先往西走。"))
	if w.took_leave: text="西坡的最后一点灯火已经隐去。" if alive else "谷里最后一截屋脊也沉进了火里。"
	if w.x==1: text="西边落石封了归路。只有往东走。"
	if alive and w.knocked and not w.took_leave and w.x==2: text="再往西一步就要踩上他的影子了。他摆摆手，催你上路。"
	var pins := []
	for d in [["right",1,0,"东"],["up",0,-1,"北"],["left",-1,0,"西"],["down",0,1,"南"]]:
		var x: int = w.x+d[1]
		var y: int = w.y+d[2]
		if not _road(l,x,y): continue
		var id: String = "walk_"+d[0]
		keys[d[0]] = id
		a.append(T.action(id,"向"+d[3]+"一步","走到 (%d,%d)"%[x,y]))
		pins.append({"x":x,"y":y-2,"id":id,"text":"·","color":T.PATH})
	var gu: bool = alive and not w.took_leave
	if gu:
		var gx := int(w.get("gu_x",5))
		if w.x!=gx or w.y!=5 or not w.knocked:
			pins.append({"x":gx,"y":2 if not w.knocked else 3,"text":"车" if s.cage_saved else "顾","color":T.FRIEND})
	pins.append({"x":w.x,"y":w.y-2,"text":"我","color":T.HERO})
	var v := T.page(SCENE,"A",goal,"",text,a,"晨",["顾嘉诚"] if gu and not s.cage_saved else [])
	v.map=1
	v.spawn="A"
	v.keys=keys
	v.status="亭西 · 回谷　　　　　　　　　亭东 · 出蜀"
	v.board={"rows":["    柱  柱     ","    ....     ",".............","    ....     "],"origin":[1,3],"cells":pins,"legend":"我 (%d,%d)　点相邻格或用方向键。"%[w.x,w.y]}
	return v

## 行记只读已经发生的事。旧档没有七碗明细，直接略过那一页。
static func _journal(s: Dictionary) -> Dictionary:
	var f:Dictionary=s.facts
	var gu:="西笼的水退了。我把二师兄的牌子和大师兄的放在了一起。"
	if s.FLAG_ROUTE_ALLY: gu="那晚我把实情告诉了他。月圆夜，西窗果然伸进来一架弩。"
	elif s.rescued: gu="好在那晚我下了毒窖。柴棚里躺了这些天，他的左手还能开弩。"
	elif s.cage_saved: gu="我割断西笼的索，背他出了谷。山亭一别，药车往西，我往东。"
	var tan:String=[
		"镖扎在左肩。大师兄咽气时，拳头里还攥着那截麻绳。",
		"大师兄拽了一把袖线。镖尖擦过我的腿，钉进了石头。",
		"大师兄替我挡了一镖。我替他把守夜的牌子翻到了正面。",
		"大师兄挡住毒镖，回手钉死了发射簧。铜环上两轻一重，还是那声饭号。"
	][int(f.get("挡镖因果",s.VAR_KARMA_TAN))]
	var pages:=[["同门","谭祥贵　"+tan+"\n顾嘉诚　"+gu]]
	if f.has("七碗试药"):
		var record:Dictionary=f["七碗试药"]
		var marks:=[]
		for dose in record.doses: marks.append({"full":"饮尽","half":"弃半","purge":"催吐"}[dose])
		var powder:="解毒散用掉了，那张油纸还留着。" if record.used_powder else "顾给的解毒散还缝在衣角里，一直没舍得拆。"
		pages.append(["七碗试药","　".join(marks)+"\n末夜体质 %d　药印 %d\n%s"%[record.body,record.mark,powder]])
	if f.has("黑市引路"):
		var trade:="唐铮给的半枚铜筹还在。过了这座亭子，舍不得花也没地方花了。"
		if f.has("裂甲回信"):
			trade=("一张拓片卷进空心镖壳，顺着竹筒滑进伤棚。" if f["裂甲回信"]=="空心镖壳" else "白苔一沾甲里子就转了黑。唐铮总算知道那七刀为什么不疼了。")+"\n两张试甲饭牌摘了下来。往后，他们去码头挣饭吃。"
		elif s.bag.has("夜白苔"): trade="那撮夜白苔还在药囊里。往后再有人给我端汤，先拿它试一试。"
		elif s.bag.has("空心镖壳"): trade="修伞摊换来的镖壳还有用。镖尾中空，恰好藏得下一封家书。"
		pages.append(["三颗钉",trade])
	var kit:=[]
	for row in [["ITEM_POISON_MELT","化筋散"],["ITEM_POISON_YANG","纯阳烈火散"],["ITEM_MECH_NEEDLE","子母针"],["ITEM_CULT_TALISMAN","残缺火球符"]]:
		if s[row[0]]: kit.append(row[1])
	var pack:="延寿药在顾的旧盏里。" if T.living(s) else "延寿药还在我身上。"
	pack+="试药簿和黑手套交给了顾。" if T.living(s) else "试药簿和黑手套投进了报事匣。"
	if kit.size(): pack+="\n随身还剩　"+"、".join(kit)
	pages.append(["出蜀行囊",pack+"\n《长春功》、暖阳宝玉和半枚山印都收进了储物袋。青羊渡的两张票据，我贴身带着。"])
	var i:int=s.local.leaf
	var choices:=[]
	if i+1<pages.size(): choices.append(T.action("next_leaf","翻到下一页"))
	choices.append(T.action("skip_credits","合上行记，继续赶路"))
	if i>0: choices.append(T.action("prev_leaf","回看前一页"))
	var v:=T.page(pages[i][0],"A","百毒谷行记　%d / %d"%[i+1,pages.size()],"三师弟",pages[i][1],choices,"晨")
	v.map=1
	return v

static func _tea(l: Dictionary) -> Dictionary:
	var frame: Array = ASIDE[l.coda]
	var a := [T.action("tea%d"%l.coda,"继续" if l.coda<3 else "听雨声渐歇"),T.action("skip_tea","略过这一段")]
	var v := T.page("出蜀官道","A","","",frame[0],a,"晨")
	v.map=1
	v.auto_ms = frame[5]
	v.board = {"rows":["  桌  桌   ",".........","     .   "],"origin":[1,3],"cells":[
		{"x":frame[1],"y":frame[2]-2,"text":"我","color":T.HERO},
		{"x":frame[3],"y":frame[4]-2,"text":"客","color":"#8DEDB4" if l.coda==2 else "#83A9AB"}],
		"legend":"檐下 · 半枚驿戳" if l.coda==2 else "蜀道 · 茶棚"}
	return v

static func view(s: Dictionary) -> Dictionary:
	var l: Dictionary = s.local
	var alive := T.living(s)
	match l.mode:
		"outside":
			if s.cage_saved:
				return _gate(s,"闸外有辆运药车。你扶顾坐稳，拿两块木板固定好他的右腿。他伸出左手。",[T.action("show","把试药簿给他看")])
			if alive:
				return _gate(s,"雨停了。顾把手一伸，问你要那本带出石榻的试药簿。",[T.action("show","把试药簿给他看")])
			return _gate(s,"两枚木牌并在一起，一大一小。山下问路梆，两短一长。没有人应。",[T.action("show","核对名册")])
		"proof_box":
			return _gate(s,"油布包里有试药簿和黑手套，袖中另放着你自己的炉鼎签。报事匣的竹筒正通外堡。",
				[T.action("drop","投进试药簿与黑手套"),T.action("check_sign","再看炉鼎签")])
		"ignite":
			return _gate(s,"顾把腰牌穿过装订绳，拿出炉鼎签。闸外还剩最后一道传火孔。" if alive else "火折还在袖里。你从名册里单独抽出炉鼎签，摊在传火孔前。",[T.action("burn","替他掀开回火闸" if alive else "点燃炉鼎签，送进回火槽")],"夜")
		"question":
			var v := _gate(s,"听好了，唐明伟是我杀的，禁室是我踹开的，火也是我顾嘉诚放的。至于百毒谷老三，昨夜出谷采药，叫后山山洪冲没影了。",
				[T.action("doubt","本家能信这套说辞？"),T.action("defend","我陪你回本家对质。")],"火")
			v.speaker="顾嘉诚"
			return v
		"path": return _path(s)
		"roll":
			var v := T.page(l.gate,"A","凡人 · 唐门诡局","","三年学徒契，到此为止。\n谭祥贵　　顾嘉诚　　唐明伟\n出蜀的路，三师弟自己走。",
				[T.action("credits","翻看百毒谷行记"),T.action("skip_credits","继续赶路")],"晨")
			v.map=1
			return v
		"journal": return _journal(s)
		"tea": return _tea(l)
		"skip_confirm":
			var v := T.page("官道茶棚","A","","","略过这段檐下的相逢？",[T.action("stay","继续看"),T.action("skip_end","略过，结束旅程")],"晨")
			v.map=1
			return v
	return T.page(l.gate,"A","","","雾尽，天明。",[T.action("end","回望这一程")],"晨")

static func _step(s: Dictionary, id: String) -> void:
	var l: Dictionary = s.local
	var w: Dictionary = l.walk
	match id:
		"walk_left": w.x-=1
		"walk_right": w.x+=1
		"walk_up": w.y-=1
		"walk_down": w.y+=1
	var alive := T.living(s)
	var gu := ["顾嘉诚"] if alive and not s.cage_saved else []
	if w.knocked and not w.took_leave:
		w.gu_x=maxi(1,int(w.get("gu_x",5))-1)
	if not w.arrived and w.x==6:
		w.y=5
		w.arrived=true
		if alive:
			T.lines(s,SCENE,"A",gu,[["顾嘉诚","到这儿吧。再送两里，倒像我也叫人撵出了师门。"]],"path","晨",1)
		else:
			T.lines(s,SCENE,"A",[],[["","晨光透过回单与汇票。谭祥贵的指印恰好压在那半枚骑缝印上。","……"],
				["三师弟","大师兄，我娘收到银子了。"],["三师弟","足足十两，一钱都没短。","……"]],"path","晨",1)
	elif alive and w.x==8 and not w.taught:
		w.y = 5
		w.taught = true
		T.lines(s,SCENE,"A",gu,[["","顾用弩柄在西柱上叩了两轻一重。笃、笃，咚。"],
			["顾嘉诚","土包子，耳朵竖起来。进城过石桥，左拐第三家是我家的顾记药行。前门要是落了锁，就绕去后门，照这个拍子敲。"],
			["三师弟","记下了。"],["顾嘉诚","就你那笨脑子？当面敲一遍我听听！"]],"path","晨",1)
	elif w.knocked and w.x<=5 and not w.followed and not w.took_leave:
		w.followed = true
		T.lines(s,SCENE,"A",gu,[["顾嘉诚","走反了，我的大仙人！出蜀的官道在你东边脚底下呢。"]],"path","晨",1)
	elif w.x==11 and not w.took_leave:
		w.took_leave=true
		if alive:
			s.note = "车轮声没入晨雾，只剩你的脚步。" if s.cage_saved else "一串脚步下石阶，一串踩进湿土。只剩后一串。"
		else: s.note="谷内最后一段屋脊沉进火里。你把包带从左肩换到了右肩。"

static func _gift(s: Dictionary) -> void:
	var l: Dictionary = s.local
	l.dose=true
	l.walk.y=5
	T.change(s,"延寿灵药",-1)
	s.facts["延寿灵药归属"]="顾嘉诚"
	var receiving := "你把白瓷瓶压进他左手里，退开一步。" if not s.FLAG_ROUTE_ALLY else "你把白瓷瓶塞进他握弩的手里，退开一步。"
	T.lines(s,"长命百岁","A",[] if s.cage_saved else ["顾嘉诚"],[
		["",receiving],["顾嘉诚","又是你煎的？上回那碗，苦得我三天嚼肉都没尝出味来。"],
		["三师弟","延寿的。瓶底有服法，凡人吃得。"],
		["","顾从旧包里摸出掉金的药盏，把瓷瓶搁进去。大小正好。盏上只剩一点金。","……"],
		["顾嘉诚","『长命百岁』前三个字叫你那好师父给蚀没了，临了倒叫你赔回来这么个『岁』字。"],
		["三师弟","二师兄嫌少？"],
		["顾嘉诚","……喂，你们修仙的人，往外头出一趟远门，动不动就得多少年？","……"],
		["三师弟","我也不知道。"],
		["","他连盏带瓶裹了两层，揣进怀里。"],
		["顾嘉诚","那小爷可得省着点活，省得等不到你回来还账。"]],"path","晨",1)

static func _proof(s: Dictionary, holder: String) -> void:
	T.change(s,"试药簿原件",-1)
	T.change(s,"黑蚕丝手套",-1)
	s.facts["物证归属"]=holder

static func _finish(s: Dictionary, seen: bool) -> void:
	s.facts["茶棚相逢"]=seen
	s.ending=s.local.gate
	s.local.mode="done"
	s.next=true

static func apply(s: Dictionary, id: String) -> void:
	var l: Dictionary = s.local
	var alive := T.living(s)
	var gu := ["顾嘉诚"] if alive and not s.cage_saved else []
	match id:
		"show":
			if alive:
				T.lines(s,"十一条人命","B",gu,[
					["","顾摊开油布，翻到谭祥贵那一页，用黑手套压住纸角。"],
					["三师弟","这一页上还记着你私拆封镖的案底呢。"],
					["顾嘉诚","往后翻翻看！后头整整七页，十一个有名有姓的同门师兄弟全折在里头了，你叫我怎么忍心撕？","怒"]],"ignite","晨",2)
			else:
				l.mode="proof_box"
		"check_sign":
			s.note="这张签上留着我的名字。一块儿投进去，唐门就知道该去青羊渡找谁问话了。"
		"drop":
			_proof(s,"报事匣")
			T.lines(s,"名册入匣","B",[],[["","谭、顾两页压平，油布裹着簿子和黑套滑入竹筒。匣盖一扣，锁舌咬死。"],
				["三师弟","这张签上留着我的名字……真要一块儿塞进去，唐门就知道该去青羊渡找谁问话了。","……"]],"ignite","雨",2)
		"burn":
			if alive: _proof(s,"顾嘉诚")
			for item in FLAME: T.change(s,item,-1)
			s.facts["引火人"]="顾嘉诚" if alive else "三师弟"
			s.facts["回火槽已燃"]=true
			T.lines(s,"焚谷","B",gu,[
				["","顾用左手点燃炉鼎签，纸上『二十七』三个字先卷成灰。你把火送进槽里，合闸。" if alive else "火舌吃掉『二十七』三个字。你把纸送进槽里，亲手合上闸板。","","火"],
				["","火线沿有顶的药廊回窜。啪、啪、啪。又是三声。六只药罐的影子一个个灭了。","！","火"],
				["","丹房瓦顶掀开，毒窑升起三道黑烟，最后是师徒通铺。湿石沟拦住了飞灰。","","火"],
				["","顾挪了挪身子，把装着试药簿的油布包护在胸前。" if alive else "铁链落地，房梁砸进雨里。袖中的断弩空响了一下。","……","火"]],"question" if alive else "outer","火",2)
		"doubt","defend":
			var reply := "蠢话！你一露面，头一件事就得把手伸出去叫长老们再搭一回脉。土包子，把你那双手揣严实了！"
			if id=="doubt":
				reply="铁脚箍上有他的亲笔手记，试药簿上有我的名姓，先叫他们查这两桩去。" if s.cage_saved else "头一桩有我钉在榻上的弩箭作证，第二桩西墙上还豁着那么大个窗户窟窿呢，剩下两句够那帮老头子查到明年开春了。"
			T.lines(s,"谁来应那一声","B",gu,[
				["三师弟","本家能信这套说辞？" if id=="doubt" else "我留下来陪你回本家对质。"],
				["顾嘉诚",reply,"！"],
				["","山下问路梆，两短一长。顾捡起车板上的断弩柄，叩闸回了一声。" if s.cage_saved else "山下问路梆，两短一长。顾把弩翻过来，叩闸回了一声。"],
				["顾嘉诚","他那本夺舍手记我翻过了，『顾嘉诚，无灵根』，明明白白六个字，倒省得我再去求神仙摸一回骨。你往后要走的那条道，小爷走不了。"],
				["三师弟","那也不必回本家受罚。你可以去外头闯荡江湖。"],
				["顾嘉诚","我要是一走了之，明早这本血账，谁替谭祥贵念给唐门上下听？","……"]],"outer","晨",2)
		"walk_left","walk_right","walk_up","walk_down": _step(s,id)
		"give": _gift(s)
		"knock":
			l.walk.knocked=true
			T.lines(s,SCENE,"A",gu,[["","你抬手叩向东柱。笃、笃。"],
				["顾嘉诚","哎！","！"],["","举到一半的手停在半空，又放了下来。"],
				["三师弟","……第三下还没敲呢。","……"],
				["顾嘉诚","屋里有人守着，听见动静早给你开门了，还非得叫你在门外头干等着？"],
				["","车夫扶着药车向西下坡，顾背着身子摆了摆手。" if s.cage_saved else "顾背着身子摆了摆手，转向西坡。"]],"path","晨",1)
		"stone":
			l.walk.stone=true
			T.lines(s,SCENE,"A",[],[["","你把两枚腰牌摆在干石上。延寿灵药挨着小的那枚。"],
				["三师弟","前头仙途吉凶难料……这瓶保命药，我得自己留着。","……"],
				["","瓶塞压紧，两牌一并收回。"]],"path","晨",1)
		"east_exit":
			if not alive: s.facts["延寿灵药归属"]="三师弟"
			l.mode="roll"
			s.note="晨雾合过两根亭柱。" if alive else "一、二、三。第四声脚步落在黑暗里。"
		"credits":
			l.leaf=0
			l.mode="journal"
		"prev_leaf": l.leaf-=1
		"next_leaf": l.leaf+=1
		"skip_credits":
			l.erase("leaf")
			l.coda=0
			l.mode="tea"
		"tea0","tea1","tea2": l.coda+=1
		"tea3": _finish(s,true)
		"skip_tea": l.mode="skip_confirm"
		"stay": l.mode="tea"
		"skip_end": _finish(s,false)

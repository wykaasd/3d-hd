extends "res://opening/common.gd"
## A burnt stick, a white circle and a pair of gilt cups. Gu changes his
## conduct only after the morning interrogation, not on seeing the soup.
const WOOD := ["竖","横","竖"]
const WASH := {"rim":"罐口","wall":"内壁","base":"罐底"}
const ORIENT := [Vector2i(2,1),Vector2i(3,2),Vector2i(2,3),Vector2i(1,2)]

func rubbing(q: Dictionary,g: Dictionary) -> Dictionary:
	var teacher: bool=q.day==4
	var v:=page(q,"J" if teacher else "O","比对缺口","",
		"底下的缺口朝西。转动%s，让两道白边重叠。\n当前缺口朝%s。" % ["炉圈拓样" if teacher else "炭拓",WIND[g.angle]],
		{"ccw":"向左转九十度","cw":"向右转九十度"},{"goal":"把转动的缺口对到西边","cast":[SHI,GU] if teacher else [GU]})
	grid(v,[" . ","..."," . "],"金字是待转的拓样，西侧是罐底的旧痕。")
	tile(v,1,2,"缺",TEAL)
	tile(v,2,2,"罐",DIM)
	tile(v,ORIENT[g.angle].x,ORIENT[g.angle].y,"拓",GOLD)
	link_key(v,"left","ccw")
	link_key(v,"right","cw")
	return v

func brew(q: Dictionary,g: Dictionary) -> Dictionary:
	var t: Dictionary=q.today
	var a:={"join":"合炉试纹","swap":"对调两槽","field":"退料，回田边换药"}
	if not g.get("verified",false): a["test"]="顺手比一比罐底炭拓"
	var herbs:=["暖灯须","抱霜叶","空铃荚"]
	var v:=page(q,"N","解寒汤 · 双槽小炉",ME,
		"左槽雪纹，右槽闭环。霜须暖化，闭须通气。先试纹，两纹都消才起炉。\n左 · %s　右 · %s" % [herbs[t.items[0]],herbs[t.items[1]]],
		a,{"goal":"化去霜纹，打开闭环","status":"炉圈已核" if g.get("verified",false) else "炭拓还在","fx":"火"})
	grid(v,[". .",". ."],"上排是症候，下排是药性。点下排交换左右。")
	tile(v,1,1,"霜",ICE)
	tile(v,3,1,"闭",VIOLET)
	for i in 2:
		tile(v,i*2+1,2,["暖","凝","通"][t.items[i]],GOLD,"swap")
	return v

func return_path(q: Dictionary,g: Dictionary) -> Dictionary:
	var v:=page(q,"G","搁下，走","",
		"门里没有声音。左边第五块廊板，就是自己的房门。"+("碗还在原处。廊下站着人，他不肯过来。" if g.get("back",false) else ""),
		{},{"goal":"走回西边的房门","fx":"夜"})
	grid(v,["     碗","门    门","......"],"沿木廊向西。走进房门，灯影才会从他门前消失。",[9,22])
	tile(v,g.x-8,3,"我")
	if g.x==9:
		add(v,"door","推开自己的门")
		tile(v,1,2,"门",TEAL,"door")
		link_key(v,"up","door")
	if g.x>9:
		add(v,"left","向西一步")
		tile(v,g.x-9,3,"西",ICE,"left")
		link_key(v,"left","left")
	if g.x<14:
		add(v,"right","折回一步")
		tile(v,g.x-7,3,"东",ICE,"right")
		link_key(v,"right","right")
	else:
		add(v,"look","回头看一眼")
	return v

func present(_s: Dictionary,q: Dictionary) -> Dictionary:
	var g: Dictionary=q.gu
	var v: Dictionary
	match q.phase:
		"g.jars":
			return page(q,"O","长命百岁",GU,
				"脏手拿远点！瞧见上头『长命百岁』四个描金字没有？一窑里就挑出这么两只，碰掉一星金粉，你白干三年也赔不起。",
				{"sign":"柴房值日牌上，今儿写的是二师兄。"},{"goal":"去井台看顾嘉诚的两只茶盏","cue":"！"})
		"g.order":
			return page(q,"O","谁入门最晚",GU,
				"哟，还认得几个字呢？那你倒数数，这百毒谷里谁入门最晚。柴归你劈，毒罐也归你洗。里外都给我刷足三遍！",
				{"bucket":"接住他踢来的木桶"},{"cue":"怒"})
		"g.wood":
			return page(q,"L","劈柴墩",ME,
				"柴垛在左，墩子在右。木头干裂了，顺着纹路下斧，省力气。",
				{"take":"从柴垛搬三段木头"},{"goal":"去柴棚劈三段柴"})
		"g.chop":
			v=page(q,"L","顺纹落斧","",
				"第%s段　木纹朝%s。"%[DIG[g.logs+1],WOOD[g.logs]],
				{"vertical":"顺竖纹劈下","across":"顺横纹劈下"},{"status":"已劈 %d / 3"%g.logs,"goal":"竖纹竖劈，横纹横劈"})
			grid(v,["..."],"纹路以字标出。逆纹会卡住斧头。")
			for i in 3:
				tile(v,i+1,1,"柴" if i<g.logs else WOOD[i],GOLD if i==g.logs else DIM)
			return v
		"g.stick":
			return page(q,"L","斧口卡住了",ME,"逆着纹，斧头都让木头咬住了。前面劈好的那几块还在墩子下。",
				{"pull":"拔回斧头，重劈这一段"},{"cue":"汗","remote":true})
		"g.water":
			return page(q,"O","井台 · 刷罐",ME,"还差一口毒罐。闹出人命来，簿子上可写着谁最后经的手。",
				{"water":"从井里提一桶水"},{"goal":"打水，刷干净毒罐"})
		"g.wash":
			var a:={}
			for k in WASH:
				if not g.washed.has(k): a[k]="刷三遍 · "+WASH[k]
			return page(q,"O","连罐底也得刷","",
				"罐口一层灰，里头还挂着药垢。把罐口、内壁和罐底各刷三遍。"+("罐底那道白圈却纹丝不动。" if g.washed.has("base") else ""),
				a,{"status":"刷净 %d / 3"%g.washed.size(),"cast":[GU]})
		"g.ring":
			return page(q,"O","刷不掉的白圈",ME,"罐底剩一圈白。正西边，缺了个牙口。",{"again":"翻过罐，再刷一次"},{"cue":"？"})
		"g.charcoal":
			return page(q,"O","一块黑炭",ME,
				"还在。得给自己留个凭据。柴墩底捡的那块炭，正好派上用场。",
				{"rub":"用炭拓下带缺口的白圈"},{"goal":"留下证据，再交差"})
		"g.test":
			return page(q,"O","谁替谁当差",GU,"小子，昨儿这罐子是你刷的吧？来，指给我瞧瞧，这一圈白的是什么。",
				{"compare":"把罐倒扣，取出缺口炭拓"},{"goal":"回井台，请顾嘉诚验罐"})
		"g.rotate": return rubbing(q,g)
		"g.word":
			return page(q,"O","两圈叠成一圈",ME,"炭拓上的缺口，跟罐底刚好合在一起。",
				{"verify":"请二师兄验罐","duty":"把值日牌翻给他看"},{"cast":[GU]})
		"g.scoff":
			return page(q,"O","谁的差事",GU,
				"刷不干净还拿炭给描下来？怎么着，明儿劈不动柴火，你也打算画一捆交差？" if g.retort=="verify" else
				"想跟师父打小报告尽管去，顺便把罐底这圈白印子也端过去，省得他老人家再跑一趟。",
				{"keep":"把炭拓折好，去上早课"},{"cue":"……"})
		"g.wake":
			return page(q,"H","第三夜 · 起夜","",
				"才躺下，隔壁又开始试簧。第一下。第二下。第三下。\n前三声间隔一样长。",
				{"hear":"披衣出门，听动静"},{"goal":"听寝廊那头的动静","cue":"？"})
		"g.dart":
			return page(q,"G","试镖",GU,
				"一个个背地里嚼舌根，说我顾家的暗器全靠银子铺路。等着瞧，明儿我就叫你们看看这记回风镖拐不拐得过来！",
				{"open":"听到第四下，推开一掌宽"},{"goal":"沿廊到顾嘉诚的门外"})
		"g.warn":
			return page(q,"G","第四下",GU,
				"「别进来！地上那半截镖头淬了寒毒……谁准你推我门的？」\n竹筒滚到门坎。顾嘉诚单膝砸地，左臂还横在你跟前。",
				{"inspect":"留在门外，借灯查看"},{"cue":"！","fx":"毒"})
		"g.inspect":
			var a:={}
			if not g.get("dart",false): a["dart"]="看桌上的镖"
			if not g.get("arm",false): a["arm"]="看撑桌的手"
			if g.get("arm",false) and not g.get("read",false): a["card"]="对照早课药签"
			if g.get("arm",false) and g.get("dart",false):
				a["ask"]="寒毒往上爬了。我去叫师父……"
			var lines:=[]
			if g.get("dart",false): lines.append("镖尾比匣盖上的印样多了一孔。唐门封签还断在钳下。")
			if g.get("arm",false): lines.append("护腕覆着蓝霜，三枚通气纹都黑了。刻字『遇寒生霜，气闭则墨』。")
			if g.get("read",false): lines.append("今天药签上正是这两笔。霜，闭。")
			return page(q,"G","门内寒霜",ME,"灯在桌上，断镖和护腕都能看清。" if lines.is_empty() else "\n".join(lines),a,
				{"goal":"认清镖和护腕两处异样","cast":[GU],"fx":"毒"})
		"g.rule":
			return page(q,"G","唐门封镖",GU,
				"站住！私拆唐门封镖，按门规要废掉使镖的手！你小子要是恨我白日里使唤你，现在尽管去敲那扇门。",
				{"cover":"把门掩好。","never":"你没见过我。"},{"cue":"怒","fx":"毒"})
		"g.answer":
			return page(q,"G","门缝里的声音",GU,
				"废话，我这胳膊要是还抬得起来，早把你轰出去了。" if g.answer=="cover" else "瞧把你吓的……天塌下来也先砸高个儿，轮不着你这矮冬瓜顶缸。",
				{"shut":"替他掩门"},{"cue":"……"})
		"g.secret":
			return page(q,"G","他先叫我退",ME,
				"闹出人命，师父头一个先查我刷的毒罐。再说，断镖掉下来的时候，他自己疼得站不住，倒先喝住我别踩上去。",
				{"herbs":"去拾两味落料","refuse":"望一眼药庐的灯"},{"goal":"不惊动值夜的人，去药田"})
		"g.weeds":
			return page(q,"E","草药不能少",ME,"田里的草药少一株都得对账。只能捡垄边掉下来的残叶，根须半寸也别碰。",
				{"pick":"摸到畦南，拾落料"},{"goal":"再认一遍霜与闭"})
		"g.hearth":
			return page(q,"N","清炉灰，不必留名",ME,"扫帚还在原处。用袖子掩一下炉口，这点火光就漏不到院外去。",
				{"stoke":"拨开余烬，开双槽"},{"goal":"把夜料带到田边小炉"})
		"g.brew": return brew(q,g)
		"g.ready":
			var a:={"take":"端解寒汤回寝廊"}
			if not g.get("verified",false): a["test"]="临走比一比炉圈"
			return page(q,"N","盖住火光","",
				"雪纹化成水点，闭环开了一道口。白汽直升，罩下两声清响。"+("铁圈与炭拓严丝合缝。" if g.get("verified",false) else "铁圈边露出了缺牙。"),
				a,{"status":"解寒汤一碗","fx":"火"})
		"g.give":
			return page(q,"G","无人应声","","门缝刚好能过一只碗。门内那只手已经退到桌边。",
				{"push":"贴地推到门槛"},{"goal":"把解寒汤悄悄留下","status":"解寒汤一碗"})
		"g.push":
			return page(q,"G","木门下沿","", "碗底擦过木头，停在门槛上。再往前一格，就搁稳了。",
				{"inside":"轻推一格，搁在屋内","loose":"松开手"},{"status":"门槛 (14,23)","remote":true})
		"g.walk": return return_path(q,g)
		"g.drink":
			return page(q,"H","第五声脚步之后","",
				"你跨进房门，隔壁才有了动静。瓷底磕木头。一只空碗落回桌面。护腕上的蓝霜一片片剥落，三枚通气纹重新亮起。",
				{"sleep":"不声张，回床睡下"},{"goal":"回铺位，别留下痕迹"})
		"g.question":
			return page(q,"J","师父只问了一句",SHI,
				"昨夜谁动过田边那座小炉？\n顾嘉诚站在桌边，药杵停了，只听见檐水往下滴。",
				{"paper":"递上炭拓，由我认下","pot":"请师父验旧罐"},{"cast":[SHI,GU],"goal":"答复师父，守住昨夜的事","cue":"？"})
		"g.excuse":
			return page(q,"J","这火是我点的",ME,
				"回师父，是徒儿。白日里刷罐见罐底粘了圈白灰，怕坏了师父的药，起夜去小炉边比对了一下。" if g.excuse=="paper" else
				"回师父，徒儿怕毒罐没刷净留了余毒，起夜拿去炉边验了验，师父一瞧便知。",
				{"prove":"展开炭拓，比对炉圈"},{"cast":[SHI,GU]})
		"g.master":
			return page(q,"J","严丝合缝",SHI,
				"下回拿指甲刮一点，自己尝尝便是。少费谷里的炭火。",
				{"wait_out":"等师父走远"},{"cast":[SHI,GU],"cue":"……"})
		"g.deny":
			return page(q,"J","小爷可没求过你",GU,
				"喂，你自个儿可听真了。昨晚那碗汤是你上赶着端来的，小爷可没求过你，更不欠你人情。",
				{"washed":"碗刷干净了么？"},{"cue":"！"})
		"g.clean":
			return page(q,"J","一只洗了三遍的碗",GU,"刷了！……里外三遍。",
				{"return":"接回空碗"},{"cue":"……"})
		"g.kick":
			return page(q,"H","第六夜 · 一响","",
				"半夜，水车第四次拍在石槽上。砰！门被一脚踹开，一只折得方方正正的纸包落在床边。",
				{"get":"向东拾起纸包"},{"cast":[GU],"cue":"！"})
		"g.door":
			return page(q,"H","半夜敲门",GU,"嘘！隔着两间屋都听得见你翻身，别把师父招来。",
				{"step":"走到门槛，看看他手里的两只盏"},{"cue":"……"})
		"g.questions":
			var a:={}
			if not g.get("package",false): a["drug"]="问药包"
			if not g.get("cups",false): a["cups"]="问两只宝贝茶盏"
			if g.get("cups",false) and g.get("package",false):
				a["clear"]="这包药收下，前头那碗汤就算两清了？"
			if g.get("cups",false): a["bottom"]="把两只盏翻过来"
			return page(q,"H","只剩一个「岁」",ME,
				"他举着两只小盏。一只映出四点金光，另一只，只有一点。纸包还在我手里。",
				a,{"cast":[GU],"goal":"问清药包与试盏两件事"})
		"g.drug":
			return page(q,"H","纸包",GU,
				"土包子，压箱底的解毒散就这么一包，省着点用！师父的汤别全喝光。别傻乎乎全往肚里灌。",
				{"back":"把药包拢在掌心"},{"cue":"！"})
		"g.cups":
			v=page(q,"H","顾宅的描金釉",GU,
				"一只盛井水，一只刮了点锅沿余汤。才泡了三天，『长命百岁』四个字就蚀得只剩个『岁』了！你那副乡下肚肠，比我家的描金釉还禁得住烧？",
				{"back":"看清楚了","bottom":"翻过来看盏底"},{"cue":"……"})
			grid(v,["....","...."],"上排井水，下排固本汤。顾拿最舍不得的茶盏试了三天。")
			for i in 4:
				tile(v,i+1,1,"长命百岁"[i],GOLD)
				tile(v,i+1,2,"岁" if i==3 else "蚀",GOLD if i==3 else DIM)
			return v
		"g.bottom":
			return page(q,"H","盏底 · 顾宅，嘉诚周岁",GU,"我娘当年留给我的周岁物件……看够没有？看够了赶紧撒手！",
				{"back":"把两只盏还给他"},{"cue":"怒"})
		"g.debt":
			return page(q,"H","还什么还",GU,
				"清什么清？你小子要是不声不响死在我隔壁屋，还得小爷出力气替你刨坑埋了。你说到底谁吃亏？",
				{"put":"退回屋里，收好药包"},{"cue":"……","goal":"收下顾嘉诚的解毒散"})
	return {}


func act(s: Dictionary,q: Dictionary,id: String) -> void:
	var g: Dictionary=q.gu
	var t: Dictionary=q.today
	match q.phase:
		"g.jars": q.phase="g.order"
		"g.order": q.phase="g.wood"
		"g.wood":
			g["logs"]=0
			q.phase="g.chop"
		"g.chop":
			if ("竖" if id=="vertical" else "横")==WOOD[g.logs]:
				g["logs"]+=1
				if g.logs==3: q.phase="g.water"
			else:
				q.phase="g.stick"
		"g.stick": q.phase="g.chop"
		"g.water":
			g["washed"]=[]
			q.phase="g.wash"
		"g.wash":
			g.washed.append(id)
			s.note=WASH[id]+"刷足三遍。"
			if g.washed.size()==3:
				q.phase="g.ring"
		"g.ring": q.phase="g.charcoal"
		"g.charcoal":
			s.facts["缺口白圈炭拓"]=true
			once(q,"G01")
			evening(q)
		"g.test":
			g["angle"]=2
			q.phase="g.rotate"
		"g.rotate":
			g["angle"]=posmod(g.angle+(1 if id=="cw" else -1),4)
			if g.angle==3:
				q.phase="g.master" if q.day==4 else "g.word"
			else:
				s.note="还露着两道白边。"
		"g.word":
			g["retort"]=id
			q.phase="g.scoff"
		"g.scoff":
			once(q,"G02")
			s.note="真出了岔子，担干系的恐怕是我这个刷罐的。"
			q.phase="a.slip"
		"g.wake": q.phase="g.dart"
		"g.dart": q.phase="g.warn"
		"g.warn": q.phase="g.inspect"
		"g.inspect":
			if id=="ask": q.phase="g.rule"
			elif id=="card": g["read"]=true
			else: g[id]=true
		"g.rule":
			g["answer"]=id
			q.phase="g.answer"
		"g.answer":
			once(q,"G03")
			s.facts["断镖与寒霜护腕"]=true
			q.phase="g.secret"
		"g.secret":
			if id=="refuse":
				s.note="这事捅出去，唐门真会废了他那只手。我犯不着跟他结这么深的死仇。"
			else: q.phase="g.weeds"
		"g.weeds":
			if not t.night:
				t["night"]=true
				t["items"]=[-1,-1]
				t["seen"]=[]
				t["leaf"]=1
				t["lesson"]=false
			q.phase="a.pick"
		"g.hearth": q.phase="g.brew"
		"g.brew","g.ready":
			match id:
				"test":
					g["verified"]=true
					s.note="缺口对上了。罐底那圈白，是搁在夜炉铁圈上蹭出来的。"
				"field": q.phase="g.weeds"
				"swap": t.items.reverse()
				"join":
					if t.items==[0,2]:
						t["items"]=[-1,-1]
						g["soup"]=true
						once(q,"G04")
						q.phase="g.ready"
					else:
						s.note="抱霜叶本就聚寒，拿它去解霜只会越封越死。回田边换一味。" if 1 in t.items else "两槽放反了。左暖右通，试着换一换。"
				"take": q.phase="g.give"
		"g.give": q.phase="g.push"
		"g.push":
			if id=="loose":
				s.note="碗还在门槛上，再往前推一格。"
			else:
				g["soup"]=false
				g["x"]=14
				q.phase="g.walk"
		"g.walk":
			match id:
				"left": g["x"]-=1
				"right":
					g["x"]+=1
					g["back"]=true
				"look": g["back"]=true
				"door": q.phase="g.drink"
		"g.drink":
			g["drank"]=true
			once(q,"G05")
			start_day(q,4)
		"g.question":
			g["excuse"]=id
			q.phase="g.excuse"
		"g.excuse":
			g["angle"]=1
			if g.get("verified",false):
				q.phase="g.master"
				s.note="两处缺口叠成了一道线。"
			else:
				q.phase="g.rotate"
		"g.master": q.phase="g.deny"
		"g.deny": q.phase="g.clean"
		"g.clean":
			if g.drank and once(q,"G06"):
				s.VAR_TRUST_GU=clampi(s.VAR_TRUST_GU+45,-20,100)
				s.facts["解寒守密"]=true
			q.phase="a.slip"
		"g.kick": q.phase="g.door"
		"g.door": q.phase="g.questions"
		"g.questions":
			q.phase={"drug":"g.drug","cups":"g.cups","bottom":"g.bottom","clear":"g.debt"}[id]
		"g.drug":
			g["package"]=true
			q.phase="g.questions"
		"g.cups":
			g["cups"]=true
			q.phase="g.bottom" if id=="bottom" else "g.questions"
		"g.bottom":
			s.facts["顾宅，嘉诚周岁"]=true
			q.phase="g.questions"
		"g.debt":
			if once(q,"G07"):
				s.VAR_TRUST_GU=clampi(s.VAR_TRUST_GU+10,-20,100)
				s.facts["固本汤蚀釉"]=true
				q["powder"]=true
			s.note="门轻轻带上了。油纸包进了衣襟，只有这一包。"
			start_day(q,7)

extends "res://opening/common.gd"
## P01–P07. P03 and the fog walk use bamboo.gd.
func present(_s: Dictionary, q: Dictionary) -> Dictionary:
	var p: Dictionary = q.pro
	var v: Dictionary
	match q.phase:
		"p.road":
			return page(q,"A","青石山道",ME,
				"钱袋翻了个底，只落下一文。娘在青羊渡替人挑水，三天前，连一担也提不起来了。\n山雨初歇，云里传来三声木梆。日头照着界碑，半张招帖还湿着。",
				{"read":"掀开招帖","climb":"揣好路引，上山报名"},
				{"goal":"验看招帖，或到山上报名","status":"最后一文","checkpoint":"序章 · 百机坪入蜀"})
		"p.notice":
			return page(q,"A","招徒榜","",
				"「入选唐门，支给安家银。」下半张糊在青石上。抠开湿透的纸角，底下还压着一行小字。\n「落选者，回程盘缠自备。」",
				{"climb":"顺青石级去报名桌"},{"cue":"……","goal":"上百机坪交路引"})
		"p.desk":
			return page(q,"B","一张还没盖印的单子","",
				"书吏把笔横在账上。「收银子的人住哪条街，哪一户？」\n%s路引背后，留着娘的指印。旁边三行小字写着『青羊渡　粥棚　挑水换粥』。" % ("" if p.get("notice",false) else "底簿说，入选支银，落选自备盘缠。"),
				{"paper":"递路引，抄寄银处"},{"cue":"？","goal":"向书吏登记寄银处"})
		"p.address":
			var a := {}
			if not p.get("town",false):
				a["ferry"]="渡口 · 青羊渡"
				a["mill"]="渡口 · 青石渡"
			if not p.get("hut",false):
				a["inn"]="住处 · 驿舍"
				a["soup"]="住处 · 粥棚"
			if a.is_empty():
				a["mark"]="核对无误，按指印"
			return page(q,"B","领银人住址",ME,
				"没落脚的屋子。劳您多写几个字，替人挑水换粥的那个老婆婆就是我娘。\n路引　青羊渡　粥棚\n寄单　%s　%s" % ["青羊渡" if p.get("town",false) else "□□□","粥棚" if p.get("hut",false) else "□□"],
				a,{"goal":"逐栏抄录，错栏可以重填"})
		"p.ticket":
			return page(q,"B","二十七号","",
				"书吏把寄银单卷到竹签上。「先考进去再说吧。落了选，这张废纸只够你拿去点灶火。」\n骑缝处还缺半个红印。",
				{"take":"接过二十七号竹签"},{"goal":"保管好未盖戳的寄银单"})
		"p.meet":
			return page(q,"C","归门道上", "",
				"漆匣里咔、咔两声。一个锦衣少年把匣子从左臂换到右臂，横跨一步，正堵在路中。",
				{"ask":"这位师兄，请问去竹林试场……","pack":"先收好铺盖"},
				{"cast":[GU],"cue":"！","goal":"让开归门弟子的路"})
		"p.rude":
			return page(q,"C","谁是你师兄",GU,
				"谁是你师兄？没长眼睛不会自个儿看路碑去？",
				{"hold":"把湿铺盖往怀里一收"},{"cue":"？"})
		"p.yield":
			v = page(q,"C","归门道 · 候检凹位",GU,
				"喂，乡下来的，把你那卷烂铺盖往边上挪挪！我这匣面上的大漆磕掉一块，把你卖了扛一年活都赔不起。",
				{"right":"向右让一格"},{"cue":"怒","goal":"让到东侧空位，他才肯过"})
			grid(v,["#顾#","#..","#..","#.#"],"右侧凹位只容一人。顾抱匣站在路中。",[4,22])
			tile(v,2,3,"我")
			tile(v,3,3,"让",TEAL,"right")
			link_key(v,"right","right")
			wait_option(v,"站着等他先走")
			return v
		"p.passed":
			return page(q,"C","让路",ME,
				"看他鞋底干干净净的，一点泥都没沾。扛包是什么滋味，他肯定没受过。\n他抱匣往南走远了。正北的竹门浮出一道签槽。",
				{"north":"沿凹位北上"},{"goal":"自行前往验签闸"})
		"p.slot":
			return page(q,"D","横竹闸","",
				"槽面只有两道字。「一人一签。取甲自护。」从缺口往北望，听竹亭的檐角正对着整片竹道。",
				{"insert":"将二十七号签插进侧槽"},{"status":"竹签未烙印","goal":"验签，取护考竹甲"})
		"p.armor":
			return page(q,"D","自取护甲",ME,
				"原签退回来了。闸板一抬，风里全是竹叶的腥气。墙边几件护考竹甲，胸口全扎过眼儿。",
				{"wear":"挑一件穿好，独自进林"},{"cue":"……"})
		"p.flint":
			return page(q,"E","机关竹林 · 一条折廊",ME,
				"风一吹，竹叶上的水珠噼啪打在竹板上。头一串脚印到前面就断了。贴着左手边的竹根，有半支断箭。",
				{"enter":"踏入折廊"},{"goal":"辨箭痕，用石子探路","status":"竹甲在身"})
		"p.lime":
			return page(q,"I","试场墙根","",
				"出林交还竹甲和余石。东闸前，木甲眼孔亮起两束橙光。墙根裂开一只补墙纸袋，白灰漏在地上。",
				{"take":"撕纸裹一把石灰"},{"goal":"取石灰，再入阵"})
		"p.fight":
			return page(q,"I","木甲守门",ME,
				"我往哪边挪，它那对眼孔就跟着往哪边转……\n闸上刻着「拔下背销，持销过闸」。",
				{"enter":"跨进考圈"},{"status":"石灰一包","goal":"制服木甲，取下背销"})
		"p.pin":
			return page(q,"I","东闸 · 交销","",
				"木甲折膝，东闸升起。考头接过背销。「别人上来都拿拳脚硬砸，你倒抠把墙灰糊它眼睛，跟谁学的野路子？」",
				{"give":"逃荒路上让野狗追急了，抓着什么撒什么。"},{"goal":"把背销交给考头烙印"})
		"p.east":
			var a := {"stone":"凭过关印去测骨"}
			if not p.get("reread",false):
				a["ladder"]="去看放下的运石垂梯"
			return page(q,"I","过关印","",
				"签头多了一个焦黑的「过」字。试场东边排着一队人，石碑前不断传来三声磬响。",
				a,{"goal":"到东边的石碑验根骨"})
		"p.ladder":
			return page(q,"J","运石旧路",ME,
				"交过背销，才给放下这道垂梯。顺着两道车辙往西，回山脚再看一眼那张招帖，还来得及。",
				{"return":"下梯，循车辙回望石界","here":"留在坪上，去测骨"})
		"p.revisit":
			return page(q,"A","山脚旧榜",ME,
				"『落选者，回程盘缠自备。』我这一路能省的都省了，还是只剩一枚钱。",
				{"here":"收好签，去东坪石碑"},{"status":"过关印仍在"})
		"p.stone":
			return page(q,"M","测骨石碑","",
				"前一个人抽手，三格全亮。记名吏笑着让开了路。到你了。\n碑文「验习武根骨，三格过线」。",
				{"press":"出示烙印，按住碑面一拍"},{"goal":"把手放在石碑上"})
		"p.rejected":
			var a := {"claim":"找记名吏讨说法"}
			if not p.get("again",false):
				a["again"]="松手，再试一次"
			v=page(q,"M","只亮一格",ME,
				"差爷，我过了两道暗弩，木甲的背销也拔下来了……",
				a, {"cue":"……","goal":"石碑止在一格","status":"石磬只响一声"})
			grid(v,["#.#","#.#","#.#"],"最下一格亮起。旁边两格同样刻着掌纹，却冷冰冰的。")
			tile(v,2,1,"三",DIM)
			tile(v,2,2,"二",DIM)
			tile(v,2,3,"一",GOLD)
			return v
		"p.reject":
			return page(q,"M","削角的竹签","",
				"「手脚是挺机灵，可惜筋骨太糙，练不得唐门暗器。下山投个篾匠铺子，兴许还能混口饭吃。」\n一刀削下签角。寄银单原样退回。",
				{"leave":"领退签，走退场道"},{"goal":"取回退签，离开测骨台"})
		"p.herbalist":
			return page(q,"K","退场道 · 一只黑手套",SHI,
				"能活着走出竹林，倒栽在一块破石头上？手伸过来我瞧瞧。",
				{"show":"递上退签，伸手验脉"},{"cast":[SHI,TAN],"goal":"让药师搭脉"})
		"p.pulse":
			return page(q,"K","黑蚕丝", "",
				"背篓汉子把药篓放在路边。药师戴黑蚕丝手套的左手扣住你的腕子。一圈幽绿的波纹擦地滑出去，碰到脚下，又折了回来。",
				{"listen":"忍住不动，等他开口"},{"cast":[SHI,TAN],"fx":"魂","cue":"……"})
		"p.price":
			return page(q,"K","十两",SHI,
				"老夫唐明伟。百毒谷缺个看炉火的药童。管饱饭，安家银给你补到十两。",
				{"years":"要签几年？","silver":"银子哪天给？"},{"cast":[SHI,TAN]})
		"p.term":
			return page(q,"K","纸上三年",SHI,
				("先签三年。熬得下来，三年后随你去留。" if p.term=="years" else "银子现成，只是你这小身板，揣着十两银子敢下山么？")+
				"\n契上写着「三年，今日支银，保人同押」。",
				{"send":"银子搁我怀里，走不到渡口。求您在这儿寄。"},{"cast":[SHI,TAN]})
		"p.contract":
			var a := {}
			var checks := ["青羊渡粥棚","足银十两","脚钱谷里出"]
			for i in 3:
				if not p.checks.has(i):
					a["seal%d"%i]="核对 · " + checks[i]
			if a.is_empty():
				a["stamp"]="请驿吏当面盖戳"
			return page(q,"K","先验寄银单",SHI,
				"倒是个心细的。祥贵，过来给你三师弟画个保。\n寄银单摊在驿柜。收银处、分量、脚钱，一处也不能含糊。",
				a,{"status":"已核 %d / 3"%p.checks.size(),"cast":[SHI,TAN],"goal":"先看驿戳，再按学徒手印"})
		"p.sign":
			return page(q,"K","骑缝印","",
				"银锭碰秤盘。驿吏将红戳盖过骑缝，正好一半在存根上。\n「青羊渡粥棚　足银十两　脚钱由百毒谷付」",
				{"sign":"按下学徒手印，交驿封袋"},{"cast":[SHI,TAN],"goal":"签下三年看火契"})
		"p.surety":
			return page(q,"K","保人 · 谭祥贵",TAN,
				"收好这半张骑缝存根。渡口那边要是少给一钱银子，你回来找我。",
				{"receipt":"接好存根，拜师"},{"status":"十两已寄　身上一文","cast":[TAN,SHI]})
		"p.summit":
			var a := {"gate":"随师父下山"}
			if not p.get("pavilion",false):
				a["mist"]="西望听竹亭"
			return page(q,"K","退场道尽头",ME,
				"寄银单上的半个红印齐了。往北过了石门，这场招徒试就再回不来了。",
				a,{"goal":"去入谷窄门，或先往听竹亭看一眼"})
		"p.arch":
			return page(q,"L","入谷窄门",TAN,
				"山里黑得快，跟紧我。过了这道门，试场就封了。",
				{"depart":"随队入谷","back":"还想回头看一眼"},{"cast":[TAN,SHI],"goal":"确认离开百机坪"})
		"p.valley":
			return page(q,"A","暮入百毒谷","",
				"夕阳还照着屋脊。铁门上，风灯底下垂着个蝎尾似的钩。有人在里头问：「几号？跟谁的？」",
				{"report":"二十七，唐师父新收的。"},{"cast":[TAN,GU,SHI],"goal":"隔着铁门报上签号"})
		"p.sting":
			return page(q,"A","灯下的乌尾蝎","",
				"谭祥贵伸左手去掀枯藤，一只乌尾毒蝎落在他手背。尾钩抬起，嗒、嗒两下。那只手还攥着藤条。",
				{"hand":"查看大师兄的手背"},{"cast":[TAN],"cue":"！"})
		"p.hand":
			return page(q,"A","两点血",TAN,
				"「哪只手？」\n你刚喊出『有蝎子』，他却抬起了右手。抓着藤条的左手上，明明多了两点血。",
				{"scorpion":"……左手。再看他脚下。"},{"cast":[TAN],"cue":"？"})
		"p.dead":
			return page(q,"A","先死的那个",ME,
				"毒蝎翻了肚皮，八条腿蹬了两下，再也不动。大师兄只在裤腿上擦了擦手。\n怎么连哪只手挨了蛰都觉不出来？",
				{"rise":"起身，让大师兄先过门"},{"cast":[TAN],"cue":"……"})
		"p.hurry":
			return page(q,"A","又是你",GU,
				"怎么又是你？土包子，蹲那儿数它几条腿呢？走快点成不成，难不成叫我顾嘉诚站风口里替你守一宿大门？",
				{"yield":"退一步，让开门道"},{"cast":[GU,TAN,SHI],"cue":"怒"})
		"p.cross":
			v=page(q,"A","过门槛",SHI,"少废话。老三，这是你二师兄，先进谷吧。",
				{},{"cast":[SHI,TAN,GU],"goal":"跟在谭身后往北走"})
			grid(v,["#唐#","谭.顾","#.#","#门#","#.#","#.#"],"北行过槛。风灯在身后摇了两下。",[15,27])
			tile(v,2,p.gate_y-26,"我")
			walk_options(v,Vector2i(2,p.gate_y-26),["up"])
			return v
		"p.lock":
			return page(q,"A","铁门落锁","",
				"咣当。门环砸在铁板上，山里的虫声像让人一刀切断了。\n谭祥贵挑起灯笼，往寝廊去了。",
				{"follow":"随大师兄回房","lock":"退一格，摸摸门闩"},{"cast":[TAN],"cue":"……"})
		"p.sew":
			return page(q,"H","头一宿",ME,
				"娘，银子寄出去了……只要熬过这三年，咱们就有活路了。\n床板一头湿透，油灯底下搁着只旧饭碗。",
				{"sew":"把十两存根缝进衣里"},{"goal":"收好存根，安顿行李"})
		"p.bed":
			return page(q,"H","一枚钱","",
				"最后一文压在旧饭碗底下，衣包往怀里一拢。房檐滴水，敲着碗沿，一下，两下……",
				{"sleep":"和衣睡下","check":"再看一次寄银处"},{"goal":"在三师弟铺位睡下"})
		"p.flame":
			return page(q,"D","同一夜 · 药庐","",
				"第三声换作一粒烛花爆响。少年已睡。窗纸一绿，一点魂火逆着风，从烛芯上分了出来。\n干哑的声音「只是个下等伪灵根……太杂了。」",
				{"quiet":"烛影一晃"},{"cast":[SHI],"fx":"魂","remote":true,"cue":"……"})
		"p.dark":
			return page(q,"D","够用了",SHI,
				"撑过这回月圆，够用了。\n黑蚕丝手套往下一罩，指缝里的三点绿光依次灭尽。",
				{"dawn":"次日清晨"},{"fx":"魂","remote":true})
	return {}

func act(s: Dictionary, q: Dictionary, id: String) -> void:
	var p: Dictionary = q.pro
	match q.phase:
		"p.road":
			p["notice"] = id == "read"
			q.phase = "p.notice" if p.notice else "p.desk"
		"p.notice": q.phase="p.desk"
		"p.desk": q.phase="p.address"
		"p.address":
			match id:
				"ferry": p["town"]=true
				"soup": p["hut"]=true
				"mark": q.phase="p.ticket"
				_: s.note="笔杆敲了敲错栏。核对路引，填对的那一栏不必重写。"
		"p.ticket":
			once(q,"P01")
			p["ticket"]=27
			q.phase="p.meet"
		"p.meet": q.phase="p.rude" if id=="ask" else "p.yield"
		"p.rude": q.phase="p.yield"
		"p.yield":
			if id=="wait":
				s.note="漆匣纹丝不动。右手边的凹位还空着。"
			else:
				q.phase="p.passed"
		"p.passed": q.phase="p.slot"
		"p.slot": q.phase="p.armor"
		"p.armor":
			once(q,"P02")
			p["armored"]=true
			q.phase="p.flint"
		"p.flint":
			p["track"]=0
			p["stones"]=0
			p["spent"]=[false,false]
			p["hits"]=[0,0]
			p["trace"]=[false,false]
			q.phase="b.walk"
		"p.lime": q.phase="p.fight"
		"p.fight":
			p["round"]=1
			p["mx"]=20
			p["my"]=15
			p["steps"]=4
			p["blind"]=false
			p["tries"]=0
			q.phase="b.fight"
		"p.pin":
			once(q,"P03b")
			p["stamped"]=true
			q.phase="p.east"
		"p.east": q.phase="p.ladder" if id=="ladder" else "p.stone"
		"p.ladder": q.phase="p.revisit" if id=="return" else "p.stone"
		"p.revisit":
			p["reread"]=true
			q.phase="p.stone"
		"p.stone": q.phase="p.rejected"
		"p.rejected":
			if id=="again":
				p["again"]=true
				s.note="还是一声。记名吏把削签刀取了出来。"
			else:
				q.phase="p.reject"
		"p.reject":
			once(q,"P04")
			s.note="山下要有饭吃，娘三天前就不会饿得连水都挑不动了。"
			q.phase="p.herbalist"
		"p.herbalist": q.phase="p.pulse"
		"p.pulse": q.phase="p.price"
		"p.price":
			p["term"]=id
			q.phase="p.term"
		"p.term":
			p["checks"]=[]
			q.phase="p.contract"
		"p.contract":
			if id=="stamp":
				q.phase="p.sign"
			else:
				p.checks.append(int(id.right(1)))
		"p.sign":
			s.facts["十两已交驿"]=true
			q.phase="p.surety"
		"p.surety":
			if once(q,"P05"):
				pouch(s,"十两汇票存根",1)
				s.facts["谭祥贵画押作保"]=true
			q.phase="p.summit"
		"p.summit":
			if id=="mist":
				p["mist"]=25
				p["tick"]=0
				p["home"]=false
				q.phase="b.fog"
			else:
				q.phase="p.arch"
		"p.arch":
			if id=="back":
				q.phase="p.summit"
			else:
				q.map=2
				q.watch="黄昏"
				q.phase="p.valley"
		"p.valley": q.phase="p.sting"
		"p.sting": q.phase="p.hand"
		"p.hand": q.phase="p.dead"
		"p.dead":
			s.facts["门下死蝎"]=true
			q.phase="p.hurry"
		"p.hurry":
			p["gate_y"]=32
			q.phase="p.cross"
		"p.cross":
			p["gate_y"]-=1
			if p.gate_y==28:
				once(q,"P06")
				q.watch="夜"
				q.phase="p.lock"
		"p.lock":
			if id=="lock":
				s.note="哗啦一响。门链扣在另一边。"
			else:
				q.phase="p.sew"
		"p.sew": q.phase="p.bed"
		"p.bed":
			if id=="check":
				s.note="青羊渡粥棚。挑水换粥的婆婆。足银十两。"
			else:
				q.phase="p.flame"
		"p.flame": q.phase="p.dark"
		"p.dark":
			once(q,"P07")
			start_day(q,1)

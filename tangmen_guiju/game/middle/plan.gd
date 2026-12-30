extends "ledger.gd"
## 行动账与药簿。预览页和行动共用 ledger 的前置、耗材与越线规则。
const GROUPS = {
	"herbs":["shade","sun","stock","scrap","market"],
	"cover":["copy","ash","window","learn"],
	"brothers":["listen","meal"],
	"poison":["melt","swap","yang"],
	"devices":["trap","needle"]
}
const HEADINGS = {"herbs":"备料与外堡","cover":"遮掩与习艺","brothers":"师兄的事","poison":"奇毒三方","devices":"机簧与暗器"}
const DUTY = [
	[MASTER,"往后你替我值炉。活做完了，签交我。夜里还得看火，就留在你手里。见签如见我。"],
	[HERO,"那签要是叫我洗坏了呢？"],
	[MASTER,"你只管做事。用不着想那么多。"],
	[HERO,"交差能消两分疑心，留签则能应付夜查。每天做一回，整天不去，酉时名簿上就会少一横。"]
]

func render() -> Dictionary:
	match m.phase:
		"return":
			var n: int = m.traces.size()
			var detail: Array=[]
			for k in m.traces: detail.append({"scale":"秤杆","vent":"瓮盖","sand":"砂门"}[k])
			var marks := "三处如旧。" if n==0 else "他从%s取下警针，每枚记四分疑心。" % "、".join(detail)
			intro(2,"O","D3 · 鸡鸣还谷","唐明伟从秤杆、瓮盖一路摸到砂门。"+marks+"\n你站在桌前，把抄好的字递过去。","返谷药痕 %d 枚 · 怀疑 +%d 至 %d" % [n,n*4,mini(100,s.VAR_SUSPICION+n*4)],false)
			v.fx="晨"
			v.cast=[MASTER]
			add("return","交上字帖，听师父吩咐")
			return v
		"dawn":
			var explanation := morning()
			intro(2,"H","第 %d 日 · %s" % [m.day,"雨将至" if m.day in RAIN else "晨钟"],explanation,"含今晚还剩 %d 夜　今日可用 %d 个昼格" % [31-m.day,m.ap])
			v.checkpoint = "D%d · 清晨" % m.day
			if m.had_fine:
				v.at = "D"
				v.remote = false
				add("today","在门前罚抄，领回午格","昨日已提前花掉早格。还得另做炉差。")
			else:
				add("today","听值炉规矩" if m.day==3 else "翻开今天的行动账")
			add("book","查看药簿","配方、备料、行动流水、试探与证词")
		"duty_talk": dialogue(2,"O","看火要有凭据",DUTY,[MASTER],"晨","安排今天的事")
		"day","night": main_menu()
		"group": options_view()
		"day_preview": daytime_preview()
		"night_preview": nighttime_preview()
		"overview": overview()
		"book","record","notes","evidence","recipe","forecast":
			book_view()
	footer()
	if m.phase=="dawn": v.fx="晨"
	if m.phase in ["day","night"]: v.spawn=m.who
	return v

func morning() -> String:
	var d := int(m.day)
	var msg := ""
	if d==3:
		msg = "师父把一枚木签压在歪歪扭扭的“领”字上。"+("顾指了指井钩上的白绳。每七日能替你盯人一次。" if s.FLAG_ROUTE_ALLY else "顾的旧弩匣还在。今日可查弩匣，去后山听链。")
	elif d==13 and not s.rescued and not s.FLAG_ROUTE_ALLY:
		msg = "井底铁笼向西滑去，毒窖入口封了。月圆血室西侧有最后一次松绑的机会。"
	elif d==15: msg = "灰道先挂空囊。明晚换成满囊，便可做掉包最后一步。"
	elif d==16: msg = "灰道挂上满囊。今晚可完成掉包。"
	elif d==17: msg = "血室三声空弩。连弩露出了校针与改轨用的两个销孔。"
	elif d==23: msg = "窑下滑出一只缺角碗。"+("碗底空了。他吃过了。" if m.meal else "最后一回，今天还能给大师兄送饭。")
	elif d==24: msg = "后山响起铁链摩擦声，运人的升板空了。师父已把大师兄送入血室。"
	elif d==27: msg = "檐下落起最后一场能遮气息的雨。今晚遮息 +2。余下三夜不再有这机会。"
	elif d==30: msg = "亥初尚能动一次手。受查后亥正赴约，临时罚抄已经来不及。雨会在封账后才来。"
	elif d in RAIN: msg = "屋瓦返潮，今夜檐雨能遮两分灵息。"
	elif (d-3)%7==0: msg = "诊簿换卷，今周可代抄一次。"+("白绳也已换新。" if s.FLAG_ROUTE_ALLY else "")
	else:
		var lines := ["灶膛里埋着火星。今天要替师父添哪一把柴？","井绳还湿着，炉门上又多了一个新刻痕。","两副碗筷，一张空凳。汤别盛多了。","门边一串木屐印，深浅和昨天不一样。","师父又要看那张字帖。把漏掉的那一笔藏好。"]
		msg=lines[(d-3)%lines.size()]
	if not s.FLAG_ROUTE_ALLY and not s.rescued and d<=12:
		msg += "\n"+("今晚转押！" if d==12 else "")+deadline()
	if d in RAIN and not "雨" in msg: msg+="\n今夜檐雨，遮息 +2。"
	if m.had_fine: msg += "\n认错罚抄占去早格，午后才自由。"
	return msg

func deadline() -> String:
	if s.FLAG_ROUTE_ALLY: return "顾在盯人。"
	if s.rescued: return "顾在柴棚养伤，腕上还缠着蜕衣。"
	if m.day>12: return "顾被转押至血室西笼。"
	var left: int = 13-m.day
	var todo: int = 3-m.prog.rescue
	if todo>left: return "剩下 %d 夜，救出还需 %d 夜。留心月圆西笼。" % [left,todo]
	if not m.heard: return "去顾铺取弩匣拓形，最晚 D10 听链，D12 夜后转押。"
	return "D12 夜后转押。剩 %d 夜，还差 %d 步。%s" % [left,todo," 今晚不能再等。" if left==todo else ""]

func main_menu() -> void:
	if m.ap>0:
		var line := "已做炉差。第二件事可以用来取料、遮掩，或照应师兄。" if signed_in() else "交差降疑，留签备查。两项都不做，酉时怀疑 +4。"
		var ops := "今日尚未动笔" if m.slot.is_empty() else "早　"+str(m.slot[0])
		if exam_band(m.peak): ops+="　待查 · "+exam_type(exam_band(m.peak))
		intro(2,m.who,"D%d · %s" % [m.day, "辰时" if m.ap==2 else "午后"],line+"\n"+deadline(),ops+"　还剩 %d 夜" % (31-m.day))
		if not signed_in():
			add("duty","交差  −2",day_tip("duty"))
			add("sign","留签  ±0",day_tip("sign"))
		add("herbs","备料与外堡","采叶、翻筛、取余、拆废匣、整昼换货")
		add("cover","遮掩与习艺","抄案 −6、取灰、糊窗、整昼学拆机")
		if (not m.meal and m.day<=23) or (not s.FLAG_ROUTE_ALLY and not m.heard and m.day<=10):
			add("brothers","师兄的事","听链寻人、送饭入窑")
		add("idle","空过一格",day_tip("idle"))
	else:
		var gu := ""
		if s.FLAG_ROUTE_ALLY: gu = "白绳"+("已用" if m.watched else "可用，基础怀疑至多减 4")+"。"
		if m.day in RAIN: gu+="雨声遮息 +2。"
		var summary := "、".join(m.slot)+"。"+gu
		var band := exam_band(m.peak)
		var hint := "今夜已候查 · "+exam_type(band) if band else "今日暂未候查"
		intro(2,m.who,"D%d · 夜里只办一件事" % m.day,summary+"\n"+deadline(),hint+"　余 %d 夜" % (31-m.day))
		if not s.FLAG_ROUTE_ALLY and m.day<=12 and not s.rescued: night_option("rescue")
		add("poison","奇毒三方","化筋散、掉包毒囊、纯阳烈火散")
		add("devices","机簧与暗器","暗改机括、淬毒子母针")
		night_option("train")
		night_option("sleep")
	if m.day>=27: add("overview","余夜与战备","逐件估算最早完工日。")
	add("book","查药簿","行动账、配方、取料与应查提示。查账不消耗行动。")

func night_option(k: String) -> void:
	var deny := night_block(k)
	var tip: String = NIGHT[k][5] if deny=="" else deny
	var label := night_label(k)
	if deny!="" and deny!="已完成": label += " · "+("缺料" if deny.begins_with("缺") else deny)
	add(k,label,tip,"",not deny.is_empty())

func options_view() -> void:
	var info: String = pocket()
	if m.group=="brothers": info = deadline()
	if m.group=="cover": info = "脉案"+("已抄" if m.copied else "可抄")+"。"+("已会拆机。" if m.learned else "自学须占整昼。")+"炉灰 %d 份。" % amount("沉灯灰")
	intro(2,m.who,HEADINGS[m.group],info,"确认前可返回，不消耗行动")
	for k in GROUPS[m.group]:
		if m.ap>0:
			if k=="listen" and (s.FLAG_ROUTE_ALLY or m.heard): continue
			if k=="learn" and m.learned: continue
			var label: String = DAY[k][0] + "  "+signed_value(DAY[k][1])
			if daytime_cost(k)==2: label+=" · 整昼"
			if busy(k)!="": label+=" · "+busy(k)
			add(k,label,day_tip(k),"",busy(k)!="")
		else: night_option(k)
	add("back","返回行动账")

func daytime_preview() -> void:
	var k := str(m.which)
	var row: Array = DAY[k]
	var projected := day_projection(k)
	var msg := str(row[4])+"\n"+day_tip(k) if not row[2].is_empty() else day_tip(k)
	if k=="market" and s.facts.get("黑市引路",false) and not s.facts.has("裂甲回信"):
		msg+="\n"+("带上半枚铜筹。取完货还能去西街换一件东西。" if amount("半枚铜筹")>0 else "取完货可以绕道鼓楼，看看唐铮钉在那儿的裂甲。")
	if not signed_in() and k not in ["duty","sign"] and m.ap==1: msg += "\n本日无炉差。"
	if k=="sign" and valid_sign(): msg += "\n旧签被覆盖，不能攒两张。"
	intro(2,row[3],row[0]+" · 占 %d 昼格" % daytime_cost(k),msg,"本步 "+signed_value(row[1])+("，酉时 +4" if will_miss(k) else "")+"　提交才结账")
	if projected>=100: add("back","再想一想")
	add("accept","照此去做" if projected<100 else "仍要冒险 · 提前夺舍")
	if projected<100: add("back","返回行动账")

func nighttime_preview() -> void:
	var k := str(m.job)
	var p := int(m.prog.get(k,0))
	var line: String = NIGHT[k][5]
	if k!="sleep":
		var req := charge_for(k)
		line = ("已锁料" if p>0 and k not in ["rescue","train"] else "无额外耗材") if req.is_empty() else "本步扣 "+format_items(req)
		if k!="train": line += "。"+NIGHT[k][5]
		var late := 12 if k=="rescue" else 30
		line += "\n最快 D%d 完成%s" % [earliest(k),"，将赶不上期限" if earliest(k)>late else ""]
	if k=="train":
		line += "　全对遮息 %d/%d　%s　%s" % [shelter(3,m.use_ash,m.use_sign),need_breath(),"用灰" if m.use_ash else "不用灰","烧签" if m.use_sign else "不烧签"]
		line += "\n露息另 +6，工序不进。"+preview_risk(selected_cost()+6,m.use_sign)
	elif k=="rescue" and p==1 and not m.bell:
		line += "\n触铃另 +3。"+preview_risk(selected_cost()+3)
	elif k not in ["rescue","sleep"]:
		line += "\n误验另 +2。"+preview_risk(selected_cost()+2)
	if m.use_gu: line+="　顾盯梢 −%d。" % mini(4,night_cost(k))
	var risk := preview_risk(selected_cost(),m.use_sign)
	intro(2,m.who,night_label(k),line,risk)
	if can_watch(k):
		add("gu","解下白绳 · 不盯梢" if m.use_gu else "系白绳 · 请顾盯梢","确认开工后用掉本周一次。只减基础值。")
	if k=="train" and amount("沉灯灰")>0: add("ash","撤下炉灰" if m.use_ash else "添沉灯灰 +2","提交行功才会扣灰。")
	if k=="train" and valid_sign(): add("burn","不烧药签" if m.use_sign else "烧签掩护 +2","提交行功后本签不能再用来应查。")
	var lethal: bool = s.VAR_SUSPICION+selected_cost()>=100
	if lethal: add("back","再想一想")
	add("accept","仍要冒险 · 提前夺舍" if lethal else ("熄灯" if k=="sleep" else "确认今夜的工序"),"动手后可撤回，消耗夜格，怀疑 +2，退还锁入的本步材料。" if k!="sleep" else "当日峰值仍会被师父察觉。")
	if not lethal: add("back","返回行动账")

func book_view() -> void:
	match m.phase:
		"book":
			intro(2,m.who,"药簿 · 随身夹页",pocket()+"\n"+deadline(),"D%d　共余 %d 夜　真功 %d 层" % [m.day,31-m.day,level()])
			add("overview","余夜与战备","把未到货、缺料、每日取料次数都算入最早完工日。")
			add("recipe","工序与缺料","所有配方、已制进度与材料缺口")
			add("forecast","日历与每日流水","可查看每夜峰值、师父试探、余日雨声")
			add("notes","应付试探与冲关")
			add("evidence","回看手记与证物")
			add("close","合上药簿")
		"forecast","record":
			var idx: int = m.book_pos
			var line: String
			if idx<m.history.size():
				var rec: Dictionary = m.history[idx]
				line = "D%d · %s　夜 %s\n%s" % [rec.day,"、".join(rec.jobs),rec.night," · ".join(rec.log)]
			elif idx+3==m.day:
				line = "今天　"+("、".join(m.slot) if not m.slot.is_empty() else "尚未开工")+"　"+sign_text()+"\n"+" · ".join(m.journal)
			else:
				line = "D%d  " % (idx+3)+str({6:"檐雨",9:"转押预告",10:"最后听链",12:"营救截止",13:"檐雨",16:"可换囊",17:"可校弩",20:"檐雨",23:"最后送饭",27:"最后一场檐雨",30:"亥正赴约"}.get(idx+3,"可安排一夜"))
			intro(2,m.who,"二十八夜 · 账页",line,"点任一日查阅；不改变日期")
			board([".......",".......",".......","......."],"青色已过，金色今天，紫色有雨。分周换卷，D30 有最后一夜。")
			for j in 28:
				var d := j+3
				var id := "date"+str(d)
				add(id,"D"+str(d),"查看当天的账页","",false,true)
				cell(j%7+1,int(j/7.0)+1,("›" if j==idx else "")+str(d),GOLD if d==m.day else (MINT if d<m.day else (VIOLET if d in RAIN else SLATE)),id)
			add("prev","前一日")
			add("forward","后一日")
			add("book","返回药簿")
		"recipe":
			var k: String = TASKS[m.page]
			var count: int = NIGHT[k][1].size()
			var step: int = m.prog[k]
			var info: String = NIGHT[k][5]
			if k=="train": info+="\n沉灯灰来自煨炉。当前真功 %d 层。" % level()
			elif k=="rescue": info+="\n第二夜用银丝 1，第三夜用蜕衣 1。"+deadline()
			else:
				info+="\n用料　"+format_items(NIGHT[k][2],true)
				if step==0 and need(k)!="": info+="\n还缺　"+need(k)
				elif step>0 and step<count: info+="\n材料已锁入工序。"
			var title: String = "%s · %d/%d 夜" % [NIGHT[k][0],step,count]
			intro(2,m.who,title,info,("完成 · "+NIGHT[k][4]) if step==count else (night_block(k) if night_block(k)!="" else "下一步　"+night_label(k)))
			board([".".repeat(count)],"各格记基础怀疑。青色已提交，金色本步。未交完的工序不能上阵。")
			for i in count: cell(i+1,1,"+"+str(NIGHT[k][1][i]),MINT if i<step else (GOLD if i==step else SLATE))
			add("prev","前一方")
			add("forward","后一方")
			add("overview","余夜与战备")
			add("book","返回药簿")
		"notes","evidence":
			var pages := [
				"每日一枚值炉签。交差 −2，或留签到后天夜审结束。毫无交代则酉时 +4。每周能代抄脉案一次，怀疑 −6。安睡 −5。",
				"峰值超过 50 查房，超过 80 轮换号脉和加料汤。升档立查，留在高处隔三天再查，整日不超 50 才清除记忆。到 100 当场死局。",
				"交签仍得演戏。查房先扣碗，号脉第三拍故意喘，喝汤先让他看炉灰。无签可认错，明早罚抄。D30 不可赊。失手 +8。",
				"真功进度看成功夜数。泥墙遮息 1，三拍每对一拍 +1，糊窗、雨声、用灰、烧签各 +2。烧了签就不能用它应查。",
				"当夜开功前怀疑 51 起多要 1 遮息，81 起多要 2。逢 D6、13、20、27 有雨。四层前火符也能借敌灵力激发。"
			] if m.phase=="notes" else [
				"看窑铁牌还在腰间。断铆挂住黑血碎布，三道补线和顾的弩套一样。灶间饭号是两轻一重，第三声最沉。",
				"青羊渡，十两。存根只记着钱已交驿，谁也没带回娘的手印。师父临摹了我的领字，右边仍故意少一笔。",
				"墨字　谭祥贵，无灵根，筋骨能受药。顾嘉诚，无灵根，手巧。三徒，下等伪灵根，可作炉鼎。",
				"朱字　下个望夜亥正，血室引魂。你夺他身，我借你养伤。记住，师父和那缕残魂各有打算。",
				"机括图　从丹房灰道过屏，沿中轴下至账案。东面烟管，中间总轨。西窗能落到吊桥。门口别走正中那条镖线。"
			]
			intro(2,m.who,("应查与冲关" if m.phase=="notes" else "证物夹页")+" · %d/5" % (m.page+1),pages[m.page],"查药簿不扣时辰")
			add("prev","前一页")
			add("forward","后一页")
			add("book","返回药簿")

func play(key: String) -> void:
	match m.phase:
		"return": start_calendar()
		"dawn":
			if key=="today":
				if m.had_fine: m.who="D"
				go("duty_talk" if m.day==3 else "day")
			else:
				m.return_page = m.phase
				go("book")
		"duty_talk": advance_dialog(DUTY,"day")
		"day","night","group":
			if key=="book":
				m.return_page=m.phase
				go("book")
			elif key=="overview":
				m.return_page=m.phase
				m.page=0
				go("overview")
			elif key=="back": go("day" if m.ap>0 else "night")
			elif GROUPS.has(key):
				m.group = key
				go("group")
			elif DAY.has(key):
				if busy(key)!="":return
				m.which = key
				go("day_preview")
			else: prepare_night(key)
		"day_preview":
			if key=="back": go("day")
			elif m.which=="idle": day_done("idle")
			else:
				m.input = ""
				m.beat = ""
				m.lesson = 0
				shift("errands","target")
		"night_preview":
			if key=="back": go("night")
			elif key=="gu": m.use_gu = not m.use_gu
			elif key=="ash": m.use_ash = not m.use_ash
			elif key=="burn": m.use_sign = not m.use_sign
			else: begin_job()
		"book":
			if key=="close": go(m.return_page)
			else:
				m.page=0
				m.book_pos=m.day-3
				go(key)
		"forecast","record":
			if key=="book": go(key)
			elif key.begins_with("date"): m.book_pos=int(key.substr(4))-3
			else: m.book_pos=posmod(int(m.book_pos)+(1 if key=="forward" else -1),28)
		"overview":
			if key=="close": go(m.return_page)
			elif key=="book": go("book")
			elif key=="recipe": go("recipe")
			elif key.begins_with("project"): m.page=int(key.substr(7))
			else: m.page=posmod(int(m.page)+(1 if key=="forward" else -1),6 if s.FLAG_ROUTE_ALLY else 7)
		"recipe","notes","evidence":
			if key in ["book","overview"]: go(key)
			else: m.page = posmod(int(m.page)+(1 if key=="forward" else -1),(6 if s.FLAG_ROUTE_ALLY else 7) if m.phase=="recipe" else 5)

func overview() -> void:
	var names:=["化筋","掉包","纯阳","机括","母针","长春","营救"]
	var rows: Array=[]
	var n:=6 if s.FLAG_ROUTE_ALLY else 7
	var key:String=TASKS[m.page]
	var row:Array=NIGHT[key]
	var eta:=projected_date(key)
	var deadline_day:=12 if key=="rescue" else 30
	var detail:String="还差　"
	var pending:=remaining_sources(key)
	var list: Array=[]
	for job in pending:
		list.append(DAY[job][0]+"×"+str(pending[job]))
	detail+="、".join(list) if not list.is_empty() else "无取料或习艺缺口"
	var time_hint:="已完成 · "+str(row[4]) if eta==0 else ("单做最快 D%d，期限 D%d" % [eta,deadline_day])
	if eta>deadline_day: time_hint+="，来不及"
	if key=="rescue" and not s.rescued and m.day>12: time_hint="顾在血室西笼，毒窖已经封闭"
	if eta==0:detail=row[5] if key!="rescue" else "二师兄留在柴棚养伤，月圆会带一发左手弩。"
	var caution:="按单项估算，含备料，默认不罚抄、冲关成功。"
	intro(2,m.who,"余夜与战备 · "+str(row[0]),time_hint+"\n"+detail+"\n"+caution,"剩余 %d 夜　有残符一张　真功 %d 层" % [31-m.day,level()])
	for i in n:
		var count:int=NIGHT[TASKS[i]][1].size()
		rows.append(".".repeat(count+1)+" ".repeat(10-count)+".")
	board(rows,"点行查看备料。青为已做，金为下一步，红为赶不上。右栏标最早完工日。")
	for i in n:
		var k:String=TASKS[i]
		var finish:=projected_date(k)
		var late:=finish>(12 if k=="rescue" else 30)
		var id:="project"+str(i)
		add(id,"查"+NIGHT[k][0],"仅查进度，不花行动。","",false,true)
		cell(1,i+1,names[i],GOLD if i==m.page else WHITE,id)
		for j in NIGHT[k][1].size():
			var tint:=MINT if j<m.prog[k] else (GOLD if j==m.prog[k] and not late else SLATE)
			cell(j+2,i+1,"成" if j<m.prog[k] else str(j+1),tint,id)
		cell(12,i+1,"齐" if finish==0 else ("迟" if late else "D"+str(finish)),MINT if finish==0 else (RED if late else WHITE),id)
	add("prev","上一项")
	add("forward","下一项")
	add("recipe","细看这一方")
	add("book","回药簿")
	add("close","合上药簿")

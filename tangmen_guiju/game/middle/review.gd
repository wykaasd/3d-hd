extends "ledger.gd"
## 每日最多一次夜审。依据本日峰值选档，错误引出的更高档留到次日。
const INTERROGATE = {
	"查房":["灯先照向书匣，再照炉口。唐明伟踢开房门。\n“三更了，还学字？”","先把卷藏起来，留一盏灯，签挂炉钩。"],
	"号脉":["唐明伟左手扣住你的手腕。水轮低低响了四拍。\n“近来气倒比我还长。”","让他以为你扛过炉盖，第三拍故意喘息。"],
	"加料药汤":["两碗药汤，一碗泛着幽绿的光。唐明伟把有光的碗推到你面前。\n“喝，趁热。”","借炉灰让他转身，碰翻缺口碗后再换。"]
}
const LINES = {
	"查房":[["碗沿","师父已到门前，桌上还摊着一卷书。",["用缺口碗扣住残卷","先吹灯，摸黑收书"]],["炉火","书卷藏好了，炭火还亮着。",["说今天没领过炉签","把签挂在炉钩"]],["装蠢","师父一脚踢开了炉灰。",["我把续炉的续，当成添两遍炭了。","我在照经书运气。"]]],
	"号脉":[["药罐","黑手套停在药罐边。",["把签压在罐下，说刚扛完炉盖","说我近来内息大进"]]],
	"加料药汤":[["炉灰","两只碗都在手边。",["趁师父没动先换碗","举签说，徒儿先把灰掸了。"]],["向南一步","他转向炉口。",["碰翻缺口碗","端起有环的汤"]],["泼汤","水淌向左格。",["向右拨开筷子","顺水交换两碗"]],["趁热","两只碗已经换了位置。",["喝无光的那碗","把药推给师父"]]]
}
const CODES = {"查房":"121","号脉":"1","加料药汤":"2121"}
const PULSE = ["沉","沉","喘","停"]
const WIN = {"查房":"“明早你扫灰。”门扉合上，卷角还压在碗底。","号脉":"“两步就喘，和老大差得远。”黑手套松开了。","加料药汤":"“手这么笨，倒也长命。”他接回空碗，炉口一暗。"}

func render() -> Dictionary:
	match m.phase:
		"audit":
			var event: String = m.audit
			intro(2,"H","夜审 · "+event,INTERROGATE[event][0],INTERROGATE[event][1])
			v.spawn = m.back_to
			talk(MASTER,"！","毒" if event=="加料药汤" else "夜")
			if valid_sign(): add("offer","拿出药签，演给他看","交签后要依次做对。露馅 +8，不退签。")
			if m.day<30: add("fine","认烧坏了字帖，明早罚抄","保留未到期的签，次日早格作废。")
			var doomed: bool = s.VAR_SUSPICION>=92
			add("risk","硬扛  +8"+(" · 会死" if doomed else ""),"可以先看看这笔代价。")
		"risk":
			intro(2,"H","要硬扛过去？","怀疑 %d，露馅后 %d。%s" % [s.VAR_SUSPICION,mini(100,s.VAR_SUSPICION+8),"等不到月圆，师父就会动手。" if s.VAR_SUSPICION>=92 else "不交签，也不罚抄。"],"还没开口，可以改主意")
			talk(MASTER,"……","夜")
			add("change","换个说法")
			add("refuse","不答，承受 +8")
		"act":
			var seq: Array = LINES[m.audit][m.index]
			intro(2,"H",m.audit+" · "+seq[0],seq[1],INTERROGATE[m.audit][1])
			talk(HERO,"","夜",[MASTER])
			if m.audit=="加料药汤":
				board(["...","...","..."],"有环的碗发绿。师父去看炉灰时，才有机会换碗。")
				mark("B3","我",GOLD)
				mark("B1" if m.index==0 else "C1","唐",RED)
				mark("A2","绿环" if m.index>=3 else "汤",MINT if m.index>=3 else WHITE)
				mark("B2","汤" if m.index>=3 else "绿环",WHITE if m.index>=3 else MINT)
			var risk := "错误将至 "+str(mini(100,int(s.VAR_SUSPICION)+8))
			add("line1",seq[2][0],risk)
			add("line2",seq[2][1],risk)
		"pulse":
			intro(2,"H","号脉 · 装出乱息","两拍沉，第三拍抢一口气，末拍停。已选　"+("·" if m.input=="" else m.input),"按完四拍再提交，提交前可重新来过")
			talk(HERO,"","夜",[MASTER])
			board(["...."],"沉　沉　喘　停。只认次序，不计反应时间。")
			for i in 4:
				cell(i+1,1,m.input[i] if i<m.input.length() else str(i+1),GOLD if i<m.input.length() else SLATE)
			if m.input.length()<4:
				add("slow","沉")
				add("gasp","喘")
				add("stop","停")
			else: add("submit","照这四拍收气")
			if m.input.length()>0: add("clear","重新排拍子")
		"answer":
			intro(2,"H","夜审 · "+m.audit,m.reply,"师父走远后再动")
			talk(m.answerer,"……","夜",[MASTER])
			add("finish","收好桌上的东西")
		"settled":
			var record: Dictionary = m.history.back()
			var line := "白天　"+"、".join(m.slot)+"\n夜里　"+str(m.night_name)
			line += "\n"+("试探　"+str(m.audit)+"　" if m.audit!="" else "")+"怀疑 %d　峰值 %d　%s" % [s.VAR_SUSPICION,m.peak,sign_text()]
			if m.day==9 and not s.FLAG_ROUTE_ALLY and not s.rescued:
				line+="\n斗链多响三声。还剩三夜！"+("明天先查顾的弩匣。" if not m.heard else "")
			if m.day==12 and not s.FLAG_ROUTE_ALLY and not s.rescued: line+="\n铁笼已经转押，西笼还有一次救人的机会。"
			intro(2,"H","D%d · 收账" % record.day,line,"最后一夜已结，亥正赴约" if m.day==30 else "明日清晨另存一份日始档")
			v.spawn = m.back_to
			add("advance","应一声师父" if m.day==30 else "等到明早")
			add("log","核对本日流水")
		"log":
			intro(2,"H","D%d · 每一笔" % m.day,"　".join(m.journal),"没有任何一笔可以从 100 减回")
			add("back","回收账页")
		"rain":
			var line: String = "雨落下来。脚下响了两声短闩、一声长闩。你把十两汇票存根叠进腰带。"
			if s.FLAG_ROUTE_ALLY: line+="\n顾嘉诚解下井绳：“我从排烟窗走，第三声没人应，你就自己躲开。”"
			elif s.rescued: line+="\n柴棚只剩一副右护腕，左手弩不见了。你记得这把弩，只能打一发。"
			else: line+="\n西墙两声铁响。第三声迟迟不来。这回，你听见了。"
			intro(2,"D","月圆 · 亥正",line,"到月门应约，值夜巡灯已经撤走",false)
			v.fx = "雨"
			if s.FLAG_ROUTE_ALLY: v.cast = [GU]
			add("door","从月门进内室")
		"meet":
			intro(5,"N","血室石门","北面石门只开了一道缝。里面有人在学你的字。手里的铁牌冷得像冰。","沿中轴过暗阶赴约，已无筹备时间",false)
			v.fx="雨"
			v.checkpoint="D30 · 赴约门槛"
			add("report","回看布置","不花时间，不返还工序。")
			add("enter","应声下阶","锁定战备、营救记录与公共值，进入月圆血室。")
		"report":
			var text := readiness()
			intro(5,"N","可带进门的东西",text,"顾的去向 · "+gu_position())
			v.fx="雨"
			add("back","合上账簿")
	footer()
	if m.phase in ["rain","meet","report"]: v.status="D30 亥正 · "+gu_position()
	return v

func gu_position() -> String:
	return "约定西窗接应" if s.FLAG_ROUTE_ALLY else ("柴棚养伤 · 左手弩一次" if s.rescued else "西笼被缚 · 三轮内救人")

func readiness() -> String:
	var carried := ["残缺火球符 1"]
	var installed := []
	var unfinished := []
	var absent := []
	for k in ["melt","swap","yang","trap","needle"]:
		var row: Array = NIGHT[k]
		if s[row[3]]:
			if k in ["swap","trap"]: installed.append(row[4]+"·"+row[0])
			else: carried.append(row[0]+" 1")
		elif m.prog[k]>0: unfinished.append(row[0]+" "+str(m.prog[k])+"/"+str(row[1].size()))
		else: absent.append(row[0])
	if m.prog.train>0 and m.prog.train<10: unfinished.append("长春功 "+str(m.prog.train)+"/10")
	elif m.prog.train==0: absent.append("长春功")
	return "随身　"+"、".join(carried)+"\n部署　"+("、".join(installed) if installed else "无")+"\n自身　长春功 %d 层　饭号两轻一重" % level()+"\n在制　"+("、".join(unfinished) if unfinished else "无")+"\n未做　"+("、".join(absent) if absent else "无")

func judged(ok:bool) -> void:
	if not ok and not suspicion(m.audit+"露馅",8): return
	if ok: m.journal.append(m.audit+"交签 ±0")
	m.reply=WIN[m.audit] if ok else "黑手套在你肩头按了三下。“好，你好得很。”怀疑 +8。"
	m.answerer=MASTER
	go("answer")

func play(key: String) -> void:
	match m.phase:
		"audit":
			if key=="offer":
				m.until=0
				m.index=0
				go("act")
			elif key=="fine":
				m.fine=true
				m.journal.append("罚抄 · 明早少一格")
				m.reply="“师父，我烧了两张写坏的……纸钱您从我月钱里扣。”\n“明早在我门口写。我看着你写。”"
				m.answerer=""
				go("answer")
			else: go("risk")
		"risk":
			if key=="change": go("audit")
			else: judged(false)
		"act":
			if key.right(1)!=CODES[m.audit][m.index]:
				judged(false)
				return
			m.index+=1
			if m.index==LINES[m.audit].size():
				if m.audit=="号脉":
					m.input=""
					go("pulse")
				else: judged(true)
		"pulse":
			if key=="submit": judged(m.input=="".join(PULSE))
			elif key=="clear": m.input=""
			else: m.input+=str({"slow":"沉","gasp":"喘","stop":"停"}[key])
		"answer": settle()
		"settled":
			if key=="log": go("log")
			elif m.day<30: begin_day(m.day+1)
			else: go("rain")
		"log": go("settled")
		"rain": go("meet")
		"meet":
			if key=="report": go("report")
			else:
				s.facts["赴约"]={"S":s.VAR_SUSPICION,"T":s.VAR_TRUST_GU,"K":s.VAR_KARMA_TAN,"联手":s.FLAG_ROUTE_ALLY,"真功层数":level(),"工序":m.prog.duplicate(),"顾":gu_position()}
				s.facts["中篇日账"]=m.history.duplicate(true)
				s.facts["饭号"]="轻轻重"
				s.next=true
		"report": go("meet")

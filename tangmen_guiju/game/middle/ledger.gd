extends "common.gd"
## D3—30 的账本。所有项目共用一套归档、越线、夜审及原子结算。
const DAY = {
	"duty":["交差",-2,{},"K","转好炉口，把今天的签交还给师父。"],
	"sign":["留签",0,{},"K","报夜里续炉。今日至后天夜审均有效，覆盖旧签。"],
	"copy":["代抄脉案",-6,{},"D","每七日一次。照旧写歪那个领字，换卷后才有下一次。"],
	"shade":["阴畦收叶",0,{"蚀月藤":2,"霜绒":1},"E","循明、暗、明三道叶脉摘叶。"],
	"sun":["阳畦翻筛",1,{"赤灯蕊":2,"煦砂":1},"F","把两只花筛送进光格。"],
	"stock":["药库取余",2,{"蜕衣":1,"素囊":1,"封脂":1},"K","从退库药盒取三样余料。"],
	"scrap":["拆废匣",1,{"簧片":2,"银丝":1},"L","按住轴心卸旧锁，拆废料不要求会拆毒机。"],
	"market":["外堡换货",0,{"针坯":1,"照魄砂":1},"B","凭跑腿牌交空匣。整昼出谷，酉时另记漏卯 +4。"],
	"ash":["煨炉取灰",0,{"沉灯灰":2},"N","拉开第二格灰屉。每份灰遮息 +2。"],
	"window":["湿纸糊窗",0,{},"H","当夜遮息 +2，明早干裂。"],
	"learn":["照图自学",0,{},"L","整昼在柴棚试拆弩机，永久学会拆机。酉时另记漏卯 +4。"],
	"listen":["听链",1,{},"G","拓顾的弩匣，去后山试斗链。听到回应才能下窖救人。"],
	"meal":["补那一碗",1,{},"I","从方凳取碗，乘运渣斗把饭递到窑缝。封窑前仅一次。"],
	"idle":["空过",0,{},"O","井沿坐一刻。无产出，消耗一个昼间行动。"]
}
const NIGHT = {
	"melt":["化筋散",[4,4,4,5],{"蚀月藤":3,"霜绒":1,"蜕衣":1},"ITEM_POISON_MELT","腰包","对付铁骨毒傀，封尸毒，卸一颗锁牙。"],
	"swap":["掉包毒囊",[3,5,8],{"霜绒":1,"素囊":1,"封脂":1},"ITEM_POISON_SWAP","铜喉","D16 起换下真囊。血室的七绝烟反噬师父。"],
	"yang":["纯阳烈火散",[4,4,5,6],{"赤灯蕊":3,"煦砂":2,"照魄砂":1},"ITEM_POISON_YANG","胸前","照出假影，残魂露出破绽时可灭魂。"],
	"trap":["暗改机括",[4,5,7,7,9],{"簧片":3,"银丝":2,"封脂":1},"ITEM_MECH_TRAP","总轨","D17 起落轨。反拉傀儡脚箍，连动一次。"],
	"needle":["淬毒子母针",[3,5,6,7],{"针坯":1,"簧片":1,"银丝":1,"蚀月藤":1},"ITEM_MECH_NEEDLE","袖匣","D17 起校针。对准回气时的唐明伟，一匣一击。"],
	"train":["长春功",[3,4,3,5,3,3,6,4,4,10],{},"STATE_CHANGCHUN_LV4","自身","第 2、4、7、10 次成功各进一层。四层可镇双锚。"],
	"rescue":["毒窖救人",[4,6,8],{},"","柴棚","三夜分开提交。D12 夜之前背出，顾可养伤助战。"],
	"sleep":["熄灯安睡",[-5],{},"","铺位","归屋休息。今日已越线仍要受查。"]
}
const TASKS = ["melt","swap","yang","trap","needle","train","rescue"]
const STAGES = {
	"melt":["拼藤","平秤","套箍","试内扣"],
	"swap":["量囊","压印","换囊"],
	"yang":["排蕊","托镜","照魄","收影"],
	"trap":["排簧","绕线","拓轮","留位","扣簧"],
	"needle":["合匣","验纸","调簧","校针"],
	"train":["描气路","第一关","逆描","第二关","接左环","接右环","第三关","拒支路","连断笔","第四关"],
	"rescue":["压门","拔水","背人"],"sleep":["歇息"]
}
const SOURCE = {"蚀月藤":"阴畦","霜绒":"阴畦","赤灯蕊":"阳畦","煦砂":"阳畦","照魄砂":"外堡","针坯":"外堡","簧片":"废匣","银丝":"废匣","蜕衣":"药库","封脂":"药库","素囊":"药库","沉灯灰":"煨炉"}
const RAIN = [6,13,20,27]
const RISKS = ["照常","查房","重查"]

func start_calendar() -> void:
	m.prog = {}
	for k in TASKS: m.prog[k]=0
	m.history = []
	m.did = {}
	m.until = 0
	m.last_stage = 0
	m.last_check = -99
	m.heavy = 0
	m.fine = false
	m.heard = false
	m.meal = false
	m.bell = false
	m.copied = false
	m.watched = false
	m.back_to = "H"
	begin_day(3)
	for room in m.traces:
		if not suspicion("药痕·"+str({"scale":"秤","vent":"风","sand":"砂"}[room]),4): return

func begin_day(d: int) -> void:
	m.day = d
	m.peak = int(s.VAR_SUSPICION)
	m.ap = 2
	m.used = []
	m.journal = []
	m.slot = []
	m.night_name = ""
	m.audit = ""
	m.book_pos = maxi(0,d-4)
	m.had_fine = m.fine
	m.who = "H"
	if m.fine:
		m.ap = 1
		m.slot = ["罚抄"]
		m.journal.append("门前罚抄，占早格")
		m.fine = false
	if (d-3)%7==0:
		m.copied = false
		m.watched = false
	shift("plan","dawn")

func pocket() -> String:
	var parts: Array = []
	for k in SOURCE:
		if s.bag.get(k,0)>0: parts.append(k+"×"+str(s.bag[k]))
	return "、".join(parts) if parts.size() else "无余料"

func amount(k: String) -> int:
	return int(s.bag.get(k,0))

func format_items(payload: Dictionary, detail: bool = false) -> String:
	var out := []
	for k in payload:
		if detail: out.append("%s %d/%d" % [k,amount(k),payload[k]])
		else: out.append("%s×%d" % [k,payload[k]])
	return "　".join(out)

func daytime_cost(k: String) -> int:
	return 2 if k in ["market","learn"] else 1

func busy(k: String) -> String:
	if daytime_cost(k)>int(m.ap): return "须有完整的两个昼格"
	if k!="idle" and m.used.has(k): return "今日已经做过"
	if k in ["duty","sign"] and signed_in(): return "今天的炉差已经结过"
	if k=="copy" and m.copied: return ("本周已抄，D%d 换卷" % (int(m.day)+7-(int(m.day)-3)%7)) if m.day<24 else "最后一卷已抄完"
	if k=="learn" and m.learned: return "已学会拆机"
	if k=="listen":
		if s.FLAG_ROUTE_ALLY: return "顾正在望风"
		if m.heard: return "已经听到活口"
		if m.day>10: return "转押前不足三夜"
	if k=="meal":
		if m.meal: return "这一碗送过了"
		if m.day>23: return "窑门已封"
	return ""

func signed_in() -> bool:
	return m.used.has("duty") or m.used.has("sign")

func valid_sign() -> bool:
	return m.until>=m.day

func sign_text() -> String:
	return "签至 D"+str(m.until) if valid_sign() else "无签"

func level() -> int:
	var count := 0
	for i in [2,4,7,10]:
		if m.prog.train>=i: count += 1
	return count

func will_miss(k: String) -> bool:
	return daytime_cost(k)==m.ap and not signed_in() and k not in ["duty","sign"]

func day_projection(k: String) -> int:
	# 抄案可在零处截断，酉时漏卯是第二笔，不能先把两个数相加。
	var p := clampi(int(s.VAR_SUSPICION)+int(DAY[k][1]),0,100)
	return mini(100,p+4) if will_miss(k) else p

func day_forecast(k:String) -> String:
	var p:=day_projection(k)
	if p>=100: return "将至 100，提前夺舍！"
	var prefix := "漏卯 +4　" if will_miss(k) else ""
	return prefix+"怀疑至 %d　%s" % [p,exam_preview(p,k=="sign" or valid_sign())]

func day_tip(k: String) -> String:
	var deny := busy(k)
	if deny!="": return deny+"。"+DAY[k][4]
	var income := format_items(DAY[k][2])
	var summary:String = income+"。" if not income.is_empty() else DAY[k][4]
	if summary.length()>20: summary=str({"sign":"签到后天夜审，覆盖旧签。","copy":"每周一次，照样写歪。","learn":"整昼自学拆机。","listen":"去后山确认顾的下落。","meal":"送一碗饭给谭，只限一次。"}.get(k,summary))
	return summary+day_forecast(k)

func day_done(k: String) -> void:
	if busy(k)!="": return
	var row: Array = DAY[k]
	if not suspicion(row[0],row[1]): return
	m.used.append(k)
	m.did[k] = true
	m.ap -= daytime_cost(k)
	m.slot.append(row[0])
	for mat in row[2]: item(mat,row[2][mat])
	match k:
		"copy": m.copied=true
		"sign": m.until=m.day+2
		"listen":
			m.heard=true
			s.facts["听链"] = true
			evidence("半截弩臂")
		"learn":
			m.learned = true
			s.facts["会拆机"] = true
		"meal":
			m.meal=true
			karma("补那一碗")
	var msg := "%s　怀疑 %s" % [row[0],signed_value(row[1])]
	if not row[2].is_empty(): msg += "　"+format_items(row[2])
	if k=="listen": msg = "两短一长之后，多回了一声短响。二师兄活着！今夜可下窖。"
	if k=="meal": msg = "过了两拍，窑里传来碗底的回声。"
	if k=="learn": msg = "压轮，移线，提簧。你学会了拆机。"
	if m.ap<=0 and not signed_in():
		if not suspicion("漏卯",4): return
		msg += "　酉时漏卯 +4"
	note(msg)
	m.who = row[3]
	shift("plan","day" if m.ap>0 else "night")

func charge_for(k: String) -> Dictionary:
	if k=="rescue":
		return [{},{"银丝":1},{"蜕衣":1}][mini(2,int(m.prog.rescue))]
	if m.prog.get(k,0)>0: return {}
	return NIGHT[k][2].duplicate()

func need(k: String) -> String:
	var list := []
	var materials := charge_for(k)
	for mat in materials:
		var count := int(materials[mat])-amount(mat)
		if count>0: list.append("%s×%d（%s）" % [mat,count,SOURCE[mat]])
	return "、".join(list)

func night_block(k: String) -> String:
	var i: int = m.prog.get(k,0)
	if i>=NIGHT[k][1].size(): return "已完成"
	if k=="rescue":
		if s.FLAG_ROUTE_ALLY: return "顾在盯梢"
		if m.day>12: return "顾已被转押"
		if not m.heard: return "先在白天听链"
	if k in ["trap","needle"] and not m.learned: return "先用整昼照图自学"
	if k=="swap" and i==2 and m.day<16: return "D16 才有满囊"
	if k in ["trap","needle"] and i>=3 and m.day<17: return "D17 才能校弩"
	var missing := need(k)
	if not missing.is_empty(): return "缺"+missing
	return ""

func earliest(k: String) -> int:
	var count: int = NIGHT[k][1].size()-int(m.prog.get(k,0))
	var result := int(m.day)+maxi(0,count-1)
	if k=="swap": result=maxi(16,result)
	if k=="trap": result=maxi(17+maxi(0,mini(count,2)-1),result)
	if k=="needle": result=maxi(17,result)
	return result

func night_cost(k: String) -> int:
	var n: int = m.prog.get(k,0)
	return int(NIGHT[k][1][n]) if n<NIGHT[k][1].size() else 0

func night_label(k: String) -> String:
	var n: int = m.prog.get(k,0)
	if n==NIGHT[k][1].size(): return NIGHT[k][0]+" · 已成"
	return "%s · %s  %s" % [NIGHT[k][0],STAGES[k][n],signed_value(night_cost(k))]

func can_watch(k: String) -> bool:
	return s.FLAG_ROUTE_ALLY and not m.watched and night_cost(k)>0

func selected_cost() -> int:
	var n := night_cost(m.job)
	return maxi(0,n-4) if m.use_gu else n

func need_breath() -> int:
	var n := int(m.prog.train)+1
	var base := 2
	if n==2: base=4
	elif n==4: base=5
	elif n==7: base=6
	elif n==10: base=8
	return base+tier(int(s.VAR_SUSPICION))

func shelter(good: int, ash: bool, sign: bool) -> int:
	return 1+good+2*(int(m.used.has("window"))+int(RAIN.has(m.day))+int(ash)+int(sign))

func prepare_night(k: String) -> void:
	m.job = k
	m.use_gu = can_watch(k) and night_cost(k)>=5
	m.use_ash = false
	m.use_sign = false
	if k=="train":
		m.use_ash = amount("沉灯灰")>0 and shelter(3,false,false)<need_breath()
		m.use_sign = valid_sign() and shelter(3,m.use_ash,false)<need_breath()
	go("night_preview")

func exam_band(peak: int) -> int:
	var band := tier(peak)
	return band if band>0 and (band>m.last_stage or m.day-m.last_check>=3) else 0

func exam_type(band: int) -> String:
	if band==0: return "无试探"
	if band==1: return "查房"
	return "号脉" if int(m.heavy)%2==0 else "加料药汤"

func exam_preview(p: int, has_sign: bool) -> String:
	var band := exam_band(maxi(p,int(m.peak)))
	if not band: return "暂无试探"
	return "%s%s，失手%s" % [exam_type(band),"有签" if has_sign else "无签","即死" if p>=92 else "至 "+str(p+8)]

func preview_risk(delta: int, sign_spent: bool=false) -> String:
	var p := clampi(int(s.VAR_SUSPICION)+delta,0,100)
	if p>=100: return "怀疑将至 100，提前夺舍！"
	return "怀疑 %s 至 %d　%s" % [signed_value(delta),p,exam_preview(p,valid_sign() and not sign_spent)]

func begin_job() -> void:
	var k: String = m.job
	if not night_block(k).is_empty(): return
	m.noise = false
	m.escrow = charge_for(k)
	m.risk = selected_cost()
	if m.use_gu:
		m.watched = true
		m.journal.append("顾盯梢 −%d" % (night_cost(k)-int(m.risk)))
	for mat in m.escrow: item(mat,-m.escrow[mat])
	m.round = int(m.prog.get(k,0))+1
	m.back_to = "H"
	m.input = ""
	m.help = false
	if k=="sleep":
		night_done()
	elif k=="train":
		m.target = need_breath()
		shift("work","cultivate")
	elif k=="rescue":
		m.back_to = "C"
		shift("rescue","depart")
	else:
		shift("work","depart")

func withdraw() -> void:
	if not suspicion("撤出现场",2): return
	for mat in m.escrow: item(mat,m.escrow[mat])
	m.escrow = {}
	m.night_name = "撤出现场"
	note("撤离，当夜作废。退回本步未提交的材料，怀疑 +2。")
	after_job()

func night_done(good: int = 0) -> void:
	var k: String = m.job
	var num: int = m.round
	var label: String = NIGHT[k][0]
	var stamp: String = label if k=="sleep" else label+"·"+STAGES[k][num-1]
	if not suspicion(stamp,m.risk): return
	m.escrow = {}
	m.night_name = stamp
	if k=="sleep":
		note("屋里一夜无事，怀疑 −5。")
		after_job()
		return
	if k=="train":
		var n := shelter(good,m.use_ash,m.use_sign)
		if m.use_ash:
			item("沉灯灰",-1)
			m.journal.append("用灰一份")
		if m.use_sign:
			m.until = 0
			m.journal.append("烧签续炉")
		m.journal.append("遮息 %d/%d" % [n,m.target])
		if n<m.target:
			if not suspicion("露息",6): return
			m.night_name += "未成"
			note("窗外的木屐停了。露息另加 6，仍在原来的进度。")
			after_job()
			return
	m.prog[k] = num
	var msg := "%s  %d/%d　怀疑 %s" % [label,num,NIGHT[k][1].size(),signed_value(m.risk)]
	if k=="train" and num in [2,4,7,10]:
		msg = ["","一层 · 符边冒出一粒绿火。","二层 · 井里映出一只掌印。","三层 · 袖中传来两道不同的魂音。","四层 · 门外木屐停了一拍。"][level()]
	if num==NIGHT[k][1].size():
		if k=="rescue":
			s.rescued = true
			trust(10)
			s.facts["毒窖结局"] = "柴棚养伤"
			msg = "顾已在柴棚安置。可用左手弩一次，仍属独行。"
		else:
			s[NIGHT[k][3]] = true
			if k=="trap": s.facts["05 K 反齿"] = true
			if k=="swap": s.facts["05 J 掉包"] = true
			if k=="needle": s.facts["05 K 校针"] = true
			if k!="train": msg = "%s已成，落在%s。%s" % [label,NIGHT[k][4],NIGHT[k][5]]
	note(msg)
	if k=="train" and num==10:
		shift("work","lv4")
	else: after_job()

func after_job() -> void:
	var peak_band := tier(int(m.peak))
	var band := exam_band(int(m.peak))
	if peak_band==0: m.last_stage=0
	if band:
		m.audit = exam_type(band)
		m.last_stage = band
		m.last_check = m.day
		if band==2: m.heavy += 1
		m.input = ""
		shift("review","audit")
	else: settle()

func settle() -> void:
	var d: int = m.day
	if m.until==d:
		m.journal.append("旧签到期")
		m.until=0
	if not s.FLAG_ROUTE_ALLY and not s.rescued and d==12:
		s.facts["毒窖结局"] = "血室被缚"
		m.journal.append("转押西笼")
	m.history.append({"day":d,"peak":m.peak,"s":s.VAR_SUSPICION,"audit":m.audit,"jobs":m.slot.duplicate(),"night":m.night_name,"log":m.journal.duplicate()})
	shift("review","settled")

func begin_exit() -> void:
	m.exit_phase = m.phase
	m.exit_spot = v.at
	m.exit_map = v.map
	go("retreat")

func exit_view() -> void:
	intro(m.exit_map,m.exit_spot,"要现在撤走吗？","今夜会就此用掉。基础怀疑改为 +2，已经响过的警铃或误验照算。退未交材料，已用的盯梢不退。",preview_risk(2))
	add("stay","留下继续")
	add("retreat_now","确认撤离")

func handle_exit(key: String) -> bool:
	if m.phase=="retreat":
		if key=="stay": go(m.exit_phase)
		else: withdraw()
		return true
	if key=="retreat":
		begin_exit()
		return true
	return false

func footer() -> void:
	v.status = "D%d  昼 %d/2  夜 %d/1　峰 %d　%s" % [m.day,m.ap,0 if m.night_name!="" else 1,m.peak,sign_text()]
	if v.get("fx","")=="": v.fx = "晨" if m.ap>0 else ("雨" if m.day in RAIN else "夜")

## 只求某一件战备，不把同一批余料同时承诺给两件。整昼工与单格工分别算。
## 同一处同时掉数件时，只需去其中缺口最大的次数。
func remaining_sources(k: String) -> Dictionary:
	var counts: Dictionary={}
	if k=="rescue":
		if not m.heard: counts.listen=1
		if m.prog.rescue<=1 and amount("银丝")==0: counts.scrap=1
		if m.prog.rescue<3 and amount("蜕衣")==0: counts.stock=1
		return counts
	if k in ["trap","needle"] and not m.learned: counts.learn=1
	for material in charge_for(k):
		var gap:int = int(NIGHT[k][2][material])-amount(material)
		if gap<=0: continue
		for job in DAY:
			var gain:=int(DAY[job][2].get(material,0))
			if gain>0:counts[job]=maxi(int(counts.get(job,0)),ceili(float(gap)/gain))
	return counts

func setup_days(counts: Dictionary) -> int:
	# 穷举今天是否去各处。明日起，最少单格工天数取决于相同工种的上限与每天两个格。
	var result:=99
	var jobs:=counts.keys()
	for mask in range(1<<jobs.size()):
		var occupied:=0
		var full:=0
		var total:=0
		var peak:=0
		for i in jobs.size():
			var k:String=jobs[i]
			var n:int=counts[k]
			if (mask & (1<<i))!=0:
				if not busy(k).is_empty():
					occupied=3
					break
				occupied+=daytime_cost(k)
				n-=1
			if daytime_cost(k)==2:full+=n
			else:
				total+=n
				peak=maxi(n,peak)
		if occupied<=m.ap: result=mini(result,full+maxi(peak,ceili(float(total)/2.0)))
	return result

func projected_date(k:String) -> int:
	var left:int=NIGHT[k][1].size()-m.prog[k]
	if left==0: return 0
	var pending:=remaining_sources(k)
	if k=="rescue":
		# 银丝与蜕衣分夜消耗；后两夜可以当天取料。只考察眼前一步是否必须多等一日。
		var first:String=["listen","scrap","stock"][m.prog.rescue]
		var wait_one:bool=pending.has(first) and m.ap==0
		return int(m.day)+int(wait_one)+left-1
	return maxi(earliest(k),int(m.day)+setup_days(pending)+left-1)

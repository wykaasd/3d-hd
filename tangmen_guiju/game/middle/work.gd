extends "bench.gd"
## 入灰道、逆走屏风、两段喷口与闭门修行。过路只推进格钟。
const TUNE = ["上平下","下平上","平上下","下上平"]
const BREAKS = [2,4,7,10]
const STEPS = [
	"用残卷贴上旧吐纳图，照缺口描出气路。","初试灵根，沿叶脉走完第一圈。","把那道缺笔反着描一遍。",
	"先把气沉进足底，再往回引。","接上左边半圈，别让气溢到灯上。","手沿着右半圈收回，听清两次漏声。",
	"先停一拍，等门外的脚步过去。","纸上多出的支线接着师父的掌印。不要走那里。","把断开的笔画连回自己的名字。",
	"冲第四关。记住这三步，魂火来时还要用。"
]

func render() -> Dictionary:
	match m.phase:
		"depart":
			if is_underground():
				intro(2,"K","丹房 · 走灰道","取下炉底灰斗，身后便是药屏的背面。别走贴封纸的正门。","去丹房，按图走灰道",false)
				add("go","揭灰斗下行")
			else:
				var spot:=bench_spot()
				intro(2,spot,("双口丹炉" if spot=="K" else "柴棚工位")+" · "+str(NIGHT[m.job][0]),"今夜只做一道。先摆妥，最后验。"+("井上白绳动了两下，顾已把人引开。" if m.use_gu else ""),preview_risk(m.risk),false)
				add("go","取出锁好的材料")
		"patrol": patrol_view()
		"downstairs":
			intro(5,"H","屏后 · 暗阶","门后的木销还留着旧磨痕。拿图按下，暗阶通向地下转台。","从 H 下地窖",false)
			add("descend","按图开锁，沿暗阶下行")
		"reach":
			var p := bench_spot()
			var goal := "往北两格，到连弩总轨。" if p=="K" else ("向东去送烟铜喉。" if p=="J" else "到转台拓下回轮。")
			intro(5,"M" if p=="J" else p,"地下密格 · "+str(NIGHT[m.job][0]),"血室的门还关着。"+goal,"先确认工位，勿触门栓",false)
			add("go","从转台过风道" if p=="J" else "到校针侧槽" if code()=="needle4" else "按图动手")
		"duct": duct_view()
		"coupling":
			intro(5,"J","铜喉 · 入槽","过了两股喷瘴，管壁只余温热。槽下的黑线通向血室，旁边那根灰线通废瓮。","去送烟铜喉前按住暗槽",false)
			add("seat","在 J 槽架好假囊")
		"pedal":
			intro(5,"M","试弩转台 · 西缘","替线已经收回。图纸上这块砖能牵动最北端的总轨，踩下去时人要站在转台西边。","从总轨回转台，试动反齿",false)
			add("pedal","踩西缘，听反齿的回响")
		"cap":
			intro(5,"K","回轮 · 半声响","木傀只升到半途，铜爪便从底下扣住脚箍。趁着齿还没落回去，把压盖装上。","回总轨，压好盖子",false)
			add("cap","回到总轨上方")
		"bench": bench_view()
		"checked":
			intro(5 if is_underground() else 2,bench_spot(),"验过 · "+str(STAGES[m.job][m.round-1]),m.success,preview_risk(m.risk))
			if m.job=="yang": v.fx="火"
			add("pack","原路退回" if is_underground() else "收工，合上专箱")
		"return_screen":
			intro(5,"H","原路复封","你从转台向南，掀回暗阶的木板。北屏风的影子正打在脚下。","回到屏风，沿南廊从灰道撤走",false)
			add("screen","躲进北屏风")
		"cultivate":
			intro(2,"H","长春功 · "+str(STAGES.train[m.round-1]),STEPS[m.round-1],"到自己铺位，先估量窗纸和雨声",false)
			add("sit","点起一盏灯，盘坐")
		"beat": training_view()
		"lv4":
			intro(2,"H","第四层 · 一笔之差","滴水声停了一拍，门外的木屐也停了。你把字帖铺在残卷上，提笔又写了一个歪“领”。\n唐明伟：“今儿这笔，怎么还写不直？”")
			talk(HERO,"……","魂",[MASTER])
			add("reply","手上有茧。师父，改不过来了。")
		"retreat": exit_view()
	if m.phase in ["depart","cultivate","beat","bench","downstairs","reach","coupling","pedal","cap"] or (m.phase in ["duct","patrol"] and not m.outgoing):
		add("retreat","撤出现场","放弃本夜，怀疑 +2，退还本夜未交的料。")
	footer()
	return v

func patrol_exposed(y: int, t: int) -> bool:
	if y in [10,16]:return false
	var r := t%14
	return r<=4 and absi(y-(11+r))<=3

func patrol_view() -> void:
	var t: int = m.tick
	var r := (t+1)%14
	var py := 11+r if r<=4 else (15 if r<=9 else 24-r)
	var dest := 16 if m.outgoing else 10
	var rows: Array=[]
	for y in range(10,17): rows.append(("~" if patrol_exposed(y,t+1) else ".")+"##"+("." if y in range(11,16) else "#"))
	var hint := "余 0 至 4 向西扫，其余拍背身。屏风内等到余 4，连走六格。连续照中两拍退回。"
	intro(5,"H" if m.outgoing else "B","灰道 · 巡灯 %d → %d" % [t%14,r],hint,("向南回 B 屏" if m.outgoing else "向北到暗阶")+"　已照 %d/2" % m.lit)
	v.spawn="B"
	v.fx="夜"
	board(rows,"纵列 16 为脚下，19 为巡者。红格是下一拍照射处。两端屏风常安全。")
	v.board.origin=[16,10]
	v.board.letters=false
	cell(4,py-9,"西" if r<=4 else "东",RED if r<=4 else SLATE)
	for y in range(10,17):
		var here: bool = m.y==y
		var hot := patrol_exposed(y,t+1)
		var txt := "我" if here else ("屏" if y in [10,16] else ("扫" if hot else "·"))
		var key := ""
		if absi(m.y-y)==1:
			key = "up" if y<m.y else "down"
			add(key,("向北" if y<m.y else "向南")+" · "+str(y),"下一拍会被照中" if hot else "走一拍")
			shortcut(key,key)
		cell(1,y-9,txt,GOLD if here else (RED if hot else MINT),key)
	add("wait","等一拍")
	shortcut("wait","wait")
	if m.y in [10,16] and t%14!=4:
		add("time","靠屏等到余 4","在此屏风内安全等 %d 拍。" % posmod(4-t,14))
	if m.lit: v.cue="！"
	if m.y==dest: v.goal="到达屏风"

func patrol_step(key: String) -> void:
	if key=="time":
		m.tick+=posmod(4-int(m.tick),14)
		return
	m.tick+=1
	if key=="up": m.y-=1
	if key=="down": m.y+=1
	m.lit = int(m.lit)+1 if patrol_exposed(m.y,m.tick) else 0
	if m.lit>=2:
		m.y=10 if m.outgoing else 16
		m.lit=0
		note("连照两拍！缩回出发屏风，没有动工记录。")
	elif m.outgoing and m.y==16: night_done()
	elif not m.outgoing and m.y==10:go("downstairs")

func duct_view() -> void:
	var r := (int(m.pipe_t)+1)%5
	var hot := r in [3,4]
	intro(5,"M","铜喉 · 喷口 %d → %d" % [m.pipe_t%5,r],"余 3、4 才喷瘴，干砖不伤。等到余 4，连走三格到下一块干砖。失足退上一块。","回西侧 M" if m.outgoing else "去东侧 J")
	v.fx="毒"
	board([".~~.~~." if hot else "......."],"M、19、J 可等。紫字为下一拍喷口。")
	v.board.origin=[16,6]
	v.board.letters=false
	for x in range(16,23):
		var who: bool = x==m.x
		var hazard: bool = x not in [16,19,22] and hot
		var name: String = {16:"M",19:"干",22:"J"}.get(x,("瘴" if hazard else "·"))
		var key := ""
		if absi(x-m.x)==1:
			key = "left" if x<m.x else "right"
			add(key,("向西" if x<m.x else "向东")+" · "+str(x),"下一拍起瘴" if hazard else "走一拍")
			shortcut(key,key)
		cell(x-15,1,"我" if who else name,GOLD if who else (VIOLET if hazard else MINT),key)
	add("wait","等一拍")
	shortcut("wait","wait")
	if m.x in [16,19,22] and m.pipe_t%5!=4: add("time","干砖等到余 4","安全等 %d 拍。" % posmod(4-int(m.pipe_t),5))

func duct_step(key: String) -> void:
	if key=="time":
		m.pipe_t+=posmod(4-int(m.pipe_t),5)
		return
	m.pipe_t+=1
	if key=="right": m.x+=1
	if key=="left": m.x-=1
	if m.x in [16,19,22]: m.dry=m.x
	elif m.pipe_t%5>=3:
		m.x=m.dry
		note("风哨响起，退回干砖。")
	if m.outgoing and m.x==16: go("return_screen")
	elif not m.outgoing and m.x==22:
		go("coupling")

func rhythm_target() -> String:
	var idx := BREAKS.find(m.round)
	return TUNE[idx] if idx>=0 else "上下平"

func right_count() -> int:
	var total := 0
	var template := rhythm_target()
	for i in m.input.length():
		if m.input[i]==template[i]: total+=1
	return total

func training_view() -> void:
	var target := rhythm_target()
	var actual := shelter(right_count(),m.use_ash,m.use_sign)
	var fail: bool = actual<m.target
	var exposure := 6 if fail and m.input.length()==3 else 0
	var buffs := ("湿窗 +2　" if m.used.has("window") else "")+("雨声 +2　" if m.day in RAIN else "")
	var line := "泥墙 1　"+buffs+"三拍 +%d　灰 +%d　签 +%d\n" % [right_count(),int(m.use_ash)*2,int(m.use_sign)*2]
	line+="遮息 %d/%d　" % [actual,m.target]
	if m.input.length()==3: line+= "露息，怀疑另 +6，原地重修。" if fail else "足以遮住灵息。"
	else: line+="依次照叶势按三拍，每对一拍多 1。"
	intro(2,"H","长春功 · 第 %d 夜" % m.round,line,preview_risk(int(m.risk)+exposure,m.use_sign))
	v.fx="雨" if m.day in RAIN else "魂"
	board(["...","..."],"上排叶势，下排行气。上引、下沉、平停。烧掉药签就不能再应查。")
	for i in 3:
		cell(i+1,1,{"上":"↑","下":"↓","平":"—"}[target[i]],MINT)
		if i<m.input.length(): cell(i+1,2,{"上":"引","下":"沉","平":"停"}[m.input[i]],MINT if m.input[i]==target[i] else RED)
		else: cell(i+1,2,str(i+1),SLATE)
	if m.input.length()<3:
		add("inhale","引 ↑")
		add("exhale","沉 ↓")
		add("hold","停 —")
	else:
		add("finish","照此行功"+(" · 露息" if fail else " · 进一格"),"已选的灰、药签都会消耗。"+preview_risk(int(m.risk)+exposure,m.use_sign))
	if m.input.length(): add("redo","重新行三拍")
	if amount("沉灯灰")>0: add("ash","撤下炉灰" if m.use_ash else "添沉灯灰 +2","库存 %d 份。提交才扣。" % amount("沉灯灰"))
	if valid_sign(): add("burn","不烧药签" if m.use_sign else "烧签掩护 +2","勾选后夜审失去凭据。")

func play(key: String) -> void:
	if handle_exit(key):return
	match m.phase:
		"depart":
			if is_underground():
				m.back_to="K"
				m.y=16
				m.tick=0
				m.lit=0
				m.outgoing=false
				go("patrol")
			else:
				bench_reset()
				go("bench")
		"patrol": patrol_step(key)
		"downstairs": go("reach")
		"reach":
			if code()=="swap3":
				m.x=16
				m.dry=16
				m.pipe_t=0
				go("duct")
			else:
				bench_reset()
				go("bench")
		"duct": duct_step(key)
		"coupling":
			bench_reset()
			go("bench")
		"pedal": go("cap")
		"cap":
			operate("set_c")
			go("bench")
		"bench":
			if code()=="trap5" and m.input=="bd" and key=="set_c":
				go("pedal")
			elif operate(key): go("checked")
		"checked":
			if not is_underground(): night_done()
			else:
				m.outgoing=true
				go("duct" if code()=="swap3" else "return_screen")
		"return_screen":
			m.y=10
			m.lit=0
			go("patrol")
		"cultivate": go("beat")
		"beat":
			match key:
				"redo": m.input=""
				"finish": night_done(right_count())
				"ash": m.use_ash=not m.use_ash
				"burn": m.use_sign=not m.use_sign
				_: m.input+=str({"inhale":"上","exhale":"下","hold":"平"}[key])
		"lv4": after_job()

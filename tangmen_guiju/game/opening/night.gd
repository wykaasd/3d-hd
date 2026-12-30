extends "res://opening/common.gd"
## N01-N03. The lantern is acquired once per night. Toggling a pending
## breath, reading a clue or inspecting the map never advances the sweep.
const HOOK := [Vector2i(1,6),Vector2i(1,5),Vector2i(1,4),Vector2i(1,3),Vector2i(1,2),Vector2i(1,1),Vector2i(2,1),Vector2i(3,1)]
const WINDOW := [Vector2i(1,3),Vector2i(1,2),Vector2i(2,2),Vector2i(2,1)]
const REEDS := [Vector2i(1,9),Vector2i(1,8),Vector2i(1,7),Vector2i(1,6),Vector2i(1,5),Vector2i(1,4),Vector2i(1,3),Vector2i(1,2)]
const STEPS := ["印","遮","候","灯"]
const REQUIRED := ["亮灯看铃下的脚印","合拢灯罩","罩着火等一拍","重新点亮"]
const OIL := "油灯一宿要烧三文。先送回去。"
const NIGHT_HINT := {
	2:"遮灯，从墙脚起等两拍，北、东、北。",
	4:"遮灯，从湿印起等三拍，向北三步。在芦席下等一拍，再北行四步。"
}

func _path(q: Dictionary) -> Array:
	return HOOK if q.day==1 else (WINDOW if q.day==2 else REEDS)

func _hazard(q: Dictionary, i: int) -> bool:
	return (i in [1,2]) if q.day==2 else (i in [1,2,4,5])

func _swept(q: Dictionary, beat: int) -> bool:
	return (beat%4 in [1,2]) if q.day==2 else (beat%4 in [2,3])

func _exposed(q: Dictionary, i: int, light: bool) -> bool:
	var l: Dictionary = q.lantern
	return _hazard(q,i) and (light or _swept(q,l.time+1)) and not l.brace

func _dir(route: Array, a: int, b: int) -> String:
	return DIR.find_key(route[b]-route[a])

func _tutorial(q: Dictionary, l: Dictionary) -> Dictionary:
	var instructions := "灯钩在南。先向北走五步，沿墙向东，在铜铃前试灯。"
	if l.step==4:
		instructions="窗下原来有一星绿火。原路往西两格，再向南走，回到灯钩前朝南挂灯。"
	elif l.i==7:
		instructions=["铃舌下，一笔竖钩刻在青砖上。照亮看看。","「巡」。罩住火，再瞧墙缝。","窗下有光……等一拍，看看风往哪儿吹。","不随风。那点绿火，在窗里。把自己的灯照亮。"][l.step]
	var v:=page(q,"O","灯要还，油要省",ME,instructions,{},
		{"status":"灯罩 · "+("亮" if l.light else "遮")+"　挂钩牌 %d/4"%l.step, "fx":"魂" if l.step in [2,3] else "夜"})
	grid(v,["...铃",".   ",".   ",".   ",".   ",".   ","钩   "],"亮灯见三格脚印，遮灯只见身边一格。按方向键或点路，铜铃在 (21,12)。",[18,12])
	var nearby := []
	var moves := []
	for adj in [l.i+1,l.i-1]:
		if adj<0 or adj>=HOOK.size(): continue
		nearby.append(adj)
		moves.append(_dir(HOOK,l.i,adj))
	for j in HOOK.size():
		if j in nearby or j==l.i: continue
		if absi(j-l.i) <= (3 if l.light else 1):
			tile(v,HOOK[j].x,HOOK[j].y,"印",DIM)
	var pos: Vector2i=HOOK[l.i]
	tile(v,pos.x,pos.y,"我")
	if l.i==7 and l.step!=4:
		match l.step:
			0:
				add(v,"read","照亮铜铃下的刻痕")
				tile(v,4,1,"铃",GOLD,"read")
			1: add(v,"shade","遮灯 · 看墙缝")
			2: wait_option(v,"等一拍，看漏光")
			3: add(v,"light","重亮灯火")
	if l.i==0:
		add(v,"hang","向南挂灯" if l.step==4 else "查看挂钩牌")
		tile(v,1,7,"钩",TEAL,"hang")
	walk_options(v,pos,moves)
	return v

func _describe(q: Dictionary, l: Dictionary) -> String:
	if l.fails>=2:
		return "竹尺敲出了规律。"+NIGHT_HINT[q.day]
	if l.warn:
		return "竹尺举起来了。下一拍再被照见，怀疑加十。%s" % ("再失手便会满百！" if l.critical else "退到暗处、赶上暗拍或用屏息。")
	if l.brace:
		return "已经屏住气。下一次走、等或开合灯罩都用一次余力，这一拍不受扫光影响。"
	if l.light:
		return "灯火透了出去，踏上哪块警戒砖都会暴露。合灯也走一拍。"
	if q.day==2:
		return "药杵砸两下，歇两下。每轮第 1、2 拍，窗下两砖同亮。先看下一拍，再落脚。连续暴露两拍才算失手。"
	return "一响停，二响走。第 2、3 拍，芦席间的四块砖同时被照亮。贴芦席等，别叫师父看见灯。"

func _risk_label(q: Dictionary, l: Dictionary, dest: int, light: bool) -> String:
	if l.brace: return " · 屏息"
	if not _exposed(q,dest,light): return " · 安"
	if not l.warn: return " · 露"
	return " · 满百" if l.critical else " · 失手＋10"

func _narrow(q: Dictionary, l: Dictionary) -> Dictionary:
	var route:=_path(q)
	var pos: Vector2i=route[l.i]
	var window: bool=q.day==2
	var next: int=(l.time+1)%4
	var swept: bool=_swept(q,next)
	var status: String="%s　拍 %d→%d %s　余力 %d　露%d/2"%["亮" if l.light else "遮",l.time%4,next,"扫" if swept else "暗",l.air,int(l.warn)]
	var v:=page(q,"D" if window else "C","贴墙听药杵" if window else "循铃过芦席",ME,_describe(q,l),{},
		{"status":status,"cue":"！" if l.warn else "","goal":"抵达窗台" if window else "跟至后山栅前"})
	var line: String="下一拍%s　%s。走、等、遮或亮都算一拍。警戒砖上亮灯必露，露一次离险即清。" % ["扫光" if swept else "无光","窗台可藏" if window else "芦、栅可藏"]
	if window:
		grid(v,["#.","~~",".#"],line,[18,10])
	else:
		grid(v,["牌栅","..","..","~.","~.","..","~.","~.",".."],line,[24,6])
		tile(v,2,l.tan_y-5,"谭",VIOLET)
	var danger: bool=swept or l.light
	for j in route.size():
		var cell: Vector2i=route[j]
		if l.i==j:
			tile(v,cell.x,cell.y,"我",PINK if l.warn else GOLD)
			continue
		var unsafe:=_hazard(q,j)
		var sign: String=("扫" if danger else "暗") if unsafe else ("窗" if window else "芦")
		if j==0: sign="退"
		elif j==route.size()-1 and not window: sign="栅"
		var lit: bool=absi(j-l.i)<=(3 if l.light else 1)
		var tint: String=(PINK if danger and not l.brace else ICE) if unsafe else TEAL
		var key: String=""
		if absi(j-l.i)==1:
			key=_dir(route,l.i,j)
			link_key(v,key,key)
			add(v,key,"向%s一步%s"%[ARROW[key],_risk_label(q,l,j,l.light)])
		tile(v,cell.x,cell.y,sign if lit else "·",tint if lit else DIM,key)
	wait_option(v,"等一拍"+_risk_label(q,l,l.i,l.light))
	add(v,"toggle",("遮灯" if l.light else "亮灯")+_risk_label(q,l,l.i,not l.light))
	if l.air>0:
		add(v,"brace","取消屏息" if l.brace else "屏息 · 护下一拍",{"tip":"选中再走，本次不耗时。每夜补满，失手不补。"})
	if l.i==0: add(v,"exit","退到窄路外")
	return v

func _reset(l: Dictionary) -> void:
	l["i"]=0
	l["time"]=0
	l["tan_y"]=11
	l["warn"]=false
	l["light"]=false
	l["brace"]=false

func _tick(s: Dictionary, q: Dictionary, l: Dictionary, id: String) -> void:
	if id=="exit":
		l["brace"]=false
		q.phase="n.enter"
		return
	if id=="brace":
		l["brace"]=not l.brace
		return
	var path:=_path(q)
	if DIR.has(id):
		l["i"]=path.find(path[l.i]+DIR[id])
	elif id=="toggle":
		l["light"]=not l.light
	var exposed:=_exposed(q,l.i,l.light)
	l["time"]+=1
	if l.brace:
		l["air"]-=1
		l["brace"]=false
	if exposed and l.warn:
		l["fails"]+=1
		if not raise_suspicion(s,q,10,"窗下失手" if q.day==2 else "栅前失手","D" if q.day==2 else "C"):
			return
		_reset(l)
		l["critical"]=s.VAR_SUSPICION>=90
		q.phase="n.knock"
		return
	l["warn"]=exposed
	if q.day==4:
		if l.i==3 and l.tan_y==11:
			l["tan_y"]=8
			s.note="第二响。谭祥贵向北移了三格，两臂仍贴着身子。"
		if l.i==6 and l.tan_y==8:
			l["tan_y"]=7
			s.note="第三响。他整个人转了个直角，抵住了栅门。"
	if l.i==path.size()-1:
		q.phase="n.voices" if q.day==2 else "n.hand"


func present(s: Dictionary, q: Dictionary) -> Dictionary:
	var l: Dictionary=q.lantern
	var window: bool=q.day==2
	var at: String="D" if window else "C"
	match q.phase:
		"n.lamp":
			if q.day==1:
				return page(q,"O","第一回巡谷",TAN,"手别搁灯罩顶上，烫人。\n三师弟「大师兄，你掌心那层皮……」\n谭祥贵「我皮糙惯了，不碍事。」",
					{"lamp":"站在灯钩北边，接过油灯"},{"cue":"？","goal":"去井台取灯"})
			return page(q,"O","一夜的灯油",ME,"灯钩上挂着一盏刚添过油的灯。今夜当我的差。\n体质 %d，能屏息 %d 次。失手不补，躲在暗处等，不用余力也过得去。"%[q.body,breath_limit(q)],
				{"lamp":"朝南取灯"},{"goal":"去井台取巡灯"})
		"n.lesson": return _tutorial(q,l)
		"n.bricks":
			return page(q,at,"药庐外墙",ME,"药庐明明早该熄了火，石砖上一道绿光还来回晃。把灯举高些，认一认砖上的花纹。",
				{"shine":"照窗 · 查两块花砖"},{"fx":"魂","goal":"只到药庐外墙"})
		"n.shoe":
			return page(q,"O","湿印断了一角",ME,"晒架往东，青砖上新踩出两行脚印。左边圆，右边鞋跟却少了一块。雨停半宿了，哪来的泥？",
				{"print":"提灯照右跟 (22,16)"},{"cue":"？"})
		"n.midnight":
			return page(q,"O","第三更",ME,"井边的泥是黑的，这鞋印里却夹着一层黄灰。我灭了灯芯上的火星，往井栏后面一躲。",{"midnight":"候子时，听三更梆"})
		"n.follow":
			return page(q,"C","第一声铃",ME,"铃声一响，大师兄从晒架后直直地走了出去。步子一拍比着一拍，胳膊却没跟着摆一下。\n他的脚正往后山栅门去。",
				{"shine":"在栅外照路 (24,14)"},{"cue":"！","cast":[TAN],"goal":"跟到后山栅外"})
		"n.shade":
			var clue: String="两块花砖连在一起，窗光每四拍扫两次。北、东、北，尽头是窗台。" if window else "第十一行和第八行各搭了一道芦席。间隔两块亮砖。大师兄站在第一道芦席旁边。"
			return page(q,at,"照见来路",ME,clue+"\n灯亮着，一贴近就要露馅。",{"shade":"用手拢住灯罩"},{"cast":[] if window else [TAN]})
		"n.enter":
			return page(q,at,"屏息之前",ME,"每轮四拍，按 0、1、2、3 循环。先走再判。露一拍尚能补救，连露两拍，怀疑加十。\n%s"%("若失手，怀疑将满百。" if l.critical else "贴进窄路从第 0 拍算，原地能等。"),
				{"enter":"遮灯贴墙" if window else "遮灯跟上"},{"status":"余力 %d　怀疑 %d"%[l.air,s.VAR_SUSPICION]})
		"n.sneak": return _narrow(q,l)
		"n.knock":
			return page(q,at,"竹尺敲窗",SHI,"灯提稳了。你这两只脚，往哪儿长的？\n%s"%("从头来。"+NIGHT_HINT[q.day] if l.fails>=2 else "少年退回暗处。灯已经遮好，等风声过去。"),
				{"retry":"稳住灯罩，再走"},{"cue":"！","status":"怀疑 +10 → %d　余力 %d"%[s.VAR_SUSPICION,l.air]})
		"n.voices":
			var choices:={}
			if not "near" in l.heard: choices.near="听近声 · 咳嗽"
			if not "far" in l.heard: choices.far="听远声 · 干哑"
			var desc: String="雨声小下去。窗纸上，师父按着左臂，药杵悬在半空。窗子里只立着一个人。"
			var speaker: String=ME
			if l.heard.size()==1:
				speaker=SHI if l.heard[0]=="near" else ""
				desc=("急什么，万一现在动手他身子骨撑不住，你替老夫上哪儿再寻一个去？" if speaker==SHI else "干哑声「养到第三层尽够了！你还等他练出气感学会躲么？」")+"\n一豆绿火分成两股，贴着窗纸各跳各的。"
			if l.heard.size()==2:
				speaker=""
				desc="干哑声「养到第三层尽够了！你还等他练出气感学会躲么？」\n唐明伟「急什么，万一现在动手他身子骨撑不住，你替老夫上哪儿再寻一个去？」"
				choices.overlap="听清两句话挤在一块的尾音"
			return page(q,"D","一扇窗，两个人",speaker,desc,choices,{"fx":"魂","status":"辨声 %d/2"%l.heard.size()})
		"n.overlap":
			return page(q,"D","一影双声","","左 · 干哑声「哼，瞧瞧你那只左手，你还耗得起几天？」\n中 · 唐明伟「闭嘴！」\n药杵砸下。两句话的尾音叠在同一声响里。",{"duck":"贴墙蹲低"},{"cue":"！","fx":"魂"})
		"n.duck":
			return page(q,"D","藏住这句话",ME,"窗纸上明明只映着师父一个人影，可刚才这两句话……分明是两张嘴一块儿抢着说的！",
				{"back":"退至 (19,11)，看扫光熄灭"})
		"n.hand":
			return page(q,"C","抵栅",ME,"他停在我右手边。两条胳膊垂着，铃响才往前抬。",{"hand":"朝东看大师兄的手"},{"cast":[TAN]})
		"n.sign":
			return page(q,"C","栅缝绿线",ME,"左手刚一抵上去，沉甸甸的门闩就自己弹开了。一道绿线顺着门缝直钻进他袖口里。",{"sign":"朝北查 (24,6) 木牌"},{"fx":"魂","cue":"！","cast":[TAN]})
		"n.fence":
			var line: String="「后山毒窑」。人刚过去，门闩又落回了原处。\n大师兄白天走路，迈五步总有一脚会蹭着右鞋跟……可刚才这一路走过去，步子僵得跟尺子量出来似的，一下也没蹭地。"
			if q.done.has("T01"): line+="\n鞋帮上还是我亲手系的草绳结，绝不会看错人。"
			return page(q,"C","鞋底的泥",ME,line,{"latch":"隔栅看门闩","back":"退回芦席后"})
		"n.withdraw":
			return page(q,at,"再走一遍原路",ME,"灯影不再追过来。"+("向西退过窗下两砖，转南就是井台。" if window else "沿芦席往南，沿着刚才那串湿印回井台。"),
				{"return":"循原路退至灯钩前"})
		"n.hook":
			return page(q,"O","灯还在手上",ME,"灯钩在南边，弯成镰刀的模样。风里还有股药苦味。",{"hang":"朝南挂灯 (18,18)","bed":"提灯去睡"})
		"n.sleep":
			return page(q,"H","闭眼之前",ME,{1:"一夜油钱，够我在青羊渡喝三碗稀的。",2:"第三层就够了。够做什么？",4:"门是自己开的，大师兄却一步都没往回走。",5:"一张票贴着肚皮，硌得我一宿翻了十几回身。"}[q.day],
				{"sleep":"放下床帘，等天明"})
	return {}

func act(s: Dictionary, q: Dictionary, id: String) -> void:
	var l: Dictionary=q.lantern
	match q.phase:
		"n.lamp":
			q.lantern={"i":0,"light":true,"time":0,"air":breath_limit(q),"fails":0,"step":0,"heard":[],"critical":s.VAR_SUSPICION>=90}
			q.phase={1:"n.lesson",2:"n.bricks",4:"n.shoe"}[q.day]
		"n.lesson":
			if DIR.has(id):
				l["i"]=HOOK.find(HOOK[l.i]+DIR[id])
			elif id=="hang":
				if l.step!=4:
					s.note="挂钩牌 · 还欠「"+REQUIRED[l.step]+"」。"
				else:
					s.facts["会遮灯"]=true
					_hang(q)
			else:
				l["step"]+=1
				l["time"]+=int(id!="read")
				l["light"]=l.step not in [2,3]
				s.note=["","砖上一个「巡」字。","灯罩咔地合上。","远处铃舌碰了一下。","灯亮，绿光不见了。"][l.step]
		"n.shoe": q.phase="n.midnight"
		"n.midnight": q.phase="n.follow"
		"n.bricks","n.follow": q.phase="n.shade"
		"n.shade":
			l["light"]=false
			q.phase="n.enter"
		"n.enter","n.knock":
			_reset(l)
			q.phase="n.sneak"
		"n.sneak": _tick(s,q,l,id)
		"n.voices":
			if id=="overlap": q.phase="n.overlap"
			else: l.heard.append(id)
		"n.overlap":
			s.facts["第三层就够"]=true
			s.facts["一影双声"]=true
			q.phase="n.duck"
		"n.duck":
			l["i"]=2
			q.phase="n.withdraw"
		"n.hand": q.phase="n.sign"
		"n.sign":
			s.facts["子时循铃"]=true
			s.facts["缺右跟"]=true
			q.phase="n.fence"
		"n.fence":
			if id=="latch": s.note="下闩在井壁那一侧。"
			else:
				l["i"]=6
				q.phase="n.withdraw"
		"n.withdraw":
			l["i"]=0
			q.phase="n.hook"
		"n.hook":
			if id=="bed": s.note=OIL
			else: _hang(q)
		"n.sleep": start_day(q,q.day+1)

func _hang(q: Dictionary) -> void:
	once(q,{1:"N01",2:"N02",4:"N03"}[q.day])
	q.lantern["hung"]=true
	q.phase="n.sleep"

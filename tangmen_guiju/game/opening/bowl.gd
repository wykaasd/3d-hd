extends "res://opening/common.gd"
## The whole walk is a reversible plan. Nothing is deducted before the
## empty bowl is returned. On day seven the powder is a separate decision.
const DELTA := {"full":[2,2,-3],"half":[1,1,4],"purge":[-1,-2,9]}
const LABEL := {"full":"全喝","half":"偷偷倒掉一半","purge":"催吐"}
const RESPONSE := {
	"full":"嗯，气血沉下去了。明日照旧。",
	"half":"怪了，今儿这脉象怎么浮了半截？",
	"purge":"脾胃虚成这样？再吐一回，明儿为师就坐你跟前看着你咽。"
}
const DESK := Vector2i(17,14)
const CROCK := Vector2i(18,15)
const BUCKET := Vector2i(19,17)

func preview(s: Dictionary, q: Dictionary, mode: String) -> Array:
	var d: Array=DELTA[mode]
	return [clampi(q.body+d[0],1,12),clampi(q.mark+d[1],0,14),clampi(s.VAR_SUSPICION+d[2],0,100)]

func cost(s: Dictionary,q: Dictionary,mode: String) -> String:
	var v:=preview(s,q,mode)
	return "体质 %d→%d　药印 %d→%d　怀疑 %d→%d%s" % [q.body,v[0],q.mark,v[1],s.VAR_SUSPICION,v[2]," · 满百即死" if v[2]>=100 else ""]

func offer(s: Dictionary,q: Dictionary) -> Dictionary:
	var a:={}
	for option in LABEL:
		var d: Array=DELTA[option]
		var warning: String="！" if preview(s,q,option)[2]==100 else ""
		a[option]=[warning+LABEL[option]+"　怀疑 %+d"%d[2],cost(s,q,option)]
	a["inspect"]="等一等，看腕上药印"
	var msg:="黑手套搁在问诊桌边。师父转身点名，屏风后面有废汤瓮和净桶。交空碗前都可以改主意。"
	if q.day==7:
		msg="「土包子，当心你那只碗。」顾嘉诚从门前走过。解毒散只有一包，交碗后才能用。若怀疑满百，用散也来不及。"
	elif q.day>1:
		msg=["","","掌心的那点温热，倒不像从碗沿传来的。","早课的方才记下，右锅却连味道都不同。","顾嘉诚走远了。师父的手还压在桌上。","买药的差事在午后，这碗得先应付过去。","六只青口罐，一人一只也用不完。他偏要全写上我的名。"][q.day]
	return page(q,"J","固本药汤 · 第%s碗"%DIG[q.day],ME,msg,a,{"goal":"决定怎么喝，再把空碗交回","cast":[SHI],"status":dose_status(s,q)})

func path_view(s: Dictionary,q: Dictionary,t: Dictionary) -> Dictionary:
	var half: bool = t.dose=="half"
	var pos:=Vector2i(t.bx,t.by)
	var goal:=CROCK if half else BUCKET
	var text:="只饮到中线。到瓮左边的落脚处，向东把剩下那半倒进去。" if half else "先强咽。绕到净桶左边的落脚处，背过屏风催吐。"
	if t.empty:
		goal=DESK
		text="碗里已空。沿屏风回到师父跟前，先别叫他看见碗底。"
	var v:=page(q,"J","屏后 · "+LABEL[t.dose],ME,text,{},
		{"goal":"返回桌前" if t.empty else ("到废汤瓮前" if half else "到净桶前"),"status":"余汤 · "+("空" if t.empty or not half else "半碗")})
	grid(v,["....","..瓮.","....","...桶"],"金字是你，青字是要去的格子。点目的格可沿空地走过去。",[17,14])
	if pos==goal:
		if t.empty:
			add(v,"return","回桌前，把空碗翻给他看")
		elif half:
			add(v,"dispose","向东倒入废汤瓮")
		else:
			add(v,"dispose","朝着净桶催吐")
	else:
		add(v,"approach","靠近"+("问诊桌" if t.empty else ("废汤瓮" if half else "净桶")))
		tile(v,goal.x-16,goal.y-13,"桌" if t.empty else "足",TEAL,"approach")
	for dir in DIR:
		var pt: Vector2i=pos+DIR[dir]
		if not can_walk(pt):
			continue
		# The destination already owns one action. Reuse it for the arrow key
		# as well so that every hidden action has a clickable cell.
		if pt==goal:
			link_key(v,dir,"approach")
			continue
		link_key(v,dir,dir)
		add(v,dir,"向%s一步"%ARROW[dir],{"hidden":true})
		tile(v,pt.x-16,pt.y-13,ARROW[dir],ICE,dir)
	tile(v,pos.x-16,pos.y-13,"我")
	add(v,"cancel","放下碗，重新打算",{"tip":cost(s,q,t.dose)})
	return v

func can_walk(pt: Vector2i) -> bool:
	return pt.x>=17 and pt.x<=20 and pt.y>=14 and pt.y<=17 and pt not in [Vector2i(19,15),Vector2i(20,17)]

func walk_to(t: Dictionary, goal: Vector2i) -> void:
	# The screen has a continuous aisle on x=18. Walk each grid edge, even
	# with the destination shortcut, instead of stepping through the crock.
	var pos:=Vector2i(t.bx,t.by)
	for target in [Vector2i(18,pos.y),Vector2i(18,goal.y),goal]:
		while pos!=target:
			var next: Vector2i=pos+(target-pos).sign()
			if not can_walk(next):
				# From the isolated side of the jar, first step one row south.
				next=pos+Vector2i.DOWN
				if not can_walk(next):
					return
				t["bx"]=next.x
				t["by"]=next.y
				walk_to(t,goal)
				return
			pos=next
	t["bx"]=pos.x
	t["by"]=pos.y

func present(s: Dictionary,q: Dictionary) -> Dictionary:
	var t: Dictionary=q.today
	match q.phase:
		"r.choose": return offer(s,q)
		"r.inspect":
			return page(q,"J","腕脉与药印",ME,
				"药印到六，腕上亮一圈。到十，铜铃响后还会多一声。体质越好，夜里越能屏息。\n全喝　体质 +2　药印 +2\n弃半　体质 +1　药印 +1\n催吐　体质 −1　药印 −2",
				{"back":"端起碗"},{"status":"今夜可屏息 %d 次 · 交碗后重算" % breath_limit(q),"remote":true})
		"r.plan":
			var destination: String={"full":"不挪一步，坐在师父面前饮尽。","half":"喝到碗纹中线，从屏风旁绕到废汤瓮。","purge":"先强咽下去，再去屏后的净桶。"}[t.dose]
			var warning: String="此举将使怀疑满百，立即触发提前夺舍！" if preview(s,q,t.dose)[2]==100 else ""
			return page(q,"J",LABEL[t.dose]+" · 落碗之前",ME,destination+"\n"+cost(s,q,t.dose)+"\n"+warning,
				{"prepare":{"full":"饮尽，查看碗底","half":"饮到中线，绕向屏风","purge":"强咽，避到桶边"}[t.dose],"cancel":"先不喝，换个法子"},
				{"cast":[SHI],"cue":"！" if warning!="" else "……","goal":"确认喝法，交碗前仍可改选"})
		"r.path": return path_view(s,q,t)
		"r.submit":
			var lethal: bool = preview(s,q,t.dose)[2]==100
			var yes: String="执意交碗 · 怀疑满百" if lethal else "交还空碗，伸手搭脉"
			return page(q,"J","还碗 · "+LABEL[t.dose],SHI,
				("「碗是见底了。手伸过来，为师搭个脉。」" if q.day==1 else "唐明伟伸出戴黑手套的左手。")+"\n"+cost(s,q,t.dose)+("\n这一步会死。解毒散不能减怀疑。" if lethal else ""),
				{"cancel":"先收回手，重新决定","submit":yes} if lethal else {"submit":yes,"cancel":"收回手，重新决定"},
				{"goal":"交碗后不能换喝法","cue":"！" if lethal else "……","cast":[SHI]})
		"r.reply":
			var msg: String=RESPONSE[t.dose]
			if q.day==7 and t.dose=="full": msg="嗯，气血沉下去了。碗搁架子上。"
			if t.old_s<=50 and s.VAR_SUSPICION>50: msg+=" 把另一只手也伸过来。"
			if t.old_s<=80 and s.VAR_SUSPICION>80: msg+=" 明儿敲门，我只敲一回。"
			if q.day==1: msg+="\n瞒得过他的眼睛，可瞒不过他搭脉这几根指头……"
			if q.mark>=10: msg+="\n两圈脉纹叠在腕上，铃响后，耳边又是一声闷响。"
			elif q.mark>=6: msg+="\n腕上浮出一圈暗绿的纹路。"
			return page(q,"J","竹签入筒",SHI,msg,{"leave":"收回手，退下"},{"status":dose_status(s,q),"fx":"毒" if q.mark>=6 else "晨","cue":"……" if s.VAR_SUSPICION>50 else ""})
		"r.powder":
			return page(q,"J","一包解毒散",ME,
				"那家伙嘴上嫌弃，包药的油纸倒严严实实给我折了三层。\n药印 %d → %d。体质与怀疑不变。若留下，便只作纪念。"%[q.mark,maxi(q.mark-4,0)],
				{"use":"拆包，用解毒散","save":"不拆，缝进衣角"},{"goal":"只此一次，决定如何处置药包","remote":true})
	return {}

func act(s: Dictionary,q: Dictionary,id: String) -> void:
	var t: Dictionary=q.today
	if id in ["cancel","back"]:
		q.phase="r.choose"
		return
	match q.phase:
		"r.choose":
			if id=="inspect":
				q.phase="r.inspect"
			else:
				t["dose"]=id
				q.phase="r.plan"
		"r.plan":
			t["bx"]=17
			t["by"]=14
			t["empty"]=t.dose=="full"
			q.phase="r.submit" if t.empty else "r.path"
		"r.path":
			if DIR.has(id):
				t["bx"]+=DIR[id].x
				t["by"]+=DIR[id].y
			elif id=="approach":
				walk_to(t,DESK if t.empty else (CROCK if t.dose=="half" else BUCKET))
			elif id=="dispose":
				t["empty"]=true
				s.note="瓮壁留下半圈青渍。" if t.dose=="half" else "扶着墙，好不容易直起身来。"
			elif id=="return":
				q.phase="r.submit"
		"r.submit":
			var v:=preview(s,q,t.dose)
			t["old_s"]=s.VAR_SUSPICION
			q.body=v[0]
			q.mark=v[1]
			if not raise_suspicion(s,q,DELTA[t.dose][2],"第%s碗·%s"%[DIG[q.day],LABEL[t.dose]],"J"):
				return
			q.doses.append(t.dose)
			record_day(q,"A04")
			q.phase="r.reply"
		"r.reply":
			if q.day==7:
				q.phase="r.powder"
			else:
				afternoon(q)
		"r.powder":
			q["powder"]=false
			q["used_powder"]=id=="use"
			if q.used_powder:
				q.mark=maxi(0,q.mark-4)
				s.facts["解毒散折纸"]=true
				s.note="油纸重新折好。药印降至 %d。"%q.mark
			else:
				s.facts["未拆的解毒散"]=true
				s.note="药包缝进衣角，紧挨着汇票。"
			afternoon(q)

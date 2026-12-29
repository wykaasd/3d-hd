extends RefCounted
const C=preload("res://pixel/chronicle.gd")
const INK=Color("141d2c")
const DEEP=Color("101725")
const SEA=Color("24414a")
const WOOD=Color("64322d")
const LINE=Color("c38a50")
const GOLD=Color("ffd787")
const JADE=Color("8ef0c4")
const WHITE=Color("fff0cf")
const SILK=Color("f4dfae")
const STAMP=Color("b33b29")
const MUTED=Color("b0bfae")
const TRACK=Rect2(22,20,370,97)
const MOVE_HINT=Rect2(25,641,308,51)
const PROMPT=Rect2(433,597,414,63)
const SHEET=Rect2(155,67,970,591)
const ECHO_BUTTON=Rect2(595,529,442,62)
const AUTO=Rect2(335,636,132,42)
const CLEAN=Rect2(467,636,100,42)
const SKIP=Rect2(835,636,133,42)
const SCREEN=Rect2(0,0,1280,720)
const FONT_NAMES=["KaiTi","STKaiti","Microsoft YaHei","SimSun"]
var g
var font=SystemFont.new()
var title=SystemFont.new()
var ui=SystemFont.new()
const People=preload("res://xianxia/people.gd")
var t=0.
var dark=Color("101d29eb")

func setup(host):
	g=host
	font.font_names=PackedStringArray(FONT_NAMES)
	title.font_names=PackedStringArray(["STXingkai","STXinwei","KaiTi","SimSun"])
	ui.font_names=PackedStringArray(["Microsoft YaHei","SimHei","SimSun"])

func label(s,x,y,px,k=WHITE,w=0,center=false,f=null):
	if not f:f=font
	var wide=f.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
	if w>0 and wide>w:px=maxi(13,floori(px*w/wide))
	g.draw_string(f,Vector2(roundf(x),roundf(y)),s,HORIZONTAL_ALIGNMENT_CENTER if center else HORIZONTAL_ALIGNMENT_LEFT,w if w else -1,px,k)

func box(r,k):
	g.draw_rect(r,k)
func border(r,k,n=2):
	g.draw_rect(r,k,false,n)
func pad(r,k,n):
	box(Rect2(r.position.x+n,r.position.y,r.size.x-2*n,r.size.y),k)
	for j in n/2:
		box(Rect2(r.position.x+n-2-2*j,r.position.y+2+j*2,r.size.x-2*n+4+j*4,r.size.y-4-j*4),k)
func frame(r,k=Color("131e2ef7"),edge=LINE):
	pad(Rect2(r.position+Vector2(0,5),r.size),Color("09152482"),8)
	pad(r,DEEP,9)
	pad(r.grow(-2),edge,8)
	pad(r.grow(-4),INK,6)
	pad(r.grow(-6),k,6)
	for p in [r.position+Vector2(8,8),r.end-Vector2(11,11),Vector2(r.end.x-11,r.position.y+8),Vector2(r.position.x+8,r.end.y-11)]:
		box(Rect2(p,Vector2(4,4)),GOLD)
func wash(r,c1,c2,h=true):
	var a=r.position
	var b=r.end
	g.draw_polygon(PackedVector2Array([a,Vector2(b.x,a.y),b,Vector2(a.x,b.y)]),PackedColorArray([c1,c2 if h else c1,c2,c1 if h else c2]))
func diamond(p,v,k):
	g.draw_colored_polygon(PackedVector2Array([p-Vector2(v,0),p-Vector2(0,v),p+Vector2(v,0),p+Vector2(0,v)]),k)
func rule(x,y,w,k=LINE):
	box(Rect2(x,y,w,2),k)
	for xx in [x,x+w]:diamond(Vector2(xx,y+1),5,k)
func seal(word,x,y):
	var height=word.length()*25+15
	pad(Rect2(x,y,37,height),STAMP,4)
	border(Rect2(x+3,y+3,31,height-6),Color("f8b474"),1)
	for j in word.length():label(word[j],x,y+28+25*j,21,WHITE,37,true)
func badge(s,x,y,w=32):
	pad(Rect2(x,y,w,29),Color("65503b"),4)
	pad(Rect2(x,y,w,26),Color("fae3ab"),4)
	label(s,x,y+20,16,INK,w,true,ui)
func button(m,i):
	match m:
		"title":return Rect2(117,254+i*69,329,57)
		"new","load":return Rect2(297,179+107*i,686,85) if i<3 else Rect2(492,525,296,58)
		"pause":return Rect2(467,202+69*i,346,56)
		"album":return Rect2(222,177+i*84,290,68)
		"choose","replace","knock":return Rect2(272+380*i,563,358,65)
	return Rect2()
func corner(i):return Rect2(924+i*82,24,82,76)

func hovered(r:Rect2)->bool:
	return "pointing" in g and r.has_point(g.pointing.cursor)
func map_rect():
	var size=g.paths[g.land].bounds
	var s=minf(842./size.x,402./size.y)
	return Rect2((Vector2(640,359)-size*s/2.).round(),(size*s).round())

func gate_rect(point):
	var r=map_rect()
	var q=r.position+point*r.size/g.paths[g.land].bounds
	var x=clampf(q.x-78.,170.,950.)
	var y=q.y+13. if q.y<192. else q.y-50.
	return Rect2(x,y,156,37)
func option(i,s,small=false):
	var r=button(g.mode,i)
	var hot=g.index==i
	frame(r,Color("275751") if hot else dark,GOLD if hot else Color("846643"))
	if hot:
		var p=r.get_center()
		var j=6.+2.*sin(t*5.)
		for side in [-1,1]:diamond(p+Vector2(side*(r.size.x/2.-21.-j),0),6.,GOLD)
	label(s,r.position.x+29,r.get_center().y+9,23 if small else 26,GOLD if hot else WHITE,r.size.x-58,true)

func lines(words,n):
	var out=[]
	var s=""
	for ch in words:
		if s.length()>=n and not ch in "……。！？，”、」）":
			out.append(s)
			s=""
		s+=ch
	out.append(s)
	return out
func paragraph(words,x,y,width,px,k=WHITE,line_gap=8,limit=0):
	var rows=lines(words,floori(width/float(px))-1)
	for i in rows.size():
		if limit and i>=limit:break
		label(rows[i],x,y+i*(px+line_gap),px,k,width)
	return rows.size()
func stamp_title():
	wash(Rect2(0,0,742,720),Color("061627d9"),Color("13243700"))
	wash(Rect2(0,485,1280,235),Color("101d2900"),Color("0b1324b8"),false)
	for q in [Vector2(5,6),Vector2(2,3),Vector2.ZERO]:
		label("青溪初晓",65+q.x,170+q.y,116,WHITE if q==Vector2.ZERO else Color("302332"),453,true,title)
	seal("归潮",516,84)
	rule(133,211,292,GOLD)
	box(Rect2(194,186,174,44),Color("233a44"))
	label("归   潮   篇",194,218,23,GOLD,174,true)
	var titles=["开始游戏","继续旅程","读取存档","声音　"+("关" if g.muted else "开"),"返回青溪初晓"]
	for i in 5:option(i,titles[i])
	label("↑ ↓ 选择　　E 确认　　F 全屏",59,673,18,WHITE,453,true,ui)
func slots():
	box(SCREEN,Color("091722a1"))
	frame(SHEET)
	seal("行旅",237,97)
	label("选择新旅程" if g.mode=="new" else "读取存档",300,145,39,GOLD)
	label("归潮篇  ·  独立存档",744,139,20,JADE,274,true)
	for i in 3:
		var rect=button(g.mode,i)
		var d=g.snapshots[i]
		var q=rect.position
		frame(rect,SEA if g.index==i else INK,GOLD if g.index==i else LINE)
		label("0%d"%(i+1),q.x+30,q.y+53,31,GOLD)
		if d:
			var s=int(d.step)
			var story=("第一章" if s<9 else "第二章")+"　·　"+C.STEPS[s]
			if s==16:
				var dest=d.get("voyage",{})
				story="全篇已毕　·　山河游历" if dest.get("done",false) else g.voyage.label_for(dest.get("event",""))
			label(story,q.x+110,q.y+39,25,WHITE,452)
			var version="　/　旧档续玩" if not d.has("voyage") else "　/　%d 分钟"%int(d.voyage.get("hours",0.)/60.)
			label(C.NAMES[int(d.land)]+"　/　回音 %d / 5"%g.number_of(int(d.heard))+version,q.x+111,q.y+66,17,MUTED)
			if i==g.latest:label("最近",q.x+569,q.y+48,21,JADE)
		else:label("空白存档" if d==null else "进度无法读取",q.x+110,q.y+51,23,MUTED)
	option(3,"返回")
	label("在章节推进、切换地图与暂停时自动保存",245,622,19,MUTED,790,true)
func icons():
	var group=Rect2(corner(0).position,Vector2(328,76))
	pad(group,Color("0c1b27e8"),6)
	for i in 4:
		var q=corner(i).position
		var focus=hovered(corner(i))
		if focus:pad(corner(i).grow(-3),SEA,4)
		if i:box(Rect2(q.x,q.y+14,1,48),Color("d3ac6766"))
		var p=q+Vector2(41,24)
		if i==3:
			for k in [-1,0,1]:box(Rect2(p+Vector2(-12,k*7),Vector2(25,3)),GOLD)
		else:
			g.view.item([5,10,2][i],p,34)
		var tint=JADE if focus else MUTED if i==2 and g.step<8 else WHITE
		label(["M 地图","K 手记","U 听山","暂停"][i],q.x+4,q.y+61,16,tint,74,true,ui)

func prompt_rect(obj):
	if not obj:return Rect2()
	var w=clampf(135+obj[1].length()*23.,227.,404.)
	return Rect2(640.-w*.5,601,w,57)

func hud():
	frame(TRACK,SEA if hovered(TRACK) else dark,GOLD if hovered(TRACK) else LINE)
	var id=0 if g.step<4 else 1 if g.step<8 else 2 if g.step<10 else 3 if g.step<13 else 4
	if id==0:id=6 if g.step<=2 else 0
	g.view.item(id,Vector2(66,67),66)
	label(g.title_line()+"　·　"+C.NAMES[g.land],107,54,18,GOLD,182)
	label("点击停步" if g.road else "点击前往" if g.goal() else "看手记",292,53,15,JADE,80,true,ui)
	label(g.quest(),106,94,26,WHITE,268)
	icons()
	var place=MOVE_HINT
	pad(place,dark,6)
	badge("Tab",37,652,46)
	label("停步" if g.road else "循路" if g.goal() else "手记",94,675,20,WHITE)
	badge("Shift",158,652,56)
	label("跑步",226,675,20,WHITE)
	var obj=g.nearby()
	if obj and not g.road:
		var r=prompt_rect(obj)
		var w=r.size.x
		frame(r,SEA if hovered(r) else Color("1b2c38f7"),GOLD)
		badge("E",r.position.x+20,616)
		label(obj[1],r.position.x+65,638,23,WHITE,w-78,true)
	elif g.step<=4 and not g.road:
		pad(Rect2(437,640,406,52),Color("0d1a28dd"),6)
		label("左键点人或物品，自动走近并互动",439,674,20,WHITE,402,true,ui)
	if g.listening>=0:
		var tar=g.goal()
		if tar:
			var d=tar[0]-g.pos
			var u=d.normalized()
			var p=Vector2(497,60)
			frame(Rect2(452,28,371,64),dark,JADE)
			g.draw_arc(p,21,0.,TAU,40,GOLD,2.)
			g.draw_colored_polygon(PackedVector2Array([p+u*17.,p-u*8.+u.orthogonal()*7.,p-u*3.,p-u*8.-u.orthogonal()*7.]),JADE)
			var s="听铃" if g.listening==5 else "听山"
			label(s+"　·　"+str(ceili(d.length()/8.))+" 步　　U 收起",534,68,21,JADE)
	if g.banner>0. and not g.road and not g.display>0:
		var a=clampf(g.banner*2.,0,1)
		wash(Rect2(426,133,215,57),Color(INK,0.),Color(INK,.93*a))
		wash(Rect2(641,133,215,57),Color(INK,.93*a),Color(INK,0.))
		label(C.NAMES[g.land],442,174,33,Color(WHITE,a),396,true,title)


func portrait(id,x,y,size,speaker=""):
	People.portrait(g,id,speaker,Rect2(x,y,size,size))

func dialogue():
	if g.clean:return
	var phrase=g.lines[g.page]
	var name=phrase[0]
	var s=phrase[1]
	var id=People.number(-1,name)
	wash(Rect2(0,367,1280,353),Color(DEEP,0.),Color(DEEP,.91),false)
	frame(Rect2(59,490,1162,199),Color("111f2ef7"),GOLD)
	if id>0:
		portrait(-1,61+roundf((smoothstep(0.,.26,g.line_time)-1.)*12.),417,264,name)
	else:
		var icon={"回音璧":2,"玉中人声":2,"栈道下":2,"望山亭":4,"量灵台":9,"山中":1,"青溪村":7}
		g.view.item(icon.get(name,5),Vector2(188,562),143)
	frame(Rect2(323,460,221,57),Color("245049"),GOLD)
	label(name,342,498,26,GOLD,183,true)
	var rows=lines(s,29)
	for i in rows.size():
		label(rows[i],342,561+i*42,28,WHITE,832)
	label("%02d / %02d"%[g.page+1,g.lines.size()],1075,529,17,GOLD,108,true,ui)
	if g.automatic:box(Rect2(328,672,812*minf(1.,g.line_time/maxf(3.15,1.46+.14*s.length())),2),JADE)
	label("A  "+("自动阅读中" if g.automatic else "自动阅读"),342,663,17,JADE if g.automatic else MUTED,120,false,ui)
	label("H  净屏",478,663,17,MUTED,80,false,ui)
	label("Esc  略过本段",848,663,17,SILK,114,false,ui)
	label("E  /  点击继续",992,663,17,SILK,150,false,ui)
	diamond(Vector2(1164,655+sin(t*4.)*3.),7,JADE)

func options():
	var k=g.mode=="knock"
	var replace=g.mode=="replace"
	if replace:box(SCREEN,Color("10152b8a"))
	frame(Rect2(181,420,918,264),dark)
	if k:
		label("隔山叩玉",0,463,30,GOLD,1280,true)
		for i in 3:
			var p=Vector2(552+88*i,512)
			g.draw_arc(p,21,0,TAU,40,LINE,2.)
			var entered=i<g.knocks.size()
			var demo=g.cue>0 and g.cue-1==i and not g.knocks and not g.failed and g.age<[.83,1.41,2.9][i]
			if entered or demo:
				var col=JADE if entered else GOLD
				if demo:g.draw_arc(p,27,0,TAU,40,GOLD,1.)
				if g.knocks[i] if entered else i==2:box(Rect2(p-Vector2(12,3),Vector2(24,6)),col)
				else:diamond(p,6,col)
		label("再试试爹教的两短一长　　R 重听" if g.failed else "按 1 和 2 回应敲门声　　R 重听",200,663,19,WHITE,880,true,ui)
	else:
		var q="覆盖归潮篇存档 %d？"%(g.number+1) if replace else {"ride":"药队要回青溪村了，捎你一程？","dry":"陪娘晒完药，等问仙塔放榜？","answer":"笑声还没停。阿禾朝小竹挪了半步。"}.get(g.after,g.task.get("task",""))
		label(q,221,514,29,WHITE,838,true)
		label("1 / 2 选择　　 方向键切换　　 E 确认",198,663,18,MUTED,884,true,ui)
	var opts=["短叩","长叩"] if k else ["取消","确认覆盖"] if replace else g.options()
	for i in 2:option(i,str(i+1)+"　"+opts[i],true)

func trial():
	var center=Vector2(960,326)
	wash(Rect2(585,0,695,720),Color(DEEP,0.),Color(DEEP,.87))
	g.draw_circle(center,216,Color("111f2def"))
	for r in [173,181,204,215]:g.draw_arc(center,r,0,TAU,120,GOLD if r==204 else LINE,2.)
	for i in 60:
		var d=Vector2.from_angle(TAU*i/60.)
		g.draw_line(center+186.*d,center+(201. if i%5==0 else 194.)*d,GOLD,3. if i%5==0 else 1.)
	for j in 3:
		var p=Vector2(895+65*j,67)
		diamond(p,17,LINE)
		diamond(p,13,JADE if j<g.hits and g.rhythm not in ["drain","verdict"] else INK)
	var name=["引气","聚气","定息"][g.round_id]
	var s="金针走到亮处，按 E 或点击"
	var timing=g.rhythm in ["aim","lock"]
	if timing:
		var a=g.arc_center()
		g.draw_arc(center,155,a-.48,a+.48,32,JADE,24.)
		g.draw_arc(center,155,a-.32,a+.32,32,WHITE,8.)
		var q=center+Vector2.from_angle(g.needle())*155
		g.draw_line(center.direction_to(q)*101+center,q,GOLD,5.)
		diamond(q,12,GOLD)
		diamond(q,6,WHITE)
		if g.rhythm=="lock":s="气息合准" if g.hit else "偏了一息"
	elif g.rhythm=="drain":
		name="逆行"
		s="秤在往回走……"
		for j in 3:
			var rad=fposmod(1.-g.timer*.84+j*.333,1.)
			g.draw_arc(center,rad*169,0,TAU,72,Color(JADE,rad),3.)
	else:
		name="零刻"
		s="灵力归零　·　丑字第七"
		seal("丑七",1060,368)
	g.draw_arc(center,97,0,TAU,72,Color("b38b55"),1.)
	label("问 仙 塔",850,279,21,JADE,220,true)
	label(name,825,357,64,GOLD,270,true,title)
	frame(Rect2(757,560 if timing else 555,408,121 if timing else 81),dark,LINE)
	label(s,709,606,25,WHITE,509,true)
	if timing:label("Esc　请执事引气",744,651,18,MUTED,440,true)
func chapter():
	var end=g.step==16
	wash(Rect2(0,0,863,720),Color(DEEP,.97),Color(DEEP,0.))
	wash(Rect2(0,407,1280,313),Color(DEEP,0.),Color(DEEP,.94),false)
	seal("卷二" if end else "卷一",80,139)
	label("第 二 章　·　终" if end else "第 一 章　·　完",150,185,26,GOLD)
	rule(151,212,273)
	label(C.CHAPTER[int(end)],73,309,76,WHITE,515,false,title)
	label("爹回来了，快回家！" if end else "三日后　·　青溪村",86,414,29,JADE)
	label((("笑过春风" if g.reply==0 else "替人撑伞")+"　·　三息合准 %d / 3"%g.hits) if end else "第二章　秤不出的少年",86,476,26,GOLD)
	label("山河五声　%d / 5"%g.number_of(g.heard) if end else "问仙塔的钟声越过了秋收路。",86,526,21,WHITE)
	rule(87,585,381)
	diamond(Vector2(99+sin(t*4.)*5.,642),8,GOLD)
	label("E　进入第三章" if end else "E　进入第二章",127,650,23,WHITE)
func drying():
	box(Rect2(0,0,1280,68),Color("101d2bf5"))
	box(Rect2(0,559,1280,161),Color("101d2bf5"))
	var data=C.DRY[g.index]
	label(data[0],48,43,25,GOLD)
	label("E　下一日　　 Esc　跳过",926,42,18,WHITE,316,true,ui)
	label(data[1]+"　·　"+data[2],90,634,27,WHITE,1100,true)
	for i in 3:
		box(Rect2(493+i*101,676,92,4),LINE)
		var progress=1. if i<g.index else minf(1.,g.age/4.85) if i==g.index else 0.
		box(Rect2(493+i*101,676,92*progress,4),JADE)
func skipping():
	var top="青溪桥　·　第六块石头"
	wash(Rect2(0,0,1280,145),Color(DEEP,.92),Color(DEEP,0.),false)
	label(top,48,58,25,GOLD)
	label("最好　%d 下"%g.best,48,94,20,WHITE)
	label("Esc　离开",1057,55,18,WHITE)
	for i in 6:
		var p=Vector2(507+i*52,67)
		diamond(p,17,DEEP)
		diamond(p,12,JADE if g.bounce_count>i else LINE)
	wash(Rect2(0,508,1280,212),Color(DEEP,0.),Color(DEEP,.98),false)
	var s=""
	if g.rhythm=="aim":
		for band in [[1.,INK],[.94,LINE],[.56,GOLD],[.163,JADE]]:
			box(Rect2(640-310*band[0],596,620*band[0],17),band[1])
		var p=Vector2(640+sin(g.timer*2.13-PI*.5)*310.,605.)
		diamond(p,19,INK)
		diamond(p,15,WHITE)
		s="白点走到青色正中时，按 E 抛出石子"
	elif g.rhythm=="result":
		label("六下！爹，先记我赢一场。" if g.quota==6 else "石子跳了 %d 下。"%g.quota,0,614,27,GOLD,1280,true)
		s="E　再来一次　　 Esc　收手"
	label(s,0,669,22,WHITE,1280,true)

func book():
	box(SCREEN,Color("0615229e"))
	frame(SHEET)
	seal("阿禾",216,112)
	label("行山手记",281,159,43,GOLD,405,false,title)
	label(g.voyage.chapters[int(g.voyage.active.chapter)-3] if g.step==16 and g.voyage.active else "一封家书" if g.step==16 else C.CHAPTER[g.chapter()],744,153,27,WHITE,306,true)
	rule(211,200,850)
	label("眼下　·　"+g.quest(),221,258,28,JADE,761)
	var clue=C.HINTS[g.step]
	var ev=g.current()
	if ev:
		var site=g.voyage.places[ev.site]
		clue=C.NAMES[site[0]]+" · "+site[2]+"　"+ev.get("hint","")
	elif g.step==16:clue="寄出的家书已随云雁远去。按 Q 查看尚未完成的托付。"
	paragraph(clue,223,309,798,23,WHITE,12,2)
	var bag=[]
	if g.step<2:bag.append([6,"粥"])
	if g.step>=4:bag.append([0,"药篓"])
	if g.herbs and g.step<=8:bag.append([1,"照夜兰 ×%d"%g.number_of(g.herbs)])
	if g.step>=8:bag.append([2,"回音璧"])
	if g.step>=11:bag.append([9,"丑字签"])
	if g.step==12:bag.append([3,"铜铃"])
	if g.step>=15:bag.append([4,"白帕"])
	if g.heard==31:bag.append([11,"扁石"])
	for i in bag.size():
		var p=Vector2(276+i*125,421)
		frame(Rect2(p-Vector2(46,42),Vector2(92,82)),SEA)
		g.view.item(bag[i][0],p,72)
		label(bag[i][1],p.x-70,p.y+71,19,WHITE,140,true)
	if g.step>=8:
		frame(ECHO_BUTTON,SEA,GOLD)
		label("U　山河五声　%d / 5"%g.number_of(g.heard),595,569,25,GOLD,442,true)
	if g.step>=15:
		label(("笑过春风" if g.reply==0 else "替人撑伞")+"　·　合准 %d / 3"%g.hits,222,567,22,JADE)
	else:label("药师家书　·　初秋",222,567,21,MUTED)
	label("K  /  Esc　合上手记",0,694,19,WHITE,1280,true,ui)
func album():
	box(SCREEN,Color("061522a8"))
	frame(SHEET)
	label("回音璧　·　山河五声",224,139,36,GOLD)
	label("%d / 5　已录"%g.number_of(g.heard),892,137,21,JADE)
	for i in 5:
		option(i,C.ECHO_PLACES[i],true)
		if g.heard&(1<<i):diamond(Vector2(461,210+84*i),5,JADE)
	var k=g.index
	var done=g.heard&(1<<k)
	var travel=g.step==16 and g.heard==31
	if done:
		label("「 "+C.TITLES[k]+" 」",551,216,29,GOLD,526,true)
		var y=271
		for row in C.MEMORIES[k]:
			y+=paragraph(row[1],569,y,496,21,WHITE,6)*27+18
	else:
		g.view.item(2,Vector2(815,295+sin(t*3.)*5.),149)
		label(C.CLUES[k],557,442,21,SILK,503,true)
	frame(ECHO_BUTTON,SEA,GOLD)
	label("E　循声归来" if travel else "E　回听" if done else "E　循声前往",595,568,24,GOLD,442,true)
	var hint="已收齐　·　回青溪桥试试打水漂" if travel else "收齐五声并通关后可循声往返"
	if travel and g.best>0:hint="青溪桥打水漂　·　最好 %d 下"%g.best
	label(hint,200,630,19,JADE,880,true)
	label("↑ ↓　选择地点　　 空格　回听　　 Esc　合上",0,696,19,WHITE,1280,true,ui)
func atlas():
	box(SCREEN,Color("081522aa"))
	frame(SHEET)
	var r=map_rect()
	label(C.NAMES[g.land]+"　·　舆图",217,129,31,GOLD)
	label("点击地图行走　　M 合上",715,126,20,MUTED,345,true)
	border(r.grow(3),GOLD,2)
	g.draw_texture_rect(g.maps[g.land],r,false)
	var ratio=r.size/g.paths[g.land].bounds
	var point=r.position+g.pos*ratio
	g.draw_circle(point,11.,INK)
	g.draw_circle(point,6.,JADE)
	var obj=g.goal()
	if obj:
		var q=r.position+obj[0]*ratio
		diamond(q,12.,INK)
		diamond(q,8.,GOLD)
	for ex in C.EXITS[g.land]:
		if ex[2]==4 and not g.voyage.state.flags.has("airborne"):continue
		var tag=gate_rect(ex[0])
		var p=tag.position
		pad(tag,dark,4)
		label(ex[1],p.x,p.y+26,19,SILK,156,true)
	label("青点　阿禾　　 金标　当前目标",210,612,20,WHITE,862,true)
func paint():
	t=g.clock
	match g.mode:
		"title":stamp_title()
		"new","load":slots()
		"walk":
			if not g.clean:hud()
		"book":book()
		"album":album()
		"atlas":atlas()
		"talk":dialogue()
		"knock","replace","choose":options()
		"trial":trial()
		"skip":skipping()
		"chapter":chapter()
		"drying":drying()
		"pause":
			box(SCREEN,Color("0815259b"))
			frame(Rect2(400,80,480,554))
			label("暂　歇",400,163,40,GOLD,480,true,title)
			var opts=["继续游历","保存进度","声音　"+("关" if g.muted else "开"),"切换全屏","保存并回到标题"]
			for i in 5:option(i,opts[i],true)
			if g.view.has_method("frame_scene"):
				label("滚轮 缩放　　0 复位　　V 景深　　H 净屏",420,589,17,MUTED,440,true,ui)
			else:
				label("WASD 行走　　Shift 跑步　　H 隐藏界面",420,589,17,MUTED,440,true,ui)
	if g.display>0. and g.mode in ["walk","pause","title","load","new"]:
		var y=136 if g.mode=="walk" else 623
		if g.mode=="pause":y=51
		var w=clampf(68.+g.notice.length()*22.,256.,824.)
		pad(Rect2(640-w/2.,y-31,w,47),Color("101b29ed"),6)
		label(g.notice,641-w/2.,y,21,WHITE,w,true)

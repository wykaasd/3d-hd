extends "res://pixel/panels.gd"
const J=preload("res://river/route.gd")
const BAG=Rect2(212,596,228,44)
const UNTRACK=Rect2(26,225,228,40)
var flight=preload("res://river/battle/flight.gd").new()

func field_button(i):
	return Rect2(24+i*122,122,122,42)

func retry_box(i):
	return Rect2(393,305+i*77,494,62)

func hud():
	super()
	if g.land==2:g.houses.signs(self)
	if g.lookout.available():
		pad(Rect2(220,179,153,39),dark,4)
		label("Y   远眺",220,205,18,SILK,153,true,ui)
	g.village.prompt()
	pad(Rect2(24,122,366,42),Color("101d29dc"),5)
	for i in 3:
		var r=field_button(i)
		if hovered(r):pad(r.grow(-2),SEA,4)
		if i:box(Rect2(r.position.x,132,1,22),Color("d3ac6777"))
		label(["J  行囊","Q  托付","T  "+("夜晚" if g.voyage.state.night else "白昼")][i],r.position.x,r.position.y+28,17,JADE if i==2 else SILK,r.size.x,true,ui)
	if g.tracking>=0:
		pad(UNTRACK,dark,5)
		label("G　切回主线",26,UNTRACK.position.y+27,18,JADE,228,true,ui)

func book():
	super()
	pad(BAG,SEA,5)
	label("J　行囊与修为",BAG.position.x,625,19,GOLD,BAG.size.x,true)

func map_rect():
	if g.land==2:return g.streets.AREA
	return super()

func gate_rect(point):
	if g.land==2:
		var v=g.streets.marker(point)
		return Rect2(v.x-20.,v.y+4.,107,30)
	return super(point)

func atlas():
	if g.land==2:
		g.streets.chart(self)
		return
	super()
	var r=map_rect()
	for obj in g.objects():
		var loot=obj[2].begins_with("loot")
		var errand=obj[2].begins_with("jobside")
		var vista=obj[2].begins_with("vista")
		var ferry=obj[2].begins_with("skiff")
		if not loot and not errand and not vista and not ferry:continue
		var pt=r.position+obj[0]*r.size/g.paths[g.land].bounds
		if g.goal() and obj[0]==g.goal()[0]:continue
		diamond(pt,6.,DEEP)
		diamond(pt,4.,Color("ffd4a0") if loot else Color("ffa6b4") if vista else JADE if ferry else Color("92e0f8"))
	label("浅金 · 藏物     天青 · 托付     桃红 · 十二景     碧绿 · 渡口",204,645,16,MUTED,862,true)

func defeat():
	box(SCREEN,Color("04121fb4"))
	frame(Rect2(294,119,692,489),INK,GOLD)
	label("暂 避 锋 芒",300,212,48,GOLD,680,true,title)
	label("药囊与进度均已保留。先观察来招，再择破绽。",320,260,21,WHITE,640,true)
	for i in 3:
		var r=retry_box(i)
		frame(r,SEA if i==0 else INK,GOLD if i==0 else LINE)
		label(["1　再战一场","2　开启轻松模式再战","3　回到地图整备"][i],r.position.x,r.position.y+41,23,WHITE,r.size.x,true)
	label("E 重试　　 Esc 返回",296,569,18,MUTED,686,true,ui)

func transition_page():
	var v=g.voyage
	wash(Rect2(0,0,967,720),Color(DEEP,.96),Color(DEEP,0.))
	wash(Rect2(0,464,1280,256),Color(DEEP,0.),Color(DEEP,.82),false)
	seal("归潮",92,144)
	var n=int(v.active.chapter)
	label("第 "+J.CHAPTERS[n]+" 章",162,191,30,GOLD)
	rule(161,211,337)
	label(v.chapters[n-3],90,319,73,WHITE,610,false,title)
	label("此行  ·  "+v.active.task,98,408,26,JADE,570)
	label(g.reward_note,98,482,21,GOLD,531)
	label("E  /  点击启程",120,632,23,WHITE)
	diamond(Vector2(97+4*sin(t*3.),625),7,GOLD)

func end_scroll():
	var v=g.voyage
	var s=v.state
	var w=clampf(g.age*.64,0.,1.)
	wash(Rect2(0,0,1280,720),Color("07162aec"),Color("11253094"))
	wash(Rect2(0,470,1280,250),Color(DEEP,0.),Color(DEEP,.91),false)
	seal("终章",90,110)
	label("青 溪 初 晓　 /　 归 潮 篇",159,155,24,GOLD,421)
	rule(160,174,357)
	label("一封家书",77,299,89,WHITE,500,false,title)
	label("归雁门 · 云中信驿",98,366,28,JADE)
	label("玉中回音　"+("笑过春风" if g.reply==0 else "替人撑伞"),98,457,23,WHITE)
	label("随身所携　"+("溪边扁石" if s.flags.has("flat") else "一方粗布"),98,502,23,WHITE)
	label("最后一笔　"+("如实相告" if s.flags.has("truth") else "报平安") ,98,547,23,WHITE)
	var lift=47.*(1.-w)
	frame(Rect2(716,106+lift,455,454),Color("f3dfb5"),LINE)
	label("山 河 留 痕",744,179+lift,38,WOOD,395,true,title)
	rule(785,201+lift,313,WOOD)
	var rows=[["境界",J.RANKS[v.level()-1]],["历战","%d 场 · %d 合"%[s.battles,s.rounds]],["山河五声","%d / 5"%g.number_of(g.heard)],["托付","%d / 5"%v.completed()],["寻宝","%d / 12"%g.number_of(s.treasure)],["旅程","%d 分钟"%int(s.hours/60.)]]
	for i in rows.size():
		label(rows[i][0],790,252+43*i+lift,21,WOOD,126)
		label(rows[i][1],944,252+43*i+lift,22,INK,167,true)
	seal(s.stamp if s.stamp else "归雁",1112,457+lift)
	label("主线已完　·　E 继续游历",76,651,25,GOLD,547)
	label("《青溪初晓》　·　Godot Engine",664,650,17,MUTED,520,true,ui)

func paint():
	super()
	match g.mode:
		"vista","skiff":g.sights.draw(self)
		"lookout":g.lookout.paint(self)
		"garden":g.village.garden.draw()
		"neighbor":g.village.draw()
		"desk":g.desk.draw()
		"practice":g.practice.draw()
		"defeat":defeat()
		"leaf":transition_page()
		"credits":end_scroll()
		"passage":
			flight.draw(g,g.age)
			label("E　略过",1089,672,18,WHITE,138,true,ui)

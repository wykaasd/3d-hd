extends RefCounted
## The index in this list is the bit in the save file. Append new views at the end.
const BOOK=[
	[1,Vector2(672,162),"听泉龛","从溪桥沿北岸向上游走，找水瀑旁的石龛。",Vector4(551,26,16,38),Vector2(-17,-7)],
	[1,Vector2(530,624),"旧渡篷舟","沿菜地南边的田埂绕到枫林背后，顺木栈道走到水边。",Vector4(592,31,-15,28),Vector2(18,-26)],
	[2,Vector2(224,800),"西市板桥","唐记饼铺向南，穿过茶楼和花伞。木桥对面便是南市。",Vector4(595,25,17,29),Vector2(30,-34)],
	[2,Vector2(688,792),"月拱照水","从量灵台东南的石阶下去，登上河心最高的石拱桥。",Vector4(750,29,-17,31),Vector2(0,-38)],
	[2,Vector2(928,735),"帆影千灯","沿着北岸向东，在停靠高帆的货栈尽头看河灯。",Vector4(666,32,-12,34),Vector2(14,12)],
	[2,Vector2(1150,936),"风雨长廊","从镇东穿过三重飞檐下的廊桥，到南岸回望。",Vector4(607,33,-15,24),Vector2(-45,-81)],
	[3,Vector2(837,432),"湖心听松亭","循照枫湖狭长的栈道，去湖心看松影。",Vector4(591,29,13,37),Vector2(9,-24)],
	[3,Vector2(1002,246),"悬灯寺","沿湖东小径向北登石阶，寻找挑出崖壁的檐角。",Vector4(567,31,-16,36),Vector2(0,-22)],
	[3,Vector2(156,216),"古栎问山窟","翻过飞舟码头西北面的石径，古栎下藏着山窟。",Vector4(546,32,-11,30),Vector2(9,-16)],
	[3,Vector2(798,606),"放灯汀","从山口北上，在湖畔的汀步尽头停一停。",Vector4(644,27,10,34),Vector2(0,-30)],
	[4,Vector2(426,349),"石鲸浮云","从镇山钟绕向西北，去云海上等石鲸出水。",Vector4(602,25,17,49),Vector2(6,-26)],
	[4,Vector2(660,184),"天门星轨","沿中轴登上最后一段云阶，在星环前回望来路。",Vector4(644,23,-9,60),Vector2(0,-27)]
]
const DOCKS=[Vector2(432,715),Vector2(548,880)]
const PASSAGE=4.6
var g
var points=[]
var active=0
var fresh=false
var boarding=0
var crossing=0.

func setup(host):
	g=host
	for view in BOOK:points.append(g.paths[view[0]].safe(view[1]))

func visited(i):return bool(g.voyage.state.views&(1<<i))

func item(i):
	return [points[i],("重游" if visited(i) else "登临")+" · "+BOOK[i][2],"vista"+str(i)]

func objects(rows):
	if g.step<5:return
	for i in BOOK.size():
		if BOOK[i][0]==g.land:rows.append(item(i))
	if g.land==2:
		for i in 2:rows.append([DOCKS[i],"乘篷舟 · "+["渡到南市","渡回北街"][i],"skiff"+str(i)])

func enter(id):
	active=id
	fresh=not visited(id)
	g.set_mode("vista")
	g.mix.fx("jade" if fresh else "bell")
	if fresh:
		var s=g.voyage.state
		s.views|=1<<id
		s.xp+=5
		if s.views==(1<<BOOK.size())-1:
			s.tokens.append("十二景图卷")
			s.cash+=120
		g.save()

func count():return g.number_of(g.voyage.state.views)

func tick(dt):
	if g.land!=2 or g.mode=="skiff":return
	if g.pos.y<685.:crossing=move_toward(crossing,0.,dt*.43)
	elif g.pos.y>895.:crossing=move_toward(crossing,1.,dt*.43)
	elif g.pos.distance_to(DOCKS[0])<108.:crossing=move_toward(crossing,0.,dt*1.2)
	elif g.pos.distance_to(DOCKS[1])<108.:crossing=move_toward(crossing,1.,dt*1.2)

func direction():
	if g.mode!="skiff":return crossing
	var u=smoothstep(0.,PASSAGE,g.age)
	return u if boarding==0 else 1.-u

func boat():
	var u=direction()
	return Vector2(404.+112.*u-34.*sin(PI*u),763.+62.*u)

func embark(i):
	boarding=i
	g.set_mode("skiff")
	g.mix.fx("skim")

func moor():
	crossing=float(1-boarding)
	g.relocate(2,DOCKS[1-boarding])
	g.mix.fx("plop")
	if not g.save_error:g.toast("南市 · 旧码头" if boarding==0 else "北街 · 酒楼")

func draw(p):
	if g.clean:return
	var view=BOOK[active]
	var passage=g.mode=="skiff"
	var h=51. if passage else 68.
	p.box(Rect2(0,0,1280,h),Color("08141cf5"))
	p.box(Rect2(0,720-h,1280,h),Color("08141cf5"))
	p.label("清河渡   /   "+["往南市","往北街"][boarding] if passage else "山 河 十 二 景    /    "+g.C.NAMES[view[0]],55,h*.5+7,20,p.GOLD)
	p.label("E  靠岸" if passage else "T  日夜　 H  净屏　 E  返回",765,h*.5+7,18,p.SILK,460,true,p.ui)
	if passage:
		p.rule(460,694,360,p.MUTED)
		p.diamond(Vector2(460.+360.*minf(1.,g.age/PASSAGE),694),6,p.GOLD)
		return
	p.label(view[2],57,698,33,p.WHITE,350,false,p.title)
	var hint="修为 +5" if fresh else "故地重游"
	if fresh and count()==BOOK.size():hint="获得十二景图卷　铜钱 +120"
	p.label(hint+"　　已记 %d / 12"%count(),605,695,21,p.JADE,610,true)

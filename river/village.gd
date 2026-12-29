extends RefCounted
## Residents offer a different field action by day and night.
const RIVALS={
	"娘":"reed","周婆婆":"reed","石头":"reed","田叔":"kite","陌生少年":"stag",
	"林小竹":"kite","卫执事":"bell","小满":"reed","唐掌柜":"kite","货郎":"stag",
	"绣娘":"reed","围观的少年":"kite","宋婆婆":"shade","采药人":"stag"}
const PLOT=Vector2(1037,425)
const ACCEPT=Rect2(539,425,452,65)
const CLOSE=Rect2(541,506,448,51)
const SOCIAL=Rect2(916,597,310,58)
const FIELD=Rect2(1099,121,155,45)
var npc=[]
var cache=-1
var garden
var g
var p

func setup(game):
	g=game
	p=g.panel
	if ResourceLoader.exists("res://river/garden/plot.gd"):
		garden=load("res://river/garden/plot.gd").new()
		garden.setup(g)

func can_plant():
	return garden!=null and g.step>=5 and g.land<=1

func open_plot():
	if not can_plant():g.toast("过桥后可以在青溪村照看百草圃");return
	g.set_mode("garden")
	garden.open()

func nearby():
	if g.step<5 or g.mode!="walk" or g.road or g.clean:return []
	var dist=65.
	var closest=[]
	for row in g.C.CAST[g.land]:
		if not g.visible_npc(row) or not RIVALS.has(row[1]):continue
		var d=g.pos.distance_to(row[2])
		if d<dist and g.paths[g.land].line(g.pos,row[2]):
			closest=row
			dist=d
	return closest

func visit():
	npc=nearby()
	if not npc:g.toast("走到村民身旁，白天问路，入夜借影试心");return
	if g.voyage.state.night and g.step<8:
		g.toast("拾到回音璧后，夜间可借影试心")
		return
	cache=-1
	var dist=INF
	for i in g.secrets.size():
		var entry=g.secrets[i]
		if entry[0]==g.land and not g.voyage.state.treasure&(1<<i):
			var d=g.pos.distance_to(entry[1])
			if d<dist:
				dist=d
				cache=i
	g.set_mode("neighbor")
	g.mix.fx("page")

func accept():
	g.set_mode("walk")
	if g.voyage.state.night:
		var person=npc[1]
		var enemy=RIVALS[person]
		if g.voyage.state.neighbors.has(person):g.spar(enemy)
		else:
			var story=g.voyage.night_stories.get(person,{})
			g.begin_task({"id":"night_"+person,"neighbor":person,"kind":"battle","arg":enemy,"after":story.get("after",[])})
	elif cache>=0:
		for item in g.objects():
			if item[2]=="loot"+str(cache):
				g.pursue(item)
				return
	else:g.desk.open(1)

func prompt():
	var row=nearby()
	if row:
		p.frame(SOCIAL,p.INK,p.JADE)
		p.label("R　"+row[1]+(" · 借影试心" if g.voyage.state.night else " · 问路"),929,634,20,p.JADE,281,true)
	if can_plant():
		p.pad(FIELD,p.dark,6)
		p.label("B  百草圃",1099,150,18,p.SILK,155,true,p.ui)

func draw():
	var s=g.voyage.state
	var night=s.night
	p.box(p.SCREEN,Color("080f1dab"))
	p.frame(Rect2(210,154,860,423),Color("112334f8"),p.GOLD)
	p.People.artwork(g,npc[0],npc[1],Rect2(258,187,212,318))
	p.label(npc[1],236,530,26,p.GOLD,262,true)
	p.label("月下 · 借影试心" if night else "日间 · 问路寻物",536,231,36,p.JADE,450,false,p.title)
	p.rule(538,258,448)
	var action="查看附近托付"
	var desc="这片地方已经找遍了。看看还有谁需要帮忙吧。"
	if night:
		var rival=RIVALS[npc[1]]
		for pair in g.Journey.RIVALS:
			if pair[0]==rival:action="与"+pair[1]+"的影子交手"
		desc="借回音璧照见藏在心底的惧意。每人首次获胜可得修为 12、铜钱 30。"
		if s.neighbors.has(npc[1]):desc="你已平息这道影子。再次试剑不会消耗药散，也不重复领取奖励。"
	elif cache>=0:
		var place=g.secrets[cache]
		var diff=place[1]-g.pos
		var dir=posmod(roundi(diff.angle()*4./PI),8)
		desc="线索指向"+["东","东南","南","西南","西","西北","北","东北"][dir]+"面，约有 %d 步。沿路找找闪烁的金光。"%ceili(diff.length()/8.)
		action="循路去找 · "+place[2]
	p.paragraph(desc,540,308,449,22,p.WHITE,9,4)
	p.frame(ACCEPT,p.SEA,p.GOLD)
	p.label("E　"+action,550,466,24,p.GOLD,430,true)
	p.label("Esc　离开",552,540,19,p.MUTED,428,true,p.ui)

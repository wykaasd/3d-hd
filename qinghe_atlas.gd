extends RefCounted

# Map centres describe buildings. Routes should end on the street outside.
const APPROACH={
	"tea":Vector2(85,3),"ford":Vector2(94,3),"gate":Vector2(108,3),
	"market":Vector2(135,5),"tower":Vector2(182,-1.6),"academy":Vector2(149,-42),
	"north":Vector2(182,-67),"sect":Vector2(209,-44),"east":Vector2(220,1),
	"eastgate":Vector2(262,3),"south":Vector2(181,26),"dock":Vector2(182,69),
	"fish":Vector2(135,57),"dye":Vector2(124,35),"warehouse":Vector2(234,57)
}
const GUIDE=preload("res://luoxia/atlas.gd")
const GO=Rect2(1019,577,210,41)
const SHOPS=["长风驿","醉月楼","回春堂","云裳坊","百炼坊","春江茶肆"]

static func row(i):
	return Rect2(50,140+32*i,215,31)

static func shop(i):
	return Rect2(1020,365+i*33,210,32)

static func doors(g):
	return [g.hospitality.INN_DOOR,g.hospitality.SHOPS.Feast.door,g.pharmacy.DOOR,g.hospitality.SHOPS.Silk.door,g.hospitality.SHOPS.Forge.door,g.hospitality.TEA_DOOR]

static func marker(ui,r) -> Vector2:
	var pos:Vector2=ui.screen(Vector2(r.center[0],r.center[1]))
	# Leave the south pier unobstructed for the lantern-walk marker.
	if r.flag=="dock":pos.x-=29.
	return pos

static func draw(ui,focus):
	var g=ui.game
	var regions=ui.sheet().regions
	var foot=ui.screen(ui.pin())
	var nearest=regions[0]
	var visited=0
	for i in regions.size():
		var r=regions[i]
		var known=r.flag in g.profile.seen
		if known:visited+=1
		if g.hero.here().distance_to(APPROACH[r.flag])<g.hero.here().distance_to(APPROACH[nearest.flag]):nearest=r
		var rect=row(i)
		var xy=rect.get_center()
		if focus==r:ui.box(rect,ui.GREEN)
		GUIDE.seal(ui,Vector2(rect.position.x+17,xy.y),i,known,focus==r)
		ui.text_at(r.name,rect.position.x+42,xy.y+6,18)
		if known:ui.text_at("已访",rect.end.x-48,xy.y+5,15,ui.GOLD)
		var pos=marker(ui,r)
		if ui.board.grow(-13).has_point(pos) and pos.distance_to(foot)>19:
			GUIDE.seal(ui,pos,i,known,focus==r)
			if focus==r:ui.draw_arc(pos,16,0,TAU,28,ui.GOLD,2,true)
	ui.text_at("街 坊",51,121,23,ui.GOLD)
	ui.text_at("%d / %d"%[visited,regions.size()],175,120,18,ui.GOLD,84)
	ui.draw_line(Vector2(50,132),Vector2(265,132),ui.GOLD,1)
	var site=focus if focus else nearest
	ui.text_at("地 志" if focus else "此 间",1020,121,23,ui.GOLD)
	ui.draw_line(Vector2(1020,132),Vector2(1229,132),ui.GOLD,1)
	ui.text_at(site.name,1020,174,26)
	var note=site.note
	for i in 4:
		if note.is_empty():break
		var n=11
		if note.length()>n:
			var stop=note.left(n).find("，")
			if stop>=0:n=stop+1
		ui.text_at(note.left(n),1020,211+i*26,17)
		note=note.substr(n)
	ui.text_at("店 铺",1020,342,22,ui.GOLD)
	ui.draw_line(Vector2(1020,353),Vector2(1229,353),ui.GOLD,1)
	for i in SHOPS.size():
		var line=shop(i)
		var hover=line.has_point(ui.get_local_mouse_position())
		if hover:ui.draw_rect(line,ui.GREEN)
		ui.text_at(SHOPS[i],line.position.x+5,line.position.y+22,18)
		if not g.shop.visible:ui.text_at("前往",line.end.x-45,line.position.y+22,16,ui.GOLD)
	if g.shop.visible:ui.text_at("出门后可循路前往",1019,604,17,ui.GOLD,210)
	elif ui.locked:ui.button(GO,"循路前往 · "+site.name,true)
	else:ui.text_at("点选左侧地名可引路",1019,604,17,ui.GOLD,210)

static func click(ui,point):
	var g=ui.game
	var target=null
	for i in SHOPS.size():
		if shop(i).has_point(point):target=doors(g)[i]
	if ui.locked and GO.has_point(point):target=APPROACH[ui.locked.flag]
	if target!=null and not g.shop.visible:
		g.overview=false
		ui.show_panel("")
		g.hero.navigate(target)
		return
	var site=ui.hit(point)
	if site:
		var unlock=ui.locked==site
		ui.pan=ui.board.size*.5-Vector2(site.center[0],site.center[1])*ui.factor()
		ui.constrain()
		ui.locked=null if unlock else site

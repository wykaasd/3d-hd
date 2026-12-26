extends RefCounted

# 160 world units square with room for the north gate and the marker at either end.
# Keep this projection in sync with tools/luoxia_chart.cjs.
const ORIGIN = Vector2(88, -218)
const SIZE = Vector2(1280, 1280)
const SCALE = 8.0
const TERRACES = preload("res://tangmen/terraces.gd")

# Draw into the same coordinate system as the forest chart. A baked chart
# works for both the HUD and the atlas, including all cropped zoom levels.
class EstateInk:
	var page: Image
	const WOOD = Color("78392b")
	const RIM = Color("f9d591")
	const TILE = Color("294647")
	const PAPER = Color("e7cd99")
	const COPPER = Color("b77c43")

	func rect(x: float, z: float, w: float, d: float, ink: Color):
		var pos := Vector2i(((Vector2(x,z)-ORIGIN)*SCALE).round())
		var size := Vector2i((Vector2(w,d)*SCALE).round()).max(Vector2i.ONE)
		page.fill_rect(Rect2i(pos,size),ink)

	func dot(x: float, z: float, r: float, ink: Color):
		var at := Vector2i(((Vector2(x,z)-ORIGIN)*SCALE).round())
		var radius := roundi(r*SCALE)
		for j in range(-radius,radius+1):
			var span := roundi(sqrt(radius*radius-j*j))
			page.fill_rect(Rect2i(at.x-span,at.y+j,span*2+1,1),ink)

	func terrace(x: float, z: float, w: float, d: float):
		rect(x+.24,z+.46,w,d,Color("574032"))
		rect(x,z,w,d,WOOD)
		rect(x+.28,z+.28,w-.56,d-.56,RIM)
		rect(x+.51,z+.51,w-1.02,d-1.02,Color("cdae79"))
		for i in range(1,int(d/2.)):
			rect(x+.68,z+i*2.,w-1.36,.12,Color("bb9b6b"))
		for side in [x+.25,x+w-.25]:
			for edge in [z+.25,z+d-.25]:
				dot(side,edge,.41,WOOD)
				dot(side,edge,.22,RIM)

	func span(a: float, b: float, z: float, w: float):
		rect(a,z-w*.5,b-a,w,Color("cd9062"))
		for i in range(1,int((b-a)/.64)):
			rect(a+i*.64,z-w*.5,.16,w,Color("7d4c36"))
		for rail in [z-w*.5,z+w*.5]:
			rect(a,rail-.22,b-a,.44,WOOD)
			for i in 6:
				var x := lerpf(a,b,i/5.)
				dot(x,rail,.4,Color("4c3529"))
				dot(x,rail,.225,RIM)

	func flight(south: float, north: float, width: float):
		var x := 164.-width*.5
		var depth := south-north
		rect(x,north,width,depth,PAPER)
		rect(162.62,north,2.76,depth,Color("a7472b"))
		for i in range(1,int(depth/.58)):
			var z := north+i*.58
			rect(x,z,width,.14,Color("915b38"))
		for side in [-1.,1.]:
			var rail: float = 164.+side*width*.5
			rect(rail-.29,north,.58,depth,WOOD)
			rect(164.+side*1.23,north,.19,depth,RIM)
			for z in [south,north,(south+north)*.5]:
				dot(rail,z,.43,TILE)
				dot(rail,z,.23,RIM)

	# A curved drip line, gilt ridge, pale ribs and warm paper windows echo
	# the old map's lodge and temple. Smaller overlapping roofs show storeys.
	func roof(x: float, z: float, w: float, d: float):
		rect(x-w*.43,z-d*.24,w*.86,d,Color("512822"))
		for i in range(-2,3):
			rect(x+w*(i*.16-.046),z+d*.35,w*.092,d*.318,Color("e39344"))
		var at := Vector2i(((Vector2(x,z)-ORIGIN)*SCALE).round())
		var half := roundi(w*SCALE*.5)
		var ribs := maxi(4,roundi(w*.85))
		for i in range(-half,half+1):
			var f := absf(i/float(half))
			var top := roundi(d*SCALE*(-.54+maxf(0.,f-.72)*2.78))
			var end := roundi(d*SCALE*(.46-.21*f*f))
			var tint := Color("71908b") if roundi(f*ribs*4.)%4==0 else TILE
			page.fill_rect(Rect2i(at.x+i,at.y+top,1,maxi(1,end-top)),tint)
			page.fill_rect(Rect2i(at.x+i,at.y+end,1,2),Color("deb777"))
		rect(x-w*.405,z-d*.58,w*.81,.24,RIM)

	func wheel(x: float, z: float, radius: float):
		dot(x,z,radius,WOOD)
		dot(x,z,radius*.9,RIM)
		dot(x,z,radius*.79,TILE)
		for j in 8:
			var pt := Vector2(x,z)+Vector2.RIGHT.rotated(TAU*j/8.)*radius*.59
			dot(pt.x,pt.y,radius*.122,RIM)
		dot(x,z,radius*.31,COPPER)
		dot(x,z,radius*.18,RIM)

static func ink_estate(image: Image):
	var ink := EstateInk.new()
	ink.page = image
	for c in TERRACES.COURTS:
		ink.terrace(c[0],c[1],c[2]-c[0],c[3]-c[1])
	# Preserve the crossing where the old summit road meets the new steps.
	ink.rect(151.8,-171.2,21.4,3.5,ink.PAPER)
	ink.rect(162.1,-147.5,3.8,3.65,ink.PAPER)
	ink.terrace(146.,-165.5,36.,6.7)
	for b in TERRACES.BRIDGES:
		ink.span(b[0],b[1],b[2],b[5])
	for f in TERRACES.FLIGHTS:
		ink.flight(f[0],f[1],f[4])
	ink.wheel(164,-154,3.35)
	for x in [152,176]:
		ink.roof(x,-162.6,11.85,5.5)
	ink.roof(164,-145.7,10.8,3.35)
	ink.roof(164,-147.25,7.85,2.3)
	# West forge, archers' gallery and windlass.
	ink.roof(118.4,-158,15.5,5.3)
	ink.roof(118.4,-161,9.8,3.45)
	ink.roof(132.65,-159,9.65,4.48)
	ink.roof(114,-146.5,6.52,6.3)
	ink.wheel(126.86,-146.2,1.84)
	# The upper hall with outlying incense pavilions.
	ink.wheel(164,-184,3.15)
	for x in [150.45,177.55]:
		ink.roof(x,-187.8,5.31,4.21)
	ink.roof(164,-194.2,29.4,8.9)
	ink.roof(164,-198.8,23.9,6.45)
	ink.roof(164,-202.65,16.3,4.81)
	# Five tiers on the eastern observatory, with its time bell and wheel.
	ink.roof(194.45,-192.55,5.73,4.86)
	ink.wheel(210.5,-184.2,2.54)
	for i in 5:
		ink.roof(203,-192.5-i*2.26,12.-i*1.35,3.8-i*.22)
	ink.dot(203,-203.43,.82,ink.TILE)
	ink.dot(203,-203.43,.53,ink.RIM)

static func map_point(point: Vector2) -> Vector2:
	return (point - ORIGIN) * SCALE

static func map_sheet():
	var layout = JSON.parse_string(FileAccess.get_file_as_string("res://luoxia.json"))
	var regions = []
	for site in layout.districts:
		var world = Vector2(site[2], site[3])
		var center = map_point(world)
		var points = []
		for step in 24:
			# A seal remains easy to hit at 100% without the neighbouring
			# old medicine trail intercepting clicks meant for the steps.
			var p = center + Vector2.RIGHT.rotated(TAU * step / 24) * (4.55 * SCALE)
			points.append([p.x, p.y])
		regions.append({
			"name":site[0], "flag":site[1], "world":world, "note":site[4],
			"center":[center.x, center.y], "points":points,
		})
	return {"title":"落霞岭", "width":SIZE.x, "height":SIZE.y, "regions":regions}

# The lake, temple and pavilion are too close for three full map labels.
# Small numbered seals correspond to the names beside the map.
static func row(index):
	return Rect2(68, 156 + index * 31, 256, 30)

static func seal(ui, center, index, visited, selected):
	ui.draw_circle(center, 12, ui.GREEN if visited else ui.INK)
	ui.draw_arc(center, 12, 0, TAU, 28, ui.GOLD if selected else ui.CREAM, 2 if selected else 1, true)
	ui.text_at(index+1, center.x-13, center.y+5, 15, ui.CREAM, 26)

static func draw_guide(ui, focus):
	var regions = ui.sheet().regions
	var seen = ui.game.profile.seen
	var feet = ui.screen(ui.pin())
	var visited = 0
	var nearest = regions.front()
	var here = ui.game.hero.here()
	for i in regions.size():
		var place = regions[i]
		if here.distance_squared_to(place.world) < here.distance_squared_to(nearest.world):
			nearest = place
		var known = place.flag in seen
		var active = focus == place
		if known: visited += 1
		var line = row(i)
		if active: ui.box(line, ui.GREEN, ui.GOLD)
		var at = line.get_center()
		seal(ui, Vector2(line.position.x+20, at.y), i, known, active)
		ui.text_at(place.name, line.position.x+48, at.y+6, 19)
		ui.text_at("已访" if known else "听闻", line.end.x-54, at.y+6, 16, ui.GOLD if known else Color("c2ad91"))
		var center = ui.screen(map_point(place.world))
		if ui.board.grow(-16).has_point(center):
			if active:
				ui.draw_arc(center, 16, 0, TAU, 32, Color("ffdf78"), 2.5, true)
			if not Rect2(feet-Vector2(23,56), Vector2(46,70)).has_point(center):
				seal(ui, center, i, known, active)
	ui.text_at("登 岭 录", 71, 133, 25, ui.GOLD)
	ui.text_at("%d / %d" % [visited,regions.size()], 220, 133, 19, ui.GOLD, 108)
	ui.draw_line(Vector2(68,149), Vector2(324,149), ui.GOLD, 1)
	var site = focus if focus else nearest
	ui.text_at("地 志" if focus else "此 间", 952, 133, 22, ui.GOLD)
	ui.draw_line(Vector2(952,149), Vector2(1208,149), ui.GOLD, 1)
	ui.text_at(site.name, 952, 199, 27)
	var note = site.note
	for i in 4:
		if note.is_empty(): break
		var count = 14
		if note.length()>count:
			var cut = note.left(count).find("。")
			if cut<0: cut = note.left(count).find("，")
			if cut>=0: count = cut+1
		ui.text_at(note.left(count), 952, 242+i*30, 18)
		note = note.substr(count)
	ui.text_at("行 路", 952, 443, 22, ui.GOLD)
	ui.draw_line(Vector2(952,459), Vector2(1208,459), ui.GOLD, 1)
	ui.text_at("从当前位置出发" if ui.locked else "自由游览落霞岭", 952, 499, 17)
	if ui.locked:
		ui.button(Rect2(952,547,256,45),"循路前往 · "+site.name,true)
	else:
		ui.text_at("点选地名可循山路前往", 952, 578, 16, ui.GOLD)

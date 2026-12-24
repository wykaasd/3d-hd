extends RefCounted

# 160 world units square with room for the north gate and the marker at either end.
# Keep this projection in sync with tools/luoxia_chart.cjs.
const ORIGIN = Vector2(88, -218)
const SIZE = Vector2(1280, 1280)
const SCALE = 8.0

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
			var p = center + Vector2.RIGHT.rotated(TAU * step / 24) * (6 * SCALE)
			points.append([p.x, p.y])
		regions.append({
			"name":site[0], "flag":site[1], "world":world, "note":site[4],
			"center":[center.x, center.y], "points":points,
		})
	return {"title":"落霞岭", "width":SIZE.x, "height":SIZE.y, "regions":regions}

# The lake, temple and pavilion are too close for three full map labels.
# Small numbered seals correspond to the names beside the map.
static func row(index):
	return Rect2(68, 162 + index * 41, 256, 38)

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

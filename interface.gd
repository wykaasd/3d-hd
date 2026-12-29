extends Control

var game
var offer_index=0
var receipt=""
var mode = ""
var clean = false
var font = SystemFont.new()
var pictures = {}
var view = SubViewport.new()
const Figure = preload("res://people/figure.gd")
var model = Figure.new()
var sitter := ""
var model_camera = Camera3D.new()
var turn = 0.0
var scale_factor = 1.0
var selected = -1
var category = 0
var grab = null
var dragging = -1
var level = 3
var pan = Vector2.ZERO
var magnify = 1.0
var hover = null
var locked = null
var hover_at = Vector2.ZERO
var board = Rect2(40,95,1200,530)
var thumb = Rect2(1050,31,198,119)
var prompt = Rect2()
var age = 0.0
const GOLD = Color("e4bc79")
const CREAM = Color("fff0cc")
const INK = Color("261b14")
const GREEN = Color("294c43")
const PANEL = Color("231910f5")
const FILTER = ["全部","装备","药品","食物","材料","杂物"]
const SHEETS = ["tiannan","kingdom","prefecture","county","village","lane","qinghe","luoxia"]
const Guide=preload("res://trails/guide.gd")
const TownAtlas = preload("res://qinghe_atlas.gd")
const RidgeAtlas = preload("res://luoxia/atlas.gd")
const QUALITY_ENTRY = Rect2(480,206,320,45)
var quality = preload("res://quality/panel.gd").new()

func _ready():
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	font.font_names = PackedStringArray(["KaiTi","STKaiti","Microsoft YaHei"])
	prepare_minimaps()
	view.size = Vector2i(610,690)
	view.own_world_3d = true
	view.transparent_bg = true
	view.msaa_3d = Viewport.MSAA_4X
	view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(view)
	view.add_child(model)
	model.setup("hero","阿禾",1.64)
	view.add_child(model_camera)
	model_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	model_camera.position = Vector3(0,1.69,8)
	model_camera.look_at(Vector3(0,.84,0))
	for direction in [-1,1]:
		var sun = DirectionalLight3D.new()
		sun.rotation_degrees = Vector3(-30,direction*42,0)
		sun.light_energy = 0.45 if direction<0 else 0.22
		view.add_child(sun)
	var world = WorldEnvironment.new()
	world.environment = Environment.new()
	world.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	world.environment.ambient_light_color = Color("e4d8ce")
	world.environment.ambient_light_energy = 0.34
	view.add_child(world)
	for page in game.data.maps:
		for region in page.regions:
			var poly = PackedVector2Array()
			for pair in region.points:
				poly.append(Vector2(pair[0],pair[1]))
			region.poly = poly

# The story portrait and map sprite use the same identity.
func portrait(person: Dictionary) -> Texture2D:
	sitter=person.name
	var tile:=AtlasTexture.new()
	tile.atlas=Figure.Ink.PORTRAITS
	tile.region=Figure.Ink.region(int(Figure.Ink.cast[sitter])-1,Vector2(128,128))
	tile.filter_clip=true
	return tile

func prepare_minimaps():
	# Decode the four walking maps together during scene setup. Crossing a
	# district must not trigger a texture load or read back the ridge map.
	var pending = {}
	for id in ["mini","lane","qinghe","luoxia"]:
		var path = "res://art/"+id+".png"
		if ResourceLoader.load_threaded_request(path,"Texture2D")==OK:
			pending[id]=path
	for id in pending:
		pictures[id]=ResourceLoader.load_threaded_get(pending[id])
	# Filter the fine terrain lines once before drawing at HUD size.
	var small = pic("luoxia").get_image()
	small.resize(198,198,Image.INTERPOLATE_LANCZOS)
	pictures["luoxia_mini"] = ImageTexture.create_from_image(small)

func pic(id):
	if not pictures.has(id):
		var ext = ".webp" if id in ["pack","food","tiannan","kingdom","prefecture","county","valley","road"] else ".png"
		pictures[id] = load("res://art/"+id+ext)
	return pictures[id]

func text_at(words,left,base,size_px=19,tint=CREAM,width=-1):
	var align = HORIZONTAL_ALIGNMENT_CENTER if width>0 else HORIZONTAL_ALIGNMENT_LEFT
	if tint!=INK:
		draw_string_outline(font,Vector2(left,base+1),str(words),align,width,size_px,4,Color(0.09,0.04,0.02,0.76))
	draw_string(font,Vector2(left,base),str(words),align,width,size_px,tint)

func box(rect,paint=PANEL,edge=GOLD):
	draw_rect(rect,paint)
	draw_rect(rect,edge,false,1.2,true)

func button(rect,caption,active=false):
	box(rect,GREEN if active or rect.has_point(get_local_mouse_position()) else Color("3b291bf2"),GOLD if active else Color("987749"))
	text_at(caption,rect.position.x,rect.get_center().y+6,18,CREAM,rect.size.x)

func _process(delta):
	age+=delta
	if mode=="bag" or (mode=="trade" and game.shop.room!="Feast") or (mode=="atlas" and level==4 and not game.in_town):
		view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		var look = game.profile.gear.duplicate()
		if mode=="trade":
			var preview_id=game.OFFERS[game.shop.room][offer_index][0]
			look[game.data.library[preview_id][1]]=preview_id
		var item = current()
		if mode=="bag" and item and look.has(game.data.library[item.id][1]):
			look[game.data.library[item.id][1]] = item.id
		model.dress(look)
		model.set_fold(game.profile.mother_entrusted)
		model.animate(delta,Vector2.DOWN,Figure.IDLE)
		model.rotation.y = turn if mode in ["bag","trade"] else -0.06
		model_camera.size = 1.98/(scale_factor if mode=="bag" else 1.0)
	else:
		view.render_target_update_mode = SubViewport.UPDATE_DISABLED

func _draw():
	if game.farewell:
		prompt=Rect2()
		if game.farewell.hud_opacity()<1. and game.farewell.bars>0.:
			game.farewell.draw(self)
		elif not clean:
			draw_hud()
		return
	if game.bridge_scene:
		game.bridge_scene.draw(self)
		return
	if mode=="quality":
		quality.draw(self)
		return
	if mode:
		draw_rect(Rect2(0,0,1280,720),Color("100d09af"))
		if mode=="trails":
			Guide.album(self)
			return
		if mode=="trade": draw_trade()
		if mode=="bag": draw_bag()
		if mode=="atlas": draw_map()
		if mode=="rest":
			box(Rect2(410,164,460,392))
			text_at(game.rest_place()+"　·　歇 脚",410,219,30,GOLD,460)
			text_at(game.world_time.date_text()+"　"+game.world_time.time_text(),410,251,17,CREAM,460)
			for index in 3:
				button(Rect2(480,277+index*62,320,46),["1　小憩一个时辰","2　歇到傍晚   18:00","3　睡到明早   07:00"][index])
			text_at("按数字键选择　　Esc 离开",410,513,17,GOLD,460)
		if mode=="pause":
			box(Rect2(410,117,460,451))
			text_at("青 溪 初 晓",410,180,32,GOLD,460)
			button(QUALITY_ENTRY,"画质设置　F5")
			text_at("行走时预览　F6 时刻　F7 四季　F8 天气　F9 复原",300,606,18,GOLD,680)
			var leave="返回主菜单（不存档）" if game.trail_demo else "结束预览（不存档）" if game.farewell_preview or game.bridge_preview else "保存并返回主菜单"
			for index in 5:
				button(Rect2(480,265+index*59,320,45),["继续行走","重温清晨","恢复声音" if game.muted else "静音","退出游戏",leave][index])
		button(Rect2(1180,44,66,35),"关闭")
	elif game.dialogue.speaker:
		prompt=Rect2()
		game.dialogue.draw(self)
	elif not clean and game.dialogue.weight==0.:
		if game.trails.viewing:
			prompt=Rect2(1095,656,157,58)
			Guide.looking(self)
		else:draw_hud()

func draw_trade():
	var key=game.shop.room
	var offers=game.OFFERS[key]
	var offer=offers[offer_index]
	var outfit=key!="Feast"
	var have=outfit and game.owned(offer[0])
	box(Rect2(212,96,856,526))
	box(Rect2(222,106,836,506),Color("201613"),Color("85633b"))
	text_at(game.shop.TITLES[key],257,162,34,GOLD)
	text_at(str(game.profile.coins)+" 文",861,160,23,GOLD,171)
	draw_line(Vector2(252,183),Vector2(1028,183),Color("946535"))
	box(Rect2(256,205,308,342),Color("193234"),Color("825f39"))
	if outfit:
		draw_texture_rect(view.get_texture(),Rect2(261,207,298,337),false)
	else:
		draw_texture_rect(pic("food"),Rect2(324,262,172,172),false)
		text_at("打包入袋" if not offer_index else "堂食耗时两刻钟",256,505,20,GOLD,308)
	text_at("拖动转身　·　试穿不扣钱" if outfit else "醉月楼　·　今日食单",240,584,17,GOLD,340)
	for index in 2:
		var row=offers[index]
		var cost="已有" if outfit and game.owned(row[0]) else str(row[2])+" 文"
		button(Rect2(602,208+index*62,408,49),str(index+1)+"　"+row[1]+"　　　"+cost,index==offer_index)
	text_at(receipt if receipt else ("选好后按回车确认" if outfit else "热汤慢用，小心烫。"),602,365,19,CREAM,408)
	button(Rect2(602,395,408,52),"穿戴已有装备" if have else ("买下并穿戴" if outfit else "确认点菜"),true)
	button(Rect2(602,472,408,44),"3　"+game.TASKS[key]+"　 一小时 +12 文")
	text_at("1 / 2 选择　　回车确认　　Esc 离开",589,582,18,GOLD,435)

func mini_point(point):
	if game.on_ridge: return thumb.position+thumb.size*RidgeAtlas.map_point(point)/RidgeAtlas.SIZE
	if game.in_town: return thumb.position+thumb.size*Guide.town_point(point)/Vector2(1200,900)
	var factor = Vector2((90+(point.x-15.6)*25.5)/1800,(540+(point.y-3)*44)/1080) if game.outside else Vector2((216+point.x*19.45)/552,(156+point.y*19.45)/330)
	return thumb.position+thumb.size*factor

func tracking():
	var story=game.profile
	if game.trails.wander_to>=0:return ["前往"+game.trails.SITES[game.trails.wander_to].title,null]
	if game.trail_demo:return ["循小径访五景",null]
	if game.pending_farewell() and game.farewell and game.farewell.age<1.:return [game.TITLES[1],null]
	if story.mother_entrusted and not story.medicine_delivered:
		var mark=null
		if not game.shop.visible and not game.on_ridge:
			if game.in_town:mark=game.pharmacy.DOOR
			elif game.outside:mark=Vector2(78.5,3)
		return [game.TITLES.back(),mark]
	if game.shop.visible:
		return [game.shop.HINTS[game.shop.room] if game.hospitality.visible else "回到门口按 E 出门",null]
	if game.town_overview_start or story.medicine_delivered:
		return ["自由游览落霞岭" if game.on_ridge else "自由走访清河镇" if game.in_town else "自由走访",null]
	if story.stage<game.TARGETS.size():
		return [game.TITLES[story.stage],null if game.outside or game.on_ridge else game.TARGETS[story.stage]]
	return [game.TITLES.back(),null]

func draw_hud():
	var position_world = game.hero.here()
	var outside = game.outside
	var stage = game.profile.stage
	box(Rect2(34,35,29,56),Color("922d18"))
	text_at("一",39,57,19)
	text_at("章",39,81,19)
	var title = ("望 山 亭" if position_world.x>68 else "青 溪 外 道") if outside else "青 溪 村"
	var area = "秋收路" if outside else "溪畔人家"
	if game.in_town or game.on_ridge:
		title = "落 霞 岭" if game.on_ridge else "清 河 镇" if position_world.x>99 else "清 河 桥" if position_world.x>=89 else "西 郊"
		var districts = game.ridge.districts if game.on_ridge else game.town.districts
		var best_distance = INF
		for place in districts:
			var distance = position_world.distance_squared_to(Vector2(place[2],place[3]))
			if distance<best_distance:
				best_distance = distance
				area = place[0]
		area += " · V 返回" if game.overview else " · V 全山" if game.on_ridge else " · V 全镇"
	if game.shop.visible:
		title="回 春 堂"
		area="清河镇 · 百铺街"
		if game.hospitality.visible:
			title=game.shop.TITLES[game.shop.room]
			area="清河镇 · "+(game.shop.SHOPS[game.shop.room].area if game.shop.room in game.shop.SHOPS else {"Inn":"西市","Suite":"长风驿","Tea":"南市"}[game.shop.room])
	var near=game.trails.here(game)
	if near>=0:area=game.trails.SITES[near].title+" · E 观景"
	thumb = Rect2(1050,31,198,198 if game.on_ridge else 148.5 if game.in_town else 119)

	text_at(title,77,60,33)
	text_at(area,79,88,16,GOLD)
	draw_time()
	if game.world_time.preview<0 and not game.farewell and not game.dialogue.speaker:
		button(Rect2(32,172,114,32),"L  生活簿")
		button(Rect2(150,172,62,32),"种田")
		button(Rect2(216,172,64,32),"卖菜")
		var festival=game.profile.life.event
		if festival or game.life_speed!=1:
			text_at(festival+("　×%d"%game.life_speed if game.life_speed!=1 else ""),37,227,18,GOLD)
	var mini = "luoxia_mini" if game.on_ridge else "qinghe" if game.in_town else "lane" if outside else "mini"
	draw_texture_rect(pic(mini),thumb,false,Color(.79,.78,.73))
	draw_rect(thumb,GOLD,false,2)
	Guide.routes(self,true)
	if not game.farewell:
		button(Guide.tab(self),"Tab　山水行记　%d/5"%game.trails.count(game))
		Guide.beacon(self)
	for actor in game.actors:
		if game.on_ridge or not actor.sprite.visible or actor.get("town",false)!=game.in_town: continue
		if not actor.name or bool(actor.get("outside",false))!=outside: continue
		var spot = mini_point(actor.point)
		if thumb.has_point(spot):
			draw_circle(spot,3.4,INK)
			draw_circle(spot,2.3,CREAM)
	var active=tracking()
	var objective=active[0]
	var mark=active[1]
	var action = game.nearby()
	if mark!=null:
		var center = mini_point(mark)
		draw_circle(center,6,INK)
		draw_colored_polygon(PackedVector2Array([center+Vector2.UP*6,center+Vector2.RIGHT*6,center+Vector2.DOWN*6,center+Vector2.LEFT*6]),Color("ffc23e"))
		if stage<game.TARGETS.size() and not outside and not game.on_ridge and not action:
			var goal = [Vector3(-2.08,1.73,-2.58) if game.inside else Vector3(-4,1.47,0.64),Vector3(-2.32,1.47,0.39)][stage]
			var hint = game.camera.unproject_position(goal)+Vector2(0,sin(age*3)*4)
			if Rect2(40,115,983,495).has_point(hint) and not game.camera.is_position_behind(goal):
				draw_circle(hint,18,Color(1,0.7,0.1,0.19))
				draw_colored_polygon(PackedVector2Array([hint+Vector2.UP*12,hint+Vector2.RIGHT*7,hint+Vector2.DOWN*12,hint+Vector2.LEFT*7]),GOLD)
				draw_circle(hint,3,CREAM)
	var arrow = PackedVector2Array()
	var player_spot=mini_point(position_world)
	for point in [Vector2(0,-9),Vector2(6,6),Vector2(0,3),Vector2(-6,6),Vector2(0,-9)]:
		arrow.append(player_spot+point.rotated(-game.yaw))
	draw_polyline(arrow,INK,3,true)
	draw_colored_polygon(arrow,Color("59f9e3"))
	for index in 3:
		button(Rect2(1050+index*68,thumb.end.y+7,62,30),["有声" if game.muted else "静音","全屏","暂停"][index])
	text_at("WASD 行走　 Shift 跑步　 E 互动　 M 舆图　 B 行囊　 Esc 操作",36,687,16)
	text_at(objective,917,688,21,GOLD,320)
	prompt = Rect2()
	if action:
		var spot = game.camera.unproject_position(game.hero.position+Vector3.UP*2.13)
		if game.ridge.looking: spot=Vector2(640,487)
		prompt = Rect2(clamp(spot.x-107,20,1035),clamp(spot.y-30,110,458),214,38)
		button(prompt,"E　"+action,true)
	if game.clock<game.until:
		box(Rect2(173,561,934,78),Color("23180dec"),Color("9f784c"))
		text_at(game.info,173,608,21,CREAM,934)
	if game.clock<game.hide_at:
		text_at(game.toast,300,124,21,GOLD,680)

func draw_time():
	var almanac=game.world_time
	var center=Vector2(56,135)
	draw_rect(Rect2(32,103,248,64),Color("140f17aa"))
	draw_line(Vector2(32,103),Vector2(280,103),Color("d8bc8377"))
	draw_arc(center,17,0,TAU,48,GOLD,1.2,true)
	var angle=TAU*almanac.hour/24.+PI*.5
	draw_circle(center+Vector2.from_angle(angle)*17,2.75,GOLD)
	draw_circle(center,8,Color("ffcd69") if almanac.darkness<.5 else Color("bcdef7"))
	if almanac.darkness>.5: draw_circle(center+Vector2(3,-2),6,Color("29243c"))
	text_at(almanac.date_text(),84,127,16,GOLD)
	text_at(almanac.MONTHS[almanac.month]+"  "+almanac.time_text()+"  "+almanac.WEATHER[almanac.weather],84,152,16,CREAM)
	if almanac.preview>=0:
		box(Rect2(327,18,626,38))
		text_at("预览   F6 时刻    F7 季节    F8 天气    F9 返回",327,44,17,GOLD,626)

func click(point):
	if clean: return false
	if game.world_time.preview<0 and Rect2(32,172,248,32).has_point(point):
		if point.x<148:game.community.open_book()
		elif point.x<214:game.community.visit("garden")
		else:game.community.open_book(1)
		return true
	if game.trails.viewing:
		if prompt.has_point(point):game.interact()
		else:game.trails.cancel()
		return true
	if Guide.tab(self).has_point(point):show_panel("trails")
	elif thumb.has_point(point): show_panel("atlas")
	elif prompt.has_point(point): game.interact()
	elif Rect2(1050,thumb.end.y+7,62,30).has_point(point): game.mute()
	elif Rect2(1118,thumb.end.y+7,62,30).has_point(point): DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN)
	elif Rect2(1186,thumb.end.y+7,62,30).has_point(point): show_panel("pause")
	elif game.clock<game.until and Rect2(173,561,934,78).has_point(point): game.until = 0
	else: return false
	return true

func show_panel(next):
	if next:
		game.trails.cancel(true)
		game.trails.wander_to=-1
	if next=="trails":
		var nearest=game.trails.nearest(game.hero.here())
		if nearest>=0:game.trails.selected=nearest
	if next=="quality": quality.open(mode)
	mode = next
	game.hero.route.clear()
	game.press = null
	game.music.stream_paused = mode!=""
	game.sound("paper" if mode else "tap")
	grab = null
	dragging = -1
	if mode=="bag":
		category = 0
		selected = game.profile.slots.find_custom(func(entry): return entry!=null)
		turn = 0
		scale_factor = 1

	if mode=="trade":
		offer_index=0
		turn=-.31
		receipt=""
	if mode=="atlas": page_to(4)


func visible_slots():
	if category==0: return range(24)
	var matches = []
	for index in 24:
		var entry = game.profile.slots[index]
		if not entry: continue
		var kind = game.data.library[entry.id][1]
		if (category==1 and game.profile.gear.has(kind)) or kind==FILTER[category]: matches.append(index)
	return matches

func current():
	return game.profile.slots[selected] if selected>=0 else null

func slot_rect(index):
	return Rect2(511+index%6*106,181+floori(index/6.0)*87,92,77)

func draw_bag():
	box(Rect2(66,38,1148,646))
	draw_rect(Rect2(77,49,1126,624),Color("765a39"),false)
	text_at("随 身 行 囊",111,103,33,GOLD)
	text_at("阿 禾　·　"+game.data.maps[local_index()].title,123,161,21,CREAM,327)
	var portrait = Rect2(122,186,333,337)
	draw_texture_rect(pic("valley"),portrait,false,Color(.54,.55,.48))
	draw_rect(portrait,GOLD,false)
	draw_texture_rect(view.get_texture(),Rect2(136,182,305,345),false)
	text_at("拖动旋转  ·  滚轮缩放",120,550,17,GOLD,334)
	for index in 3:
		var gear_id = game.profile.gear[["衣装","兵器","背饰"][index]]
		text_at(["衣装","兵器","背饰"][index]+"　"+(game.data.library[gear_id][0] if gear_id else ["青布短衣","无","无"][index]),165,581+index*30,19)
	text_at("%d / 24" % (24-game.profile.slots.count(null)),1020,98,21,GOLD,110)
	for index in 6:
		button(Rect2(511+index*106,119,92,42),FILTER[index],index==category)
	var visible_list = visible_slots()
	for index in 24:
		var slot = visible_list[index] if index<visible_list.size() else -1
		var rect = slot_rect(index)
		var active = slot==selected and slot>=0
		box(rect,GREEN if active else Color("37271d"),GOLD if active else Color("755837"))
		if slot<0: continue
		var entry = game.profile.slots[slot]
		if entry:
			draw_texture_rect(pic(entry.id),Rect2(rect.position+Vector2(23,3),Vector2(46,45)),false)
			text_at(game.data.library[entry.id][0],rect.position.x,rect.end.y-8,16,CREAM,rect.size.x)
			if entry.id in game.profile.gear.values(): text_at("穿",rect.position.x+4,rect.position.y+19,15,GOLD)
			if entry.count>1: text_at(int(entry.count),rect.end.x-19,rect.position.y+19,15,GOLD)
	if current():
		var item = game.data.library[current().id]
		text_at(item[0]+"　·　"+item[1],511,559,22,GOLD)
		text_at(item[2],511,594,17)
		if game.profile.gear.has(item[1]):
			button(Rect2(985,603,144,44),"卸下" if game.profile.gear[item[1]]==current().id else "穿戴",true)
	else:
		text_at("行囊里还没有物品" if game.profile.slots.count(null)==24 else "点选物品查看详情",510,567,21,GOLD)
	button(Rect2(511,610,108,36),"整理")
	text_at("方向键选择　回车确认　B 收起",641,636,16)
	if dragging>=0 and grab!=null and grab.distance_to(get_local_mouse_position())>6:
		draw_texture_rect(pic(game.profile.slots[dragging].id),Rect2(get_local_mouse_position()-Vector2(24,24),Vector2(48,48)),false)

func equip():
	if not current(): return
	var kind = game.data.library[current().id][1]
	if not game.profile.gear.has(kind): return
	var gear = game.profile.gear
	gear[kind] = "" if gear[kind]==current().id else current().id
	game.save_game()
	game.sound("chime")

func slot_at(point):
	var choices = visible_slots()
	for index in choices.size():
		if slot_rect(index).has_point(point): return choices[index]
	return -1

func bag_click(point):
	for index in 6:
		if Rect2(511+index*106,119,92,42).has_point(point):
			category = index
			selected = visible_slots().front() if visible_slots() else -1
			return
	if Rect2(985,603,144,44).has_point(point): equip()
	if Rect2(511,610,108,36).has_point(point):
		var slots = game.profile.slots
		var order = game.data.library.keys()
		# Legacy inventories may have several partial stacks of one material.
		var stacks={}
		for i in slots.size():
			var item=slots[i]
			if not item or game.profile.gear.has(game.data.library[item.id][1]):continue
			if not stacks.has(item.id):
				slots[i]=item.duplicate()
				stacks[item.id]=slots[i]
			else:
				stacks[item.id].count+=item.count
				slots[i]=null
		slots.sort_custom(func(first,second): return first!=null and (second==null or order.find(first.id)<order.find(second.id)))
		selected = visible_slots().front() if visible_slots() else -1
		game.save_game()
	var slot = slot_at(point)
	if slot>=0:
		selected = slot
		if current() and category==0: dragging = slot

func local_index():
	return 7 if game.on_ridge else 6 if game.in_town else 5 if game.outside else 4

func sheet():
	return game.data.maps[local_index() if level==4 else level]

func pin():
	var point = game.hero.here()
	if level==4:
		if game.on_ridge: return RidgeAtlas.map_point(point)
		if game.in_town: return Guide.town_point(point)
		if game.outside: return Vector2(90+(point.x-15.6)*25.5,540+(point.y-3)*44)
		return Vector2(714+point.x*60,516+point.y*60)
	if level==3 and game.on_ridge: return Vector2(562,62)
	if level==3 and game.outside:
		if game.in_town: return Vector2(350,231).lerp(Vector2(620,161),lerpf(.72,1,smoothstep(78.6,104,point.x)))
		return Vector2(350,231).lerp(Vector2(620,161),(point.x-15.6)/63*0.72)
	for region in sheet().regions:
		if region.flag=="home": return Vector2(region.center[0],region.center[1])
	return Vector2.ZERO

func knowledge(region):
	if region.flag=="home": return 3
	if level==3 and region.flag=="vista" and (game.on_ridge or "ridge_gate" in game.profile.seen): return 3
	if level==4: return 3 if region.flag in game.profile.seen else 1
	if level==0:
		var distance = Vector2(region.center[0],region.center[1]).distance_to(Vector2(1165,727))
		if "elder" in game.profile.seen and distance<410: return 2 if "vista" in game.profile.seen else 1
		return 0
	if region.flag in game.profile.seen: return 2
	if level==3 and region.flag in ["aunt","granny"]: return 1
	return 0

func factor():
	return board.size* magnify/Vector2(sheet().width,sheet().height)

func screen(point):
	return board.position+pan+point*factor()

func constrain():
	pan = pan.clamp(board.size*(1-magnify),Vector2.ZERO)
	locked = null
	hover = null

func page_to(index,zoom=1.0):
	level = index
	board = Rect2(286,95,708,530) if level==4 and game.in_town else Rect2(40,95,1200,530)
	if level==4 and game.on_ridge: board = Rect2(375,95,530,530)
	magnify = zoom
	pan = board.size*0.5-pin()*factor()
	constrain()

func change(amount,center):
	var requested = magnify*amount
	if requested>1.69 and level<4:
		page_to(level+1)
	elif requested<0.995 and level>0:
		page_to(level-1,1.52)
	else:
		var next = clampf(requested,1.0,2.7 if level==4 else 1.69)
		pan = (pan+board.position-center)*next/magnify+center-board.position
		magnify = next
		constrain()

func hit(point):
	if Guide.site_at(self,point)>=0:return null
	if level==4 and game.in_town:
		for i in sheet().regions.size():
			if TownAtlas.row(i).has_point(point):return sheet().regions[i]
			var place=sheet().regions[i]
			if place.flag=="dock" and board.has_point(point) and point.distance_to(TownAtlas.marker(self,place))<=13.:return place
	if level==4 and game.on_ridge:
		for i in sheet().regions.size():
			if RidgeAtlas.row(i).has_point(point): return sheet().regions[i]
	if not board.has_point(point): return null
	for place in sheet().regions:
		if Geometry2D.is_point_in_polygon((point-board.position-pan)/factor(),place.poly): return place
	return null

func draw_regions(focus):
	for region in sheet().regions:
		var rank = knowledge(region)
		var center = screen(Vector2(region.center[0],region.center[1]))
		if rank==0 or focus==region:
			var poly = PackedVector2Array()
			for corner in region.poly: poly.append(screen(corner))
			var edges = PackedVector2Array([board.position,Vector2(board.end.x,board.position.y),board.end,Vector2(board.position.x,board.end.y)])
			for part in Geometry2D.intersect_polygons(poly,edges):
				if Geometry2D.triangulate_polygon(part).is_empty(): continue
				draw_colored_polygon(part,Color(.84,.79,.68,.72) if rank==0 else Color(1,.78,.28,.22+.07*sin(age*4)))
				if focus==region:
					part.append(part[0])
					draw_polyline(part,GOLD,3.4,true)
		if level==0 or rank==0: continue
		if level==3 and game.on_ridge and region.flag=="vista":
			center.x+=74
		else:
			center.y-=36 if region.flag=="home" else 18
		if board.grow(-46).has_point(center) and (level<4 or center.distance_to(screen(pin()))>85):
			box(Rect2(center-Vector2(45,17),Vector2(90,34)),GREEN if region.flag=="home" else PANEL)
			text_at(region.name,center.x-45,center.y+6,17,CREAM,90)

func draw_map():
	box(Rect2(21,19,1238,682))
	var image = pic(SHEETS[local_index() if level==4 else level])
	var portion = Rect2(-pan/board.size*image.get_size()/magnify,image.get_size()/magnify)
	draw_texture_rect_region(image,board,portion)
	var focus = locked if locked else hover
	var ridge_page = level==4 and game.on_ridge
	var town_page=level==4 and game.in_town
	if level==4:Guide.routes(self,false)
	if town_page:TownAtlas.draw(self,focus)
	elif ridge_page: RidgeAtlas.draw_guide(self,focus)
	else: draw_regions(focus)
	if level==4:Guide.markers(self,false)
	var feet = screen(pin())
	if board.has_point(feet):
		draw_arc(feet,15+sin(age*3)*3,0,TAU,36,Color("fff187"),3,true)
		if town_page:
			draw_circle(feet,10,GREEN)
			draw_circle(feet,5,Color("83ffcb"))
		elif ridge_page and board.encloses(Rect2(feet-Vector2(28,58),Vector2(56,64))):
			draw_texture_rect(view.get_texture(),Rect2(feet-Vector2(28,58),Vector2(56,64)),false)
		elif level==4 and not ridge_page:
			draw_texture_rect(view.get_texture(),Rect2(feet-Vector2(56,116),Vector2(112,127)),false)
		else:
			draw_circle(feet,12,GREEN)
			draw_circle(feet,6,Color("73ffd2"))
	draw_rect(board,GOLD,false,2)
	text_at("山 河 舆 图",53,68,30,GOLD)
	button(Guide.ATLAS,"山水行记 Tab")
	for index in 5:
		button(Rect2(293+index*138,39,124,41),game.data.maps[local_index() if index==4 else index].title,index==level)
	text_at("魔道　·　胥国　·　"+game.data.maps[local_index()].title,55,671,20)
	text_at("滚轮缩放　 拖动平移　 点选地界",460,671,17,GOLD)
	button(Rect2(874,643,116,40),"定位  Home")
	button(Rect2(1008,643,52,40),"－")
	text_at(str(roundi(magnify*100))+"%",1061,670,18,CREAM,96)
	button(Rect2(1160,643,52,40),"＋")
	if focus and not ridge_page and not town_page:
		var rank = knowledge(focus)
		var origin = hover_at+Vector2(20,12)
		if origin.x>868: origin.x-=376
		origin.y=min(485,origin.y)
		box(Rect2(origin,Vector2(350,117)))
		text_at((focus.name if rank else "云深未探")+"　·　"+["未知","听闻","已知","已探索"][rank],origin.x+17,origin.y+32,20,GOLD)
		var detail = focus.note if rank>=2 else "多走访村落、与人交谈，便能辨明山川。"
		text_at(detail.left(19),origin.x+17,origin.y+65,16)
		text_at(detail.substr(19,19),origin.x+17,origin.y+89,16)

func key(code):
	if mode=="trails":
		Guide.key(self,code)
		return
	if mode=="atlas" and code==KEY_TAB:
		show_panel("trails")
		return
	if mode=="quality":
		quality.key(self,code)
		return
	if mode=="pause" and code==KEY_F5:
		show_panel("quality")
		return
	if mode=="trade" and code!=KEY_ESCAPE:
		if code in [KEY_1,KEY_2,KEY_UP,KEY_DOWN]:
			offer_index=code-KEY_1 if code in [KEY_1,KEY_2] else 1-offer_index
			receipt=""
		if code==KEY_3:game.trade(2)
		if code in [KEY_ENTER,KEY_SPACE]:game.trade(offer_index)
		return
	if mode=="rest" and code in [KEY_1,KEY_2,KEY_3]:
		game.rest(code-KEY_1)
		return
	if code==KEY_ESCAPE or (mode=="bag" and code==KEY_B) or (mode=="atlas" and code==KEY_M) or (mode=="pause" and code==KEY_P):
		show_panel("")
	elif mode=="bag":
		if code in [KEY_ENTER,KEY_SPACE]: equip()
		var step = {KEY_LEFT:-1,KEY_RIGHT:1,KEY_UP:-6,KEY_DOWN:6}.get(code,0)
		var choices = visible_slots()
		if step and choices:
			selected = choices[clampi(choices.find(selected)+step,0,choices.size()-1)]
	elif mode=="atlas":
		if code==KEY_HOME: page_to(4,1.47)
		if code in [KEY_EQUAL,KEY_KP_ADD]: change(1.28,board.get_center())
		if code in [KEY_MINUS,KEY_KP_SUBTRACT]: change(0.78,board.get_center())

func mouse(event):
	if mode=="trails":
		Guide.mouse(self,event)
		return
	if mode=="quality":
		quality.mouse(self,event)
		return
	var point = event.position
	if event is InputEventMouseMotion:
		if grab!=null:
			if (mode=="bag" and grab.x<466) or (mode=="trade" and grab.x<565): turn+=event.relative.x*0.016
			if mode=="atlas" and board.has_point(grab) and grab.distance_to(point)>3:
				pan+=event.relative
				constrain()
		elif mode=="atlas" and not locked:
			hover = hit(point)
			hover_at = point
		return
	if not event is InputEventMouseButton: return
	if not event.pressed:
		if event.button_index!=MOUSE_BUTTON_LEFT: return
		if mode=="bag" and dragging>=0:
			var dest = slot_at(point)
			if dest>=0 and dest!=dragging:
				var slots = game.profile.slots
				var old = slots[dest]
				slots[dest] = slots[dragging]
				slots[dragging] = old
				selected = dest
				game.save_game()
		dragging = -1
		grab = null
		return
	if event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
		var amount = 1.19 if event.button_index==MOUSE_BUTTON_WHEEL_UP else 1.0/1.19
		if mode=="bag": scale_factor=clampf(scale_factor*amount,0.76,1.38)
		if mode=="atlas": change(amount,point)
		return
	if event.button_index!=MOUSE_BUTTON_LEFT: return
	if Rect2(1180,44,66,35).has_point(point):
		show_panel("")
		return
	grab = point
	if mode=="trade":
		for index in 2:
			if Rect2(602,208+index*62,408,49).has_point(point):
				offer_index=index
				receipt=""
		if Rect2(602,395,408,52).has_point(point):game.trade(offer_index)
		if Rect2(602,472,408,44).has_point(point):game.trade(2)
	elif mode=="bag":
		bag_click(point)
	elif mode=="rest":
		for index in 3:
			if Rect2(480,277+index*62,320,46).has_point(point):
				game.rest(index)
				return
	elif mode=="pause":
		if QUALITY_ENTRY.has_point(point):
			show_panel("quality")
			return
		for index in 5:
			if Rect2(480,265+index*59,320,45).has_point(point):
				if index==4:
					if game.trail_demo:
						get_tree().set_meta("hd2d_return",true)
						get_tree().change_scene_to_file("res://dawn/title.tscn")
						return
					if game.farewell_preview or game.bridge_preview:
						get_tree().quit()
						return
					if game.save_game():get_tree().change_scene_to_file("res://dawn/title.tscn")
					else:show_panel("")
					return
				if index==3:
					game.save_game()
					game.get_tree().quit()
				if index==2: game.mute()
				if index==1: game.reset()
				if index<2: show_panel("")
	elif mode=="atlas":
		if Guide.map_click(self,point):return
		for index in 5:
			if Rect2(293+index*138,39,124,41).has_point(point): page_to(index)
		if Rect2(874,643,116,40).has_point(point): page_to(4,1.47)
		if Rect2(1008,643,52,40).has_point(point): change(0.76,board.get_center())
		if Rect2(1160,643,52,40).has_point(point): change(1.33,board.get_center())
		if level==4 and game.in_town and not board.has_point(point):
			TownAtlas.click(self,point)
			return
		if level==4 and game.on_ridge and not board.has_point(point):
			if locked and Rect2(952,547,256,45).has_point(point):
				var destination=locked.world
				game.ridge.looking=false
				game.overview=false
				show_panel("")
				game.hero.navigate(destination)
				return
			var site = hit(point)
			if site:
				var unlock = locked==site
				pan = board.size*0.5-RidgeAtlas.map_point(site.world)*factor()
				constrain()
				locked = null if unlock else site
			return
		if board.has_point(point):
			var place = hit(point)
			locked = null if locked==place else place
			hover_at = point
			if event.double_click and place and level<4:
				if place.flag=="home" or (level==3 and place.name==game.data.maps[local_index()].title):
					page_to(level+1)

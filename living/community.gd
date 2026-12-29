extends CanvasLayer

const Ledger=preload("res://living/book.gd")
const SPOTS=[
	["garden","山田 · 种菜",Vector2(-6.65,2.55),1.54],
	["yard","小院 · 喂养",Vector2(-.3,3.),1.08],
	["mill","水车磨坊",Vector2(-.17,-1.62),1.65],
	["field","拾取麦穗",Vector2(46.,3.),2.15],
	["garden","山田 · 种菜",Vector2(11.,4.72),1.6],
	["market","摆摊 · 卖菜",Vector2(126.,4.),2.26],
	["shore","捡拾石料",Vector2(182.,36.),2.4],
	["hill","采集木材与草药",Vector2(174.,-90.),3.],
	["summit","采摘灵芝",Vector2(139.,-193.),3.],
	["sect","唐门 · 送货",Vector2(162.75,-157.25),1.5],
	["sect","唐门 · 送货",Vector2(160.75,-155.75),1.5],
	["sect","唐门 · 送货",Vector2(165.75,-156.75),1.5],
	["sect","唐门 · 送货",Vector2(168.25,-154.75),1.5],
	["gate","北门 · 协助清雪",Vector2(182.,-69.),3.6]
]
var game
var book=Ledger.new()
var host:SubViewportContainer
var annex:SubViewport
var location=""
var switching=false
var door=ColorRect.new()
var shown=""
var prior_3d=false

func _ready():
	layer=24
	book.game=game
	book.hide()
	add_child(book)
	door.color=Color("142628")
	door.hide()
	add_child(door)
	door.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	door.draw.connect(_paint)

func _paint():
	door.draw_texture_rect(preload("res://dawn/creek.png"),Rect2(0,0,1280,720),false,Color(1.,1.,1.,.25))
	door.draw_string(game.ui.font,Vector2(0,364),shown,HORIZONTAL_ALIGNMENT_CENTER,1280,34,Color("ffe3a1"))

func book_open():return is_instance_valid(book) and book.visible and book.is_inside_tree()
func in_annex():return is_instance_valid(host)
func busy():return switching or in_annex() or book_open()

func can_open():
	if switching or not game:return false
	if game.world_time.preview>=0:
		game.notice("按 F9 离开时辰预览，再打开生活簿。")
		return false
	if game.farewell_preview or game.bridge_preview or game.trail_demo:
		game.notice("剧情试玩不写存档，请从主菜单进入田园生活。")
		return false
	return not (game.farewell or game.bridge_scene or game.dialogue.speaker or game.ui.mode or game.arriving or game.preparing)

func pause_world():
	game.hero.route.clear()
	game.press=null
	game.drag=false
	game.ui.hide()
	game.reflected.render_target_update_mode=SubViewport.UPDATE_DISABLED

func open_book(tab=0):
	if not can_open():return
	pause_world()
	if in_annex():
		host.mouse_filter=Control.MOUSE_FILTER_IGNORE
		annex.process_mode=Node.PROCESS_MODE_DISABLED
	book.open(tab)

func close_book():
	book.hide()
	if in_annex():
		annex.process_mode=Node.PROCESS_MODE_INHERIT
		host.mouse_filter=Control.MOUSE_FILTER_STOP
	else:
		game.ui.show()
		game.life_refresh()

func visit(place):
	if in_annex() or not can_open():return
	switching=true
	location=place
	book.hide()
	pause_world()
	shown="山田小筑　·　入田" if place=="garden" else "青溪小院　·　归家"
	door.show()
	door.queue_redraw()
	if DisplayServer.get_name()!="headless":await RenderingServer.frame_post_draw
	_mount.call_deferred()

func _mount():
	prior_3d=game.get_viewport().disable_3d
	game.get_viewport().disable_3d=true
	host=SubViewportContainer.new()
	host.name="Homestead"
	host.size=Vector2(1280,720)
	host.mouse_filter=Control.MOUSE_FILTER_STOP
	annex=SubViewport.new()
	annex.own_world_3d=true
	annex.size=Vector2i(1280,720)
	annex.msaa_3d=Viewport.MSAA_4X
	host.add_child(annex)
	add_child(host)
	move_child(book,-1)
	move_child(door,-1)
	var path="res://living/"+location+"/"+location+".gd"
	var scene=load(path).new()
	scene.name="Visit"
	scene.game=game
	annex.add_child(scene)
	if "graphics" in game:game.graphics.attach_annex(annex,scene)
	if DisplayServer.get_name()!="headless":await RenderingServer.frame_post_draw
	switching=false
	door.hide()

func leave(to_book=false):
	if switching or not in_annex():return
	game.life_changed()
	host.process_mode=Node.PROCESS_MODE_DISABLED
	host.hide()
	host.queue_free()
	host=null
	annex=null
	location=""
	game.get_viewport().disable_3d=prior_3d
	game.ui.show()
	game.life_refresh()
	if to_book:open_book()

func _input(e):
	if switching:
		get_viewport().set_input_as_handled()
	elif book_open():
		get_viewport().set_input_as_handled()
		book.receive(e)

func nearby(point):
	if not game or game.shop.visible or game.overview or game.inside or game.world_time.preview>=0:return ""
	if game.bridge_preview or game.farewell_preview or game.trail_demo:return ""
	for row in SPOTS:
		if row[0]=="gate" and not game.economy.sealed():continue
		if point.distance_to(row[2])<row[3]:return row[1]
	return ""

func interact(choice):
	for row in SPOTS:
		if choice!=row[1]:continue
		match row[0]:
			"garden","yard":visit(row[0])
			"market":open_book(1)
			"mill":open_book(3)
			"sect":open_book(4)
			"gate":open_book(6)
			_:
				game.notice(game.economy.forage(row[0]))
				game.life_changed()
		return true
	return false

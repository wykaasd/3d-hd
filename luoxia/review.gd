extends Node

# A separate playtest entry. Keep save slots and the normal starting scene intact.
const STOPS := [Vector2(164,-142),Vector2(164,-149),Vector2(151,-117),Vector2(182,-76),
	Vector2(121,-152),Vector2(164,-184),Vector2(203,-184),Vector2(139,-187),Vector2(164,-171)]
var game
var caption:Control

# Keep the player's normal HUD setting when leaving the mountain outlook.
class EstateTitle extends Control:
	var brush=SystemFont.new()
	func _ready():
		mouse_filter=MOUSE_FILTER_IGNORE
		brush.font_names=PackedStringArray(["KaiTi","STKaiti","Microsoft YaHei"])
	func _draw():
		var gold:=Color("efd193")
		var rice:=Color("fff0cc")
		var dark:=Color("122128de")
		draw_rect(Rect2(29,31,244,64),dark)
		draw_rect(Rect2(29,31,3,64),gold)
		draw_rect(Rect2(46,40,22,46),Color("9e3424"))
		for i in 3:
			draw_string(brush,Vector2(50,53+i*14),"落霞岭"[i],HORIZONTAL_ALIGNMENT_LEFT,-1,13,rice)
		draw_string(brush,Vector2(85,75),"唐 门 山 城",HORIZONTAL_ALIGNMENT_LEFT,-1,29,rice)
		draw_rect(Rect2(263,658,754,39),dark)
		for x in [263.,1015.]:
			draw_rect(Rect2(x,658,2,39),gold)
		draw_string(brush,Vector2(263,684),"WASD  入山　　1  山门　　5  百炼坊　　6  千机殿　　7  天机阁　　0  全景　　H  隐藏",
			HORIZONTAL_ALIGNMENT_CENTER,754,17,rice)

func _ready():
	game=preload("res://main.tscn").instantiate()
	if not game.checks:
		game.farewell_preview=true
		game.town_overview_start=true
	add_child(game)
	if game.checks: return
	while game.preparing: await get_tree().process_frame
	var overlay:=CanvasLayer.new()
	add_child(overlay)
	caption=EstateTitle.new()
	overlay.add_child(caption)
	var entry:=OS.get_cmdline_user_args().has("--ridge")
	visit_stop(3 if entry else 0)
	if not entry:overlook()

func _process(_delta):
	if not caption:return
	var scenic:bool=game.overview and game.ridge.school.panorama and not game.ui.mode
	game.ui.visible=not scenic
	caption.visible=scenic and not game.ui.clean

func overlook():
	game.hero.route.clear()
	game.ridge.reveal=0.
	game.ridge.looking=false
	game.ridge.school.panorama=true
	game.overview=true
	game.orbit=0.
	game.zoom=1.
	game.update_view(0.,true)

func visit_stop(index:int):
	var hero=game.hero
	hero.route.clear()
	hero.warp(STOPS[index])
	hero.heading=Vector2.UP
	hero.move(0.,Vector2.ZERO,false,0.)
	game.orbit=0.
	game.zoom=1.
	game.overview=false
	game.ridge.looking=false
	game.ridge.reveal=0.
	game.press=null
	game.update_view(0.,true)
	game.update_people(0.)

func _input(event):
	if not game or game.preparing or not game.ui or not game.on_ridge: return
	if game.ui.mode or game.dialogue.speaker or game.checks:return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode>=KEY_1 and event.keycode<=KEY_9:
			visit_stop(event.keycode-KEY_1)
		elif event.keycode==KEY_0:
			if game.overview and game.ridge.school.panorama:
				game.overview=false
				game.update_view(0.,true)
			else:overlook()

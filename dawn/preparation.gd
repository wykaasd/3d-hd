extends CanvasLayer

# Compatibility compiles variants on their first draw. Exercise actual world
# materials (including reflected and shadow passes) behind the chapter card.
# No input, time advancement, quest triggers, inventory or saves during this pass.
const INK=Color("081b23")
const PAPER=Color("f4e6c9")
const GOLD=Color("ffd995")
const VIEWS=[
	["青溪村", -3.48,2.66,0.], ["家中", -4.,-1.4,.1],
	["溪桥", 3.5,3.,.95], ["东田", 15.5,3.,.26], ["秋收路", 21.,3.,-.85],
	["听风台",35.65,-6.1,-.196], ["藕花汀",56.3,11.78,.55],
	["望山亭", 72.,3.,.48], ["望山亭",73.,3.,1.17], ["城西",76.,3.,.67],
	["城西",80.,3.,-1.36], ["西桥",94.,3.,-.98],
	["清河镇",182.,4.,0.,true], ["百铺街",126.,4.,-.36],
	["百铺街",138.,4.,1.55], ["河埠",179.,40.,2.65], ["石桥",161.,37.,.6],
	["回灯台",182.,79.78,-.024], ["回春堂","Pharmacy"], ["长风驿","Inn"], ["客房","Suite"],
	["春江茶肆","Tea"], ["百炼坊","Forge"], ["云裳坊","Silk"], ["醉月楼","Feast"],
	["北门",182.,-68.,.66], ["北门",182.,-70.,1.12],
	["北山道",182.,-76.,1.35], ["北山道",182.,-78.,.1],
	["照枫湖",174.,-99.,.98], ["照枫湖",177.,-101.,-.32],
	["落霞岭",165.,-139.,.16,true], ["听瀑栈道",134.,-133.,-.41],
	["悬霞石",201.,-163.,-.752], ["唐门",164.,-154.,.38], ["山舍",139.,-193.,.54],
]
var overlay:=Control.new()
var font:Font
var step:=0
var caption:="青溪村"
var heading:="第一章　·　过桥要数人"

func _ready():
	layer=40
	add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter=Control.MOUSE_FILTER_IGNORE
	overlay.draw.connect(draw_card)

func draw_card():
	var center=overlay.size*.5
	overlay.draw_rect(Rect2(Vector2.ZERO,overlay.size),INK)
	overlay.draw_texture_rect(preload("res://dawn/creek.png"),Rect2(Vector2.ZERO,overlay.size),false,Color(1.,1.,1.,.23))
	overlay.draw_rect(Rect2(Vector2.ZERO,overlay.size),Color(.02,.08,.11,.42))
	overlay.draw_string(font,Vector2(0,center.y-24),heading,HORIZONTAL_ALIGNMENT_CENTER,overlay.size.x,31,GOLD)
	var at=center+Vector2(-172,20)
	overlay.draw_rect(Rect2(at,Vector2(344,2)),Color(PAPER,.22))
	overlay.draw_rect(Rect2(at,Vector2(344.*step/VIEWS.size(),2)),GOLD)
	overlay.draw_string(font,Vector2(0,center.y+62),"正在准备　%s　 ·　%d / %d"%[caption,step,VIEWS.size()],HORIZONTAL_ALIGNMENT_CENTER,overlay.size.x,18,PAPER)

func prepare(game):
	if game.trail_demo:heading="青溪初晓　·　山水行记"
	font=game.ui.font
	game.ui.hide()
	await RenderingServer.frame_post_draw
	for view in VIEWS:
		caption=view[0]
		if game.shop.visible:game.switch_shop(false)
		if view.size()==2:
			game.switch_shop(true,"Inn" if view[1]=="Suite" else view[1])
			if view[1]=="Suite":game.change_floor(true)
		else:
			game.hero.warp(Vector2(view[1],view[2]))
			game.overview=view.size()>4
			game.orbit=view[3]
			game.update_view(0.,true)
		step+=1
		overlay.queue_redraw()
		await RenderingServer.frame_post_draw
	game.hospitality.select_room("Inn")
	game.reset(false)
	game.ui.show()
	visible=false
	queue_free()

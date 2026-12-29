extends CanvasLayer
var controls := []
var bar = ProgressBar.new()
var font = SystemFont.new()
var title = Label.new()
var normal = StyleBoxFlat.new()
var active = StyleBoxFlat.new()
var hover = StyleBoxFlat.new()
var scene
const NAMES := ["刺拳","后手直拳","转胯侧踢","巨剑术","拳脚连招"]

func build(stage):
	scene = stage
	font.font_names = ["Microsoft YaHei UI","Microsoft YaHei","Noto Sans CJK SC"]
	for style in [normal,active,hover]:
		style.set_corner_radius_all(4)
		style.border_width_bottom = 2
		style.border_color = Color("b69457")
	normal.bg_color = Color("101d25e9")
	hover.bg_color = Color("36505a")
	active.bg_color = Color("f6d499")
	active.border_color = Color("995427")
	var backing = Panel.new()
	backing.position = Vector2(26,23)
	backing.size = Vector2(278,55)
	backing.add_theme_stylebox_override("panel",normal)
	add_child(backing)
	title.position = Vector2(43,33)
	title.add_theme_font_override("font",font)
	title.add_theme_font_size_override("font_size",22)
	title.add_theme_color_override("font_color",Color("ffe3aa"))
	add_child(title)
	for index in range(5):
		button(Vector2(252+156*index,629),152,44)
	for index in range(4):
		button(Vector2(720+135*index,25),129,38)
	for index in range(5):
		button(Vector2(252+156*index,677),152,32)
	bar.position = Vector2(252,618)
	bar.size = Vector2(776,4)
	bar.show_percentage = false
	bar.add_theme_font_size_override("font_size",1)
	bar.add_theme_stylebox_override("background",normal)
	bar.add_theme_stylebox_override("fill",active)
	add_child(bar)
	bar.size.y = 4
	sync()

func button(point,width,height):
	var item = Button.new()
	add_child(item)
	item.position = point
	item.size = Vector2(width,height)
	item.focus_mode = Control.FOCUS_NONE
	item.add_theme_font_override("font",font)
	item.add_theme_font_size_override("font_size",18 if height==44 else 15)
	item.add_theme_stylebox_override("hover",hover)
	item.add_theme_stylebox_override("pressed",active)
	item.add_theme_color_override("font_hover_color",Color.WHITE)
	item.pressed.connect(scene.command.bind(controls.size()))
	controls.append(item)

func sync():
	title.text = "演武台   /   "+NAMES[scene.move]
	var names = ["Tab  "+("俯视" if scene.overhead else "侧面"),"S   "+("0.35 ×" if scene.slow else "1.0 ×"),"F   特效"+("开" if scene.effects else "关"),"H   隐藏界面","空格   重播","P   "+("继续" if scene.paused else "暂停"),"←   上一帧","→   下一帧","A   连播"+("开" if scene.looping else "关")]
	for index in controls.size():
		var item = controls[index]
		item.visible = not scene.live or index<9
		item.mouse_filter = Control.MOUSE_FILTER_IGNORE if scene.live and index in [0,3] else Control.MOUSE_FILTER_STOP
		item.position.y = (653 if scene.live else 629) if index<5 else item.position.y
		if scene.live and index<9:
			item.text = ["WASD  行走","J  拳·拳·腿","O   巨剑术","Q / R  转镜","B   回放","Tab  视角","回到原位","F   特效"+("开" if scene.effects else "关"),"H   隐藏界面"][index]
			item.add_theme_stylebox_override("normal",normal)
			item.add_theme_color_override("font_color",Color("fff4df"))
			continue
		item.text = str(index+1)+"    "+NAMES[index] if index<5 else names[index-5]
		var selected = index==scene.move
		item.add_theme_stylebox_override("normal",active if selected else normal)
		item.add_theme_color_override("font_color",Color("33200f") if selected else Color("fff4df"))
	bar.position.y = 643 if scene.live else 618
	if not scene.live:
		title.text = NAMES[scene.move]+"   /   B  返回"

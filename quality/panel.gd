extends RefCounted

# The game remains visible alongside this panel. All setting changes,
# including preset selection, flow through the same live graphics controller.
const SCALES = preload("res://quality/graphics.gd").SCALES
const PRESETS = ["轻量", "均衡", "精致"]
const KEYS = ["preset", "scale", "shadow", "reflection", "detail", "post", "aa", "fps"]
const NAMES = ["画质预设", "渲染比例", "场景阴影", "水面倒影", "材质细节", "画面效果", "多重采样", "显示帧率"]
const VALUES = [
	PRESETS, SCALES, ["关闭", "近景", "完整"],
	["天光", "简化", "实时"], ["简约", "自然", "细腻"], ["柔和", "标准", "细致"],
	["关闭", "2×", "4×"], ["关闭", "开启"],
]
const HELP = [
	"选用整套画质，或逐项调整细节。",
	"超过 100% 可细化远景，显卡负担也会增加。",
	"近景只绘制角色周围的阴影。",
	"实时倒影会随视角变化，较耗显卡性能。",
	"观察木纹、石面与瓦片的细节变化。",
	"对照光晕、色调与画面锐度。",
	"提高采样可减轻锯齿，边缘平滑始终开启。",
	"在游戏画面中查看每秒绘制的帧数。",
	"恢复均衡画质，替换当前的自定义选项。",
	"更改即时生效，并自动保存。",
]
const RESET = 8
const BACK = 9
const PAPER = Color("f1e7ce")
const GOLD = Color("f5d18b")
const HINT = Color("b5c9bd")
const LINE = Color("ab915d9a")
const ACCENT = Color("285553e3")
var lens:=preload("res://yunxiu/lens_panel.gd").new()
var cursor := 0
var origin := ""
var warning := ""
var hover_preset := -1

static func preset_name(level: int) -> String:
	return PRESETS[level] if level in [0,1,2] else "自定义"

static func next_preset(level: int, step: int) -> int:
	if level < 0:
		return 0 if step < 0 else 2
	return posmod(level+step,PRESETS.size())

func open(previous: String):
	lens.hot=-1
	origin = "pause" if previous == "pause" else ""
	cursor = 0
	hover_preset = -1
	warning = ""

static func row(i: int) -> Rect2:
	if i == 0:
		return Rect2(50,135,334,40)
	if i >= RESET:
		return Rect2(50 if i == RESET else 224,583,160,42)
	return Rect2(49,198+(i-1)*46,336,40)

static func tab(i: int) -> Rect2:
	return Rect2(50+i*114,135,106,40)

func apply_value(ui, field: String, value: int):
	var saved: bool = ui.game.graphics.change(field,value)
	warning = "" if saved else "画质设置保存失败，请重试。"
	ui.queue_redraw()

func adjust(ui, step: int):
	if cursor >= RESET:
		cursor = BACK if cursor == RESET else RESET
		return
	var field: String = KEYS[cursor]
	var value: int = ui.game.graphics.settings[field]
	if cursor == 0:
		value = next_preset(value,step)
	elif field == "scale":
		value = SCALES[posmod(SCALES.find(value)+step,SCALES.size())]
	else:
		value = posmod(value+step,VALUES[cursor].size())
	apply_value(ui,field,value)

func confirm(ui):
	if cursor == BACK:
		ui.show_panel(origin)
	elif cursor == RESET:
		apply_value(ui,"preset",1)
	else:
		adjust(ui,1)

func key(ui, code):
	hover_preset = -1
	match code:
		KEY_ESCAPE, KEY_F5:
			ui.show_panel(origin)
		KEY_UP, KEY_W:
			cursor = posmod(cursor-1,BACK+1)
		KEY_DOWN, KEY_S:
			cursor = posmod(cursor+1,BACK+1)
		KEY_LEFT, KEY_A:
			adjust(ui,-1)
		KEY_RIGHT, KEY_D:
			adjust(ui,1)
		KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
			confirm(ui)
	ui.queue_redraw()

func mouse(ui, event):
	if not event is InputEventMouseMotion and not (event is InputEventMouseButton and event.pressed):
		return
	var point: Vector2 = event.position
	hover_preset = -1
	if lens.mouse(ui,event):return
	for i in BACK+1:
		if not row(i).has_point(point):
			continue
		cursor = i
		if i == 0:
			for level in PRESETS.size():
				if tab(level).has_point(point):
					hover_preset = level
		ui.queue_redraw()
		if event is InputEventMouseMotion:
			return
		if event.button_index == MOUSE_BUTTON_LEFT:
			if i == 0:
				if hover_preset >= 0:
					apply_value(ui,"preset",hover_preset)
			elif i >= RESET:
				confirm(ui)
			else:
				adjust(ui,-1 if point.x < 270 else 1)
		elif i < RESET and event.button_index in [MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_WHEEL_DOWN, MOUSE_BUTTON_WHEEL_UP]:
			adjust(ui,1 if event.button_index == MOUSE_BUTTON_WHEEL_UP else -1)
		return

func text(ui, words: String, x: float, baseline: float, size: int, tint: Color, width := -1.):
	var align := HORIZONTAL_ALIGNMENT_CENTER if width > 0 else HORIZONTAL_ALIGNMENT_LEFT
	ui.draw_string(ui.font,Vector2(x,baseline),words,align,width,size,tint)

func chevron(ui, x: float, y: float, side: int, color: Color):
	var tip := Vector2(x+side*3,y)
	ui.draw_polyline(PackedVector2Array([tip+Vector2(-side*6,-6),tip,tip+Vector2(-side*6,6)]),color,1.65,true)

func heading(ui):
	# A small moonlit mountain wash above the controls.
	ui.draw_circle(Vector2(338,65),15,Color("f1cc83ce"),true,-1.,true)
	for level in 3:
		var ridge := PackedVector2Array([Vector2(200,97)])
		for k in 96:
			var x := 200.+k*2.
			var wave := (sin(.044*x+1.82*level)+.32*sin(.11*x+level)+.09*sin(.39*x))*13.
			var rise := smoothstep(200.,280.,x)*maxf(2.,29.+wave-7.8*level)
			ridge.append(Vector2(x,96.-rise))
		ridge.append(Vector2(390,97))
		ui.draw_colored_polygon(ridge,[Color("708980"),Color("416865"),Color("1e4548")][level])
	ui.draw_line(Vector2(45,97),Vector2(390,97),LINE,1.)
	text(ui,"画 质 设 置",52,78,29,GOLD)

func draw(ui):
	lens.draw(ui,self)
	var settings: Dictionary = ui.game.graphics.settings
	var level: int = settings.preset
	var frame := Rect2(24,25,386,670)
	ui.draw_rect(frame.grow(3),Color("04111438"))
	ui.draw_rect(frame,Color("0c2025ef"))
	ui.draw_rect(frame,Color("cba569"),false,1.4,true)
	ui.draw_rect(frame.grow(-7),Color("89734d99"),false,1.,true)
	heading(ui)
	text(ui,NAMES[0],53,123,17,GOLD if cursor == 0 else HINT)
	if level < 0:
		text(ui,"自定义",320,123,17,GOLD)
	for i in PRESETS.size():
		var selected := i == level
		var hover := hover_preset == i
		var bounds := tab(i)
		ui.draw_rect(bounds,ACCENT if selected else Color("234043") if hover else Color("112d31"))
		var focused := cursor == 0 and (selected or level < 0)
		ui.draw_rect(bounds,GOLD if focused or hover else LINE,false,1.5 if focused else 1.,true)
		text(ui,PRESETS[i],bounds.position.x,162,20,GOLD if selected or hover else PAPER,bounds.size.x)
		if selected:
			ui.draw_line(bounds.end-Vector2(68,4),bounds.end-Vector2(38,4),GOLD,2.)
	for i in range(1,KEYS.size()):
		var box := row(i)
		var y := box.get_center().y
		var active := cursor == i
		if active:
			ui.draw_rect(box,ACCENT)
			ui.draw_rect(Rect2(box.position,Vector2(3,40)),GOLD)
		var tint := GOLD if active else PAPER
		var value: int = settings[KEYS[i]]
		var label: String = str(value)+"%" if i == 1 else VALUES[i][value]
		text(ui,NAMES[i],65,y+6,19,tint)
		chevron(ui,226,y,-1,GOLD if active else HINT)
		text(ui,label,242,y+6,19,tint,107.)
		chevron(ui,365,y,1,GOLD if active else HINT)
	ui.draw_line(Vector2(50,530),Vector2(384,530),LINE,1.)
	text(ui,warning if warning else HELP[cursor],50,559,16,Color("ffb390") if warning else HINT,334.)
	for i in [RESET,BACK]:
		var bounds := row(i)
		var active: bool = cursor == i
		ui.draw_rect(bounds,ACCENT if active else Color("112d31"))
		ui.draw_rect(bounds,GOLD if active else LINE,false,1.,true)
		text(ui,"恢复默认" if i == RESET else "返 回",bounds.position.x,610,19,GOLD if active else PAPER,160.)
	text(ui,"↑↓ 选择　←→ 调整　Enter 确认　Esc 返回",43,660,15,HINT,348.)

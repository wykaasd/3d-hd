extends Control
## 本控件不改游戏状态。格子只是行动列表的另一个入口，隐藏的移动项也可以点击。
## 界面与控制器之间的坐标从 1 起，控件内部用 0 基。空白格不占用点击范围。
signal chosen(id: String)
signal hovered(tip: String)

const INK := Color("#102726")
const BRASS := Color("#edcf94")
const JADE := Color("#9bdfc6")
const VERMILION := Color("#dc6952")
const PAPER := Color("#f7e8c2")
const MUTED := Color("#a2bfb5")
const EDGE := Color("#557d70")
const VALLEY := preload("res://art/moon.png")
const VOID := Vector2i(-1, -1)

var _main := SystemFont.new()
var _script := SystemFont.new()
var _dims := Vector2i.ZERO
var _first := Vector2i.ONE
var _letters := false
var _tiles := {}
var _pins := {}
var _links := {}
var _by_action := {}
var _preview := ""
var _usable: Array[Vector2i] = []
var _hero := VOID
var _focus := VOID
var _down := VOID
var _from_keys := false
var _last_tip := ""
var _legend := ""
var _legend_lines := PackedStringArray()
var _step := Vector2.ONE
var _plot := Rect2()
var _footer := 0.0
var _small := 18
var _has_danger := false
var _layout_valid := false
var daylight := true:
	set(value):
		if value == daylight: return
		daylight = value
		queue_redraw()
var low_motion := false:
	set(value):
		low_motion = value
		if value: _settle()
var _cast
var _figures := {}
var _stride := {}
var _battle := 0
var _clock := 0.0
const STEP_TIME := 0.245
const ROLES := {"我":"三师弟","顾":"顾嘉诚","唐":"唐明伟","谭":"谭祥贵","魂":"残魂","甲":"木甲","盲":"木甲","客":"驿卒"}

func _init() -> void:
	_main.font_names = PackedStringArray(["Microsoft YaHei", "Noto Sans SC", "PingFang SC", "Noto Sans CJK SC"])
	_script.font_names = PackedStringArray(["KaiTi", "STKaiti", "Noto Serif SC", "Songti SC", "Noto Serif CJK SC"])
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = FOCUS_NONE
	clip_contents = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	set_process(false)
	if ResourceLoader.exists("res://art/actors.gd"):
		_cast = load("res://art/actors.gd")
	resized.connect(_layout)
	mouse_exited.connect(_leave)
	visibility_changed.connect(clear_pointer)

func present(data: Dictionary, actions: Array) -> void:
	var old_dims := _dims
	var old_origin := _first
	clear_pointer()
	_tiles.clear()
	_pins.clear()
	_links.clear()
	_by_action.clear()
	_preview = ""
	_usable.clear()
	_hero = VOID
	_has_danger = false
	var choices := {}
	for item in actions:
		if item is Dictionary and not str(item.get("id", "")).is_empty():
			choices[str(item.id)] = item
	var rows = data.get("rows", [])
	_dims = Vector2i(0, rows.size())
	for y in rows.size():
		var line := str(rows[y])
		_dims.x = maxi(_dims.x, line.length())
		for x in line.length():
			if line[x] == " ": continue
			_tiles[Vector2i(x,y)] = line[x]
			if line[x] == "~": _has_danger = true
	_first = Vector2i.ONE
	_legend = str(data.get("legend", "")).strip_edges()
	var found_origin := false
	for pin in data.get("cells", []):
		if not pin is Dictionary: continue
		var q := Vector2i(int(pin.get("x",0))-1, int(pin.get("y",0))-1)
		if not _tiles.has(q): continue
		# 多层标记以后画的文字为准，保留同格上已绑定的合法动作。
		_pins[q] = pin
		if str(pin.get("text","")) == "我": _hero = q
		var key := str(pin.get("id",""))
		if not choices.has(key): continue
		_links[q] = choices[key]
		# 终章按母图坐标显示数字。裁切范围只用于绘图，不修改行动 id。
		if not found_origin and key.begins_with("move_"):
			var bits := key.split("_")
			if bits.size() == 3 and bits[1].is_valid_int() and bits[2].is_valid_int():
				_first = Vector2i(int(bits[1]), int(bits[2])) - q
				found_origin = true
	for q in _links:
		if not _links[q].get("disabled",false):
			_usable.append(q)
			var id: String = _links[q].id
			if not _by_action.has(id): _by_action[id] = []
			_by_action[id].append(q)
	if data.has("origin") and data.origin.size() >= 2:
		_first = Vector2i(int(data.origin[0]),int(data.origin[1]))
	elif not found_origin:
		# 用尽移动点数的轮次没有移动项，仍须显示同一套坐标。
		match _dims:
			Vector2i(25,9): _first = Vector2i(4,13)
			Vector2i(27,14): _first = Vector2i(3,8)
			Vector2i(22,6): _first = Vector2i(6,1)
	_letters = bool(data.get("letters", _uses_letter_coords()))
	_stage_figures(data,choices,old_dims == _dims and old_origin == _first)
	_layout()

func _settle() -> void:
	_stride.clear()
	_clock = 0
	set_process(false)
	queue_redraw()

func _process(delta: float) -> void:
	_clock += delta
	if _clock >= STEP_TIME or not is_visible_in_tree():
		_settle()
	else:
		queue_redraw()

func _stage_figures(data: Dictionary, choices: Dictionary, same: bool) -> void:
	_settle()
	var previous := _figures
	_figures = {}
	_battle = 0
	if _hero == VOID or _cast == null: return
	if _first == Vector2i(4,13) and _dims == Vector2i(25,9): _battle = 1
	if _first == Vector2i(3,8) and _dims == Vector2i(27,14): _battle = 2
	if _first == Vector2i(6,1) and _dims == Vector2i(22,6): _battle = 3
	if _first == Vector2i(11,9) and _dims.y == 10: _battle = 4
	# 保留药盘、称斗、账格等抽象盘面的文字。行走地图、实战与告别才上演员。
	var moving := choices.has("left") or choices.has("right") or choices.has("up") or choices.has("down")
	if not (_battle or moving or data.has("origin")): return
	for p in _tiles:
		var pin: Dictionary = _pins.get(p,{})
		var tag := str(pin.get("text",_tiles[p]))
		if not ROLES.has(tag): continue
		var name_key: String = ROLES[tag]
		if tag=="谭" and _battle: name_key="铁骨毒傀"
		var tint := Color.from_string(str(pin.get("color","")),JADE)
		if tag=="我": tint = Color("#ffd482")
		var face := Vector2(1,1) if tag=="我" else Vector2(-1,1)
		if _battle:
			face = Vector2(1,-1) if tag=="我" else (Vector2(-1,-1) if tag=="顾" else Vector2.DOWN)
		_figures[p] = [name_key,tag,tint,face]
		if not same or low_motion: continue
		for origin in previous:
			if previous[origin][0]!=name_key: continue
			var d := Vector2(p-origin)
			if d.length_squared() < 0.5:
				_figures[p][3] = previous[origin][3]
			elif absf(d.x)+absf(d.y) <= 4:
				# 仅显示最后半步的收势，急转、撤回不在两格间划过阻挡或其他演员。
				_stride[p] = d.normalized()
				_figures[p][3] = d.normalized()
				set_process(true)
			break

func _uses_letter_coords() -> bool:
	if _first != Vector2i.ONE or _dims.x > 26: return false
	for i in range(1, _legend.length()):
		if _legend[i-1] >= "A" and _legend[i-1] <= "Z" and (_legend[i].is_valid_int() or _legend[i]=="、"):
			return true
	return false

func clear_pointer() -> void:
	_down = VOID
	_from_keys = false
	_select(VOID)

## 右栏预览只描边，绝不抢走棋盘的键盘焦点或触发点击。
func preview_action(id: String) -> void:
	if id == _preview: return
	_preview = id
	queue_redraw()

func action_coord(id: String) -> String:
	var cells: Array = _by_action.get(id,[])
	return _coord(cells[0]) if cells.size()==1 else ""

func has_choices() -> bool:
	return not _usable.is_empty()

func _leave() -> void:
	if not _from_keys: _select(VOID)

func _select(q: Vector2i) -> void:
	if _focus == q: return
	_focus = q
	mouse_default_cursor_shape = CURSOR_POINTING_HAND if _usable.has(q) and not _from_keys else CURSOR_ARROW
	var tip := ""
	if _links.has(q):
		var a: Dictionary = _links[q]
		tip = str(a.get("tip","")).strip_edges()
		if tip.is_empty(): tip = str(a.get("label",""))
		if a.get("disabled",false): tip = "暂不可用　" + tip
	if _last_tip != tip:
		_last_tip = tip
		hovered.emit(tip)
	queue_redraw()

func _hit(pos: Vector2) -> Vector2i:
	if not _layout_valid or not _plot.has_point(pos): return VOID
	var q := Vector2i(((pos-_plot.position)/_step).floor())
	return q if _tiles.has(q) else VOID

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_from_keys = false
		_select(_hit(event.position))
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_from_keys = false
		var q := _hit(event.position)
		_select(q)
		accept_event()
		if event.pressed:
			_down = q
			queue_redraw()
		else:
			var matched := _down == q
			_down = VOID
			queue_redraw()
			if matched: accept_cell()

func accept_cell() -> bool:
	if not _usable.has(_focus): return false
	var a: Dictionary = _links[_focus]
	if a.get("disabled",false): return false
	chosen.emit(str(a.id))
	return true

## 方向控制由主控分配。优先移向同一行或列最近的可选点，其次搜索斜前方。
## 不穿越边界回绕，避免键盘误选例如封笼前的最后一步。
func navigate(dx: int, dy: int) -> bool:
	if _usable.is_empty(): return false
	_from_keys = true
	_down = VOID
	var basis := _focus if _focus != VOID else _hero
	var best := VOID
	var cheap := INF
	var dir := Vector2i(signi(dx),signi(dy))
	if basis != VOID and dir != Vector2i.ZERO:
		for q in _usable:
			var diff := q-basis
			var along := dir.x*diff.x + dir.y*diff.y
			if along <= 0: continue
			var side := absi(dir.y*diff.x - dir.x*diff.y)
			var cost := float(along + 3*side)
			if cost < cheap:
				cheap = cost
				best = q
	if best == VOID and not _usable.has(_focus):
		if basis == VOID: basis = Vector2i((_dims.x-1)/2.0,(_dims.y-1)/2.0)
		for q in _usable:
			var cost := q.distance_squared_to(basis)
			if cost < cheap:
				cheap = cost
				best = q
	if best != VOID: _select(best)
	return _usable.has(_focus)

func _text_width(font: Font, text: String, fs: int) -> float:
	return font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x

func _wrap(text: String, width: float, fs: int) -> PackedStringArray:
	var lines := PackedStringArray()
	var part := ""
	for c in text:
		if c == "\n" or (not part.is_empty() and _text_width(_main,part+c,fs)>width):
			lines.append(part.strip_edges())
			part = ""
		if c != "\n": part += c
	if not part.is_empty(): lines.append(part.strip_edges())
	return lines

func _layout() -> void:
	_layout_valid = false
	queue_redraw()
	if _dims.x < 1 or _dims.y < 1 or size.x < 120.0 or size.y < 100.0: return
	_small = clampi(roundi(size.x/52.0),13,19)
	_legend_lines = _wrap(_legend, size.x-68, _small)
	while _legend_lines.size() > 2 and _small > 13:
		_small -= 1
		_legend_lines = _wrap(_legend, size.x-68, _small)
	_footer = size.y - (49 + (_small+7)*_legend_lines.size())
	var available := Vector2(size.x-88.0,_footer-54.0)
	if available.x < _dims.x*3 or available.y < _dims.y*3: return
	var span := available / Vector2(_dims)
	var unit := minf(minf(span.x,span.y),175.0)
	_step = span.min(Vector2(unit*1.18,unit*1.13)).floor()
	var field := _step*Vector2(_dims)
	var middle := Vector2(size.x*0.5,(_footer+19.0)*0.5)
	_plot = Rect2((middle-field*0.5).round(),field)
	_layout_valid = true

func _column(q: int) -> String:
	return String.chr(64+_first.x+q) if _letters else str(q+_first.x)

func _coord(p: Vector2i) -> String:
	if _letters: return _column(p.x)+str(p.y+_first.y)
	return "(%d,%d)" % [p.x+_first.x,p.y+_first.y]

func _type(text: String, pos: Vector2, fs: int, color: Color, width: float, centered: bool = true, brush: bool = false) -> void:
	if text.is_empty() or width < 2.0: return
	var f: Font = _script if brush else _main
	if brush and not f.has_char(text.unicode_at(0)): f = _main
	while fs > 10 and _text_width(f,text,fs) > width: fs -= 1
	var base := pos + Vector2(-width/2.0 if centered else 0.0,(f.get_ascent(fs)-f.get_descent(fs))*0.5)
	draw_string(f,base.round(),text,HORIZONTAL_ALIGNMENT_CENTER if centered else HORIZONTAL_ALIGNMENT_LEFT,width,fs,color)

func _brackets(r: Rect2, ln: float, w: float, c: Color) -> void:
	for sign_vec in [Vector2(1,1),Vector2(1,-1),Vector2(-1,1),Vector2(-1,-1)]:
		var start: Vector2 = r.get_center() - r.size*0.5*sign_vec
		draw_line(start,start+Vector2(sign_vec.x*ln,0),c,w)
		draw_line(start,start+Vector2(0,sign_vec.y*ln),c,w)

func _diamond(p: Vector2, radius: float, c: Color) -> void:
	draw_colored_polygon(PackedVector2Array([p+Vector2.LEFT*radius,p+Vector2.UP*radius,p+Vector2.RIGHT*radius,p+Vector2.DOWN*radius]), c)

func _corners() -> void:
	# 铜护角，沿面板四角作镜像。
	for side in [Vector2(1,1),Vector2(1,-1),Vector2(-1,1),Vector2(-1,-1)]:
		var start: Vector2 = (size-Vector2.ONE*12.0)*(Vector2.ONE-side)*0.5 + Vector2.ONE*6.0
		var points := PackedVector2Array()
		for q in [Vector2(0,23),Vector2(0,0),Vector2(23,0),Vector2(23,5),Vector2(6,5),Vector2(6,16),Vector2(11,16),Vector2(11,10)]:
			points.append(start + side*q)
		draw_polyline(points,Color("#beaa75"),1.6)
		_diamond(start+side*Vector2(16,12),2.0,EDGE)

func _cuts(r: Rect2, c: Color) -> void:
	# 斜线与矩形手工求交，保证狭长格子的纹理不侵占邻格。
	var h := r.size.y
	var stride := clampf(minf(h,r.size.x)*0.31,6.0,14.0)
	var i := stride*0.5
	while i < h+r.size.x:
		var start := Vector2(maxf(0,i-h),minf(i,h))
		var end := Vector2(minf(i,r.size.x),maxf(0,i-r.size.x))
		draw_line(r.position+start,r.position+end,c,1.5,true)
		i += stride

func _draw_figure(p: Vector2i, box: Rect2) -> void:
	var item: Array = _figures[p]
	var moving := _stride.has(p)
	var r := minf(_clock/STEP_TIME,1.0) if moving else 1.0
	var unit := minf(box.size.x,box.size.y)
	var team: Color = item[2]
	var who: String = item[0]
	var mark: String = item[1]
	var frame: Texture2D = _cast.iso(who,item[3],moving,false,floori(r*5.0))
	if not frame:
		_type(mark,box.get_center(),int(unit*0.6),team,unit)
		return
	var center := box.get_center()
	var selected := _focus==p and _usable.has(p)
	var sole := Vector2(center.x-unit*.082, box.end.y-unit*.095)
	var animated := sole
	if moving: animated -= _stride[p] * unit * 0.46*pow(1.0-r,2.0)
	# 铜底座、本人金环、同门玉环、敌手朱环。位置以格为准，不参与点击。
	var w := clampf(unit*.052,1.5,3.0)
	var ring := Color("#fff6c9") if selected else team
	draw_set_transform(sole,0,Vector2(1,.33))
	draw_circle(Vector2.ZERO,unit*.41,Color("#051513"),true,-1.0,true)
	draw_circle(Vector2.ZERO,unit*.38,ring,false,w,true)
	draw_set_transform(Vector2.ZERO)
	if moving:
		draw_arc(sole-Vector2(0,unit*.25),unit*(.22+.25*r),-PI*.8,PI*.7,16,Color(team,1.0-r),w,true)
	# 以原图 (32,58) 的鞋底为锚。小格优先用足图高，不拉宽角色。
	var side := roundf(minf(152.0,unit*1.06))
	var frame_box := Rect2((animated-Vector2(.5,58.0/64.0)*side).round(),Vector2.ONE*side)
	var glow := Color("#83ffd884") if mark=="魂" else Color(team,.43)
	for off in [Vector2.LEFT,Vector2.RIGHT,Vector2.UP]:
		draw_texture_rect(frame,Rect2(frame_box.position+off*maxf(1,roundf(unit/55)),frame_box.size),false,glow)
	draw_texture_rect(frame,frame_box,false,Color.WHITE)
	var badge := clampf(unit*.43,16,31)
	var mid := Vector2(box.end.x-badge*.49,box.end.y-badge*.58).round()
	draw_circle(mid,badge*.56,Color("#0a1b1e"),true,-1,true)
	draw_circle(mid,badge*.5,team,true,-1,true)
	_type(mark,mid,roundi(badge*.87),Color("#071d20"),badge)
	if selected: _brackets(box,unit*.28,2.0,PAPER)

func _stage_ink() -> void:
	# 在棋盘孔隙中透出机关铜盘。识海用镜面水纹和悬浮魂火。
	var center := _plot.get_center()
	var spirit := _battle==3
	var accent := Color("#55cfc0") if spirit else Color("#c78858")
	var radius := minf(size.x*.31,_footer*.45)
	for r in [1.0,.978,.71,.35]:
		draw_arc(center,radius*r,0,TAU,96,Color(accent,.17),1,true)
	for i in 64:
		var n := Vector2.RIGHT.rotated(TAU*i/64.0)
		draw_line(center+n*radius*.97,center+n*radius*(.91 if i%8==0 else .95),Color(accent,.20),2)
	for sign_x in [-1,1]:
		for v in 3:
			var root := Vector2(center.x+sign_x*(radius+v*24),center.y)
			_diamond(root,6.0-v,Color(accent,.24))
			_diamond(root,3.5-v,INK)
	if spirit:
		for i in 38:
			var x := 47+posmod(i*223,int(size.x-94))
			var y := 31+posmod(i*37,39)
			if i%2==1: y = int(_footer)-y
			_diamond(Vector2(x,y),1+i%3,Color(accent,.35))
		for y in [_plot.position.y-51, _plot.end.y+48]:
			if y < 25 or y > _footer-25: continue
			for sign_x in [-1,1]:
				for line in 3:
					var pts := PackedVector2Array()
					for t in 44:
						var height := 6*sin(t*.25+line*.35)+t*.14
						pts.append(Vector2(center.x+sign_x*(60+t*7),y+height+line*4))
					draw_polyline(pts,Color(accent,.25-.07*line),1.5,true)
				var flame_at := Vector2(center.x+sign_x*35,y)
				_flame(flame_at,1.8,accent)
	else:
		for side in [-1,1]:
			for i in 4:
				var p := Vector2(center.x+side*(size.x*.5-78-i*63),_plot.position.y-28)
				if _battle==2: p.y = _plot.end.y+16
				if p.y<22 or p.y>_footer-10: continue
				_flame(p,1.1,Color("#e19165"))

func _flame(p: Vector2, h: float, c: Color) -> void:
	draw_circle(p,h*10,Color(c,.055))
	draw_circle(p,h*6,Color(c,.13))
	draw_rect(Rect2(p+Vector2(-2,-4)*h,Vector2(4,5)*h),Color(c,.8))
	draw_rect(Rect2(p+Vector2(-1,-6)*h,Vector2(2,6)*h),c)
	draw_rect(Rect2(p+Vector2(0,-8)*h,Vector2(1,3)*h),c)
	draw_rect(Rect2(p+Vector2(-1,-2)*h,Vector2(2,4)*h),PAPER)

func _detail(p: Vector2i, r: Rect2, t: String) -> void:
	var u := minf(r.size.x,r.size.y)
	var mid := r.get_center()
	if t in ["西","东","实","印","心"] and _battle==3:
		var rune := BRASS if t in ["印","心"] else Color("#7dddca")
		_diamond(mid,u*.49,Color(rune,.42))
		_diamond(mid,u*.45,Color("#10342f"))
		if t=="实": draw_circle(mid,u*.39,rune,false,1.5,true)
	elif t in ["灯","火"]:
		_flame(r.position+Vector2(.16,.88)*r.size,u*.024,Color("#ffae59"))
		draw_line(r.position+Vector2(.1,.07)*r.size, r.position+Vector2(.9,.07)*r.size, Color("#bf874f"),1.3)
	elif t in ["毒","瘴","○","雾","烟"]:
		var tone := Color("#d09ad7") if t in ["雾","瘴"] else Color("#ef9270")
		for i in 3:
			var pos := r.position+Vector2(.19+i*.25,.85-.035*(i%2))*r.size
			draw_circle(pos,u*(.068+i*.012),Color(tone,.4))
			draw_rect(Rect2(pos-Vector2.ONE*u*.024,Vector2.ONE*u*.048),tone)
	elif t=="阶":
		for i in 3:
			var pos := r.position + Vector2(.09,.22+i*.27)*r.size
			draw_line(pos,pos+Vector2(u*.81,0),Color("#b8ecd153"),1.5)
	elif t=="网":
		for i in range(1,4):
			var at := u*.25*i
			var ink := Color("#7ddbae50")
			draw_line(r.position+Vector2(at,0), r.end-Vector2(0,at),ink,1.2)
			draw_line(r.position+Vector2(0,at), r.end-Vector2(at,0),ink,1.2)
	elif t.is_empty() and _tiles[p]=="." and not _usable.has(p):
		# 轻微的砖面缺角和刻痕，不生成新的游戏符号。
		var seed_ix := posmod(p.x*11+p.y*17+p.x*p.y,9)
		if seed_ix<5:
			var start := r.position+Vector2(.12+seed_ix*.1,.20+.14*seed_ix)*r.size
			draw_line(start,start+Vector2(u*.17,-1),Color("#85cdbc29"),1.4)
			draw_line(start+Vector2(2,2.5),start+Vector2(u*.22,1.2),Color("#0c101838"),1.3)

func _draw_tile(p: Vector2i) -> void:
	var box := Rect2(_plot.position+Vector2(p)*_step,_step).grow(-1)
	var unit := minf(box.size.x,box.size.y)
	var center := box.get_center()
	var ch: String = _tiles[p]
	var pin: Dictionary = _pins.get(p,{})
	var wall := ch == "#"
	var risk := ch == "~"
	var usable := _usable.has(p)
	var blocked := _links.has(p) and not usable
	var t := str(pin.get("text", "" if ch in [".","#","~"] else ch))
	var light := Color.from_string(str(pin.get("color","")),PAPER)
	var active := p == _focus
	var fill := Color("#324c48") if (p.x+p.y)%2 else Color("#37524e")
	if _battle in [1,2,4]:
		var top := p.y+_first.y < 13
		var stone := Color("#3a4644") if top else Color("#293638")
		if p.x+_first.x in [13,19] and top: stone = Color("#4a4940")
		fill = stone.lerp(Color("#6e5550"),0.055*((p.x*7+p.y*5)%3))
	elif _battle==3:
		fill = Color("#183b42") if (p.x+p.y)%2 else Color("#1a4047")
	if wall: fill = Color("#152c2e")
	if usable: fill = Color("#216957")
	if risk: fill = Color("#722e27")
	var selected := active and usable
	if selected:
		fill = Color("#bd9b56") if _down==p else BRASS
		if not risk: light = INK
	elif active:
		fill = fill.lightened(0.06)
	elif _focus != VOID and (p.x==_focus.x or p.y==_focus.y):
		fill = fill.lerp(PAPER,0.06)
	if not (selected or wall or risk):
		var bias := ((p.x*17+p.y*37)%5)*.014
		fill=fill.lerp(Color("#8da692"),bias)
	draw_rect(box,fill)
	var w := clampf(unit/36,1,3)
	if wall:
		_cuts(box.grow(-2),Color("#2d4240"))
		draw_rect(box.grow(-0.5),Color("#536460"),false,1)
	elif risk:
		_cuts(box.grow(-1),Color("#994739"))
		draw_rect(box.grow(-0.5),VERMILION,false,1)
		if t.is_empty() and not usable:
			_diamond(center,unit*0.115,VERMILION)
			_diamond(center,unit*0.06,fill)
	else:
		draw_line(box.position,box.position+Vector2(box.size.x,0),Color(0.92,0.99,0.78,0.28),w+0.65)
		draw_line(box.position,box.position+Vector2(0,box.size.y),Color(0.8,0.93,0.83,0.15),w)
		draw_line(box.end,box.end-Vector2(box.size.x,0),Color(0.02,0.08,0.07,0.42),w+1.15)
		if unit>54 and t.is_empty() and not usable:
			_diamond(center,3,Color("#3a5952"))
	if unit>65.0 and not (wall or risk):
		draw_rect(box.grow(-6),Color(0.02,0.07,0.06,0.32),false,1.0)
		draw_rect(box.grow(-7),Color(0.68,0.96,0.86,0.1),false,1.0)
	if usable and not selected:
		draw_rect(box.grow(-0.5*w), Color("#bbcf9b") if risk else Color("#609e8b"),false,w)
		_brackets(box.grow(-w),unit*0.145,w+0.6,Color("#afdfc4"))
	if blocked:
		light = light.lerp(MUTED,0.7)
		draw_line(box.position+Vector2(2,2),box.end-Vector2(2,2),Color("#70807b"),w)
	if _figures.has(p) and unit>=24:
		if active: draw_rect(box.grow(0.25),BRASS,false,2.0)
		return
	if (_battle or not _figures.is_empty()) and not selected:
		_detail(p,box,t)
	var piece := t in ["我","顾","谭","唐","傀","魂","师","敌","鸢","偶","残","甲","盲"]
	if t == "我":
		draw_circle(center,unit*0.425,INK,true,-1,true)
		draw_circle(center,unit*0.395,BRASS,true,-1,true)
		draw_circle(center,unit*0.34,Color("#79552d"),false,w,true)
		light = INK
	elif piece:
		if selected: light=BRASS
		draw_circle(center,unit*0.4,INK,true,-1,true)
		draw_circle(center,unit*0.4,light,false,w,true)
	elif not t.is_empty() and (risk or wall):
		if selected: light=PAPER
		draw_rect(Rect2(center-Vector2.ONE*unit*0.35,Vector2.ONE*unit*0.70),Color("#172822"))
	if t in ["·","."] or (usable and t.is_empty()):
		_diamond(center,clampf(unit*0.12,2,6),(INK if selected and not risk else Color("#caefd7")) if usable else light)
	elif not t.is_empty():
		var fs := clampi(roundi(unit*(0.57 if piece else 0.65)),10,56 if t.length()==1 else 44)
		_type(t,center,fs,light,box.size.x*0.88,true,unit>49 and t.length()==1)
	if active:
		draw_rect(box.grow(0.25),Color("#ffd36f") if usable else MUTED,false,2.0)
		if usable:
			_brackets(box.grow(0.5),unit*0.27,3.0,Color("#fff9dd"))

func _draw_footer() -> void:
	var accent := Color("#70431f") if daylight else BRASS
	var spot := Vector2(27,_footer+20)
	draw_line(Vector2(24,_footer),Vector2(size.x-24,_footer),Color("#a08c5a"),1)
	var left := 30.0
	if not _usable.is_empty():
		var swatch := Rect2(Vector2(left,spot.y-7),Vector2(15,15))
		draw_rect(swatch,Color("#28665c"))
		draw_rect(swatch,JADE,false,1)
		_diamond(swatch.get_center(),3.5,JADE)
		_type("可选",Vector2(left+24,spot.y),16,Color("#175447") if daylight else JADE,42,false)
		left += 80
	if _has_danger:
		var swatch := Rect2(Vector2(left,spot.y-7),Vector2(15,15))
		draw_rect(swatch,Color("#66312b"))
		_cuts(swatch,VERMILION)
		draw_rect(swatch,VERMILION,false,1)
		_type("危险",Vector2(left+24,spot.y),16,Color("#952e1e") if daylight else Color("#eb9380"),42,false)
		left += 80
	if _focus != VOID:
		var info := _coord(_focus)
		if _links.has(_focus):
			var action: Dictionary = _links[_focus]
			var label := str(action.get("label",""))
			if label.contains(info): info = ""
			if action.get("disabled",false): info += "　暂不可用"
			info += "　" + label if not info.is_empty() else label
			if not str(action.get("tip","")).is_empty(): info += "　" + str(action.tip)
		elif _pins.has(_focus):
			info += "　" + str(_pins[_focus].get("text",""))
		elif _tiles[_focus] == "#": info += "　不可通行"
		elif _tiles[_focus] == "~": info += "　危险"
		_type(info,Vector2(left,spot.y),17,accent,size.x-left-28,false)
	elif _hero != VOID:
		_type("我方　"+_coord(_hero),Vector2(left,spot.y),16,accent,size.x-left-28,false)
	elif _usable.is_empty() and not _has_danger:
		_type("方位", Vector2(left,spot.y),16,accent,90,false)
	var y := _footer+40+_small*0.5
	for line in _legend_lines:
		_type(line,Vector2(29,y),_small,INK if daylight else PAPER,size.x-56,false)
		y += _small+7

func _draw() -> void:
	if not _layout_valid: return
	var outer := Rect2(Vector2.ZERO,size)
	draw_rect(outer,Color("#faf6e7f6") if daylight else Color("#163144ef"))
	draw_rect(outer.grow(-5),Color("#96845f"),false,1.25,true)
	if not _battle:
		# The left slope of the title painting has no characters or lettering.
		var cloth := Rect2(6,6,size.x-12,_footer-6)
		var region := Rect2(Vector2.ZERO,cloth.size*VALLEY.get_width()*.48/cloth.size.x)
		draw_texture_rect_region(VALLEY,cloth,region,Color("#a4eabb37") if daylight else Color("#bdeacb54"))
	_corners()
	if _battle: _stage_ink()
	var tick := clampi(roundi(minf(_step.x,_step.y)*0.48),10,16)
	var label := Color("#21463a") if daylight else MUTED
	var highlight := Color("#9b3819") if daylight else BRASS
	for col in _dims.x:
		var tip := Vector2(_plot.position.x+(col+0.5)*_step.x,_plot.position.y-13)
		var hot := col == _focus.x
		_type(_column(col),tip,tick,highlight if hot else label,_step.x)
	for row in _dims.y:
		var tip := Vector2(_plot.position.x-17,_plot.position.y+(row+0.5)*_step.y)
		var hot := row == _focus.y
		_type(str(row+_first.y),tip,tick,highlight if hot else label,27)
	# 空格留空，河面、断层与不可走的实体墙用不同轮廓表达。
	for p in _tiles:
		if p != _focus: _draw_tile(p)
	if _focus != VOID and _tiles.has(_focus): _draw_tile(_focus)
	if minf(_step.x,_step.y)>=26:
		for p in _figures:
			_draw_figure(p,Rect2(_plot.position+Vector2(p)*_step,_step).grow(-1))
	if _focus == VOID:
		for q in _by_action.get(_preview,[]):
			var cell := Rect2(_plot.position+Vector2(q)*_step,_step).grow(-1)
			_brackets(cell, minf(_step.x,_step.y)*0.3, 3, BRASS)
	_draw_footer()

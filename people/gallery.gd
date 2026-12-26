extends "res://tangmen/gallery.gd"

# Share the Tangmen studio, paper, ink, plinths and camera controls. Only the
# open spread is instantiated, independent of the playable world and saves.
const Figure = preload("res://people/figure.gd")
const PAGES = [
	["溪上云楼","初晓","阿禾 娘 御剑人"],
	["溪桥人家","青溪","周婆婆 桃儿 石头 柳伯"],
	["秋收时节","青溪","田叔 桂婶 赵叔 沈婶"],
	["望山亭下","青溪","魏叔 林伯 阿梨 陌生少年"],
	["回春堂","清河","方药师 小药童 宋医官 顾二娘"],
	["长风驿","清河","陆掌柜 何玉麒 青衫客 顾行商"],
	["醉月楼","清河","桂姨 苗嫂 孟行舟 吴七"],
	["春江茶肆","清河","茶娘芸姐 余茶娘 周戏倌 柳书生"],
	["市桥早集","清河","货郎高福 杏娘 卖伞人 赵屠户"],
	["南市花木","清河","杜老汉 卖花婆 阿雀 纸鸢儿"],
	["白鹭渔歌","清河","桥头翁 卖鱼翁 江小渔 渔家小弟"],
	["舟行清河","清河","船娘春水 舟子阿榆 渔娘阿碧 赵船工"],
	["驿路商队","清河","挑夫石大 秦脚夫 鲁掌柜 许老板"],
	["云裳坊","清河","绣娘玉檀 江采莲 染坊何娘 薛嫂"],
	["百炼坊","清河","林铁匠 阿钰 铜匠周铁 谭师傅"],
	["石桥木作","清河","丁木匠 柳三叔 石青 墨生"],
	["巡城护道","清河","巡丁韩武 东门卫 何镖头 信使江川"],
	["北门山道","清河","值门弟子 卫执事 苏师姐 道姑云容"],
	["书院晨读","清河","陈夫子 小砚 小荞 鹿儿"],
	["书香墨韵","清河","祝先生 法远先生 温砚 林小竹"],
	["街巷童趣","清河","小满 小柿子 阿豆 陶桃"],
	["老街旧识","清河","严婆婆 陆兰 余生 楚棠"],
	["唐门弟子","落霞","执枪弟子 锻造弟子 机弩弟子"],
	["山门列阵","落霞","执枪弟子·二 执枪弟子·三 执枪弟子·四 执枪弟子·五"],
	["铸锋守卫","落霞","执枪弟子·六 执枪弟子·七 执枪弟子·八 锻造弟子·二"],
	["校场试弩","落霞","机弩弟子·二 机弩弟子·三 机弩弟子·四 机弩弟子·五"],
	["弩房研习","落霞","机弩弟子·六 机弩弟子·七 机弩弟子·八"],
	["唐门四人","落霞","唐明伟 谭祥贵 顾嘉诚 谭博之"],
]
const ROWS = 7
var roster: Dictionary = Figure.roster.duplicate()
var page := -1
var names := PackedStringArray()
var figures: Array[Node3D] = []
var index_open := false
var close_up := false
var cursor := 0

func _ready():
	get_window().title = "青溪初晓 · 人物图录"
	get_viewport().msaa_3d = Viewport.MSAA_4X
	brush.font_names = PackedStringArray(["KaiTi","STKaiti","Noto Serif SC","Microsoft YaHei"])
	small.font_names = PackedStringArray(["Microsoft YaHei","Noto Sans SC","PingFang SC"])
	brush.hinting = TextServer.HINTING_NONE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_studio()
	for i in CAST.size():
		var member: Array = CAST[i]
		roster[member[0]] = {"job":member[1], "tang":member[2], "height":[1.86,1.74,1.8,1.7][i]}
	resized.connect(_layout)
	var first := 0
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--page="): first = clampi(arg.trim_prefix("--page=").to_int()-1,0,PAGES.size()-1)
	_open_page(first)

func _open_page(number: int, slot := GROUP):
	index_open = false
	dragging = false
	if page != posmod(number,PAGES.size()):
		for stage in stages:
			stage.hide()
			stage.queue_free()
		stages.clear()
		figures.clear()
		page = posmod(number,PAGES.size())
		names = PAGES[page][2].split(" ")
		var pigments := {}
		for person in names:
			var stage := Node3D.new()
			add_child(stage)
			stages.append(stage)
			_plinth(stage)
			var row: Dictionary = roster[person]
			if row.has("tang"):
				var scene := load("res://models/tangmen/%s.glb" % row.tang) as PackedScene
				var original := scene.instantiate() as Node3D
				stage.add_child(original)
				preload("res://tangmen/finish.gd").apply(original,pigments)
				figures.append(original)
			else:
				var figure := Figure.new()
				stage.add_child(figure)
				figure.setup(row.code,person,row.height)
				figure.animate(0.,Vector2.DOWN,0)
				figures.append(figure)
	_choose(mini(slot,names.size()-1))

func _process(delta: float):
	if index_open: return
	for i in figures.size():
		var figure := figures[i] as Figure
		if stages[i].visible and figure:
			figure.animate(delta,Vector2.DOWN,0)

func _offset(i: int) -> float:
	return (i-(names.size()-1)*.5)*(STEP if names.size()==4 else 1.46)*_group_height()/GROUP_HEIGHT

func _group_height() -> float:
	return 3.34 if names[0].begins_with("执枪弟子") else GROUP_HEIGHT

func _layout():
	if stages.is_empty() or size.x<=0 or size.y<=0: return
	var group := current == GROUP
	var height := _group_height()
	var center := .687+(height-GROUP_HEIGHT)*.54
	if not group:
		# A child should fill the same portrait frame as an adult.
		var stature: float = roster[names[current]].height
		# Include the spear tip at the default scale, then zoom towards the face.
		var model_code: String = roster[names[current]].get("code","")
		var headroom := .16 if model_code.begins_with("tm_guard") else 0.
		height = maxf(1.60,stature*(1.31+headroom))
		center = stature*(.465+.397*(1.-1./zoom)+headroom*.5/zoom)+shift*height/SOLO_HEIGHT
		if close_up:
			height = stature*1.34
			center = stature*.846 + shift*height/SOLO_HEIGHT
	camera.size = height*maxf(1.,CANVAS.aspect()/size.aspect())/zoom
	var aim := Vector3.UP*center
	camera.position = aim+Vector3(0.,0. if close_up else 1.23,8.)
	camera.look_at(aim)
	for i in stages.size():
		stages[i].visible = not index_open and (group or current==i)
		stages[i].position.x = _offset(i) if group else 0.
		stages[i].rotation.y = yaw
	queue_redraw()

func _choose(i: int):
	if i>=GROUP and i<stages.size():
		if i==GROUP: close_up=false
		super._choose(i)
		if close_up:
			zoom=2.9
			_layout()

func _toggle_index():
	index_open = not index_open
	cursor = page
	dragging = false
	hover = ""
	buttons.clear()
	mouse_default_cursor_shape = CURSOR_ARROW
	_layout()

func _activate(code: String):
	if code == "portrait":
		close_up = not close_up
		_choose(maxi(0,current))
	elif code == "reset":
		close_up = false
		_choose(current)
	elif code == "index":
		_toggle_index()
	elif code.begins_with("page/"):
		_open_page(code.trim_prefix("page/").to_int())
	elif code=="prev" or code=="next":
		var step := -1 if code=="prev" else 1
		if current==GROUP: _open_page(page+step)
		elif current+step<0: _open_page(page-1,3)
		elif current+step>=names.size(): _open_page(page+1,0)
		else: _choose(current+step)
	else:
		super._activate(code)

func _input(event: InputEvent):
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode in [KEY_TAB,KEY_M]:
			_toggle_index()
			return
		if index_open:
			match event.keycode:
				KEY_ESCAPE: _toggle_index()
				KEY_ENTER,KEY_SPACE: _open_page(cursor)
				KEY_LEFT: cursor = posmod(cursor-ROWS,PAGES.size())
				KEY_RIGHT: cursor = posmod(cursor+ROWS,PAGES.size())
				KEY_UP: cursor = posmod(cursor-1,PAGES.size())
				KEY_DOWN: cursor = posmod(cursor+1,PAGES.size())
			hover = ""
			queue_redraw()
			return
		match event.keycode:
			KEY_F: _activate("portrait")
			KEY_R,KEY_HOME:
				_activate("reset")
				return
			KEY_PAGEUP,KEY_UP: _open_page(page-1)
			KEY_PAGEDOWN,KEY_DOWN: _open_page(page+1)
	if index_open and event is InputEventMouseButton:
		if event.pressed:
			if event.button_index==MOUSE_BUTTON_RIGHT: _toggle_index()
			elif event.button_index==MOUSE_BUTTON_LEFT: _activate(_button_at(_canvas_point(event.position)))
		return
	if close_up and event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_WHEEL_DOWN and zoom<2.1:
		close_up=false
		_choose(current)
		return
	if current==GROUP and event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_WHEEL_UP:
		if event.pressed:
			var hit := _button_at(_canvas_point(event.position))
			if hit.is_valid_int(): _choose(hit.to_int())
		return
	super._input(event)

func _draw():
	if stages.is_empty(): return
	var k := _scale_factor()
	draw_set_transform((size-CANVAS*k)*.5,0.,Vector2.ONE*k)
	buttons.clear()
	if index_open:
		_directory()
		return
	if current==GROUP:
		for i in names.size():
			var x := 640.+_offset(i)*CANVAS.y/_group_height()
			var code := str(i)
			buttons[code] = Rect2(x-126.,84.,252.,560.)
			if clean: continue
			_label(roster[names[i]].job,x,589.,19,RUSSET,true)
			_rule(x-44.,581.,-27.)
			_rule(x+44.,581.,27.)
			_label(names[i],x,632.,37,RUSSET if hover==code else INK)
		if clean: return
		_label(PAGES[page][0],624.,62.,44,INK)
		_seal(736.,23.,PAGES[page][1])
		_rule(505.,44.,-98.)
		_rule(780.,44.,98.)
	else:
		if clean: return
		buttons["all"] = Rect2(198.,21.,118.,48.)
		_label("‹  返回合影",257.,52.,17,RUSSET if hover=="all" else INK,true)
		var person := names[current]
		var leading := 59. if person.length()>4 else 70.
		var top := maxf(226.,366.-(person.length()-1)*leading*.5)
		var rule := minf(227.,top-82.)
		_label(PAGES[page][0],217.,rule-23.,26,INK)
		_rule(217.,rule,-44.)
		_rule(217.,rule,44.)
		for i in person.length(): _label(person[i],217.,top+leading*i,53 if person.length()>4 else 62,INK)
		_seal(161.,top+leading*(person.length()-1)-42.,roster[person].job)
	_arrow(47.,-1.,"prev")
	_arrow(1233.,1.,"next")
	buttons["index"] = Rect2(22.,20.,155.,51.)
	var ink := RUSSET if hover=="index" else INK
	for i in 3: draw_line(Vector2(36.,38.+i*5.),Vector2(55.,38.+i*5.),ink,1.4,true)
	_label("目录",83.,50.,18,ink,true)
	_label("%02d / %02d" % [page+1,PAGES.size()],141.,49.,14,ink,true)
	buttons["portrait"] = Rect2(1120.,20.,135.,51.)
	draw_rect(buttons["portrait"],Color("faf5e9ee"))
	draw_rect(buttons["portrait"],BRASS,false,1.,true)
	_label("F   看全身" if close_up else "F   看面容",1187.,52.,17,RUSSET if hover=="portrait" else INK,true)
	var hint := "左右翻页     ·     点选人物     ·     拖动旋转     ·     滚轮放大" if current==GROUP else "左右切换     ·     拖动旋转     ·     滚轮缩放"
	if zoom>1.:
		draw_rect(Rect2(340,664,660,41),Color("faf6e9e8"))
		hint = "拖动旋转     ·     上下平移     ·     滚轮缩放"
	draw_string(small,Vector2(308.,690.),hint,HORIZONTAL_ALIGNMENT_CENTER,440.,15,Color(INK,.82))
	for item in [["reset","R  复位",786.],["clean","H  隐藏",881.]]:
		buttons[item[0]] = Rect2(item[2]-45.,662.,90.,40.)
		_label(item[1],item[2],690.,15,RUSSET if hover==item[0] else INK,true)

func _directory():
	var paper := Rect2(80.,39.,1120.,642.)
	draw_rect(paper,Color("faf5e9f0"))
	draw_rect(paper,BRASS,false,1.3,true)
	draw_rect(paper.grow(-6.),Color(BRASS,.48),false,1.,true)
	_label("青溪人物图录",635.,104.,36,INK)
	_rule(492.,90.,-108.)
	_rule(778.,90.,108.)
	buttons["index"] = Rect2(1060.,60.,112.,52.)
	_label("×  收起",1116.,94.,17,RUSSET if hover=="index" else INK,true)
	_label("%d 人   ·   %d 页" % [roster.size(),PAGES.size()],195.,94.,16,INK,true)
	for i in PAGES.size():
		var code := "page/%d" % i
		var origin := Vector2(110.+floori(i/float(ROWS))*268.,127.+(i%ROWS)*75.)
		buttons[code] = Rect2(origin,Vector2(256.,73.))
		var active := (hover==code or (not hover and cursor==i))
		if active: draw_rect(buttons[code],Color(BRASS,.15))
		var ink := RUSSET if active or i==page else INK
		draw_string(small,origin+Vector2(8,25),"%02d" % (i+1),HORIZONTAL_ALIGNMENT_LEFT,-1,15,ink)
		draw_string(brush,origin+Vector2(38,26),PAGES[i][0],HORIZONTAL_ALIGNMENT_LEFT,-1,23,ink)
		var members: PackedStringArray = PAGES[i][2].split(" ")
		var lines := PackedStringArray(["  ".join(members)])
		if small.get_string_size(lines[0],HORIZONTAL_ALIGNMENT_LEFT,-1,14).x>216.:
			lines = PackedStringArray(["  ".join(members.slice(0,2)),"  ".join(members.slice(2))])
		for j in lines.size():
			var baseline := 45.+18.*j if lines.size()>1 else 54.
			draw_string(small,origin+Vector2(38,baseline),lines[j],HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color(INK,.8))
		draw_line(origin+Vector2(8,74),origin+Vector2(248,74),Color(BRASS,.38),1.)

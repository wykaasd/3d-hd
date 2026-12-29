extends Control

const Journal=preload("res://dawn/journal.gd")
const Graphics=preload("res://quality/graphics.gd")
const QualityPanel=preload("res://quality/panel.gd")
const GOLD=Color("ffd995")
const PAPER=Color("fff1d2")
const INK=Color("081b23")
const ITEMS=["继续游戏","开始游戏","读取存档","山水试玩","归潮篇","游戏设置","退出游戏"]
const OPTIONS=["显示模式","总音量","帧率上限","镜头速度","开场运镜","画质预设","返回"]
const QUALITY_ROW=5
const KEYS=["fullscreen","volume","fps","speed","cinema"]
const DEFAULT=[false,80,60,100,true]
const VALUES=[[false,true],[0,10,20,30,40,50,60,70,80,90,100],[30,60,90,120,0],[50,75,100,125,150],[false,true]]
const BYPASS=["--trails","--graphics","--check","--check-ridge","--ridge","--market","--town","--pharmacy","--inn","--tea","--forge","--silk","--feast","--farewell-preview","--bridge-preview"]
var font=SystemFont.new()
var config=Journal.preferences()
var quality_settings: Dictionary
var saves=[]
var latest=-1
var cursor=1
var active=1.
var page="main"
var elapsed=0.
var intro=0.
var closing=0.
var wind=Vector2.ZERO
var canvas:TextureRect
var brush:TextureRect
var canvas_fx=ShaderMaterial.new()
var brush_fx=ShaderMaterial.new()
var overlay:Control
var note=""
var origin_row=1

func _ready():
	get_window().title="青溪初晓 · 山水行记"
	if get_tree().get_meta("hd2d_return",false):
		intro=4.
		get_tree().set_meta("hd2d_return",false)
	for flag in OS.get_cmdline_user_args():
		if flag=="--trails" and get_tree().has_meta("hd2d_trails_started"):continue
		if flag in BYPASS:
			set_process(false)
			set_process_input(false)
			get_tree().change_scene_to_file.call_deferred("res://main.tscn")
			return
	canvas=TextureRect.new()
	brush=TextureRect.new()
	overlay=Control.new()
	font.font_names=PackedStringArray(["KaiTi","STKaiti","Microsoft YaHei"])
	quality_settings=Graphics.read_config(config)
	Journal.apply(config)
	for i in 3:
		saves.append(Journal.read_slot(i))
		if saves[i] and (latest<0 or saves[i].get("saved_at",0)>=saves[latest].get("saved_at",0)):latest=i
	cursor=0 if latest>=0 else 1
	active=cursor
	intro=4. if intro>=4. or get_tree().has_meta("dawn_slot") or not option(4) else 0.
	canvas_fx.shader=preload("res://dawn/light.gdshader")
	canvas.texture=preload("res://dawn/creek.png")
	canvas.material=canvas_fx
	canvas.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	canvas.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	canvas.size=Vector2(1280,720)
	canvas.pivot_offset=Vector2(808,224)
	add_child(canvas)
	brush_fx.shader=preload("res://dawn/ink.gdshader")
	brush.texture=preload("res://dawn/script.png")
	brush.material=brush_fx
	brush.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	brush.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	brush.position=Vector2(43,12)
	brush.size=Vector2(417,296)
	add_child(brush)
	add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.draw.connect(paint)
	_process(0)

func option(i):
	return config.get_value("menu",KEYS[i],DEFAULT[i])

func _process(delta):
	elapsed+=delta
	intro=minf(4.,intro+delta)
	active=lerpf(active,cursor,1.-exp(-16.*delta))
	var aim=(get_local_mouse_position()/Vector2(1280,720)-Vector2(.5,.5)).clamp(Vector2(-.5,-.5),Vector2(.5,.5))
	wind=wind.lerp(aim,1.-exp(-1.9*delta))
	canvas.position=wind*Vector2(-13,-8)
	canvas.scale=Vector2.ONE*(1.034+.127*(1.-smoothstep(0.,3.8,intro))+.045*smoothstep(.0,1.,closing))
	canvas_fx.set_shader_parameter("fade",smoothstep(0.,.82,intro))
	canvas_fx.set_shader_parameter("clock",elapsed)
	canvas_fx.set_shader_parameter("light",wind)
	brush_fx.set_shader_parameter("reveal",smoothstep(.92,2.73,intro))
	if closing>0:
		closing+=delta
		if closing>1.16:
			set_process(false)
			var err=get_tree().change_scene_to_file("res://diorama/game.tscn" if origin_row==4 else "res://main.tscn")
			if err!=OK:
				note="无法加载青溪村"
				closing=0
				set_process(true)
			return
	overlay.queue_redraw()

func word(s,x,y,px,tint,width=-1):
	var align=HORIZONTAL_ALIGNMENT_CENTER if width>0 else HORIZONTAL_ALIGNMENT_LEFT
	overlay.draw_string_outline(font,Vector2(x,y+1),s,align,width,px,4,Color(.019,.039,.038,tint.a*.72))
	overlay.draw_string(font,Vector2(x,y),s,align,width,px,tint)

func stripe(a,b,tone,thickness=1.):
	overlay.draw_line(a,b,tone,thickness,true)

func jewel(p,r,tone):
	var points=PackedVector2Array([p+Vector2.UP*r,p+Vector2.RIGHT*r,p+Vector2.DOWN*r,p+Vector2.LEFT*r,p+Vector2.UP*r])
	overlay.draw_polyline(points,tone,1.28,true)
	overlay.draw_circle(p,r*.35,tone)

func landscape():
	for i in 42:
		var wave=elapsed*(.5+.07*(i%9))+3.14159*i*.73
		var spot=Vector2(fposmod(i*157.-elapsed*(3.+i%7),1320.)-20.,fposmod(797.+i*47.-elapsed*(2.+i%6),770.)-20.+cos(wave)*6.)
		var strength=pow(.5+.5*sin(wave),2.)
		overlay.draw_circle(spot,1.25,Color(1.,.84,.43,.79*strength),true,-1.,true)
		overlay.draw_circle(spot,3.4,Color(1.,.71,.23,.095*strength),true,-1.,true)
	for i in 13:
		var age=fposmod(elapsed*(.047+.0037*(i%5))+i*.382,1.)
		var phase=age*18.+i*4.
		var x=896.+fposmod(i*173.,503.)-age*347.+40.*sin(phase*.59)
		var y=age*775.-48.+10.*cos(phase)
		var radius=3.+i%5
		var tint=[Color("ee8b32"),Color("ce4b23"),Color("f4bf52")][i%3]
		tint.a=.88*smoothstep(0.,.13,age)*(1.-smoothstep(.83,1.,age))
		overlay.draw_set_transform(Vector2(x,y),.76*sin(phase)+age*4.,Vector2(radius,radius*(.26+.56*absf(sin(phase)))))
		overlay.draw_colored_polygon(PackedVector2Array([Vector2(-1,0),Vector2(-.18,-.51),Vector2(.86,-.34),Vector2(.54,-.02),Vector2(1,.4),Vector2(-.35,.38)]),tint)
		overlay.draw_set_transform(Vector2.ZERO)
	for i in 6:
		var x=fposmod(elapsed*19.+i*21.,830.)+435.
		var y=135.+(x-730.)*.078+sin(elapsed*.64+i)*9.+(i%3)*11.
		var wing=sin(elapsed*5.4+i*2.5)*3.4
		var bird_color=Color(.17,.18,.2,.77*smoothstep(460.,590.,x)*(1.-smoothstep(933.,1018.,x)))
		for side in [-1,1]:
			overlay.draw_polyline(PackedVector2Array([Vector2(x,y),Vector2(x+side*2.6,y-1.45+.43*wing),Vector2(x+side*6.8,y-1.3+wing)]),bird_color,1.17,true)

func paint():
	landscape()
	var alpha=smoothstep(2.13,2.89,intro)
	overlay.draw_rect(Rect2(436,186,24,37),Color(.66,.16,.095,alpha))
	overlay.draw_rect(Rect2(438,188,20,33),Color(PAPER,alpha*.62),false,.9)
	word("青",435,203,14,Color(PAPER,alpha),26)
	word("溪",435,218,14,Color(PAPER,alpha),26)
	if page=="main":
		for i in ITEMS.size():
			var y=288.+i*47.
			var t=smoothstep(2.09+i*.127,2.75+i*.127,intro)
			var focus=maxf(0.,1.-absf(active-i))
			var locked=disabled(i)
			var shade=Color(PAPER.lerp(GOLD,focus),t*(.44 if locked else .91+.09*focus))
			if focus>0:
				var a=focus*t
				for k in 90:
					var p=k/90.
					var thick=sin(p*PI)*17.+1.7*sin(k*2.)+1.
					overlay.draw_rect(Rect2(49+k*3,y-9.-thick,3.1,thick*2.),Color(.77,.53,.19,.21*a))
				for k in 75:
					stripe(Vector2(96+k*3,y+15),Vector2(99+k*3,y+15),Color(GOLD,(1.-k/75.)*a*.82),1.)
				jewel(Vector2(84,y-9),7.2+sin(elapsed*2.)*.84,Color(GOLD,a))
			word("  ".join(ITEMS[i].split("")),104+focus*11.,y+1+(1.-t)*6,26,shade)
		var hint=["接续青溪村的旅程","从青溪村的清晨启程","读取青溪村存档","从麦田出发 · 不写存档","八章独立剧情 · 另有存档","画面、声音与操作",""][cursor]
		word(hint,70,616,18,Color(GOLD,alpha))
		word("↑ ↓  选择      Enter  确认",69,674,16,Color(PAPER,alpha*.75))
		if note:word(note,70,641,18,GOLD)
	else:
		panel()
	if closing>0.:
		overlay.draw_rect(Rect2(0,0,1280,720),Color(INK,smoothstep(0.,.95,closing)))
		word("归 潮 篇" if origin_row==4 else "青溪初晓　·　山水行记" if origin_row==3 else "第一章　·　过桥要数人",0,336,31,Color(GOLD,smoothstep(.39,.94,closing)),1280)
		word("正在准备　秋收路" if origin_row==3 else "正在准备　青溪村",0,422,18,Color(PAPER,smoothstep(.6,1.,closing)),1280)

func disabled(i):
	if page=="main":return i in [0,2] and latest<0
	if page=="load":return i<3 and not saves[i]
	if page=="new":return i<3 and saves[i]!=null
	return false

func count_rows():
	return {"main":ITEMS.size(),"new":4,"load":4,"settings":OPTIONS.size(),"quit":2}[page]

func region(i):
	match page:
		"main":return Rect2(62,256+i*47,257,46)
		"settings":return Rect2(390,207+i*58,500,51)
		"quit":return Rect2(392+257*i,384,239,54)
		_:return Rect2(369,204+i*92,542,80 if i<3 else 47)

func panel():
	var exiting=page=="quit"
	var bounds=Rect2(323,255 if exiting else 102,634,216 if exiting else 515)
	if page=="settings":bounds.size.y+=58
	overlay.draw_rect(Rect2(0,0,1280,720),Color(.014,.041,.066,.59))
	overlay.draw_rect(bounds,Color("0b232afa"))
	overlay.draw_rect(bounds,Color("ad8850"),false,1.5)
	overlay.draw_rect(bounds.grow(-8),Color("6b6550"),false,.8)
	var top=bounds.position.y
	word({"settings":"游 戏 设 置","new":"选择空白存档","load":"读 取 存 档","quit":"离开青溪？"}[page],0,top+64,31,GOLD,1280)
	for side in [-1,1]:
		stripe(Vector2(640+side*116,top+53),Vector2(640+side*233,top+53),Color("917c55"))
		jewel(Vector2(640+side*112,top+53),4.,GOLD)
	for i in count_rows():
		var box=region(i)
		var p=box.position
		var tone=Color("8d9b98") if disabled(i) else GOLD if cursor==i else PAPER
		if cursor==i:
			overlay.draw_rect(box,Color("23464a"))
			overlay.draw_rect(box,Color("b99456"),false,1.)
		if page=="settings":
			if i==OPTIONS.size()-1:
				word("返回",p.x,p.y+33,22,tone,box.size.x)
			else:
				word(OPTIONS[i],p.x+33,p.y+33,22,tone)
				var labels=["全屏" if option(0) else "窗口",str(option(1))+"%",str(option(2))+" FPS" if option(2) else "不限",str(option(3))+"%","开启" if option(4) else "关闭",QualityPanel.preset_name(quality_settings.preset)]
				word("‹",p.x+264,p.y+33,22,tone)
				word(labels[i],p.x+286,p.y+33,21,tone,146)
				word("›",p.x+453,p.y+33,22,tone)
		elif exiting:
			word(["返回","退出游戏"][i],p.x,p.y+35,22,tone,box.size.x)
		elif i==3:
			word("返回",p.x,p.y+32,22,tone,box.size.x)
		else:
			word("零"+["一","二","三"][i],p.x+23,p.y+48,24,tone)
			var data=saves[i]
			if data:
				word("阿禾　·　"+data.get("place","青溪村"),p.x+117,p.y+32,21,tone)
				var time=preload("res://almanac.gd").new()
				time.restore(data.get("minutes",time.START))
				word(time.date_text()+"　"+time.time_text(),p.x+117,p.y+61,16,tone)
			else:word("空白存档" if data==null else "存档异常，已保留",p.x+117,p.y+48,21,tone)
	if not exiting:
		var hint="左右调整　·　进入游戏后按 F5 细调画质　·　Esc 返回" if page=="settings" else "选择进度继续旅程" if page=="load" else "新旅程只使用空白存档"
		if page=="new" and cursor==3 and not saves.has(null):hint="存档已满，请返回读取已有进度"
		word(note if note else hint,0,bounds.end.y-36,17,GOLD,1280)

func select_page(next,index):
	page=next
	cursor=index
	note=""
	if next=="main":active=index
	overlay.queue_redraw()

func adjust(direction):
	if page!="settings" or cursor==OPTIONS.size()-1:return
	note=""
	if cursor==QUALITY_ROW:
		var level:=QualityPanel.next_preset(quality_settings.preset,direction)
		var chosen: Dictionary=Graphics.preset(level)
		chosen.fps=quality_settings.fps
		Graphics.write_config(config,chosen)
		if config.save(Journal.PREFS)==OK:
			quality_settings=chosen
		else:
			Graphics.write_config(config,quality_settings)
			note="画质设置保存失败"
		return
	var values=VALUES[cursor]
	var index=posmod(values.find(option(cursor))+direction,values.size())
	config.set_value("menu",KEYS[cursor],values[index])
	if config.save(Journal.PREFS)!=OK:note="设置保存失败"
	Journal.apply(config)

func enter(slot_id,new_story):
	if slot_id<0 or slot_id>2:return
	if new_story and FileAccess.file_exists(Journal.FILES[slot_id]):
		note="此位置已有存档"
		return
	if not new_story and not Journal.read_slot(slot_id):
		note="无法读取存档"
		return
	get_tree().set_meta("dawn_slot",slot_id)
	get_tree().set_meta("dawn_new",new_story)
	closing=.001

func choose():
	if disabled(cursor) or closing>0:return
	match page:
		"main":
			origin_row=cursor
			match cursor:
				0:enter(latest,false)
				1:select_page("new",saves.find(null) if saves.has(null) else 3)
				2:select_page("load",latest)
				3,4:
					get_tree().set_meta("hd2d_tour",cursor==3)
					get_tree().set_meta("hd2d_return",true)
					closing=.001
				5:select_page("settings",0)
				6:select_page("quit",0)
		"settings":
			if cursor==OPTIONS.size()-1:select_page("main",origin_row)
			else:adjust(1)
		"quit":
			if cursor==1:get_tree().quit()
			else:select_page("main",origin_row)
		_:
			if cursor==3:select_page("main",origin_row)
			else:enter(cursor,page=="new")

func back():
	if page=="main":
		origin_row=cursor
		select_page("quit",0)
	else:select_page("main",origin_row)

func _input(event):
	if closing>0:return
	var key=event is InputEventKey and event.pressed and not event.echo
	var click=event is InputEventMouseButton and event.pressed
	if intro<3.1 and (key or click):
		intro=4.
		return
	if intro<3.1:return
	if key:
		var code=event.keycode
		if code==KEY_ESCAPE:
			back()
		elif code in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]:
			choose()
		elif code in [KEY_UP,KEY_DOWN,KEY_W,KEY_S,KEY_LEFT,KEY_RIGHT]:
			var direction=-1 if code in [KEY_UP,KEY_W,KEY_LEFT] else 1
			if page=="settings" and code in [KEY_LEFT,KEY_RIGHT]:adjust(direction)
			else:
				for n in count_rows():
					cursor=posmod(cursor+direction,count_rows())
					if not disabled(cursor):break
	elif click or event is InputEventMouseMotion:
		if click and event.button_index==MOUSE_BUTTON_RIGHT:
			back()
			return
		for i in count_rows():
			if disabled(i) or not region(i).has_point(event.position):continue
			cursor=i
			if click and event.button_index==MOUSE_BUTTON_LEFT:
				if page=="settings" and i<OPTIONS.size()-1 and event.position.x<734:adjust(-1)
				else:choose()
			break

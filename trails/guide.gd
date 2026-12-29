extends RefCounted
## A travel album painted at main's reference resolution. Plates are actual
## in-engine captures. Bookmarks and directions are readable without a mouse.
const GREEN := Color("1d3934")
const SLATE := Color("22372f")
const PAPER := Color("eeddb9")
const SEPIA := Color("785735")
const RULE := Color("bf9c64")
const GOLD := Color("f0c888")
const RED := Color("a03926")
const ROWS := ["壹","贰","叁","肆","伍"]
const GO := Rect2(932,564,177,51)
const CLOSE := Rect2(1075,81,67,40)
const ATLAS := Rect2(996,39,146,41)
const PLATES := [preload("res://trails/plates/mill.png"),preload("res://trails/plates/wind.png"),
	preload("res://trails/plates/lily.png"),preload("res://trails/plates/harbor.png"),
	preload("res://trails/plates/cliff.png")]

static func _text(ui,words:String,x:float,y:float,size:int,tint:Color,width:float=-1) -> void:
	ui.draw_string(ui.font,Vector2(x,y),words,HORIZONTAL_ALIGNMENT_CENTER if width>0 else HORIZONTAL_ALIGNMENT_LEFT,width,size,tint)

static func _seal(ui,point:Vector2,caption:String,small:=false) -> void:
	var r:=14 if small else 22
	var area:=Rect2(point-Vector2.ONE*r,Vector2.ONE*2*r)
	ui.draw_rect(area,RED)
	ui.draw_rect(area.grow(-2),Color("f8dca1"),false,1.)
	_text(ui,caption,area.position.x,point.y+(5 if small else 7),16 if small else 21,Color("ffe3ad"),area.size.x)

static func row(i:int) -> Rect2:
	return Rect2(137,193+i*75,273,70)

static func tab(ui) -> Rect2:
	return preload("res://yunxiu/hud.gd").journal(ui)

static func select(ui,i:int) -> void:
	ui.game.trails.selected=posmod(i,5)
	ui.queue_redraw()

static func key(ui,code:int) -> void:
	var book=ui.game.trails
	match code:
		KEY_TAB,KEY_ESCAPE:ui.show_panel("")
		KEY_M:ui.show_panel("atlas")
		KEY_UP,KEY_LEFT,KEY_W,KEY_A:select(ui,book.selected-1)
		KEY_DOWN,KEY_RIGHT,KEY_S,KEY_D:select(ui,book.selected+1)
		KEY_1,KEY_2,KEY_3,KEY_4,KEY_5:select(ui,code-KEY_1)
		KEY_ENTER,KEY_KP_ENTER,KEY_SPACE,KEY_E:book.go(ui.game)

static func mouse(ui,event:InputEventMouse) -> void:
	if not event is InputEventMouseButton or not event.pressed:
		ui.queue_redraw()
		return
	var pos:=event.position
	if event.button_index==MOUSE_BUTTON_RIGHT:
		ui.show_panel("")
	elif event.button_index==MOUSE_BUTTON_WHEEL_UP:
		select(ui,ui.game.trails.selected-1)
	elif event.button_index==MOUSE_BUTTON_WHEEL_DOWN:
		select(ui,ui.game.trails.selected+1)
	elif event.button_index==MOUSE_BUTTON_LEFT:
		if CLOSE.has_point(pos):ui.show_panel("")
		elif GO.has_point(pos):ui.game.trails.go(ui.game)
		else:
			for i in 5:
				if row(i).has_point(pos):
					select(ui,i)
					if event.double_click:ui.game.trails.go(ui.game)
					return

static func album(ui) -> void:
	var game=ui.game
	var book=game.trails
	var site:Dictionary=book.SITES[book.selected]
	var count:int=book.count(game)
	var mouse_at:Vector2=ui.get_local_mouse_position()
	var cover:=Rect2(109,56,1062,606)
	var page:=Rect2(427,68,730,581)
	ui.draw_rect(cover.grow(6),Color("100f0abc"))
	ui.draw_rect(cover,Color("142822"))
	ui.draw_rect(cover.grow(-4),RULE,false,1.25)
	ui.draw_rect(cover.grow(-8),GREEN)
	ui.draw_rect(page,PAPER)
	ui.draw_rect(page.grow(-7),RULE,false,1.)
	# Glued fore-edge and stitch line.
	for i in 5:
		ui.draw_rect(Rect2(427+i*2,68,2,581),Color(.32,.16,.045,.23-i*.035))
	for i in 9:
		var at:=Vector2(427,112+i*62)
		ui.draw_circle(at-Vector2(9,0),3.7,Color("16231f"))
		ui.draw_circle(at+Vector2(10,0),3.1,SEPIA)
		ui.draw_line(at-Vector2(9,0),at+Vector2(10,0),Color("bf945f"),2.6,true)
	_text(ui,"山 水 行 记",148,126,34,GOLD)
	_seal(ui,Vector2(376,113),"游",true)
	_text(ui,"青溪初晓",150,164,18,PAPER)
	_text(ui,("五景已齐" if count==5 else "已访  %d / 5"%count),280,164,17,GOLD,106)
	ui.draw_line(Vector2(146,180),Vector2(395,180),RULE,1.)
	for i in 5:
		var r:=row(i)
		var entry:Dictionary=book.SITES[i]
		var active:bool=i==book.selected
		var known:bool=("scenery_"+entry.key) in game.profile.seen
		if active:
			ui.draw_rect(r,Color("e6c989"))
			ui.draw_rect(Rect2(r.position,Vector2(5,r.size.y)),RED)
		elif r.has_point(mouse_at):ui.draw_rect(r,Color("355449"))
		var center:=r.get_center()
		var color:=SLATE if active else PAPER
		var tint:=SEPIA if active else RULE
		_text(ui,ROWS[i],r.position.x+16,center.y+6,18,tint,30)
		_text(ui,entry.title,r.position.x+62,center.y+1,24,color)
		_text(ui,entry.place,r.position.x+64,center.y+23,15,tint)
		if known:_seal(ui,Vector2(r.end.x-34,center.y),"访",true)
		else:ui.draw_arc(Vector2(r.end.x-34,center.y),5.,0.,TAU,20,tint,1.4,true)
		if i<4:ui.draw_line(Vector2(155,r.end.y+2),Vector2(387,r.end.y+2),Color("ad965154"),1.)
	_text(ui,"↑ ↓ 选景    回车 前往",149,613,17,GOLD,243)
	_text(ui,"第"+ROWS[book.selected]+"景",470,114,20,RED)
	ui.draw_line(Vector2(551,106),Vector2(1051,106),RULE,1.)
	_text(ui,"合卷",1075,113,18,RED if CLOSE.has_point(mouse_at) else SEPIA,67)
	var art:=Rect2(470,138,640,360)
	ui.draw_rect(art.grow(5),Color("d0ae78"))
	ui.draw_rect(art.grow(3),SLATE,false,1.)
	ui.draw_texture_rect(PLATES[book.selected],art,false)
	for corner in [art.position,art.end,Vector2(art.end.x,art.position.y),Vector2(art.position.x,art.end.y)]:
		var sign_x=signf(art.get_center().x-corner.x)
		var sign_y=signf(art.get_center().y-corner.y)
		var a=corner-Vector2(sign_x,sign_y)*5.
		ui.draw_line(a,a+Vector2(21*sign_x,0),SEPIA,3.)
		ui.draw_line(a,a+Vector2(0,21*sign_y),SEPIA,3.)
	if ("scenery_"+site.key) in game.profile.seen:_seal(ui,Vector2(1074,463),"阅")
	_text(ui,site.title,469,546,32,SLATE)
	_text(ui,site.verse,597,544,21,SEPIA)
	ui.draw_line(Vector2(471,557),Vector2(1109,557),RULE,1.)
	_text(ui,site.hint,470,597,17,SLATE)
	ui.draw_rect(GO,RED if GO.has_point(mouse_at) else GREEN)
	ui.draw_rect(GO.grow(-4),RULE,false,1.)
	var action: String="在此观景" if book.here(game)==book.selected else "循路前往"
	_text(ui,action+"  ›",GO.position.x,597,22,GOLD,GO.size.x)

static func looking(ui) -> void:
	var book=ui.game.trails
	var page:Dictionary=book.SITES[book.current]
	ui.draw_rect(Rect2(0,0,1280,55),Color("101613dd"))
	ui.draw_rect(Rect2(0,649,1280,71),Color("101613eb"))
	ui.draw_line(Vector2(0,648),Vector2(1280,648),Color("d0ab6855"),1.)
	ui.text_at(page.place+"　·　"+page.title,0,36,24,GOLD,1280)
	ui.text_at(page.verse,212,692,21,PAPER,856)
	ui.text_at("E  收卷",1110,691,17,GOLD,119)
	if ("scenery_"+page.key) in ui.game.profile.seen:
		_seal(ui,Vector2(69,683),"访",true)
		ui.text_at("山水  %d / 5"%book.count(ui.game),97,690,18,GOLD)
	else:ui.text_at("时辰预览",49,690,17,GOLD)

static func town_point(world:Vector2) -> Vector2:
	# Preserve the existing northern and city charts. The southernmost 10
	# metres of water fit the new 16-metre pier reach, including its marker.
	var p:=world
	if p.y>66. and p.x>164 and p.x<200:p.y=66.+(p.y-66.)*.4
	return (p-Vector2(75,-74))*6.

static func project(ui,world:Vector2,small:bool) -> Vector2:
	if small:return ui.mini_point(world)
	if ui.game.on_ridge:return ui.screen(ui.RidgeAtlas.map_point(world))
	if ui.game.in_town:return ui.screen(town_point(world))
	if ui.game.outside:return ui.screen(Vector2(90+(world.x-15.6)*25.5,540+(world.y-3)*44))
	return ui.screen(Vector2(714+world.x*60,516+world.y*60))

static func district(i:int) -> int:
	return [4,5,5,6,7][i]

static func stroke(ui,path:Array,small:bool,bounds:Rect2) -> void:
	var line:=PackedVector2Array()
	for p in path:line.append(project(ui,Vector2(p[0],p[1]),small))
	var rect:=PackedVector2Array([bounds.position,Vector2(bounds.end.x,bounds.position.y),
		bounds.end,Vector2(bounds.position.x,bounds.end.y)])
	for part in Geometry2D.intersect_polyline_with_polygon(line,rect):
		if part.size()<2:continue
		ui.draw_polyline(part,Color("48351dec"),2.95 if small else 6.75,true)
		ui.draw_polyline(part,Color("ffdb84"),1.31 if small else 3.35,true)

# Gameplay centres shared with the measured return walks for each district.
static var fields:Array=JSON.parse_string(FileAccess.get_file_as_string("res://trails/routes.json"))
static var docks:Array=JSON.parse_string(FileAccess.get_file_as_string("res://trails/wharf/routes.json"))

static func field_chart(ui,small:bool,bounds:Rect2) -> void:
	var shore:=PackedVector2Array()
	for v in preload("res://trails/paths.gd").fields.solids.back().outline:
		shore.append(project(ui,Vector2(v[0],v[1]),small))
	var crop:=PackedVector2Array([bounds.position,Vector2(bounds.end.x,bounds.position.y),
		bounds.end,Vector2(bounds.position.x,bounds.end.y)])
	for part in Geometry2D.intersect_polygons(shore,crop):
		if Geometry2D.triangulate_polygon(part).is_empty():continue
		ui.draw_colored_polygon(part,Color("427c73f5"))
		ui.draw_polyline(part,Color("d3cf8c"),1.6,true)
	if small:return
	for place in [Vector2(52.8,7.65),Vector2(54.1,12.),Vector2(56.2,8.1),Vector2(59.,9.4),Vector2(61.,7.8),Vector2(63.,9.5)]:
		var at:=project(ui,place,false)
		if not bounds.grow(-19.).has_point(at):continue
		ui.draw_line(at+Vector2(-13,6),at+Vector2(18,6),Color("afdbbd"),1.)
		ui.draw_circle(at,5.,Color("91ae61"))
		ui.draw_circle(at+Vector2(7,-4),3.4,Color("ffc5ac"))
	var hub:=project(ui,Vector2(34.55,-8.53),false)
	if not bounds.grow(-20.).has_point(hub):return
	ui.draw_circle(hub,19.,Color("633e26"))
	for i in 8:
		var d:=Vector2.from_angle(i*PI/4.)
		var edge:=d.orthogonal()
		ui.draw_colored_polygon(PackedVector2Array([hub+d*4.,hub+d*17.+edge*5.,hub+d*17.-edge*3.]),PAPER)
	ui.draw_circle(hub,4.,RED)

static func routes(ui,small:bool) -> void:
	var bounds:Rect2=(ui.thumb if small else ui.board).grow(-.5 if small else -2.)
	var zone:int=ui.local_index()
	match zone:
		4:stroke(ui,[[-.18,2.6],[-.18,.7],[1.6,.7]],small,bounds)
		5:
			field_chart(ui,small,bounds)
			stroke(ui,fields[2],small,bounds)
			stroke(ui,fields[3],small,bounds)
		6:
			stroke(ui,docks[0],small,bounds)
			stroke(ui,[[182,70],[182,79.78]],small,bounds)
		7:
			for route in ui.game.ridge.data.routes:
				if route.kind=="dirt" and route.points[0][0]==211:stroke(ui,route.points,small,bounds)
	if small:markers(ui,true)

static func tag(ui,i:int,p:Vector2) -> Rect2:
	var extent:=Vector2(40,15)
	var dir:Vector2=[Vector2(76,-16),Vector2(76,-20),Vector2(75,-20),Vector2(87,-33),Vector2(83,-36)][i]
	var edge:Rect2=ui.board.grow(-5.)
	var c:=p+dir
	if c.x+extent.x>edge.end.x:c.x=p.x-dir.x
	if c.y-extent.y<edge.position.y:c.y=p.y+30.
	return Rect2(c.clamp(edge.position+extent,edge.end-extent)-extent,extent*2.)

static func markers(ui,small:bool) -> void:
	var bounds:Rect2=(ui.thumb if small else ui.board).grow(-.5 if small else -2.)
	var zone:int=ui.local_index()
	var book=ui.game.trails
	for i in 5:
		if district(i)!=zone:continue
		var site:Dictionary=book.SITES[i]
		var pos:=project(ui,site.point,small)
		var r:=3.3 if small else 9.0
		if not bounds.grow(-r).has_point(pos):continue
		var mark:=PackedVector2Array([pos-Vector2(0,r),pos+Vector2(r,0),pos+Vector2(0,r),pos-Vector2(r,0)])
		ui.draw_circle(pos,r+1.21,Color("281e15"))
		var known:bool=("scenery_"+site.key) in ui.game.profile.seen
		ui.draw_colored_polygon(mark,Color("70edbe") if known else Color("ffd379"))
		if not small:
			var rect:=tag(ui,i,pos)
			var anchor:=Vector2(rect.position.x if rect.get_center().x>pos.x else rect.end.x,rect.get_center().y)
			var start:=pos+pos.direction_to(anchor)*10.
			ui.draw_line(start,anchor,SEPIA,3.,true)
			ui.draw_line(start,anchor,GOLD,1.35,true)
			var hovered:=rect.has_point(ui.get_local_mouse_position())
			ui.box(rect,RED if hovered else GREEN,Color("83e8bb") if known else GOLD)
			ui.text_at(site.title,rect.position.x,rect.get_center().y+6.,17,PAPER,rect.size.x)

static func site_at(ui,p:Vector2) -> int:
	if ui.level!=4 or not ui.board.has_point(p):return -1
	for i in 5:
		if district(i)!=ui.local_index():continue
		var at:=project(ui,ui.game.trails.SITES[i].point,false)
		if ui.board.grow(-11.).has_point(at) and (p.distance_to(at)<=13. or tag(ui,i,at).has_point(p)):return i
	return -1

static func map_click(ui,p:Vector2) -> bool:
	if ATLAS.has_point(p):
		ui.show_panel("trails")
		return true
	var i:=site_at(ui,p)
	if i<0:return false
	ui.show_panel("trails")
	select(ui,i)
	return true

static func beacon(ui) -> void:
	var game=ui.game
	if game.overview or game.shop.visible or game.farewell or game.dialogue.speaker:return
	var book=game.trails
	var i:int=book.nearest(game.hero.here(),12.3)
	if i<0 or book.here(game)>=0 or district(i)!=ui.local_index():return
	var site:Dictionary=book.SITES[i]
	if ("scenery_"+site.key) in game.profile.seen and book.wander_to!=i:return
	var target:Vector2=site.point
	var world:=Vector3(target.x,game.hero.floor_at(target)+.68,target.y)
	if game.camera.is_position_behind(world):return
	var pos:Vector2=game.camera.unproject_position(world)
	if not Rect2(79,114,1102,486).has_point(pos):return
	pos.y+=sin(ui.age*2.36)*3.
	var diamond:=PackedVector2Array([pos+Vector2.UP*10,pos+Vector2.RIGHT*6,pos+Vector2.DOWN*10,pos+Vector2.LEFT*6])
	ui.draw_circle(pos,12.,Color("31231686"))
	ui.draw_colored_polygon(diamond,GOLD)
	ui.draw_circle(pos,2.2,RED)

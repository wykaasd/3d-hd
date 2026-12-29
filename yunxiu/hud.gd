extends RefCounted
## Fixed 1280×720 canvas with aspect=keep. Text remains native at low 3D render
## scales. The pointer and the ink below use the very same hit rectangles.
const INK:=Color("10212b")
const DARK:=Color("091a22")
const PAPER:=Color("fff2d4")
const WARM:=Color("ffd898")
const HAIR:=Color("ceab6a")
const JADE:=Color("95ddc3")
const SEAL:=Color("a33d28")
const LIFE=[Rect2(27,133,98,34),Rect2(125,133,74,34),Rect2(199,133,74,34)]
const LABELS=["生活簿","种田","卖菜"]
const BIND=["L","G","J"]
const KEYS=[["WASD","行走"],["Shift","跑步"],["E","互动"],["M","舆图"],["B","行囊"],["Esc","操作"]]

static func mini(ridge:bool,town:bool)->Rect2:
	return Rect2(1071,28,180,180 if ridge else 135 if town else 108)

static func control(ui,i:int)->Rect2:
	return Rect2(ui.thumb.position.x+60*i,ui.thumb.end.y+3,60,31)

static func journal(ui)->Rect2:
	return Rect2(ui.thumb.position.x,ui.thumb.end.y+39,ui.thumb.size.x,34)

static func show_life(game)->bool:
	return game.world_time.preview<0 and not game.farewell and not game.dialogue.speaker and not game.trails.viewing

static func hit(ui,p:Vector2)->int:
	if not show_life(ui.game):return -1
	for i in LIFE.size():
		if LIFE[i].has_point(p):return i
	return -1

static func span(ui,t:String,sz:int)->float:
	return ceilf(ui.font.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x)

static func word(ui,t:String,x:float,y:float,sz:=16,color:=PAPER,w:=-1.)->void:
	var at:=Vector2(roundf(x),roundf(y))
	var alignment:=HORIZONTAL_ALIGNMENT_CENTER if w>0 else HORIZONTAL_ALIGNMENT_LEFT
	ui.draw_string_outline(ui.font,at+Vector2.DOWN,t,alignment,w,sz,3,Color("091219ad"))
	ui.draw_string(ui.font,at,t,alignment,w,sz,color)

static func diamond(ui,p:Vector2,r:float,c:Color)->void:
	ui.draw_colored_polygon(PackedVector2Array([p+Vector2.UP*r,p+Vector2.RIGHT*r,p+Vector2.DOWN*r,p+Vector2.LEFT*r]),c)

static func wash(ui,a:Vector2,b:Vector2,c:Color,fade:=false)->void:
	# Extend the wash to the canvas edge and taper it in both directions.
	var top:=a.y==0.
	var start:=a.y if top else a.y-28.
	var stop:=b.y+47. if top else 720.
	var knee:=b.y-53. if top else b.y-36.
	var clear:=Color(c,0.)
	for segment in 2:
		var y0:=start if segment==0 else knee
		var y1:=knee if segment==0 else stop
		var first:=c if top or segment==1 else clear
		var last:=c if not top or segment==0 else clear
		var pts:=PackedVector2Array([Vector2(a.x,y0),Vector2(b.x,y0),Vector2(b.x,y1),Vector2(a.x,y1)])
		ui.draw_polygon(pts,PackedColorArray([clear,first,last,clear] if fade else [first,clear,clear,last]))

static func strip(ui,rect:Rect2,light:bool)->void:
	var a:=rect.position
	var b:=rect.end
	var pts:=PackedVector2Array([a+Vector2(4,0),Vector2(b.x-4,a.y),Vector2(b.x,a.y+4),
		b-Vector2(0,4),b-Vector2(4,0),Vector2(a.x+4,b.y),Vector2(a.x,b.y-4),a+Vector2(0,4)])
	ui.draw_colored_polygon(pts,Color("214a46f1") if light else Color("10212bdd"))
	pts.append(pts[0])
	ui.draw_polyline(pts,Color(HAIR,1. if light else .59),1.,true)

static func locale(ui,title:String,area:String)->void:
	var game=ui.game
	var time=game.world_time
	var last:=167. if show_life(game) else 129.
	# A translucent ink wash falls away before the playable path.
	wash(ui,Vector2(0,0),Vector2(365,last+10.),Color(DARK,.69))
	var outer:=Rect2(31,27,27,49)
	ui.draw_rect(outer,SEAL)
	ui.draw_rect(outer.grow(-2),Color(WARM,.89),false,1.)
	word(ui,"初",31,47,17,PAPER,27)
	word(ui,"章",31,68,17,PAPER,27)
	word(ui,title,70,51,30)
	word(ui,area,72,75,16,WARM)
	ui.draw_line(Vector2(31,84),Vector2(246,84),Color(HAIR,.58))
	diamond(ui,Vector2(248,84),2.5,HAIR)
	var p:=Vector2(46,108)
	var day:bool=time.darkness<.5
	var face:=Color("ffd384") if day else Color("c1dffe")
	ui.draw_circle(p,15.,Color("0c1828a7"))
	ui.draw_arc(p,14.,0.,TAU,48,Color(WARM,.67),1.,true)
	ui.draw_circle(p+Vector2.from_angle(TAU*time.hour/24.+PI*.5)*14.,2.5,WARM)
	ui.draw_circle(p,6.5,face,true,-1.,true)
	if not day:ui.draw_circle(p+Vector2(2.7,-2.6),5.1,INK,true,-1.,true)
	else:
		for k in 8:
			var d:=Vector2.from_angle(k*PI/4.)
			ui.draw_line(p+d*8.2,p+d*10.5,face,1.,true)
	word(ui,time.date_text(),70,103,15,PAPER)
	word(ui,time.MONTHS[time.month]+"  "+time.time_text()+"  "+time.WEATHER[time.weather],70,123,16,WARM)
	if show_life(game):
		strip(ui,Rect2(27,133,246,34),false)
		for k in 3:
			var tab:Rect2=LIFE[k]
			var hot:=tab.has_point(ui.get_local_mouse_position())
			if hot:ui.draw_rect(tab.grow(-3),Color("31544cda"))
			if k>0:ui.draw_line(tab.position+Vector2(0,9),tab.end-Vector2(tab.size.x,9),Color(HAIR,.58))
			word(ui,BIND[k],tab.position.x+12,155,15,WARM)
			word(ui,LABELS[k],tab.position.x+28,155,16,JADE if hot else PAPER)
		var festival:String=game.profile.life.event
		if festival or game.life_speed!=1:
			word(ui,festival+("  ×%d"%game.life_speed if game.life_speed!=1 else ""),32,191,17,WARM)
	if time.preview>=0:
		strip(ui,Rect2(363,20,554,35),false)
		word(ui,"预览    F6 时刻    F7 季节    F8 天气    F9 返回",363,43,16,WARM,554)

static func compass(ui,texture:Texture2D)->void:
	var r:Rect2=ui.thumb
	var back:=r.grow(4)
	back.size.y+=34
	strip(ui,back,false)
	ui.draw_texture_rect(texture,r,false,Color(.83,.86,.81))
	ui.draw_rect(r,Color(WARM,.74),false,1.,true)
	for v:Vector2 in [Vector2(-1,-1),Vector2(-1,1),Vector2(1,-1),Vector2(1,1)]:
		var a:=r.get_center()+r.size*v*.5
		ui.draw_line(a,a-Vector2(v.x,0)*11,WARM,2.)
		ui.draw_line(a,a-Vector2(0,v.y)*11,WARM,2.)
	var mouse:Vector2=ui.get_local_mouse_position()
	for k in 3:
		var cell:=control(ui,k)
		var hot:=cell.has_point(mouse)
		if hot:ui.draw_rect(cell.grow(-1),Color("355b52"))
		if k:ui.draw_line(cell.position+Vector2(0,8),cell.end-Vector2(60,8),Color(HAIR,.58))
		word(ui,["有声" if ui.game.muted else "静音","全屏","暂停"][k],cell.position.x,cell.get_center().y+5,15,JADE if hot else PAPER,60)
	if not ui.game.farewell:
		var tab:=journal(ui)
		strip(ui,tab,tab.has_point(mouse))
		word(ui,"Tab",tab.position.x+10,tab.position.y+22,15,WARM)
		word(ui,"山水行记",tab.position.x+46,tab.position.y+22,16)
		var start:=tab.end-Vector2(44,17)
		for j in 5:
			var p:=start+Vector2(8*j,0)
			var visited:bool=("scenery_"+ui.game.trails.SITES[j].key) in ui.game.profile.seen
			diamond(ui,p,3.3,JADE if visited else HAIR)
			if not visited:diamond(ui,p,1.93,INK)

static func track(ui,objective:String)->void:
	var x:=29.
	var y:=682.
	wash(ui,Vector2(0.,659.),Vector2(693.,705.),Color(DARK,.701))
	for pair in KEYS:
		var w:=span(ui,pair[0],14)+12.
		var label:=Rect2(x,y-12,w,23.)
		ui.draw_rect(label,Color(DARK,.74))
		ui.draw_rect(label,Color(WARM,.68),false,1.)
		word(ui,pair[0],x,y+4,14,WARM,w)
		word(ui,pair[1],x+w+6,y+5,15)
		x+=w+52.
	if not objective:return
	var length:=span(ui,objective,19)
	var edge:=1240.-length
	wash(ui,Vector2(edge-108.,655),Vector2(1280.,706.),Color(DARK,.86),true)
	var goal:=Vector2(edge-19.,681.)
	diamond(ui,goal,8.,WARM)
	diamond(ui,goal,6.,INK)
	diamond(ui,goal,3.,WARM)
	word(ui,objective,edge,688,19,WARM)
	ui.draw_line(Vector2(edge,695.),Vector2(1240.,695.),Color(HAIR,.481),1.)

static func action(ui,rect:Rect2,caption:String)->void:
	strip(ui,rect,rect.has_point(ui.get_local_mouse_position()))
	var p:=rect.position+Vector2(19.,19.)
	diamond(ui,p,13.,WARM)
	diamond(ui,p,11.,INK)
	word(ui,"E",p.x-9,p.y+5,15,WARM,18)
	word(ui,caption,rect.position.x+31,rect.position.y+25,17,PAPER,rect.size.x-37)

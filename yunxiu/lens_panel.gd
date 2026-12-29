extends RefCounted
## Quick comparisons use the same light table as the play camera. The nine
## motifs take the ambient, sun, fog and lamp colours from the actual kit.
const NAMES=["随时辰","日照","雪暮","林下","水岸","阴雨","灯市","暗室","高地"]
const GOLD=Color("f5d18b")
const PAPER=Color("f1e7ce")
const MUTED=Color("b5c9bd")
const LINE=Color("ab915da9")
var hot:=-1

static func bounds(i:int)->Rect2:
	return Rect2(455+i*75,605,68,74) if i<9 else Rect2(1136,605,103,74)

func paint_ridge(ui,i:int,box:Rect2,colors:Array)->void:
	var a:=box.position
	var air:Color=colors[0]
	var light:Color=colors[2]
	var fog:Color=colors[4]
	var lamp:Color=colors[5]
	var depth:=.56 if i in [6,7] else .28 if i in [2,5] else .06
	var sky:=fog.lerp(Color("19273d"),depth)
	var sun:=a+Vector2(45-i%3*9,11)
	ui.draw_rect(box,sky)
	if i in [0,3,4,8]:ui.draw_rect(Rect2(a+Vector2(0,12),Vector2(54,14)),sky.lerp(light,.36))
	if i!=5 and i!=7:
		ui.draw_circle(sun,6.,light if i!=0 else Color("ffd989"))
		if i==6:ui.draw_circle(sun+Vector2(3,-2),5.,sky)
	for plane in 2:
		var tint:=air.lerp(Color("08212b") if i!=3 else Color("11372e"),.45+plane*.32)
		var ridge:=PackedVector2Array([a+Vector2(0,31)])
		for n in range(10):
			var x:=float(n)*6.
			var y:=14.+plane*7.+sin(n*.749+plane*4.+i)*4.6+sin(n*2.03+i*6.4)*2.6
			if i==4 and plane:y=24.+sin(x*1.8)
			if i==7:y-=maxf(0.,14.-minf(x,54.-x))
			ridge.append(a+Vector2(x,clampf(floorf(y),0.,30.)))
		ridge.append(a+Vector2(54,31))
		ui.draw_colored_polygon(ridge,tint)
	if i in [1,6,7]:
		for n in 5:ui.draw_rect(Rect2(a+Vector2(8+n*9,25+n%2*3),Vector2(2,2)),lamp)
	if i==2 or i==5:
		for n in 9:
			ui.draw_rect(Rect2(a+Vector2(2+(17*n+7)%49,4+(7*n+3)%19),Vector2(2,2 if i==2 else 5)),Color("e9f3ff"))

func draw(ui,owner):
	var film=ui.game.film
	var frame:=Rect2(438,551,818,144)
	ui.draw_rect(frame,Color("0c2025ef"))
	ui.draw_rect(frame,Color("cba569"),false,1.4,true)
	ui.draw_rect(frame.grow(-7),LINE,false,1.,true)
	owner.text(ui,"光 影",457,587,21,GOLD)
	owner.text(ui,"本次游玩",525,587,15,MUTED)
	owner.text(ui,"Ctrl + 0–8   切换光照　　 Ctrl + F   景深",812,587,16,MUTED,424.)
	for i in 10:
		var rect:=bounds(i)
		var selected:bool=film.bokeh if i==9 else film.manual==i
		var hovered:=hot==i
		var ink:=GOLD if selected or hovered else PAPER
		ui.draw_rect(rect,Color("26544f") if selected else Color("244145") if hovered else Color("112d31"))
		ui.draw_rect(rect,ink if selected or hovered else LINE,false,1.7 if selected else 1.,true)
		if i==9:
			owner.text(ui,"景  深",rect.position.x,637,16,ink,rect.size.x)
			var status:="开启" if selected else "关闭"
			if selected and ui.game.graphics.settings.post==0:status="需标准效果"
			elif selected and ui.game.overview:status="全景暂停"
			owner.text(ui,status,rect.position.x,665,16,ink,rect.size.x)
			continue
		var row:Array=film.palette[film.KEYS[i] if i else "orchard"]
		paint_ridge(ui,i,Rect2(rect.position+Vector2(7,8),Vector2(54,31)),row)
		owner.text(ui,NAMES[i],rect.position.x,667,17,ink,rect.size.x)
		if selected:ui.draw_rect(Rect2(rect.position+Vector2(17,70),Vector2(34,3)),GOLD)

func mouse(ui,event)->bool:
	var last:=hot
	hot=-1
	for i in 10:
		if bounds(i).has_point(event.position):hot=i
	if hot!=last:ui.queue_redraw()
	if hot<0:return false
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		ui.game.film.set_choice(hot)
		ui.game.update_view(0.,true)
		ui.queue_redraw()
	return true

extends RefCounted
## Scenic framing only. The focus may pass over water without moving the player
## or claiming an entry in the separate twelve-sights journal.
const BOOK = {
	1:[
		["village_creek","溪桥晓色",Vector2(510,370),Vector4(900,17,-17,188)],
		["village_falls","泉边山寺",Vector2(672,302),Vector4(791,16,-4,183)]],
	2:[
		["town_tower","问仙云阙",Vector2(535,348),Vector4(851,17,-9,296)],
		["town_gate","北关叠翠",Vector2(924,166),Vector4(813,18,11,145)],
		["town_books","停云书市",Vector2(2095,279),Vector4(966,18,-9,205)],
		["town_west","西桥茶烟",Vector2(263,877),Vector4(811,20,29,117)],
		["town_market","灯市临江",Vector2(1505,958),Vector4(923,18,-17,129)],
		["town_port","南埠千帆",Vector2(2067,1402),Vector4(942,20,28,162)]],
	3:[
		["ridge_falls","落霞飞瀑",Vector2(612,456),Vector4(836,21,13,101)],
		["ridge_shrine","古寺悬灯",Vector2(848,433),Vector4(783,22,-6,117)]],
	4:[
		["ruins_bell","天柱镇钟",Vector2(660,494),Vector4(891,21,6,134)],
		["ruins_stars","星门石鲸",Vector2(493,354),Vector4(742,21,13,118)]]
}
const REGIONS = ["","青溪村","清河镇","落霞岭","天柱山"]
const BUTTONS = [Rect2(31,647,142,53),Rect2(185,647,142,53),
	Rect2(800,647,142,53),Rect2(957,647,127,53),Rect2(1099,647,144,53)]
const KEYS = [KEY_LEFT,KEY_RIGHT,KEY_T,KEY_H,KEY_ESCAPE]
var g
var active = 0
var start_time = 0.
var duration = 1.45
var from_point = Vector2.ZERO
var from_lens = Vector4.ZERO
var point = Vector2.ZERO
var lens = Vector4.ZERO
var capture_start = true

func setup(game):
	g = game

func available():
	return g != null and BOOK.has(g.land) and "stage" in g.view

func enter():
	if not available() or g.mode!="walk":return
	var picks = BOOK[g.land]
	active = 0
	for i in range(1,picks.size()):
		if g.pos.distance_squared_to(picks[i][2])<g.pos.distance_squared_to(picks[active][2]):
			active = i
	g.set_mode("lookout")
	g.banner = 0.
	g.display = 0.
	capture_start = true
	duration = 1.45
	start_time = 0.
	g.mix.fx("jade")

func apply_view():
	if g.mode!="lookout" or not available():return
	var stage = g.view.stage
	if capture_start:
		from_point = g.view.camera_point
		var above = stage.focus.y/stage.S - stage.altitude(g.land,from_point)
		from_lens = Vector4(stage.width,-rad_to_deg(stage.camera.rotation.x),stage.yaw,above)
		capture_start = false
	var pick = BOOK[g.land][active]
	var f = smoothstep(0.,duration,g.age-start_time)
	point = from_point.lerp(pick[2],f)
	lens = from_lens.lerp(pick[3],f)
	# Rise above roofs on the way across the city. Interpolate absolute focus
	# elevation so a stair crossing underneath the camera does not jolt the view.
	var rise = lerpf(stage.altitude(g.land,from_point),stage.altitude(g.land,pick[2]),f)
	lens.w += rise-stage.altitude(g.land,point)+sin(PI*f)*minf(105.,from_point.distance_to(pick[2])*.12)
	g.view.camera_point = point
	stage.compose(point,lens.x,lens.y,lens.z,lens.w,g.clock,g.pos)

func select(i):
	if i==active:return
	if not capture_start:
		from_point = point
		from_lens = lens
	active = i
	start_time = g.age
	duration = clampf(.74+from_point.distance_to(BOOK[g.land][i][2])*.00061,.88,1.82)
	g.mix.fx("bell",1.15)
	g.queue_redraw()

func keyboard(code):
	if g.mode!="lookout":return
	match code:
		KEY_LEFT,KEY_UP,KEY_A,KEY_W:select(posmod(active-1,BOOK[g.land].size()))
		KEY_RIGHT,KEY_DOWN,KEY_D,KEY_S:select((active+1)%BOOK[g.land].size())
		KEY_H:g.clean = not g.clean
		KEY_T:
			g.change_hour()
			if not g.save_error:g.display = 0.
		KEY_ESCAPE,KEY_Y:
			g.set_mode("walk")
			g.mix.fx("bell",.8)
	g.queue_redraw()

func mouse(at):
	if g.mode!="lookout":return
	if g.clean:
		keyboard(KEY_H)
		return
	for i in BUTTONS.size():
		if BUTTONS[i].has_point(at):
			keyboard(KEYS[i])
			return
	for i in BOOK[g.land].size():
		if at.distance_to(dot_pos(i))<19.:
			select(i)
			return
	if at.y>105. and at.y<630.:keyboard(KEY_LEFT if at.x<640. else KEY_RIGHT)

func dot_pos(i):
	return Vector2(640.+(i-(BOOK[g.land].size()-1)*.5)*37.,673.)

func paint(p):
	if g.clean or g.mode!="lookout":return
	var picks = BOOK[g.land]
	var moon = g.voyage.state.night
	var ink = Color("06141eee")
	var fine = Color("f6d598a8")
	p.wash(Rect2(0,0,1280,133),ink,Color("07172300"),false)
	p.wash(Rect2(0,577,1280,143),Color("07172300"),Color("06121bfd"),false)
	p.seal("山河",45,25)
	p.label(REGIONS[g.land]+"    /    远  眺",102,43,18,p.GOLD,230,false,p.ui)
	p.label(picks[active][1],99,89,41,p.WHITE,260,false,p.title)
	p.label("夜  色" if moon else "白  昼",1090,49,20,p.SILK,101,true)
	var orb = Vector2(1208,41)
	g.draw_circle(orb,11.,p.GOLD)
	if moon:g.draw_circle(orb+Vector2(4,-3),9.,Color("152637"))
	else:
		for j in 8:
			var ray = Vector2.RIGHT.rotated(TAU*j/8.)
			g.draw_line(orb+ray*15,orb+ray*19,p.GOLD,2.,true)
	p.rule(1090,66,137,fine)
	p.label("%02d   /   %02d"%[active+1,picks.size()],534,644,19,p.SILK,212,true,p.ui)
	var a = dot_pos(0)
	var b = dot_pos(picks.size()-1)
	g.draw_line(a-Vector2(45,0),b+Vector2(45,0),fine,1.,true)
	for i in picks.size():
		var q = dot_pos(i)
		p.diamond(q,10 if active==i else 6,p.GOLD if active==i else p.MUTED)
		p.diamond(q,7 if active==i else 4,p.STAMP if active==i else p.INK)
	var prompts = ["上一景","下一景","换时辰","净屏","返回"]
	var caps = ["←","→","T","H","Esc"]
	for i in BUTTONS.size():
		var r = BUTTONS[i]
		var hot = r.has_point(g.get_local_mouse_position())
		if hot:p.pad(r,Color("21545dce"),7)
		p.badge(caps[i],r.position.x+7,r.position.y+13,42 if i==4 else 33)
		p.label(prompts[i],r.position.x+56,r.position.y+33,19,p.GOLD if hot else p.WHITE,72,false,p.ui)

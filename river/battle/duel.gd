extends Control
## Drawn on the active map. Create a fresh control for each challenge.
signal finished(result: Dictionary)

const Resolver = preload("res://river/battle/current.gd")
const Sprites = preload("res://river/battle/bestiary.gd")
const Brush = preload("res://pixel/panels.gd")
const People = preload("res://xianxia/people.gd")
const SCREEN = Rect2(0,0,1280,720)
const WHITE = Color("ffefd1")
const PAPER = Color("fff8dc")
const GOLD = Color("ffcf75")
const MINT = Color("84edc5")
const ICE = Color("87dfea")
const EMBER = Color("ff9575")
const FADED = Color("a7babe")
const SHADOW = Color("091a2a")
const HELP = Rect2(984,658,125,46)
const LEAVE = Rect2(1112,658,121,46)
const YES = Rect2(655,394,221,56)
const NO = Rect2(404,394,221,56)
const CLOSE = Rect2(542,509,196,49)
const SFX = {
	"hit":preload("res://audio/story/wood.wav"),
	"break":preload("res://audio/story/jade.wav"),
	"burst":preload("res://audio/story/splash.wav"),
	"step":preload("res://audio/story/skim.wav"),
	"tap":preload("res://audio/tap.wav"),
	"win":preload("res://audio/finish.wav"),
	"aid":preload("res://audio/story/bell.wav"),
	"tone":preload("res://audio/chime.wav")
}
var fight = Resolver.new()
var brush = Brush.new()
var painter = Sprites.new()
var frames = {}
var channels = []
var audio_cursor = 0
var sound = true
var active = false
var elapsed = 0.
var clock = 0.
var mode = ""
var selected = 0
var yes = false
var report = {}
var last_message = ""
var warning = ""
var timer = 0.
var tint = MINT
var prev = {}
var fit = 1.
var offset = Vector2.ZERO
var visible_hp = 0.
var visible_foe = 0.
var command_notes = []
var locked_notes = []

func _ready():
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = MOUSE_FILTER_STOP
	z_index = 87
	brush.setup(self)
	for i in 5:
		var ch=AudioStreamPlayer.new()
		add_child(ch)
		channels.append(ch)
	resize_view()
	get_viewport().size_changed.connect(resize_view)

func resize_view():
	size = get_viewport_rect().size
	fit = minf(size.x / SCREEN.size.x, size.y / SCREEN.size.y)
	offset = ((size - SCREEN.size*fit)*.5).round()

func begin(enemy_id:String, stats:Dictionary) -> void:
	fight.setup(enemy_id,stats)
	sound = stats.get("sound",true)
	active = true
	tint = {"reed":GOLD,"kite":EMBER,"stag":MINT,"bell":GOLD,"tide":ICE,"shade":Color("cdace8")}[fight.id]
	frames.clear()
	if DisplayServer.get_name() != "headless":
		for k in (["tide","surge"] if fight.id == "tide" else [fight.id]):
			frames[k] = []
			for i in [0,1,3]:
				frames[k].append(painter.make(k,i))
	selected = fight.intent()[2]
	visible_hp = fight.hp
	visible_foe = fight.creature_hp
	last_message = ""
	change("select")
	fx("break",.75,-10)

func change(next:String):
	mode = next
	elapsed = 0.
	timer = 0.
	warning = ""
	queue_redraw()

func fx(k:String,pitch=1.,gain=-7.):
	if not sound or channels.is_empty(): return
	var ch = channels[audio_cursor]
	audio_cursor = (audio_cursor+1)%channels.size()
	ch.stream = SFX[k]
	ch.pitch_scale = pitch
	ch.volume_db = gain
	ch.play()

func finish():
	if not active: return
	active = false
	mode = "closed"
	hide()
	finished.emit(fight.result())

func flee():
	if not active: return
	fight.retreat()
	finish()

func autoplay() -> Dictionary:
	# Uses legal player commands and the standard damage and consumption rules.
	for i in 80:
		if fight.done: break
		fight.resolve(fight.suggest())
	if not fight.done: fight.retreat()
	var outcome = fight.result()
	finish()
	return outcome

func choose(i:int):
	if selected != i:
		selected = i
		timer = 0.
		fx("tap",1.35,-16)
	queue_redraw()

func act(i:int):
	if not active or mode != "select": return
	choose(i)
	var reason = fight.why_locked(i)
	if reason != "":
		warning = reason
		timer = 1.45
		fx("hit",.69,-14)
		return
	command_notes.clear()
	locked_notes.clear()
	for j in 5:
		command_notes.append(move_note(j))
		locked_notes.append(fight.why_locked(j)!="")
	prev = {"guard":fight.guard,"max":fight.guard_max,"qi":fight.qi,"phase":fight.phase,
		"hp":fight.hp,"creature":fight.creature_hp,"cursor":fight.cursor,"turns":fight.turns}
	report = fight.resolve(i)
	change("action")
	fx(["step","tone","break","burst","aid"][i],1.14 if i != 3 else .85,-8)

func end_action():
	visible_hp = fight.hp
	visible_foe = fight.creature_hp
	last_message = ""
	if report.shift:
		last_message = "江海逆转，鲲已改换招式"
		tint = Color("ffb381")
	elif report.broken:
		last_message = "破势！打断%s，下一击增伤八成" % report.reply
	elif report.incoming > 0:
		last_message = "%s  −%d  %s" % [report.reply, report.incoming, report.effect]
	if fight.done:
		change("result")
		fx("win" if fight.hp else "hit",1. if fight.hp else .53)
	else:
		change("select")
		if fight.guard==0 and fight.qi >= 3: selected=3
		elif selected>=2: selected=0
		if report.shift: fx("break",.63)

func _process(dt):
	if not active: return
	var past = elapsed
	clock += dt
	elapsed += dt
	timer = maxf(0.,timer-dt)
	if mode=="action":
		if past < .21 and elapsed >= .21:
			if report.hit: fx("hit",1.14 if report.move!=3 else .8)
			if report.broken: fx("break",1.1)
			if report.aid!="":fx("aid",1.3)
		if past < .68 and elapsed >= .68 and report.incoming:
			fx("hit",.75,-5)
			if report.heavy:fx("burst",.82,-11)
		var h = prev.hp + report.heal if elapsed>.21 else prev.hp
		if elapsed>=.68: h=fight.hp
		var e = prev.creature if elapsed<.21 else fight.creature_hp
		visible_hp = lerpf(visible_hp,h,1.-exp(-dt*16.))
		visible_foe = lerpf(visible_foe,e,1.-exp(-dt*16.))
		if elapsed > (1.05 if report.incoming else .85): end_action()
	queue_redraw()

func button(i):
	return Rect2(55+i*236,543,226,98)

func _input(ev):
	if not active or not is_visible_in_tree(): return
	if ev is InputEventKey:
		if not ev.pressed or ev.echo or ev.alt_pressed or ev.ctrl_pressed: return
		if ev.keycode in [KEY_N,KEY_F]: return
		get_viewport().set_input_as_handled()
		key(ev.keycode)
	elif ev is InputEventMouseButton:
		if not ev.pressed: return
		get_viewport().set_input_as_handled()
		if ev.button_index==MOUSE_BUTTON_RIGHT: key(KEY_ESCAPE)
		elif ev.button_index==MOUSE_BUTTON_LEFT: pointer((ev.position-offset)/fit,true)
	elif ev is InputEventMouseMotion:
		get_viewport().set_input_as_handled()
		pointer((ev.position-offset)/fit,false)

func key(k):
	var confirm = k in [KEY_E,KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]
	var left = k in [KEY_LEFT,KEY_UP,KEY_A,KEY_W]
	var right = k in [KEY_RIGHT,KEY_DOWN,KEY_D,KEY_S]
	match mode:
		"select":
			if k >= KEY_1 and k <= KEY_5: act(k-KEY_1)
			elif k>=KEY_KP_1 and k<=KEY_KP_5: act(k-KEY_KP_1)
			elif left: choose(posmod(selected-1,5))
			elif right:choose((selected+1)%5)
			elif confirm: act(selected)
			elif k==KEY_ESCAPE:
				yes=false
				change("leave")
			elif k==KEY_H:change("help")
		"action":
			if confirm and elapsed > .23: end_action()
		"leave":
			if left or right: yes=not yes
			if k==KEY_ESCAPE: change("select")
			elif confirm:
				if yes: flee()
				else:change("select")
		"help":
			if confirm or k in [KEY_ESCAPE,KEY_H]: change("select")
		"result":
			if elapsed>.28 and (confirm or k==KEY_ESCAPE): finish()

func pointer(p,click):
	match mode:
		"select":
			for i in 5:
				if button(i).has_point(p):
					choose(i)
					if click: act(i)
					return
			if HELP.has_point(p) and click:key(KEY_H)
			elif LEAVE.has_point(p) and click:key(KEY_ESCAPE)
		"action":
			if click and elapsed > .23: end_action()
		"leave":
			if NO.has_point(p) or YES.has_point(p):
				yes = YES.has_point(p)
				if click:key(KEY_E)
		"help","result":
			if click:key(KEY_E)

func label(s,x,y,px,k=WHITE,w=0,center=false,face=null):
	brush.label(s,x,y,px,k,w,center,face if face else brush.ui)

func heading(s,x,y,px,k=WHITE,w=0,center=false):
	brush.label(s,x,y,px,k,w,center,brush.font)

func _draw():
	if not active or fit<=0: return
	draw_rect(Rect2(Vector2.ZERO,size),Color("06172a82"))
	draw_set_transform(offset,0.,Vector2.ONE*fit)
	brush.wash(Rect2(0,0,1280,270),Color("061625ed"),Color("0a183200"),false)
	brush.wash(Rect2(0,257,1280,257),Color("05102300"),Color("081a29b2"),false)
	brush.wash(Rect2(0,434,1280,137),Color("0a192900"),Color("071622f8"),false)
	draw_rect(Rect2(0,571,1280,149),Color("071622f8"))
	draw_stage()
	draw_stats()
	draw_commands()
	if mode in ["result","help","leave"]:draw_modal()

func gauge(x,y,n,hp,cap,k):
	draw_rect(Rect2(x,y,n,10),Color("03101df2"))
	var w=roundf((n-4)*clampf(float(hp)/cap,0.,1.))
	if w>0.:
		brush.wash(Rect2(x+2,y+2,w,6),k.darkened(.26),k)
		draw_rect(Rect2(x+2,y+2,w,1),PAPER)

func draw_stats():
	var wait=mode=="action" and elapsed<.21
	var qi=prev.qi if wait else fight.qi
	var guard=prev.guard if wait else fight.guard
	var limit=prev.max if wait else fight.guard_max
	var phase=prev.phase if wait else fight.phase
	heading("阿 禾",55,64,37,PAPER)
	label("境阶  %d"%fight.level,157,62,18,FADED)
	label("%d / %d"%[roundi(visible_hp),fight.hp_max],247,63,23,WHITE,146,true)
	gauge(56,78,330,visible_hp,fight.hp_max,MINT if visible_hp > fight.hp_max*.3 else EMBER)
	label("真气",56,120,18,ICE)
	for i in 5:
		var p=Vector2(124+33*i,113)
		brush.diamond(p,12,Color("52898d"))
		brush.diamond(p,10,Color("072439"))
		if i<qi:
			brush.diamond(p,8,MINT)
			brush.diamond(p-Vector2(2,2),3,PAPER)
	if qi>=3:label("可出剑",290,120,16,GOLD)
	heading(fight.species,871,64,35,PAPER)
	label("%d / %d"%[roundi(visible_foe),fight.creature_max],1083,63,23,WHITE,149,true)
	gauge(869,78,355,visible_foe,fight.creature_max,EMBER)
	label("灵甲" if guard else "破势",870,120,18,GOLD)
	for i in limit:
		var x=932+i*27
		var k=GOLD if i<guard else Color("425269")
		draw_colored_polygon(PackedVector2Array([Vector2(x,103),Vector2(x+18,103),Vector2(x+17,116),Vector2(x+9,122),Vector2(x+1,116)]),k)
		if i<guard: draw_rect(Rect2(x+2,104,14,2),WHITE)
	if fight.id=="tide": label("初潮" if phase==1 else "逆潮",1165,119,17,tint)
	var turn = fight.turns if mode=="action" or fight.done else fight.turns+1
	if mode=="action":
		category("第 %d 合"%turn,640,44,GOLD)
		var announce = Resolver.MOVES[report.move]
		if elapsed>=.54:
			announce = "破  势" if report.broken else "逆  潮" if report.shift else report.reply if report.incoming else "平  息"
		heading(announce,433,99,42,GOLD if elapsed<.54 or not report.incoming else EMBER,414,true)
	elif not fight.done:
		category("第 %d 合"%turn,640,44,GOLD)
		var threat=fight.incoming()
		var note = {"":"", "drain":"  ·  散气 1","shell":"  ·  补甲 1","mend":"  ·  愈合 12"}[fight.effect()]
		var warning_text = ("重击  " if threat >= 27 else "来招  ")+fight.intent()[0]+"   −%d"%threat+note
		brush.pad(Rect2(449,66,382,48),Color("351e2cc9") if threat>=27 else Color("0b2439c6"),6)
		label(warning_text,449,98,22,EMBER if threat>=27 else WHITE,382,true)
		label("下回合    %s"%fight.intent(1)[0],471,139,16,Color("d4dcd1"),338,true)

func category(s,x,y,k):
	heading(s,x-77,y,24,k,154,true)
	for signum in [-1,1]:
		var p=Vector2(x+68*signum,y-9)
		brush.diamond(p,5,k)
		draw_line(p,p+Vector2(64*signum,0),Color(k,.68),1.)

func halo(center,k,r):
	for i in range(8,0,-1):
		draw_circle(center,r*i/8.,Color(k,.033))

func ellipse(p,rx,ry,k,outline=false):
	var points=PackedVector2Array()
	for i in 97:
		var phi=i*TAU/96.
		points.append(p+Vector2(rx*cos(phi),ry*sin(phi)))
	if outline:draw_polyline(points,k,1.5,true)
	else:draw_colored_polygon(points,k)

func circle_seal(base,r,k):
	ellipse(base,r+20,38,Color("04122663"))
	ellipse(base,r,29,Color(k,.14))
	ellipse(base,r,29,Color(k,.78),true)
	ellipse(base,r-12,25,Color(k,.55),true)
	ellipse(base,r*.49,14,Color(k,.3),true)
	for i in 18:
		var a=clock*.19+i*TAU/18.
		var q =base+Vector2(cos(a)*(r-5),sin(a)*27.)
		var direction=Vector2(cos(a)*10.,sin(a)*3.)
		draw_line(q-direction,q+direction,Color(k,.7),2.)
		if i%3==0:brush.diamond(q,4,WHITE)
	for j in 21:
		var progress=fposmod(clock*.22+j*.653,1.)
		var x=sin(j*19.+clock*.39)*r
		var y=cos(j*11.+clock*.39)*23.-progress*(78+j*7)
		var point=(base+Vector2(x,y)).round()
		brush.diamond(point,1.+j%3,Color(k,sin(PI*progress)))

func person(index,base,scale_px,cell,modulate_color=Color.WHITE):
	var slot=12+(cell-8)*2 if cell in [9,10,11] else 0
	People.draw(self,index,base,2,slot,scale_px*.5,modulate_color)

func draw_stage():
	var a=mode=="action"
	var hurt=a and report.incoming>0
	var strike=a and report.hit>0
	var h=Vector2(356,445)
	var e=Vector2(911,429)
	var z=Vector2(188,386)
	var pulse=sin(clock*2.6)
	var flash=clampf(1.-absf(elapsed-.26)*9.,0.,1.) if strike else 0.
	var recoil=clampf(1.-absf(elapsed-.73)*7.,0.,1.) if hurt else 0.
	var jump=sin(PI*clampf(elapsed/.5,0.,1.)) if strike else 0.
	var rush=sin(PI*clampf((elapsed-.49)/.48,0.,1.)) if hurt else 0.
	var aid=fight.ally in ["stone","zhu"]
	if aid:
		ellipse(z,53,11,Color("10162c8f"))
		var aiding=a and report.aid!=""
		var help=jump*20. if aiding else 0.
		person(7 if fight.ally=="zhu" else 5,z+Vector2(help,-help*.7),3,19 if aiding else 8)
		brush.pad(Rect2(87,403,202,33),Color("0a1929d3"),4)
		var name_s="小竹 · 回春" if fight.ally=="zhu" else "石头 · 飞石"
		var count=3-prev.turns%3 if a else 3-fight.turns%3
		label(name_s+("  本回合" if count==1 else "  %d 合"%count),88,426,16,MINT if count==1 else WHITE,200,true)
	circle_seal(h,111,MINT)
	circle_seal(e,163,tint)
	halo(h+Vector2.UP*72,MINT,124.)
	halo(e+Vector2.UP*104,tint,168.)
	var hero=h+Vector2(jump*106.-recoil*27.,-jump*42.-recoil*16.-maxf(0.,pulse)*3.)
	var guarding=a and report.move==2
	var cell=8
	if jump>.1:cell=8+int(elapsed*16.)%4
	elif guarding:cell=17
	if fight.hp==0 and mode=="result":cell=17
	person(1,hero,4,cell,Color(1.,1.-recoil*.6,1.-recoil*.75))
	if guarding:
		draw_circle(hero+Vector2.UP*80,105,Color(MINT,.18))
		draw_arc(hero+Vector2.UP*80,105,-1.33,1.33,34,MINT,4.,true)
	elif not fight.done or a:
		var grip=hero+Vector2(32,-57)
		var tip=grip+Vector2(60,-42+int(pulse*3.)-jump*24.)
		draw_line(grip-Vector2(13,-10),grip,SHADOW,9)
		draw_line(grip,tip,SHADOW,12)
		draw_line(grip,tip,ICE,6)
		draw_line(grip+Vector2.UP*2,tip+Vector2.UP*2,PAPER,3)
		draw_line(grip-Vector2(8,10),grip+Vector2(8,10),GOLD,5)
		brush.diamond(grip,5,WHITE)
	var monster = "surge" if fight.phase==2 and (not a or not report.shift or elapsed>.41) else fight.id
	var altitude=12+sin(clock*2.)*11 if fight.id in ["kite","shade","tide"] else 2+pulse*2
	var foe=e+Vector2(flash*32.-rush*126.,-altitude-rush*25.-flash*13.)
	var zoom=3.15 if fight.id=="tide" else 2.55 if fight.id=="reed" else 2.85
	if frames.has(monster):
		var n=[0,1,0,2][int(clock*4.)%4]
		var texture=frames[monster][n]
		var rect=Rect2((foe-Vector2(64,94)*zoom).round(),(Vector2(128,96)*zoom).round())
		var alpha=1. if fight.creature_hp>0 else clampf(1.-(elapsed-.2)*1.4,0.,1.) if a else 0.
		draw_texture_rect(texture,rect,false,Color(1.+flash,1.+flash,1.+flash,alpha))
	if a:
		if strike: streak(hero+Vector2(41,-84),foe+Vector2(-44,-93),elapsed,report.move)
		if hurt: streak(foe+Vector2(-71,-68),hero+Vector2(29,-71),elapsed-.47,5)
		if report.hit>0: number(foe+Vector2(-108,-154),elapsed-.21,"−%d"%report.hit,GOLD)
		if report.heal>0: number(hero+Vector2(-34,-119),elapsed-.21,"+%d"%report.heal,MINT)
		if hurt:number(hero+Vector2(68,-102),elapsed-.68,"−%d"%report.incoming,EMBER)
		if report.broken and elapsed>.22:category("破势",631,269,GOLD)
		if report.aid=="stone":streak(z+Vector2.UP*70,e+Vector2.UP*60,elapsed+.02,1)
		elif report.aid=="zhu":streak(z+Vector2.UP*70,h+Vector2.UP*60,elapsed+.02,1)
	elif not fight.done:
		var tip="破势  ·  招伤 ×1.8" if fight.guard==0 else "破绽  ·  "+Resolver.KEYS[fight.intent()[2]]+"  破甲 2"
		brush.pad(Rect2(806,456,210,35),Color("0b1c2ef5"),6)
		label(tip,806,480,18,GOLD,210,true)
		if last_message!="" and elapsed<3.:
			brush.pad(Rect2(478,159,324,36),Color("0b1c2ead"),4)
			label(last_message,482,184,18,WHITE,316,true)

func streak(start,end,time,style):
	if time<0. or time>.51:return
	var k=[GOLD,ICE,MINT,MINT,MINT,EMBER][style]
	var n=clampf(time/.235,0.,1.)
	var tip=start.lerp(end,n)
	var alpha=1.-smoothstep(.21,.48,time)
	for i in 4:
		var tail=start.lerp(end,maxf(0.,n-.3-.08*i))
		var offset_y=sin(i*4.+time*17.)*(i+1)*8.
		draw_line(tail+Vector2(0,offset_y),tip,Color(k,alpha*(.7 if i else 1.)),3 if i else 7,true)
	if style==1:
		for i in 3:draw_arc(tip,14+i*18,0.,TAU,39,Color(ICE,alpha),3.,true)
	if time<.19:return
	var u=clampf((time-.19)/.32,0.,1.)
	if style in [0,3,5]:
		draw_arc(end+Vector2(-80,-136),161,0.,1.61,24,Color(k,alpha),19. if style==3 else 8.,true)
		draw_arc(end+Vector2(-80,-136),168,0.,1.35,24,Color(WHITE,alpha),4.,true)
	halo(end,Color(k),100.*alpha)
	for i in 24:
		var d=Vector2.from_angle(i*2.4)
		draw_line(end+d*u*85.,end+d*(u*128.+7.+i%3*6),Color(WHITE if i%3 else k,1.-u),2+i%3,true)

func number(at,t,s,k):
	if t<0. or t>.58:return
	var p=at+Vector2.UP*(t*83.+sin(t*PI/.58)*13.)
	for dp in [Vector2(3,3),Vector2(-2,-1),Vector2.ZERO]:
		label(s,p.x+dp.x-70,p.y+dp.y,41,SHADOW if dp else k,140,true)

func move_note(i):
	var lock=fight.why_locked(i)
	if lock!="":return lock
	var p=fight.describe(i)
	if i==2:return "减伤八成  ·  聚气 2"
	if i==4:return "回复 %d  ·  聚气 1"%p.heal
	if i==3:return "伤害 %d  ·  尽耗真气"%p.hit
	return "伤害 %d  ·  破甲 %d"%[p.hit,p.erosion] if fight.guard else "伤害 %d  ·  聚气 %d"%[p.hit,p.gain]

func draw_commands():
	var tip="破甲可打断来招，趁破势用归潮斩。"
	if fight.guard==0:
		tip="破势只持续这一合，攻击伤害提高八成。"
	elif selected in [0,1]:
		tip="剑伤更高，玉中破绽多聚一点气。命中破绽可破甲两点，破尽即打断来招。"
	elif selected==2:
		tip="抱元可抵挡八成伤害，免疫来招特效，回复气血并聚气两点。"
	elif selected==3:
		tip="至少需要三点真气。真气越足伤害越高，破势时威力最强。"
	elif selected==4:
		tip="回复约一半气血，聚气一点。服药后敌人仍会出招。"
	if timer>0.:tip=warning
	if mode=="action":
		tip="战法施展中    ·    E 或左键快进"
	label(tip,58,521,18,EMBER if timer>0. else WHITE,1140)
	for i in 5:
		var rect=button(i)
		var x=rect.position.x
		var hot=i==selected
		var locked=locked_notes[i] if mode in ["action","result"] else fight.why_locked(i)!=""
		var color=GOLD if hot else FADED if locked else WHITE
		brush.pad(rect, GOLD if hot else Color("273c4a"),6)
		brush.pad(rect.grow(-2),Color("214e50") if hot else Color("0b1c29") if locked else Color("102b3c"),6)
		if hot:
			brush.diamond(Vector2(x+113,543),6,GOLD)
			draw_line(Vector2(x+18,641),Vector2(x+208,641),GOLD,2)
		brush.pad(Rect2(x+16,560,26,26),GOLD if hot else Color("314859"),4)
		label(str(i+1),x+16,580,18,SHADOW if hot else FADED,26,true)
		var text=Resolver.MOVES[i]+(" ×%d"%(fight.potions-fight.used) if i==4 else "")
		heading(text,x+46,587,28,color,135,true)
		if (i==fight.intent()[2] and fight.guard>0 or i==3 and fight.guard==0) and not locked:
			brush.diamond(Vector2(x+196,574),8,MINT)
			brush.diamond(Vector2(x+196,574),4,SHADOW)
		label(command_notes[i] if mode in ["action","result"] else move_note(i),x+8,622,17,FADED if locked else MINT if hot else WHITE,210,true)
	label("1 – 5   出招　　  ← →   选择　　  E   确认",60,688,17,FADED)
	for box in [HELP,LEAVE]:
		brush.pad(box.grow(-3),Color("1a3142"),5)
		label("H   战法" if box==HELP else "Esc   撤离",box.position.x,688,17,WHITE,box.size.x,true)

func draw_modal():
	draw_rect(SCREEN,Color("020b1caa"))
	if mode=="help":
		brush.frame(Rect2(272,120,736,476),Color("0e2235"),GOLD)
		heading("问潮战法",299,194,41,GOLD,682,true)
		brush.rule(328,219,624)
		var aid = "石头每三合助攻一次，再破一点甲。" if fight.ally=="stone" else "小竹每三合施术，恢复气血。" if fight.ally=="zhu" else "同伴入队后，每三合会出手一次。"
		var info=[
			["辨招","中间预告敌招与伤害。命中破绽，破甲两点。"],
			["破势","打空灵甲中断来招，额外聚气一点。叩玉命中破绽多聚一点。"],
			["归潮","破势后下一击增伤八成。真气满三点可出归潮斩。"],
			["守心","抱元减伤、回血、聚气，亦可防散气、补甲与愈合。"],
			["同伴",aid]]
		for i in info.size():
			heading(info[i][0],329,265+i*48,23,MINT)
			label(info[i][1],412,265+i*48,19,WHITE,535)
		brush.pad(CLOSE,Color("23504f"),6)
		label("E   返回",542,542,20,GOLD,196,true)
		return
	brush.frame(Rect2(338,214,604,282),Color("0e2235"),GOLD)
	if mode=="leave":
		heading("暂避锋芒？",372,290,41,GOLD,536,true)
		label("本次挑战将结束。整备后可再次挑战。",363,347,20,WHITE,554,true)
		for box in [NO,YES]:
			var active_choice= (box==YES)==yes
			brush.pad(box,Color("27615b") if active_choice else Color("1b3042"),6)
			label("撤离" if box==YES else "继续战斗",box.position.x,429,22,GOLD if active_choice else WHITE,box.size.x,true)
	else:
		var win=fight.hp>0
		heading("潮  平" if win else "气  竭",372,297,50,GOLD if win else EMBER,536,true)
		label("%s    ·    %d 合    ·    用药 %d"%( [fight.species,fight.turns,fight.used] ),370,353,21,WHITE,540,true)
		brush.rule(416,382,448)
		label("E   继续",423,445,22,MINT,434,true)

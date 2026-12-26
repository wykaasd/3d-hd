extends Control
## The smallholding is a self-contained 3D viewport with a persistent ledger.
const Farm=preload("res://living/yard/husbandry.gd")
const Courtyard=preload("res://living/yard/grounds.gd")
const GOLD=Color("f2c983")
const INK=Color("1b2221")
const PANEL=Color("182422f7")
const BORDER=Color("96744e")
const CREAM=Color("faefcf")
const DUST=Color("c7c1a6")
const JADE=Color("315f50")
const VERMILION=Color("9c4529")
const MINT=Color("afe5ba")
var game
var estate
var selected:=7
var watch:=-1
var choice:=""
var moving:=false
var demolish:=false
var message:=""
var timer:=0.
var mouse:=Vector2(-100,-100)
var buttons=[]
var scene=Courtyard.new()
var font=SystemFont.new()
var rhythm:=0.
var closing:=false

static func advance(life:Dictionary,day:int,rain:bool):
	Farm.advance(life,day,rain)

func _ready():
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	font.font_names=PackedStringArray(["KaiTi","STKaiti","Microsoft YaHei"])
	var first=not game.profile.life.get("yard") is Dictionary or not game.profile.life.yard.get("plots") is Array
	estate=Farm.ensure(game.profile.life)
	add_child(scene)
	scene.build(game.world_time,estate)
	if first:
		game.life_changed()
		tell("已备好一座鸡舍，今夜收下第一枚鸡蛋。")

func tell(s):
	message=s
	timer=4.5
	queue_redraw()

func _process(delta):
	timer=maxf(0.,timer-delta)
	rhythm+=delta
	if rhythm>.05:
		rhythm=0.
		queue_redraw()

func click_site(i:int):
	if i<0:return
	demolish=false
	var error=""
	if moving:
		var p=Farm.at(estate,selected)
		error=Farm.relocate(estate,p,i)
		if not error:
			moving=false
			tell(p.kind+"已迁好")
	elif choice:
		error=Farm.place(game.profile,choice,i)
		if not error:
			tell(choice+"落成")
			choice=""
	else:
		selected=i
		timer=0.
		queue_redraw()
		return
	if error:
		tell(error)
		return
	selected=i
	refresh()

func refresh():
	scene.refresh(estate)
	game.life_changed()
	queue_redraw()

func cancel():
	if choice or moving or demolish:
		choice=""
		moving=false
		demolish=false
		timer=0.
		queue_redraw()
	else:
		closing=true
		game.life_close_garden()

func press(cmd:String):
	if closing:return
	var p=Farm.at(estate,selected)
	var profile=game.profile
	if cmd!="remove" and cmd!="cancel":demolish=false
	if Farm.BOOK.has(cmd):
		moving=false
		choice="" if cmd==choice else cmd
		timer=0.
		if choice and profile.coins<Farm.BOOK[choice].price:
			tell("建%s还需 %d 文"%[choice,Farm.BOOK[choice].price-int(profile.coins)])
			choice=""
		queue_redraw()
		return
	match cmd:
		"exit":
			closing=true
			game.life_close_garden()
		"book":
			closing=true
			game.life_close_garden(true)
		"cancel":
			cancel()
		"rest":
			choice=""
			moving=false
			game.life_advance(1)
			if not is_inside_tree() or closing:return
			estate=Farm.ensure(game.profile.life)
			scene.light(game.world_time)
			scene.refresh(estate)
			tell(report_text())
		"move":
			if p==null:return
			timer=0.
			moving=true
			choice=""
		"feed":
			if not Farm.husbandry(p):return
			var error=Farm.feed(profile,p)
			if error:tell(error)
			else:
				tell("已喂好，明早能收 %d 份%s。"%[int(p.fed),Farm.BOOK[p.kind].item])
				refresh()
		"upgrade":
			if not Farm.husbandry(p):return
			var error=Farm.upgrade(profile,p)
			if error:tell(error)
			else:
				tell("已扩至 %d 阶，别忘了补足新增的饲粮。"%p.level)
				refresh()
		"remove":
			if p==null:return
			if not demolish:
				demolish=true
				timer=0.
			else:
				estate.plots.erase(p)
				demolish=false
				tell(p.kind+"已拆除")
				refresh()
	queue_redraw()

func report_text():
	var parts=PackedStringArray()
	for k in estate.report:parts.append("%s ×%d"%[k,estate.report[k]])
	if parts.is_empty():return "今晨没有出产。喂饱后，次日自动收进仓库。"
	return "今晨入仓　"+"　".join(parts)

func target(pos):
	if pos.x<16 or pos.x>906 or pos.y<89 or pos.y>628:return -1
	if not choice and not moving:
		for b in estate.plots:
			if not Farm.husbandry(b):continue
			if Rect2(scene.label_pos(int(b.site))-Vector2(46,14),Vector2(92,28)).has_point(pos):
				return int(b.site)
	return scene.site_at(pos)

func _input(e):
	if closing or not visible:return
	if e is InputEventMouse:
		mouse=e.position
		watch=target(mouse)
		queue_redraw()
	if e is InputEventMouseButton and e.pressed:
		if e.button_index==MOUSE_BUTTON_RIGHT:
			get_viewport().set_input_as_handled()
			cancel()
		if e.button_index==MOUSE_BUTTON_LEFT:
			get_viewport().set_input_as_handled()
			for row in buttons:
				if row[0].has_point(mouse):
					press(row[1])
					return
			click_site(watch)
	elif e is InputEventKey and e.pressed and not e.echo:
		if e.keycode in [KEY_ESCAPE,KEY_R]:
			get_viewport().set_input_as_handled()
			if e.keycode==KEY_R:press("rest")
			else:cancel()

func rect(r:Rect2,tone:Color,border:Color=BORDER):
	draw_rect(r,tone)
	draw_rect(r,border,false,1.2,true)

func text(s,x,y,px=19,tone=CREAM,width=-1.):
	draw_string(font,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_CENTER if width>0 else HORIZONTAL_ALIGNMENT_LEFT,width,px,tone)

func button(cmd,s,x,y,w,h,active=false,enabled=true):
	var r=Rect2(x,y,w,h)
	var hot=enabled and r.has_point(mouse)
	var background=JADE if active else Color("343b31")
	if cmd=="remove" and demolish:background=VERMILION
	rect(r,(background.lightened(.13) if hot else background) if enabled else Color("28302b"),GOLD if hot or active else Color("786044"))
	text(s,x,y+h*.5+6,18,(GOLD if hot else CREAM) if enabled else Color("999781"),w)
	if enabled:buttons.append([r,cmd])

func _draw():
	if not is_instance_valid(game) or not scene.ready_to_draw:return
	buttons.clear()
	var placing=moving or choice!=""
	for i in Farm.SITES:
		var current=i==selected and not choice
		if not current and i!=watch and not placing:continue
		var ring=scene.border(i)
		var color=GOLD if current else Color("ffeda9")
		if placing:
			color=MINT if moving or Farm.at(estate,i)==null else Color("df7055")
		if i==watch:color=color.lightened(.18)
		if i==watch or current:
			draw_colored_polygon(ring,Color(color,.12))
			draw_polyline(ring,Color(INK,.55),4.,true)
		draw_polyline(ring,Color(color,.94 if current or i==watch else .6),2.2 if i==watch or current else 1.,true)
		if placing and Farm.at(estate,i)==null:
			var c=(ring[0]+ring[2])*.5
			draw_circle(c,12.,Color(INK,.49),true,-1.,true)
			draw_circle(c,12.,Color(color,.7),false,1.,true)
			for axis in [Vector2.RIGHT,Vector2.DOWN]:
				draw_line(c-axis*5.,c+axis*5.,color,1.7,true)
	if not placing:
		for s in estate.plots:
			if not Farm.husbandry(s):continue
			var pos=scene.label_pos(int(s.site))
			var fed=Farm.income(s)==int(s.level)
			var tone=MINT if fed else GOLD
			if int(s.site)==selected or int(s.site)==watch:
				rect(Rect2(pos-Vector2(46,13),Vector2(92,26)),PANEL,tone)
				text(s.kind+" "+("已喂" if fed else "缺粮"),pos.x-46,pos.y+5,16,tone,92)
			else:
				var spot=pos+Vector2(42,9)
				draw_circle(spot,12,PANEL,true,-1.,true)
				draw_circle(spot,12,tone,false,1.,true)
				text("饱" if fed else "饲",spot.x-12,spot.y+5,14,tone,24)
	draw_header()
	draw_detail(placing)
	var prompt="点建筑照料或移动。点右侧图样，再选空地营造。"
	if choice:prompt="营造%s　点绿色空地落成，右键取消。"%choice
	elif moving:prompt="搬家　点另一处位置搬迁，已有建筑时可交换。"
	elif demolish:prompt="拆除后不退铜钱，已投喂的饲粮也会失去。再次点击确认。"
	elif not estate.report.is_empty():prompt=report_text()
	if timer>0:prompt=message
	rect(Rect2(22,637,880,61),PANEL)
	text(prompt,43,675,18,GOLD if timer>0 or placing else CREAM)
	button("rest","歇到明早  R",725,648,160,39,true)

func draw_header():
	var t=game.world_time
	var money=int(game.profile.coins)
	var stock=game.profile.life.stock
	rect(Rect2(22,21,880,60),PANEL)
	rect(Rect2(38,32,40,38),VERMILION,GOLD)
	text("家",38,59,25,CREAM,40)
	text("溪 畔 小 院",94,61,27,GOLD)
	text("%s  %d月%d日"%[["春","夏","秋","冬"][int(t.season)],int(t.day/30)%12+1,int(t.day)%30+1],280,58,19)
	var grains=int(stock.get("玉米",0))+int(stock.get("小麦",0))
	text("谷物 %d　桑叶 %d"%[grains,int(stock.get("桑叶",0))],470,58,19,CREAM)
	text("%d 文"%money,730,60,24,GOLD,151)

func draw_detail(placing):
	rect(Rect2(922,21,336,677),PANEL)
	text("营 造",944,62,26,GOLD)
	text("选图样，再点空地",1063,60,17,DUST)
	var n=0
	for kind in Farm.BOOK:
		button(kind,kind+"  %d文"%Farm.BOOK[kind].price,942+(n%2)*152,86+int(n/2)*52,144,43,kind==choice)
		n+=1
	draw_line(Vector2(945,303),Vector2(1234,303),BORDER,1.)
	var item=Farm.at(estate,selected)
	var kind=choice if choice else item.kind if item!=null else ""
	if kind=="":
		text("空地",945,348,24,GOLD)
		text("这里还空着，可建一座新舍。",945,393,19)
		text("鸡鸭牛吃谷物，家蚕吃桑叶。",945,445,19,DUST)
		text("过夜后，出产自动收进仓库。",945,476,19,DUST)
	elif placing:
		text(("搬迁　" if moving else "营造　")+kind,945,348,24,GOLD)
		var info=Farm.BOOK[kind]
		text(info.caption,945,392)
		if info.has("item"):
			text("每日需 %d 份%s，产 1 份%s。"%[info.feed,"桑叶" if kind=="蚕房" else "谷物",info.item],945,429,18)
			text("喂足桑叶，歇一晚便可收茧。" if kind=="蚕房" else "优先吃玉米，其次吃小麦。",945,463,18,DUST)
		text("搬迁可与其他建筑互换。" if moving else "选定位置后扣除铜钱。",945,511,18,GOLD)
		button("cancel","取消",942,556,296,42)
	else:
		var info=Farm.BOOK[kind]
		text(kind,945,348,25,GOLD)
		if Farm.husbandry(item):
			var level=int(item.level)
			var feed=Farm.feed_plan(item,game.profile.life.stock)
			var fed=level==int(item.fed)
			text(["","一阶","二阶","三阶"][level]+"  ·  "+info.caption,1056,346,18,DUST)
			text("今夜可得  %s ×%d"%[info.item,int(item.fed)],945,391,20,MINT if fed else GOLD)
			var goal=(level-int(item.fed))*info.feed
			var food="桑叶" if kind=="蚕房" else "谷物"
			text("已喂饱，明早自动入仓。" if fed else "需%s %d 份，缺一份补 %d 文。"%[food,goal,Farm.FEED_PRICE],945,426,18,DUST)
			var cap="今日已喂好" if fed else "喂食，补买 %d 文"%feed.cost if feed.cost else "用仓中%s喂食"%food
			button("feed",cap,942,446,296,43,true,not fed)
			button("upgrade","已扩至三阶" if level==3 else "扩建　%d 文"%Farm.upgrade_cost(item),942,501,296,42,false,level<3)
		else:
			text(info.caption,945,392,19,CREAM)
			text("可随心调整位置，无需花费。",945,432,18,DUST)
		button("move","移动",942,556,144,42)
		button("remove","确认拆除" if demolish else "拆除",1094,556,144,42)
	draw_line(Vector2(945,616),Vector2(1234,616),BORDER,1.)
	button("book","生活簿",942,637,144,42)
	button("exit","返回地图",1094,637,144,42)

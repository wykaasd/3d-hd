extends Control

const Farm=preload("res://living/garden/farm.gd")
const Ledger=preload("res://living/economy.gd")
const GOLD=Color("efc585")
const PALE=Color("ffefce")
const MUTE=Color("c3c4a6")
const JADE=Color("acddbb")
const INK=Color("101f20")
const RULE=Color("7d714e")
const TABS=["田园","仓库 · 卖菜","集市","手艺","唐门","镇民志","岁时"]
var game
var eco
var font:Font
var page=0
var cursor=0
var offset=0
var chosen=""
var message=""
var areas={}
var selected=[]
var friends=[]
var pointer=Vector2(-100,-100)
var from_farm=false
var farm_colors={}
var confirm_jump=false

func _ready():
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	for row in Farm.VARIETIES:farm_colors[row[0]]=Color(row[7])
	font=game.ui.font

func open(which):
	from_farm=game.community.in_annex()
	eco=game.economy
	show()
	turn(which)
	pointer=get_local_mouse_position()

func turn(which):
	page=which
	offset=0
	chosen=""
	message=""
	confirm_jump=false
	if page==5:
		friends=game.people.roster(game)
		friends.sort_custom(func(a,b):
			if a.today!=b.today:return a.today
			if a.bond!=b.bond:return a.bond>b.bond
			if a.active!=b.active:return a.active
			return a.point.distance_squared_to(game.hero.here())<b.point.distance_squared_to(game.hero.here()))
	_list()
	queue_redraw()

func _list():
	selected.clear()
	if page==1:
		var last=eco.state.get("last_crop","")
		if eco.count(last)>0:selected.append(last)
		for crops in [true,false]:
			for key in eco.state.stock:
				if key!=last and eco.count(key)>0 and eco.crops.has(key)==crops:selected.append(key)
	elif page==2:selected=Ledger.MATERIALS.duplicate()
	elif page==3:
		for row in Ledger.RECIPES:selected.append(row[0])
	elif page==5:
		for friend in friends:selected.append(friend.name)
	cursor=maxi(0,selected.find(chosen))
	if selected.size()>0:chosen=selected[cursor]
	else:chosen=""
	offset=floori(cursor/8.)*8

func text(s,x,y,px=18,color=PALE,w=-1,align=HORIZONTAL_ALIGNMENT_LEFT):
	var label=str(s)
	while w>0 and px>13 and font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>w:
		px-=1
	draw_string(font,Vector2(x,y),label,align,w,px,color)

func center(s,x,y,w,px=19,color=PALE):
	text(s,x,y,px,color,w,HORIZONTAL_ALIGNMENT_CENTER)

func box(x,y,w,h,fill,border=Color.TRANSPARENT):
	var r=Rect2(x,y,w,h)
	draw_rect(r,fill)
	if border.a>0:draw_rect(r,border,false,1.,true)

func cut(x,y,w,h,c,line,notch=7.):
	var a=notch
	var p=PackedVector2Array([Vector2(x+a,y),Vector2(x+w-a,y),Vector2(x+w,y+a),Vector2(x+w,y+h-a),Vector2(x+w-a,y+h),Vector2(x+a,y+h),Vector2(x,y+h-a),Vector2(x,y+a),Vector2(x+a,y)])
	draw_colored_polygon(p,c)
	draw_polyline(p,line,1.2,true)

func btn(id,caption,x,y,w,h=42,on=false,enabled=true,px=19):
	var rect=Rect2(x,y,w,h)
	if enabled:areas[id]=rect
	var over=enabled and rect.has_point(pointer)
	var bg=Color("416656") if on else Color("233b36")
	if over:bg=Color("527e67") if on else Color("38534b")
	if not enabled:bg=Color("202e2d")
	cut(x,y,w,h,bg,GOLD if on or over else RULE if enabled else Color("3b4640"),5)
	center(caption,x+5,y+h/2.+px*.34,w-10,px,PALE if enabled else Color("879083"))

func stamp(mark,x,y):
	cut(x,y,36,40,Color("a64628"),Color("daa070"),4)
	box(x+3,y+3,30,34,Color.TRANSPARENT,Color("c57c55"))
	center(mark,x,y+28,36,24,PALE)

func icon(key,p:Vector2,scale_value=1.):
	var tint=farm_colors.get(key,GOLD)
	draw_set_transform(p,0,Vector2.ONE*scale_value)
	draw_circle(Vector2.ZERO,20.,Color("132323"))
	draw_arc(Vector2.ZERO,19.,0.,TAU,40,Color("776647"),1.,true)
	if key in ["小麦","水稻","玉米","高粱","小米","荞麦"]:
		for side in [-1.,1.]:
			draw_line(Vector2(0,13),Vector2(side*7,-12),tint,1.5,true)
			for j in 4:
				var spot=Vector2((3.+j)*side,3.-4.*j)
				draw_line(spot,spot+Vector2(-3,-3),tint,2.8,true)
				draw_line(spot,spot+Vector2(3,-3),tint,2.8,true)
	elif key in ["鸡蛋","鸭蛋","蚕茧","石料"]:
		draw_set_transform(p,.22,Vector2(.83,1.12)*scale_value)
		draw_circle(Vector2.ZERO,10.,Color("f7e9cb") if key!="石料" else Color("a4bab2"),true,-1.,true)
		draw_circle(Vector2(-3,-4),3.2,Color("ffffff88"))
	elif key=="木材":
		for k in [-5.,5.]:
			draw_line(Vector2(-8,k+4),Vector2(8,k-4),Color("a5683d"),8.,true)
			draw_circle(Vector2(-8,k+4),4.,GOLD,true,-1.,true)
	elif key in ["茶叶","小青菜","桑叶","药草","生菜","菠菜","油菜","染料"]:
		for dx in [-1.,1.,0.]:
			var pts=PackedVector2Array([Vector2(0,12),Vector2(dx*11-4,-2),Vector2(dx*12,-12+abs(dx)*6),Vector2(dx*11+4,-2)])
			draw_colored_polygon(pts,tint.darkened(.23) if dx else tint)
			draw_line(Vector2(0,12),Vector2(dx*11,-6+abs(dx)*4),Color("f6fac499"),1.,true)
	elif farm_colors.has(key):
		draw_circle(Vector2(0,3),10.,tint,true,-1.,true)
		draw_circle(Vector2(-4,0),3.,Color("ffffff66"))
		draw_line(Vector2(0,-6),Vector2(4,-13),Color("9dba6b"),3.,true)
		draw_line(Vector2(0,-6),Vector2(-7,-11),Color("749a66"),4.,true)
	else:
		center(str(key).left(1),-19,7,38,21,GOLD)
	draw_set_transform(Vector2.ZERO)

func _draw():
	if not game or not eco:return
	areas.clear()
	box(0,0,1280,720,Color("030c10a8"))
	cut(78,45,1124,630,Color("101f1ffa"),Color("ad8e58"),17)
	cut(85,52,1110,616,Color("142723f2"),Color("655739"),13)
	stamp("清",113,76)
	text("烟火清河" if not from_farm else "收 成 入 仓",165,107,32,PALE)
	var time=game.world_time
	text(time.date_text()+"　"+time.time_text()+"　"+time.WEATHER[time.weather],389,103,18,MUTE,416)
	draw_arc(Vector2(942,96),11,0,TAU,28,GOLD,3.,true)
	box(939,93,6,6,GOLD)
	text("%d 文"%game.profile.coins,966,104,24,GOLD,110)
	btn("close","返回",1086,76,78,38,false,true,18)
	if not from_farm:
		for i in TABS.size():
			btn("tab"+str(i),TABS[i],112+i*151,138,144,41,page==i,true,19)
	else:
		text("直接卖出就能拿到铜钱。留在仓里的作物不会坏，做东西时随时能用。",117,166,20,JADE)
	match page:
		0:home()
		1,2,3,5:
			rows()
			details()
		4:sect()
		6:dates()
	box(112,601,1052,1,RULE)
	if message:
		text(message,118,639,19,JADE,863)
	else:
		var foot=["G 种田　 Y 小院　 J 卖菜　 T 调整镇上时间流速", "可直接卖，也可一直放着。只卖选中的这一种。","买回的物品直接入仓。种子在山田按 B 购买。","点选配方，材料齐了就能做。","供货不会消耗任务道具。","相遇时按 E 寒暄，熟悉后会听到不同的家常话。","只有实际时间会触发结算。预览季节不会改变存档。"][page]
		text(foot,118,639,18,MUTE,845)
	text("Esc  返回",1034,639,17,GOLD,124,HORIZONTAL_ALIGNMENT_RIGHT)

func home():
	var life=eco.state
	var art=preload("res://dawn/creek.png")
	draw_texture_rect(art,Rect2(114,205,537,302),false)
	for i in 90:draw_line(Vector2(114,419+i),Vector2(651,419+i),Color(.03,.08,.10,.84*i/90.),2.)
	text("青溪人家",137,474,29,Color("fff4d7"))
	var total=0
	for item in life.stock:total+=eco.count(item)
	text("仓中 %d 种 · 共 %d 份"%[life.stock.size(),total],137,498,17,PALE)
	btn("garden","G　下田种菜",114,523,260,55,true,true,22)
	btn("yard","Y　回家养鸡",387,523,264,55,false,true,22)
	var d=eco.next_event()
	text("今日小笺",690,229,24,GOLD)
	text(life.event if life.event else "%d 天后 · %s"%[d[1],d[0]],885,228,19,JADE,270,HORIZONTAL_ALIGNMENT_RIGHT)
	box(689,245,470,1,RULE)
	text("点金星，收菜。",690,280,24,PALE)
	text("按 C 切换收获即卖，铜钱当场到账。",690,315,20,MUTE)
	text("默认收入仓库，按 V 卖出或留作材料。",690,346,20,MUTE)
	btn("tab1","打开仓库 · 卖菜",690,370,468,48,true)
	text("醉月楼今日收面粉　%d 文 / 袋"%eco.flour_bid(),690,456,20,PALE)
	text("唐门委托　"+eco.request()[0]+"求购"+Ledger.format_items(eco.request()[2]),690,487,18,MUTE,467)
	btn("wait","小憩两小时",690,523,222,55)
	btn("next","睡到明早",926,523,232,55)

func rows():
	var show_people=page==5
	box(112,200,578,388,Color("11201e"),Color("474f3d"))
	for j in range(offset,mini(offset+8,selected.size())):
		var item=selected[j]
		var y=204+(j-offset)*42.
		var id="row"+str(j)
		var r=Rect2(117,y,568,41)
		areas[id]=r
		if cursor==j or r.has_point(pointer):
			draw_rect(r,Color("354e41") if cursor==j else Color("23382f"))
			if cursor==j:box(117,y,3,41,GOLD)
		if show_people:
			var row=friends[j]
			draw_circle(Vector2(142,y+21),4.,JADE if row.active else RULE)
			text(row.name,164,y+27,19,PALE,133)
			text(row.location,298,y+27,17,MUTE,133)
			text(row.status,430,y+27,17,JADE if row.active else MUTE,235,HORIZONTAL_ALIGNMENT_RIGHT)
		else:
			icon(item,Vector2(146,y+20),.84)
			text(item,179,y+28,20,PALE,180)
			if page==3:
				text(Ledger.RECIPES[j][1],336,y+28,17,MUTE,158)
				var ok=eco.has_all(Ledger.RECIPES[j][2]) and eco.state.rank_points>=Ledger.RECIPES[j][5]
				text("可制作" if ok else "待备料",552,y+28,18,JADE if ok else MUTE,105,HORIZONTAL_ALIGNMENT_RIGHT)
			else:
				var n=eco.count(item) if page==1 else eco.stock_at_market(item)
				text(("持有  " if page==1 else "在售  ")+str(n),347,y+28,17,MUTE,130)
				text("%d 文 / 份"%(eco.price(item) if page==1 else eco.cost(item)),484,y+28,18,GOLD,169,HORIZONTAL_ALIGNMENT_RIGHT)
	if selected.is_empty():center("还没有收成，先去田里看看吧。",112,374,578,20,MUTE)
	btn("prev","上一页",124,546,117,35,false,offset>0,17)
	center("%d / %d"%[1+floori(offset/8.),maxi(1,ceili(selected.size()/8.))],260,570,272,17,MUTE)
	btn("more","下一页",559,546,117,35,false,offset+8<selected.size(),17)

func details():
	if not chosen:
		text("选一件物品" if selected else "仓库空了",737,258,26,GOLD)
		return
	var s=eco.state
	if page==5:
		var p=friends[cursor]
		var face=game.ui.pic(p.kind)
		var tile=Vector2(face.get_size())/Vector2(8,16)
		draw_texture_rect_region(face,Rect2(718,205,109,109),Rect2(Vector2.ZERO,tile))
		text(p.name,832,245,27,PALE,310)
		text(p.job+"　·　"+p.relation,832,281,20,GOLD,310)
		box(727,324,430,1,RULE)
		text(p.location+"　·　"+p.status,729,370,22,PALE,412)
		text(p.detail,729,413,18,MUTE,420)
		text("交情　%d / 100"%p.bond,729,464,20,JADE)
		box(730,484,423,6,Color("302f26"))
		box(730,484,423*p.bond/100.,6,JADE)
		text("今天已经聊过" if p.today else "走近后按 E 聊一聊",729,548,19,GOLD)
		return
	icon(chosen,Vector2(761,248),1.68)
	text(chosen,818,250,29,PALE,312)
	var n=eco.count(chosen)
	text("仓内  %d 份"%n,819,279,17,MUTE)
	box(725,305,431,1,RULE)
	if page==1:
		var amount=eco.price(chosen)
		text("每份可得 %d 文"%amount,729,343,21,GOLD)
		btn("sell1","卖 1 份　＋%d 文"%amount,727,363,424,51,true)
		btn("sellall","卖这 %d 份　＋%d 文"%[n,n*amount],727,425,424,48,false,n>1)
		var k=eco.recipe_for(chosen)
		var detail=""
		var action=""
		var ok=false
		if chosen=="面粉":
			detail="可直接供给醉月楼，每袋 %d 文。"%eco.flour_bid()
			action="送一袋给醉月楼"
			ok=true
		elif k>=0:
			var r=Ledger.RECIPES[k]
			detail=Ledger.format_items(r[2])+"　可制　%s ×%d"%[r[0],r[3]]
			action="制作"+r[0]
			ok=eco.has_all(r[2]) and s.rank_points>=r[5]
		elif chosen in ["桑叶","玉米"]:
			detail="留给小院的蚕吃。" if chosen=="桑叶" else "留在仓中可喂鸡、鸭和牛。"
		elif eco.crops.has(chosen):
			detail="两份可制 "+eco.product_for(chosen)
			action="制作"+eco.product_for(chosen)
			ok=n>=2
		elif chosen in ["木材","石料"]:detail="留在仓中，修葺小院时取用。"
		else:detail="可以一直放在仓中。"
		text(detail,728,517,18,MUTE,426)
		if action:btn("use",action,727,538,424,43,false,ok)
	elif page==2:
		text("买 1 份　%d 文"%eco.cost(chosen),730,357,25,GOLD)
		text("今日剩余 %d 份，明日补货。"%eco.stock_at_market(chosen),730,404,19,MUTE)
		text("买来的作物可加工，播种需要种子。",730,438,18,MUTE)
		btn("buy","买入一份",726,501,428,54,true,eco.stock_at_market(chosen)>0)
	elif page==3:
		var r=Ledger.RECIPES[cursor]
		text("材料　"+Ledger.format_items(r[2]),727,342,19,PALE,427)
		var bonus=near_mill() and r[1]=="水车磨坊"
		text("得到　%s ×%d"%[r[0],r[3]+int(bonus)],727,377,19,JADE)
		text("唐门声望达到 4 解锁" if s.rank_points<r[5] else ("磨坊亲制，多得一份" if bonus else "只取列出的材料，成品直接入仓。"),727,414,17,MUTE,425)
		btn("work","制作"+r[0],727,434,426,46,true,eco.has_all(r[2]) and s.rank_points>=r[5])
		text("醉月楼余粮 %d 袋　累计卖出 %d 碗面"%[s.pantry,s.served],727,516,17,MUTE,421)
		btn("supply","供应一袋面粉　＋%d 文"%eco.flour_bid(),727,536,426,44,false,eco.count("面粉")>0)

func near_mill():
	return not from_farm and game.hero.here().distance_to(Vector2(-.17,-1.62))<1.9

func sect():
	var s=eco.state
	var r=eco.request()
	var sent=s.sent_day==s.day
	draw_texture_rect(preload("res://art/luoxia.png"),Rect2(113,203,374,377),false,Color(.8,.77,.68))
	box(113,503,374,77,Color("0c1c1def"))
	center("落霞岭　·　唐门",113,534,374,21,GOLD)
	center("声望 %d　　已送 %d 次"%[s.rank_points,s.sent],113,563,374,18,PALE)
	text(("明日来信" if sent else "今日来信")+"　／　"+r[0],529,235,26,GOLD)
	text(r[1],529,282,22,PALE,615)
	text("所需　"+Ledger.format_items(r[2]),529,333,21,JADE)
	text("报酬　%d 文　唐门声望 +4"%(r[3]+int(s.rank_points>=20)*8),529,370,20,GOLD)
	btn("deliver","今日已送达" if sent else ("山道积雪，先去清雪" if eco.sealed() else "托人送上山"),529,397,619,51,true,not sent and eco.has_all(r[2]) and not eco.sealed())
	text("声望  4　　可制金创散",529,493,18,JADE if s.rank_points>=4 else MUTE)
	text("声望 12　　山田种铺常备灵芝、雪莲、紫参",529,527,18,JADE if s.rank_points>=12 else MUTE)
	text("声望 20　　每次委托多得 8 文",529,561,18,JADE if s.rank_points>=20 else MUTE)

func dates():
	var s=eco.state
	var evt=s.event
	var next=eco.next_event()
	text(evt if evt else "寻常一日",116,239,29,GOLD)
	text(Ledger.NOTES.get(evt,"街巷如常。到田边看看，或去镇上逛逛。").split("。")[0]+"。",116,278,18,PALE,486)
	if evt:
		var duty=Ledger.FESTIVALS.get(evt)
		if duty:
			text("需 "+Ledger.format_items(duty[0])+"　＋%d 文"%duty[2],116,315,17,MUTE,476)
		else:text("出人力帮忙，不用交材料。",116,315,17,MUTE)
		btn("aid","已经帮过忙" if s.help_day==s.day else (duty[1] if duty else "协助清雪"),114,338,480,44,true,s.help_day!=s.day)
	else:
		text("赶集时商队带来稀有种子。秋天可以赏枫。",116,329,17,MUTE)
	text("下回　%d 天后 · %s"%[next[1],next[0]],116,430,20,GOLD)
	btn("wait","小憩两小时",114,464,232,43)
	btn("next","睡到明早",361,464,233,43)
	btn("jump","再按一次确认，田地也会过夜" if confirm_jump else "等到"+next[0],114,520,480,47,confirm_jump)
	box(639,210,1,368,RULE)
	text("街坊近况",678,236,23,GOLD)
	for i in mini(s.log.size(),8):
		text(s.log[i],678,278+i*40,17,PALE if i==0 else MUTE,475)

func receive(e):
	if not visible:return
	if e is InputEventMouse:
		pointer=e.position
		queue_redraw()
	if e is InputEventMouseButton and e.pressed:
		if e.button_index==MOUSE_BUTTON_RIGHT:action("close")
		elif e.button_index==MOUSE_BUTTON_WHEEL_UP:action("prev")
		elif e.button_index==MOUSE_BUTTON_WHEEL_DOWN:action("more")
		elif e.button_index==MOUSE_BUTTON_LEFT:
			for key in areas:
				if areas[key].has_point(pointer):
					action(key)
					break
	if e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_ESCAPE,KEY_L,KEY_J:action("close")
			KEY_V:
				if from_farm:action("close")
			KEY_G:
				if not from_farm:action("garden")
			KEY_Y:
				if not from_farm:action("yard")
			KEY_LEFT,KEY_RIGHT:
				if not from_farm:turn(posmod(page+(1 if e.keycode==KEY_RIGHT else -1),TABS.size()))
			KEY_UP,KEY_DOWN:
				if not selected.is_empty():
					action("row"+str(posmod(cursor+(1 if e.keycode==KEY_DOWN else -1),selected.size())))
			KEY_ENTER,KEY_KP_ENTER:
				if page==1 and chosen:action("sell1")

func action(id):
	var original=chosen
	if id=="close":
		game.community.close_book()
		return
	if id in ["garden","yard"]:
		game.community.visit(id)
		return
	if id.begins_with("tab"):
		turn(int(id.trim_prefix("tab")))
		return
	if id in ["more","prev"]:
		var to=offset+(8 if id=="more" else -8)
		if to<0 or to>=selected.size():return
		id="row"+str(to)
	if id.begins_with("row"):
		cursor=int(id.trim_prefix("row"))
		if cursor>=selected.size():return
		offset=floori(cursor/8.)*8
		chosen=selected[cursor]
		message=""
		queue_redraw()
		return
	match id:
		"sell1","sellall":
			if not chosen:return
			message=eco.sell(chosen,1 if id=="sell1" else eco.count(chosen))
		"buy":message=eco.trade(chosen,true)
		"use":message=eco.supply() if chosen=="面粉" else eco.use_crop(chosen)
		"work":message=eco.work(cursor,near_mill())
		"deliver":message=eco.deliver()
		"aid":message=eco.aid()
		"supply":message=eco.supply()
		"wait":
			game.world_time.restore(game.world_time.minutes+120.)
			eco.sync()
			game.life_refresh()
			message="时光流转　"+game.world_time.time_text()
		"next","jump":
			if id=="jump" and not confirm_jump:
				confirm_jump=true
				queue_redraw()
				return
			game.life_advance(eco.next_event()[1] if id=="jump" else 1)
			message=game.world_time.date_text()+"　"+(eco.state.event if eco.state.event else "新的一天，早啊。")
		_:return
	if not game.save_game():message="保存失败，请检查磁盘空间。"
	confirm_jump=false
	game.sound("tap")
	_list()
	# A second click on the same button must not sell a different stack.
	if page==1 and original and eco.count(original)==0 and selected:
		chosen=""
		cursor=-1
	areas.clear()
	queue_redraw()

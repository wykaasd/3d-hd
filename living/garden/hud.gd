extends Control

# The garden uses the same 1280 x 720 canvas in windowed and fullscreen modes.
# Draw the game labels and interaction rectangles together so that changes to
# the scale and spacing never separate a button from its hit target.
const GOLD = Color("e4bc79")
const CREAM = Color("fff0cc")
const MUTE = Color("b99b72")
const DIM = Color("987749")
const RED = Color("922d18")
const GREEN = Color("294c43")
const PANEL = Color("231910f5")
const INK = Color("180f0cc9")
const BORDER = Color("a37a42")
const SHADOW = Color("150b06cd")
const RIM = Color("d8bc836c")
const SEA = Color("a0d3d5")
const TRIM = Color("715438")

var g
var f
var base=SystemFont.new()
var font=FontVariation.new()
var buttons={}
var wash=GradientTexture2D.new()

func start(host):
	g=host
	f=g.state
	base.font_names=PackedStringArray(["KaiTi","STKaiti","Kaiti SC","Microsoft YaHei","PingFang SC","Noto Serif CJK SC"])
	font.base_font=base
	font.variation_embolden=.315
	wash.gradient=Gradient.new()
	wash.gradient.colors=PackedColorArray([Color("120b07b3"),Color("120b0788"),Color("120b0700")])
	wash.gradient.offsets=PackedFloat32Array([0.,.37,1.])
	wash.fill=GradientTexture2D.FILL_RADIAL
	wash.fill_from=Vector2.ZERO
	wash.fill_to=Vector2.RIGHT
	wash.width=128
	wash.height=64
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _process(_dt):
	queue_redraw()

func button_at(p):
	for key in buttons:
		if buttons[key].has_point(p):return key
	return ""

func reg(key,r):
	buttons[key]=r
	return r.has_point(g.mouse)

func label(s,x,y,sz=20,c=CREAM,align=0):
	var w=font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
	var pos=Vector2(roundf(x-w*(.5 if align==0 else (1. if align==1 else 0.))),roundf(y+(font.get_ascent(sz)-font.get_descent(sz))*.5))
	draw_string_outline(font,pos+Vector2.DOWN,s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,4,Color(SHADOW,c.a*.81))
	draw_string(font,pos,s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,c)

func box(r,paint=PANEL,edge=GOLD):
	draw_rect(r,paint)
	draw_rect(r,edge,false,1.2,true)

func rule(x,x2,y,c=RIM):
	draw_line(Vector2(x,y),Vector2(x2,y),c,1.,true)

func diamond(p,rx,ry,c):
	draw_colored_polygon(PackedVector2Array([p+Vector2.UP*ry,p+Vector2.RIGHT*rx,p+Vector2.DOWN*ry,p+Vector2.LEFT*rx]),c)

func corner(r,c,side=10):
	for i in [-1,1]:
		for j in [-1,1]:
			var p=r.get_center()+Vector2(i,j)*r.size*.5
			draw_line(p,p-Vector2(i*side,0),c,1.85,true)
			draw_line(p,p-Vector2(0,j*side),c,1.85,true)

func seal(x,y,word):
	box(Rect2(x,y,30,57),RED,GOLD)
	label(word[0],x+15,y+16,20)
	label(word[1],x+15,y+41,20)

func coin(p):
	draw_circle(p,12.,Color("241307"),true,-1,true)
	draw_circle(p,10.,Color("9a5827"),true,-1,true)
	draw_arc(p,10.,0,TAU,32,GOLD,1.6,true)
	draw_arc(p,7.7,PI,TAU,18,Color("e7bc73"),1.,true)
	box(Rect2(p-Vector2.ONE*3.4,Vector2.ONE*6.8),Color("351f11"),GOLD)

func droplet(p,scale_by=1.):
	var pts=PackedVector2Array()
	for i in 24:
		var a=TAU*i/24.
		var k=sin(a)
		pts.append(p+Vector2(6.8*cos(a)*(1.+k*.48),9.6*k)*scale_by)
	draw_colored_polygon(pts,Color("609ba5"))
	pts.push_back(pts[0])
	draw_polyline(pts,Color("caedef"),1.2,true)
	draw_line(p+Vector2(-4,3)*scale_by,p+Vector2(-2,6)*scale_by,CREAM,1.7,true)

func sparkle(p,r,c):
	var poly=PackedVector2Array()
	for j in 8:
		poly.append(p+Vector2.from_angle(TAU*j/8.)*Vector2(.82,1.)*r*(1. if j%2==0 else .37))
	draw_colored_polygon(poly,c)

func markers():
	for i in f.COUNT:
		var verb=f.task(i)
		if verb not in ["harvest","water","weed"]:continue
		if g.busy>0 and i==g.swinging:continue
		var p=g.badge(i)
		if verb=="weed":
			draw_circle(p,12.,RED,true,-1,true)
			label("虫",p.x,p.y,16)
		elif f.ready(i):
			draw_circle(p,15.,Color(1.,.69,.16,.165),true,-1,true)
			sparkle(p,14.,Color("613910ed"))
			sparkle(p,11.,Color("ffd16c"))
			sparkle(p,6.6,Color("fff3bf"))
		else:
			draw_circle(p,11.,Color("122126aa"),true,-1,true)
			droplet(p,.8)
	for item in g.pops:
		var progress=(g.clock-item[2])/1.24
		var p=g.projected(item[0])+Vector2(0,-54.-progress*56.)
		var a=1.-smoothstep(.65,1.,progress)
		label(item[1],p.x,p.y,23,Color(CREAM,a))

func action_label():
	var i=g.aim()
	if i==-2:return "井边打水　装满水壶"
	if i==-3:return "回田舍　歇到明早"
	if i>=0:
		var b=f.beds[i]
		var where=["旱地","山地","水田"][f.soil(i)]+"　地力 %d/5　"%b.fertility
		if g.feeding:return where+"施肥　地力提升 2 点"
		var crop=f.VARIETIES[b.crop if b.crop>=0 else f.current]
		match f.task(i):
			"sow":
				var issue=f.sow_issue(i)
				if issue!="":return where+issue
				var hint="　轮作 +1" if b.previous>=0 and b.previous!=f.current else ("　连作 -1" if b.previous>=0 else "")
				return where+"播浇%s　%d 天可收"%[crop[0],crop[1]]+hint
			"weed":return where+"点击捉虫　"+crop[0]
			"water":return where+"浇水　%s　还需 %d 天"%[crop[0],crop[1]-b.age]
			"wait":return where+"%s　已浇水　还需 %d 天"%[crop[0],crop[1]-b.age]
			"harvest":return where+"采收　%s ×%d 入仓"%[crop[0],f.harvest_count(i)]
	if g.feeding:return "选一格地施肥　再按 G 取消"
	if f.water==0 and f.count_tasks("water"):return "点左下角一键浇全田"
	if f.count_tasks("weed")>0:return "点击红标可捉虫，保住地力增产"
	if f.count_tasks("harvest")>0:return "点金星直接卖　·　按 C 改为收获入仓" if g.direct_sale else "点金星收菜　·　按 V 卖菜或留作材料"
	if f.count_tasks("water")>0:return "水滴表示缺水，按 Q 浇全田"
	return "今日已经浇好水，歇到明早看看长势" if f.count_tasks("wait") else "选好种子，点一格田开始种菜"

func button(r,key,s,able=true,active=false,sz=18):
	var hover=reg(key,r)
	var hot=(hover or active) and able
	box(r,GREEN if hot else (Color("39271bf5") if able else Color("281d17cc")),GOLD if hot else (DIM if able else TRIM))
	label(s,r.get_center().x,r.get_center().y,sz,CREAM if able else Color("a49073"))

func top():
	draw_texture_rect(wash,Rect2(0,0,414,192),false)
	seal(24,20,"农事")
	label("山田小筑",66,34,29,CREAM,-1)
	var cal=g.game.world_time
	label("%s · %s　%s"%[cal.MONTHS[cal.month],cal.time_text(),cal.WEATHER[cal.weather]],68,67,17,GOLD,-1)
	label("上排山地　中排旱地　下排水田",25,101,16,CREAM,-1)
	var cash="%d 文"%f.coins
	var w=font.get_string_size(cash,HORIZONTAL_ALIGNMENT_LEFT,-1,19).x
	draw_rect(Rect2(730-w-49,20,w+47,39),Color("180f0cba"))
	coin(Vector2(730-w-29,39))
	label(cash,722,39,19,GOLD,1)
	button(Rect2(453,20,157,39),"direct","C  收获即卖" if g.direct_sale else "C  收获入仓",true,g.direct_sale,19)
	button(Rect2(740,20,100,39),"sell","V 卖菜",true,true,20)
	button(Rect2(848,20,92,39),"shop","B 种铺")
	button(Rect2(948,20,86,39),"help","H 手记")
	button(Rect2(1042,20,104,39),"ledger","L 生活簿")
	button(Rect2(1154,20,102,39),"back","Esc 返回",true,false,17)

func container(r,hot):
	draw_rect(Rect2(r.position+Vector2(0,3),r.size),Color("130b0852"))
	box(r,GREEN if hot else Color("231911e6"),GOLD if hot else DIM)

func toolbar():
	var hint=action_label()
	var w=font.get_string_size(hint,HORIZONTAL_ALIGNMENT_LEFT,-1,19).x+60
	var left=640-w*.5
	var h=Rect2(left,596,w,36)
	draw_rect(h,Color("1a100bcd"))
	rule(left,left+w,596,RIM)
	rule(left,left+w,632,RIM)
	diamond(Vector2(left+15,614),3.,5.,GOLD)
	diamond(Vector2(left+w-15,614),3.,5.,GOLD)
	label(hint,640,614,19,CREAM)
	var a=Rect2(23,645,173,56)
	container(a,reg("well",a))
	label("Q 浇全田",39,664,18,CREAM,-1)
	label("%d / 12"%f.water,181,664,17,SEA,1)
	for i in 12:
		draw_rect(Rect2(39+12*i,683,10,4),SEA if i<f.water else Color("645748"))
	var feed=Rect2(205,645,134,56)
	container(feed,reg("feed",feed) or g.feeding)
	label("G　施肥",272,663,18)
	label("堆肥 ×%d"%f.data.compost,272,686,15,GOLD)
	var rest=Rect2(1060,645,196,56)
	container(rest,reg("sleep",rest))
	label("R　歇到明早",1158,663,19)
	label("全镇推进一天",1158,686,15,GOLD)
	for j in 3:
		var k=g.quick[j]
		var x=376+j*202
		var selected=f.current==k and not g.feeding
		var r=Rect2(x,645,193,56)
		var hover=reg("quick"+str(j),r)
		container(r,selected or hover)
		if selected:corner(r.grow(-4),GOLD,9)
		box(Rect2(x+12,660,23,27),RED if selected else Color("1b150faa"),GOLD if selected else DIM)
		label(str(j+1),x+24,673,18)
		label(f.VARIETIES[k][0],x+45,663,19,CREAM,-1)
		label("%d 天 · %s"%[f.VARIETIES[k][1],f.PLOTS[f.VARIETIES[k][5]]],x+45,686,15,GOLD,-1)
		label("×%d"%f.data.seeds[k],x+181,673,17,GOLD if f.data.seeds[k]>0 else MUTE,1)
	var bag=Rect2(986,645,63,56)
	container(bag,reg("shop2",bag))
	label("全部",1018,663,16)
	label("%d 种"%f.VARIETIES.size(),1018,686,15,GOLD)

func frame(r,title,stamp):
	var center=r.get_center().x
	var head=r.position.y+44
	box(r,PANEL,GOLD)
	draw_rect(r.grow(-8),TRIM,false,1.,true)
	corner(r.grow(-8),GOLD,21)
	seal(r.position.x+27,head-27,stamp)
	label(title,center,head,30,GOLD)
	for sx in [-1,1]:
		rule(center+sx*112,center+sx*175,head,RIM)
		diamond(Vector2(center+sx*107,head),4.,5.,GOLD)
		diamond(Vector2(center+sx*181,head),2.5,3.,GOLD)
	button(Rect2(r.end.x-101,head-16,72,34),"closex","关闭",true,false,17)

func market():
	frame(Rect2(103,22,1074,676),"山 田 种 铺","选种")
	coin(Vector2(195,65))
	label("%d 文"%f.coins,219,65,18,GOLD,-1)
	label("时令　"+f.SEASONS[g.game.world_time.season],989,65,18,SEA,1)
	for i in f.SECTIONS.size():
		button(Rect2(143+i*167,109,157,35),"page"+str(i),f.SECTIONS[i],true,i==g.section,19)
	var heads=["作物","适播","田地","生长","种袋","仓存","种质","种子","留种","播种选择"]
	var centers=[211,331,416,493,559,624,702,808,930,1065]
	for i in heads.size():label(heads[i],centers[i],167,16,GOLD)
	rule(136,1143,186)
	for j in 9:
		var k=g.section*9+j
		var c=f.VARIETIES[k]
		var y=207+j*44
		if f.current==k:draw_rect(Rect2(136,y-21,1007,43),Color("557e615a"))
		label(str(j+1),156,y,15,MUTE)
		draw_circle(Vector2(178,y),6,Color(c[7]),true,-1,true)
		label(c[0],192,y,18,CREAM,-1)
		label(c[4],331,y,16,SEA if f.season_ok(k) else MUTE)
		label(f.PLOTS[c[5]],416,y,16,SEA if c[5]==2 else CREAM)
		label(str(c[1])+"天",493,y,17)
		label(str(f.data.seeds[k]),559,y,18)
		var count=int(f.life.stock.get(c[0],0))
		label(str(count),624,y,17)
		label(["常种","良种","优种"][f.data.grades[k]],702,y,17,GOLD if f.data.grades[k] else MUTE)
		var can=f.can_buy(k)
		button(Rect2(754,y-16,110,32),"buy"+str(k),"买  %d 文"%c[2] if can else "商队限定",can and f.coins>=c[2],false,16)
		button(Rect2(879,y-16,102,32),"breed"+str(k),"留种 +3",count>=2,false,16)
		button(Rect2(996,y-16,139,32),"seed"+str(k),"已选" if k==f.current else "选用",true,k==f.current,17)
		rule(136,1143,y+22,TRIM)
	label("消耗仓中 2 份同种收成，可留种 3 粒并改良种质。良种少虫害，优种防虫且多产。",147,609,17,CREAM,-1)
	label("灵芝、雪莲、紫参由商队带来，唐门声望满 12 可常购。" if g.section==5 else "方向键切换分类，按 1–9 选种。蓝字为当季可播。",147,650,16,GOLD,-1)
	button(Rect2(970,624,164,41),"close","回到田间",true,true)

func book():
	frame(Rect2(179,56,922,608),"山 田 手 记","农事")
	var lines=[
		["行走","点田格自动干活，或用 WASD 行走、E 就近操作。滚轮改变视角远近。"],
		["播种","B 打开种铺，1、2、3 选常用种。点空地即可翻土、播种和浇水。"],
		["地势","上排山地种茶药，下排水田种稻藕。标为「各地」的种子任一排可用。"],
		["水雨","水滴表示缺水，按 Q 浇全田。雨天自动浇水，水田作物隔日补水。"],
		["季节","按时令播种。R 歇到明早，已播作物可跨季生长，干旱只停长。"],
		["养地","轮作增地力，连作减地力。虫害仅影响增产。采收得堆肥，G 施肥。"],
		["采收","点金星收菜。C 切换收获即卖或入仓。V 只卖选中的物品。"],
		["选育","在种铺花两份收成留种。改良影响下次播种，优种免虫并多收一份。"]]
	for i in lines.size():
		var y=162+i*51
		label(lines[i][0],258,y,19,GOLD)
		label(lines[i][1],319,y,17,CREAM,-1)
		rule(222,1055,y+25,TRIM)
	label("农事随主存档保存。离开期间，作物照常生长。",224,598,17,MUTE,-1)
	button(Rect2(751,579,141,40),"sound","音效"+("已关" if g.silent else "已开"))
	button(Rect2(907,579,141,40),"close","继续种田",true,true)

func _draw():
	if g==null:return
	buttons.clear()
	if g.panel=="":
		markers()
		top()
		toolbar()
	else:
		draw_rect(Rect2(0,0,1280,720),Color("100d09ab"))
		if g.panel=="shop":market()
		else:book()
	if g.notice!="" and g.panel in ["shop",""]:
		var w=font.get_string_size(g.notice,HORIZONTAL_ALIGNMENT_LEFT,-1,19).x+48
		var y=636 if g.panel=="shop" else 93
		draw_rect(Rect2(640-w*.5,y-21,w,42),Color("191511fa"))
		rule(640-w*.5,640+w*.5,y-21)
		rule(640-w*.5,640+w*.5,y+21)
		label(g.notice,640,y,19,GOLD)
	if g.curtains>0:
		var k=sin(g.curtains*PI)
		draw_rect(Rect2(0,0,1280,720),Color(.047,.04,.041,k*.99))
		label("第 %d 天"%(posmod(g.destination_day,360)+1),640,340,42,Color(CREAM,k))
		rule(550,730,385,Color(GOLD,k*.7))
		label("山田初晓",640,416,22,Color(GOLD,k))

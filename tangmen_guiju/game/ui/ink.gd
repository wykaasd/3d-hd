extends Control
const BG:=Color("081b20")
const INK:=Color("0c2428f7")
const GREEN:=Color("19413c")
const EDGE:=Color("486864")
const JADE:=Color("98d7c3")
const SOFT:=Color("a6bdb6")
const GOLD:=Color("ebc685")
const BONE:=Color("faf0d5")
const FIRED:=Color("f08e70")
const PANEL:=Color("0b2024f5")
const MOON=preload("res://art/moon.png")
const CAST=preload("res://art/cast.png")
var host
var hot:=""
var hits:=[]
var regular:=SystemFont.new()
var serif:=SystemFont.new()
var heavy:=SystemFont.new()
var script_face:=SystemFont.new()
var pages:=[]
var text_pages:=[]
var widths:={}
var goals:=[]
var stat:=[]
var tip_lines:={}
var rain:Array=[]
var art_left:=0
var layout_key:=""

func _ready():
	regular.font_names=PackedStringArray(["Microsoft YaHei UI","Microsoft YaHei","Noto Sans SC","Noto Sans CJK SC","SimHei"])
	heavy.font_names=regular.font_names
	heavy.font_weight=700
	serif.font_names=PackedStringArray(["STKaiti","KaiTi","STSong","Noto Serif SC","SimSun","Microsoft YaHei UI"])
	script_face.font_names=PackedStringArray(["STXingkai","STKaiti","KaiTi","Noto Serif SC","SimSun"])
	var rng=RandomNumberGenerator.new()
	rng.seed=2357
	for i in 125:rain.append(Vector3(rng.randf()*1800,rng.randf()*950,rng.randf_range(.4,1.2)))

func clear_hits():
	hot=""
	hits=[]

func hit_at(pt:Vector2)->String:
	for i in range(hits.size()-1,-1,-1):
		if hits[i][0].has_point(pt):return hits[i][1]
	return ""

func hit(box:Rect2,id:String):
	hits.append([box,id])

func box(x:float,y:float,w:float,h:float,c:Color):
	draw_rect(Rect2(x,y,w,h),c)
func rule(x:float,y:float,w:float,c:Color=EDGE):
	draw_line(Vector2(x,y),Vector2(x+w,y),c,1)
func diamond(x:float,y:float,r:float,c:Color,fill:=true):
	var path=PackedVector2Array([Vector2(x,y-r),Vector2(x+r,y),Vector2(x,y+r),Vector2(x-r,y),Vector2(x,y-r)])
	if fill:draw_colored_polygon(path,c)
	else:draw_polyline(path,c,1.35,true)
func panel(x:float,y:float,w:float,h:float,background:=PANEL):
	box(x,y,w,h,background)
	draw_rect(Rect2(x+.5,y+.5,w-1,h-1),Color("55736af0"),false,1)
	for a in [[x,y,1,1],[x+w-1,y,-1,1],[x,y+h-1,1,-1],[x+w-1,y+h-1,-1,-1]]:
		var start=Vector2(a[0],a[1])
		draw_line(start,start+Vector2(17*a[2],0),GOLD,2.)
		draw_line(start,start+Vector2(0,11*a[3]),GOLD,2.)
func tw(t:String,sz:int,font=null)->float:
	if not font:font=regular
	return font.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x

func shorten(t:String,sz:int,w:float,font)->String:
	if w<0 or tw(t,sz,font)<=w:return t
	var left:=0
	var right=t.length()
	while left+1<right:
		var n=(left+right)>>1
		if tw(t.left(n)+"…",sz,font)<=w:left=n
		else:right=n
	return t.left(left)+"…"
func word(x:float,y:float,t,sz:=20,c:=BONE,w:float=-1.,font=null,align:=HORIZONTAL_ALIGNMENT_LEFT):
	if not font:font=regular
	var line=str(t).replace("\n","　")
	if w>0:
		var k=str(font.get_instance_id())+str(w)+"/"+str(sz)+"/"+line
		if not widths.has(k):
			if widths.size()>1600:widths.clear()
			widths[k]=shorten(line,sz,w,font)
		line=widths[k]
	draw_string(font,Vector2(x,y),line,align,w,sz,c)

func fit_word(x:float,y:float,t:String,sz:int,c:Color,w:float,font=null,minfont:=16):
	if not font:font=regular
	var width=tw(t,sz,font)
	if width>w:sz=maxi(minfont,floori(sz*w/width))
	word(x,y,t,sz,c,w,font)
func line_breaks(t:String,sz:int,width:float,font=null)->Array:
	if not font:font=regular
	var out=[]
	for line in t.split("\n"):
		if line=="":continue
		while tw(line,sz,font)>width:
			var a=1
			var b=line.length()
			while a+1<b:
				var n=(a+b)>>1
				if tw(line.left(n),sz,font)>width:b=n
				else:a=n
			if a>2 and line.substr(a,1) in ["，","。","、","！","？","」","」","）","】","』"]:a-=1
			out.append(line.left(a))
			line=line.substr(a)
		if not line.is_empty():out.append(line)
	return out
func set_text(v:Dictionary):
	text_pages=[]
	var wide=portrait(v.get("speaker",""))<0
	art_left=60 if wide else 243
	var lines=line_breaks(str(v.get("text","")),24,979-art_left)
	if lines.is_empty():lines=[""]
	for i in range(0,lines.size(),4):text_pages.append(lines.slice(i,i+4))
	goals=line_breaks(str(v.get("goal","")),20,480 if host.large() else 690)
	stat=line_breaks(str(v.get("status","")),18,472 if host.large() else 736)
	tip_lines={}
	for a in v.actions:
		var tip=str(a.get("tip",""))
		if tip!="":tip_lines[a.id]=line_breaks(tip,18,470)

func paginate_ledger(rows:Array):
	pages=[]
	var page=[]
	var y=0.
	for record in rows:
		var lines=line_breaks(str(record[1]),23,880)
		while not lines.is_empty():
			if y+68>526:
				pages.append(page)
				page=[]
				y=0.
			var count=mini(lines.size(),int((528-y-15)/36))
			page.append([y,record[0],lines.slice(0,count)])
			lines=lines.slice(count)
			y+=count*36+25
	if not page.is_empty():pages.append(page)

func portrait(who:String)->int:
	if "残魂" in who:return -1
	if "三师弟" in who or "玩家" in who or "老三" in who:return 0
	if "师父" in who or "唐明伟" in who:return 1
	if "谭祥贵" in who or "大师兄" in who or "毒傀" in who:return 2
	if "顾嘉诚" in who or "二师兄" in who:return 3
	return -1
func face(i:int,r:Rect2,tint:=Color.WHITE):
	var tile=CAST.get_width()*.25
	var h=minf(r.size.y/r.size.x*tile,CAST.get_height())
	var top=(CAST.get_height()-h)*(.32 if i==0 or i==2 else .23)
	draw_texture_rect_region(CAST,r,Rect2(i*tile+2,top,tile-4,h),tint)
	draw_rect(r,EDGE,false,1.)

func _draw():
	if not host:return
	hits=[]
	var m=host.mode
	if m in ["title","dead","ending"]:draw_title(m)
	elif m=="play":draw_play()
	elif m in ["help","history","ledger","details"]:draw_book(m)
	else:draw_menu(m)
	if host.toast_time>0:
		var t=host.toast
		var w=minf(1130,tw(t,21)+80)
		panel(800-w/2,530,w,52,Color("0c2729fd"))
		word(800-w/2,564,t,21,GOLD,w,null,HORIZONTAL_ALIGNMENT_CENTER)

func backdrop(dim:float):
	draw_texture_rect(MOON,Rect2(0,0,1600,900),false)
	if dim>0:box(0,0,1600,900,Color(0.013,.045,.061,dim))
	if host.low_motion:return
	var t=Time.get_ticks_msec()*.001
	for q in rain:
		var xx=fposmod(q.x-t*q.z*45,1800)-70
		var yy=fposmod(q.y+t*q.z*430,955)-40
		draw_line(Vector2(xx,yy),Vector2(xx-1.75*q.z,yy+14*q.z),Color(.69,.91,.98,.15*q.z),1.)
	for i in 18:
		var x=889+fmod(i*187,685)+sin(t*.78+i*1.4)*8
		var y=694-fposmod(i*195+t*11,535)
		var c=Color(1.,.76,.35,.52+.36*sin(t+i*.5))
		box(x,y,2+i%2,2+i%2,c)

func draw_title(m:String):
	backdrop(.1 if m=="title" else .58)
	for i in 72:box(i*12,0,12,900,Color(.01,.048,.063,.42*(1.-i/72.)))
	var start=115.
	var top=425.
	if m=="title":
		word(start,149,"凡　人",40,GOLD,-1,serif)
		rule(start+136,136,205,Color("c0a16c"))
		diamond(start+344,136,5,GOLD)
		word(start-7,304,"唐门诡局",136,BONE,-1,script_face)
		box(start+575,201,41,88,Color("a14329"))
		draw_rect(Rect2(start+578,204,35,82),Color("edbc88"),false,1.2)
		word(start+581,236,"蜀",27,BONE,-1,serif)
		word(start+581,271,"中",27,BONE,-1,serif)
		word(start+4,368,"师父教我写「领」字。后来我才晓得，他也在学我的字。",23,Color("d9dfc8"),702,serif)
	elif m=="dead":
		word(start,150,"百毒谷    ／    败 局",23,FIRED)
		word(start,267,"提前夺舍" if host.run.s.VAR_SUSPICION>=100 else "血夜未尽",92,BONE,-1,serif)
		var failure=host.run.fail_msg
		if host.run.s.VAR_SUSPICION>=100:failure="「不等月圆了。老三，把手伸出来。」"
		var lines=line_breaks(failure,25,935)
		for i in mini(3,lines.size()):word(start,330+39*i,lines[i],25,GOLD)
		if host.run.s.VAR_SUSPICION>=100:
			for i in host.run.marks.size():word(start,388+i*34,host.run.marks[i],20,BONE,840)
		top=490
	else:
		word(start,182,"蜀道初晴   ／   终",24,GOLD)
		word(start,310,host.run.s.ending,98,BONE,-1,serif)
		word(start,380,"山下还有人替我应门。" if host.run.s.ending=="仙凡殊途" else "回单上的手印，摸起来还有点凹。",27,GOLD,-1,serif)
		top=473
	for i in host.menu.size():
		var a=host.menu[i]
		var y=top+i*57
		var active=host.focus==i
		var r=Rect2(start-15,y,416,53)
		if active:
			for n in 42:box(r.position.x+n*10,y,10,52,Color(.19,.40,.38,.78*(1-n/42.)))
			diamond(start+14,y+26,8,GOLD)
			diamond(start+14,y+26,13,GOLD,false)
		else:diamond(start+14,y+26,4,EDGE)
		word(start+48,y+35,a.label,28 if active else 25,GOLD if active else BONE,288,serif)
		if active and a.tip!="":word(start+229,y+33,a.tip,16,JADE,438)
		hit(r,a.id)
	word(110,856,"↑ ↓   选择      Enter   确认      鼠标可直接点选",17,SOFT)
	box(1290,825,269,47,Color("051819c9"))
	word(1290,856,"百 毒 谷    ·    试 玩 版   0.1",17,Color("e6d6b9"),269,serif,HORIZONTAL_ALIGNMENT_CENTER)

func draw_menu(m:String):
	backdrop(.73)
	var title={"new":"另起一局","pause":"灯下暂歇","records":"读取存档","save":"写入存档","overwrite":"替换这份记录？","settings":"声音与画面","chapters":"旧事重提"}.get(m,"百毒谷")
	panel(391,78,818,744)
	word(464,163,title,47,GOLD,-1,serif)
	word(950,160,"百毒谷  /  蜀中",18,SOFT,189,null,HORIZONTAL_ALIGNMENT_RIGHT)
	rule(464,192,670)
	var seg=61
	var n=host.menu.size()
	var y0=225
	for i in n:
		var a=host.menu[i]
		var y=y0+i*seg
		var active=i==host.focus
		var c=EDGE if a.disabled else (GOLD if active else BONE)
		if active:
			box(454,y,684,55,GREEN)
			diamond(475,y+27,6,GOLD)
		rule(456,y+56,683,Color("314b47"))
		word(501,y+36,a.label,24,c,247)
		word(724,y+34,a.tip,17,SOFT if not a.disabled else EDGE,394,null,HORIZONTAL_ALIGNMENT_RIGHT)
		if not a.disabled:hit(Rect2(454,y,684,56),a.id)
	var message="Esc  返回                                      ↑ ↓  选择      Enter  确认"
	if m=="new":message="另起一局会替换自动记录。手动档可以随时从题屏读取。"
	if m=="chapters":message="回到过去会重置自动记录。手动档仍会保留。"
	word(468,792,message,18,JADE,644)
	hit(Rect2(450,757,120,52),"back")

func draw_book(m:String):
	backdrop(.74)
	panel(160,64,1280,772)
	word(229,156,{"ledger":"药簿与物证","history":"重读见闻","help":"操作指引","details":"眼前与行动"}[m],46,GOLD,-1,serif)
	word(900,150,"卷  %d  /  %d"%[host.sheet+1,pages.size()],20,JADE,461,null,HORIZONTAL_ALIGNMENT_RIGHT)
	rule(228,190,1142)
	if not pages.is_empty():
		for a in pages[host.sheet]:
			var yy=244+a[0]
			word(230,yy,a[1],23,GOLD,163,serif)
			for n in a[2].size():word(413,yy+n*36,a[2][n],23,BONE,895)
			rule(230,yy+18+36*(a[2].size()-1),1136,Color("304d49"))
	for i in host.menu.size():
		var a=host.menu[i]
		var x=816+i*191
		var y=754
		var active=i==host.focus
		box(x,y,175,48,GREEN if active else Color("133132"))
		word(x,y+32,a.label,21,GOLD if active else BONE,175,null,HORIZONTAL_ALIGNMENT_CENTER)
		hit(Rect2(x,y,175,48),a.id)
	word(230,784,"← →  或滚轮翻页      Esc  返回",18,SOFT)

func badge(x:float,y:float,key:String,name:String,w:int):
	var lit=hot==key
	var r=Rect2(x,y,w,40)
	draw_rect(r,Color("225145") if lit else Color("081c21da"))
	draw_rect(r,Color("b39e6b") if lit else EDGE,false,1)
	word(x,y+27,name,18,GOLD if lit else BONE,w,null,HORIZONTAL_ALIGNMENT_CENTER)
	hit(r,key)

func draw_mini(v:Dictionary):
	var m=host.atlas[v.map-1]
	var x=1310
	var y=76
	var st=7
	panel(x,y,256,198,Color("091d21dc"))
	var l=x+16
	var t=y+12
	var cells=m.grid
	var colors=[Color("12292a"),Color("2e504c"),Color("577168"),Color("927c56")]
	for b in 22:
		for a in 32:
			var z=int(cells[b][a])
			if z>0:box(l+a*st,t+b*st,st,st,colors[z])
	for k in m.points:
		var point=m.points[k].cell
		var xx=l+(point[0]-.5)*st
		var yy=t+(point[1]-.5)*st
		if v.at==k:
			diamond(xx,yy,9,Color("412a0c"))
			diamond(xx,yy,7,GOLD)
		else:box(xx-1,yy-1,3,3,SOFT)
	var q=host.field.point
	var loc=Vector2(l+(q.x/3+.5)*st,t+(q.z/3+.5)*st)
	draw_circle(loc,6,Color("042a32"))
	draw_circle(loc,4.2,Color("f5ffff"))
	word(l,y+188,"北 ↑    ◇ "+host.point_label(v.at),16,GOLD,225)
	hit(Rect2(x,y,256,198),"warp")

func draw_play():
	var v=host.run.v
	var expanded=host.large()
	var s=host.run.s
	if not host.board_active:
		for i in 36:box(0,i*6,1600,6,Color(.016,.058,.068,.57*(1.-i/36.)))
		panel(33,26,747,111,Color("071d21e7"))
		word(57,64,v.act+"   /   "+host.MAPS[v.map-1],21,GOLD,350,serif)
		var curr=int(s.VAR_SUSPICION)
		var color=FIRED if curr>80 else (GOLD if curr>50 else JADE)
		word(446,61,"疑 · "+("重查" if curr>80 else ("留意" if curr>50 else "照常")),17,color)
		box(546,51,137,5,EDGE)
		box(546,51,137*float(curr)/100,5,color)
		if Input.is_key_pressed(KEY_V) or curr>80:word(692,61,str(curr),18,color,62)
		hit(Rect2(33,26,747,169),"details")
		fit_word(56,108,str(v.get("goal","")) if v.get("goal","")!="" else str(v.title),23,BONE,703,regular,17)
		if not expanded:
			badge(1235,24,"bird","B  俯看",95)
			badge(1340,24,"book","Tab  药簿",111)
			badge(1461,24,"pause","Esc  暂停",105)
			draw_mini(v)
		if host.theatre>0 and not host.low_motion:
			var c=clampf(host.theatre*1.5,0,1)
			var title=str(v.act)+"   ·   "+str(host.MAPS[v.map-1])
			box(574,231,452,69,Color(.03,.11,.12,.77*c))
			word(574,277,title,33,Color(GOLD,c),452,serif,HORIZONTAL_ALIGNMENT_CENTER)
	else:
		box(0,0,1600,900,Color("06191ce8"))
	if Input.is_key_pressed(KEY_V):
		var see="怀疑 %d / 100   ·   信任 %d   ·   因果 %d / 3"%[s.VAR_SUSPICION,s.VAR_TRUST_GU,s.VAR_KARMA_TAN]
		box(44,578,563,52,PANEL)
		word(66,611,see,21,GOLD,505)
	box(0,870,1600,30,Color("071d20ef"))
	draw_dialog(v)
	draw_actions(v,expanded)

func draw_dialog(v:Dictionary):
	var p=host.pager
	var many=text_pages.size()>1
	var q=portrait(v.get("speaker",""))
	var who=str(v.get("speaker",""))
	panel(27,652,990,217,PANEL)
	if q>=0:face(q,Rect2(36,660,183,200),Color("ade4c8") if "傀" in who else Color.WHITE)
	var left=art_left
	if who=="":who=str(v.title)
	word(left,696,who,30,GOLD,335,serif)
	if who!=v.title:word(left+maxf(130,tw(who,30,serif)+35),694,v.title,17,JADE,360)
	if many:
		if p>0:
			word(796,694,"‹ 上页",17,GOLD)
			hit(Rect2(785,658,77,44),"prevtext")
		word(860,694,"%d / %d"%[p+1,text_pages.size()],17,JADE)
		if p<text_pages.size()-1:
			word(925,694,"下页 ›",18,GOLD)
			hit(Rect2(920,658,80,44),"flip")
	rule(left,710,986-left,EDGE)
	if p<text_pages.size():
		var ls=text_pages[p]
		for i in ls.size():word(left,746+i*34,ls[i],24,BONE,990-left)
	if p<text_pages.size()-1:hit(Rect2(32,715,972,144),"flip")
	elif host.items.size()==1 and not host.items[0].get("disabled",false) and host.items[0].label in ["继续","接着看","下一句","听下去"]:hit(Rect2(32,715,972,144),"select:0")
	if host.run.s.note!="":
		var full=str(host.run.s.note)
		var w=clampf(tw(full,19)+50,245.,952.)
		if not host.board_active:
			box(34,593,w,45,Color("0d292af0"))
			fit_word(55,623,full,20,JADE,w-35.,regular,16)
	word(35,892,"Tab 药簿　L 重读　V 数值　I 行动详情　Esc 暂停",16,SOFT,490)
	hit(Rect2(252,871,130,28),"details")
	if not host.board_active:
		word(548,892,"WASD  移动　Shift  跑步　G  寻路　B  俯看",16,SOFT,461,null,HORIZONTAL_ALIGNMENT_RIGHT)
	else:word(548,892,"点击亮格　方向键走格　空格等待　Z / X  选项",16,SOFT,461,null,HORIZONTAL_ALIGNMENT_RIGHT)

func draw_actions(v:Dictionary,expanded:bool):
	var x=1035.
	var w=534.
	var h=851. if expanded else 289.
	var top=869.-h
	var start=top+18
	var items=host.items
	var goal=host.point_label(v.at)
	panel(x,top,w,h)
	if expanded:
		hit(Rect2(x+19,top+56,w-38,162),"details")
		word(x+25,top+43,v.act+"   /   "+host.MAPS[v.map-1],22,GOLD,264,serif)
		badge(1321,top+12,"book","Tab  药簿",112)
		badge(1441,top+12,"pause","Esc  暂停",106)
		var n=mini(2,goals.size())
		for i in n:word(x+26,top+86+i*26,goals[i],20,BONE,484)
		for i in mini(3,stat.size()):word(x+26,top+147+i*23,stat[i],18,JADE,484)
		start=top+219
		if host.board_active and host.run.s.note!="":
			fit_word(x+26,top+217,str(host.run.s.note),17,Color("eabb87"),483,regular,15)
		rule(x+23,top+229,487)
		start=top+242
	else:
		var val=str(v.get("status",""))
		if val!="":
			var ww=clampf(tw(val,18)+43,186.,830.)
			box(34,151,ww,40,Color("0e2529dd"))
			fit_word(55,178,val,18,JADE,ww-34)
		var tag="当下可做"
		if not v.remote:tag=("已到  " if host.field.near(v.at) else "前往  ")+goal
		if host.walking!="":tag="赶往  "+host.point_label(host.walking)+"…"
		word(x+24,start+19,tag,19,GOLD,314)
		start+=34
	var capacity=host.limit()
	var remain=host.pager<text_pages.size()-1
	var bh=47. if expanded else 43.
	if remain:
		box(x+19,start,w-38,51,GREEN)
		word(x+40,start+35,"继续阅读　　　Enter  ›",22,GOLD)
		hit(Rect2(x+18,start,w-36,56),"flip")
	else:
		for i in range(host.first,mini(items.size(),host.first+capacity)):
			var a=items[i]
			var active=i==host.focus and not host.focused_board
			var y=start+bh*(i-host.first)
			var key="select:"+str(i)
			var disabled=a.get("disabled",false)
			var c=Color("869891") if disabled else (GOLD if active else BONE)
			if active:
				box(x+17,y,w-34,bh-3,GREEN)
				box(x+17,y,3,bh-3,GOLD)
			else:rule(x+24,y+bh-3,w-48,Color("2c4643"))
			word(x+32,y+bh*.65,str((1+i-host.first)%10),17,SOFT)
			var lab=str(a.label)
			if not host.can_act(a) and not disabled:
				lab="› "+lab
			fit_word(x+67,y+bh*.68,lab,21,c,w-98,regular,16)
			hit(Rect2(x+14,y,w-28,bh-3),key)
	if items.size()>capacity and not remain:
		var right=top+35 if not expanded else start+bh*capacity+24
		word(x+355,right,"‹",23,GOLD)
		word(x+375,right,"%d–%d / %d"%[host.first+1,mini(host.first+capacity,items.size()),items.size()],16,GOLD,99,null,HORIZONTAL_ALIGNMENT_CENTER)
		word(x+481,right,"›",23,GOLD)
		hit(Rect2(x+327,right-29,63,39),"scroll:-1")
		hit(Rect2(x+459,right-29,63,39),"scroll:1")
	var tip=host.hover_tip
	if tip=="" and host.focus<items.size():
		var cur=items[host.focus]
		tip=str(cur.get("tip",""))
		if not host.can_act(cur) and not cur.get("disabled",false):
			tip="点选寻路，抵达后再确认。 "+tip
	if remain:tip="先读完本段，选项随即开放。"
	if tip=="" and host.board_active:tip="点亮格或选择指令。方向键移动，Z / X 切换选项。"
	if tip=="":tip="点选行动   /   ↑ ↓ 选择   Enter 确认"
	var ty=top+h-(84 if expanded else 46)
	var lines=line_breaks(tip,17,477)
	for i in mini(4 if expanded else 2,lines.size()):word(x+26,ty+15+i*21,lines[i],17,JADE,479)
	if expanded:
		word(x+26,top+h-104,"疑心  %d / 100   ·   I  行动详情"%host.run.s.VAR_SUSPICION,17,GOLD,312)
		hit(Rect2(x+20,top+h-129,292,38),"details")
	if items.size()>capacity:word(1052,892,"Q / R  或滚轮翻组　　 数字键直接选本组行动",16,SOFT)

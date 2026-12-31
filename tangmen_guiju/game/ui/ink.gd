extends Control

# The material changes with the light, while the map and action symbols keep
# their roles. Body lettering on silk and lettering on lacquer are independent.
const DAY := {
	"panel":Color("f8edd6f7"), "paper":Color("fff7e5f7"), "edge":Color("ad925e"),
	"text":Color("1b3231"), "title":Color("77401c"), "jade":Color("115956"),
	"muted":Color("415553"), "alert":Color("ac311d"), "line":Color("aa9b786f"),
	"corner":Color("d9ad5c"), "shine":Color("fffef4c0"), "wash":Color("bfdac354"),
	"disabled":Color("78756a"), "track":Color("cfcab2"), "hint":Color("8d4020"),
	"selected":Color("176259"), "selected_end":Color("2a7469"),
}
const NIGHT := {
	"panel":Color("163242ec"), "paper":Color("183844f5"), "edge":Color("a89262"),
	"text":Color("fff8df"), "title":Color("ffda8c"), "jade":Color("bcebd6"),
	"muted":Color("cedfd9"), "alert":Color("ffa587"), "line":Color("7ca9966e"),
	"corner":Color("edca76"), "shine":Color("4477775a"), "wash":Color("21405741"),
	"disabled":Color("a1b9b7"), "track":Color("47606b"), "hint":Color("ffd6a5"),
	"selected":Color("27594e"), "selected_end":Color("234747"),
}
const CREAM:=Color("fff8de")
const BRASS:=Color("ffdc89")
var palette:=DAY
var daylight:=true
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
var rain:Array=[]
var art_left:=0
const Layout=preload("res://world/layout.gd")
var journey_mini:ImageTexture
var map_rows:Array=[]
var map_stairs:Array=[]
var map_number:=0
var scroll_view:SubViewport
const Passages=preload("res://world/passages.gd")
const ScrollMap=preload("res://ui/scroll_map.gd")
var scroll_map:ScrollMap
var last_tip:=""
var hint_lines:Array=[]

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
func rule(x:float,y:float,w:float,c:Color=palette.edge):
	draw_line(Vector2(x,y),Vector2(x+w,y),c,1.15,true)
func diamond(x:float,y:float,r:float,c:Color,fill:=true):
	var path=PackedVector2Array([Vector2(x,y-r),Vector2(x+r,y),Vector2(x,y+r),Vector2(x-r,y),Vector2(x,y-r)])
	if fill:draw_colored_polygon(path,c)
	else:draw_polyline(path,c,1.35,true)
func wash(x:float,y:float,w:float,h:float,a:Color,b:Color,vertical:=false):
	var colors=PackedColorArray([a,a,b,b] if vertical else [a,b,b,a])
	draw_polygon(PackedVector2Array([Vector2(x,y),Vector2(x+w,y),Vector2(x+w,y+h),Vector2(x,y+h)]),colors)

func panel(x:float,y:float,w:float,h:float,background:Color=palette.panel):
	# Folded corners, a warm lip and a cool shadow separate the ink from the scenery.
	var right=x+w
	var bottom=y+h
	var rim=PackedVector2Array([Vector2(x+8,y),Vector2(right-8,y),Vector2(right,y+8),
		Vector2(right,bottom-8),Vector2(right-8,bottom),Vector2(x+8,bottom),
		Vector2(x,bottom-8),Vector2(x,y+8),Vector2(x+8,y)])
	draw_polyline(rim,Color("17353363"),5,true)
	draw_colored_polygon(rim.slice(0,8),background)
	wash(x+5,y+4,w-10,h-8,palette.shine,palette.wash,true)
	if palette==DAY and h>95:
		# Fade the valley impression into the paper instead of leaving a hard crop.
		var height=minf(h-12,w*.47)
		var width=height*1.99
		var corner=Vector2(right-6,bottom-6)
		var dx=Vector2(width,0)
		var dy=Vector2(0,height)
		var clear=Color("65996e00")
		draw_polygon(PackedVector2Array([corner,corner-dx,corner-dx-dy,corner-dy]),
			PackedColorArray([Color("65996e27"),clear,clear,clear]),
			PackedVector2Array([Vector2(.76,.58),Vector2(.31,.58),Vector2(.31,.18),Vector2(.76,.18)]),MOON)
	draw_polyline(rim,palette.edge,1.1,true)
	for side in [1,-1]:
		var a=x if side==1 else right
		draw_polyline(PackedVector2Array([Vector2(a,y+21),Vector2(a,y+8),Vector2(a+side*8,y),Vector2(a+side*40,y)]),palette.corner,2.5,true)
		diamond(a+side*45,y,3,palette.corner)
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
func word(x:float,y:float,t,sz:=20,c:Color=palette.text,w:float=-1.,font=null,align:=HORIZONTAL_ALIGNMENT_LEFT):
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
			while a>2 and (line[a] in "，。、！？：；」）】』”》" or line[a-1] in "「（【『“《"):a-=1
			out.append(line.left(a))
			line=line.substr(a)
		if not line.is_empty():out.append(line)
	return out
func set_text(v:Dictionary):
	daylight=v.map<=4 and v.get("fx","") not in ["夜","血","魂"]
	if host.board_active:host.board.daylight=daylight
	text_pages=[]
	var wide=portrait(v.get("speaker",""))<0
	art_left=60 if wide else 242
	var lines=line_breaks(str(v.get("text","")),25,985-art_left)
	if lines.is_empty():lines=[""]
	for i in range(0,lines.size(),4):text_pages.append(lines.slice(i,i+4))
	goals=line_breaks(str(v.get("goal","")),20,480 if host.large() else 690)
	stat=line_breaks(str(v.get("status","")),18,472 if host.large() else 736)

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
	draw_rect(r,palette.edge,false,1.)

func _draw():
	if not host:return
	hits=[]
	if host.roads and host.roads.chart:return
	var m=host.mode
	palette=NIGHT if m in ["title","dead","ending"] or (m=="play" and not daylight) else DAY
	if m in ["title","dead","ending"]:draw_title(m)
	elif m in ["play","tour"]:draw_play()
	elif m in ["help","history","ledger","details"]:draw_book(m)
	else:draw_menu(m)
	if host.toast_time>0 and not (m=="play" and host.board_active):
		var t=host.toast
		var w=minf(1130,tw(t,21)+80)
		panel(800-w/2,478,w,52,palette.paper)
		word(800-w/2,512,t,21,palette.title,w,null,HORIZONTAL_ALIGNMENT_CENTER)

func backdrop(dim:float):
	draw_texture_rect(MOON,Rect2(0,0,1600,900),false,Color(1.15,1.26,1.16))
	wash(0,0,1600,900,Color("b0ebf028"),Color("f1bf760e"),true)
	if dim>0:box(0,0,1600,900,Color(.035,.12,.15,dim))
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
	backdrop(0. if m=="title" else .43)
	wash(0,0,864,900,Color(.03,.17,.20,.65),Color(.03,.17,.20,0.))
	var start=115.
	var top=425.
	if m=="title":
		word(start,149,"凡　人",40,palette.title,-1,serif)
		rule(start+136,136,205,Color("c0a16c"))
		diamond(start+344,136,5,palette.title)
		word(start-7,304,"唐门诡局",136,palette.text,-1,script_face)
		box(start+575,201,41,88,Color("a14329"))
		draw_rect(Rect2(start+578,204,35,82),Color("edbc88"),false,1.2)
		word(start+581,236,"蜀",27,palette.text,-1,serif)
		word(start+581,271,"中",27,palette.text,-1,serif)
		word(start+4,368,"师父教我写「领」字。后来我才晓得，他也在学我的字。",23,CREAM,702,serif)
	elif m=="dead":
		word(start,150,"百毒谷    ／    败 局",23,palette.alert)
		word(start,267,"提前夺舍" if host.run.s.VAR_SUSPICION>=100 else "血夜未尽",92,palette.text,-1,serif)
		var failure=host.run.fail_msg
		if host.run.s.VAR_SUSPICION>=100:failure="「不等月圆了。老三，把手伸出来。」"
		var lines=line_breaks(failure,25,935)
		for i in mini(3,lines.size()):word(start,330+39*i,lines[i],25,palette.title)
		if host.run.s.VAR_SUSPICION>=100:
			for i in host.run.marks.size():word(start,388+i*34,host.run.marks[i],20,palette.text,840)
		top=490
	else:
		word(start,182,"蜀道初晴   ／   终",24,palette.title)
		word(start,310,host.run.s.ending,98,palette.text,-1,serif)
		word(start,380,"山下还有人替我应门。" if host.run.s.ending=="仙凡殊途" else "回单上的手印，摸起来还有点凹。",27,palette.title,-1,serif)
		top=473
	for i in host.menu.size():
		var a=host.menu[i]
		var y=top+i*57
		var active=host.focus==i
		var r=Rect2(start-15,y,416,53)
		if active:
			wash(r.position.x,y,500,52,Color("226e61ec"),Color("226e6100"))
			diamond(start+14,y+26,8,palette.title)
			diamond(start+14,y+26,13,palette.title,false)
		else:diamond(start+14,y+26,4,palette.edge)
		word(start+48,y+35,a.label,28 if active else 25,palette.title if active else palette.text,288,serif)
		if active and a.tip!="":word(start+229,y+33,a.tip,16,palette.jade,438)
		hit(r,a.id)
	word(110,856,"↑ ↓   选择      Enter   确认      鼠标可直接点选",17,palette.muted)
	box(1290,825,269,47,Color("174a4bc9"))
	word(1290,856,"百 毒 谷    ·    试 玩 版   0.1",17,Color("e6d6b9"),269,serif,HORIZONTAL_ALIGNMENT_CENTER)

func draw_menu(m:String):
	backdrop(.32)
	var title={"new":"另起一局","pause":"灯下暂歇","records":"读取存档","save":"写入存档","overwrite":"替换这份记录？","settings":"声音与画面","chapters":"旧事重提","trail":"晨档与试炼"}.get(m,"百毒谷")
	panel(391,78,818,744)
	word(464,163,title,47,palette.title,-1,serif)
	word(950,160,"百毒谷  /  蜀中",18,palette.muted,189,null,HORIZONTAL_ALIGNMENT_RIGHT)
	rule(464,192,670)
	var n=host.menu.size()
	# Ten chapter links can coexist by the end of the story.
	var seg=mini(61,floori(544./maxi(1,n)))
	var y0=209
	for i in n:
		var a=host.menu[i]
		var y=y0+i*seg
		var active=i==host.focus
		var c=palette.disabled if a.disabled else palette.text
		if active:
			wash(454,y,684,seg-4,palette.selected,palette.selected_end)
			diamond(475,y+seg*.46,6,BRASS)
			c=CREAM
		rule(456,y+seg-4,683,palette.line)
		var label_width=157 if m=="trail" else 217
		fit_word(498,y+seg*.46+9,a.label,24,c,label_width,regular,17)
		word(514+label_width,y+seg*.46+7,a.tip,18,CREAM if active else palette.muted,604-label_width,null,HORIZONTAL_ALIGNMENT_RIGHT)
		if not a.disabled:hit(Rect2(454,y,684,seg-4),a.id)
	var message="↑ ↓  选择      Enter  确认"
	if m=="new":message="另起一局会覆盖自动记录，保留手动存档。"
	if m in ["chapters","trail"]:message="回到过去会重置自动记录，保留手动存档。"
	badge(455,762,"back","Esc  返回",118)
	word(595,790,message,18,palette.jade,528,null,HORIZONTAL_ALIGNMENT_RIGHT)

func draw_book(m:String):
	backdrop(.32)
	panel(160,64,1280,772)
	word(229,156,{"ledger":"药簿与物证","history":"重读见闻","help":"操作指引","details":"眼前与行动"}[m],46,palette.title,-1,serif)
	word(900,150,"卷  %d  /  %d"%[host.sheet+1,pages.size()],20,palette.jade,461,null,HORIZONTAL_ALIGNMENT_RIGHT)
	rule(228,190,1142)
	if not pages.is_empty():
		for a in pages[host.sheet]:
			var yy=244+a[0]
			word(230,yy,a[1],23,palette.title,163,serif)
			for n in a[2].size():word(413,yy+n*36,a[2][n],23,palette.text,895)
			rule(230,yy+18+36*(a[2].size()-1),1136,palette.line)
	for i in host.menu.size():
		var a=host.menu[i]
		var x=816+i*191
		var y=754
		var active=i==host.focus
		box(x,y,175,48,palette.selected if active else Color("d7e2d3"))
		word(x,y+32,a.label,21,CREAM if active else palette.text,175,null,HORIZONTAL_ALIGNMENT_CENTER)
		hit(Rect2(x,y,175,48),a.id)
	word(230,784,"← →  或滚轮翻页      Esc  返回",18,palette.muted)

func badge(x:float,y:float,key:String,name:String,w:int):
	var lit=hot==key
	var r=Rect2(x,y,w,40)
	draw_rect(r,palette.selected if lit else palette.paper)
	draw_rect(r,palette.corner if lit else palette.edge,false,1.25,true)
	word(x,y+27,name,18,CREAM if lit else palette.text,w,null,HORIZONTAL_ALIGNMENT_CENTER)
	hit(r,key)

# Cache each horizontal run of level ground. The mini-map follows the same
# 1-based grid and stair links as terrain.gd, including multi-level crossings.
func map_cell(cell:Array)->Vector2:
	return Vector2(float(cell[0])-.5,float(cell[1])-.5)*7.

func prepare_map(v:Dictionary):
	if map_number==v.map:return
	map_number=v.map
	map_rows.clear()
	map_stairs=ScrollMap.stair_links(host.atlas[v.map-1],v.map)
	var grid=host.atlas[v.map-1].grid
	for y in grid.size():
		var x=0
		while x<grid[y].size():
			var start=x
			var level=int(grid[y][x])
			while x<grid[y].size() and int(grid[y][x])==level:x+=1
			if level>0:map_rows.append([start*7,y*7,(x-start)*7,level])

func _realm_pixel(p:Vector3)->Vector2:
	# One texture pixel per walkable 3 m tile, centred on the same grid
	# as the live atlas. Include the thin ramps and bridge approaches.
	return (Vector2(p.x,p.z)-Layout.BOUNDS.position)/3.+Vector2(.5,.5)

func _realm_silhouette()->ImageTexture:
	if journey_mini:return journey_mini
	var size:=Vector2i(Layout.BOUNDS.size/3.)+Vector2i.ONE
	var image:=Image.create_empty(size.x,size.y,false,Image.FORMAT_RGBA8)
	image.fill(Color("142f33"))
	var world=host.field.world
	for tile in world.cells:
		var p:Vector3=world.positions[world.cells[tile]]
		var ink:=Color("98ae89") if world.roads.has(tile) else Color("487b69").lerp(Color("a9c6ac"),clampf(p.y/13.,0.,1.))
		image.set_pixelv(Vector2i(_realm_pixel(p)),ink)
	journey_mini=ImageTexture.create_from_image(image)
	return journey_mini

func draw_mini(v:Dictionary):
	var field=host.field
	var x=1310
	var y=81
	var l=x+16
	var t=y+13
	var origin=Vector2(l,t)
	var selected=host.walking if host.walking!="" else host.current_target()
	var loc:Vector2
	var aim:Vector2
	var line:=PackedVector2Array()
	var lane:String=field.world.lane_name(field.point)
	var enroute:bool=not lane.is_empty() or field.world.district(field.point)!=v.map
	panel(x,y,256,210)
	if enroute:
		var map_texture:=_realm_silhouette()
		var ratio:=Vector2(224.,154.)/map_texture.get_size()
		draw_texture_rect(map_texture,Rect2(origin,Vector2(224.,154.)),false)
		loc=origin+_realm_pixel(field.point)*ratio
		aim=origin+_realm_pixel(field.address(selected,v.map))*ratio
		line.append(loc)
		for pos in field.way:line.append(origin+_realm_pixel(pos)*ratio)
	else:
		prepare_map(v)
		var m=host.atlas[v.map-1]
		var colors=[Color.TRANSPARENT,Color("286259"),Color("548374"),Color("b08a46")]
		for row in map_rows:
			box(l+row[0],t+row[1],row[2],7,colors[row[3]])
			rule(l+row[0],t+row[1],row[2],Color("d1dfaa21"))
		for stairs in map_stairs:
			var a=origin+map_cell(stairs[0])
			var b=origin+map_cell(stairs[1])
			draw_line(a,b,Color("372c1e"),5)
			draw_dashed_line(a,b,BRASS,4,1.75,true)
		for k in m.points:
			if k==selected:continue
			var mark=origin+map_cell(m.points[k].cell)
			diamond(mark.x,mark.y,3.6,Color("193635"))
			if host.can_route(k):diamond(mark.x,mark.y,3.5,Color("9affdf"))
			else:diamond(mark.x,mark.y,2.15,CREAM)
		var player:Vector3=field.local_point()
		loc=origin+(Vector2(player.x/3.+.5,player.z/3.+.5)*7.).clamp(Vector2.ZERO,Vector2(224.,154.))
		aim=origin+map_cell(m.points[selected].cell)
		line.append(loc)
		for global_point in field.way:
			var waypoint=global_point-field.offset()
			if waypoint.x < -1. or waypoint.z < -1. or waypoint.x>94. or waypoint.z>67.:break
			line.append(origin+Vector2(waypoint.x/3.+.5,waypoint.z/3.+.5)*7.)
	if line.size()>1:
		draw_polyline(line,Color("32301e"),4,true)
		draw_polyline(line,BRASS,2,true)
	diamond(aim.x,aim.y,10,Color("372c1e"))
	diamond(aim.x,aim.y,8,BRASS)
	draw_circle(loc,5.9,Color("0a252d"),true,-1,true)
	draw_circle(loc,4.0,Color("adfff2"),true,-1,true)
	rule(l,y+172,224,palette.edge)
	diamond(l+8,y+190,7,palette.title)
	diamond(l+8,y+190,5,BRASS)
	word(l+22,y+197,lane if not lane.is_empty() else host.point_label(selected),18,palette.title,149)
	word(l+169,y+197,"N 全图" if enroute else ("G 寻路" if host.walking=="" else "在途"),17,palette.jade,55,null,HORIZONTAL_ALIGNMENT_RIGHT)
	hit(Rect2(x,y,256,210),"world" if enroute else "warp")

# 卷轴底图只在切换地界时绘制一次。两种视图共用下方的实时地标、可达性和命令。
func prepare_overview() -> void:
	if not scroll_view:
		scroll_view=SubViewport.new()
		scroll_view.disable_3d=true
		scroll_view.size=Vector2i(2400,1350)
		scroll_view.render_target_update_mode=SubViewport.UPDATE_DISABLED
		add_child(scroll_view)
		scroll_map=ScrollMap.new()
		scroll_map.scale=Vector2.ONE*1.5
		scroll_view.add_child(scroll_map)
	scroll_map.prepare(host.field.terrain,host.field.world)

func map_position(p:Vector3) -> Vector2:
	if host.live_map:
		return host.field.stage.cam.unproject_position(p+host.field.offset()+Vector3.UP*.76)
	return scroll_map.project(p)

func _draw_stations(points:Dictionary,target:String,exits:Dictionary):
	var field=host.field
	var here:=map_position(field.local_point())
	var journey=PackedVector2Array([here])
	for waypoint in field.way:
		var local=waypoint-field.offset()
		if local.x < -1. or local.z < -1. or local.x>94. or local.z>67.:break
		journey.append(map_position(local))
	if journey.size()>1:
		draw_polyline(journey,Color("163732"),7.,true)
		draw_polyline(journey,BRASS,3.35,true)
	var near_pin=false
	for k in points:
		var pt=map_position(field.terrain.target(k))
		var cmd="route:"+k
		var active=host.can_route(k)
		var mark=k==target
		var hovered=active and hot==cmd
		var r=14. if mark or hovered else 11.5
		var bg=Color("1d7663") if active else Color("5e5037")
		if host.live_map and not active:bg=Color("303c37")
		if mark:bg=Color("a63c24")
		if hovered:bg=Color("107467")
		if exits.has(k):
			diamond(pt.x,pt.y,22.,Color("66361b"))
			diamond(pt.x,pt.y,20.,BRASS)
		if mark or hovered:
			draw_circle(pt,r+5.,Color("66481aec"),true,-1,true)
			draw_circle(pt,r+4.,BRASS,true,-1,true)
		draw_circle(pt+Vector2(0.,1.5),r+1.5,Color("172e3171"),true,-1,true)
		draw_circle(pt,r,bg,true,-1,true)
		draw_circle(pt,r,Color("faeac0"),false,1.6,true)
		word(pt.x-12,pt.y+6.2,k,17,CREAM,24,heavy,HORIZONTAL_ALIGNMENT_CENTER)
		if active:hit(Rect2(pt-Vector2(16,16),Vector2(32,32)),cmd)
		if here.distance_to(pt)<22.: near_pin=true
	# 同一地标上的玩家用青色指针标在正上方，保留原点字母。
	if near_pin:here.y-=22.
	var arrow:=PackedVector2Array([here+Vector2(0,6),here+Vector2(-9,-8),here+Vector2(9,-8),here+Vector2(0,6)])
	draw_polyline(arrow,Color("103f40"),5.,true)
	draw_colored_polygon(arrow.slice(0,3),Color("66ffe4"))
	draw_polyline(arrow,Color("fffde1"),1.,true)

func _scroll_rim():
	for side in [21.,1266.]:
		box(side-6,14,13,868,Color("5a4131"))
		box(side-4,14,3,868,Color("b68c4f"))
		box(side+1,14,3,868,Color("936940"))
		for h in [15.,871.]:
			box(side-8,h,17,12,Color("3e3425"))
			box(side-8,h+3.,17,1.8,Color("dcbe7d"))
	draw_rect(Rect2(33,29,1221,839),Color("9f7e50"),false,1.3,true)
	draw_rect(Rect2(37,33,1213,831),Color("b990555e"),false,1.,true)
	for side in [38.,1249.]:
		var d=1. if side<100 else -1.
		for h in [34.,863.]:
			var dy=1. if h<100 else -1.
			var a=Vector2(side,h)
			var u=Vector2(32*d,0.)
			var v=Vector2(0.,32.*dy)
			draw_polyline(PackedVector2Array([a+u,a+u+.32*v,a+.32*u+.32*v,a+.32*u+v,a+v]),Color("997342"),2.,true)

func draw_overview(v:Dictionary):
	var points=host.atlas[v.map-1].points
	var target=host.walking if host.walking!="" else host.current_target()
	if not host.live_map:
		palette=DAY
		draw_texture_rect(scroll_view.get_texture(),Rect2(0,0,1600,900),false)
		_scroll_rim()
	else:
		wash(0,0,1600,143,palette.paper,Color(palette.paper,0.),true)
		box(0,808,1600,92,palette.paper)
		draw_rect(Rect2(23,25,1250,850),palette.corner,false,1.4,true)
	var vermilion=Color("9c3824")
	box(63,54,38,57,vermilion)
	draw_rect(Rect2(66,57,32,51),Color("f8dbac"),false,1.1,true)
	word(65,78,"卷",19,CREAM,34,serif,HORIZONTAL_ALIGNMENT_CENTER)
	word(65,101,["一","二","三","四","五","六"][v.map-1],19,CREAM,34,serif,HORIZONTAL_ALIGNMENT_CENTER)
	word(120,96,host.MAPS[v.map-1],43,palette.title,294,serif)
	var start=147+tw(host.MAPS[v.map-1],43,serif)
	var goal=str(v.get("goal","")) if v.get("goal","")!="" else str(v.title)
	fit_word(start,91,goal,23,palette.text,883-start,regular,17)
	rule(60,125,1166,palette.edge)
	badge(892,61,"mapstyle","M  卷轴图" if host.live_map else "M  实景俯看",160)
	badge(1070,61,"bird","B  返回近景",155)
	var exits:=Passages.signposts(v.map)
	_draw_stations(points,target,exits)
	panel(1293,25,281,850,palette.paper)
	word(1315,74,"地　标",30,palette.title,150,serif)
	var north:=Vector2(1530,59)
	draw_colored_polygon(PackedVector2Array([north+Vector2(0,-12),north+Vector2(-7,9),north+Vector2(0,5),north+Vector2(7,9)]),palette.title)
	word(1477,70,"北",20,palette.muted,36,null,HORIZONTAL_ALIGNMENT_RIGHT)
	rule(1314,94,236)
	var i=0
	for k in points:
		var y=103+i*mini(44,int(666./points.size()))
		var key="route:"+k
		var current=k==target
		var active=host.can_route(k)
		var lit=active and hot==key
		var tone=palette.jade if active else palette.muted
		if lit or current:
			wash(1307,y,252,mini(40,int(666./points.size())-1),palette.selected,palette.selected_end)
			tone=CREAM
		if active:
			hit(Rect2(1307,y,252,mini(40,int(666./points.size())-1)),key)
			diamond(1320,y+20,4.5,tone)
		word(1330,y+27,k,20,tone,24,heavy,HORIZONTAL_ALIGNMENT_CENTER)
		if exits.has(k):
			var arrow:String="→"+exits[k]
			var w=tw(arrow,15,regular)
			fit_word(1358,y+26,points[k].label,18,tone,173-w,regular,13)
			word(1538-w,y+26,arrow,15,CREAM if (lit or current) else palette.hint,w+3)
		else:word(1367,y+27,points[k].label,20,tone,163)
		if active and not exits.has(k):word(1530,y+27,"›",26,tone)
		i+=1
	rule(1314,780,236)
	word(1318,815,"点选高亮地标寻路",20,palette.jade,235)
	word(1318,847,"N 打开宗门舆图" if host.tour.active else "抵达后按 E 确认行动",18,palette.muted,237)
	var info="前往  "+host.point_label(target)
	if host.tour.active and host.tour.leg=="":info="附近  "+host.point_label(target)
	if host.walking!="":info="赶往  "+host.point_label(host.walking)
	elif host.field.near(target):info="已到  "+host.point_label(target)
	rule(60,808,1166,palette.edge)
	diamond(77,835,7,vermilion)
	word(96,842,info,21,palette.title,420)
	word(531,842,"N 宗门全图　　B / Esc 返回" if host.tour.active else "WASD 移动　　G 前往目标　　B / Esc 返回",20,palette.text,690,null,HORIZONTAL_ALIGNMENT_RIGHT)

func draw_goal(v:Dictionary):
	var goal=str(v.get("goal","")) if v.get("goal","")!="" else str(v.title)
	var status=str(v.get("status",""))
	var w=clampf(maxf(tw(goal,24),tw(status,19))+58.,512.,849.)
	var h=137 if status!="" else 103
	var curr=int(host.run.s.VAR_SUSPICION)
	var color=palette.alert if curr>80 else (palette.title if curr>50 else palette.jade)
	var right=28+w
	panel(28,26,w,h)
	box(47,40,79,32,Color("ae4830"))
	word(47,64,v.act,21,CREAM,79,serif,HORIZONTAL_ALIGNMENT_CENTER)
	word(142,65,host.MAPS[v.map-1],25,palette.title,180,serif)
	word(right-213,63,"疑心 · "+("重查" if curr>80 else ("留意" if curr>50 else "照常")),18,color)
	box(right-111,53,90,6,palette.track)
	box(right-111,53,90*float(curr)/100,6,color)
	for limit in [.51,.81]:box(right-111+90*limit,51,1.5,10,palette.edge)
	diamond(55,99,6,palette.title)
	fit_word(73,108,goal,24,palette.text,w-58,regular,18)
	if status!="":fit_word(74,142,status,19,palette.jade,w-61)
	hit(Rect2(28,26,w,h),"details")
	if not v.remote:
		badge(1080,26,"world","N  宗门图",132)
		badge(1222,26,"bird","B  俯看",105)
	badge(1337,26,"book","Tab  药簿",112)
	badge(1459,26,"pause","Esc  暂停",107)
	if not v.remote and not host.large():draw_mini(v)
	if host.theatre>0 and not host.low_motion:
		var c=clampf(host.theatre*1.5,0,1)
		var title=str(v.act)+"   ·   "+str(host.MAPS[v.map-1])
		wash(533,193,267,70,Color(.06,.28,.29,0),Color(.06,.28,.29,.88*c))
		wash(800,193,267,70,Color(.06,.28,.29,.88*c),Color(.06,.28,.29,0))
		word(574,241,title,34,Color(CREAM,c),452,serif,HORIZONTAL_ALIGNMENT_CENTER)

func draw_play():
	if host.tour.talking:return
	if host.tour.active:
		if host.browse:draw_overview({"map":host.field.map_number,"goal":"点选院内地标","title":"游历"})
		return
	var v=host.run.v
	if host.browse:
		draw_overview(v)
		return
	if host.board_active:
		box(0,0,1600,900,Color("48715e4f") if daylight else Color("132a415d"))
	else:
		draw_goal(v)
	box(0,866,1600,34,palette.paper)
	draw_dialog(v)
	draw_actions(v,host.large())
	if Input.is_key_pressed(KEY_V):
		var s=host.run.s
		var see="怀疑 %d / 100   ·   信任 %d   ·   因果 %d / 3"%[s.VAR_SUSPICION,s.VAR_TRUST_GU,s.VAR_KARMA_TAN]
		# Keep the readout clear of the board, notes, and stale mouse targets.
		box(28,866,550,34,palette.paper)
		word(46,891,see,20,palette.title,510)

func draw_dialog(v:Dictionary):
	var p=host.pager
	var many=text_pages.size()>1
	var who=str(v.get("speaker",""))
	var q=portrait(who)
	var ls=text_pages[p] if p<text_pages.size() else []
	# A short narration leaves the foreground clear. Board and portrait frames
	# stay fixed so choosing a response never shifts the grid or speaker.
	var top=651.
	if not host.board_active and q<0 and not many:top+=minf(2,4-ls.size())*34
	var h=857.-top
	panel(27,top,990,h)
	if q>=0:
		var r=Rect2(38,top+10,179,h-20)
		face(q,r,Color("ade4c8") if "傀" in who else Color.WHITE)
		draw_rect(r.grow(3),Color("a08858"),false,1)
	var left=art_left
	if who=="":who=str(v.title)
	var end=777. if many else 985.
	var name_width=minf(322,tw(who,31,serif)) if who!=v.title else end-left
	fit_word(left,top+40,who,31,palette.title,name_width+1,serif,22)
	if who!=v.title:
		var mark=left+name_width+22
		diamond(mark,top+31,3.7,palette.edge)
		fit_word(mark+18,top+38,v.title,19,palette.jade,end-mark-18,regular,16)
	if many:
		if p>0:
			word(795,top+37,"‹ 上页",18,palette.title)
			hit(Rect2(783,top+4,77,45),"prevtext")
		word(852,top+37,"%d / %d"%[p+1,text_pages.size()],18,palette.jade,69,null,HORIZONTAL_ALIGNMENT_CENTER)
		if p<text_pages.size()-1:
			word(927,top+37,"下页 ›",18,palette.title)
			hit(Rect2(920,top+4,80,45),"flip")
	rule(left,top+54,984-left,palette.edge)
	diamond(986,top+54,3.8,palette.title)
	for i in ls.size():word(left,top+88+i*34,ls[i],25,palette.text,989-left)
	var text_box=Rect2(33,top+59,974,h-64)
	if p<text_pages.size()-1:hit(text_box,"flip")
	elif host.items.size()==1 and not host.items[0].get("disabled",false) and host.items[0].label in ["继续","接着看","下一句","听下去"]:hit(text_box,"select:0")
	if not host.board_active and host.run.s.note!="":
		var full=str(host.run.s.note)
		var width=clampf(tw(full,20)+53,214.,984.)
		wash(29,top-55,width,44,palette.paper,palette.panel)
		box(29,top-55,3,44,palette.jade)
		fit_word(50,top-26,full,20,palette.jade,width-35.,regular,16)
	if not Input.is_key_pressed(KEY_V):
		word(36,890,"Tab 药簿　 L 重读　 V 数值　 I 行动详情　 Esc 暂停",17,palette.muted,528)
		hit(Rect2(263,866,130,34),"details")
	var hint="WASD 移动　Shift 跑步　G 寻路　B 俯看"
	if host.board_active:
		var keys=v.get("keys",{})
		hint="点击亮格　"+("方向键走格" if not keys.is_empty() else "WASD 选格") if host.board.has_choices() else "右侧选项　Enter 确认"
		if keys.has("wait"):hint+="　空格等待"
		hint+="　Z / X 选项"
	elif v.remote:hint="↑ ↓ 选择　Enter 确认　P 上一页"
	word(568,890,hint,17,palette.muted,445,null,HORIZONTAL_ALIGNMENT_RIGHT)

func draw_board_goal(v:Dictionary,top:float):
	var x=1035.
	hit(Rect2(x+19,top+56,496,162),"details")
	word(x+25,top+43,v.act+"   /   "+host.MAPS[v.map-1],23,palette.title,255,serif)
	badge(1321,top+12,"book","Tab  药簿",112)
	badge(1441,top+12,"pause","Esc  暂停",106)
	var cursor=top+86
	for i in mini(2,goals.size()):
		word(x+26,cursor,goals[i],20,palette.text,484)
		cursor+=26
	cursor+=8
	for i in mini(3,stat.size()):
		word(x+26,cursor,stat[i],18,palette.jade,484)
		cursor+=23
	if host.toast_time>0 or host.run.s.note!="":
		var tip=host.toast if host.toast_time>0 else str(host.run.s.note)
		fit_word(x+26,top+218,tip,18,palette.hint,483,regular,15)
	rule(x+23,top+232,487)

func draw_vitals(v:Dictionary,y:float):
	# Only the three blood-chamber fights have 100-point meters. The text
	# above remains the source of status effects and turn-specific rules.
	if v.act!="第四幕" or v.map!=6:return
	var state=host.run.s
	var b=state.local.get("b",{})
	var rows=[]
	match state.local.get("mode",""):
		"pool":
			rows=[["三师弟",b.hp,palette.title,b.steps],["铁铆",b.iron,palette.alert,-1]]
		"duel":
			rows=[["三师弟",b.hp,palette.title,b.steps]]
			if state.FLAG_ROUTE_ALLY:rows.append(["顾嘉诚",b.gu_hp,palette.jade,b.gu_steps if b.gu_hp>0 else 0])
			rows.append(["唐明伟",b.boss,palette.alert,-1])
		"mind":
			rows=[["心神",b.heart,palette.jade,b.steps]]
	for i in rows.size():
		var row=rows[i]
		var base=y-(rows.size()-1-i)*38
		word(1062,base,row[0],20,row[2],89,serif)
		box(1148,base-11,192,7,palette.track)
		box(1148,base-11,192*clampf(row[1]/100.,0.,1.),7,row[2])
		word(1346,base,row[1],18,palette.text,46,null,HORIZONTAL_ALIGNMENT_RIGHT)
		if row[3]>=0:
			word(1424,base,"步",18,palette.muted)
			for j in 4:diamond(1460+j*23,base-8,6,row[2] if j<row[3] else palette.edge,j<row[3])

func draw_actions(v:Dictionary,expanded:bool):
	var x=1035.
	var w=534.
	var items=host.items
	var capacity=host.limit()
	var paging=items.size()>capacity
	var remain=host.pager<text_pages.size()-1
	var bh=46. if expanded else 45.
	var count=1 if remain else mini(capacity,items.size())
	var tip_h=98. if expanded else 57.
	var header=243. if host.board_active else 53.
	var h=839. if host.board_active else header+maxf(53,bh*count)+tip_h+14.
	var top=857.-h
	var start=top+header
	panel(x,top,w,h)
	if host.board_active:
		draw_board_goal(v,top)
		if count<=7:draw_vitals(v,top+h-160)
		var preview=not remain and not host.focused_board and host.focus<items.size()
		host.board.preview_action(items[host.focus].id if preview else "")
	else:
		var tag="当下可做"
		if not v.remote:
			var target=host.current_target()
			tag=("已到  " if host.field.near(target) else "前往  ")+host.point_label(target)
		if host.walking!="":tag="赶往  "+host.point_label(host.walking)+"…"
		diamond(x+33,top+28,5,palette.title)
		word(x+51,top+36,tag,21,palette.title,290)
	if remain:
		box(x+19,start,w-38,51,palette.selected)
		word(x+40,start+35,"继续阅读　　　Enter  ›",22,CREAM)
		hit(Rect2(x+18,start,w-36,51),"flip")
	else:
		for i in range(host.first,mini(items.size(),host.first+capacity)):
			var a=items[i]
			var active=i==host.focus and not host.focused_board
			var y=start+bh*(i-host.first)
			var key="select:"+str(i)
			var disabled=a.get("disabled",false)
			var c=palette.disabled if disabled else palette.text
			if active:
				wash(x+16,y,w-32,bh-3,palette.selected,palette.selected_end)
				box(x+16,y,3,bh-3,BRASS)
				diamond(x+w-36,y+bh*.46,4,BRASS)
				c=Color("c0cdbe") if disabled else CREAM
			else:rule(x+24,y+bh-3,w-48,palette.line)
			word(x+26,y+bh*.65,str((1+i-host.first)%10),18,BRASS if active else palette.muted,28,null,HORIZONTAL_ALIGNMENT_CENTER)
			var lab=str(a.label)
			if not host.can_act(a) and not disabled:lab="› "+lab
			fit_word(x+61,y+bh*.67,lab,22,c,w-104,regular,16)
			if host.board_active and tw(lab,22)<w-208:
				var coord=host.board.action_coord(a.id)
				if coord!="" and not lab.contains(coord):
					word(x+w-143,y+bh*.65,coord,18,CREAM if active else palette.jade,92,null,HORIZONTAL_ALIGNMENT_RIGHT)
			hit(Rect2(x+14,y,w-28,bh-3),key)
	if paging and not remain:
		var right=top+36 if not host.board_active else start+bh*capacity+32
		word(x+351,right,"‹",25,palette.title)
		word(x+371,right,"%d–%d / %d"%[host.first+1,mini(host.first+capacity,items.size()),items.size()],17,palette.title,105,null,HORIZONTAL_ALIGNMENT_CENTER)
		word(x+484,right,"›",25,palette.title)
		hit(Rect2(x+327,right-29,58,39),"scroll:-1")
		hit(Rect2(x+462,right-29,56,39),"scroll:1")
	var tip=host.hover_tip
	if tip=="" and host.focus<items.size():
		var cur=items[host.focus]
		tip=str(cur.get("tip",""))
		if not host.can_act(cur) and not cur.get("disabled",false):
			tip="点选寻路，抵达后再确认。 "+tip
	if remain:tip="读完本段后选择行动。"
	if tip=="" and host.board_active:
		tip="点亮格或选择指令，Z / X 切换选项。" if host.board.has_choices() else "按 Enter 执行选中指令。"
	if tip=="":tip="↑ ↓ 选择　　Enter 确认　　数字键直接选择"
	if tip!=last_tip:
		last_tip=tip
		hint_lines=line_breaks(tip,18,481)
	var ty=top+h-tip_h
	for i in mini(4 if expanded else 2,hint_lines.size()):word(x+26,ty+18+i*22,hint_lines[i],18,palette.jade,484)
	if host.board_active:
		word(x+26,top+h-115,"疑心  %d / 100   ·   I 行动详情"%host.run.s.VAR_SUSPICION,18,palette.title,293)
		hit(Rect2(x+20,top+h-142,292,38),"details")
	if paging:word(1052,890,"Q / R 或滚轮翻组　　数字键直接选本组行动",17,palette.muted,514)

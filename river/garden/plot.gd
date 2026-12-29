extends RefCounted
## Each save slot owns a perennial terrace. A dry spell pauses growth without killing crops.
const Art=preload("res://river/garden/terrace.gd")
const HERBS=["白芷","朱果","照夜兰","金穗"]
const DAYS=[1,2,2,3]
const COLORS=[Color("fff5cd"),Color("ffab73"),Color("a3dee9"),Color("ffda75")]
const REQUESTS=[[0,1,6],[1,2,8],[0,2,7],[0,3,9],[1,3,10],[2,3,10]]
const KEYS=[KEY_Q,KEY_R,KEY_C,KEY_Z,KEY_V]
const CLOSE=Rect2(1121,38,113,42)
const GREEN=Color("b9edbd")
const TEAL=Color("234541")
const NIGHT=Color("122a2e")
const PALE=Color("e8ebce")
const STONE=Color("b2c4ae")
const GOLD=Color("ffda88")
var art=Art.new()
var g
var p
var data={}
var focus=0
var seed_id=0
var hint=""
var timer=0.
var time=0.
var spark=-1
var shine=0.
var hover=-1
var rain_fx=0.

func setup(host):
	g=host
	p=g.panel

func blank():
	return {"id":-1,"age":0,"wet":false,"pair":false}

func plant(id,days=0,wet=true):
	return {"id":id,"age":days,"wet":wet,"pair":false}

func fresh():
	var beds=[]
	for i in 12:beds.append(blank())
	beds[0]=plant(0,1,false)
	beds[1]=plant(1,2,false)
	beds[3]=plant(2,1,false)
	beds[4]=plant(0,0,false)
	beds[6]=plant(1,1,true)
	beds[7]=plant(3,1,true)
	return {"day":1,"gathered":false,"seeds":[3,3,2,2],"crop":[0,0,0,0],"picked":0,
		"orders":0,"brewed":0,"beds":beds}

func number(value,low,high):
	if (value is float or value is int) and is_finite(float(value)):
		return clampi(int(value),low,high)
	return low

func restore(saved):
	if not saved is Dictionary or saved.is_empty():return fresh()
	var s=fresh()
	for key in ["day","picked","orders","brewed"]:
		s[key]=number(saved.get(key,0),1 if key=="day" else 0,99999999)
	s.gathered=saved.get("gathered",false) is bool and saved.gathered
	for key in ["seeds","crop"]:
		var values=saved.get(key)
		if not values is Array or values.size()!=4:continue
		for i in 4:s[key][i]=number(values[i],0,99999999)
	var beds=saved.get("beds")
	for i in 12:
		s.beds[i]=blank()
		if not beds is Array or i>=beds.size() or not beds[i] is Dictionary:continue
		var row=beds[i]
		var id=number(row.get("id",-1),-1,3)
		if id<0:continue
		s.beds[i]=plant(id,number(row.get("age",0),0,DAYS[id]),row.get("wet",false) is bool and row.get("wet",false))
		s.beds[i].pair=row.get("pair",false) is bool and row.get("pair",false)
	return s

func open():
	art.prepare()
	data=restore(g.voyage.state.get("garden",{}))
	g.voyage.state.garden=data
	time=0.
	seed_id=0
	hover=-1
	shine=0.
	rain_fx=0.
	focus=0
	for i in 12:
		if ready(i):focus=i;break
	say("金星标出成熟药草。收下白芷和朱果，可按 Z 合药。" if not data.picked else help_text())

func unlocked(i):
	return i<8 or data.picked>=4

func ready(i):
	var row=data.beds[i]
	return row.id>=0 and row.age>=DAYS[row.id]

func rain():
	return data.day%4==0

func say(text):
	hint=text
	timer=4.2

func commit(text,sound="leaves",index=-1):
	if index>=0:
		spark=index
		shine=.7
	g.mix.fx(sound)
	g.save()
	say(text if not g.save_error else "进度未写入，请检查磁盘空间，再试一次保存。")

func neighbours(i):
	for off in [-4,4,-1,1]:
		var j=i+off
		if j<0 or j>=12 or not unlocked(j):continue
		if abs(off)==1 and (i/4)!=(j/4):continue
		if data.beds[j].id>=0 and data.beds[j].id!=data.beds[i].id:return true
	return false

func tend():
	var i=focus
	var bed=data.beds[i]
	if not unlocked(i):say("再收成 %d 次，新田就能开垦。"%(4-data.picked));return
	if ready(i):
		var id=bed.id
		var amount=2 if bed.pair else 1
		data.seeds[id]+=1
		data.crop[id]+=amount
		data.picked+=1
		data.beds[i]=blank()
		g.voyage.state.cash+=1
		var message="收获 %s × %d　种子 +1　铜钱 +1"%[HERBS[id],amount]
		if bed.pair:message="伴生丰收　"+message
		if data.picked==4:message+="　新开四畦！"
		commit(message,"chime",i)
	elif bed.id<0:
		if data.seeds[seed_id]<=0:say("这味种子用完了。按 C 采种，或收获同种药草。");return
		data.seeds[seed_id]-=1
		data.beds[i]=plant(seed_id)
		commit("种下%s，已浇水。还需 %d 日成熟。"%[HERBS[seed_id],DAYS[seed_id]],"leaves",i)
	elif bed.wet or rain():say("土壤湿润，按 R 过一日就能生长。")
	else:
		bed.wet=true
		rain_fx=.65
		commit("浇透了%s，按 R 过一日。"%HERBS[bed.id],"plop",i)

func water():
	if rain():say("今日有雨，全圃都能长一日。");return
	var n=0
	for i in 12:
		var row=data.beds[i]
		if unlocked(i) and row.id>=0 and not ready(i) and not row.wet:
			row.wet=true
			n+=1
	if n==0:say("已无干苗，按 R 到次日。");return
	rain_fx=1.
	commit("溪水浇透 %d 畦，按 R 到次日。"%n,"plop")

func tomorrow():
	var grown=0
	var harvest=0
	var dry=0
	for i in 12:
		var row=data.beds[i]
		if not unlocked(i) or row.id<0 or ready(i):continue
		if not row.wet and not rain():
			dry+=1
			continue
		row.age+=1
		row.wet=false
		grown+=1
		if ready(i):
			row.pair=neighbours(i)
			harvest+=1
	data.day+=1
	data.gathered=false
	var msg="长势见好 %d 畦　新熟 %d 畦"%[grown,harvest]
	if dry:msg+="　缺水停长 %d 畦"%dry
	if rain():msg+="　春雨浇全圃"
	commit(msg,"bell")

func forage():
	if data.gathered:say("今天已经采过种了，明天再去。");return
	data.seeds[seed_id]+=2
	data.gathered=true
	commit("沿溪采得%s种子 × 2，明天还可以去。"%HERBS[seed_id])

func brew():
	if g.voyage.state.potions>=9:say("药囊已满，原料留着下一炉用。");return
	if data.crop[0]<1 or data.crop[1]<1:say("合药需要白芷与朱果各一份。");return
	data.crop[0]-=1
	data.crop[1]-=1
	data.brewed+=1
	g.voyage.state.potions+=1
	commit("白芷与朱果合成药散 × 1　·　已收入行囊","jade")

func request():
	return REQUESTS[data.orders%REQUESTS.size()]

func deliver():
	var req=request()
	if data.crop[req[0]]<1 or data.crop[req[1]]<1:
		say("药铺求购%s和%s，各一份。"%[HERBS[req[0]],HERBS[req[1]]])
		return
	data.crop[req[0]]-=1
	data.crop[req[1]]-=1
	data.orders+=1
	g.voyage.state.cash+=req[2]
	commit("药铺收货　铜钱 +%d　·　下张订单已送到"%req[2],"chime")

func help_text():
	if data.day%4==3:return "明日有雨。雨天免浇水，过夜后整圃生长。"
	if data.picked<4:return "再收获 %d 畦可开垦新田。成熟时紧邻不同品种，收成翻倍。"%(4-data.picked)
	return "相邻异种，成熟时收成翻倍。干苗暂停生长，不会枯萎。"

func keyboard(code):
	match code:
		KEY_B,KEY_ESCAPE:g.set_mode("walk");return
		KEY_LEFT,KEY_A:focus=focus/4*4+posmod(focus-1,4)
		KEY_RIGHT,KEY_D:focus=focus/4*4+posmod(focus+1,4)
		KEY_UP,KEY_W:focus=posmod(focus-4,12)
		KEY_DOWN,KEY_S:focus=posmod(focus+4,12)
		KEY_1,KEY_2,KEY_3,KEY_4:seed_id=code-KEY_1
		KEY_E,KEY_SPACE,KEY_ENTER,KEY_KP_ENTER:tend();return
		KEY_Q:water();return
		KEY_R:tomorrow();return
		KEY_C:forage();return
		KEY_Z:brew();return
		KEY_V:deliver();return
		_:return
	hover=-1
	timer=0.

func cell(i):
	return Rect2(38+i%4*188,186+i/4*120,172,104)

func row_rect(i):
	return Rect2(852,170+59*i,374,54)

func button(i):
	if i==3 or i==4:return Rect2(853,427+(i-3)*80,372,69)
	return Rect2(42+247*i,584,231,53)

func mouse(pos,pressed):
	hover=-1
	for i in 12:
		if cell(i).has_point(pos):
			hover=i
			if pressed:
				focus=i
				tend()
			return
	if not pressed:return
	if CLOSE.has_point(pos):keyboard(KEY_ESCAPE);return
	for i in 4:
		if row_rect(i).has_point(pos):keyboard(KEY_1+i);return
	for i in 5:
		if button(i).has_point(pos):keyboard(KEYS[i]);return

func tick(dt):
	time+=dt
	timer=maxf(0.,timer-dt)
	shine=maxf(0.,shine-dt)
	rain_fx=maxf(0.,rain_fx-dt)

func label(text,x,y,size,color,width,center=true):
	p.label(text,x,y,size,color,width,center,p.ui)

func quad(x,y,w,h,c):
	g.draw_rect(Rect2(roundf(x),roundf(y),w,h),c)

func glow(i):
	var r=cell(i)
	if i==focus or i==hover:
		var edge=GOLD if i==focus else GREEN
		for x in [r.position.x-4,r.end.x-16]:
			for y in [r.position.y-4,r.end.y-16]:
				quad(x,y if y<r.position.y else y+16,20,4,edge)
				quad(x if x<r.position.x else x+16,y,4,20,edge)
	if shine>0 and i==spark:
		for j in 9:
			var a=j*2.4
			var d=(.7-shine)*68.
			var at=r.get_center()+Vector2(cos(a)*d,sin(a)*d-32-d)
			p.diamond(at,5*shine+1.,Color(GOLD,shine/.7))

func draw_bed(i):
	var r=cell(i)
	var c=r.get_center()
	var bed=data.beds[i]
	var wet=bed.wet or rain()
	if not unlocked(i):
		p.pad(r.grow(-5),Color("31523292"),12)
		for j in 11:
			var x=c.x+(j*27)%129-62
			var y=c.y+(j*17)%52-28
			quad(x,y,4,13,Color("98b752"))
			quad(x+4,y+4,4,6,Color("bdd260"))
			if j%3:quad(x,y-3,6,5,Color("f6c578"))
		p.pad(Rect2(c.x-64,c.y-15,128,33),Color("1f392ee8"),6)
		label("开垦　%d / 4"%data.picked,c.x-63,c.y+8,17,PALE,126)
		return
	g.draw_texture_rect(art.plots[int(wet)],r,false)
	if bed.id<0:
		quad(c.x-10,c.y-2,20,4,Color("ffdd9495"))
		quad(c.x-2,c.y-10,4,20,Color("ffdd9495"))
		return
	var mature=ready(i)
	var phase=2 if mature else 1 if bed.age>0 else 0
	var sway=roundi(sin(time*2+i)*1.6)*2
	quad(c.x-48,c.y+6,96,10,Color("4328299a"))
	for side in [-1,1,0]:
		var side_y=-13 if side else -2
		var size=80 if side else 98
		g.draw_texture_rect(art.plants[bed.id*3+phase],Rect2(c.x+side*37-size*.5+sway,c.y+26-size+side_y,size,size),false)
	var status=("丰收 ×2" if bed.pair else "可采") if mature else (("已浇" if wet else "待浇")+" · %d日"%(DAYS[bed.id]-bed.age))
	p.pad(Rect2(c.x-60,c.y+14,120,30),Color("193532ee") if mature or wet else Color("602e22ed"),5)
	label(status,c.x-59,c.y+36,17,GOLD if mature else GREEN if wet else Color("ffc699"),118)
	if mature:
		var yy=c.y-55+sin(time*3+i)*4.
		var xx=c.x+52
		p.diamond(Vector2(xx,yy),11,Color("bc6c2c"))
		p.diamond(Vector2(xx,yy),8,Color("ffda5f"))
		quad(xx-2,yy-13,4,26,Color("fff7c2"))
		quad(xx-10,yy-2,20,4,Color("fff7c2"))

func details():
	p.frame(Rect2(824,19,430,681),Color("12292c"),Color("bf9959"))
	p.label("药  篓",853,77,37,GOLD,143,false,p.title)
	p.pad(CLOSE,TEAL,6)
	label("B　返回",1121,66,18,PALE,113)
	label("铜钱  %d"%g.voyage.state.cash,854,118,21,GOLD,161,false)
	label("药散  %d / 9"%g.voyage.state.potions,1040,118,21,GREEN,170)
	p.rule(856,131,363,Color("826140"))
	for x in [[856,188,"种 苗"],[1044,61,"生长期"],[1110,55,"种子"],[1164,55,"药材"]]:
		label(x[2],x[0],160,16,STONE,x[1])
	for i in 4:
		var r=row_rect(i)
		var y=r.position.y
		var active=i==seed_id
		p.pad(r,Color("496b50") if active else Color("203b3b"),6)
		if active:quad(r.position.x,y+5,4,44,GOLD)
		label(str(i+1),859,y+34,17,GOLD if active else STONE,26)
		g.draw_texture_rect(art.plants[i*3+2],Rect2(880,y-4,56,56),false)
		label(HERBS[i],938,y+35,21,COLORS[i],95,false)
		label("%d日"%DAYS[i],1043,y+34,18,PALE,61)
		label(str(data.seeds[i]),1109,y+35,21,PALE,55)
		label(str(data.crop[i]),1165,y+35,21,GOLD,55)
	var req=request()
	for i in [3,4]:
		var r=button(i)
		var y=r.position.y
		var a=0 if i==3 else req[0]
		var b=1 if i==3 else req[1]
		var ok=data.crop[a] and data.crop[b] and (i==4 or g.voyage.state.potions<9)
		p.pad(r,Color("356b55") if ok else TEAL,7)
		p.badge("Z" if i==3 else "V",868,y+20,30)
		label("合药" if i==3 else "交货",916,y+29,21,GOLD,90,false)
		label("药散 +1" if i==3 else "铜钱 +%d"%req[2],1085,y+28,19,GREEN,125)
		label("%s、%s各一份"%[HERBS[a],HERBS[b]],916,y+55,17,PALE,284,false)
	p.rule(857,596,360,Color("886839"))
	label("收获 %d 畦　　 合药 %d 次　　 交货 %d 单"%[data.picked,data.brewed,data.orders],847,631,17,STONE,384)
	label("方向键选地　·　1–4 选种　·　E 照料",847,670,18,GOLD,384)

func draw():
	g.draw_texture_rect(art.landscape,Rect2(0,0,1280,720),false)
	if g.voyage.state.night:quad(0,0,825,610,Color("1f26465a"))
	for i in 12:draw_bed(i)
	for i in 12:glow(i)
	if rain() or rain_fx>0.:
		for i in 75:
			var x=posmod(23+i*237,792)
			var y=fposmod(i*129+time*275.,517.)+20
			quad(x,y,2,10,Color("c1f1f895"))
			quad(x+2,y-6,2,6,Color("c1f1f895"))
	else:
		for i in 16:
			var pt=Vector2(fposmod(i*103+time*11,800.),90+i*21+sin(time*1.8+i)*26)
			p.diamond(pt,2.6,Color("fff29db0"))
	p.pad(Rect2(26,23,316,75),Color("142d2bde"),10)
	p.label("百草圃",46,75,42,GOLD,146,false,p.title)
	label("第 %d 日"%data.day,202,56,21,PALE,119)
	label("春雨 · 免浇" if rain() else "晴好",202,84,16,GREEN,119)
	p.pad(Rect2(39,539,734,37),Color("172e2be9"),6)
	var bed=data.beds[focus]
	var b="还需收成 %d 次，开垦这排药田。"%(4-data.picked)
	if unlocked(focus):
		if bed.id<0:b="空畦　·　E 种下%s并浇水"%HERBS[seed_id]
		elif ready(focus):b=HERBS[bed.id]+"成熟了　·　E 收获药材、种子和铜钱"
		elif bed.wet or rain():b=HERBS[bed.id]+"已饮足水　·　R 前往次日"
		else:b=HERBS[bed.id]+"缺水　·　E 浇此畦　　Q 浇全圃"
	label(b,49,564,19,PALE,714)
	for i in 3:
		var r=button(i)
		p.frame(r,TEAL if i!=1 else Color("744a31"),GOLD if i==1 else Color("aa894f"))
		label(["Q　浇全圃","R　过一日","C　今日已采" if data.gathered else "C　采%s种"%HERBS[seed_id]][i],r.position.x+6,r.position.y+34,20,STONE if i==2 and data.gathered else PALE,219)
	label(hint if timer>0 else help_text(),34,684,19,GOLD if timer>0 else GREEN,743)
	details()

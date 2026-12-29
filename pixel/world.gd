extends RefCounted
const C=preload("res://pixel/chronicle.gd")
const JADE=Color("78f9ce")
const SUN=Color("ffdf79")
const MILK=Color("fff6c9")
const INK=Color("192031")
const ZERO=Vector2.ZERO
const SKYBOX=Rect2(0,0,640,360)
var g
const People=preload("res://xianxia/people.gd")
var items
var title
var peak
var wheel
var off=ZERO
var t=0.
var closeup=false
var base=ZERO
var scale=2.
var talk_partner:=Vector2.INF

var sight_masks={}
var shot_key=[]
var shot_angles=Vector2.ZERO

func setup(game):
	g=game
	items=load("res://pixel/items.png")
	title=load("res://pixel/firstlight.png")
	peak=load("res://pixel/summit.png")
	if ResourceLoader.exists("res://pixel/village_wheel.png"):wheel=load("res://pixel/village_wheel.png")

func box(p,w,h,k):g.draw_rect(Rect2(p.round(),Vector2(w,h)),k)
func pixel(p,k):box(p,1,1,k)
func star(p,k,u=2):
	p=p.round()
	box(p-Vector2(u,0),2*u+1,1,k)
	box(p-Vector2(0,u),1,2*u+1,k)
	box(p-Vector2.ONE,2,2,MILK)

func glow(p,k,r,a=.14):
	for i in range(5,0,-1):
		g.draw_circle(p.round(),roundf(r*i/5.),Color(k,a*(1.-i*.14)))

func trail(p,color,n,r):
	for i in n:
		var u=fposmod(i*.617+t*.57,1.)
		var drift=Vector2(cos(i*7.134+t*1.24)*r*(1.-u*.57),9.-u*r*1.86)
		var q=p+drift
		if i%5==0 and u>.29 and u<.78:star(q,color,1)
		else:box(q,1+i%2,2,Color(color,sin(PI*u)))

func item(id,p,size=40,angle=0.,alpha=1.):
	var area=Rect2((p-Vector2.ONE*size*.5).round(),Vector2.ONE*size)
	if angle!=0.:
		g.draw_set_transform(p.round()*scale,angle,Vector2.ONE*scale)
		area.position=Vector2.ONE*roundf(-size*.5)
	g.draw_texture_rect_region(items,area,Rect2(id*40,0,40,40),Color(1,1,1,alpha))
	if angle!=0.:g.draw_set_transform(ZERO,0.,Vector2.ONE*scale)

func actor(id,p,face=0,cell=-1,hop=0.,alpha=1.,speaker=""):
	var feet=p.round()
	if alpha>.8:
		box(feet-Vector2(12,2),24,4,Color("231a3259"))
		box(feet-Vector2(9,3),18,6,Color("231a3248"))
		box(feet-Vector2(7,1),14,3,Color("231a324d"))
	var slot=4+2*(cell%4) if cell>=0 and cell<16 else 2 if cell==16 else 0
	People.draw(g,id,feet-Vector2(0,roundf(hop)),face,slot,.5,Color(1,1,1,alpha),speaker)

# Static mesh occupancy baked by tools/diorama/bake_dialogue.py. Each 4x4
# ground cell has 64 height bits. Check the view without changing materials.
func blocked_by_set(set_view,world_point:Vector3,eye:Vector3)->bool:
	var zone=set_view.key
	var room=zone-6
	var indoors=room>=0 and room<46
	if indoors:zone=0
	elif zone not in [1,2]:return false
	var width=96 if indoors else 768
	var depth=80 if indoors else 544
	if not sight_masks.has(zone):
		var file="res://diorama/sets/dialogue%d.bin"%zone
		if not FileAccess.file_exists(file):return false
		sight_masks[zone]=FileAccess.get_file_as_bytes(file).decompress(width*depth*8*(46 if indoors else 1),FileAccess.COMPRESSION_DEFLATE)
	var mask:PackedByteArray=sight_masks[zone]
	if mask.is_empty():return false
	var p=world_point/(4.*set_view.S)
	if indoors:p+=Vector3(48,0,40)
	var row_offset=room*depth if indoors else 0
	var ray=(eye-world_point)/(4.*set_view.S)
	var steps=ceili(ray.length()*1.45)
	if steps<3:return false
	var stride=ray/steps
	p+=stride
	for i in range(2,steps):
		p+=stride
		if p.y>=64. or p.x<0. or p.z<0. or p.x>=width or p.z>=depth:break
		if p.y<1.:continue
		var y=int(p.y)
		if mask[((int(p.z)+row_offset)*width+int(p.x))*8+(y>>3)]&(1<<(y&7)):return true
	return false

# Score real sight lines at faces, chests and feet. Resolve once per pair,
# preserving the shot across reply pages and keeping bystanders in place.
func dialogue_angles(set_view,actor,partner,point,span,lift,pitch,spin):
	var key=[set_view.key,actor,partner]
	if key==shot_key:return shot_angles
	shot_key=key
	var best=INF
	var aim=set_view.xyz(point,lift)
	var distance=span*set_view.S*.28125/tan(deg_to_rad(set_view.camera.fov*.5))
	var subjects=[actor,partner]
	if set_view.key==2 and g.after in ["lost","returned"]:
		subjects.append(C.GIRL if g.after=="lost" else C.ELDER)
	var crowd=[]
	for row in g.residents() if set_view.key<6 else []:
		var p=row[2]
		if p in subjects or p.distance_to(point)>122. or not g.visible_npc(row):continue
		if row[0]>=25:
			if g.streets.current==row[0]-25:continue
			if p.distance_to(actor)<45.:p=g.streets.stand(row[0]-25,actor)
		crowd.append(p)
	shot_angles=Vector2(pitch,spin)
	for angle in [spin,0.,15.,-15.,29.,-29.,44.,-44.,59.,-59.,73.,-73.]:
		var yaw=deg_to_rad(angle)
		var right=Vector3(cos(yaw),0.,-sin(yaw))
		var gap=absf((actor-partner).rotated(yaw).x)
		var cost=maxf(0.,23.-gap)*4.+absf(angle-spin)*.085
		for other in crowd:
			for subject in subjects:
				var offset=(other-subject).rotated(yaw)
				if offset.y>0. and offset.y<75.:
					cost+=maxf(0.,23.-absf(offset.x))*.68*(1.-offset.y/95.)
		for elevation in [pitch,35.,44.,52.]:
			var score=cost+absf(elevation-pitch)*.15
			if score>=best:continue
			var r=deg_to_rad(elevation)
			var eye=aim+Vector3(sin(yaw)*cos(r),sin(r),cos(yaw)*cos(r))*distance
			for subject in subjects:
				var base_point=set_view.xyz(subject,1.)
				for sample in [Vector2(0,39),Vector2(-6,36),Vector2(6,36),Vector2(0,23),Vector2(0,8)]:
					var target=base_point+set_view.S*(right*sample.x+Vector3.UP*sample.y/cos(r))
					if blocked_by_set(set_view,target,eye):
						score+=80. if sample.y>30. else 38. if sample.y>12. else 9.
						if score>=best:break
				if score>=best:break
			if score<best:
				best=score
				shot_angles=Vector2(elevation,angle)
			if best==0.:return shot_angles
	return shot_angles

# A reply keeps the same partner, including a resident who stepped aside
# as the player approached. Only the camera changes position for dialogue.
func conversation_partner()->Vector2:
	if g.mode not in ["talk","choose"]:return Vector2.INF
	match g.after:
		"pack","dry":return C.MOTHER
		"cross":
			for row in C.CAST[1]:
				if row[0]==5:return row[2]
		"news":return C.BOY
		"lost":return C.ELDER
		"returned":return C.GIRL
		"event_intro","event_outro","event_pick":
			if g.stage_actor and g.task.get("actor","")==g.stage_actor[1] and g.pos.distance_to(g.stage_actor[2])<60.:
				return g.stage_actor[2]
		"":
			if g.land==2 and g.streets.current>=0:
				# A forced scene change can interrupt the previous conversation.
				var resident=g.streets.rows[g.streets.current]
				if resident[2].distance_to(g.pos)<56.:
					for line in g.lines:
						if line[0]==resident[1]:return g.streets.stand(g.streets.current,g.pos)
		_:return Vector2.INF
	for row in g.residents():
		if row[2].distance_to(g.pos)>56. or not g.visible_npc(row):continue
		for line in g.lines:
			if line[0]==row[1]:
				return g.streets.stand(row[0]-25,g.pos) if row[0]>=25 else row[2]
	return Vector2.INF

func gaze_target()->Vector2:
	match g.after:
		"lost":return C.GIRL if g.page>=3 else C.ELDER
		"returned":return C.ELDER if g.page>=2 else C.GIRL
		"trial":return C.ELDER
		"answer":return C.GIRL if g.page==4 else C.ELDER
		"respond":return C.ELDER if g.page in [3,4] else C.GIRL
		"out":return C.BOWL
	return talk_partner

func wake_rise()->float:
	return smoothstep(.46,1.42,g.age+(g.line_time*4. if g.page==1 else 0.)) if g.page<=1 else 1.

func wake_step()->float:
	return 0. if g.page==0 else smoothstep(.25,1.,g.line_time) if g.page==1 else 1.

func wind(inside=false):
	var count=37 if inside else 61
	for i in count:
		var x=fposmod(i*91.24+t*(7.+i%5*3.)+cos(i+t)*6.-off.x*.53,660.)-8
		var y=fposmod(i*151.92+(12.+i%7)*t-off.y*.53,394.)-8
		var z=Vector2(x,y)
		if inside:
			if x<225 or (x>315 and x<518):pixel(z,Color(MILK,.5+.3*sin(t*2.+i)))
		elif i%4==0:
			box(z,2+(i%2),1,Color("ffb680"))
			box(z+Vector2(1,1),2,1,Color("f07859"))
		elif i%7==0:
			box(z,3,2,Color("acd449"))
			pixel(z+Vector2(-1,1),Color("7d9c42"))
		elif sin(i+2.*t)>.47:pixel(z,MILK)

func title_art():
	g.draw_texture(title,ZERO)
	for i in 49:
		var x=12.+fposmod(i*47.+t*9.,390.)
		var y=241.+fposmod(i*117.62,76.)
		box(Vector2(x,y),randi_stable(i,3,14),1,Color(MILK,.24+.19*sin(i+t*2.)))
	for p in [Vector2(547,133),Vector2(564,144),Vector2(617,201)]:
		glow(p,SUN,19+sin(3.*t+p.x)*2.,.12)
	for j in range(4):
		var a=Vector2(fposmod(740.-t*12.+j*8.,748.)-60.,71.-7.*sin(.94*j)+4.*sin(t*.54))
		var v=roundf(2.*cos(4.2*t-.4*j))
		g.draw_line(a.round(),a.round()+Vector2(4,v-1),INK)
		g.draw_line(a.round(),a.round()+Vector2(-4,v-1),INK)
	wind()

func randi_stable(i,a,b):return a+(i*37+13)%(b-a+1)

func summit():
	g.draw_texture(peak,ZERO)
	var p=Vector2(320,124)
	glow(p,JADE,55.+6.*sin(t*2.7),.106)
	for j in 3:
		var u=fposmod(t*.25+j*.33,1.)
		g.draw_arc(p,14.+u*69.,0.,TAU,96,Color(JADE,.45*sin(PI*u)),1.)
	trail(p,JADE,32,47.)
	actor(4,Vector2(304,243),3)
	for i in 50:
		var q=Vector2(fposmod(93.*i+15.*t,640.),fposmod(79.*i-19.*t,360.))
		if sin(i+t)>0:star(q,SUN,1)

func ripples(origin,half,n):
	for i in n:
		var z=fposmod(t*.72+i*.3841,1.)
		var x=sin(i*5.1)
		var y=cos(i*8.)*.74
		var q=origin+Vector2(x*half.x,(y+.12*z)*half.y)-off
		if x*x+y*y>1. or q.x<0 or q.x>640 or q.y<0 or q.y>360:continue
		box(q,roundi(2+8*sin(z*PI)),1,Color(Color("d8ffec"),.61*sin(z*PI)))
		if z>.37 and z<.51 and i%6==0:star(q,MILK,1)

func ambient(zone):
	if zone==0:
		glow(Vector2(516,229)-off,Color("ff862c"),37.+3.*sin(t*7.),.091)
		for p in [Vector2(31,61),Vector2(174,61),Vector2(453,61),Vector2(608,61),Vector2(321,36)]:
			glow(p-off,SUN,28.+2.*sin(t*2.+p.x),.072)
		for j in 2:
			var o=[C.BOWL,Vector2(518,154)][j]-off
			if j==0 and g.step>1:continue
			for i in 24:
				var z=fposmod(t*.6+i/24.,1.)
				var q=o-Vector2(4.*sin(t*3.+z*9.+i%3)+2.,z*32.+3.)
				box(q,2,3,Color(MILK,(1.-z)*.44))
	elif zone==1:
		if wheel:
			var w=wheel.get_height()
			g.draw_texture_rect_region(wheel,Rect2(Vector2(551,263)-off-Vector2.ONE*(w/2),Vector2(w,w)),Rect2(w*(int(t*7.)%12),0,w,w))
		for i in 87:
			var y=fposmod(347.87*i+t*10.,704.)
			if y>330 and y<427:continue
			var x=615.+32.*sin((y-375)*.012)+cos(i*5.7)*44.
			box(Vector2(x,y)-off,3+i%7,1,Color(MILK,.24+.18*sin(i+t*3.)))
		for p in [Vector2(536,312),Vector2(937,196),Vector2(209,176)]:glow(p-off,SUN,17.,.067)
	elif zone==2:
		glow(Vector2(401,430)-off,SUN,26.+sin(t*3.)*4.,.11)
		if g.step<14:
			var q=C.STONE+Vector2.UP*8-off
			glow(q,JADE,20.+sin(t*3.)*4.,.18)
			trail(q,JADE,12,17.)
	elif zone==3:
		ripples(Vector2(722,517),Vector2(111,47),84)
		ripples(Vector2(459,433),Vector2(82,24),45)
		ripples(Vector2(875,567),Vector2(99,55),66)
		if off.y<326:
			for i in 95:
				var x=(430. if i%2 else 501.)+fposmod(i*71.776,36.)
				var y=93.+fmod(i*13.+t*(94+i%5*8.),183.)
				box(Vector2(x,y)-off,1+i%2,6+i%13,Color(MILK,.34))
			for j in 42:
				var u=fmod(t*1.07+j*.613,1.)
				var p=Vector2(493.+sin(j*2.71)*87.,304.-23.*sin(PI*u))-off
				box(p,2,2,Color(MILK,.84*sin(PI*u)))
			ripples(Vector2(485,322),Vector2(102,27),50)

func plants():
	if g.land==1 and g.step==3 and not (g.mode=="talk" and g.after=="pack"):item(0,C.BASKET-off-Vector2(0,14))
	if g.land==1 and g.step==9:item(5,C.BOY-off+Vector2(-24,-20),26)
	if g.land==2 and g.step==11 and not (g.mode=="talk" and g.after=="found"):
		item(3,C.TOKEN-off-Vector2(0,6),26,.29)
		trail(C.TOKEN-off-Vector2(0,7),SUN,14,14)
	if g.land!=3:return
	for i in 3:
		var q=C.FLOWERS[i]-off
		if g.herbs&(1<<i) or g.mode=="talk" and g.after=="picked" and i==g.number:
			for j in 3:
				g.draw_line(q,q+Vector2((j-1)*6,-6),Color("326c35"),3.)
			continue
		if g.step!=5:continue
		glow(q+Vector2.UP*13,SUN,24.+3.*sin(i+t*3.),.077)
		item(1,q-Vector2(0,15))
		trail(q-Vector2(0,8),SUN,14,18)
	if g.step in [6,7] and not (g.mode=="talk" and g.after=="open"):
		var lift=58. if g.mode=="knock" or g.mode=="talk" and g.after=="knock" else 24.
		var center=C.FALLS-off-Vector2(0,lift+3.*sin(t*3.))
		glow(center,JADE,45.,.18)
		item(2,center,40 if g.mode!="knock" else 56)
		trail(center,JADE,30,24.)
		if g.mode=="knock":
			var z=clampf(g.age/.75,0.,1.)
			g.draw_arc(center,13.+45.*z,0,TAU,66,Color(MILK,1.-z),1.)

func mark(p,k):
	var q=p.round()+Vector2(0,round(2.*sin(t*4.)))
	glow(q,k,13.,.18)
	for i in 2:
		var sz=8-i*2
		var points=PackedVector2Array([q+Vector2(-sz,0),q+Vector2(0,-sz-2),q+Vector2(sz,0),q+Vector2(0,sz+2)])
		g.draw_colored_polygon(points,INK if i==0 else k)
	box(q-Vector2(1,5),2,6,INK)
	box(q+Vector2(-1,3),2,2,INK)
	for i in 4:box(q+Vector2(i-3,11+i),7-i*2,1,k)

func marker():
	# Keep the navigation cue and its clickable area together, below the HUD.
	var main=g.goal()
	if not main:return []
	var spot=main[0]
	if main[2]=="main" and g.step==1:spot=C.BOWL
	var q=spot-g.scroll.round()
	var lift=33. if main[2].begins_with("gate") or g.step in [1,2,4,11] else 55.
	var target=q-Vector2(0,lift)
	var bottom=284. if g.nearby() and not g.road else 301.
	if target.x<21 or target.y<76 or target.x>619 or q.y>338 or target.y>bottom:
		var center=Vector2(320,180)
		var v=q-center
		var y_limit=bottom-180. if v.y>0. else 93.
		var pt=center+v*minf(292./maxf(absf(v.x),.1),y_limit/maxf(absf(v.y),.1))
		return [pt,v.normalized()]
	if g.step==11 and g.pos.distance_to(main[0])>108.:return []
	return [target,ZERO]

func track():
	var main=g.goal()
	if not main:return
	var k=JADE if g.echo() or g.step==11 else SUN
	if g.listening>=0:
		for i in 3:
			var z=fposmod(t*.54+i*.3333,1.)
			g.draw_arc(g.pos-off,14.+94.*z,0,TAU,72,Color(k,.69*(1.-z)),1.3)
		if g.echo() and g.destination()==g.land:
			trail(main[0]-off-Vector2(0,8),JADE,26,23.)
	var indicator=marker()
	if indicator.is_empty():return
	var pt=indicator[0]
	var d=indicator[1]
	if d!=ZERO:
		g.draw_circle(pt,11.,Color("14252cdc"))
		g.draw_colored_polygon(PackedVector2Array([pt+8.*d,pt-6.*d+d.orthogonal()*5.,pt-2.*d,pt-6.*d-d.orthogonal()*5.]),k)
	else:mark(pt,k)

func guide():
	if not g.road:return
	var p=g.pos
	var distance=fposmod(t*26.,18.)+6.
	for q in g.road:
		var length=p.distance_to(q)
		var dir=p.direction_to(q)
		while distance<length:
			var a=p+dir*distance-off
			if SKYBOX.has_point(a):
				g.draw_circle(a.round(),2.,Color("2b332fba"))
				box(a-Vector2.ONE,3,3,SUN)
			distance+=18.
		distance-=length
		p=q
	if not g.following:
		var end=g.road.back()-off
		g.draw_arc(end,7.+2.*sin(t*6.),0,TAU,16,MILK,1.)


func people():
	var rows=[]
	var speaking=g.lines[g.page][0] if g.mode=="talk" else ""
	var talk=g.mode=="talk"
	var story=g.after
	var time=g.line_time
	var waking=talk and story=="breakfast" and g.page==0
	var a=g.pos
	var face=g.direction
	if g.land==2:
		var center=g.sights.boat()+Vector2(0,sin(2.*t))
		if g.mode=="skiff":
			a=center+Vector2(26,-3)
			face=2 if g.sights.boarding==0 else 1
		var hull=PackedVector2Array()
		for j in 24:hull.append(center-off+Vector2.from_angle(TAU*j/24.)*Vector2(48,11))
		g.draw_colored_polygon(hull,Color("643d27"))
		g.draw_polyline(hull,Color("cd8a51"),2.)
		for j in 12:box(center-off+Vector2(-36+j*6,-5),5,10,Color("986538"))
		box(center-off-Vector2(19,17),38,18,Color("324e54"))
		box(center-off-Vector2(21,17),42,4,Color("b07d43"))
		for j in 5:box(center-off+Vector2(-19+9*j,-15),2,18,Color("aa703b"))
		box(center-off+Vector2(36,-19),2,22,Color("714327"))
		box(center-off+Vector2(35,-19),10,2,Color("714327"))
		box(center-off+Vector2(40,-16),5,7,Color("f66136"))
		if not g.stage_actor or g.stage_actor[0]!=22:actor(22,center-off-Vector2(30,4),2)
	var frame=face*4+int(g.foot/7.)%4 if g.walking and g.mode=="walk" else -1
	var id=g.avatar()
	var hop=0.
	if talk and story=="breakfast":
		var u=wake_step()
		a=Vector2(149,167.-roundf(wake_rise()*10.)).lerp(g.pos,u)
		hop=10.*sin(PI*u)
		face=2
		if u<1.:frame=16 if wake_rise()<.5 else 8+int(u*7)%4
	for data in g.residents():
		var p=data[2]
		var f=data[3]
		var action=-1
		if not g.visible_npc(data):continue
		if data[0]>=25 and p.distance_to(a)<45.:
			p=g.streets.stand(data[0]-25,a)
			f=1 if p.x>a.x else 2
		elif data[0]>=25 and g.mode=="walk":
			f=g.daily.faces[data[0]-25]
			if g.daily.actions[data[0]-25]==1:action=f*4+int(t*7.)%4
			if g.daily.actions[data[0]-25]==4:action=19
		if data[0]==3 and waking:
			p=Vector2(222,185)
			f=1
		elif data[0]==3 and talk and story=="breakfast" and g.page==1:
			p=Vector2(222,185).lerp(p,wake_step())
			if wake_step()>0. and wake_step()<1.:action=8+int(time*11)%4
		elif g.mode=="drying" and data[0]==3:
			p=Vector2(244,277)
			f=2
			action=17 if fmod(g.age,2.2)<1.1 else 19
		elif data[0]==5 and talk and story=="cross":
			f=2 if a.x>p.x else 1
		elif data[0]==7 and (talk or g.mode=="choose") and story in ["answer","respond"]:
			p=Vector2(530,369)
			f=2
			if story=="respond" and g.page>=5:
				p=p.lerp(Vector2(539,369),smoothstep(0.,.66,time) if g.page==5 else 1.)
				action=19
		elif talk and (a.distance_to(p)<80 or speaking==data[1]):
			f=1 if a.x<p.x else 2
			if abs(a.x-p.x)<8:f=0 if a.y>p.y else 3
		if data[0]==9 and (talk or g.mode=="choose") and story=="answer" and g.page>=2:
			p=Vector2(650,382)
		if data[0]==3 and talk and story=="pack":action=19
		var bob=1.+abs(sin(t*4.5)) if speaking==data[1] else 0.
		rows.append([p.y,data[0],p,f,action,bob,data[1]])
	if talk:
		if story in ["out","picked","found"] and g.page==0:frame=17 if time<1.01 else 19
		elif story=="open":
			face=0
			frame=19
		elif story=="answer":
			face=0
			hop=6.*sin(PI*clampf(time/.34,0,1)) if g.page==2 else 0.
			if g.page==3:frame=16
		elif story=="respond":
			face=0
			if g.page==0:
				if g.reply==0:frame=17 if time<1.36 else 0
				else:frame=19
			elif g.page==5:face=1
		elif story=="end":
			face=0
			if g.page==0:frame=18 if fposmod(time,.68)<.52 else 19
			if g.page>=2:frame=19
		elif story=="heard":frame=19
		elif speaking=="阿禾" and story!="breakfast":hop=1.
	if talk or g.mode=="choose":
		var gaze=gaze_target()
		if gaze.is_finite():
			face=1 if a.x>gaze.x else 2
			if absf(a.x-gaze.x)<8.:face=3 if a.y>gaze.y else 0
	if g.mode=="trial":frame=19 if g.rhythm!="verdict" else 0
	if g.mode=="drying":
		a=Vector2(313,277)
		frame=19 if fmod(g.age,2.2)<1.1 else 17
	if g.mode=="skip":
		face=3
		a=C.BRIDGE+Vector2(0,-9)
		if g.rhythm=="result" and g.quota==6:frame=18
	if g.stage_actor and not (talk and story in ["replay","heard","event_replay"]):
		var guest=g.stage_actor
		rows.append([guest[2].y,guest[0],guest[2],2 if a.x>guest[2].x else 1,-1,0.,guest[1]])
	rows.append([a.y,id,a,face,frame,hop,"阿禾"])
	rows.sort_custom(func(m,n):return m[0]<n[0])
	for row in rows:
		var p=row[2]-off
		if Rect2(-32,-10,708,439).has_point(p):actor(row[1],p,row[3],row[4],row[5],1.,row[6])
	if talk and story=="breakfast" and wake_step()<.15:
		var edge=roundf(145.+8.*wake_rise()+21.*smoothstep(0.,.15,wake_step()))
		var quilt=Rect2(122,edge,54,174.-edge)
		g.draw_texture_rect_region(g.maps[0],Rect2(quilt.position-off,quilt.size),quilt)
	if waking:
		var d=1.-smoothstep(.29,2.14,time)
		g.draw_rect(SKYBOX,Color("19193d",.46*d))
		for i in 3:
			var u=(time-[.32,.74,1.35][i])/.87
			if u>0. and u<1.:
				var q=Vector2(147,127)-off
				g.draw_arc(q,15.+u*45.,-PI*.82,-PI*.18,29,Color(MILK,(1.-u)*.88),1. if i<2 else 2.)
	if talk:
		if story=="respond" and g.page==5:
			item(4,Vector2(546+12*smoothstep(.2,1.,time),348)-off,21)
		if story=="picked" and g.page==0 and time<1.5:
			var z=smoothstep(.32,1.42,time)
			item(1,a-off+Vector2(-17.-6.*sin(PI*z),-6.-16.*z-11.*sin(PI*z)),21)
		if story in ["open","end","heard"] and (story!="end" or g.page>=2):
			var q=a-off+Vector2(26,-26+sin(t*3.)*2)
			glow(q,JADE,33.,.13)
			item(2,q,33)
			trail(q,JADE,13,19.)
		if story in ["lost","returned","found"]:
			var side=1 if talk_partner.is_finite() and talk_partner.x>a.x else -1
			var u=smoothstep(.2,1.1,time) if g.page==0 else 1.
			var y=lerpf(-5.,-21.,u) if story=="found" else -21.
			var x=lerpf(26.,19.,u) if story=="lost" else lerpf(19.,26.,u) if story=="returned" else 19.
			if talk_partner.is_finite():x=minf(x,maxf(11.,absf(talk_partner.x-a.x)*.6))
			if story!="lost" or g.page<=2:item(9 if story=="lost" else 3,a-off+Vector2(side*x,y),21)
	if g.mode=="drying":
		var slot=Vector2(278,263)-off
		item(7 if g.index<2 else 8,slot,62)
		if g.index==2:item(2,slot+Vector2(7,-26+sin(t*4.)*2),30)

func comet():
	var z=smoothstep(.1,2.1,g.line_time)
	var end=C.FALLS-off-Vector2(0,21)
	var a=end+Vector2(-230,-202)
	var p=a.lerp(end,z)
	for i in range(20,0,-1):
		var pt=a.lerp(end,maxf(0,z-i*.014))
		pt.y-=22.*sin(maxf(0,z-i*.014)*PI)
		g.draw_circle(pt.round(),1+(20-i)/5,Color(JADE,(21-i)*.035*(1.-smoothstep(2.,2.45,g.line_time))))
	p.y-=22.*sin(z*PI)
	glow(p,JADE,47.,.19)
	star(p,MILK,8)
	if z>.93:
		var u=smoothstep(1.84,2.81,g.line_time)
		g.draw_arc(end,2.+75*u,0,TAU,64,Color(JADE,1.-u),2.)
		g.draw_rect(SKYBOX,Color(MILK,.48*sin(u*PI)))
	if z>.98:item(2,p,35)

func skipping():
	var origin=C.BRIDGE-off
	if g.rhythm=="aim":
		item(11,origin-Vector2(-18,31),18)
		return
	if g.rhythm=="result" and g.quota==6:
		actor(4,origin-Vector2(10,86),0,18,0.,.42+.11*sin(t*2.))
	var elapsed=g.timer if g.rhythm=="flight" else .41+.35*g.quota+g.timer
	var prev=origin+Vector2(11,-31)
	for n in g.quota:
		var to=origin+Vector2(14.+sin(n)*7.,-63.-15.*n)
		var stamp=.39+n*.35
		var dt=elapsed-stamp
		if dt>=0. and dt<.97:
			for j in 2:
				var u=clampf((dt-j*.11)/.84,0.,1.)
				if u<=0. or u>=1.:continue
				var pts=PackedVector2Array()
				for k in 29:pts.append(to+Vector2.from_angle(k*TAU/28.)*Vector2(21,8)*u)
				g.draw_polyline(pts,Color(MILK,1.-u),1.)
			for k in 7:
				pixel(to+Vector2((k-3)*7.*dt,-sin(PI*dt)*9.),MILK)
		elif dt<0. and n==g.bounce_count:
			var f=clampf(1.+dt/.37,0.,1.)
			var p=prev.lerp(to,f)+Vector2.UP*sin(f*PI)*(22.-2*n)
			item(11,p,14)
		prev=to

func paint():
	t=g.clock
	talk_partner=conversation_partner()
	off=ZERO
	scale=2.
	if g.mode in ["title","new","load","replace"]:
		title_art()
		return
	if g.mode=="chapter":
		if g.step==16:summit()
		else:title_art()
		return
	var scene=g.mode=="talk"
	if scene and g.after=="end" and g.page in [3,4]:
		summit()
		return
	var falling=scene and ((g.after=="picked" and g.page==1) or (g.after=="cross" and g.page==1))
	var map_id=3 if falling else g.land
	var dim=g.paths[map_id].bounds
	off=g.scroll.round()
	closeup=scene or g.mode in ["knock","choose","trial","drying","skip"]
	var focus=g.pos
	if falling:
		off=(C.FALLS-Vector2(342,217)).round()
	elif closeup:
		if scene and g.after=="breakfast":
			focus=Vector2(213,177).lerp(Vector2(257,182),wake_step())
		elif talk_partner.is_finite():
			focus=g.pos.lerp(talk_partner,.5)
			if g.after in ["lost","returned"]:
				focus.x=lerpf(focus.x,572.,.35)
				focus.y=maxf(focus.y,C.GIRL.y-13.)
		elif g.mode=="drying":focus=Vector2(272,271)
		elif g.mode in ["trial","choose"] or scene and g.after in ["trial","answer","respond"]:focus=Vector2(574,349)
		if g.mode=="skip":focus=C.BRIDGE+Vector2.UP*42.
		if g.mode=="knock" or scene and g.after in ["open","knock"]:focus=C.FALLS
		if g.mode in ["choose","knock"]:focus.y+=22.
		scale=3.
		if g.mode=="trial":focus+=Vector2(70,-8)
		off=(focus-Vector2(213,133)).clamp(ZERO,dim-Vector2(426,240)).floor()
		g.draw_set_transform(ZERO,0.,Vector2.ONE*scale)
	g.draw_texture(g.maps[map_id],-off)
	ambient(map_id)
	if falling:comet()
	else:
		plants()
		if g.mode=="walk":guide()
		if g.mode not in ["battle","defeat"]:
			people()
		if g.night_blend>0.:g.draw_rect(SKYBOX,Color(.04,.11,.27,g.night_blend*.39))
		if g.mode=="walk" and not g.clean:
			for row in g.objects():
				if row[2].begins_with("loot"):
					item(5,row[0]-off-Vector2(0,8),23)
					star(row[0]-off-Vector2(1,21),SUN)
				elif row[2].begins_with("jobside"):star(row[0]-off-Vector2(0,31),JADE)
				elif row[2].begins_with("vista"):star(row[0]-off-Vector2(0,14),Color("ffadc2"))
				elif row[2].begins_with("skiff"):star(row[0]-off-Vector2(0,12),JADE)
		if g.mode=="walk" and not g.clean:track()
		if g.mode=="skip":skipping()
	wind(map_id==0)
	if g.mode=="drying":
		g.draw_rect(SKYBOX,[Color("ffdb681f"),Color("ffa63e28"),Color("ab4d3f4b")][g.index])
		g.draw_rect(SKYBOX,Color("171426",.73*(1.-smoothstep(0.,.42,g.age))))
	if scene and g.after in ["heard","replay"]:
		g.draw_rect(SKYBOX,Color("3b729142"))
		var q=g.pos-off+Vector2(68,0)
		actor(4,q,1,-1,0.,.62)
		if g.found==0:actor(19,q-Vector2(31,-8),2,-1,0.,.65)
		trail(q,JADE,35,38.)

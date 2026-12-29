extends RefCounted
## Doors and the walkable rooms on the other side. Street coordinates remain
## untouched while indoors, so an old save can always load on safe ground.
const Stage=preload("res://diorama/stage.gd")
const Cast=preload("res://diorama/cast.gd")
const Trades=preload("res://river/touch.gd")
const STAIRS=Rect2(27,107,174,42)
const ARCH=Rect2(27,157,174,42)
var floorplan=preload("res://river/floorwalk.gd").new()
var storey=0
var layout={}
var travel_time=0.
var close_weight=0.
var close_target=Vector2.ZERO
var street_time=-100.
var street_id=-1
var flight=0
var flight_t=0.
var flight_from=Vector2.ZERO
var lifting=0.
var portal_side=0
var art_clock=0.
const SHOPS=[["双鱼染坊",1582,183,"双鱼坊","看染布，找青娘"],["停云书局",2028,183,"书院街","看山水画，找卢掌柜"],["东炉铁铺",2510,183,"铸钟巷","看铁砧，找老铁"]]
const OPEN=Rect2(23,179,185,39)
const MAP_BUTTON=Rect2(789,55,233,47)
const LEAVE=Rect2(1101,26,146,46)
const LIGHT=Rect2(927,26,157,46)
const BAR=Rect2(292,630,696,56)
const FLOOR_MIN=Vector2(-98,-48)
const FLOOR_MAX=Vector2(98,100)
var GUEST=Vector2(-66,-41)
var WORK=Vector2(62,-40)
var OUT=Vector2(0,97)
var flip=1.
const PREV=Rect2(682,600,118,45)
const NEXT=Rect2(1082,600,118,45)
const LIST_COUNT=14
var g
var entries=[]
var doors=[]
var stage
var actors
var own_stage=false
var current=-1
var pointer=0
var pos=Vector2(0,75)
var face=4
var moving=false
var target=null
var request=-1
var state=""
var result=""
var timer=0.
var strokes=0
var attempts=0
var impulse=0.
var tween=0.
var returning=""
var spin=0.
var person=GUEST
var day_clock=0.
var host_step=0
var host_rest=0.
var host_walk=0
var previous=-1
var reentry=0.
var has_changed=false

func setup(game):
	g=game
	entries=JSON.parse_string(FileAccess.get_file_as_string("res://river/houses.json"))
	var sills=JSON.parse_string(FileAccess.get_file_as_string("res://diorama/sets/thresholds.json"))
	assert(sills.size()==entries.size())
	for i in entries.size():
		var d=entries[i]
		d.door=sills[i]
		doors.append([Vector2(d.door[0],d.door[1]),"进门 · "+d.name,"door"+str(i)])
		assert(g.paths[2].free_at(doors[i][0]),d.name)
	for s in SHOPS:
		entries.append({"door":[s[1],s[2]],"id":"open_"+str(s[1]),"name":s[0],"area":s[3],"use":s[4],"host":"","desc":"沿铺面中间走进店堂。"})
	assert(entries.size()==49)

func objects(list):
	list.append_array(doors)

func address(i):
	var d=entries[i].door
	return Vector2(d[0],d[1])

func stamp(i):
	return "room_"+str(entries[i].id)

func known(i):
	return g.voyage.state.marks.has(stamp(i))

func visits():
	var count=0
	for i in entries.size():
		if known(i):count+=1
	return count

func track_studio():
	if g.mode!="walk" or g.land!=2 or g.pos.y>204:return
	for i in range(doors.size(),entries.size()):
		if absf(g.pos.x-address(i).x)<38. and not known(i):
			g.voyage.state.marks[stamp(i)]=1

func reset():
	flight=0
	storey=0
	street_time=-100.
	if own_stage and stage:stage.visible=false
	current=-1
	state=""
	target=null
	request=-1
	previous=-1
	reentry=0.
	pointer=0

func enrich(data):
	if current>=0 and g.mode=="inside":
		data.house={"id":entries[current].id,"x":pos.x,"y":pos.y,"face":face,"counter":person.x,"stop":host_step}
		data.house.floor_id=storey
		data.house.bay=flip

func restore(data):
	if g.mode!="walk" or g.land!=2 or not data.get("house") is Dictionary:return
	var h=data.house
	for i in doors.size():
		if h.get("id","")==entries[i].id and g.pos.distance_to(address(i))<=44.:
			enter(i,true)
			var floor_id=int(h.get("floor_id",0)) if str(h.get("floor_id","")).is_valid_float() else 0
			if floor_id in [1,2] and Stage.plan(6+i+100*floor_id):place(floor_id)
			if (h.get("x") is float or h.get("x") is int) and (h.get("y") is float or h.get("y") is int):
				var at=Vector2(h.x,h.y)
				if at.is_finite():pos=at
			face=clampi(int(h.get("face",4)),0,7) if str(h.get("face","")).is_valid_float() else 4
			if str(h.get("counter","")).is_valid_float() and h.get("bay",1.)==flip:
				person.x=clampf(float(h.counter)*flip,-84.,13.)*flip
			if str(h.get("stop","")).is_valid_float():host_step=posmod(int(h.stop),4)
			pos=floorplan.safe(pos,person if not storey else null)
			return

func enter(i,loading=false):
	g.clear_route()
	pointer=i
	current=i
	place(0)
	portal_side=0
	street_time=-100.
	pos=Vector2(OUT.x,OUT.y-37.)
	face=4
	person=GUEST
	host_rest=2.3+.48*(i%5)
	host_step=1
	host_walk=0
	moving=false
	state=""
	target=null
	request=-1
	result=""
	day_clock=0.
	tween=0.
	impulse=0.
	spin=0.
	has_changed=false
	g.set_mode("inside")
	g.fade=.24
	g.display=0.
	g.banner=0.
	if not known(i):g.voyage.state.marks[stamp(i)]=1
	if not loading:
		g.mix.fx("wood",.83)
		g.save()

func leave():
	if current<0:return
	if storey!=0:
		descend()
		return
	var p=address(current)
	previous=current
	street_time=g.clock
	flight=0
	reentry=.6
	current=-1
	target=null
	request=-1
	state=""
	if own_stage and stage:stage.visible=false
	g.set_mode("walk")
	g.pos=p
	g.direction=0
	g.recenter()
	g.fade=.22
	g.mix.fx("wood",1.13)
	g.save()

func place(which):
	storey=which
	layout=Stage.plan(6+current+which*100)
	if which==0:
		flip=layout.get("flip",1.)
		# Face the open aisle when the centre bench or incense bowl is high.
		var bay_seat={2:36.,5:48.,6:33.,9:24.,10:29.,19:32.,20:33.,23:27.,26:37.,35:39.,36:32.,37:41.,44:37.}
		GUEST.x=-bay_seat.get(current,66.)*flip
		WORK.x=62.*flip
		OUT.x=layout.get("entry",0.)
		OUT.y=97.+layout.get("porch",0.)
	floorplan.load_plan(layout,which)
	target=null
	request=-1
	state=""
	moving=false
	flight=0
	flight_t=0.
	lifting=0.
	travel_time=0.
	close_weight=0.
	art_clock=0.

func portal(k):
	# Ground-floor approaches remain on the public side of the partition.
	if k==3:return Vector2(94.*layout.step,70.)
	if k==4:return Vector2(94.*layout.gate,19.)
	if k==5:return Vector2(layout.spot[0],layout.spot[1])
	if k==6:return Vector2(0.,69.)
	return [person,WORK,OUT][k]

func enabled(k):
	if storey:return k==5 or k==6
	if k in [3,4]:
		return layout.get("step" if k==3 else "gate",0)!=0 and not Stage.plan(6+current+(k-2)*100).is_empty()
	return k>=0 and k<3

func closest():
	var best=-1
	var gap=48.
	for k in range(5,7) if storey else range(5):
		if not enabled(k):continue
		var d=pos.distance_to(portal(k))
		if d<gap and (k<3 or d<(39. if k in [5,6] else 28.)):
			best=k
			gap=d
	return best

func aim(k):
	if not enabled(k) or flight!=0:return
	var p=portal(k)
	if pos.distance_to(p)<=(46. if k<2 else 28. if k in [2,6] else 5.):
		interact(k)
		return
	request=k
	var side=-1. if pos.x<person.x else 1.
	if absf(person.x+side*27)>97.:side=-side
	target=[person+Vector2(side*27,19),WORK+Vector2(-11*flip,4),OUT-Vector2(0,13)][k] if k<3 else p
	floorplan.last=Vector2.INF

func interact(k):
	target=null
	request=-1
	moving=false
	if k in [2,6]:leave();return
	if k in [3,4]:
		flight=k-2
		flight_t=0.
		flight_from=pos
		portal_side=int(layout.step if k==3 else layout.gate)
		g.mix.fx("wood",.87,-11.)
		return
	if k==5:
		face=4
		state="study"
		close_target=Vector2(layout.focus[0],layout.focus[1])
		g.mix.fx("jade",1.07,-12.)
		return
	face=4 if k==1 else 6 if pos.x>person.x else 2
	close_target=person if k==0 else WORK
	if k==0:
		state="chat"
		g.mix.fx("bell",.87,-13.)
	elif k==1:
		state="examine"
		g.mix.fx("wood",.94,-10.)

func descend():
	var old=storey
	place(0)
	portal_side=int(layout.step if old==1 else layout.gate)
	pos=floorplan.safe(portal(old+2),person)
	face=0 if old==1 else (2 if portal_side<0 else 6)
	# Return down the same flight. The save already points to its lower end.
	g.mix.fx("wood",1.1,-10.)
	g.fade=.22
	g.save()
	if old==1:
		flight=-1
		flight_t=0.
		flight_from=pos

func climb(dt):
	flight_t+=dt
	var upstairs=abs(flight)==1
	var rate=minf(1.,flight_t/(1.12 if upstairs else .69))
	var u=1.-rate if flight<0 else rate
	var before=pos
	if upstairs:
		var f=clampf((u-.24)/.76,0.,1.)
		pos=flight_from.lerp(Vector2(132.*portal_side,66.),clampf(u/.24,0.,1.))
		pos.y=lerpf(pos.y,-42.,f)
		lifting=minf(64.,maxf(0.,(66.-pos.y)*.65625)) if f>.0 else 0.
		if f>.0:face=4 if flight>0 else 0
		else:face=2 if portal_side*flight>0 else 6
	else:
		pos=flight_from.lerp(Vector2(portal_side*188.,20.),u)
		face=2 if portal_side>0 else 6
	g.foot+=before.distance_to(pos)
	moving=true
	if flight>0:g.fade=.42*smoothstep(.74,1.,rate)
	if rate<1.:return
	if flight<0:
		flight=0
		moving=false
		lifting=0.
		pos=flight_from
		return
	place(flight)
	pos=floorplan.safe(Vector2(0,55))
	face=4
	g.fade=.34
	g.mix.fx("wood",1.12,-10.)
	g.save()

func end_action():
	var d=entries[current]
	var key="trade_"+d.id
	var marks=g.voyage.state.marks
	var first=not marks.has(key)
	result=d.result
	if first:
		marks[key]=true
		var total=0
		for i in doors.size():
			if marks.has("trade_"+entries[i].id):total+=1
		var v=g.voyage.state
		if d.theme in ["kitchen","inn","garden"] and v.potions<9:
			v.potions+=1
			result+="　药散 +1"
		elif d.theme in ["shrine","study","hall","stage"]:
			v.xp+=4
			result+="　修为 +4"
		else:
			v.cash+=9
			result+="　铜钱 +9"
		if total in [10,25,46]:
			var note={10:"手作竹签",25:"百工小印",46:"清河百业图"}[total]
			if not note in v.tokens:v.tokens.append(note)
			result+="　得"+note
		g.save()
	g.mix.fx("chime",1.08)
	state="done"
	has_changed=true
	tween=1.

func beat():
	# An oscillating shuttle for the skilled handwork. A missed beat costs
	# nothing and slows the next pass. Other trades use direct operations.
	return .5+.5*sin(timer*(2.35-.28*min(3,attempts))-.99)

func perform():
	var trade=entries[current].theme
	if trade in ["workshop","kiln","stage","dock"] and absf(beat()-.5)>.18+attempts*.089:
		attempts+=1
		g.mix.fx("wood",.72,-7.)
		return
	g.mix.fx("bowl" if trade in ["inn","kitchen","shop"] else "wood",1.+.13*strokes)
	strokes+=1
	impulse=1.
	tween=1.
	if strokes>=2:end_action()

func confirm():
	if flight:return
	match state:
		"chat","done","study":state=""
		"examine":
			timer=0.
			attempts=0
			strokes=0
			state="work"
		"work":perform()
		_:
			var k=closest()
			if k<0:aim(5 if storey else 0 if pos.x*flip<0. else 1)
			elif k in [3,4,5]:aim(k)
			else:interact(k)

func back():
	if flight!=0:
		pos=flight_from
		flight=0
		lifting=0.
		moving=false
		g.fade=0.
	elif state!="":state=""
	else:leave()

func keyboard(code):
	match code:
		KEY_H:g.clean=not g.clean
		KEY_T:
			if state=="" and flight==0:g.change_hour()
		KEY_ESCAPE,KEY_BACKSPACE:back()
		KEY_E,KEY_ENTER,KEY_KP_ENTER,KEY_SPACE:confirm()
		KEY_1:
			if state=="":aim(5 if storey else 0)
		KEY_2:
			if state=="":aim(6 if storey else 1)
		KEY_3:
			if state=="":aim(3)
		KEY_4:
			if state=="":aim(4)
		KEY_V:
			if stage:stage.optics=.72 if stage.optics==0. else 0.

func mark_point(k):
	if k==3:return stage.uv(Vector2(132.*layout.step,27.),41.)
	if k==4:return stage.uv(Vector2(141.*layout.gate,20.),41.)
	if k==5:return stage.uv(Vector2(layout.focus[0],layout.focus[1]),layout.focus[2])
	if k==6:return stage.uv(portal(6),2.)
	return stage.uv([person,Vector2(60*flip,-72),OUT][k],[24.,31.,2.][k])

func mouse(at):
	if flight:return
	if state!="":confirm();return
	# A panning camera may still be following the workbench for a few
	# frames after it closes. Let a precise click through to the sill.
	if stage and close_weight>.0 and at.distance_to(mark_point(6 if storey else 2))<26.:
		aim(6 if storey else 2)
		return
	if not g.clean:
		if LEAVE.has_point(at):leave();return
		if LIGHT.has_point(at):g.change_hour();return
		if BAR.has_point(at):confirm();return
		if enabled(3) and STAIRS.has_point(at):aim(3);return
		if enabled(4) and ARCH.has_point(at):aim(4);return
	if not stage:return
	var best=-1
	var score=1.
	for k in ([5,6] if storey else [0,1,3,4,2]):
		if not enabled(k):continue
		var distance=((at-mark_point(k))*Vector2(1.,.77)).length()/[71.,126.,103.,90.,91.,100.,82.][k]
		if k==0:
			# Use the rendered head-to-feet segment so a click on the hair
			# still reaches the host as the camera zooms out of a previous chat.
			var foot=stage.uv(person,1.)
			var head=stage.uv(person,54.)
			var key="keeper_%d"%current
			if actors and actors.figures.has(key):
				var body=actors.figures[key][0]
				head=stage.camera.unproject_position(body.to_global(Vector3.UP*body.get_meta("sole_height")*body.pixel_size))
			var axis_point=Geometry2D.get_closest_point_to_segment(at,foot,head)
			distance=at.distance_to(axis_point)/clampf(foot.distance_to(head)*.38,39.,76.)
		if distance<score:
			score=distance
			best=k
	if best!=-1:
		aim(best)
		return
	var hit=stage.ground_at(at)
	if not storey:
		if hit.y< -51.:
			aim(1 if hit.x*flip>0 else 0)
			return
		if hit.y>OUT.y-3. and absf(hit.x-OUT.x)<33.:aim(2);return
	elif hit.y>68. and absf(hit.x)<37.:aim(6);return
	target=floorplan.within(hit)
	floorplan.last=Vector2.INF
	request=-1

func seated():
	return g.voyage.state.night and entries[current].theme in ["study","home","shop","inn"]

func behind_counter(dt):
	host_walk=0
	if state!="" or target!=null or pos.distance_to(person)<53.:return
	host_rest-=dt
	if host_rest>0.:return
	if seated():host_step=0
	var place=[GUEST.x,maxf(-23.+(current%7)*5.,GUEST.x*flip+29.)*flip,(-81.+(current%3)*6.)*flip,(-34.+(current%6)*5.)*flip][host_step]
	if absf(person.x-place)<.01:
		host_step=(host_step+1)%4
		host_rest=(3.4+float((current+host_step)%5)*.81)*(1.6 if g.voyage.state.night else 1.)
		return
	host_walk=2 if place>person.x else 1
	person.x=move_toward(person.x,place,dt*(18.+current%7))

func tick(dt,axis,run):
	timer+=dt
	tween=maxf(.0,tween-dt*2.7)
	impulse=maxf(.0,impulse-dt*.84)
	if current<0:return
	day_clock+=dt
	travel_time+=dt
	art_clock+=dt
	close_weight=move_toward(close_weight,0. if state=="" else 1.,dt*2.84)
	if flight!=0:
		climb(dt)
		return
	if not storey:behind_counter(dt)
	if state!="":
		moving=false
		return
	if axis!=Vector2.ZERO:
		target=null
		request=-1
	var way=axis.normalized().rotated(-deg_to_rad(spin)) if axis!=Vector2.ZERO else Vector2.ZERO
	var before=pos
	var speed=dt*(144. if run else 88.)
	var other=null if storey else person
	if target!=null:
		if target!=floorplan.last or floorplan.course.is_empty():floorplan.route(pos,target,other)
		if floorplan.course.is_empty():
			target=null
			request=-1
			moving=false
			return
		pos=floorplan.advance(pos,speed)
	else:pos=floorplan.slide(pos,way*speed,other)
	if absf(pos.x-(0. if storey else OUT.x))<32. and pos.y>=(73. if storey else OUT.y+2.) and way.y>.45:leave();return
	var d=(pos-before).rotated(deg_to_rad(spin))
	moving=d.length()>.001
	if moving:
		g.foot+=d.length()
		face=posmod(roundi(atan2(d.x,d.y)*4./PI),8)
	if target!=null and floorplan.course.is_empty():
		target=null
		if request>=0 and pos.distance_to(portal(request))<47.:interact(request)
		else:request=-1

func pivot(name,xyz,axis,angle):
	var b=Basis(axis,angle)
	var origin=xyz*Vector3(flip,1.,1.)*stage.S
	stage.zone.get_node(name).transform=Transform3D(b,origin-b*origin)

func mechanism():
	var t=day_clock
	var h=1.
	var a=impulse
	var swing=a*sin((1.-a)*14.)
	match current:
		2:
			for k in 4:
				var angle=t*(.24+.117*k)+a*a*1.45
				pivot("turn%d"%k,Vector3(59,43*h,-77),Vector3.UP if k%2 else Vector3.BACK,angle*(-1 if k%2 else 1))
		9:pivot("pestle",Vector3(55,30*h,-77),Vector3.BACK,swing*.54)
		11:pivot("paddle",Vector3(59,50*h,-77),Vector3.UP,a*a*TAU)
		14:pivot("chime",Vector3(59,65*h,-77),Vector3.BACK,swing*.22+.018*sin(t*1.7))
		19:pivot("reel",Vector3(46,32*h,-76),Vector3.BACK,t*1.65-TAU*a*a)
		20:stage.zone.get_node("shuttle").position.x=(-11.+16.*sin(t*2.+swing))*stage.S*flip
		30:pivot("pot",Vector3(59,25*h,-79),Vector3.UP,t*1.6-TAU*a*a)
		35:pivot("stars",Vector3(60,52*h,-76),Vector3.UP,t*.68-a*a*PI)
		45:stage.zone.get_node("pump").position.x=-stage.S*11.*sin(a*PI)

func air():
	# Project a few motes from the actual stovetop, rather than a screen corner.
	var heat=current in [17,45]
	if not (heat or current in [0,1,7,8,9,23,37,38]):return
	var h=1.
	var level={0:36,1:42,7:37,8:37,9:35,17:51,23:28,37:40,38:49,45:23}[current]
	var source=Vector2(-68,-69) if current==45 else Vector2(59,-75)
	source.x*=flip
	var start=stage.uv(source,h*level)
	for i in (18 if heat else 4):
		var u=fposmod(day_clock*(.55+i*.018)+i*.618,1.)
		var x=sin(i*1.4)*18+8*u*sin(day_clock*3.+i)
		if heat:
			var f=Color(1.,.53+.38*sin(i),.19,sin(PI*u)*.9)
			g.draw_line(start+Vector2(x,-112*u),start+Vector2(x+.85,4-112*u),f,1.8)
		else:
			for k in 12:
				var v=u+k*.012
				if v>1.:break
				var c=Color(.92,.91,.86,.052*sin(PI*v))
				g.draw_circle(start+Vector2(.71*x+4.*sin(v*7+i),-78*v),2.+v*5.,c)

func scene():
	if not stage:
		if g.view.has_method("frame_scene"):
			stage=g.view.stage
			actors=g.view.actors
		else:
			own_stage=true
			stage=Stage.new()
			g.add_child(stage)
			actors=Cast.new()
			actors.setup(g,stage)
	stage.visible=true
	stage.show_set(6+current+storey*100)
	if not storey:mechanism()
	if storey==2 and layout.has("wheel") and stage.zone.has_node("millwheel"):
		var q=layout.wheel
		var anchor=Vector3(q[0],q[1],q[2])*stage.S
		var b=Basis(Vector3.BACK,-day_clock*.58)
		stage.zone.get_node("millwheel").transform=Transform3D(b,anchor-b*anchor)
	stage.open_eave(travel_time if portal_side==0 and not storey else travel_time+.47)
	var d=entries[current]
	var actor=pos
	if travel_time<.45 and portal_side==0 and not storey and not moving and state=="":
		actor.y+=31.*(1.-smoothstep(.0,.45,travel_time))
	var near=smoothstep(0.,1.,close_weight)
	var settle=1.-smoothstep(.0,.78,travel_time)
	var cross=smoothstep(.0,.85,flight_t) if flight else 0.
	var leaning=(layout.get("angle",0.)+1.07*sin(current*1.97))
	spin=leaning+settle*(7.*portal_side if portal_side else -6.)-2.*near
	var wide=layout.get("span",450.)
	var zoom=lerpf(wide,wide*(.53 if storey==1 else .62 if storey==2 else .78),near)*(1.-.176*settle-.21*cross)
	var aim_at=Vector2(pos.x*.174,pos.y*.083-8.)
	if not storey:
		aim_at.y+=maxf(0.,pos.y-60.)*.39
		if layout.has("bay_rect") and not flight:
			var offset=smoothstep(84.,144.,absf(pos.x))
			aim_at.x+=signf(pos.x)*offset*39.
			zoom*=1.-.11*offset
	aim_at=aim_at.lerp(pos+Vector2(0,-18),settle*.55+cross*.68)
	var lift=27.+(layout.get("wall",100)-100)*.125
	if storey==2:lift=20.
	if storey==1:lift=25.
	lift=lerpf(lift,16.,settle)+lifting*.79
	var pitch=34.95 if not storey else 34.
	pitch=lerpf(pitch,29.6,near)-settle*3.6
	if near>0.:
		aim_at=aim_at.lerp(pos.lerp(close_target,.56 if storey else .49),near)
		lift=lerpf(lift,clampf(layout.focus[2]*.57,6.,37.) if storey else 5.,near)
	# For a head-on approach, arc the camera around the pair instead of
	# moving the player sideways across the counter for one line.
	if not storey and close_target==person and near>0.:
		var shot=g.view.dialogue_angles(stage,actor,person,actor.lerp(person,.49),wide*.78,5.,29.6,leaning)
		spin=lerpf(spin,shot.y,near)
		pitch=lerpf(pitch,shot.x,near)
	stage.compose(aim_at,zoom,pitch,spin,lift,g.clock,actor)
	stage.illumination(g.night_blend,.035 if storey==2 else .065)
	actors.begin()
	var direction=face
	if not storey:
		var host=int(d.actor)
		var sitting=seated() and absf(person.x-GUEST.x)<1.
		var action=3 if state=="chat" else 5 if sitting else 4 if fposmod(g.clock+current*1.7,8.)<4. else 0
		var dx=(actor-person).rotated(deg_to_rad(spin)).x
		var look=1 if dx<0. else 2
		if state=="chat":direction=2 if dx<0. else 6
		elif absf(dx)<9.:look=0
		var crossing=host_walk!=0 and state==""
		actors.person(host,person,host_walk if crossing else look,1 if crossing else action,1.,"keeper_%d"%current,d.host)
	var height=lifting if flight or not storey else -9.*settle if storey==1 else 0.
	actors.hero(actor,direction,moving or (travel_time<.43 and not storey),1.+tween*1.68+height)
	actors.finish()

func motes():
	if storey==2:return
	var ray=layout.window_ray
	for i in 36:
		var t=fposmod(art_clock*.063+.618*i,1.)
		var y=7.+65.*t
		var slope=.04*(79.-y)
		var x=25.*(ray[2]-slope*ray[0])+23.*sin(i*8.64)+6.*sin(art_clock*.4+i)
		var z=-104.+25.*slope*ray[1]+26.*sin(i*5.)
		var pt=stage.uv(Vector2(x,z),y)
		if (Vector2(x,z)-pos).length()<24.:continue
		var speck=Color("fff0b5").lerp(Color("bbdcff"),g.night_blend)
		speck.a=sin(t*PI)*(.33+.23*sin(i+art_clock*2.))
		g.draw_circle(pt,1.+.47*sin(i),speck)

func paint():
	scene()
	motes()
	if not storey:air()
	if g.clean or flight:return
	var p=g.panel
	var d=entries[current]
	var shade=Color("10202df0")
	p.frame(Rect2(25,24,362,65),shade)
	p.label(layout.title if storey else d.name,45,67,31,p.GOLD,194,false,p.title)
	p.label(d.name if storey else d.area,247,65,19,p.SILK,115,true)
	if storey:
		for r in [LIGHT,LEAVE]:p.pad(r,shade,6)
		p.label("T   "+("夜间" if g.voyage.state.night else "白昼"),927,56,20,p.SILK,157,true)
		p.label("Esc  "+("返回" if state!="" else "下楼" if storey==1 else "回屋"),1101,56,20,p.GOLD,146,true)
		p.pad(BAR,shade,6)
		var prompt="1  走近细看　　 2  "+("下楼" if storey==1 else "回屋")+"　　 H  净屏"
		if state=="study":prompt="E　收镜　　　　　　H　净屏"
		elif closest()==6:prompt="E　"+("下楼" if storey==1 else "回屋")+"　　　　　1　走近细看"
		elif closest()==5:prompt="E　细看　　　　　　2　返回"
		if state=="":
			p.diamond(mark_point(5)+Vector2(0.,-19.+3.*sin(g.clock*3.)),7.,p.GOLD)
			p.diamond(mark_point(6),7.,p.JADE)
		p.label(prompt,303,667,21,p.SILK,672,true)
		return
	if state=="":
		for k in [3,4]:
			if not enabled(k):continue
			var button=STAIRS if k==3 else ARCH
			p.pad(button,shade,5)
			p.label("3　上二楼" if k==3 else "4　去院子",button.position.x,button.position.y+28.,20,p.GOLD,button.size.x,true)
			p.diamond(mark_point(k),6.,p.JADE)
		for r in [LIGHT,LEAVE]:p.pad(r,shade,6)
		p.label("T   "+("夜间" if g.voyage.state.night else "白昼"),927,56,20,p.SILK,157,true)
		p.label("Esc  出门",1101,56,20,p.GOLD,146,true)
		for k in 2:
			var at=stage.uv([person,Vector2(62*flip,-72)][k],59. if k==0 else 63.)
			var w=124. if k==0 else 190.
			p.pad(Rect2(at.x-w*.5,at.y-27,w,33),shade,4)
			p.label(("1  "+d.host if k==0 else "2  "+d.use),at.x-w*.5+7,at.y-4,18,p.GOLD if k==1 else p.SILK,w-14,true)
			p.diamond(at+Vector2(0.,9.),4.,p.GOLD)
		var nearest=closest()
		p.pad(BAR,shade,6)
		var prompt="方向键走动　   1  找人　   2  试手　   H  净屏"
		if nearest>=0:prompt="E　"+["和"+d.host+"聊聊",d.use,"回到"+d.area,"上二楼","去院子"][nearest]+"　　　　1  找人　 2  试手"
		p.label(prompt,304,667,21,p.SILK,672,true)
	else:
		p.frame(Rect2(126,518,1028,170),shade)
		var text_x=162
		if state=="chat":
			p.portrait(int(d.actor),146,532,140,d.host)
			text_x=301
		p.label(d.host if state=="chat" else d.use,text_x,568,27,p.GOLD,395)
		var line=d.night if g.voyage.state.night else d.day
		if state=="examine":line=d.desc
		elif state=="done":line=result
		if state=="work":
			var timed=d.theme in ["workshop","kiln","stage","dock"]
			p.label(Trades.STEPS[d.id][strokes],163,625,23,p.SILK,310)
			p.label("菱形到金色区域时按 E 或点击" if timed else "按 E 或点击",621,658,18,p.MUTED,484,true,p.ui)
			p.box(Rect2(510,605,408,12),p.SEA)
			if timed:
				var rad=minf(.49,.18+attempts*.089)*408
				p.box(Rect2(714-rad,605,2.*rad,12),p.GOLD)
				p.diamond(Vector2(510+beat()*408,611),13.,p.JADE)
			else:p.box(Rect2(510,605,204*strokes,12),p.JADE)
			p.label("%d / 2"%strokes,949,623,22,p.GOLD)
		else:
			p.label(line,text_x,615,24,p.WHITE,1107-text_x)
			p.label("E  动手     Esc  稍后" if state=="examine" else "E  继续",822,658,18,p.MUTED,290,true,p.ui)
	if g.save_error:p.label("存档写入失败",21,708,18,p.GOLD)

func street_approach(at):
	var nearest=98.*98.
	street_id=-1
	for i in doors.size():
		var gap=at.distance_squared_to(doors[i][0])
		if gap<nearest:
			nearest=gap
			street_id=i
	return 1.-smoothstep(19.,83.,sqrt(nearest))

func signs(p):
	p.pad(OPEN,p.dark,4)
	p.label("L  门牌   %d/%d"%[visits(),entries.size()],OPEN.position.x,OPEN.position.y+26,18,p.GOLD,OPEN.size.x,true,p.ui)
	for i in doors.size():
		if g.pos.distance_squared_to(doors[i][0])>195.*195.:continue
		var q=g.view.hotspot(doors[i]) if g.view.has_method("frame_scene") else (doors[i][0]-g.scroll)*2.-Vector2(0,24)
		if q.y<114. or q.x<45. or q.x>1235. or q.y>582.:continue
		var col=p.JADE if known(i) else p.GOLD
		if g.pos.distance_to(doors[i][0])<87.:
			p.pad(Rect2(q-Vector2(73,42),Vector2(146,31)),p.dark,4)
			p.label(entries[i].name,q.x-70,q.y-19,18,col,140,true)
		p.diamond(q,9.,p.INK)
		p.diamond(q,6.,col)
		p.diamond(q,3.,p.INK)

func open_list():
	returning=g.mode
	g.set_mode("addresses")
	g.mix.fx("wood",1.2,-13.)

func close_list():
	g.set_mode("atlas" if returning=="atlas" else "walk")

func travel():
	g.set_mode("walk")
	if pointer<doors.size():
		g.pursue(doors[pointer])
	else:
		g.navigate(address(pointer),"",true)
	if g.road:g.toast("前往"+entries[pointer].name+"　方向键停步")

func browse(code):
	match code:
		KEY_E,KEY_ENTER,KEY_KP_ENTER,KEY_SPACE:travel()
		KEY_ESCAPE,KEY_L:close_list()
		KEY_M:g.set_mode("atlas")
		KEY_DOWN,KEY_S:pointer=posmod(pointer+2,entries.size()) if pointer<entries.size()-1 else 0
		KEY_UP,KEY_W:pointer=posmod(pointer-2,entries.size())
		KEY_LEFT,KEY_A:pointer=posmod(pointer-1,entries.size())
		KEY_RIGHT,KEY_D:pointer=posmod(pointer+1,entries.size())
		KEY_Q,KEY_PAGEUP:pointer=posmod(int(pointer/LIST_COUNT)-1,4)*LIST_COUNT
		KEY_R,KEY_PAGEDOWN:pointer=posmod(int(pointer/LIST_COUNT)+1,4)*LIST_COUNT

func item_rect(i):
	var k=i%LIST_COUNT
	return Rect2(680+(k%2)*266,139+int(k/2)*63,254,54)

func list_click(pt):
	if PREV.has_point(pt):browse(KEY_Q);return
	if NEXT.has_point(pt):browse(KEY_R);return
	if Rect2(1102,50,115,68).has_point(pt):close_list();return
	if Rect2(69,548,544,93).has_point(pt):travel();return
	for i in entries.size():
		if int(i/LIST_COUNT)==int(pointer/LIST_COUNT) and item_rect(i).has_point(pt):
			if i==pointer:travel()
			else:pointer=i
			return
		var point=Vector2(73,139)+address(i)*Vector2(550.,412.5)/g.paths[2].bounds
		if point.distance_to(pt)<9.:
			if pointer==i:travel()
			else:pointer=i
			return

func list_draw():
	var p=g.panel
	var page=int(pointer/LIST_COUNT)
	var selected=entries[pointer]
	p.box(p.SCREEN,Color("05141ed6"))
	p.frame(Rect2(35,35,1210,652),Color("10232dfd"))
	p.label("清 河 门 牌",69,99,38,p.GOLD,245,false,p.title)
	p.label("走访   %d / %d"%[visits(),entries.size()],326,94,21,p.JADE,250)
	p.label("青色已到访　金色未到访",680,97,19,p.SILK)
	p.label("L  合上",1105,98,20,p.MUTED,110,true)
	var area=Rect2(73,139,550,412.5)
	p.border(area.grow(3),p.GOLD)
	g.draw_texture_rect(g.maps[2],area,false,Color(.68,.74,.79))
	for i in entries.size():
		var point=area.position+address(i)*area.size/g.paths[2].bounds
		var col=p.JADE if known(i) else p.GOLD
		g.draw_circle(point,6.8,p.DEEP)
		g.draw_circle(point,3.92,col)
		if i==pointer:
			g.draw_arc(point,10.,0.,TAU,28,p.WHITE,2.4)
			g.draw_arc(point,14.+sin(g.clock*4.),0.,TAU,28,p.GOLD,1.5)
		if int(i/LIST_COUNT)!=page:continue
		var r=item_rect(i)
		p.pad(r,Color("384c48") if i==pointer else Color("1c333c"),4)
		if i==pointer:p.border(r,p.GOLD)
		p.diamond(r.position+Vector2(17,26),4.,col)
		p.label(entries[i].name,r.position.x+32,r.position.y+35,22,p.WHITE,135)
		p.label(entries[i].area,r.position.x+166,r.position.y+34,15,p.MUTED,81,true)
	p.pad(Rect2(72,570,554,69),Color("1b3841"),4)
	p.label(selected.name,88,597,23,p.GOLD,196)
	p.label(selected.use,90,625,18,p.SILK,370)
	p.label(selected.host,291,596,18,p.MUTED,117)
	p.pad(Rect2(446,580,169,48),p.SEA,4)
	p.label("E  循路进门",447,612,20,p.GOLD,167,true)
	p.pad(PREV,p.SEA,4)
	p.pad(NEXT,p.SEA,4)
	p.label("Q  上页",680,630,20,p.SILK,121,true)
	p.label("R  下页",1081,630,20,p.SILK,121,true)
	p.label("%d   /   4"%(page+1),815,631,21,p.GOLD,243,true,p.ui)
	p.label("方向键选择　　点地图或名录选门牌，再点一次出发",64,666,16,p.MUTED,560,true,p.ui)

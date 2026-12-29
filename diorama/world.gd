extends "res://pixel/world.gd"

const Stage=preload("res://diorama/stage.gd")
const Cast=preload("res://diorama/cast.gd")
const Ship=preload("res://river/ruins/airship.gd")
const Framing=preload("res://river/framing.gd")
var stage=Stage.new()
var actors=Cast.new()
var camera_point=ZERO
var scene=false
var falling=false
var heaven=false
var story=""
var time=0.
var focus_cast=ZERO
func setup(game):
	super(game)
	stage.name="Stage"
	g.add_child(stage)
	actors.setup(g,stage)
	stage.visible=false

func at(p,y=0.):
	return stage.uv(p,y)

func sight_blocked(world_point:Vector3,eye:Vector3)->bool:
	return blocked_by_set(stage,world_point,eye)

func hotspot(obj):
	var id=obj[2]
	if id=="main" and g.step==1:return at(C.BOWL,41.)
	if id=="main" and g.step in [6,7]:return at(C.FALLS,24.)
	if id=="main" and g.step==13:return at(C.STONE,31.)
	if id=="book":return at(Vector2(431,134),17.)
	if id=="stove":return at(Vector2(518,248),19.)
	if id=="ride":return at(C.FALLS,12.)
	if id.begins_with("gate"):return at(obj[0],6.)
	return at(obj[0],12. if id=="main" and g.step in [3,5,11] else 21.)

func marker():
	var main=g.goal()
	if not main:return []
	if stage.key!=g.land:frame_scene()
	var spot=hotspot(main)/2.
	var a=at(g.pos,20.)/2.
	var extra=21. if main[2].begins_with("gate") or g.step in [1,2,4,11] else 37.
	var target=spot-Vector2(0,extra)
	var bottom=282. if g.nearby() and not g.road else 302.
	if target.x<24 or target.y<76 or target.x>616 or target.y>bottom:
		var v=spot-a
		var center=Vector2(320,180)
		var y_limit=bottom-180. if v.y>0. else 92.
		var pt=center+v*minf(292./maxf(absf(v.x),.1),y_limit/maxf(absf(v.y),.1))
		return [pt,v.normalized()]
	if g.step==11 and g.pos.distance_to(main[0])>108.:return []
	return [target,ZERO]

func frame_scene():
	t=g.clock
	time=g.line_time
	scene=g.mode=="talk"
	story=g.after if scene or g.mode=="choose" else ""
	talk_partner=conversation_partner()
	falling=scene and story in ["picked","cross"] and g.page==1
	heaven=scene and story=="end" and g.page in [3,4]
	stage.visible=true
	var zone=5 if heaven else 3 if falling else C.ECHO_LANDS[g.found] if story=="replay" else g.land
	stage.show_set(zone)
	if stage.quilt:
		stage.quilt.visible=story=="breakfast" and wake_step()<.16
		if stage.quilt.visible:
			# Slide the top of the quilt towards the footboard as he sits up.
			# The mesh spans z=153..202 and the fixed quilt ends at y=29.
			var release=smoothstep(0.,.16,wake_step())
			var rise=wake_rise()
			var tuck=(12.+15.*rise+6.*release)/49.
			stage.quilt.scale.z=1.-tuck
			stage.quilt.scale.y=1.+.68*rise*(1.-release)
			stage.quilt.position=Vector3(3.,27.*(1.-stage.quilt.scale.y)-4.*(1.-rise)-16.*release,202.*tuck)*Stage.S
	var point=g.eased
	var spin=[4.,8.,-6.,7.,-6.,0.][zone]
	var pitch=[37.,35.,37.,38.,36.,25.][zone]
	var span=[507.,516.,529.,508.,526.,430.][zone]
	var lift=25.+(16.*(1.-smoothstep(150.,240.,point.y)) if zone==4 else 0.)
	var night=.12 if zone==4 else 0.
	var actor=g.pos
	var zoom=g.lens_zoom
	if zone==0:
		point=Vector2(clampf(lerpf(320.,point.x,.59),224.,429.),clampf(lerpf(180.,point.y,.58),150.,239.))
		if g.pos.y>286:point.y=lerpf(point.y,g.pos.y-58.,smoothstep(286,330,g.pos.y))
	if g.mode in ["battle","defeat"]:
		pitch=24.
		span=555.
		spin+=sin(t*.28)*1.8
		lift=29.
		night=.2
	elif g.mode=="chapter" and g.step==16:
		point=Vector2(405,339)
		spin=-13.
		pitch=24.
		span=523.
		night=.17
	elif g.mode=="trial":
		span=355.
		point=Vector2(631,361)
		spin=-7.
		pitch=24.
		lift=21.
		night=.15 if g.rhythm in ["drain","verdict"] else 0.
	elif g.mode=="skip":
		point=C.BRIDGE-Vector2(2,80)
		pitch=51.
		spin=0.
		span=352.
		lift=-5.
	elif g.mode=="drying":
		span=306.
		pitch=27.
		spin=-13.+float(g.index)*11.
		point=Vector2(278,270)
		night=[0.,.08,.24][g.index]
		lift=17.
	elif heaven:
		point=Vector2(320,204)
		pitch=15.
		span=524.-minf(29.,g.age*3.)
		spin=-7.+minf(4.,g.age*.8)
		lift=46.
	elif falling:
		point=C.FALLS-Vector2(0,36)
		span=501.-smoothstep(0.,2.,time)*47.
		spin=13.-smoothstep(0.,2.,time)*8.
		pitch=20.
		lift=19.
		night=.26
	elif scene or g.mode in ["choose","knock"]:
		span=298.-minf(12.,g.age*1.6)
		point=g.pos
		lift=7.
		pitch=25.
		spin=8.
		match story:
			"breakfast":
				var step_down=wake_step()
				point=Vector2(187,164).lerp(Vector2(244,176),step_down)
				span=321.+30.*step_down
				lift=11.-8.*step_down
				pitch=40.-7.*step_down
				spin=4.
				if g.page==0:night=.87*(1.-smoothstep(.24,2.1,time))
			"out":
				point=actor.lerp(C.BOWL,.42)
				pitch=34.
				spin=-21.
			"found":
				pitch=46.
				spin=-9.
				span=300.
			"pack","dry":
				spin=-9.
			"cross":
				pitch=25.
				spin=14.
			"knock","open","ride":
				point=actor.lerp(C.FALLS,.4)
				lift=13.
				pitch=17.
				spin=-8.
				night=.19
			"lost","returned":
				span=356.
			"trial","answer","respond":
				point=Vector2(575,361)
				span=328.-minf(18.,g.age*1.1)
				spin=-5.
				pitch=24.
			"end":
				point=C.PAVILION
				span=322.
				spin=10.
				night=.23
			"heard","replay":
				actor=C.ECHO_POS[g.found]
				if g.found==3:actor=Vector2(897,851)
				if g.found==1:actor=Vector2(768,413)
				if g.found==2:actor=Vector2(926,333)
				if g.found==4:actor=Vector2(411,387)
				point=actor+Vector2(29,0)
				pitch=34.
				night=.24
			"event_intro","event_outro","event_pick":
				pitch=28.
				span=315.
		if g.mode=="knock":
			point=actor.lerp(C.FALLS,.4)
			span=338.
			spin=-6.
			pitch=21.
			lift=5.
			night=.27
		if g.mode=="choose":lift=-1.
	else:
		var frame=Framing.frame(zone,point,Vector4(span,pitch,spin,lift))
		point=frame[0]
		var lens=frame[1]
		if g.mode=="vista":
			var place=g.sights.BOOK[g.sights.active]
			var blend=smoothstep(0.,2.,g.age)
			var angle=place[4]
			angle.z+=sin(g.age*.37)*6.
			lens=lens.lerp(angle,blend)
			point=point.lerp(g.sights.points[g.sights.active]+place[5],blend)
		elif g.mode=="skiff":
			var u=g.sights.direction()
			actor=g.sights.boat()+Vector2(26,0)
			point=actor+Vector2(0,-15)
			lens=Vector4(478.+sin(PI*u)*64.,26.+6.*u,-14.+29.*u,20.)
		span=lens.x*zoom
		pitch=lens.y
		spin=lens.z
		lift=lens.w
	focus_cast=actor
	if zone==2 and g.mode in ["walk","talk","atlas"] and Stage.room(actor)>0.:
		var indoor=Stage.room(actor)
		span=lerpf(span,(267. if scene else 334.)*zoom,indoor)
		lift=lerpf(lift,14.,indoor)
		pitch=lerpf(pitch,39.,indoor)
		spin=lerpf(spin,1.,indoor)
		point=point.lerp(actor+Vector2(0,-9),indoor)
	if talk_partner.is_finite() and not falling:
		point=actor.lerp(talk_partner,.5)
		# Keep all three in shot when a second speaker joins the scene.
		if story in ["lost","returned"]:point=point.lerp(C.GIRL if story=="lost" else C.ELDER,.28)
		var separation=actor-talk_partner
		if absf(separation.rotated(deg_to_rad(spin)).x)<19.:
			spin=-43. if separation.x*separation.y>=0. else 43.
			pitch=maxf(pitch,34.)
		if zone in [1,2]:
			var angles=dialogue_angles(stage,actor,talk_partner,point,span,lift,pitch,spin)
			pitch=angles.x
			spin=angles.y
	else:shot_key=[]
	stage.lens.set_shader_parameter("adapt",0.)
	if zone==2 and g.mode=="walk" and "houses" in g:
		var approach=g.houses.street_approach(actor)
		var sill=g.houses.street_id
		if sill in [29,30]:
			spin=lerpf(spin,26. if sill==29 else -28.,approach)
		elif sill in [31,33,35,38,40,43]:
			pitch=lerpf(pitch,55. if sill in [31,38] else 46.,approach)
			spin=lerpf(spin,17. if sill in [31,35,38] else -16.,approach)
		var destination=g.pending.begins_with("door") if g.pending is String else false
		if destination:
			span*=1.-approach*.21
			pitch-=3.2*approach
			point=point.lerp(actor+Vector2(0,-16),approach*.52)
		var emerging=1.-smoothstep(.0,.64,g.clock-g.houses.street_time)
		stage.lens.set_shader_parameter("adapt",emerging*.67)
		if emerging>.0:
			span*=1.-.34*emerging
			pitch-=5.2*emerging
			lift+=9.*emerging
			point=point.lerp(actor+Vector2(0,-15),emerging)
	camera_point=point
	stage.compose(point,span,pitch,spin,lift,t,actor)
	if g.mode=="lookout":g.lookout.apply_view()
	if zone==2 and stage.ferry:
		var drift=g.sights.boat()-Vector2(439,782)
		stage.ferry.position=Vector3(drift.x,sin(t*2.)*.9,drift.y)*stage.S
	if zone==4:C.R.animate(stage,t,g.voyage.state.marks)
	if zone==3:
		if "ticket" in g.voyage.state.journal:Ship.show_ship(stage,t)
		else:Ship.hide_ship(stage)
	stage.illumination(g.night_blend if not heaven else 0.,night)

func people():
	if g.mode in ["battle","defeat"]:return
	if g.mode=="chapter" and g.step==16:
		actors.person(4,Vector2(457,365),1,1,0.,"arrival")
		return
	if heaven:
		actors.person(4,Vector2(320,253),3)
		return
	if falling:return
	var hero=focus_cast
	if stage.key==2:actors.riverside.draw(actors,hero,t,g.voyage.state.night)
	var speaker=g.lines[g.page][0] if scene else ""
	var dir=g.facing
	var walk=g.mode=="walk" and g.walking
	var high=1.
	var pose=0
	var recline=0.
	if story=="breakfast":
		# Rest the head on the right pillow (158,137), then rise on the
		# mattress before stepping off its east edge (x=192) onto the floor.
		var rise=wake_rise()
		var step_down=wake_step()
		recline=deg_to_rad(85.)*(1.-rise)
		hero=Vector2(158.,lerpf(193.,177.,rise)).lerp(g.pos,step_down)
		high=27.5-26.5*smoothstep(.55,1.,step_down)+4.*sin(PI*step_down)
		if rise<.5:pose=2
		elif step_down>0. and step_down<1.:pose=4+int(step_down*8.)
	if g.land==2 and stage.key==2 and (not g.stage_actor or g.stage_actor[0]!=22):
		var ferrier=g.sights.boat()+Vector2(-29,1)
		actors.person(22,ferrier,2 if g.mode=="skiff" else 3 if g.sights.direction()<.5 else 0,3 if g.mode=="skiff" else 0,-13.8+sin(t*2.)*.9,"ferrier")
	for row in g.residents():
		if story in ["heard","replay"]:continue
		if not g.visible_npc(row):continue
		if row[0]>=25 and row[2].distance_squared_to(hero)>525.*525.:continue
		var point=row[2]
		var face=row[3]
		var id=row[0]
		var act=0
		if id==3:
			if story=="breakfast":
				point=Vector2(229,180).lerp(row[2],wake_step())
				if wake_step()>0. and wake_step()<1.:act=1
			if g.mode=="drying":point=Vector2(241,271)
		if id==7 and story in ["answer","respond"]:
			point=Vector2(522,369)
			if story=="respond" and g.page>=5:
				point.x+=11.*(smoothstep(.11,.63,time) if g.page==5 else 1.)
				act=3
		if id==9 and story=="answer" and g.page>=2:point=Vector2(662,374)
		if id>=25 and point.distance_to(hero)<45.:point=g.streets.stand(id-25,hero)
		if point.distance_to(hero)<90. or speaker==row[1]:
			var relative=(point-hero).rotated(deg_to_rad(stage.yaw))
			face=1 if relative.x>0. else 2
			if absf(relative.x)<5.:face=3 if relative.y>0. else 0
			if speaker==row[1] and act==0:act=3
		if id>=25 and row[2].distance_to(hero)>=45. and g.mode in ["walk","atlas","vista","lookout","skiff"]:
			face=g.daily.faces[id-25]
			act=g.daily.actions[id-25] if g.mode=="walk" else 0
		actors.person(id,point,face,act,1. if speaker!=row[1] else 1.3+absf(sin(t*4.7)),null,row[1])
	if g.stage_actor and story not in ["heard","replay","event_replay"]:
		var row=g.stage_actor
		var looking_left=(hero-row[2]).rotated(deg_to_rad(stage.yaw)).x<0.
		actors.person(row[0],row[2],1 if looking_left else 2,3 if speaker==row[1] else 0,1.,"visitor",row[1])
	if scene or g.mode=="choose":
		match story:
			"breakfast":
				dir=2
			"out","picked","found":
				dir=1
			"knock":dir=4
			"answer":
				dir=0
				if g.page==2:high+=6.*sin(PI*clampf(time/.4,0.,1.))
			"respond":
				if g.page==0 and g.reply==0 and time<.68:pose=2
			"end":
				dir=1 if g.page==0 else 0
				if g.page==0:high+=maxf(0.,sin(time*7.))*2.2
			"event_intro","event_outro","event_pick":
				if speaker=="阿禾":high+=.9*absf(sin(t*4.))
		var gaze=gaze_target()
		if gaze.is_finite():
			var delta=(gaze-hero).rotated(deg_to_rad(stage.yaw))
			dir=6 if delta.x<0. else 2
			if absf(delta.x)<5. or story=="out":dir=posmod(roundi(atan2(delta.x,delta.y)*4./PI),8)
	elif g.mode=="trial":dir=0 if g.rhythm=="verdict" else 4
	elif g.mode=="skiff":
		high=-14.+sin(t*2.)*.9
		dir=2 if g.sights.boarding==0 else 6
	elif g.mode=="vista":dir=4
	elif g.mode=="drying":
		hero=Vector2(319,275)
		dir=6
	elif g.mode=="knock":dir=4
	elif g.mode=="skip":dir=4;hero=C.BRIDGE+Vector2(0,5)
	if story in ["heard","replay"]:
		var spirit=actors.person(4,hero+Vector2(64,0),1,3)
		spirit.modulate=Color("abf4e8")
		trail(at(hero+Vector2(64,0))*.5,JADE,42,44.)
		if g.found==0:actors.person(19,hero+Vector2(36,7),2,0)
	var body=actors.hero(hero,dir,walk,high,1.,pose)
	if recline>0.:
		# Preserve the cast's projected size as the body moves from lying to upright.
		var camera=stage.camera
		var crown=camera.to_local(body.to_global(Vector3.UP*body.get_meta("sole_height")*body.pixel_size))
		var plane=camera.basis.y-camera.basis.z*(crown.y/crown.z)
		body.rotation.x=-recline
		body.scale.y*=plane.y/plane.dot(body.basis.y.normalized())
	if story in ["lost","returned","found"]:
		var u=smoothstep(.1,1.06,time) if g.page==0 else 1.
		if story!="lost" or g.page<=2:
			var hand=hero+Vector2(-16,5)
			if talk_partner.is_finite():
				hand=hero.lerp(talk_partner,lerpf(.61,.39,u if story=="lost" else 1.-u))+Vector2(0,4)
			actors.prop("ticket",9 if story=="lost" else 3,hand,24.,20.,-.21)
	if story=="picked" and g.page==0 and time<1.48:
		var u=smoothstep(.11,1.28,time)
		actors.prop("bloom",1,hero+Vector2(18,5),9.+17.*u,22.)
	if story=="respond" and g.page==5:
		actors.prop("hanky",4,Vector2(545+10*smoothstep(.1,.84,time),372),24.,23.)
	if story=="end" and g.page==0:
		actors.prop("promised",4,hero+Vector2(14.+sin(time*9.)*4.,2),34.+cos(time*9.)*3.,19.,.38*sin(time*9.))
	if story in ["open","end","heard"] and (story!="end" or g.page>=2):
		actors.prop("jade",2,hero+Vector2(27,0),31.+sin(t*2.4)*3.,32.)
	if g.mode=="drying":
		actors.prop("basket",7 if g.index<2 else 8,Vector2(278,275),20.,55.)
		if g.index==2:actors.prop("jade",2,Vector2(284,275),44.+sin(t*4.)*2.,27.)


func objects_3d():
	if story in ["heard","replay"]:return
	if g.mode in ["battle","defeat"]:return
	if g.mode=="walk" and not g.clean:
		for row in g.objects():
			var id=row[2]
			if id.begins_with("loot"):
				if g.land!=4:actors.prop(id,5,row[0],9.,22.,-.13)
				var gem=at(row[0],17.+sin(t*2.5)*3.)*.5
				if SKYBOX.has_point(gem):
					star(gem,SUN,2)
					glow(gem,SUN,13.,.1)
			elif id.begins_with("vista") or id.begins_with("skiff"):
				var pin=at(row[0],18.+2.*sin(t*2.))*.5
				if not SKYBOX.has_point(pin) or g.pos.distance_to(row[0])<23.:continue
				var color=JADE if id.begins_with("skiff") else Color("ffadc2")
				var rad=4.2 if id.begins_with("skiff") or not g.sights.visited(int(id.substr(5))) else 2.
				g.draw_circle(pin,rad+1.6,Color("202037ad"))
				g.draw_arc(pin,rad,0,TAU,4,color,1.35)
				star(pin,color,1)
			elif id.begins_with("jobside") and row!=g.goal():
				var loc=at(row[0],39.+sin(t*2.)*2.)*.5
				if SKYBOX.has_point(loc):
					g.draw_arc(loc,6.,0.,TAU,16,Color("84ebff"),1.6)
					star(loc,JADE,2)
	if g.land==0:
		for point in [C.BOWL,Vector2(518,194)]:
			if g.step>1 and point==C.BOWL:continue
			var p=at(point,46 if point==C.BOWL else 60)*.5
			for i in 18:
				var f=fposmod(t*.57+i*.0555,1.)
				box(p-Vector2(sin(t*3.+6.*f)*4.,33.*f),2,3,Color(MILK,(1.-f)*.5))
	if g.land==1 and g.step==3 and story!="pack":actors.prop("basket",0,C.BASKET,14.,36.)
	if g.land==1 and g.step==9:actors.prop("scroll",5,C.BOY-Vector2(17,-3),25.,25.)
	if g.land==2:
		if g.mode=="skiff":
			var hull=g.sights.boat()
			var flow=-1. if g.sights.boarding==0 else 1.
			for i in 17:
				var age=fposmod(t*.69+float(i)/17.,1.)
				var p=hull+Vector2((-33. if i%2 else 33.)+flow*age*25.,flow*(12.+age*28.))
				var pos=at(p,-19.4)*.5
				if SKYBOX.has_point(pos):
					g.draw_arc(pos,3.+age*6.,.21,2.45,8,Color(MILK,.69*(1.-age)),1.)
		if g.step==11 and story!="found":
			actors.prop("loose",3,C.TOKEN,9.,25.,.29)
			trail(at(C.TOKEN,13)*.5,SUN,18,19)
		if g.step<=14:
			var p=at(C.STONE,39)*.5
			glow(p,JADE,39.+sin(t*3.)*6.,.125)
			trail(p,JADE,22,33.)
			if g.mode=="trial":
				for i in 3:
					var u=fposmod(g.timer*.8+i*.333,1.)
					if g.rhythm=="drain":u=1.-u
					if g.rhythm!="verdict":g.draw_arc(p,9.+u*65.,0,TAU,60,Color(MILK,(1.-u)*.76),1.)
	if g.land!=3:return
	if g.step==5:
		for i in 3:
			if g.herbs&(1<<i) or story=="picked" and i==g.number:continue
			var q=C.FLOWERS[i]
			actors.prop("orchid"+str(i),1,q,16.,36.)
			glow(at(q,16)*.5,SUN,26.,.095)
			trail(at(q,11)*.5,SUN,15,18.)
	if g.step in [6,7] and story!="open":
		var lift=(67. if g.mode=="knock" or story=="knock" else 24.)+2.*sin(t*3.)
		var p=at(C.FALLS,lift)*.5
		actors.prop("fallen",2,C.FALLS,lift,40 if g.mode=="knock" else 36,.05*sin(t*2.))
		glow(p,JADE,57.,.125)
		trail(p,JADE,29,42.)
		if g.mode=="knock":
			var u=clampf(g.age/.8,0.,1.)
			g.draw_arc(p,14.+u*64.,0,TAU,77,Color(MILK,1.-u),1.)

func track():
	var main=g.goal()
	if not main:return
	var k=JADE if g.echo() or g.step==11 else SUN
	if g.listening>=0:
		for i in 3:
			var z=fposmod(t*.54+i*.3333,1.)
			g.draw_arc(at(g.pos)*.5,14.+94.*z,0,TAU,72,Color(k,.69*(1.-z)),1.3)
		if g.echo() and g.destination()==g.land:trail(at(main[0],9)*.5,k,26,23.)
	var indicator=marker()
	if not indicator:return
	var pt=indicator[0]
	var d=indicator[1]
	if d!=ZERO:
		g.draw_circle(pt,11.,Color("14252cdc"))
		g.draw_colored_polygon(PackedVector2Array([pt+8.*d,pt-6.*d+d.orthogonal()*5.,pt-2.*d,pt-6.*d-d.orthogonal()*5.]),k)
	else:mark(pt,k)

func guide():
	if not g.road:return
	var p=g.pos
	var distance=fposmod(t*26.,18.)+12.
	for q in g.road:
		var length=p.distance_to(q)
		var dir=p.direction_to(q)
		while distance<length:
			var pos=p+dir*distance
			if pos.distance_squared_to(g.pos)<113000:
				var a=at(pos,1.3)*.5
				if SKYBOX.has_point(a):
					g.draw_circle(a.round(),2.,Color("452e22ba"))
					box(a-Vector2.ONE,3,3,SUN)
			distance+=18.
		distance-=length
		p=q
	if not g.following:
		var end=at(g.road.back(),2)*.5
		g.draw_arc(end,7.+2.*sin(t*6.),0,TAU,16,MILK,1.)

func skipping():
	var start=at(C.BRIDGE+Vector2(12.,4.),29.)*.5
	if g.rhythm=="aim":
		item(11,start,17)
		return
	var elapsed=g.timer if g.rhythm=="flight" else .41+.35*g.quota+g.timer
	var prev=start
	for n in g.quota:
		var point=C.BRIDGE+Vector2(24.+sin(n)*6.,-74.-16.*n)
		var to=at(point,-11.)*.5
		var dt=elapsed-.39-n*.35
		if dt>=0. and dt<.97:
			for j in 2:
				var u=clampf((dt-j*.11)/.84,0.,1.)
				if u<=0. or u>=1.:continue
				var pts=PackedVector2Array()
				for k in 33:
					var pos=point+Vector2.from_angle(k*TAU/32.)*16.*u
					pts.append(at(pos,-11.)*.5)
				g.draw_polyline(pts,Color(MILK,1.-u),1.)
			for k in 7:pixel(to+Vector2((k-3)*7.*dt,-sin(PI*dt)*9.),MILK)
		elif dt<0. and n==g.bounce_count:
			var f=clampf(1.+dt/.37,0.,1.)
			item(11,prev.lerp(to,f)+Vector2.UP*sin(PI*f)*(23.-2*n),13)
		prev=to
	if g.rhythm=="result" and g.quota==6:
		var memory=actors.person(4,C.BRIDGE+Vector2(43,4),1,3,1.)
		memory.modulate=Color("8ddbdd")
		trail(at(C.BRIDGE+Vector2(43,4))*.5,JADE,29,38.)

func river_title():
	stage.visible=true
	stage.show_set(1)
	var point=Vector2(532.+sin(t*.19)*11.,364)
	stage.compose(point,509.+cos(t*.195)*19.,31.5+sin(t*.17)*2.,-12.+sin(t*.15)*7.,32.,t,C.BRIDGE)
	stage.illumination(0.,.09)
	actors.begin()
	actors.hero(C.BRIDGE+Vector2(18,0),7,false)
	actors.finish()
	g.draw_rect(SKYBOX,Color("0d1f340e"))
	wind()

func paint():
	t=g.clock
	off=ZERO
	scale=2.
	if g.mode in ["title","new","load","replace"]:
		river_title()
		return
	if g.mode=="chapter" and g.step!=16:
		stage.visible=false
		title_art()
		return
	frame_scene()
	actors.begin()
	people()
	if heaven:
		var q=at(Vector2(320,150),88)*.5
		glow(q,JADE,71.,.11)
		trail(q,JADE,39,80.)
		for i in 3:
			var u=fposmod(g.clock*.23+i*.333,1.)
			g.draw_arc(q,18.+u*85.,0.,TAU,89,Color(JADE,(1.-u)*.43),1.)
	elif falling:
		off=C.FALLS-Vector2(0,21)-at(C.FALLS,21)*.5
		comet()
	else:
		objects_3d()
		if g.mode=="walk" and not g.clean:
			guide()
			track()
		if g.mode=="skip":
			skipping()
	actors.finish()
	wind(stage.key==0)
	if g.mode=="drying":
		g.draw_rect(SKYBOX,[Color("ffdf6e10"),Color("ffa63e24"),Color("ab4d3f34")][g.index])
		g.draw_rect(SKYBOX,Color("171426",.73*(1.-smoothstep(0.,.42,g.age))))

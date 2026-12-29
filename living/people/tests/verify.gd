extends SceneTree
# godot --headless --path . --script res://living/people/tests/verify.gd
# Use the preview entry path to prevent reading or saving player slots.
var failures=0
var count=0
func check(value,label):
	count+=1
	if not value:
		printerr("FAILED ",label)
		failures+=1
func _initialize(): run.call_deferred()
func run():
	var g=load("res://main.tscn").instantiate()
	g.farewell_preview=true
	root.add_child(g)
	# Forward+ warms the scene before assigning the day and night crews.
	while g.preparing:await process_frame
	g.set_process(false)
	g.music.stop()
	var p=g.people
	var life=g.profile.life
	life.stock={}
	var w=g.world_time
	var day=w.day
	var gifts=[]
	var farmer=p.residents["田叔"]
	for offset in range(25):
		w.restore((day+offset)*1440+462.)
		p.tick(g,.016)
		var lines=p.greet(g,farmer)
		if lines.size()==2:gifts.append([offset,lines[1]])
		var data=JSON.stringify(life)
		check(p.greet(g,farmer)==[] and data==JSON.stringify(life),"no doubled gifts")
		w.preview=(day+offset+1)*1440+740.
		w.refresh()
		check(p.greet(g,farmer)==[] and data==JSON.stringify(life),"preview cannot increase bond")
		w.cycle(KEY_F9)
	print("gifts ",gifts)
	check(life.stock["水稻"]==6 and gifts.size()==3,"gift thresholds")
	check(life.people[farmer.name].bond==100,"friend cap")
	check(p.greet(g,p.residents["陈夫子"]).size()>0,"teacher greets")
	check(p.greet(g,p.residents["小砚"])[0].contains("陈夫子"),"relationships")
	check(life.people["小砚"].bond==7,"known family bonus")
	for key in ["陌生少年","卫执事"]:
		life.people[key]={"bond":19,"day":day-2}
		var gift=p.GIFTS[p.occupations[key]]
		var before=g.economy.count(gift)
		check(p.greet(g,p.residents[key]).is_empty(),key+" keeps story dialogue")
		check(life.people[key].bond>=20 and g.economy.count(gift)==before+1,key+" silent gift")
		check(p.greet(g,p.residents[key]).is_empty() and g.economy.count(gift)==before+1,key+" one gift")
	var encoded=JSON.stringify(g.profile)
	g.profile=JSON.parse_string(encoded)
	g.economy.bind(g.profile,w)
	check(g.profile.life.people["田叔"].visits==25 and g.profile.life.people["田叔"].bond==100,"saved residents")
	check(g.profile.life.stock["水稻"]==6,"saved inventory")
	check(p.greet(g,farmer)==[],"save cannot repeat gift")
	var seen={}
	for row in p.roster(g):
		check(row.name!="" and not row.name in seen,"unique name")
		check(row.job!="" and row.location!="" and row.kind!="","roster fields")
		seen[row.name]=true
	check(seen.size()==84,"84 residents")
	for a in p.scheduled:
		check(a.route.size()>=2,"scheduled route")
		for j in a.route.size():
			var a1=a.route[j-1]
			var a2=a.route[j]
			check(g.hero.clear_line(Vector2(a1[0],a1[1]),Vector2(a2[0],a2[1])),"path closing "+a.name)
	for j in range(360):
		w.restore((day+25+j)*1440+440)
		p.tick(g,0.)
		p.greet(g,farmer)
		check(g.profile.life.stock["水稻"]==6 and g.profile.life.people["田叔"].bond==100,"year no repeated gifts")
	var advanced_day=w.day
	g.profile.life.event=""
	w.restore(advanced_day*1440+570.)
	g.update_people(0.)
	for i in 45:g.update_people(.1)
	check(p.residents["小砚"].point.distance_to(Vector2(149.,-42.7))<.04,"school")
	check(p.props._bunting[0].visible,"morning street pennants")
	var boat_berth=g.town.boats[6][0].position
	w.manual=4
	w.refresh()
	g.update_people(0.)
	check(p.props._umbrellas.any(func(row):return row[1].visible),"umbrella")
	g.hero.warp(Vector2(110,4))
	g.profile.life.event="冬至灯会"
	w.restore(advanced_day*1440+1290.)
	g.update_people(0.)
	check(p.props._watch[0][1].visible,"night watch")
	check(p.props._festival_lamps.all(func(lamp):return lamp.visible),"winter lanterns")
	check(g.town.boats[6][0].position.distance_to(boat_berth)>10.,"barge departure")
	g.profile.life.event="河汛"
	g.update_people(0.)
	check(g.town.boats[6][0].position.distance_to(boat_berth)<.01,"flood mooring")
	g.hero.warp(Vector2(-3.48,2.66))
	var start=Time.get_ticks_usec()
	for frame in 2100:
		w.minutes+=(120./60.)
		w.manual=0 if (frame/100)%2==0 else 4
		w.refresh()
		g.profile.life.event=["","丰收节","赏枫会","冬至灯会","山道积雪","河汛","商队入镇"][floori(frame/300.)]
		g.update_people(1./60.)
		if frame%18==0:
			for a in p.scheduled:check(g.hero.floor_at(a.point)>=0.,"dynamic routing "+a.name+" "+str(a.point))
	print("avg update_people ms ",(Time.get_ticks_usec()-start)*.001/2100.)
	print("PEOPLE checks=",count," failures=",failures)
	g.queue_free()
	await process_frame
	await create_timer(.18).timeout
	quit(1 if failures else 0)

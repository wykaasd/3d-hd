extends SceneTree
const Battle = preload("res://river/battle/duel.gd")
const Resolver = preload("res://river/battle/current.gd")
var fail = 0
var total = 0
var received = []
var output = ""
var stage
var duel

func _initialize():
	call_deferred("run")

func verify(condition,msg):
	total += 1
	if not condition:
		printerr("DUEL FAILURE ",msg)
		fail += 1

func take(name):
	if output.is_empty():return
	duel.queue_redraw()
	for i in 4:
		await RenderingServer.frame_post_draw
	var path=output.path_join("battle_"+name+".png")
	verify(root.get_texture().get_image().save_png(path)==OK,"render "+path)

func start(id:String,i:int):
	received.clear()
	duel=Battle.new()
	root.add_child(duel)
	duel.set_process(false)
	duel.finished.connect(func(data):received.append(data))
	var eq=[0,1,1,2,2,3][i]
	duel.begin(id,{"level":i+1,"power":eq,"armor":eq,"potions":3,"ally":"zhu" if i%2==0 else "stone","sound":false})
	duel.clock=1.32

func tap(keycode):
	var event=InputEventKey.new()
	event.pressed=true
	event.keycode=keycode
	duel._input(event)

func click(p):
	var event=InputEventMouseButton.new()
	event.pressed=true
	event.position=p*duel.fit+duel.offset
	event.button_index=MOUSE_BUTTON_LEFT
	duel._input(event)

func run():
	if DisplayServer.get_name()!="headless" and OS.has_environment("RIVER_SHOTS"):
		output=OS.get_environment("RIVER_SHOTS")
		stage=load("res://diorama/stage.gd").new()
		root.add_child(stage)
	var i=0
	for id in Resolver.ENEMIES:
		if stage:
			var zone=[1,2,3,3,3,2][i]
			stage.show_set(zone)
			var point=[Vector2(611,375),Vector2(568,365),Vector2(415,636),Vector2(478,374),Vector2(490,368),Vector2(908,412)][i]
			stage.compose(point,520.,30.,6.,29.,1.2)
		start(id,i)
		verify(duel.mode=="select",id+" ready")
		await take(id)
		tap(KEY_H)
		verify(duel.mode=="help","help")
		if i==0:await take("help")
		click(duel.CLOSE.get_center())
		tap(KEY_ESCAPE)
		verify(duel.mode=="leave","retreat confirmation")
		click(duel.NO.get_center())
		verify(duel.mode=="select","cancel retreat")
		var old_hp=duel.fight.hp
		tap(KEY_4)
		verify(duel.fight.turns==0 and duel.fight.hp==old_hp,"locked burst")
		tap(KEY_5)
		verify(duel.fight.used==0 and duel.fight.turns==0,"no waste")
		var phase_two = false
		for j in 50:
			var choice=duel.fight.suggest()
			if j%2==0:click(duel.button(choice).get_center())
			else:tap(KEY_1+choice)
			verify(duel.mode=="action",id+" action %d"%j)
			duel._process(.28)
			if choice==3 and i==0:await take("burst")
			if i==1 and j==0:await take("first")
			duel._process(.49)
			if i==3 and j==0:await take("counter")
			duel._process(.37)
			if duel.fight.phase==2 and not phase_two:
				phase_two=true
				await take("surge")
			if duel.mode=="result":break
		verify(duel.fight.hp>0 and duel.fight.creature_hp==0,id+" finish")
		if id=="tide":
			verify(phase_two,"tide must enter second phase")
			await take("win")
		duel._process(.4)
		tap(KEY_E)
		verify(received.size()==1 and received[0].won,"won emitted "+id)
		duel.free()
		start(id,i)
		var res=duel.autoplay()
		verify(res.won and received.size()==1 and received[0]==res,"autoplay "+id)
		duel.free()
		i+=1
	start("bell",3)
	tap(KEY_ESCAPE)
	await take("leave")
	click(duel.YES.get_center())
	verify(received==[{"won":false,"fled":true,"turns":0,"used":0}],"flee")
	duel.free()
	start("tide",0)
	for round_index in 30:
		if duel.fight.done:break
		tap(KEY_1)
		duel._process(1.2)
	duel._process(.5)
	await take("loss")
	click(Vector2(640,445))
	verify(received.size()==1 and not received[0].won and not received[0].fled,"defeat")
	duel.free()
	if stage:stage.queue_free()
	await process_frame
	print("DUEL checks=",total," failed=",fail)
	quit(1 if fail else 0)

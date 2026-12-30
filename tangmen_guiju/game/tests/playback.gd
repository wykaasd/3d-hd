extends Node
var game
var folder=""
var render=true
func save_image(n:String):
	if not render:return
	for i in 4:await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var result=get_viewport().get_texture().get_image().save_png(folder.path_join(n+".png"))
	print("SHOT ",n," ",result)
func go(h):
	game=h
	folder=OS.get_environment("TANG_TEST_DIR")
	if folder.is_empty():folder=ProjectSettings.globalize_path("user://review")
	DirAccess.make_dir_recursive_absolute(folder)
	render=DisplayServer.get_name()!="headless"
	await save_image("title")
	game.command("fresh")
	game.theatre=0.
	await save_image("start")
	game.command("pause")
	await save_image("pause")
	game.command("help")
	await save_image("help")
	game.back()
	game.back()
	game.command("book")
	await save_image("book")
	game.back()
	var n=0
	var path=load("res://opening/replay.gd").new().prologue()
	for id in path:
		var a=game.run.choice(id)
		if a.is_empty():
			print("MISSING ",n," ",id," ",str(game.run.v).left(350))
			break
		game.pager=game.ink.text_pages.size()-1
		if not game.can_act(a):
			game.select_action(id)
			for i in 180:
				if game.can_act(a) and game.field.destination=="":break
				game.field.drive(Vector2.ZERO,.19,true)
			if not game.can_act(a):
				print("REACH_FAIL ",n," ",id," ",a," ",game.run.v.at," ",game.field.position_data())
				break
		game.select_action(id)
		n+=1
		if n in [2,3,11,19,23,42,51,65,76] or id=="depart":
			game.theatre=0.
			game.toast_time=0.
			await save_image("step%03d"%n)
		if game.mode!="play":break
	print("SMOKE ",n," ",path.size()," ",game.run.v.get("title","")," ",game.run.s.turn)
	game.finish()

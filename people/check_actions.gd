extends SceneTree

# Uses the no-save breakfast entry. Set RESULTS to a directory for rendered
# reference frames. All assertions also work with --headless.
const Figure=preload("res://people/figure.gd")
var game
var count:=0
var errors:=0

func _initialize():
	run.call_deferred()

func check(ok:bool,label:String):
	count+=1
	if not ok:
		errors+=1
		printerr("FAIL ",label)

func shot(label:String):
	if DisplayServer.get_name()=="headless" or not OS.has_environment("RESULTS"):return
	game.ui.queue_redraw()
	for n in 3:await RenderingServer.frame_post_draw
	var path=OS.get_environment("RESULTS").path_join(label+".png")
	check(root.get_texture().get_image().save_png(path)==OK,"save "+label)

func run():
	game=load("res://main.tscn").instantiate()
	game.farewell_preview=true
	root.add_child(game)
	while game.preparing:await process_frame
	game.set_process(false)
	game.music.stop()
	game.muted=true # The accelerated check finishes before one-shot sounds drain.
	var hero=game.hero
	var body: Figure=hero.sprite
	var start=hero.here()
	var gear=game.profile.gear.duplicate()
	for suit in ["","jade","ember"]:
		for weapon in ["","wood","sword"]:
			for pack in ["","pack"]:
				hero.dress({"衣装":suit,"兵器":weapon,"背饰":pack})
				body.set_fold(true)
				check(body.packed==(pack=="pack") and body.folded==body.packed,"basket and fold")
				check(body.costume_id=="XX001" and body.figure.texture==Figure.Ink.fetch("XX001"),"matching actor sheet")
				check(body.ink.get_shader_parameter("basket")==body.packed,"basket follows equipment")
				check(body.ink.get_shader_parameter("weapon")==["","wood","sword"].find(weapon),"weapon palette")
				check(body.ink.get_shader_parameter("outfit")==["","jade","ember"].find(suit),"change costume")
	check(game.profile.gear==gear and hero.here()==start,"equipment changes leave state alone")
	hero.dress(gear)
	body.set_fold(false)
	for mode in [Figure.IDLE,Figure.WALK,Figure.RUN,Figure.WORK,Figure.TALK]:
		for i in 8:
			var heading=Vector2.DOWN.rotated(i*PI/4.)
			body.animate(0.,heading,mode)
			body.animate(.092,heading,mode)
			var forward=body.basis.z
			check(Vector2(forward.x,forward.z).dot(heading)>.999,"turn in world space")
			var row:=posmod(roundi((body.rotation.y-game.camera.rotation.y)*4./PI),8)
			check(body.figure.frame_coords.y==row,"screen-relative facing")
			var step:=floori(body._phase*8.)%8 if mode in [Figure.WALK,Figure.RUN] else Figure.Ink.IDLE
			check(body.figure.frame_coords.x==step,"ISO8 step or still pose")
			check(body.figure.offset.y==26. and body.figure.texture.get_size()==Vector2(512,512),"sole and cell")
	hero.warp(Vector2(-3.48,2.66))
	hero.heading=Vector2.DOWN
	game.update_view(0.,true)
	game.update_people(0.)
	await shot("village")
	hero.warp(start)
	game.update_view(0.,true)
	game.interact()
	check(game.profile.stage==1,"finish breakfast")
	hero.warp(Vector2(-2.94,.44))
	game.update_view(0.,true)
	game.interact()
	check(game.farewell!=null,"start farewell")
	for mark in [2.64,5.6,8.25,8.65,12.8,16.64]:
		while game.farewell and game.farewell.age<mark:game._process(1./30.)
		check(body.folded==(mark>8.38),"cloth passes to basket")
		await shot("porch-%04d"%roundi(mark*100))
	while game.farewell:game._process(.1)
	game.community.book.open(5)
	await shot("residents")
	check(game.ui.sitter==game.community.book.chosen or DisplayServer.get_name()=="headless","portrait follows resident")
	game.community.book.hide()
	hero.warp(Vector2(122,4.35))
	hero.heading=Vector2.DOWN
	game.update_view(0.,true)
	game.update_people(0.)
	await shot("street")
	print("ACTIONS checks=",count," failures=",errors)
	game.queue_free()
	await process_frame
	await create_timer(.15).timeout
	quit(1 if errors else 0)

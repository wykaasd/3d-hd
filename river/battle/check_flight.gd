extends SceneTree

class View extends Node2D:
	var flight=preload("res://river/battle/flight.gd").new()
	var at=0.
	func _draw():
		flight.draw(self,at)

func _initialize():
	call_deferred("run")

func run():
	if DisplayServer.get_name()=="headless" or not OS.has_environment("RIVER_SHOTS"):
		print("Visual test needs RIVER_SHOTS and a rendering device.")
		quit(0)
		return
	var view=View.new()
	view.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	root.add_child(view)
	var folder=OS.get_environment("RIVER_SHOTS")
	var fails=0
	var frames=0
	var start=Time.get_ticks_msec()
	var times=[0,8,19,25,36,44,55,62,69,76,82,90,98]
	for i in 197:
		view.at=i*.05
		view.queue_redraw()
		await RenderingServer.frame_post_draw
		if i%2==0 and i/2 in times:
			var path=folder.path_join("flight_%02d.png"%(i/2))
			if root.get_texture().get_image().save_png(path)!=OK:fails+=1
			frames+=1
	print("FLIGHT captured=",frames," failures=",fails," elapsed=",Time.get_ticks_msec()-start)
	quit(1 if fails else 0)

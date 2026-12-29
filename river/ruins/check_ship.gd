extends SceneTree
const R=preload("res://river/ruins/sites.gd")
const Boat=preload("res://river/ruins/airship.gd")
const Stage=preload("res://diorama/stage.gd")
const Cast=preload("res://diorama/cast.gd")
var foot=0.
var clock=2.4
var sprinting=false
func avatar():return 1
func _initialize():check.call_deferred()
func check():
	var args=OS.get_cmdline_user_args()
	var stage=Stage.new()
	root.add_child(stage)
	stage.show_set(3)
	var actors=Cast.new()
	actors.setup(self,stage)
	var shots=[
		["berth",R.GATE,508.,38.,7.,25.],
		["boarding",R.GATE,305.,25.,8.,15.],
		["path",Vector2(243,378),508.,38.,7.,25.],
		["falls",Vector2(478,374),508.,38.,7.,25.],
		["close",R.RIDGE_ENTRY,366.,38.,7.,25.],
		["wide",R.GATE,630.,38.,7.,25.]
	]
	for view in shots:
		var p=view[1]
		stage.compose(p,view[2],view[3],view[4],view[5],clock,p)
		Boat.show_ship(stage,clock)
		actors.begin()
		actors.hero(p,0,false,1.)
		actors.finish()
		if args.size()>0 and DisplayServer.get_name()!="headless":
			for j in 4:await RenderingServer.frame_post_draw
			var path=args[0].path_join(view[0]+".png")
			var img=root.get_texture().get_image()
			if img.save_png(path)!=OK:
				printerr("Could not write ",path)
				quit(1)
				return
			print("Saved ",path)
		clock+=1.12
	var boat=stage.zone.get_node(Boat.NAME)
	var ok=boat.visible and boat.get_child_count()>0
	Boat.hide_ship(stage)
	ok=ok and not boat.visible
	Boat.show_ship(stage,clock)
	ok=ok and boat.visible
	stage.show_set(1)
	ok=ok and not boat.is_visible_in_tree()
	print("TIANZHU airship batches=",boat.get_child_count()," visibility=",ok)
	stage.queue_free()
	await process_frame
	quit(0 if ok else 1)

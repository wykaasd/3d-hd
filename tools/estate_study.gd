extends SceneTree
## Isolated study camera for lighting and individual storeys. No game saves.
var out=OS.get_environment("RIVER_SHOTS")
var failed=0
func _initialize():go.call_deferred()
func go():
	var stage=load("res://diorama/stage.gd").new()
	root.add_child(stage)
	var list=OS.get_environment("PLAN_KEYS")
	var ids=list.split(",",false) if list!="" else ["107","108","111","206","218"]
	for label in ids:
		var key=int(label)
		var plan=stage.plan(key)
		if not plan:
			printerr("Empty plan ",key)
			failed+=1
			continue
		stage.show_set(key)
		for t in 2:
			stage.compose(Vector2(0,-5),plan.span,34.,plan.get("angle",0.),25.,5.2,Vector2(0,60))
			stage.illumination(float(t),.06)
			for n in 3:await RenderingServer.frame_post_draw
			if out!="":
				var file=out.path_join(stage.set_name_for(key).get_file()+("_night" if t else "")+".png")
				if root.get_texture().get_image().save_png(file)!=OK:failed+=1
	stage.queue_free()
	await process_frame
	print("ESTATE STUDY failures=",failed)
	quit(0 if failed==0 else 1)

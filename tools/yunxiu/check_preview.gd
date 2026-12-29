extends SceneTree
## Exercise the independent F6 Luoxia scene including portrait zoom, interaction
## controls and the three kinds of overview. Save representative GPU frames.
var errors:=0
var folder:=OS.get_environment("RESULTS")
var preview

func _initialize():
	run.call_deferred()

func expect(condition:bool,note:String)->void:
	if not condition:
		errors+=1
		printerr("FAIL ",note)

func frame(tag:String)->void:
	preview._frame(0.)
	expect(preview.camera.position.is_finite(),tag)
	if DisplayServer.get_name()=="headless" or tag.is_empty():return
	for n in 6:await RenderingServer.frame_post_draw
	var pic:=root.get_texture().get_image()
	pic.save_png(folder.path_join(tag+".png"))
	pic.resize(480,270,Image.INTERPOLATE_LANCZOS)
	pic.save_png(folder.path_join(tag+"-small.png"))

func press(code:Key,ctrl:=false):
	var ev:=InputEventKey.new()
	ev.pressed=true
	ev.keycode=code
	ev.ctrl_pressed=ctrl
	preview._unhandled_input(ev)

func run():
	preview=preload("res://luoxia/preview.tscn").instantiate()
	root.add_child(preview)
	await process_frame
	expect(preview.stage.hiking and preview.stage.horizon,"ridge geometry")
	expect(preview.camera.attributes is CameraAttributesPractical,"kit lens")
	for i in preview.STOPS.size():
		preview.visit(i)
		await frame("stop%d"%i)
	for i in 4:
		press(KEY_2+i)
		expect(preview.close,"inspect")
		await frame("person%d"%i)
	press(KEY_0)
	expect(preview.wide,"overview")
	await frame("overview")
	press(KEY_1)
	for k in 8:
		press(KEY_1+k,true)
		expect(preview.film.manual==k+1,"palette")
		await frame("look%d"%(k+1) if k in [1,5] else "")
	press(KEY_F,true)
	await frame("")
	expect(not preview.camera.attributes.dof_blur_far_enabled,"manual depth")
	press(KEY_H)
	expect(not preview.caption.visible,"clean")
	print("F6 ",preview.STOPS.size()," stops, 4 portraits, 8 presets. Errors ",errors)
	preview.queue_free()
	await process_frame
	await process_frame
	quit(1 if errors else 0)

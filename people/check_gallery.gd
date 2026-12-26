extends SceneTree

# Run with --headless --script res://people/check_gallery.gd for a model check.
# With a display, append -- --shots=<directory> for one PNG per spread.
var gallery
var failures := 0
var output := ""

func _initialize():
	_run.call_deferred()

func _check(ok: bool, message: String):
	if not ok:
		failures += 1
		printerr("FAILED ",message)

func _shot(label: String):
	# One frame also lets queued models from the previous spread be released.
	await process_frame
	if output.is_empty(): return
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	_check(image.save_png(output.path_join(label+".png"))==OK,"write "+label)

func _run():
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shots="): output=arg.trim_prefix("--shots=")
	if not output.is_empty():
		if DisplayServer.get_name()=="headless" or DirAccess.make_dir_recursive_absolute(output)!=OK:
			printerr("Screenshots require a graphical viewport and a writable directory.")
			quit(2)
			return
	gallery=load("res://people/gallery.tscn").instantiate()
	if not gallery.has_method("_open_page"):
		printerr("Gallery script did not load.")
		quit(2)
		return
	root.add_child(gallery)
	var seen := {}
	var models := {}
	_check(gallery.PAGES.size()==28 and gallery.PAGES.size()==4*gallery.ROWS,"four full directory columns")
	for page in gallery.PAGES.size():
		gallery._open_page(page)
		_check(gallery.page==page and gallery.current==gallery.GROUP,"show spread %d" % (page+1))
		_check(gallery.stages.size()==gallery.names.size() and gallery.figures.size()==gallery.names.size(),"matching stage count")
		for i in gallery.figures.size():
			var person: String = gallery.names[i]
			_check(not seen.has(person),"duplicate "+person)
			seen[person]=true
			_check(gallery.stages[i].visible,person+" stage")
			var actor: Node3D = gallery.figures[i]
			var rigs := actor.find_children("*","Skeleton3D",true,false)
			_check(rigs.size()==1 and rigs[0].get_bone_count()==17,person+" skeleton")
			_check(not actor.find_children("*","MeshInstance3D",true,false).is_empty(),person+" geometry")
			var row: Dictionary = gallery.roster[person]
			var model: Node3D = actor if row.has("tang") else actor.get("figure")
			var expected: String = "res://models/tangmen/%s.glb"%row.tang if row.has("tang") else "res://models/people/%s.glb"%row.code
			_check(model!=null and model.scene_file_path==expected,person+" asset")
			_check(not models.has(expected),"duplicate "+expected)
			models[expected]=true
		await _shot("%02d-%s" % [page+1,gallery.PAGES[page][0]])
		for i in gallery.names.size():
			gallery._activate(str(i))
			_check(gallery.current==i and gallery.stages[i].visible,"select "+gallery.names[i])
			_check(gallery.stages.filter(func(stage):return stage.visible).size()==1,"only one portrait")
		gallery._activate("next")
		_check(gallery.page==(page+1)%gallery.PAGES.size() and gallery.current==0,"portrait to next page")
		gallery._activate("all")
	_check(seen.size()==109 and models.size()==109 and gallery.roster.size()==109,"109 distinct characters")
	for person in gallery.roster:
		_check(seen.has(person),"missing "+person)
	gallery._activate("index")
	_check(gallery.index_open,"index opens")
	await _shot("00-人物目录")
	gallery._activate("page/22")
	_check(not gallery.index_open and gallery.names==PackedStringArray(["执枪弟子","锻造弟子","机弩弟子"]),"disciple page")
	gallery._activate("0")
	await _shot("执枪弟子-单人")
	gallery._activate("all")
	var recruits := {}
	for page in range(23,27):
		gallery._activate("next")
		_check(gallery.page==page and gallery.names.size()==(3 if page==26 else 4),"additional disciples on page %d"%(page+1))
		for i in gallery.names.size():
			var recruit = gallery.figures[i]
			var role: String = recruit.code.get_slice("_",1)
			_check(recruit._training_role==role and role in ["guard","smith","bow"],"weapon pose for "+recruit.code)
			recruits[recruit.code]=true
	for role in ["guard","smith","bow"]:
		for number in range(2,3 if role=="smith" else 9):
			_check(recruits.has("tm_%s_%d"%[role,number]),"missing %s %d"%[role,number])
	gallery._activate("next")
	_check(gallery.page==27 and gallery.names==PackedStringArray(["唐明伟","谭祥贵","顾嘉诚","谭博之"]),"Tangmen quartet follows disciples")
	gallery._activate("0")
	gallery._activate("prev")
	_check(gallery.page==26 and gallery.current==2 and gallery.names[gallery.current]=="机弩弟子·八","back to last disciple")
	gallery._activate("index")
	gallery._activate("page/0")
	gallery._activate("0")
	_check(not gallery.index_open and gallery.current==0 and gallery.page==0,"index selection")
	await _shot("阿禾-单人")
	gallery._activate("portrait")
	_check(gallery.close_up and gallery.zoom>2.,"open portrait mode")
	await _shot("阿禾-面容")
	gallery._activate("next")
	_check(gallery.close_up and gallery.current==1,"compare next face")
	gallery._activate("prev")
	gallery._activate("reset")
	_check(not gallery.close_up and gallery.zoom==1.,"reset portrait")
	gallery._activate("prev")
	_check(gallery.current==3 and gallery.page==27,"first to last portrait")
	gallery._activate("clean")
	_check(gallery.clean,"hide lettering")
	gallery._activate("clean")
	gallery._activate("all")
	gallery._activate("next")
	_check(gallery.page==0 and gallery.current==gallery.GROUP,"last to first spread")
	print("GALLERY pages=",gallery.PAGES.size()," names=",seen.size()," models=",models.size()," failures=",failures)
	quit(1 if failures else 0)

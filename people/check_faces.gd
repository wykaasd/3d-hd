extends SceneTree

# Use a graphical driver. Example user arguments after "--":
# --shots=C:/reviews --codes=hero,mother,rider,tm_guard --angle=30
# Omit --codes for the complete gallery. Every run gets a new directory.
const PAPER := Color("f7f1e7")
const INK := Color("213c3b")
const RULE := Color("d6c8b5")
const CELL := Vector2i(480,450)
const PORTRAIT := Vector2i(476,388)
const GRID := Vector2i(4,3)
var studio: SubViewport
var sheet: SubViewport
var plate: Control
var gallery
var angle := 0.
var output := ""
var requested := {}
var selected: Array[Dictionary] = []
var portraits: Array[Texture2D] = []
var start := 0

func _initialize():
	_run.call_deferred()

func _options() -> bool:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shots="):
			output = arg.trim_prefix("--shots=").replace("\\","/")
		elif arg.begins_with("--angle="):
			var degrees := arg.trim_prefix("--angle=")
			if not degrees.is_valid_float(): return false
			angle = degrees.to_float()
		elif arg.begins_with("--codes="):
			for entry in arg.trim_prefix("--codes=").split(",",false):
				requested[entry.strip_edges()] = true
			if requested.is_empty(): return false
		else:
			printerr("Unexpected argument ",arg)
			return false
	return not output.is_empty()

func _new_directory() -> bool:
	if output.is_relative_path(): output = ProjectSettings.globalize_path("res://").path_join(output)
	var stamp := Time.get_datetime_string_from_system().replace(":","").replace("T","_")
	var base := output.path_join("faces_%s_%sdeg" % [stamp,str(angle)])
	output = base
	var version := 1
	while DirAccess.dir_exists_absolute(output):
		version += 1
		output = base+"_"+str(version)
	return DirAccess.make_dir_recursive_absolute(output)==OK

func _prepare():
	# Render at twice the target resolution, independently of desktop DPI.
	studio = SubViewport.new()
	studio.size = PORTRAIT*2
	studio.own_world_3d = true
	studio.render_target_update_mode = SubViewport.UPDATE_DISABLED
	root.add_child(studio)
	gallery = preload("res://people/gallery.tscn").instantiate()
	studio.add_child(gallery)
	gallery.set_process(false)
	gallery.clean = true
	gallery.queue_redraw()
	for layer in gallery.find_children("*","CanvasLayer",true,false): layer.hide()
	var env := studio.find_world_3d().environment
	env.background_mode = Environment.BG_COLOR
	env.background_color = PAPER
	sheet = SubViewport.new()
	sheet.size = CELL*GRID
	sheet.disable_3d = true
	sheet.render_target_update_mode = SubViewport.UPDATE_DISABLED
	root.add_child(sheet)
	plate = Control.new()
	sheet.add_child(plate)
	plate.size = sheet.size
	plate.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	plate.draw.connect(_draw_sheet)

func _collect() -> bool:
	var remaining := requested.duplicate()
	for p in gallery.PAGES.size():
		var names: PackedStringArray = gallery.PAGES[p][2].split(" ")
		for slot in names.size():
			var person := names[slot]
			# A selected preview can run while unrelated pages are being built.
			# A full review must account for every name.
			if not gallery.roster.has(person):
				if not requested.is_empty(): continue
				printerr("Missing roster entry ",person)
				return false
			var row: Dictionary = gallery.roster[person]
			var code: String = row.get("code",row.get("tang"))
			if not requested.is_empty() and not requested.has(code): continue
			remaining.erase(code)
			selected.append({"person":person,"code":code,"page":p,"slot":slot})
	if not remaining.is_empty(): printerr("Unknown codes ",remaining.keys())
	return remaining.is_empty() and not selected.is_empty()

func _capture(entry: Dictionary) -> bool:
	gallery._open_page(entry.page,entry.slot)
	var stage: Node3D = gallery.stages[entry.slot]
	stage.rotation.y = deg_to_rad(angle)
	var rigs := stage.find_children("*","Skeleton3D",true,false)
	if rigs.size()!=1: return false
	var rig := rigs[0] as Skeleton3D
	var head := rig.find_bone("head")
	if head<0: return false
	# A fixed neutral pose and the common 1.30 m head pivot keep the same
	# framing across builds, including child models and the original four.
	rig.reset_bone_poses()
	var unit := rig.to_global(rig.get_bone_global_rest(head).origin).y/1.30
	var camera: Camera3D = gallery.camera
	camera.size = .856*unit
	camera.position = Vector3(0.,1.535*unit,5.)
	camera.rotation = Vector3.ZERO
	studio.render_target_update_mode = SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	var shot := studio.get_texture().get_image()
	if shot==null or shot.is_empty(): return false
	portraits.append(ImageTexture.create_from_image(shot))
	return true

func _draw_sheet():
	plate.draw_rect(Rect2(Vector2.ZERO,plate.size),PAPER)
	for i in portraits.size():
		var entry := selected[start+i]
		var origin := Vector2((i%GRID.x)*CELL.x,floori(float(i)/GRID.x)*CELL.y)
		plate.draw_texture_rect(portraits[i],Rect2(origin+Vector2(2.,2.),Vector2(PORTRAIT)),false)
		plate.draw_string(gallery.brush,origin+Vector2(0.,418.),entry.person,HORIZONTAL_ALIGNMENT_CENTER,CELL.x,27,INK)
		plate.draw_string(gallery.small,origin+Vector2(0.,441.),entry.code,HORIZONTAL_ALIGNMENT_CENTER,CELL.x,15,Color("805741"))
		if i%GRID.x: plate.draw_line(origin,origin+Vector2(0,CELL.y),RULE)
		if i>=GRID.x: plate.draw_line(origin,origin+Vector2(CELL.x,0),RULE)

func _run():
	if DisplayServer.get_name()=="headless" or not _options():
		printerr("Use a graphical driver and -- --shots=<directory> [--codes=hero,mother] [--angle=30]")
		quit(2)
		return
	_prepare()
	if not _collect() or not _new_directory():
		printerr("Cannot prepare face review at ",output)
		quit(2)
		return
	await process_frame
	var count := 0
	var capacity := GRID.x*GRID.y
	var offset := 0
	# Keep the original four Tangmen portraits together on the closing sheet.
	var full_cast := selected.size()==109
	while offset<selected.size():
		start = offset
		portraits.clear()
		var end := mini(start+capacity,selected.size())
		if full_cast and start<105: end=mini(105,end)
		sheet.size=Vector2i(CELL.x*GRID.x,CELL.y*ceili(float(end-start)/GRID.x))
		plate.size=sheet.size
		for i in range(start,end):
			if not await _capture(selected[i]):
				printerr("Cannot render ",selected[i].code)
				quit(1)
				return
		plate.queue_redraw()
		sheet.render_target_update_mode = SubViewport.UPDATE_ONCE
		await RenderingServer.frame_post_draw
		count += 1
		var file := output.path_join("%02d_%s-%s.png" % [count,selected[start].code,selected[start+portraits.size()-1].code])
		var image := sheet.get_texture().get_image()
		if image==null or image.get_size()!=sheet.size or FileAccess.file_exists(file) or image.save_png(file)!=OK:
			printerr("Cannot save ",file)
			quit(1)
			return
		print("Saved ",file)
		offset=end
	print("FACES portraits=",selected.size()," sheets=",count," angle=",angle)
	quit(0)

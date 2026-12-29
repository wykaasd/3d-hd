extends SceneTree
## Blender consumes the engine's final, unmodified heightfield. Re-run from an
## imported editor checkout with --headless --script res://tools/yunxiu/survey_ridge.gd.
## The file is offline construction input, never a substitute for Luoxia's grid.
const PATH="res://blender/yunxiu/ridge"
func _initialize():
	_audit.call_deferred()
func _audit():
	var game=load("res://main.tscn").instantiate()
	game.farewell_preview=true
	root.add_child(game)
	while game.preparing:await process_frame
	game.set_process(false)
	game.music.stop()
	var land=game.ridge.terrain
	var survey={"width":land.W,"depth":land.H,"x":land.ORIGIN.x,"z":land.ORIGIN.y,"density":land.SCALE,
		"profiles":["ground","road_y","distance","reservations","deck"],"stairs":[],"assets":{}}
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(PATH))
	var stream:=FileAccess.open(PATH+"/levels.f32",FileAccess.WRITE)
	for field in survey.profiles:stream.store_buffer(land.get(field).to_byte_array())
	stream.close()
	for stair in land.stairs:
		var a:Vector2=stair.start
		var b:Vector2=a+stair.direction*stair.span
		survey.stairs.append({"start":[a.x,a.y],"end":[b.x,b.y],"width":2*stair.half,"tops":Array(stair.tops)})
	for id in game.ridge.assets:
		var box:AABB=game.ridge.assets[id].get_aabb()
		var p:=box.position
		var q:=box.end
		survey.assets[id]=[p.x,p.y,p.z,q.x,q.y,q.z]
	print("profiles ",land.W,"x",land.H,", ",survey.stairs.size()," stairs, ",survey.assets)
	var data:=FileAccess.open(PATH+"/survey.json",FileAccess.WRITE)
	data.store_string(JSON.stringify(survey," ",true,true)+"\n")
	data.close()
	game.queue_free()
	await process_frame
	await process_frame
	quit()

extends SceneTree

# godot --headless --path . --script res://tools/navigation.gd -- --bake
# Omit --bake to compare every restored cell against current collision rules.
# Increase hero.NAV_VERSION when changing floor or corner rules in code.
func _initialize():
	call_deferred("_audit")

func encode(grid:AStarGrid2D) -> PackedInt32Array:
	var area := grid.region
	var runs := PackedInt32Array()
	for y in area.size.y:
		var x := 0
		while x<area.size.x:
			if not grid.is_point_solid(area.position+Vector2i(x,y)):
				x+=1
				continue
			var first := x
			while x<area.size.x and grid.is_point_solid(area.position+Vector2i(x,y)):
				x+=1
			runs.append(y*area.size.x+first)
			runs.append(x-first)
	return runs

func same(a:AStarGrid2D,b:AStarGrid2D) -> bool:
	if a.region!=b.region:return false
	for y in range(a.region.position.y,a.region.end.y):
		for x in range(a.region.position.x,a.region.end.x):
			var point := Vector2i(x,y)
			if a.is_point_solid(point)!=b.is_point_solid(point):
				printerr("Navigation differs at ",point)
				return false
	return true

func _audit():
	var game=load("res://main.tscn").instantiate()
	# Use the preview start so rebuilding paths cannot load or touch saves.
	game.farewell_preview=true
	root.add_child(game)
	game.set_process(false)
	game.music.stop()
	await process_frame
	var hero=game.hero
	var village=AStarGrid2D.new()
	var town=AStarGrid2D.new()
	var started=Time.get_ticks_usec()
	hero._configure_grid(village,hero.VILLAGE_REGION,.2)
	hero._scan_grid(village,.2,false)
	print("Village scan (ms): ",(Time.get_ticks_usec()-started)/1000.)
	started=Time.get_ticks_usec()
	hero._configure_grid(town,hero.TOWN_REGION,.5)
	hero._scan_grid(town,.5,true)
	print("Town scan (ms): ",(Time.get_ticks_usec()-started)/1000.)
	var baking="--bake" in OS.get_cmdline_user_args()
	if baking:
		var v=encode(village)
		var t=encode(town)
		var out=FileAccess.open(hero.NAV_PATH,FileAccess.WRITE)
		if not out:
			printerr("Could not write ",hero.NAV_PATH)
			quit(1)
			return
		out.store_string(JSON.stringify({"signature":hero._navigation_signature(),
			"checksum":hash([v,t]),"village":Array(v),"town":Array(t)})+"\n")
		out.close()
		print("Baked ",v.size()/2," + ",t.size()/2," horizontal runs.")
	elif not hero.navigation_cached:
		printerr("Cache missing or stale. Run with -- --bake.")
		quit(1)
		return
	hero.village_grid=AStarGrid2D.new()
	hero.town_grid=AStarGrid2D.new()
	started=Time.get_ticks_usec()
	hero._prepare_navigation()
	print("Restore (ms): ",(Time.get_ticks_usec()-started)/1000.)
	if not hero.navigation_cached or not same(village,hero.village_grid) or not same(town,hero.town_grid):
		quit(1)
		return
	print("PASS ",village.region.get_area()+town.region.get_area()," cells match")
	quit(0)

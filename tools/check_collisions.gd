extends SceneTree
## Regressions for crossing corners, scenery and occupied footprints.
const Floor = preload("res://river/floorwalk.gd")
const Stage = preload("res://diorama/stage.gd")
var errors := 0
var checks := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		errors += 1
		printerr("COLLISION ", label)

func indoor() -> bool:
	var floorplan := Floor.new()
	floorplan.load_plan(Stage.plan(10), 0)
	# Both ends are legal. The diagonal grazes the lower right of the bench.
	var start := Vector2(-13.75, 39.25)
	var step := Vector2(1, -1)
	check(floorplan.clear(start) and floorplan.clear(start + step), "invalid bench sample")
	var result: Vector2 = floorplan.slide(start, step, null)
	check(floorplan.segment(start, result, null), "walked through the corner of the bench")
	check(result != start, "should slide along the edge")
	# A narrow partition falls between consecutive nodes in the navigation grid.
	floorplan.load_plan({"blocks": [[0, -49, 1, 101]]}, 0)
	start = Vector2(-2, 0)
	var goal := Vector2(3, 0)
	check(floorplan.slide(Vector2(-.5, 0), Vector2(6, 0), null).x < 0, "walked through a thin wall")
	floorplan.route(start, goal, null)
	check(floorplan.course.is_empty(), "click route passed through a closed wall")
	floorplan.load_plan({"blocks": [[0, -49, 1, 20]]}, 0)
	floorplan.route(start, goal, null)
	check(not floorplan.course.is_empty(), "missing detour around partition")
	for target: Vector2 in floorplan.course:
		check(floorplan.segment(start, target, null), "clipped partition while following detour")
		start = target
	check(start == goal, "detour did not end at destination")
	return true

func outside(game: Node) -> bool:
	game.step = 1
	var mother := Vector2(279, 191)
	var start := mother - Vector2(36, 0)
	var goal := mother + Vector2(40, 0)
	game.relocate(0, start)
	game.view.stage.yaw = 0.
	for i in 8:
		game.tick(.08, Vector2.RIGHT, true)
	check(game.pos.x <= mother.x - 16., "sprinted through Mother at home")
	game.relocate(0, start)
	game.navigate(goal)
	check(not game.road.is_empty(), "no path past Mother")
	var gap := INF
	for i in 120:
		var prev: Vector2 = game.pos
		game.tick([.017, .044, .023][i % 3])
		gap = minf(gap, mother.distance_to(Geometry2D.get_closest_point_to_segment(mother, prev, game.pos)))
		check(game.paths[0].free_at(game.pos), "left walk mask at home")
		if game.road.is_empty():break
	check(gap >= 15.9, "walked through Mother on click, closest distance %.2f" % gap)
	check(game.pos.distance_to(goal) < .01, "detour did not reach the other side")
	game.step = 12
	game.relocate(1, game.C.ECHO_POS[1])
	check(game.pos.distance_to(Vector2(802, 460)) >= 16., "echo recall landed on Tian")
	game.relocate(1, game.C.MOTHER)
	check(game.pos.distance_to(game.C.MOTHER) >= 16., "spawn shared Mother's position")
	return true

func scenery(game: Node) -> bool:
	var rail := Vector2(748, 501)
	var road = game.paths[1]
	check(not road.free_at(rail), "can stand in the paddy bridge rail")
	check(not road.free_at(Vector2(650,195)), "can stand inside the stone lamp")
	check(not game.paths[0].free_at(Vector2(410,143)), "can stand inside the medicine books")
	check(not game.paths[2].free_at(Vector2(2510,325)), "can stand in a bronze bell")
	check(not game.paths[3].free_at(Vector2(823,418)), "can stand inside the pavilion post")
	check(not game.paths[4].free_at(Vector2(1083,640)), "can walk through the shutter fence")
	check(road.line(Vector2(770,460),Vector2(770,535)), "bridge deck obstructed")
	check(not road.restorable(Vector2(-50,-50)), "invalid save position accepted")
	game.snapshots[0]={"version":1,"land":1,"x":rail.x,"y":rail.y,"step":8,"reply":0,"hits":0,"heard":0,"herbs":7,"best":0}
	check(game.valid(game.snapshots[0]), "older save at rail cannot be recovered")
	game.start(0,false)
	check(road.free_at(game.pos) and game.pos.distance_to(rail)<16., "older save did not land nearby")
	game.slot=-1
	game.relocate(1,Vector2(730,501))
	game.view.stage.yaw=0.
	for i in 8:game.tick(.11,Vector2.RIGHT,true)
	check(game.pos.x<742., "sprinted through bridge rail")
	game.navigate(Vector2(770,501))
	check(not game.road.is_empty(), "no way around bridge rail")
	for i in 180:
		game.tick(.054)
		check(road.free_at(game.pos), "walked off the path around the bridge rail")
		if game.road.is_empty():break
	check(game.pos.distance_to(Vector2(770,501))<.1, "did not complete the railing detour")
	return true

func recovery(game: Node) -> bool:
	var samples := 0
	for idx in game.paths.size():
		var map = game.paths[idx]
		var key: String = game.C.LANDS[idx]
		for box in game.footprints[key]:
			for x in range(box[0], box[2]):
				for y in range(box[1], box[3]):
					if map.original_mask.get_pixel(x,y).r <= .55:continue
					var p := Vector2(x,y)
					if not map.restorable(p) or not map.free_at(map.safe(p)):
						printerr("Unrecoverable ", key, " ", p)
						return false
					samples += 1
	print("COLLISION legacy positions=", samples)
	return samples > 0

func _initialize() -> void:
	await process_frame
	check(indoor(), "room checks interrupted")
	var game := preload("res://diorama/game.tscn").instantiate()
	game.set_meta("testing", true)
	game.set_meta("prefix", "user://collision_%d_" % OS.get_process_id())
	root.add_child(game)
	game.set_process(false)
	game.set_process_input(false)
	check(outside(game), "map checks interrupted")
	check(scenery(game), "scenery checks interrupted")
	check(recovery(game), "unsafe legacy position")
	game.queue_free()
	await process_frame
	print("COLLISION checks=", checks, " failures=", errors)
	quit(1 if errors else 0)

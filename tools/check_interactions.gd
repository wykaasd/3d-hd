extends SceneTree
## Run with --headless --script res://tools/check_interactions.gd. No save slot.
var game: Node
var checks := 0
var failures := 0

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("INTERACTION ", message, " ", [game.land, game.pos, game.mode, game.pending])

func object(id: String) -> Array:
	for item in game.objects():
		if item[2] == id:return item
	return []

func travel() -> void:
	for i in 320:
		if game.road.is_empty():break
		var before: Vector2 = game.pos
		var dt: float = [.016, .043, .098][i % 3]
		game.tick(dt)
		check(before.distance_to(game.pos) <= 164. * dt + .01, "teleport on approach")
		check(game.paths[game.land].free_at(game.pos), "crossed obstacle")
	check(game.road.is_empty() and game.pending == "" and not game.following, "unfinished pursuit")

func home() -> bool:
	game.step = 1
	game.relocate(0, game.C.BED)
	var mother := object("npc娘")
	game.pursue(mother)
	check(game.road.size() == 1 and game.road[0].x < mother[0].x, "took the far shoulder")
	travel()
	check(game.mode == "talk" and game.lines[0][0] == "娘", "talk to Mother")
	check(game.can_interact(mother, game.pos), "stopped too far away")
	game.relocate(0, game.C.WAYOUT)
	game.pursue(mother)
	game.keyboard(KEY_E)
	check(game.mode == "walk" and game.pending == "npc娘", "E selected the passing doorway")
	game.keyboard(KEY_TAB)
	check(not game.road and not game.pursuit and not game.pending, "Tab did not cancel")
	game.relocate(0, Vector2(272,162))
	check(not game.paths[0].line(game.pos, mother[0]), "invalid table corner sample")
	game.keyboard(KEY_E)
	check(game.mode == "walk", "E through the table")
	game.pursue(mother)
	check(game.mode == "walk" and game.pending == "npc娘", "clicked through the table")
	travel()
	check(game.mode == "talk" and game.can_interact(mother, game.pos), "did not round the table")
	# Verify a real blocked prop centre can be used from its walkable edge.
	var book := [Vector2(431,134), "翻药谱", "book"]
	check(not game.paths[0].free_at(book[0]) and game.can_interact(book, Vector2(431,155)), "masked prop")
	return true

func field() -> bool:
	game.step = 8
	game.relocate(1, Vector2(785,485))
	var tian := object("npc田叔")
	game.keyboard(KEY_E)
	game.keyboard(KEY_R)
	check(game.mode == "walk", "E/R through the bridge railing")
	game.pursue(tian)
	check(game.mode == "walk" and game.road.size() > 0, "clicked through the railing")
	travel()
	check(game.mode == "talk" and game.can_interact(tian, game.pos), "failed to approach Tian")
	game.keyboard(KEY_ESCAPE)
	game.keyboard(KEY_R)
	check(game.mode == "neighbor" and game.village.npc[1] == "田叔", "R from the clear side")
	game.relocate(1, Vector2(800,510))
	var loot := object("loot2")
	game.keyboard(KEY_E)
	check(not (game.voyage.state.treasure & 4), "picked up loot through a railing")
	game.pursue(loot)
	travel()
	check(bool(game.voyage.state.treasure & 4), "did not collect the reachable loot")
	game.relocate(2, Vector2(402,680))
	var door := object("door8")
	game.keyboard(KEY_E)
	check(game.mode == "walk", "entered inn across the water")
	game.pursue(door)
	check(game.mode == "walk" and game.pending == "door8", "door click skipped the canal")
	travel()
	check(game.mode == "inside" and game.houses.current == 8, "did not enter the requested inn")
	return true

func side_quest() -> bool:
	game.tracking = 0
	game.relocate(1, Vector2(526,342))
	var wheel: Array = game.goal()
	check(wheel[2] == "jobside0_0" and not game.nearby(), "waterwheel across the bank")
	game.keyboard(KEY_TAB)
	check(game.mode == "walk" and game.pending == wheel[2] and game.following, "Tab skipped the bank")
	travel()
	check(game.mode == "talk" and game.can_interact(wheel, game.pos), "did not reach the waterwheel")
	return true

func _initialize() -> void:
	await process_frame
	game = preload("res://diorama/game.tscn").instantiate()
	game.set_meta("testing", true)
	game.set_meta("prefix", "user://interactions_%d_" % OS.get_process_id())
	root.add_child(game)
	game.set_process(false)
	game.set_process_input(false)
	check(home(), "home exercise interrupted")
	check(field(), "field exercise interrupted")
	check(side_quest(), "quest exercise interrupted")
	game.queue_free()
	await process_frame
	print("INTERACTION checks=", checks, " failures=", failures)
	quit(1 if failures else 0)

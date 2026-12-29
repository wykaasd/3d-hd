extends SceneTree

# godot --headless --path . --script res://tools/check_night_tales.gd
# Both presentations use the normal R/E controls and the duel's legal autoplay.
const RIVALS = preload("res://river/village.gd").RIVALS
var prefix = "user://night_tales_%d_%d_" % [OS.get_process_id(), Time.get_ticks_usec()]
var g
var stories = {}
var errors = 0
var checks = 0
var scene = ""

func _initialize():
	run.call_deferred()

func check(ok, label):
	checks += 1
	if not ok:
		errors += 1
		printerr("NIGHT FAIL ", scene, " ", label)
	return ok

func load_stories():
	var data = JSON.parse_string(FileAccess.get_file_as_string("res://story/voyage.json"))
	if not check(data is Dictionary and data.get("night_stories") is Dictionary, "missing night_stories"):
		return
	stories = data.night_stories
	check(stories.size() == RIVALS.size(), "night_stories must cover the RIVALS roster exactly")
	var unique = {}
	for person in RIVALS:
		var story = stories.get(person)
		if not check(story is Dictionary and story.get("after") is Array and not story.after.is_empty(), person + " missing after"):
			continue
		var words = []
		for row in story.after:
			if not check(row is Array and row.size() == 2 and row[0] is String and row[1] is String, person + " invalid page"):
				continue
			check(not row[0].strip_edges().is_empty() and not row[1].strip_edges().is_empty() and row[1].length() <= 48, person + " invalid speaker or text length")
			words.append(row[1])
		var key = JSON.stringify(words)
		check(not unique.has(key), person + " repeats another resident's dialogue")
		unique[key] = person

func restore_memory(data):
	# Use JSON round trips and the regular loader without creating a save file.
	g.snapshots[0] = JSON.parse_string(JSON.stringify(data))
	if not check(g.valid(g.snapshots[0]), "invalid in-memory checkpoint"):
		return false
	g.start(0, false)
	g.slot = -1
	return true

func challenge(person, repeat):
	g.keyboard(KEY_R)
	if not check(g.mode == "neighbor" and g.village.npc[1] == person, person + " could not approach"):
		return false
	g.keyboard(KEY_E)
	if not check(g.mode == "battle" and g.extra_run == repeat and g.duel.fight.id == RIVALS[person], person + " wrong battle"):
		return false
	return check(g.duel.autoplay().won, person + " lost battle")

func visit(person, zone, point):
	g.relocate(zone, point)
	var before = g.voyage.state.duplicate(true)
	if not challenge(person, false):
		return false
	if g.mode == "talk":
		var expected = stories.get(person)
		if expected is Dictionary:
			check(g.after == "event_outro" and g.lines == expected.get("after"), person + " wrong victory dialogue")
		for i in g.lines.size():
			if not check(g.mode == "talk" and g.page == i, person + " missing page " + str(i)):
				return false
			g.keyboard(KEY_E)
	else:
		check(false, person + " missing victory dialogue")
	if not check(g.mode == "walk", person + " did not return to field"):
		return false
	var state = g.voyage.state
	check(state.neighbors.has(person) and state.neighbors.size() == before.neighbors.size()+1, person + " missing first win")
	check(state.xp == before.xp+12 and state.cash == before.cash+30 and state.battles == before.battles+1, person + " incorrect reward")
	check(g.step == 10 and state.journal == before.journal and state.event == before.event, person + " changed main story")
	var checkpoint = g.snapshots[0].duplicate(true)
	checkpoint.land = zone
	checkpoint.x = g.pos.x
	checkpoint.y = g.pos.y
	g.enrich_save(checkpoint)
	if not restore_memory(checkpoint):
		return false
	before = g.voyage.state.duplicate(true)
	if not check(before.neighbors.has(person) and before.night, person + " forgotten on reload"):
		return false
	if not challenge(person, true):
		return false
	return check(g.mode == "walk" and g.voyage.state == before, person + " repeat changed progress or replayed victory dialogue")

func play():
	if not check(g.test_mode and g.slot_prefix == prefix and g.voyage.fault == "", "test prefix or scene setup"):
		return
	# Step 10 has the jade and all residents, including the boy at the pavilion.
	var start = g.paths[1].safe(g.C.ENTRIES[1])
	if not restore_memory({"version":1, "step":10, "land":1, "x":start.x, "y":start.y, "herbs":7,
		"heard":0, "hits":0, "reply":0, "best":0, "voyage":{"xp":500, "power":4, "armor":4, "assist":true}}):
		return
	g.keyboard(KEY_T)
	if not check(g.voyage.state.night, "could not switch to night"):
		return
	for zone in range(1, g.C.CAST.size()):
		for npc in g.C.CAST[zone]:
			if RIVALS.has(npc[1]) and not visit(npc[1], zone, npc[2]):
				return
	var s = g.voyage.state
	check(s.neighbors.size() == RIVALS.size() and s.neighbors.has_all(RIVALS.keys()), "incomplete roster")
	check(not FileAccess.file_exists(g.file_path(0)), "unexpected file write")
	print("NIGHT ", scene, " first_wins=", s.neighbors.size(), " rematches=", s.neighbors.size(), " credited_battles=", s.battles)

func run():
	check(RIVALS.size() == 14, "expected 14 residents")
	load_stories()
	for path in ["res://diorama/game.tscn"]:
		scene = path
		g = load(path).instantiate()
		g.set_meta("testing", true)
		g.set_meta("prefix", prefix)
		root.add_child(g)
		g.set_process(false)
		g.set_process_input(false)
		play()
		g.queue_free()
		await process_frame
	print("NIGHT checks=", checks, " failures=", errors)
	quit(1 if errors else 0)

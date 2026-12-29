extends SceneTree

# godot --headless --path . --script res://tools/check_voyage_text.gd
# Exercise the real route selector entirely in memory. No scenes or save slots.
const Tales = preload("res://story/tales.gd")
const Route = preload("res://river/route.gd")
const REPLIES = ["reply_joke", "reply_guard"]
const MILESTONES = ["reed", "kite", "flight", "stag", "shade", "bell", "tide", "letter", "ending"]

var errors = {}
var events = []
var order = {}
var costs = {}
var seen = {}
var opening = [Vector2i.ZERO, Vector2i.ZERO]
var totals = []
var voyage = []
var page_count = 0

func check(ok, where):
	if not ok and not errors.has(where):
		errors[where] = true
		printerr("FAIL ", where)
	return ok

func filled(s):
	return s is String and not s.strip_edges().is_empty()

# (pages, hundredths of a second), matching automatic reading in pixel/adventure.gd.
func pages(data, where, required = false):
	var cost = Vector2i.ZERO
	if not check(data is Array and (not required or not data.is_empty()), where + " expected pages"):
		return cost
	for i in data.size():
		var row = data[i]
		var label = "%s[%d]" % [where, i]
		if not check(row is Array and row.size() == 2 and filled(row[0]) and filled(row[1]), label + " expected [speaker, text]"):
			continue
		var n = row[1].length()
		check(n <= 48, "%s has %d characters" % [label, n])
		cost += Vector2i(1, maxi(315, 146 + 14*n))
	page_count += cost.x
	return cost

func check_opening():
	# Page numbers drive props, speaker turns and sound cues across all three views.
	var cues = {
		"WAKE":{0:"阿禾", 1:"娘", 3:"娘", 5:"娘"},
		"PICK":{0:"阿禾", 1:"阿禾", 2:"山中", 3:"阿禾", 4:"阿禾"},
		"FOUND":{1:"阿禾", 2:"栈道下"}, "OPEN":{2:"回音璧", 4:"阿禾"},
		"HOME":{0:"娘", 2:"娘", 5:"娘"}, "NEXT":{}, "LIST":{},
		"TICKET":{0:"卫执事", 3:"林小竹", 5:"林小竹", 6:"阿禾"},
		"TOKEN":{}, "RETURN":{0:"林小竹", 2:"卫执事"}, "TRIAL":{},
		"SHAME":{0:"量灵台", 1:"卫执事", 2:"围观的少年", 4:"林小竹"},
		"QUIET":{0:"卫执事", 2:"林小竹", 3:"阿禾"},
		"END":{0:"望山亭", 2:"回音璧", 3:"爹", 4:"爹", 5:"阿禾"}
	}
	var constants = Tales.new().get_script().get_script_constant_map()
	var common = Vector2i.ZERO
	for key in cues:
		var data = constants.get(key)
		common += pages(data, key, true)
		for i in cues[key]:
			check(data is Array and i < data.size() and data[i] is Array and data[i].size() == 2 and data[i][0] == cues[key][i],
				"%s[%d] needs %s" % [key, i, cues[key][i]])
	var replies = constants.get("REPLIES")
	if not check(replies is Array and replies.size() == 2, "REPLIES expected two options"):
		return
	for i in 2:
		var branch = pages(replies[i], REPLIES[i], true)
		check(branch.x == 3, REPLIES[i] + " must leave the handkerchief at combined page 5")
		opening[i] = common + branch

func check_story(doc):
	if not check(doc is Dictionary and doc.get("chapters") is Array and doc.get("events") is Array, "expected chapters and events"):
		return
	events = doc.events
	if not check(not events.is_empty() and not doc.chapters.is_empty(), "empty story"):
		return
	for title in doc.chapters:
		check(filled(title), "empty chapter title")
	var previous = 3
	var known = { "reply_joke":true, "reply_guard":true }
	var used = {}
	var pairs = [REPLIES]
	for index in events.size():
		var e = events[index]
		var prefix = "events[%d]" % index
		if not check(e is Dictionary, prefix + " expected object"):
			continue
		for key in ["id", "title", "task", "site", "kind"]:
			check(filled(e.get(key)), prefix + " missing " + key)
		if not filled(e.get("id")):
			continue
		var id = e.id
		check(not order.has(id), id + " duplicate id")
		order[id] = index
		check(str(e.get("task")).length() <= 16, id + " task exceeds 16 characters")
		check(e.get("site") in Route.SITES or e.get("site") in Route.R.POINTS, id + " unknown site")
		check(e.get("kind") in Route.TITLES, id + " unknown kind")
		var chapter = e.get("chapter")
		if check((chapter is int or chapter is float) and chapter == int(chapter), id + " invalid chapter"):
			check(int(chapter) in [previous, previous+1] and (index > 0 or chapter == 3), id + " chapter order")
			previous = int(chapter)
		for key in ["hint", "actor", "flag", "reward", "arg", "requires", "unless"]:
			if e.has(key):
				check(filled(e[key]), id + " invalid " + key)
		for key in ["requires", "unless"]:
			if e.has(key):
				check(known.has(e[key]), "%s %s unknown or later flag %s" % [id, key, e[key]])
				used[e[key]] = true
		if e.has("flag"):
			known[e.flag] = true
		check(filled(e.get("hint")), id + " missing location hint")
		check(e.get("lines", []) != [[e.get("actor"),e.get("task","")+"。"]], id + " still contains the task as dialogue")
		costs[id] = pages(e.get("lines", []), id + ".lines", true) + pages(e.get("after", []), id + ".after")
		if id == "token":
			# The pause after the test result must not move the answers to the wrong speaker.
			var speakers = []
			for page in e.lines:
				speakers.append(page[0])
			check(speakers == ["爹","阿禾","爹","阿禾","爹","阿禾","爹","阿禾","爹","阿禾","爹","娘","阿禾","爹"], "token speaker order")
		if id == "home_letter":
			if not check(e.has("replies") and e.replies is Dictionary, "missing family replies"):
				continue
			check(int(e.get("reply_at", -1)) in range(1, e.lines.size()), "invalid reply insertion")
			for branch in ["study", "truth"]:
				check(known.has(branch), "unknown letter choice " + branch)
				costs[[id, branch]] = pages(e.replies.get(branch), id + "." + branch, true)
				for line in e.replies.get(branch, []):
					check(line[0] in ["娘", "爹"], "unexpected author of reply " + branch)
			check(e.replies.get("study") != e.replies.get("truth"), "identical replies")
		var kind = e.get("kind")
		if kind == "battle":
			check(filled(e.get("arg")), id + " missing battle arg")
		if kind == "flight":
			check(e.get("site") == "airship", id + " must depart from airship")
			known["airborne"] = true
		if kind == "ending" or index == events.size()-1:
			check(kind == "ending" and index == events.size()-1 and not e.has("requires") and not e.has("unless"), id + " expected one unconditional ending at the end")
		if kind != "choice":
			check(not e.has("choices"), id + " unexpected choices")
			continue
		if not check(e.get("choices") is Array and e.choices.size() == 2, id + " expected two options"):
			continue
		var pair = []
		var captions = []
		for opt in e.choices:
			if not check(opt is Dictionary and filled(opt.get("flag")) and filled(opt.get("text")), id + " invalid option"):
				continue
			check(not known.has(opt.flag), id + " reused flag " + opt.flag)
			check(opt.text not in captions, id + " duplicate option text")
			captions.append(opt.text)
			pair.append(opt.flag)
			known[opt.flag] = true
			costs[[id, opt.flag]] = pages(opt.get("lines"), id + "." + opt.flag)
		if pair.size() == 2:
			pairs.append(pair)
	check(previous == doc.chapters.size()+2, "chapter title count")
	for pair in pairs:
		check(used.has(pair[0]) or used.has(pair[1]), "no later condition uses " + str(pair))

func check_errands(doc):
	var route = Route.new()
	route.restore({}, 0)
	route.side_stories = doc.get("side_stories", {})
	var total = Vector2i.ZERO
	var count = 0
	for i in Route.QUESTS.size():
		for j in Route.QUESTS[i][3].size():
			var stage = route.side_task(i)
			var name_id = "side%d_%d" % [i,j]
			if not check(stage.get("id") == name_id, name_id + " wrong errand order"):
				return
			var before = pages(stage.get("lines", []), name_id + ".lines")
			var after = pages(stage.get("after", []), name_id + ".after", true)
			check(stage.kind != "night" or before.x == 0, name_id + " day visitors should see the night prompt first")
			total += before + after
			count += 1
			route.gain_side(i)
	check(count == route.side_stories.size(), "unmapped errand dialogue")
	check(route.completed() == Route.QUESTS.size(), "incomplete errands")
	print("Errands stages=", count, " pages=", total.x, " auto_seconds=", total.y/100.0)
	var night = Vector2i.ZERO
	for person in doc.get("night_stories", {}):
		night += pages(doc.night_stories[person].get("after", []), person, true)
	print("Night pages=", night.x, " auto_seconds=", night.y/100.0)

func check_path(state, reply, milestones):
	var flags = state.flags
	check(flags.has(REPLIES[reply]) and not flags.has(REPLIES[1-reply]), "wrong opening reply")
	# Conditions may only name earlier flags and flags persist. This lets the
	# final state independently predict every eligible event in array order.
	var expected = []
	for e in events:
		if e.has("requires") and not flags.has(e.requires):
			continue
		if e.has("unless") and flags.has(e.unless):
			continue
		expected.append(e.id)
		if e.kind == "choice":
			check(flags.has(e.choices[0].flag) != flags.has(e.choices[1].flag), e.id + " needs exactly one selected option")
	check(expected == state.journal, "event order or eligibility mismatch " + str(flags))
	check(milestones == MILESTONES, "unexpected route %s with %s" % [milestones, flags])

func walk(state, reply, cost, milestones):
	var route = Route.new()
	route.events = events
	route.order = order
	route.restore(state, reply)
	while not route.state.done:
		var e = route.active
		if not check(not e.is_empty(), "dead end " + str(route.state.flags)):
			return
		if not check(e.id not in route.state.journal, "repeated event " + e.id):
			return
		seen[e.id] = true
		cost += costs[e.id]
		if e.id == "home_letter":
			var original = events[order[e.id]]
			var key = "truth" if route.state.flags.has("truth") else "study"
			var expected = original.lines.duplicate()
			var at = int(original.reply_at)
			for i in original.replies[key].size():
				expected.insert(at+i, original.replies[key][i])
			check(e.lines == expected, "wrong family reply " + key)
			cost += costs[[e.id, key]]
			var restored = Route.new()
			restored.events = events
			restored.order = order
			restored.restore(route.state.duplicate(true), reply)
			check(restored.active.lines == expected, "family reply lost on reload")
		if e.site in Route.R.POINTS:
			check(route.state.flags.has("airborne"), e.id + " reached before flight")
		if e.kind == "choice":
			var before_choice = route.state
			for opt in e.choices:
				route.state = before_choice.duplicate(true)
				route.state.flags[opt.flag] = true
				route.end_event(e, reply)
				walk(route.state, reply, cost + costs[[e.id, opt.flag]], milestones.duplicate())
			return
		if e.kind in ["flight", "letter", "ending", "battle"]:
			milestones.append(e.arg if e.kind == "battle" else e.kind)
		route.end_event(e, reply)
	check_path(route.state, reply, milestones)
	voyage.append(cost)
	totals.append(cost + opening[reply])

func report(label, rows):
	var low = rows[0]
	var high = low
	for row in rows:
		low = low.min(row)
		high = high.max(row)
	print("%s pages=%d..%d auto_seconds=%.2f..%.2f" % [label, low.x, high.x, low.y/100.0, high.y/100.0])

func _initialize():
	var json = JSON.new()
	var err = json.parse(FileAccess.get_file_as_string("res://story/voyage.json"))
	if err != OK:
		printerr("voyage.json line ", json.get_error_line(), " ", json.get_error_message())
		quit(1)
		return
	check_opening()
	check_story(json.data)
	check_errands(json.data)
	if errors.is_empty():
		for reply in 2:
			walk({}, reply, Vector2i.ZERO, [])
		for id in order:
			check(seen.has(id), "unreachable " + id)
	if not totals.is_empty():
		report("voyage.json", voyage)
		report("tales.gd + voyage.json", totals)
	print("VOYAGE events=%d routes=%d written_pages=%d errors=%d" % [events.size(), totals.size(), page_count, errors.size()])
	quit(0 if errors.is_empty() else 1)

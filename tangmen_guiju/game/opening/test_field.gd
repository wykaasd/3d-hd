extends SceneTree
## Optional, read-only host check. Exercise the same POI routes, walk mesh
## and button hit regions used by main.gd without creating any real saves.
const World = preload("res://world/field.gd")
const PanelBoard = preload("res://ui/board.gd")
const Host = preload("res://core/run.gd")
const Replay = preload("res://opening/replay.gd")
var world=World.new()
var board=PanelBoard.new()
var scripts=Replay.new()
var err:=""
var emitted:=[]
var walks:=0
var visited:={}
var touched:={}
var panels:=0
var presses:=0
var reset_count:=0
var steps:=0
var farthest:=0

func audit_board(v: Dictionary) -> void:
	if not v.has("board"): return
	board.present(v.board,v.actions)
	panels+=1
	if not board._layout_valid:
		err="layout · "+v.title
		return
	var clickable:={}
	for c in v.board.cells:
		if not c.has("id"): continue
		var point:=Vector2i(int(c.x)-1,int(c.y)-1)
		var loc:=Vector2(point)+Vector2(0.5,0.5)
		var center: Vector2=board._plot.position+loc*board._step
		if board._hit(center)!=point:
			err="cell clipping · "+v.title+" "+str(point)
			return
		var a: Dictionary=board._links.get(point,{})
		if a.get("id","")!=c.id:
			err="wrong assignment · "+v.title+" "+c.id
			return
		var active: bool=not a.get("disabled",false)
		clickable[c.id]=active
		# A press and release must trigger exactly this action, or none if disabled.
		emitted.clear()
		for down in [true,false]:
			var e:=InputEventMouseButton.new()
			e.position=center
			e.button_index=MOUSE_BUTTON_LEFT
			e.pressed=down
			board._gui_input(e)
		if emitted!=([c.id] if active else []):
			err="unexpected pointer signal · "+v.title+" "+c.id+" "+str(emitted)
			return
		presses+=1
	for a in v.actions:
		if a.get("hidden",false) and not a.get("disabled",false) and not clickable.get(a.id,false):
			err="hidden command has no real hitbox · "+v.title+" "+a.id
			return

func move_to(number: int, at: String) -> void:
	var key:=str(number)+"/"+at
	if not world.near(at):
		world.goto_point(at)
		var elapsed:=0
		while not world.destination.is_empty() and elapsed<720:
			world.drive(Vector2.ZERO,0.075,true)
			elapsed+=1
			if elapsed==5 and walks%9==0:
				# Restore a saved position in the middle of the journey and replan.
				var here: Array=world.position_data()
				world.restore_position(here)
				if not world.near(at): world.goto_point(at)
				reset_count+=1
		if not world.near(at):
			err="route failed · "+key+" at "+str(world.position_data())
			return
		farthest=maxi(elapsed,farthest)
		walks+=1
	visited[key]=true

func tour(ids: Array) -> void:
	var r=Host.new()
	r.testing=true
	r.fresh()
	var last:=0
	for id in ids:
		var v: Dictionary=r.v
		if v.map!=last:
			world.enter_map(v.map,v.get("spawn","A"))
			last=v.map
			if not world.near(v.get("spawn","A")):
				err="spawn "+str(v.map)
				return
		else: world.cancel_walk()
		world.set_stage(v.at,v.cast,v.get("fx",""),v.get("cue",""))
		touched[str(v.map)+"/"+v.at]=true
		if not v.remote: move_to(v.map,r.choice(id).get("at",v.at))
		if err!="": return
		audit_board(v)
		if err!="": return
		if not r.commit(id,world.position_data()) or r.fail_msg!="":
			err="commit "+id+" at "+v.title
			return
		steps+=1
	if r.v.act!="第二幕" or r.v.at!="O":
		err="missing transfer"
	else: move_to(r.v.map,r.v.at)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	if DisplayServer.get_name()!="headless":
		printerr("Please run with --headless.")
		quit(1)
		return
	root.add_child(world)
	root.add_child(board)
	board.size=Vector2(990,630)
	board.position=Vector2(23,13)
	board.chosen.connect(func(id):emitted.append(id))
	for line in [scripts.campaign(),scripts.route({"extra":true,"fort":"moss","miss2":2,"miss4":2}),scripts.route({"favors":0,"fort":"skip","doses":["purge","purge","purge","purge","purge","purge","purge"]})]:
		tour(line)
		if err!="":break
	if err!="":printerr("FIELD FAILURE · ",err)
	print("Field · ",steps," commits / ",walks," walks / ",visited.size()," physical POIs / ",touched.size()," targets / ",reset_count," restored en route. Longest ",farthest," ticks.")
	print("Board · ",panels," layouts / ",presses," click pairs. ", "OK" if err=="" else "FAIL")
	board.free()
	world.free()
	quit(0 if err=="" else 1)

extends Node3D

# Public host interface, no global state or input polling.
const Terrain = preload("res://world/terrain.gd")
const Stage = preload("res://world/stage.gd")
const WALK := 6.3
const RUN := 11.8
const GUIDE := 15.6
var index: Dictionary
var terrain: Terrain
var stage: Stage
var point := Vector3.ZERO
var map_number := 0
var focus := ""
var destination := ""
var way: Array[Vector3] = []
var wide := false
var facing := Vector2.DOWN
var miles := 0.0
var walk_time := 0.0
var running := false
var portal_time := 0.0
var low_motion := false
var _crew: Array = []
var _fx := ""
var _cue := ""
var _tableau := false
var _spirit_cut := false

func enter_map(number: int, spawn: String) -> void:
    if index.is_empty(): index = JSON.parse_string(FileAccess.get_file_as_string("res://world/index.json"))
    if number < 1 or number > index.maps.size(): return
    _cancel()
    if number != map_number:
        if is_instance_valid(stage):
            remove_child(stage)
            stage.queue_free()
            stage = null
        map_number = number
        var folder := "res://world/maps/%02d/"%number
        var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(folder+"walk-data.json"))
        terrain = Terrain.new()
        terrain.build(number,index.maps[number-1],data)
        if DisplayServer.get_name()!="headless":
            stage = Stage.new()
            add_child(stage)
            stage.setup(terrain,folder,data)
    wide = false
    _tableau = false
    _spirit_cut = false
    point = terrain.target(spawn)
    facing = Vector2.DOWN
    miles = 0.0
    walk_time = 0.0
    focus = spawn if terrain.anchors.has(spawn) else "A"
    _fx = ""
    _cue = ""
    _crew = []
    if stage:
        stage.map_layout(false)
        stage.reset(point)
        stage.perform(focus,_crew,_fx,_cue)
        _show(0.)

func set_stage(target: String, cast: Array, fx: String, cue: String) -> void:
    if terrain == null: return
    if not terrain.anchors.has(target): target = focus
    if target == focus and _crew == cast and fx == _fx and _cue == cue: return
    if target!=focus: _cancel()
    focus = target
    _crew = cast.duplicate()
    _fx = fx
    _cue = cue
    # The third phase is presented by the host as remote pages. Keep the
    # physical save and the signal to interact separate from these cutaways.
    var next_cut := map_number==6 and target in ["K","L","M","N"] and (fx=="魂" or "残魂" in cast)
    var prior_cut := _spirit_cut
    _spirit_cut = next_cut
    _tableau = next_cut or (map_number==6 and target=="J" and (fx=="魂" or prior_cut))
    if stage:
        if next_cut!=prior_cut: stage.crossing()
        if _tableau: stage.reset(terrain.target(focus))
        elif prior_cut: stage.reset(point)
        stage.perform(focus,_crew,_fx,_cue)
        _show(0.)

func highlight(target: String) -> void:
    if stage and stage.target!=target and terrain.anchors.has(target):
        stage.highlight(target)

func _cancel() -> void:
    way.clear()
    destination = ""
    portal_time = 0.

func cancel_walk() -> void:
    _cancel()
    if stage: stage.mark_route(way)

func goto_point(letter: String) -> void:
    if not terrain or not terrain.anchors.has(letter): return
    if destination == letter and not way.is_empty(): return
    _cancel()
    _tableau = false
    way = terrain.route(point,letter)
    if not way.is_empty(): destination = letter
    if stage: stage.mark_route(way)

func drive(dir: Vector2, dt: float, run: bool) -> void:
    if not terrain or dt <= 0.: return
    var span := minf(dt,.20)
    var old := point
    running = run or (not way.is_empty() and dir.length_squared()<=.0004)
    if dir.length_squared() > .0004:
        _tableau = false
        if not way.is_empty(): cancel_walk()
        facing = dir.normalized()
        point = terrain.walk(point,dir.limit_length()*(RUN if run else WALK)*span)
    elif not way.is_empty():
        _march(span,run)
    var d := point.distance_to(old)
    if d>.0001 and d < 5.:
        miles += d
        walk_time = .105
    else:
        walk_time = maxf(0.,walk_time-span)
    _show(span)

func _march(dt: float,run: bool) -> void:
    var left := (GUIDE*1.32 if run else GUIDE)*dt
    var advanced := false
    while left>.0005 and not way.is_empty():
        var end := way[0]
        if terrain.crossing(point,end):
            if portal_time <= 0.:
                portal_time = .32
                if stage: stage.crossing()
            portal_time = maxf(0.,portal_time-dt)
            if portal_time>0.: break
            point = end
            if stage: stage.reset(point)
            way.pop_front()
            advanced = true
            break
        var delta := Vector2(end.x-point.x,end.z-point.z)
        var dist := delta.length()
        if dist>.001: facing = delta/dist
        var step := minf(left,dist)
        var next := terrain.walk(point,delta.normalized()*step)
        if step>=dist-.0001 and next.distance_to(end)<.02:
            point = end
            way.pop_front()
            advanced = true
        elif next.distance_squared_to(point)<.00000001:
            # A movable blocker, if one is later added, must never cause a warp.
            _cancel()
            advanced = true
            break
        else:
            point = next
        left -= step
    if way.is_empty():
        destination = ""
    if advanced and stage: stage.mark_route(way)

func near(letter: String) -> bool:
    if not terrain or not terrain.anchors.has(letter): return false
    var q := terrain.target(letter)
    if point.distance_squared_to(q) > 2.75*2.75 or absf(point.y-q.y)>.78: return false
    return point.is_equal_approx(q) or terrain.travel(point,q)

func position_data() -> Array:
    return [point.x,point.y,point.z]

func restore_position(pos: Array) -> void:
    if not terrain or pos.size()!=3: return
    for n in pos:
        if not (n is float or n is int): return
    cancel_walk()
    point = terrain.restore(Vector3(pos[0],pos[1],pos[2]))
    walk_time = 0.
    if stage:
        stage.reset(point)
        _show(0.)

func overview(enable: bool, overlay:=false, labels:=true) -> void:
    if stage: stage.map_layout(enable,overlay,labels)
    wide = enable
    _show(0.)

func _show(dt: float) -> void:
    if stage:
        stage.reduced = low_motion
        if _tableau and not wide:
            stage.follow(terrain.target(focus),Vector2.UP,false,miles,false,dt,false)
        else: stage.follow(point,facing,walk_time>0.,miles,wide,dt,running)

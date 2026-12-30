extends RefCounted
## A tour uses the actual Field and the normal on-foot movement loop. Only
## the crossing between paired thresholds loads a map. Visiting a map is
## independent of committing an action in the story.
const Roads=preload("res://world/passages.gd")
const Field=preload("res://world/field.gd")
const Duty=preload("res://world/duties.gd")
signal departed
signal crossed(region:int,light:String)
signal returned
signal arrived(place:String)
signal notice(text:String)

var field:Field
var active:=false
var standalone:=false
var story_map:=0
var story_pin:=""
var returning:=false
var roads:Array[Dictionary]=[]
var goal_map:=0
var goal:=""
var leg:=""
var blocked_gate:=""
var holding:=0.
var hour:=""
var talking:Duty

func bind(level:Field,region:=0,at:="") -> void:
    stop()
    field=level
    standalone=region==0
    active=standalone and is_instance_valid(field)
    story_map=region
    story_pin=at
    blocked_gate=""
    hour=""
    if field:_beacons()

func begin() -> void:
    if active:return
    departed.emit()
    active=true
    field.cancel_walk()
    field.set_stage(field.focus,[],light(), "")
    _beacons()

func snapshot() -> Dictionary:
    if not active:return {}
    return {"map":field.map_number,"pos":field.position_data()}

func restore(data:Dictionary) -> bool:
    if not Roads.valid_save(data):return false
    active=true
    field.enter_map(data.map,"A")
    field.restore_position(data.pos)
    _set_level("A")
    return true

func light() -> String:
    match field.map_number:
        3:return "毒" if hour.is_empty() else hour
        5:return "夜"
        6:return "血"
    return hour

func _beacons() -> void:
    if not field or not field.stage:return
    field.stage.beacon.visible=not active or leg!=""
    if active and leg!="": field.highlight(leg)

func _set_level(entry:String) -> void:
    var fx:=light()
    field.set_stage(entry,[],fx,"")
    _beacons()
    crossed.emit(field.map_number,fx)

func _cross(road:Dictionary) -> void:
    blocked_gate=road.entry
    holding=0.
    field.enter_map(road.map,road.entry)
    _set_level(road.entry)
    if field.stage:field.stage.crossing()

func _threshold(at:String) -> Vector3:
    if not roads.is_empty():return Roads.THRESHOLDS.get(str(field.map_number)+at,field.terrain.target(at))
    return field.terrain.target(at)

func _walk(at:String) -> bool:
    leg=at
    field.goto_point(at)
    if _threshold(at)!=field.terrain.target(at):
        if not field.way.is_empty() or field.point.is_equal_approx(field.terrain.target(at)):
            field.way.append(_threshold(at))
            field.destination=at
            if field.stage:field.stage.mark_route(field.way)
    _beacons()
    if not field.way.is_empty() or field.point.is_equal_approx(field.terrain.target(at)):return true
    stop()
    notice.emit("此处无法起步，请先走回路面。")
    return false

func stop() -> void:
    end_talk()
    if leg!="" and is_instance_valid(field): field.cancel_walk()
    goal_map=0
    goal=""
    leg=""
    returning=false
    roads.clear()
    holding=0.
    _beacons()

func go(region:int,key:String,home:=false) -> bool:
    if region<1 or region>Roads.NAMES.size() or not field.index.maps[region-1].points.has(key):return false
    var plan:=Roads.itinerary(field.map_number,region)
    if field.map_number!=region and plan.is_empty():return false
    stop()
    begin()
    goal_map=region
    goal=key
    roads=plan
    returning=home
    return _walk(roads[0].gate if not roads.is_empty() else goal)

func home() -> bool:
    if standalone or not active:return false
    return go(story_map,story_pin,true)

func pass_gate() -> bool:
    var door:=Roads.nearby(field)
    if door.is_empty():
        notice.emit("靠近门口或渡口后按 F。按 N 可在舆图上选路。")
        return false
    if door.has("inner"):return go(6,door.entry)
    stop()
    begin()
    field.cancel_walk()
    _cross(door)
    _beacons()
    return true

func talk() -> bool:
    if talking:
        end_talk()
        return true
    if not field.stage:return false
    var person:=field.stage.people.nearest()
    if not person:
        notice.emit("走近一位门人，按 C 交谈。")
        return false
    stop()
    field.cancel_walk()
    talking=person
    field.stage.people.chatting=person
    var delta:=person.pos-field.point
    field.facing=Vector2(delta.x,delta.z).normalized()
    return true

func end_talk() -> void:
    if not talking:return
    talking=null
    if is_instance_valid(field) and field.stage:field.stage.people.chatting=null

func _arrive() -> void:
    if not field.point.is_equal_approx(_threshold(leg)):
        stop()
        notice.emit("行程中断，可按 N 重新选路。")
        return
    if not roads.is_empty():
        var road:Dictionary=roads.pop_front()
        _cross(road)
        _walk(roads[0].gate if not roads.is_empty() else goal)
        return
    var resume:=returning
    var place:String=field.terrain.info.points[goal].label
    stop()
    if resume:
        active=false
        _beacons()
        returned.emit()
    else:arrived.emit(place)

func _through_door(dir:Vector2,dt:float) -> void:
    if dir.length_squared()<.04:
        holding=0.
        blocked_gate=""
        return
    var road:=Roads.nearby(field)
    if road.is_empty():
        blocked_gate=""
        holding=0.
        return
    var outward:Vector2=road.direction
    var delta:=field.point-field.terrain.target(road.gate)
    var distance:=Vector2(delta.x,delta.z)
    var centred:=absf(distance.cross(outward))<1.09 and distance.dot(outward)>.46
    var threshold:Vector3=Roads.THRESHOLDS.get(str(field.map_number)+road.gate,Vector3.INF)
    if threshold.is_finite():
        var depth:=(field.point.z-threshold.z)*outward.y
        centred=absf(distance.x)<1.05 and depth>-.9
    if blocked_gate==road.gate or not centred or dir.normalized().dot(outward)<.85:
        holding=0.
        return
    holding+=minf(dt,.2)
    if holding>.18: pass_gate()

func drive(dir:Vector2,dt:float,run:bool,allow_gate:=true) -> void:
    if talking:
        if dir.length_squared()>.001:end_talk()
        else:
            field.drive(Vector2.ZERO,dt,false)
            return
    if leg!="" and dir.length_squared()>.001:stop()
    field.drive(dir,dt,run)
    if leg!="":
        if field.way.is_empty():_arrive()
    elif allow_gate and not field.wide:
        _through_door(dir,dt)

func goal_label() -> String:
    if goal.is_empty():return ""
    return field.index.maps[goal_map-1].points[goal].label

func nearest_pin() -> String:
    var label:=field.focus
    var distance:=INF
    for k in field.terrain.anchors:
        var d:=field.point.distance_squared_to(field.terrain.target(k))
        if d<distance:
            distance=d
            label=k
    return label

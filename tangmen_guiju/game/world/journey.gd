extends RefCounted
## Route and movement share a single collision surface. District changes
## only update signage, ambient cues and the current address for saves.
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
var goal_map:=0
var goal:=""
var leg:=""
var hour:=""
var talking:Duty

func bind(level:Field,region:=0,at:="") -> void:
    stop()
    field=level
    standalone=region==0
    active=standalone and is_instance_valid(field)
    story_map=region
    story_pin=at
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
    if active and leg!="": field.highlight(leg,goal_map)

func _set_level(entry:String) -> void:
    var fx:=light()
    if field.stage:field.stage.perform(entry,[],fx,"")
    field.focus=entry
    _beacons()
    crossed.emit(field.map_number,fx)

func _locate() -> void:
    var n:=field.world.district(field.point)
    if n==0 or n==field.map_number:return
    field.select_region(n)
    _set_level(nearest_pin())

func stop() -> void:
    end_talk()
    if leg!="" and is_instance_valid(field): field.cancel_walk()
    goal_map=0
    goal=""
    leg=""
    returning=false
    _beacons()

func go(region:int,key:String,home:=false) -> bool:
    if region<1 or region>Roads.NAMES.size() or not field.world.anchors.has(str(region)+key):return false
    stop()
    begin()
    goal_map=region
    goal=key
    leg=goal
    returning=home
    field.goto_point(key,region)
    _beacons()
    if not field.way.is_empty() or field.point.is_equal_approx(field.address(key,region)):return true
    stop()
    notice.emit("此处无法起步，请先走回路面。")
    return false

func home() -> bool:
    if standalone or not active:return false
    return go(story_map,story_pin,true)

func pass_gate() -> bool:
    var door:=Roads.nearby(field)
    if door.is_empty():
        notice.emit("靠近门口或渡口后按 F。按 N 可在舆图上选路。")
        return false
    return go(door.map,door.entry)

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
    if not field.point.is_equal_approx(field.address(goal,goal_map)):
        stop()
        notice.emit("行程中断，可按 N 重新选路。")
        return
    var resume:=returning
    var place:String=goal_label()
    stop()
    if resume:
        active=false
        _beacons()
        returned.emit()
    else:arrived.emit(place)

func drive(dir:Vector2,dt:float,run:bool,allow_roam:=true) -> void:
    if talking:
        if dir.length_squared()>.001:end_talk()
        else:
            field.drive(Vector2.ZERO,dt,false)
            return
    if leg!="" and dir.length_squared()>.001:stop()
    field.drive(dir,dt,run)
    if not active and allow_roam and dir.length_squared()>.001 and not field.wide:
        var n:=field.world.district(field.point)
        if (n==0 and not field.world.lane_name(field.point).is_empty()) or (n>0 and n!=field.map_number):
            begin()
    if active:_locate()
    if leg!="" and field.way.is_empty():_arrive()

func goal_label() -> String:
    if goal.is_empty():return ""
    return field.world.landmarks(goal_map)[goal].label

func nearest_pin() -> String:
    var label:=field.focus
    var distance:=INF
    for k in field.terrain.anchors:
        var d:=field.point.distance_squared_to(field.address(k))
        if d<distance:
            distance=d
            label=k
    return label

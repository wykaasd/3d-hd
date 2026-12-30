extends RefCounted
## Each road has two named thresholds. Only a gate facing a map boundary
## can be walked through by holding a direction. Boats always require F.
const MOON=preload("res://world/moon_gate.gd")
const BRIDGE=preload("res://world/valley_road.gd")
const THRESHOLDS:={"1L":BRIDGE.HIGH,"2A":BRIDGE.LOW,"2D":MOON.ORIGIN}
const NAMES := ["百机坪","百毒谷前院","百毒谷后山","唐门外堡","药庐内室","月圆血室"]
const ROADS := [
    [1,"L",2,"A","入谷山道",Vector2.UP,Vector2.DOWN],
    [1,"K",4,"K","驿船",Vector2.ZERO,Vector2.ZERO],
    [2,"B",4,"A","回谷车",Vector2.LEFT,Vector2.LEFT],
    [2,"C",3,"A","后山栈道",Vector2.UP,Vector2.DOWN],
    [2,"D",5,"A","药庐月门",Vector2.UP,Vector2.DOWN],
    [3,"N",4,"L","运炭船",Vector2.ZERO,Vector2.ZERO],
    [5,"N",6,"A","地下石门",Vector2.UP,Vector2.DOWN]
]
const DEFAULT_STOP := ["N","O","E","J","B","B"]

static func exits(region:int) -> Array[Dictionary]:
    var roads:Array[Dictionary]=[]
    for r in ROADS:
        if r[0]==region:
            roads.append({"map":r[2],"gate":r[1],"entry":r[3],"name":r[4],"direction":r[5]})
        elif r[2]==region:
            roads.append({"map":r[0],"gate":r[3],"entry":r[1],"name":r[4],"direction":r[6]})
    return roads

static func itinerary(region:int,goal:int) -> Array[Dictionary]:
    var result:Array[Dictionary]=[]
    if region==goal:return result
    var queue:=[region]
    var parents:={region:[]}
    while not queue.is_empty():
        var current:int=queue.pop_front()
        for road in exits(current):
            if parents.has(road.map):continue
            parents[road.map]=[current,road]
            if goal==road.map:
                while goal!=region:
                    result.push_front(parents[goal][1])
                    goal=parents[goal][0]
                return result
            queue.append(road.map)
    return result

static func label(road:Dictionary) -> String:
    if road.has("inner"): return road.name
    return NAMES[road.map-1]

static func nearby(field) -> Dictionary:
    var paths:=exits(field.map_number)
    if field.map_number==6:
        paths.append({"map":6,"gate":"J","entry":"K","name":"进入识海","inner":true,"direction":Vector2.ZERO})
        paths.append({"map":6,"gate":"K","entry":"J","name":"离开识海","inner":true,"direction":Vector2.ZERO})
    for road in paths:
        if field.near(road.gate):return road
        var door:Vector3=THRESHOLDS.get(str(field.map_number)+road.gate,Vector3.INF)
        if door.is_finite() and field.point.distance_to(door)<3.35 and field.terrain.travel(field.point,door):return road
    return {}

static func valid_save(data:Variant) -> bool:
    if not data is Dictionary or not data.get("map") is int or data.map<1 or data.map>NAMES.size():return false
    if not data.get("pos") is Array or data.pos.size()!=3:return false
    for v in data.pos:
        if typeof(v) not in [TYPE_FLOAT,TYPE_INT] or not is_finite(float(v)):return false
    return true

extends RefCounted
## Signposts offer optional guided walks. Actual paths and junctions are
## defined by the global graph, even for destinations in another district.
const MOON=preload("res://world/moon_gate.gd")
const BRIDGE=preload("res://world/valley_road.gd")
const THRESHOLDS:={"1L":BRIDGE.HIGH,"2A":BRIDGE.LOW,"2D":MOON.ORIGIN}
const NAMES := ["百机坪","百毒谷前院","百毒谷后山","唐门外堡","药庐内室","月圆血室"]
const ROADS := [
    [1,"L",2,"A","入谷长桥"],
    [1,"B",4,"K","松风古道"],
    [1,"K",5,"A","驿道"],
    [2,"B",4,"L","西市水桥"],
    [2,"C",3,"A","后山栈道"],
    [2,"D",5,"E","月门药径"],
    [3,"L",6,"H","北岭吊桥"],
    [2,"L",5,"A","柴棚小桥"],
    [3,"N",4,"H","西峰石径"],
    [5,"N",6,"A","藏灯石廊"]
]
const DEFAULT_STOP := ["N","O","E","J","B","B"]

static func exits(region:int) -> Array[Dictionary]:
    var roads:Array[Dictionary]=[]
    for r in ROADS:
        if r[0]==region:
            roads.append({"map":r[2],"gate":r[1],"entry":r[3],"name":r[4]})
        elif r[2]==region:
            roads.append({"map":r[0],"gate":r[3],"entry":r[1],"name":r[4]})
    return roads

# The pharmacy landing has two roads. Match the default F destination
# in both maps, using the same order as nearby().
static func signposts(region:int) -> Dictionary:
    var signs:={}
    for road in exits(region):
        if not signs.has(road.gate):signs[road.gate]=label(road)
    return signs

static func label(road:Dictionary) -> String:
    if road.has("inner"): return road.name
    return NAMES[road.map-1]

static func nearby(field) -> Dictionary:
    var paths:=exits(field.map_number)
    if field.map_number==6:
        paths.append({"map":6,"gate":"J","entry":"K","name":"进入识海","inner":true})
        paths.append({"map":6,"gate":"K","entry":"J","name":"离开识海","inner":true})
    for road in paths:
        if field.near(road.gate):return road
        var door:Vector3=THRESHOLDS.get(str(field.map_number)+road.gate,Vector3.INF)
        if door.is_finite() and field.point.distance_to(door+field.offset())<3.35 and field.world.travel(field.point,door+field.offset()):return road
    return {}

static func valid_save(data:Variant) -> bool:
    if not data is Dictionary or not data.get("map") is int or data.map<1 or data.map>NAMES.size():return false
    if not data.get("pos") is Array or data.pos.size()!=3:return false
    for v in data.pos:
        if typeof(v) not in [TYPE_FLOAT,TYPE_INT] or not is_finite(float(v)):return false
    return true

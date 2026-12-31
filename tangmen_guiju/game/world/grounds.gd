extends RefCounted

# The stone piers and the three new courtyard houses share dimensions with
# manual movement, saved-position recovery and the guide's walkable graph.
# 外缘、原标高、踏面宽、级数、单级高。走图脚底和可见台阶同用此表。
const TERRACES := {
    1: [[Rect2(11.70,30.36,9.2,9.20),2.4,.53,3,.22]],
    2: [[Rect2(39.12,20.05,11.8,9.46),2.4,.62,3,.20]],
    3: [[Rect2(62.68,7.62,12.7,6.60),4.8,.56,3,.23]],
    4: [[Rect2(63.65,21.64,11.08,11.02),2.4,.61,4,.20]],
}
# 花台在两条通路之间的角落，给半径 0.32 米的足圈留出净空。
const BEDS := {
    1: [Vector3(10.5,2.4,34.5),Vector3(10.5,2.4,37.5),Vector3(13.5,2.4,31.5),
        Vector3(19.5,2.4,31.5),Vector3(22.5,2.4,34.5),Vector3(22.5,2.4,37.5)],
    2: [Vector3(40.5,2.4,22.5),Vector3(49.5,2.4,22.5),Vector3(40.5,0.,40.5),Vector3(52.5,0.,40.5),
        Vector3(73.5,4.8,7.5),Vector3(82.5,4.8,7.5),Vector3(70.5,4.8,16.5),Vector3(85.5,4.8,16.5),
        Vector3(67.5,2.4,31.5),Vector3(82.5,2.4,31.5)],
    4: [Vector3(61.5,2.4,28.5),Vector3(76.5,2.4,28.5)],
}
const RACKS := [Vector3(70.5,4.8,4.88),Vector3(85.5,4.8,4.88)]
const KILN_BRAZIERS := [Vector3(61.5,4.8,13.5),Vector3(76.5,4.8,13.5)]
const GATE := Vector3(7.5,0.,52.5)
const STANDARD := Vector3(76.5,4.8,4.5)
const PASSAGE := {"x":4.5,"X":10.5,"z":49.5,"Z":52.5,"y":0.,"axis":"","thickness":.32}
const HOMES := [
    [Vector3(34.6,0.,44.2),11.8,5.2,true,true],
    [Vector3(40.5,0.,36.),5.6,3.8,false,false],
    [Vector3(52.5,0.,36.),5.6,3.8,false,false]
]
const STREAM := {"x":55.5,"X":61.5,"z":43.5,"Z":49.5,"y":-1.5,"top":.08}

# GLB 按原始下标引用碰撞数据。保留原数据顺序，渲染与碰撞一起撤掉旧门架。
static func retired(number: int, index: int, shape: Dictionary) -> bool:
    if preload("res://world/layout.gd").opened(number,index,shape):return true
    if number==1: return preload("res://world/court.gd").open_lane(shape) or shape.get("name","") in ["入山幡杆","引路幡","木梆纹"]
    if number==2 and shape.get("name","") in ["药庐柱","药庐额","药庐檐"]:return true
    return number==3 and index>=324 and index<=329

static func upstairs_light(hero: Vector3,light: Vector3) -> bool:
    return hero.y<1.18 and light.z>19.78 and light.x<34.58 and light.y>2.1

static func footprints(number: int) -> Array:
    var result := []
    for p in BEDS.get(number,[]):
        result.append({"x":p.x-.76,"X":p.x+.76,"z":p.z-.74,"Z":p.z+.74,"y":p.y-.03,"top":p.y+1.16})
    if number==3:
        for p in KILN_BRAZIERS:
            result.append({"x":p.x-.59,"X":p.x+.59,"z":p.z-.59,"Z":p.z+.59,"y":p.y,"top":p.y+1.55})
    if number==1:
        result.append_array(preload("res://world/court.gd").footprints())
        var pole:=STANDARD
        result.append({"x":pole.x-.15,"X":pole.x+.15,"z":pole.z-.15,"Z":pole.z+.15,"y":pole.y,"top":pole.y+6.})
        for dx in [-7.4,-3.,3.,7.4]:
            var x: float = GATE.x+dx
            result.append({"x":x-.4,"X":x+.4,"z":GATE.z-.87,"Z":GATE.z+.87,"y":0.,"top":5.6})
    if number==2:
        result.append_array(preload("res://world/moon_gate.gd").jambs())
        result.append(STREAM)
        for p in RACKS:
            result.append({"x":p.x-1.82,"X":p.x+1.82,"z":p.z-.36,"Z":p.z+.36,"y":p.y,"top":p.y+1.39})
        for house in HOMES:
            var p: Vector3=house[0]
            var dx: float=(house[2] if house[3] else house[1])*.5+.12
            var dz: float=(house[1] if house[3] else house[2])*.5+.12
            result.append({"x":p.x-dx,"X":p.x+dx,"z":p.z-dz,"Z":p.z+dz,"y":p.y,"top":p.y+3.})
    return result

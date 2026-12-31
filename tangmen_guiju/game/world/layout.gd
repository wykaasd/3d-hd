extends RefCounted
## Metres in one coordinate frame. The old letters are district addresses.
## Z decreases to the north. Every entrance lies on a 3 m centre line.
const OFFSETS := [
    Vector3.ZERO, Vector3(36,0,-84), Vector3(69,0,-168),
    Vector3(-69,0,-105), Vector3(138,0,-96), Vector3(165,0,-177)]
const CENTRE := Vector3(92,0,-57)
const BOUNDS := Rect2(-105.,-211.,390.,306.)
const PANEL:=Rect2(33.,99.,1058.,729.)
const SCREEN:=Vector2(1600.,900.)
const STONE := 0
const PLANK := 1
const GARDEN := 2
const JADE := 3
# Each row is a continuous run. A turn or a change of grade has a flat
# landing. Shared tiles make physical T-junctions on the two ridge trails.
const LANES := [
    ["山门渡",PLANK,Vector3(6,0,60),Vector3(6,0,84)],
    ["入谷长桥",PLANK,Vector3(81,4.8,0),Vector3(81,4.8,-3),Vector3(81,0,-18),Vector3(81,0,-21)],
    ["后山栈道",PLANK,Vector3(81,2.4,-81),Vector3(81,2.4,-108)],
    ["西市水桥",PLANK,Vector3(39,0,-48),Vector3(18,0,-48)],
    ["西峰石径",STONE,Vector3(27,0,-48),Vector3(27,0,-54),Vector3(27,2.4,-66),Vector3(27,2.4,-78),Vector3(27,2.4,-105),Vector3(39,2.4,-105),Vector3(39,2.4,-123),Vector3(72,2.4,-123)],
    ["武堂廊桥",PLANK,Vector3(27,2.4,-78),Vector3(15,2.4,-78)],
    ["松风古道",GARDEN,Vector3(6,2.4,42),Vector3(-15,2.4,42),Vector3(-15,2.4,15),Vector3(-24,2.4,15),Vector3(-24,2.4,-12),Vector3(-12,2.4,-12),Vector3(-12,2.4,-30),Vector3(3,2.4,-30)],
    ["南街引桥",PLANK,Vector3(3,2.4,-30),Vector3(3,0,-42),Vector3(3,0,-51)],
    ["月门药径",GARDEN,Vector3(114,4.8,-78),Vector3(114,4.8,-87),Vector3(132,4.8,-87),Vector3(132,4.8,-69),Vector3(132,2.4,-54),Vector3(132,2.4,-45),Vector3(132,2.4,-27)],
    ["柴棚小桥",PLANK,Vector3(120,2.4,-45),Vector3(132,2.4,-45)],
    ["东廊",STONE,Vector3(132,2.4,-27),Vector3(156,2.4,-27),Vector3(156,2.4,-18),Vector3(183,2.4,-18),Vector3(183,2.4,-36)],
    ["驿道",GARDEN,Vector3(87,4.8,21),Vector3(111,4.8,21),Vector3(111,4.8,6),Vector3(132,4.8,6),Vector3(132,2.4,-12),Vector3(132,2.4,-27)],
    ["藏灯石廊",STONE,Vector3(183,0,-93),Vector3(183,0,-105),Vector3(210,0,-105),Vector3(210,0,-117)],
    ["北岭吊桥",PLANK,Vector3(153,4.8,-156),Vector3(162,4.8,-156),Vector3(162,4.8,-147),Vector3(171,4.8,-147)],
    ["风室连廊",STONE,Vector3(132,4.8,-69),Vector3(141,4.8,-69),Vector3(141,4.8,-57),Vector3(153,4.8,-57)],
    ["听松道",GARDEN,Vector3(-24,2.4,-12),Vector3(-24,2.4,-18),Vector3(-45,2.4,-18),Vector3(-45,2.4,9),Vector3(-36,2.4,9),Vector3(-36,2.4,15),Vector3(-24,2.4,15)],
    ["临水长廊",STONE,Vector3(111,4.8,21),Vector3(138,4.8,21),Vector3(138,4.8,33),Vector3(165,4.8,33),Vector3(165,4.8,6),Vector3(183,4.8,6),Vector3(183,2.4,-9),Vector3(183,2.4,-18)],
    ["荷塘曲桥",PLANK,Vector3(132,4.8,6),Vector3(144,4.8,6),Vector3(144,4.8,15),Vector3(156,4.8,15),Vector3(156,4.8,6),Vector3(165,4.8,6)],
    ["上院石阶",STONE,Vector3(-18,4.8,-99),Vector3(-30,4.8,-99),Vector3(-30,4.8,-108),Vector3(-30,7.2,-120),Vector3(-30,7.2,-126)],
    ["观云径",GARDEN,Vector3(39,2.4,-123),Vector3(24,2.4,-123),Vector3(24,2.4,-138),Vector3(9,7.2,-138),Vector3(9,7.2,-126),Vector3(-18,7.2,-126)],
    ["登堂中阶",STONE,Vector3(-21,7.2,-126),Vector3(-21,7.2,-132),Vector3(-21,12.,-147)],
    ["登堂东阶",STONE,Vector3(-18,7.2,-126),Vector3(-18,7.2,-132),Vector3(-18,12.,-147)],
    ["登堂西阶",STONE,Vector3(-24,7.2,-126),Vector3(-24,7.2,-132),Vector3(-24,12.,-147)],
    ["堂前石坪",STONE,Vector3(-21,12.,-165),Vector3(-21,12.,-168)],
    ["照心阶",JADE,Vector3(204,2.4,-156),Vector3(204,4.8,-162)]
]

# The open courts are all walkable, from edge to edge. Two corners are
# inclusive and refer to cell centres in metres.
const COURTS := [
    ["山门渡",PLANK,Vector3(0,0,81),Vector3(12,0,84)],
    ["上院门庭",STONE,Vector3(-36,7.2,-132),Vector3(-6,7.2,-123)],
    ["祖师台",STONE,Vector3(-42,12.,-165),Vector3(0,12.,-147)],
    ["听松台",GARDEN,Vector3(-45,2.4,-6),Vector3(-33,2.4,6)],
    ["临水台",STONE,Vector3(156,4.8,24),Vector3(168,4.8,36)],
    ["西岭亭",STONE,Vector3(33,2.4,-126),Vector3(45,2.4,-120)]
]
# Additional field landmarks, deliberately separate from story letters.
const STOPS := {
    1:{"R":["听松台",Vector3(-39,2.4,0)],"S":["临水台",Vector3(162,4.8,30)],"T":["山门渡",Vector3(6,0,84)]},
    3:{"O":["西岭亭",Vector3(39,2.4,-123)]},
    4:{"O":["祖师台",Vector3(-21,12.,-159)],"P":["上院门庭",Vector3(-21,7.2,-126)]}
}

# Front steps take the place of the railing at the head of each plaza.
const STEPS:=[Vector3(-21,12.,-168),Vector3(162,4.8,24),Vector3(39,2.4,-126)]

static func origin(n:int) -> Vector3:
    return OFFSETS[n-1]

# Source collisions and meshes use the same exclusions. These were backing
# walls, gates or rock fins closing the former ends of the blockout.
static func opened(n:int,i:int,b:Dictionary) -> bool:
    match n:
        1:
            if i in [92,93,94,101,102,104,105,1645,1646]:return true
            var x:float=(b.x+b.X)*.5
            var z:float=(b.z+b.Z)*.5
            if x<6. and z>=40. and z<=44. and ("竹" in b.get("name","") or b.get("name","")=="剑叶"):return true
        2:return i==40 or (i>=43 and i<=51 and b.get("name","")=="封檐")
        3:return i in [82,118,279,333]
        4:return i==3
        5:return i in [273,470,473,474,477,478] or (i>=480 and i<=490)
        6:return i in [8,154] or i in [10,11,12,13,14] or (i>=78 and i<=83)
    return false

static func corridor(p:Vector3,clearance:float) -> bool:
    var pos:=Vector2(p.x,p.z)
    for lane in LANES:
        for i in range(3,lane.size()):
            var a:Vector3=lane[i-1]
            var b:Vector3=lane[i]
            if pos.distance_squared_to(Geometry2D.get_closest_point_to_segment(pos,Vector2(a.x,a.z),Vector2(b.x,b.z)))<clearance*clearance:
                return true
    return false

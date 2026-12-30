extends RefCounted

# The stone piers and the three new courtyard houses share dimensions with
# manual movement, saved-position recovery and the guide's walkable graph.
const GATE := Vector3(7.5,0.,52.5)
const STANDARD := Vector3(76.5,4.8,4.5)
const PASSAGE := {"x":4.5,"X":10.5,"z":49.5,"Z":52.5,"y":0.,"axis":"","thickness":.32}
const HOMES := [
    [Vector3(34.6,0.,44.2),11.8,5.2,true,true],
    [Vector3(40.5,0.,36.),5.6,3.8,false,false],
    [Vector3(52.5,0.,36.),5.6,3.8,false,false]
]
const STREAM := {"x":55.5,"X":61.5,"z":43.5,"Z":49.5,"y":-1.5,"top":.08}

static func footprints(number: int) -> Array:
    var result := []
    if number==1:
        var pole:=STANDARD
        result.append({"x":pole.x-.15,"X":pole.x+.15,"z":pole.z-.15,"Z":pole.z+.15,"y":pole.y,"top":pole.y+6.})
        for dx in [-7.4,-3.,3.,7.4]:
            var x: float = GATE.x+dx
            result.append({"x":x-.4,"X":x+.4,"z":GATE.z-.87,"Z":GATE.z+.87,"y":0.,"top":5.6})
    if number==2:
        result.append(STREAM)
        for house in HOMES:
            var p: Vector3=house[0]
            var dx: float=(house[2] if house[3] else house[1])*.5+.12
            var dz: float=(house[1] if house[3] else house[2])*.5+.12
            result.append({"x":p.x-dx,"X":p.x+dx,"z":p.z-dz,"Z":p.z+dz,"y":p.y,"top":p.y+3.})
    return result

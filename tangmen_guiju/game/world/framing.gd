extends RefCounted
## 北向实景鸟瞰。按透视投影拟合各层的实际轮廓，在右侧预留地标栏。
const PITCH := 40.
const FOV := 29.
const AREA := Rect2(100., 170., 1080., 602.)
const FULL_AREA := Rect2(87.,62.,1426.,767.)
const VIEW := Vector2(1600.,900.)

# 视野要包住高屋脊、码头的船和临水石阶。远山、云海和环岛的背景松不参与拟合。
static func landmarks(terrain,installed: Array) -> PackedVector3Array:
    var points:=PackedVector3Array(terrain.positions.values())
    for part in installed:
        if String(part.name).ends_with("_OldPine"): continue
        var bounds:AABB=part.transform*part.mesh.get_aabb()
        for i in 8: points.append(bounds.get_endpoint(i))
    match terrain.number:
        1:
            points.append(Vector3(8.,-3.2,65.))
            points.append(Vector3(81.,5.,-13.))
        2:
            points.append(Vector3(25.6,24.,2.3))
            points.append(Vector3(34.7,23.,-1.))
            points.append(Vector3(45.,-.6,72.))
        5: points.append(Vector3(45.,-2.,70.8))
        6: points.append(Vector3(45.,-1.1,65.))
    return points

static func overview(points: PackedVector3Array,area:=AREA) -> Transform3D:
    var axes := Basis(Vector3.RIGHT,deg_to_rad(-PITCH))
    var places := PackedVector3Array()
    for point in points:
        places.append(axes.transposed() * point)
    # 在每个深度平面上，求能把该点放进安全框的相机中心区间。
    # 交集非空时即可拉近相机。这样远端山顶和近端谷口都有独立余量。
    var uv := 2. * tan(deg_to_rad(FOV * .5)) / VIEW.y
    var low := (area.position - VIEW * .5) * uv
    var high := (area.end - VIEW * .5) * uv
    var far := 335.
    var near := 0.
    var origin := Vector3.ZERO
    for i in 16:
        var z := (far + near) * .5
        var a := -Vector2.INF
        var b := Vector2.INF
        for p in places:
            var q := Vector2(p.x, -p.y)
            a = a.max(q - high * (z - p.z))
            b = b.min(q - low * (z - p.z))
        if a.x > b.x or a.y > b.y:
            near = z
        else:
            var mid := (a+b)*.5
            origin = Vector3(mid.x,-mid.y,z)
            far = z
    return Transform3D(axes,axes*origin)

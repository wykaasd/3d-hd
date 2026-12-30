extends RefCounted

# Metres in Godot (X east, Y elevation, Z south). Winding paths and slopes
# are checked against the same physical shapes as our six imported models.
var body_height := 1.8
var radius := .32
var max_step := .35
var rim: Array[Vector2] = []
var graph := AStar3D.new()
var anchors := {}
var positions := {}
var info: Dictionary
var number: int
# 露台的尺寸与可通行的踏步共享定义，格网连通性仍取原始楼层。
var terraces: Array = []
var portal_a := -1
var portal_b := -1

static func outline(shape: Dictionary) -> PackedVector2Array:
    var polygon := PackedVector2Array()
    for p in shape.outline: polygon.append(Vector2(p[0],p[1]))
    return polygon

func build(n: int, spec: Dictionary, world: Dictionary) -> void:
    number = n
    info = spec
    for b in world.solids:
        if not b.has("outline"): continue
        b.polygon = outline(b)
    index_shapes(world.floors,ground_bins)
    if n<=2:index_shapes([preload("res://world/valley_road.gd").floor_at(n)],ground_bins)
    if n==1:
        index_shapes([preload("res://world/grounds.gd").PASSAGE],ground_bins)
        index_shapes(preload("res://world/court.gd").floors(),ground_bins)
    var walls: Array=[]
    for i in world.solids.size():
        if not preload("res://world/grounds.gd").retired(n,i,world.solids[i]):
            walls.append(world.solids[i])
    index_shapes(walls,solid_bins)
    index_shapes(preload("res://world/grounds.gd").footprints(n),solid_bins)
    body_height = world.player.height
    radius = world.player.radius
    max_step = world.player.step
    for i in 8: rim.append(Vector2.RIGHT.rotated(i*PI/4.) * radius)

    for row in spec.grid.size():
        for col in spec.grid[row].size():
            var h := int(spec.grid[row][col])
            if h < 1: continue
            var key: int = row*32+col
            var p := Vector3(col*3.0,(h-1)*2.4,row*3.0)
            graph.add_point(key,p)
            positions[key] = p
            for neighbor in [key-1,key-32]:
                if graph.has_point(neighbor) and p.distance_to(positions[neighbor]) < 3.01:
                    if n==2 and preload("res://world/moon_gate.gd").cut(p,positions[neighbor]):continue
                    graph.connect_points(key,neighbor)
    if n==1:
        # The guide favours the centre span. The eastern side path stays open.
        graph.set_point_weight_scale(18*32+4,1.25)
    for link in spec.stairs:
        var a := cell_id(link[0])
        var b := cell_id(link[1])
        if n == 6 and absf(positions[a].z - positions[b].z)>8.0:
            portal_a = a
            portal_b = b
        graph.connect_points(a,b)
    terraces = preload("res://world/grounds.gd").TERRACES.get(number,[])
    for key in positions:
        var node: Vector3 = positions[key]
        node.y += rise(node.x,node.z)
        positions[key] = node
        graph.set_point_position(key,node)
    for k in spec.points:
        anchors[k] = cell_id(spec.points[k].cell)

func rise(x: float,z: float) -> float:
    for t in terraces:
        var rect: Rect2 = t[0]
        var inset := minf(minf(x-rect.position.x,rect.end.x-x),minf(z-rect.position.y,rect.end.y-z))
        if inset >= 0.:
            return mini(int(inset/float(t[2]))+1,int(t[3]))*float(t[4])
    return 0.

func cell_id(cell: Array) -> int:
    return 32*(int(cell[1])-1)+int(cell[0])-1

func target(letter: String) -> Vector3:
    return positions[anchors.get(letter,anchors.A)]

func crossing(a: Vector3,b: Vector3) -> bool:
    if portal_a < 0: return false
    var p: Vector3 = positions[portal_a]
    var q: Vector3 = positions[portal_b]
    return (a.is_equal_approx(p) and b.is_equal_approx(q)) or (a.is_equal_approx(q) and b.is_equal_approx(p))

func inside(f: Dictionary,x: float,z: float) -> bool:
    if x<f.x-.000001 or x>f.X+.000001 or z<f.z-.000001 or z>f.Z+.000001: return false
    return not f.has("polygon") or Geometry2D.is_point_in_polygon(Vector2(x,z),f.polygon)

func level(f: Dictionary,x: float,z: float) -> float:
    if f.axis=="x": return lerpf(f.y,f.end,(x-f.x)/(f.X-f.x))
    if f.axis=="z": return lerpf(f.y,f.end,(z-f.z)/(f.Z-f.z))
    return f.y


var ground_bins := {}
var solid_bins := {}
func index_shapes(shapes: Array, bins: Dictionary):
    for b in shapes:
        for x in range(floori((b.x-.00001)/3.0),floori((b.X+.00001)/3.0)+1):
            for z in range(floori((b.z-.00001)/3.0),floori((b.Z+.00001)/3.0)+1):
                var key := Vector2i(x,z)
                if not bins.has(key): bins[key] = []
                bins[key].append(b)

func ground(x: float,z: float,h: float) -> float:
    var bin_id := Vector2i(floori(x/3.0),floori(z/3.0))
    var nearby: Array = ground_bins.get(bin_id,[])
    var lift := rise(x,z)
    var best := max_step+.00001
    var y := INF
    for f in nearby:
        if not inside(f,x,z): continue
        var value := level(f,x,z)
        var diff := absf(value+lift-h)
        if diff<best or (f.axis!="" and diff<=max_step):
            best = diff
            y = value
    if is_inf(y): return INF
    for b in solid_bins.get(bin_id,[]):
        if not inside(b,x,z): continue
        var top: float = level(b.slope,x,z)-.29 if b.get("slope") else b.top
        if y<top-.00001 and y+body_height>b.y+.00001: return INF
    for f in nearby:
        if inside(f,x,z):
            var cap := level(f,x,z)
            if cap>y+max_step and cap-f.thickness<y+body_height-.00001: return INF
    return y+lift


# Eight footprint samples plus the centre, including when crossing ramps.
func place(p: Vector3) -> Vector3:
    var y := ground(p.x,p.z,p.y)
    if is_inf(y): return Vector3.INF
    for r in rim:
        if is_inf(ground(p.x+r.x,p.z+r.y,y)): return Vector3.INF
    return Vector3(p.x,y,p.z)

func travel(a: Vector3,b: Vector3) -> bool:
    var delta := Vector3(b.x-a.x,0.,b.z-a.z)
    var steps := maxi(1,ceili(delta.length()/.18))
    var p := a
    for i in range(1,steps+1):
        p = place(a+delta*(float(i)/steps)+Vector3.UP*(p.y-a.y))
        if not p.is_finite(): return false
    return absf(p.y-b.y)<.05

func walk(p: Vector3, move: Vector2) -> Vector3:
    var slice_count := maxi(1,ceili(move.length()/.15))
    var v := Vector3(move.x,0.,move.y)/float(slice_count)
    for _i in slice_count:
        var test := place(p+v)
        if test.is_finite():
            p = test
        elif v.x!=0 and v.z!=0:
            var sx := place(p+Vector3(v.x,0,0))
            var sz := place(p+Vector3(0,0,v.z))
            if sx.is_finite() and (not sz.is_finite() or absf(v.x)>absf(v.z)): p = sx
            elif sz.is_finite(): p = sz
    return p

# Never accept a start through a partition. For a position in an alcove
# explore a small local lattice until a centre is reachable in a straight line.
func _connect(p: Vector3,limit: float) -> int:
    var c := roundi(p.x/3.)
    var r := roundi(p.z/3.)
    var nearest := -1
    var best := limit*limit
    for row in range(maxi(0,r-2),mini(22,r+3)):
        for col in range(maxi(0,c-2),mini(32,c+3)):
            var key: int = row*32+col
            if not positions.has(key): continue
            var q: Vector3 = positions[key]
            var d := p.distance_squared_to(q)
            if d<.000001: return key
            if d >= best: continue
            if travel(p,q):
                best = d
                nearest = key
    return nearest

func route(p: Vector3,letter: String) -> Array[Vector3]:
    var way: Array[Vector3] = []
    if not anchors.has(letter): return way
    var from_id := _connect(p,5.8)
    if from_id < 0:
        var pts := {Vector2i.ZERO:p}
        var queue: Array[Vector2i] = [Vector2i.ZERO]
        var back := {}
        var i := 0
        while i < queue.size() and i<1250:
            var current := queue[i]
            i += 1
            var start: Vector3 = pts[current]
            if i>1:
                from_id = _connect(start,2.2)
                if from_id>=0:
                    while current!=Vector2i.ZERO:
                        way.push_front(pts[current])
                        current = back[current]
                    break
            for dv in [Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]:
                var following: Vector2i = current+dv
                if pts.has(following): continue
                var delta := Vector3(dv.x,0,dv.y)*.145
                var middle := place(start+delta)
                if not middle.is_finite(): continue
                var end := place(middle+delta)
                if not end.is_finite(): continue
                pts[following] = end
                back[following] = current
                queue.append(following)
    if from_id < 0: return way
    var path := graph.get_id_path(from_id,anchors[letter])
    for id in path:
        var node: Vector3 = positions[id]
        if not node.is_equal_approx(p) or not way.is_empty(): way.append(node)
    return way

func restore(p: Vector3) -> Vector3:
    if not p.is_finite(): return target("A")
    var q := place(p)
    if q.is_finite(): return q
    # A save encoded using integral coordinates may land between steps.
    for i in range(1,13):
        for sign_y in [1.,-1.]:
            q = place(p + Vector3.UP*float(sign_y)*i*.1)
            if q.is_finite(): return q
    var id := graph.get_closest_point(p)
    if id < 0: return target("A")
    return positions[id]

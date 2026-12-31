extends "res://world/terrain.gd"

## One collision surface and one A* graph. Local terrain data stays in its
## authored coordinates, including legacy save slots and NPC patrol paths.
const Layout=preload("res://world/layout.gd")
const District=preload("res://world/terrain.gd")
const DIRS:=[Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT,Vector2i.UP]
var areas:Array[District]=[]
var source:Array[Dictionary]=[]
var lookup:={}
var districts:={}
var cells:={}
var links:={}
var roads:={}
var shoulders:={}
var seams:Array[Array]=[]
var errors:=0

func assemble(book:Dictionary) -> void:
    for i in 8:rim.append(Vector2.RIGHT.rotated(i*PI/4.)*radius)
    for n in range(1,7):
        var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://world/maps/%02d/walk-data.json"%n))
        var area:=District.new()
        areas.append(area)
        source.append(data)
        area.build(n,book.maps[n-1],data)
        var offset:=Layout.origin(n)
        for k in area.positions:
            var id:=n*1000+int(k)
            var p:Vector3=area.positions[k]+offset
            _add(id,p,n)
            graph.set_point_weight_scale(id,area.graph.get_point_weight_scale(k))
        for k in area.positions:
            for other in area.graph.get_point_connections(k):
                if other>k:
                    graph.connect_points(n*1000+int(k),n*1000+other)
        for k in area.anchors:
            anchors[str(n)+k]=n*1000+int(area.anchors[k])
        # Broad phase for footprint samples that fall between cell centres.
        for b in area.ground_bins:
            var bin_key:Vector2i=b+Vector2i(roundi(offset.x/3.),roundi(offset.z/3.))
            lookup[bin_key]=n
    for court in Layout.COURTS:_court(court)
    for lane in Layout.LANES:_lane(lane)
    # A court sharing an edge with a path is a continuous floor. This
    # also joins adjacent flights of the broad stair across their width.
    for cell in roads:
        var a:Dictionary=roads[cell]
        for d in [Vector2i.RIGHT,Vector2i.DOWN]:
            if not roads.has(cell+d):continue
            var b:Dictionary=roads[cell+d]
            if a.axis!=b.axis or not is_equal_approx(a.grade,b.grade) or not is_equal_approx(a.at.y,b.at.y):continue
            var first:int=cells[cell]
            var second:int=cells[cell+d]
            if graph.are_points_connected(first,second):continue
            graph.connect_points(first,second)
            seams.append([first,second])
    for n in Layout.STOPS:
        for k in Layout.STOPS[n]:
            var cell:=grid(Layout.STOPS[n][k][1])
            anchors[str(n)+k]=cells[cell]
            districts[cell]=n
    for cell in roads:_bed(cell)

func _error(message:String) -> void:
    errors+=1
    push_error(message)

static func grid(p:Vector3) -> Vector2i:
    return Vector2i(roundi(p.x/3.),roundi(p.z/3.))

func _add(id:int,p:Vector3,owner:int) -> void:
    var key:=grid(p)
    if cells.has(key):_error("Overlapping centre "+str(key))
    graph.add_point(id,p)
    positions[id]=p
    cells[key]=id
    districts[key]=owner

func _lane(lane:Array,approach:=true) -> void:
    var start:=grid(lane[2])
    var end:=grid(lane[-1])
    if approach and not cells.has(start) and not cells.has(end):
        _error("No approach for "+lane[0])
    for i in range(3,lane.size()):
        var a:Vector3=lane[i-1]
        var b:Vector3=lane[i]
        var span:=grid(b)-grid(a)
        var count:=absi(span.x)+absi(span.y)
        var dir:=span.sign()
        if dir.length_squared()!=1 or count<1:
            _error("Invalid run "+lane[0])
            continue
        var prev:=-1
        for j in count+1:
            var cell:=grid(a)+dir*j
            var p:=Vector3(cell.x*3.,lerpf(a.y,b.y,float(j)/count),cell.y*3.)
            if not cells.has(cell):
                var id:=7000+roads.size()
                _add(id,p,0)
                roads[cell]={"at":p,"kind":lane[1],"name":lane[0],"axis":"","grade":0.}
            var here:int=cells[cell]
            if not p.is_equal_approx(positions[here]):
                _error("Height conflict %s %s at %s"%[lane[0],p,positions[here]])
            if prev!=-1 and not graph.are_points_connected(prev,here):
                graph.connect_points(prev,here)
                seams.append([prev,here])
                links[Vector2i(prev,here)]=lane[0]
                links[Vector2i(here,prev)]=lane[0]
            prev=here
        # Each end is flat for a half-cell. Only the interior tiles slope.
        if is_equal_approx(a.y,b.y):continue
        if count<2:
            _error("No room for ramp "+lane[0])
            continue
        var rise_per_cell:=(b.y-a.y)/float(count-1)
        for j in range(1,count):
            var cell:=grid(a)+dir*j
            if not roads.has(cell):
                _error("Ramp crosses a building "+lane[0])
                continue
            var rec:Dictionary=roads[cell]
            rec.axis="x" if dir.x else "z"
            rec.grade=rise_per_cell*float(dir.x+dir.y)
            rec.at.y=a.y+rise_per_cell*(j-.5)
            graph.set_point_position(cells[cell],rec.at)
            positions[cells[cell]]=rec.at

func _court(court:Array) -> void:
    var a:Vector3=court[2]
    var b:Vector3=court[3]
    for z in range(int(a.z),int(b.z)+1,3):
        _lane([court[0],court[1],Vector3(a.x,a.y,z),Vector3(b.x,a.y,z)],false)
    for x in range(int(a.x),int(b.x)+1,3):
        _lane([court[0],court[1],Vector3(x,a.y,a.z),Vector3(x,a.y,b.z)],false)
    for z in range(grid(a).y,grid(b).y+1):
        for x in range(grid(a).x,grid(b).x+1):
            var cell:=Vector2i(x,z)
            if not roads.has(cell):
                _error("Court overlaps a district at "+str(cell))
                continue
            var rec:Dictionary=roads[cell]
            rec.name=court[0]
            rec.kind=court[1]

func landmarks(n:int) -> Dictionary:
    var places:Dictionary=areas[n-1].info.points.duplicate()
    for k in Layout.STOPS.get(n,{}):places[k]={"label":Layout.STOPS[n][k][0]}
    return places

func _bed(cell:Vector2i) -> void:
    for dx in [-1,0,1]:
        for dz in [-1,0,1]:shoulders[cell+Vector2i(dx,dz)]=true
    var rec:Dictionary=roads[cell]
    var p:Vector3=rec.at
    rec.open=[]
    for d in DIRS:
        if cells.has(cell+d) and graph.are_points_connected(cells[cell],cells[cell+d]):
            rec.open.append(d)
    index_shapes([{"x":p.x-1.5,"X":p.x+1.5,"z":p.z-1.5,"Z":p.z+1.5,
        "y":p.y-rec.grade*.5,"end":p.y+rec.grade*.5,"axis":rec.axis,"thickness":.42}],ground_bins)

func ground(x:float,z:float,h:float) -> float:
    var bin_key:=Vector2i(floori(x/3.),floori(z/3.))
    if ground_bins.has(bin_key):
        for slab in ground_bins[bin_key]:
            if inside(slab,x,z):
                var step:=level(slab,x,z)
                if absf(step-h)<=max_step+.00002:return step
    var n:int=lookup.get(bin_key,0)
    if n==0:return INF
    var o:=Layout.origin(n)
    return areas[n-1].ground(x-o.x,z-o.z,h)

# Retain each staircase's authored footprint. Only the neighbours of a
# seam need to sample more than one set of ground slabs at once.
func place(p:Vector3) -> Vector3:
    var cell:=grid(p)
    var n:int=districts.get(cell,0)
    if n!=0 and not shoulders.has(cell):
        var origin:=Layout.origin(n)
        var q:=areas[n-1].place(p-origin)
        if not q.is_finite():return Vector3.INF
        return Vector3(p.x,q.y,p.z)
    return super.place(p)

func _connect(p:Vector3,limit:float) -> int:
    var cell:=grid(p)
    var best:=limit*limit
    var nearest:=-1
    for dz in [0,-1,1,-2,2]:
        for dx in [0,-1,1,-2,2]:
            var id:int=cells.get(cell+Vector2i(dx,dz),-1)
            if id<0:continue
            var node:Vector3=positions[id]
            var d:=node.distance_squared_to(p)
            if d<.000001:return id
            if d<best and travel(p,node):
                best=d
                nearest=id
    return nearest

func address(n:int,key:String) -> Vector3:
    return positions[anchors[str(n)+key]]

func district(p:Vector3) -> int:
    var cell:=grid(p)
    if districts.has(cell):return districts[cell]
    return lookup.get(Vector2i(floori(p.x/3.),floori(p.z/3.)),0)

func lane_name(p:Vector3) -> String:
    return roads.get(grid(p),{}).get("name","")

func route_to(p:Vector3,region:int,key:String) -> Array[Vector3]:
    return route(p,str(region)+key)

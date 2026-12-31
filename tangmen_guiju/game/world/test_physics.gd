extends SceneTree
const Field=preload("res://world/field.gd")
var faults:=0
var centers:=0
var edges:=0
var blocked:=0
var restores:=0
var grid_overlaps:=0
var links:=0
var reroutes:=0

func _initialize() -> void: call_deferred("_run")

func _check(ok: bool,why: String) -> void:
    if not ok:
        if faults<30:print("FAIL ",why)
        faults+=1

func _run() -> void:
    var field:=Field.new()
    root.add_child(field)
    for n in range(1,7):
        field.enter_map(n,"A")
        var soil:=field.terrain
        var station:=field.point
        for terrace in soil.terraces:
            var rect:Rect2=terrace[0]
            var base:float=terrace[1]
            for i in int(terrace[3]):
                var p:=Vector3(rect.get_center().x,base,rect.end.y-(i+.5)*float(terrace[2]))
                var height:=float(i+1)*float(terrace[4])
                _check(is_equal_approx(soil.rise(p.x,p.z),height),"map %d tread %d"%[n,i])
                _check(soil.restore(p).is_equal_approx(p+Vector3.UP*height),"map %d legacy tread %d"%[n,i])
        for v in preload("res://world/grounds.gd").BEDS.get(n,[]):
            var at:Vector3=v+Vector3.UP*soil.rise(v.x,v.z)
            _check(not soil.place(at).is_finite(),"planter "+str(at))
            _check(soil.place(soil.restore(at)).is_finite(),"restore planter "+str(at))
        if n==1:
            _check(not soil.place(Vector3(4.5,0.,52.5)).is_finite(),"stone pier")
            var entrance:=soil.route(soil.target("A"),"B")
            _check(entrance.has(Vector3(6.,0.,51.)) or entrance.has(Vector3(9.,0.,51.)),"central span")
        if n==2:
            for pos in [Vector3(36,0,45),Vector3(39,0,36),Vector3(51,0,36),Vector3(57,0,48)]:
                _check(not soil.place(pos).is_finite(),"house or shore solid")
                _check(soil.place(soil.restore(pos)).is_finite(),"legacy courtyard save")
            _check(soil.travel(soil.target("A"),soil.target("O")),"courtyard approach")
            _check(soil.place(Vector3(43.92,3.,28.08)).is_finite(),"retired bench")
            _check(not soil.place(Vector3(46.5,3.,22.5)).is_finite(),"clinic counter")
            for at in preload("res://world/grounds.gd").RACKS:
                _check(not soil.place(at).is_finite(),"herbal rack")
        if n==3:
            _check(soil.place(Vector3(67.8,5.49,13.1)).is_finite(),"retired gate")
            for at in preload("res://world/grounds.gd").KILN_BRAZIERS:
                _check(not soil.place(at).is_finite(),"brazier")
        field.goto_point("!")
        _check(field.destination=="" and field.point==station,"unknown target")
        for key in soil.positions:
            var p: Vector3=soil.positions[key]
            _check(soil.place(p).is_equal_approx(p),"map %d cell %d"%[n,key])
            centers+=1
            for adjacent in soil.graph.get_point_connections(key):
                if adjacent<key:continue
                var dest: Vector3=soil.positions[adjacent]
                _check(soil.travel(p,dest) and soil.travel(dest,p),"map %d grid edge %d-%d"%[n,key,adjacent])
                edges+=1
            for d in [Vector2i(1,0),Vector2i(0,1),Vector2i(-1,0),Vector2i(0,-1)]:
                var next: int=key+d.x+d.y*32
                if soil.positions.has(next): continue
                var route:=false
                for link in soil.graph.get_point_connections(key):
                    var delta: Vector3=soil.positions[link]-p
                    if delta.normalized().dot(Vector3(d.x,0,d.y))>.65: route=true
                if route:continue
                var heading:=Vector2(d)
                var end:=soil.walk(p,heading*3.)
                if Vector2(end.x-p.x,end.z-p.z).length()>2.93:
                    grid_overlaps+=1
                    if grid_overlaps<=10: print("EDGE? ",n," ",key," ",d," ",end)
                else:blocked+=1
        for pair in soil.info.stairs:
            var a: Vector3=soil.positions[soil.cell_id(pair[0])]
            var b: Vector3=soil.positions[soil.cell_id(pair[1])]
            links+=1
            var heading:=Vector2(b.x-a.x,b.z-a.z).normalized()
            var dist:=Vector2(b.x-a.x,b.z-a.z).length()
            for f in [.18,.42,.62,.86]:
                var p:=soil.walk(a,heading*dist*float(f))
                field.restore_position([p.x,p.y,p.z])
                _check(field.local_point().distance_to(p)<.002,"restore ramp %d %s"%[n,pair[2]])
                field.goto_point("A")
                var steps:=0
                while field.way.size() and steps<500:
                    field.drive(Vector2.ZERO,.093,true)
                    steps+=1
                _check(field.near("A"),"snap to ramp %d %s"%[n,pair[2]])
                restores+=1
        for label in soil.anchors:
            field.enter_map(n,label)
            var a:=field.point
            field.drive(Vector2(.6,.8),.13,false)
            field.goto_point("B" if label!="B" else "C")
            field.drive(Vector2.ZERO,.07,false)
            field.drive(Vector2.LEFT,.03,true)
            _check(field.destination.is_empty() and field.way.is_empty(),"manual input interrupt")
            field.goto_point(label)
            var frames:=0
            while field.way.size() and frames<500:
                field.drive(Vector2.ZERO,.027+(frames%4)*.025,frames%5==0)
                frames+=1
            _check(field.point.distance_to(a)<.03,"recover route %d-%s"%[n,label])
            reroutes+=1
        print("PHYSICS ",n," cumulative cells=",centers," edges=",edges," blocked=",blocked," stairs=",links," failures=",faults)
    _check(grid_overlaps==0,"unexpected grid overlaps: %d"%grid_overlaps)
    var world:=field.world
    var all_edges:=0
    for key in world.positions:
        var p:Vector3=world.positions[key]
        _check(world.place(p).is_equal_approx(p),"global centre "+str(key))
        for other in world.graph.get_point_connections(key):
            var q:Vector3=world.positions[other]
            var gap:=Vector2(p.x-q.x,p.z-q.z).length()
            # Imported stairs can span two or three grid cells. All new
            # crossings are one cell and every edge must work in both
            # directions, including every intermediate collision sample.
            if world.links.has(Vector2i(key,other)):
                _check(gap<=3.001,"oversized join "+str(p)+" → "+str(q))
            _check(world.travel(p,q),"global edge "+str(p)+" → "+str(q))
            all_edges+=1
    for key in world.anchors:
        _check(not world.graph.get_id_path(world.anchors["1A"],world.anchors[key]).is_empty(),"missing "+key)
    var crossing:=world.route_to(field.address("J",6),6,"K")
    _check(crossing.has(Vector3(204,3.6,-159)) or crossing.any(func(p):return absf(p.z+159.)<.001),"physical soul stairs")
    print("SUMMARY cells=",world.cells.size()," edges=",all_edges," walls=",blocked," seams=",world.seams.size()," ramps=",links," rejoin=",restores," interruptions=",reroutes," errors=",faults)
    field.free()
    quit(1 if faults else 0)

extends SceneTree

const Journey=preload("res://world/journey.gd")
const Roads=preload("res://world/passages.gd")
const Duty=preload("res://world/duties.gd")
const Action=preload("res://art/discipline.gd")
var field:=Journey.Field.new()
var tour:=Journey.new()
var failed:=0
var routes:=0
var crossings:=0
var people:=0
var walkers:=0
var checked:=0

func _initialize() -> void:
    call_deferred("_run")

func check(ok:bool,why:String) -> void:
    checked+=1
    if ok:return
    if failed<20:printerr("FAIL ",why)
    failed+=1

func _walk_to(goal:int,letter:String) -> void:
    var count:=0
    while tour.leg!="" and count<1800:
        count+=1
        var old:=field.point
        tour.drive(Vector2.ZERO,.16,false)
        check(old.distance_to(field.point)<3.5,"jump "+str(old)+" to "+str(field.point))
    check(field.map_number==goal and field.point.is_equal_approx(field.address(letter,goal)),"walk to "+str(goal)+letter)
    check(tour.leg.is_empty() and field.way.is_empty(),"completed route")

func _population(region:int) -> void:
    var land:=field.terrain
    for duty:Duty in Duty.roster(land):
        people+=1
        var label:="%d %s %s"%[region,duty.who,duty.pos]
        check(duty.pos.is_finite() and land.place(duty.pos).is_finite(),"floor "+label)
        check(land._connect(duty.pos,4.6)>=0,"approach "+label)
        check(not duty.line.is_empty(),"line "+label)
        if duty.job!="walk":continue
        walkers+=1
        var before:=duty.pos
        var moved:=false
        var reversed:=false
        var back:=false
        for i in 1500:
            var pos:=duty.pos
            duty.advance(land,.135)
            if pos.distance_to(duty.pos)>.01:moved=true
            check(pos.distance_to(duty.pos)<.34,"patrol jump "+label)
            check(land.place(duty.pos).is_finite(),"patrol floor "+label)
            if duty.step<0:reversed=true
            if reversed and duty.step>0:
                back=true
                break
        check(moved and back and before.distance_to(duty.way[0])>.1,"return patrol "+label)

func _postures() -> void:
    for name in ["drill","guard","herbs"]:
        var seen:={}
        var role:String={"drill":"武堂弟子","guard":"守卫","herbs":"药师"}[name]
        for i in 32:
            var pic:=Action.draw(role,name,false,i/7.5+.001,0)
            var frame:=pic.get_image()
            var rect:=frame.get_used_rect()
            check(frame.get_size()==Vector2i(64,64) and rect.end.y==59,"foot anchor "+name)
            seen[hash(frame.get_data())]=true
        check(seen.size()>=({"drill":11,"guard":3,"herbs":4}[name]),"poses "+name+" "+str(seen.size()))

func _run() -> void:
    root.add_child(field)
    for arg in OS.get_cmdline_user_args():
        if arg.begins_with("--from="):
            await _all_departures(int(arg.get_slice("=",1)))
            return
    for i in range(1,7):
        field.enter_map(i,"A")
        _population(i)
        for road in Roads.exits(i):
            field.enter_map(i,road.gate)
            tour.bind(field)
            var start:=field.point
            var graph:=field.world.graph
            var signpost:=Roads.nearby(field)
            check(Roads.signposts(i).get(road.gate)==Roads.label(signpost),"default sign "+road.name)
            var primary:bool=signpost.map==road.map and signpost.entry==road.entry
            check(tour.pass_gate() if primary else tour.go(road.map,road.entry),"depart "+road.name)
            check(field.point==start and not field.way.is_empty(),"no jump on F "+road.name)
            _walk_to(road.map,road.entry)
            check(field.world.graph==graph,"graph replaced "+road.name)
            check(tour.go(i,road.gate),"turn back "+road.name)
            _walk_to(i,road.gate)
            crossings+=1
        for n in range(1,7):
            if i==n:continue
            field.enter_map(i,"A")
            tour.bind(field)
            var pin:String=Roads.DEFAULT_STOP[n-1]
            check(tour.go(n,pin),"select goal")
            _walk_to(n,pin)
            routes+=1
    field.enter_map(1,"A")
    tour.bind(field,1,"B")
    check(not tour.go(0,"A") and not tour.go(7,"D") and not tour.go(1,"X"),"unknown map/point")
    check(tour.go(6,"N"),"multi-stop journey")
    tour.drive(Vector2.ZERO,.16,false)
    tour.drive(Vector2.RIGHT,.10,false)
    check(tour.goal=="" and tour.leg=="" and field.way.is_empty() and field.map_number==1,"WASD interrupt")
    tour.go(6,"N")
    _walk_to(6,"N")
    var saved:=tour.snapshot()
    check(tour.home(),"return home")
    _walk_to(1,"B")
    check(not tour.active and tour.restore(saved) and field.map_number==6 and field.near("N"),"independent position")
    check(not tour.restore({"map":7,"pos":[1.,2.,3.]}) and not tour.restore({"map":5,"pos":[INF,1.,2.]}),"bad position")
    field.enter_map(6,"J")
    tour.bind(field)
    check(tour.pass_gate(),"soul gateway")
    _walk_to(6,"K")
    check(tour.pass_gate(),"return threshold")
    _walk_to(6,"J")
    _postures()
    _manual()
    for duty:Duty in Duty.courts(field.world):
        people+=1
        check(duty.pos.is_finite() and field.world.place(duty.pos).is_finite(),"court "+duty.who)
        check(not duty.line.is_empty(),"court dialogue")
    for duty:Duty in Duty.couriers(field.world):
        people+=1
        for i in range(1,duty.way.size()):
            var a:=duty.way[i-1]
            var b:=duty.way[i]
            check(field.world.travel(a,b) and field.world.travel(b,a),"patrol edge "+str(a))
            if field.world.lane_name(b)=="入谷长桥":check(absf(b.x-81.)>.85,"bridge patrol leaves room")
        walkers+=1
        var reversed:=false
        for j in 2150:
            var before:=duty.pos
            duty.advance(field.world,.135)
            var delta:=duty.pos-before
            check(Vector2(delta.x,delta.z).length()<.3 and absf(delta.y)<.35,"courier jump "+str(before))
            check(field.world.place(duty.pos).is_finite(),"courier floor "+str(duty.pos))
            if duty.step<0:reversed=true
            if reversed and duty.step>0:break
        check(reversed and duty.step>0,"courier turnaround "+duty.who)
    print("JOURNEYS routes=",routes," thresholds=",crossings," posts=",people," patrols=",walkers," checks=",checked," FAIL=",failed)
    field.free()
    quit(1 if failed else 0)

# For an exhaustive pass run six jobs, one per origin region (-- --from=1).
# Each trip starts at the named location and walks every intermediate cell.
func _all_departures(area:int) -> void:
    if area<1 or area>6:
        quit(2)
        return
    field.enter_map(area,"A")
    for a in field.world.landmarks(area):
        for region in range(1,7):
            for b in field.world.landmarks(region):
                if area==region and (a==b or (field.index.maps[area-1].points.has(a) and field.index.maps[region-1].points.has(b))):continue
                field.enter_map(area,a)
                check(field.near(a),"spawn "+str(area)+a)
                tour.bind(field)
                var id:String=str(area)+a+" → "+str(region)+b
                check(tour.go(region,b),"start "+id)
                for frame in 1200:
                    if tour.leg.is_empty():break
                    tour.drive(Vector2.ZERO,.16,false)
                check(field.map_number==region and tour.leg.is_empty() and field.way.is_empty() and
                    field.point.is_equal_approx(field.address(b,region)),"arrive "+id)
                routes+=1
            await process_frame
        print("MAP ",area,a," cumulative ",routes," errors ",failed)
    print("INTERMAP origin=",area," routes=",routes," FAIL=",failed)
    field.free()
    quit(1 if failed else 0)


func _manual() -> void:
    var level:=field.world
    check(level.errors==0 and level.roads.size()>=300,"road construction")
    for lane in level.Layout.LANES:
        for backwards in [false,true]:
            var run:Array=lane.slice(2)
            if backwards:run.reverse()
            var start:=field.world.district(run[0])
            field.enter_map(start if start else 1,"A")
            field.point=run[0]
            tour.bind(field)
            var region:=field.map_number
            for i in range(1,run.size()):
                var delta:Vector3=run[i]-run[i-1]
                var flat:=Vector2(delta.x,delta.z)
                var dir:=flat.normalized()
                var left:=flat.length()
                var frame:=0
                while left>.0001:
                    var speed:=field.RUN if backwards else field.WALK
                    var dt:=minf(left/speed,[.016,.1,.2,1./120.,.033][frame%5])
                    var p:=field.point
                    tour.drive(dir,dt,backwards)
                    var step:=field.point-p
                    check(Vector2(step.x,step.z).length()<=speed*dt+.0003,"displacement "+str(lane[0]))
                    left-=speed*dt
                    frame+=1
                check(field.point.distance_to(run[i])<.006,"manual "+str(lane[0])+" "+str(field.point)+" → "+str(run[i]))
            var end:=field.world.district(run[-1])
            if end:check(field.map_number==end,"address "+str(region)+" → "+str(end))
    for start in [1,2]:
        field.enter_map(start,"L" if start==1 else "A")
        tour.bind(field,start,field.focus)
        var direction:=Vector2.UP if start==1 else Vector2.DOWN
        for frame in 33:tour.drive(direction,1./30.,true)
        var midway:=field.point
        check(tour.active and field.world.lane_name(midway)=="入谷长桥","hold direction")
        var saved:=tour.snapshot()
        field.enter_map(6,"A")
        check(tour.restore(saved) and field.point.distance_to(midway)<.0001,"restore mid-bridge")
        for frame in 36:tour.drive(direction,1./30.,true)
        check(field.map_number==3-start,"no trigger or bounce")

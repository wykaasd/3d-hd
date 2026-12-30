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
        var old_map:=field.map_number
        tour.drive(Vector2.ZERO,.16,false)
        if old_map==field.map_number:
            check(old.distance_to(field.point)<5. or field.map_number==6,"warp inside "+str(old_map))
    check(field.map_number==goal and field.point.is_equal_approx(field.terrain.target(letter)),"walk to "+str(goal)+letter)
    check(tour.roads.is_empty() and tour.leg.is_empty() and field.way.is_empty(),"completed route")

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
            check(tour.pass_gate(),"threshold "+road.name)
            check(field.map_number==road.map and field.near(road.entry),"pair "+road.name)
            for n in 5:tour.drive(Vector2.ZERO,.2,false)
            check(field.map_number==road.map,"threshold bounce")
            check(tour.pass_gate() and field.map_number==i and field.near(road.gate),"reverse "+road.name)
            if road.direction!=Vector2.ZERO:
                # Held input across the load must not send us straight back.
                for repeat in 4:tour.drive(road.direction,.1,true)
                check(field.map_number==i,"no bounce while held")
                tour.drive(Vector2.ZERO,.05,false)
                tour.drive(road.direction,.16,true)
                tour.drive(road.direction,.16,true)
                check(field.map_number==road.map,"walk through "+str(i)+road.gate)
                # Start directly on the approach and keep moving past the
                # threshold. Both high frame rates and capped long frames
                # must cross exactly once, including same-facing doors.
                for span in [1./120.,1./60.,1./30.,.1,.2]:
                    for sprint in [false,true]:
                        field.enter_map(i,road.gate)
                        tour.bind(field)
                        var changes:=0
                        for frame in ceili(1.4/span):
                            var before:=field.map_number
                            tour.drive(road.direction,span,sprint)
                            if field.map_number!=before:changes+=1
                        check(changes==1 and field.map_number==road.map,"held "+str(i)+road.gate+" "+str(span))
            else:
                for direction in [Vector2.LEFT,Vector2.UP,Vector2.RIGHT,Vector2.DOWN]:
                    field.enter_map(i,road.gate)
                    tour.bind(field)
                    for frame in 18:tour.drive(direction,1./30.,false)
                    check(field.map_number==i,"boat requires boarding "+str(i)+road.gate)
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
    print("JOURNEYS routes=",routes," thresholds=",crossings," posts=",people," patrols=",walkers," checks=",checked," FAIL=",failed)
    field.free()
    quit(1 if failed else 0)

# For an exhaustive pass run six jobs, one per origin region (-- --from=1).
# Each trip reloads the real terrain, including every intermediate map.
func _all_departures(area:int) -> void:
    if area<1 or area>6:
        quit(2)
        return
    field.enter_map(area,"A")
    for a in field.index.maps[area-1].points:
        for region in range(1,7):
            if region==area:continue
            for b in field.index.maps[region-1].points:
                field.enter_map(area,a)
                tour.bind(field)
                var id:String=str(area)+a+" → "+str(region)+b
                check(tour.go(region,b),"start "+id)
                for frame in 1200:
                    if tour.leg.is_empty():break
                    tour.drive(Vector2.ZERO,.16,false)
                check(field.map_number==region and tour.leg.is_empty() and field.way.is_empty() and
                    field.point.is_equal_approx(field.terrain.target(b)),"arrive "+id)
                routes+=1
            await process_frame
        print("MAP ",area,a," cumulative ",routes," errors ",failed)
    print("INTERMAP origin=",area," routes=",routes," FAIL=",failed)
    field.free()
    quit(1 if failed else 0)

extends SceneTree
# Real input events, real HUD and isolated saves. March the walking path on
# the same clock as the controller without waiting for every video frame.
const Host=preload("res://main.gd")
var g:=Host.new()
var folder:=OS.get_environment("TANG_TEST_DIR")
var fail:=0
var checked:=0

func _initialize() -> void:call_deferred("_run")

func _check(ok:bool,why:String) -> void:
    checked+=1
    if ok:return
    fail+=1
    printerr("FAIL ",why)

func _frames() -> void:
    for i in 3:await process_frame

func _key(k:int) -> void:
    for down in [true,false]:
        var e:=InputEventKey.new()
        e.keycode=k
        e.pressed=down
        root.push_input(e,true)
    await _frames()

func _click(p:Vector2) -> void:
    var motion:=InputEventMouseMotion.new()
    motion.position=p
    root.push_input(motion,true)
    for down in [true,false]:
        var e:=InputEventMouseButton.new()
        e.position=p
        e.pressed=down
        e.button_index=MOUSE_BUTTON_LEFT
        root.push_input(e,true)
    await _frames()

func _press(id:String) -> void:
    for r in g.roads.hits:
        if g.roads.hits[r]==id:
            await _click(r.get_center())
            return
    for pair in g.ink.hits:
        if pair[1]==id:
            await _click(pair[0].get_center())
            return
    _check(false,"button missing "+id)

func _capture(name_:String) -> void:
    await _frames()
    if folder.is_empty():return
    await RenderingServer.frame_post_draw
    var img:=root.get_texture().get_image()
    _check(img.save_png(folder.path_join(name_+".png"))==OK,"write "+name_)

func _arrive(n:int,at:String) -> void:
    var i:=0
    while g.tour.leg!="" and i<1800:
        i+=1
        g.tour.drive(Vector2.ZERO,.15,true)
    await _frames()
    _check(g.field.map_number==n and g.field.near(at),"reach "+str(n)+at)

func _run() -> void:
    root.add_child(g)
    g.run.root="user://review/roads_"+str(Time.get_ticks_usec())+"/"
    g.qa_mode=true
    g.title()
    await _capture("title")
    await _press("tour")
    _check(g.tour.active and g.mode=="tour" and g.field.map_number==1,"free roam")
    await _capture("gate")
    await _press("chart")
    _check(g.roads.chart and g.roads.point=="N","choose training yard")
    await _capture("places")
    _check(g.field.stage.whole and g.field.stage.chart,"live aerial")
    for a in g.field.world.anchors:
        var marker:Vector3=g.field.world.positions[g.field.world.anchors[a]]
        _check(g.field.stage.cam.unproject_position(marker).distance_to(g.roads._project(marker))<.3,"projection "+a)
    await _key(KEY_H)
    _check(g.roads.panorama and not g.field.stage.chart,"full view")
    await _capture("panorama")
    await _key(KEY_M)
    _check(is_equal_approx(g.field.stage.pitch,55.),"angle")
    await _capture("tilt")
    await _key(KEY_H)
    _check(g.roads.chart and not g.roads.panorama,"restore markers")
    await _press("go")
    _check(g.tour.leg=="N","local itinerary")
    await _arrive(1,"N")
    _check(g.current_target()=="N","station after arrival")
    await _capture("training")
    await _key(KEY_C)
    _check(g.tour.talking==null,"no conversation at a distance")
    g.field.restore_position([51.,4.8,18.45])
    await _frames()
    await _key(KEY_C)
    _check(g.tour.talking!=null,"speak to coach")
    await _capture("coach")
    await _key(KEY_ESCAPE)
    await _key(KEY_B)
    _check(g.browse,"local map")
    await _capture("local")
    await _key(KEY_M)
    await _capture("overhead")
    await _press("route:O")
    _check(not g.browse,"local map route")
    await _arrive(1,"O")
    await _key(KEY_N)
    await _press("map:2")
    await _press("point:O")
    await _press("go")
    _check(g.tour.leg=="O" and g.tour.goal_map==2,"mouse route")
    await _capture("enroute")
    await _arrive(2,"O")
    _check(g.current_target()=="O","local pin after crossing")
    await _capture("herbs")
    await _key(KEY_N)
    await _key(KEY_6)
    await _key(KEY_DOWN)
    _check(g.roads.point=="C","cursor down")
    await _key(KEY_UP)
    await _capture("toVault")
    await _key(KEY_ENTER)
    await _arrive(6,"B")
    await _key(KEY_N)
    await _key(KEY_1)
    await _key(KEY_ENTER)
    await _key(KEY_ESCAPE)
    _check(g.tour.leg=="" and g.mode=="tour","stop route")
    await _key(KEY_ESCAPE)
    _check(g.mode=="title" and g.run.read_slot("auto").is_empty(),"tour never writes story")
    await _press("new")
    await _capture("campaign")
    var turn:int=g.run.s.turn
    var act:String=g.run.v.title
    var saved:Array=g.field.position_data()
    # A chapter can already name the destination district while the
    # player is still on the approach. Draw the full journey in the inset.
    g.field.restore_position([81.,2.4,-10.5])
    g.field.goto_point("A")
    await _capture("story_bridge")
    _check(g.ink.journey_mini!=null and g.field.world.lane_name(g.field.point)=="入谷长桥","story bridge inset")
    g.field.restore_position(saved)
    await _frames()
    await _press("world")
    await _key(KEY_6)
    await _capture("world")
    await _key(KEY_ENTER)
    await _arrive(6,"B")
    _check(g.tour.active and g.run.v.title==act and g.run.s.turn==turn,"story held")
    await _key(KEY_1)
    _check(g.run.s.turn==turn,"no off-map commit")
    await _key(KEY_F5)
    var slot:Dictionary=g.run.read_slot("1")
    _check(not slot.is_empty() and slot.data.get("excursion",{}).get("map")==6 and slot.data.pos==saved,"both positions")
    await _key(KEY_G)
    await _arrive(1,"A")
    _check(not g.tour.active and g.run.s.turn==turn and g.run.v.title==act,"returned to story")
    await _key(KEY_F9)
    _check(g.field.map_number==6 and g.field.near("B") and g.tour.active,"resume exploration")
    # Write the actual game slot halfway down a stair bridge. Walk away,
    # restore it, then leave on foot. No save may snap to an entrance.
    _check(g.tour.go(1,"L"),"start at upper bridgehead")
    await _arrive(1,"L")
    for i in 33:g.tour.drive(Vector2.UP,1./30.,true)
    var midpoint:Vector3=g.field.point
    _check(g.field.world.lane_name(midpoint)=="入谷长桥","reached midpoint")
    await _key(KEY_B)
    _check(g.roads.chart and not g.browse,"show full map on bridge")
    await _key(KEY_B)
    _check(not g.roads.chart,"close full map")
    await _key(KEY_F5)
    _check(g.mode=="overwrite","overwrite prompt")
    await _key(KEY_DOWN)
    await _key(KEY_ENTER)
    for i in 36:g.tour.drive(Vector2.UP,1./30.,true)
    _check(g.field.map_number==2,"leave bridge")
    await _key(KEY_F9)
    _check(g.mode=="play" and g.tour.active and g.field.point.distance_to(midpoint)<.001,"load midpoint")
    _check(g.tour.go(6,"A"),"reroute from bridge")
    await _arrive(6,"A")
    await _capture("gate_prompt")
    await _key(KEY_F)
    _check(g.field.map_number==6 and g.tour.goal_map==5,"F begins a walk")
    await _arrive(5,"N")
    await _press("gate")
    _check(g.field.map_number==5 and g.tour.goal_map==6,"mouse begins a walk")
    await _arrive(6,"A")
    await _key(KEY_G)
    await _arrive(1,"A")
    await _press("select:0")
    _check(g.run.s.turn==turn+1 and g.run.excursion.is_empty(),"story can advance")
    var older:Dictionary=g.run.snap()
    older.erase("excursion")
    _check(g.run.rewind(older) and g.run.excursion.is_empty(),"legacy save")
    print("ROADS UI checks=",checked," FAIL=",fail)
    await g.finish(1 if fail else 0)

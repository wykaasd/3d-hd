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
    if folder.is_empty():return
    await _frames()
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
    _check(g.tour.leg=="L" and g.tour.goal_map==2,"mouse route")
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
    g.field.restore_position([45.,0.,60.])
    await _frames()
    await _capture("gate_prompt")
    await _key(KEY_F)
    _check(g.field.map_number==5 and g.field.near("N"),"back through vault gate")
    await _press("gate")
    _check(g.field.map_number==6 and g.field.near("A"),"return by mouse")
    await _key(KEY_G)
    await _arrive(1,"A")
    await _press("select:0")
    _check(g.run.s.turn==turn+1 and g.run.excursion.is_empty(),"story can advance")
    var older:Dictionary=g.run.snap()
    older.erase("excursion")
    _check(g.run.rewind(older) and g.run.excursion.is_empty(),"legacy save")
    print("ROADS UI checks=",checked," FAIL=",fail)
    await g.finish(1 if fail else 0)

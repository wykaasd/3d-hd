extends SceneTree
## Render the whole scene through the gameplay camera. The road sample
## holds W across the threshold using the normal manual-input code path.
## --script res://world/render_realm.gd -- --print
## --fixed-fps 30 --script res://world/render_realm.gd -- --walk
const Field=preload("res://world/field.gd")
const Tour=preload("res://world/journey.gd")
var field:=Field.new()
var tour:=Tour.new()
var folder:=OS.get_environment("TANG_TEST_DIR")
var faults:=0
var view:Viewport

func _initialize() -> void:
    call_deferred("_capture")

func _check(ok:bool,message:String) -> void:
    if ok:return
    faults+=1
    push_error(message)

func _capture() -> void:
    if folder.is_empty():folder=OS.get_user_data_dir().path_join("captures")
    DirAccess.make_dir_recursive_absolute(folder)
    root.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
    view=root
    # Windows clamps oversized windows to the monitor. A second render
    # target gives the same in-game camera a true 4:3 print resolution.
    if "--print" in OS.get_cmdline_user_args():
        var paper:=SubViewport.new()
        paper.size=Vector2i(3840,2880)
        paper.render_target_update_mode=SubViewport.UPDATE_ALWAYS
        root.add_child(paper)
        view=paper
    view.add_child(field)
    field.enter_map(1,"L")
    tour.bind(field)
    if "--walk" in OS.get_cmdline_user_args():await _walk()
    else:
        await _overview(90.,"sect")
        await _overview(55.,"ridge")
    field.free()
    await process_frame
    quit(1 if faults else 0)

func _overview(angle:float,filename:String) -> void:
    field.aerial(angle)
    for i in 5:await process_frame
    await RenderingServer.frame_post_draw
    var camera:=field.stage.cam
    var area:=view.get_visible_rect().grow(-8.)
    for p:Vector3 in field.world.positions.values():
        _check(not camera.is_position_behind(p) and area.has_point(camera.unproject_position(p)),"Aerial clipped "+str(p))
    var image:=view.get_texture().get_image()
    if "--print" in OS.get_cmdline_user_args():_check(image.get_size()==Vector2i(3840,2880),"print resolution")
    _check(image.save_png(folder.path_join(filename+".png"))==OK,"write "+filename)
    print("AERIAL ",angle," size=",image.get_size()," centres=",field.world.cells.size()," FAIL=",faults)

func _walk() -> void:
    var stage:=field.stage
    var camera:=stage.cam
    var hero:=stage.people.hero
    var floor_graph:=field.world.graph
    var last:=camera.transform
    var changed:=0
    var prior:=field.map_number
    var distance:=0.
    var turn:=0.
    var largest:=0.
    var stamps:=Time.get_ticks_msec()
    var record:=not "--inspect" in OS.get_cmdline_user_args()
    var actors:=stage.people.extras.duplicate()
    var marks:={}
    var frames:=266
    field.restore_position([81.,4.8,8.])
    for i in 5:await process_frame
    last=camera.transform
    for frame in frames:
        var old:=field.point
        var held:=frame>=18 and frame<238
        tour.drive(Vector2.UP if held else Vector2.ZERO,1./30.,false)
        var p:=field.point
        distance+=p.distance_to(old)
        largest=maxf(largest,p.distance_to(old))
        var radians:=camera.quaternion.angle_to(last.basis.get_rotation_quaternion())
        turn=maxf(turn,rad_to_deg(radians))
        var delta:=camera.position.distance_to(last.origin)
        _check(delta<2.7 and radians<.072,"camera jump %d %s"%[frame,delta])
        _check(p.distance_to(old)<.29 and (not held or p.z<old.z-.2),"stalled or jumped at "+str(p))
        _check(field.stage==stage and stage.cam==camera and stage.people.hero==hero and field.world.graph==floor_graph,"objects replaced")
        _check(hero.position.distance_to(p)<.001 and field.world.place(p).is_finite(),"unrooted feet")
        _check(stage.people.extras==actors,"NPC respawn")
        if prior!=field.map_number:
            changed+=1
            print("WALK crossed frame=",frame," from=",prior," to=",field.map_number," at=",p)
            prior=field.map_number
        if field.world.district(p)==0:marks[field.world.lane_name(p)]=true
        last=camera.transform
        if record or frame%5==0:
            await process_frame
            await RenderingServer.frame_post_draw
            var image:=view.get_texture().get_image()
            _check(image.save_jpg(folder.path_join("%04d.jpg"%frame),.974)==OK,"write walk")
    _check(changed==1 and prior==2 and marks.has("入谷长桥"),"bridge arrival")
    print("WALK frames=",frames," metres=",snappedf(distance,.01)," max_step=",snappedf(largest,.001),
        " max_turn=",snappedf(turn,.001)," deg time=",Time.get_ticks_msec()-stamps," ms FAIL=",faults)

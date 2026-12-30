extends SceneTree
# Run in Compatibility mode, without --headless. Writes only to the OS temp directory.
const Field = preload("res://world/field.gd")

func _initialize() -> void:
    call_deferred("_run")

func _run() -> void:
    var field := Field.new()
    root.add_child(field)
    var path := OS.get_environment("TEMP").path_join("tangmen_world_views")
    if OS.get_environment("TEMP").is_empty(): path = "user://tangmen_world_views"
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path))
    var requested := OS.get_cmdline_user_args()
    var cards:=requested.has("--cards")
    if cards:
        path="res://ui/regions"
        DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path))
        requested=PackedStringArray(["1N","2O","3E","4A","5F","6J"])
    for n in range(1,7):
        var selected := PackedStringArray()
        for tag in requested:
            if tag.begins_with(str(n)): selected.append(tag.substr(1))
        if not requested.is_empty() and selected.is_empty(): continue
        field.enter_map(n,"A")
        if selected.is_empty() or selected[0]=="*": selected = PackedStringArray(field.terrain.anchors.keys())
        for key in selected:
            var at := key.left(1)
            if at=="Z": at = "A"
            var fx: String = ["晨","","夜","","夜","血"][n-1]
            if n==6 and at in ["K","L","M","N"]: fx = "魂"
            if key.length()>1: fx=key.substr(1)
            var crew: Array = []
            if n==1 and at=="H": crew=["顾嘉诚"]
            if n==2 and at=="J": crew=["唐明伟","谭祥贵","顾嘉诚"]
            if n==3 and at=="G": crew=["顾嘉诚"]
            if n==4 and at=="D": crew=["小贩"]
            if n==5 and at=="F": crew=["顾嘉诚"]
            if n==6 and at=="J": crew=["唐明伟"]
            if n==6 and at=="N": crew=["残魂"]
            var p := field.terrain.target(at)
            if n==1 and at=="X":
                p=Vector3(9.,0.,51.)
                at="B"
            field.restore_position([p.x,p.y,p.z])
            field.set_stage(at,crew,fx,"")
            field.overview(key=="Z")
            for i in 3:
                field.drive(Vector2.ZERO,1./30.,false)
                await process_frame
            await RenderingServer.frame_post_draw
            var pic := root.get_texture().get_image()
            if cards:
                var width:=pic.get_width()
                var height:=roundi(width*.401)
                pic=pic.get_region(Rect2i(0,int((pic.get_height()-height)*.46),width,height))
                pic.resize(512,206,Image.INTERPOLATE_LANCZOS)
                pic.save_png(path.path_join(str(n)+".png"))
            else:pic.save_png(path.path_join(str(n)+key+".png"))
            var camera := field.stage.cam
            var h := camera.unproject_position(p+Vector3.UP*1.1).y / float(root.get_visible_rect().size.y)
            print("SHOT ",n,key," center=",snappedf(h,.001)," draw=",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
    field.free()
    await process_frame
    quit()

extends SceneTree
## GPU 联调。实际主控的可寻路规则，独立视口、不进入剧情、不写存档。
## godot --audio-driver Dummy --path . --script res://world/test_views.gd
const Field = preload("res://world/field.gd")
const Ink = preload("res://ui/ink.gd")
const Host = preload("res://main.gd")
const STOPS := ["1A","1B","1H","1L","2A","2D","2F","2J","2O","4J"]
var failures := 0
var smallest := 1.
var largest := 0.
var checked := 0
var markers := 0
var folder := ""
var map_info: Array = []
var game := Host.new()
var world := Field.new()
var ink := Ink.new()

func _initialize() -> void:
    call_deferred("_run")

func _check(ok: bool, text: String) -> void:
    if ok: return
    failures+=1
    if failures<=20:push_error(text)

func _measure(id: String) -> void:
    var camera:=world.stage.cam
    var sprite: Sprite3D=world.stage.people.hero.get_node("Actor")
    var axis:=camera.global_transform.basis.y*sprite.pixel_size
    var content:=sprite.texture.get_image().get_used_rect()
    var top:=camera.unproject_position(sprite.global_position+axis*(32-content.position.y))
    var bottom:=camera.unproject_position(sprite.global_position+axis*(32-content.end.y))
    var h:=root.get_visible_rect().size.y
    var extent:=(bottom.y-top.y)/h
    var centre:=(top.y+bottom.y)/h*.5
    largest=maxf(largest,extent)
    smallest=minf(smallest,extent)
    _check(extent>=.125 and extent<=1./7.,id+" 身高占比 "+str(extent))
    _check(centre>=.55 and centre<=.60,id+" 人物中心 "+str(centre))
    _check(absf(camera.rotation_degrees.y)<=12. and camera.fov>=22. and camera.fov<=28.,id+" 相机视角")
    checked+=1

func _capture(file: String) -> Image:
    ink.queue_redraw()
    for i in 3:await process_frame
    await RenderingServer.frame_post_draw
    var image:=root.get_texture().get_image()
    _check(image.save_png(folder.path_join(file+".png"))==OK,"截图失败 "+file)
    return image

func _pin_coords(mode: String) -> void:
    var size:=root.get_visible_rect().size
    for k in world.terrain.anchors:
        var p:=world.terrain.target(k)
        var position:=ink.map_position(p) if mode in ["real","scroll"] else world.stage.cam.unproject_position(p+world.offset())
        map_info[-1].points[k][mode]=[position.x/size.x,position.y/size.y]

# 仅供核对平面布局的垂直底图。游戏的两种地图模式保持原样。
func _plan(n: int,subjects: PackedVector3Array) -> void:
    var lower:=Vector2.INF
    var upper:=-Vector2.INF
    for point in subjects:
        lower=lower.min(Vector2(point.x,point.z))
        upper=upper.max(Vector2(point.x,point.z))
    var center:=(lower+upper)*.5
    var span:=upper-lower
    var cam:=world.stage.cam
    var prior:=cam.transform
    var fov:=cam.fov
    cam.set_orthogonal(maxf(span.y+12.,(span.x+12.)*9./16.),cam.near,cam.far)
    cam.transform=Transform3D(Basis(Vector3.RIGHT,-PI*.5),Vector3(center.x,106.,center.y)+world.offset())
    _pin_coords("plan")
    await _capture("plan"+str(n))
    cam.set_perspective(fov,cam.near,cam.far)
    cam.transform=prior

func _landmarks(n: int,live: bool) -> void:
    game.live_map=live
    var title:=("real" if live else "scroll")+str(n)
    await _capture(title)
    _pin_coords("real" if live else "scroll")
    for k in world.terrain.anchors:
        var p:=ink.map_position(world.terrain.target(k))
        _check(Rect2(55,130,1180,676).has_point(p),title+" "+k+" 越界 "+str(p))
        _check(ink.hit_at(p)=="route:"+k,title+" "+k+" 落在错误的热区")
        markers+=1

func _run() -> void:
    if DisplayServer.get_name()=="headless":
        printerr("需在图形模式运行。")
        quit(2)
        return
    folder=OS.get_environment("TANG_TEST_DIR")
    if folder.is_empty():folder=OS.get_environment("TEMP").path_join("tangmen_views")
    DirAccess.make_dir_recursive_absolute(folder)
    # 仅使用主控的查询接口。主控本身不入树，也不会初始化声音、配置或存档。
    game.mode="play"
    game.run={"v":{}}
    game.browse=true
    game.field=world
    game.ink=ink
    ink.host=game
    ink.hide()
    root.add_child(world)
    root.add_child(ink)
    ink.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    for n in range(1,7):
        world.enter_map(n,"A")
        game.atlas=world.index.maps
        game.run.v={"map":n,"at":"A","remote":false,"goal":world.terrain.info.hint}
        game.items=[]
        map_info.append({"name":world.terrain.info.short,"points":{}})
        ink.daylight=n in [1,2,4]
        var fx: String=["晨","","夜","","夜","血"][n-1]
        for k in world.terrain.anchors:
            game.items.append({"at":k})
            map_info[-1].points[k]={"name":world.terrain.info.points[k].label}
            var p:=world.terrain.target(k)
            world.restore_position([p.x,p.y,p.z])
            var party:=[] if n!=2 or k!="J" else ["唐明伟","谭祥贵","顾嘉诚"]
            world.set_stage(k,party,fx,"")
            var id:=str(n)+str(k)
            _measure(id)
            if id in STOPS:
                var image:=await _capture(id)
                var light:=0
                var total:=0
                for y in range(0,image.get_height(),3):
                    for x in range(0,image.get_width(),3):
                        if image.get_pixel(x,y).get_luminance()>.85:light+=1
                        total+=1
                print("DAY ",id," >0.85 ",snappedf(100.*light/total,.01),"%")
                _check(light>=total*.03,id+" 白昼高光像素不足 3%")
        world.enter_map(n,"A")
        world.set_stage("A",[],fx,"")
        world.overview(true,false,false)
        await _capture("panorama"+str(n))
        _check(not world.stage.me.visible,"纯场景仍有指针")
        var screen:Vector2=world.stage.cam.get_viewport().get_visible_rect().size
        var subjects:=world.stage.Framing.landmarks(world.terrain,world.stage.look.buildings.installed)
        for v in subjects:
            var pin:=world.stage.cam.unproject_position(v+world.offset())
            _check(Rect2(.04,.05,.92,.90).has_point(pin/screen),"全景越界 "+str(n)+str(v))
        _pin_coords("panorama")
        await _plan(n,subjects)
        world.overview(true)
        _check(world.stage.me.visible,"未恢复指针")
        world.overview(true,true)
        ink.prepare_overview()
        ink.show()
        await _landmarks(n,false)
        await _landmarks(n,true)
        ink.hide()
        world.overview(false)
        _check(not world.stage.me.visible and not world.stage.hide_marks, "关闭地图后路标状态")
        # 连续六级小幅升降应留在纵向死区，抵达后对准新地面。
        var a:=world.point
        for i in range(1,7):
            world.stage._track(a+Vector3.UP*.21*i,true,1./60.)
            _check(is_equal_approx(world.stage.aim.y,a.y),"台阶抖动 "+str(n))
        var top:=a+Vector3.UP*2.4
        world.stage._track(top,true,.05)
        _check(is_equal_approx(top.y-world.stage.aim.y,1.5),"纵向跟随距离")
        for i in 60: world.stage._track(top,false,1./60.)
        _check(absf(top.y-world.stage.aim.y)<.025,"停下归中 "+str(n))
    var file:=FileAccess.open(folder.path_join("landmarks.json"),FileAccess.WRITE)
    _check(file!=null,"写入地标坐标")
    if file:
        file.store_string(JSON.stringify(map_info))
        file.close()
    _check(largest/smallest<=1.1,"机位间角色高度偏差超过 10%")
    print("VIEWS ",checked," HERO ",snappedf(smallest,.0001),"–",snappedf(largest,.0001)," MARKERS ",markers," FAIL ",failures)
    ink.free()
    world.free()
    game.free()
    await process_frame
    quit(1 if failures else 0)

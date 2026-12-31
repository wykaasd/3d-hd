extends Node3D

# The host owns input and the 2-D UI. All world markers and people are meshes.
const Terrain = preload("res://world/terrain.gd")
const People = preload("res://world/people.gd")
const Look = preload("res://world/look.gd")
var land: Terrain
const Realm=preload("res://world/realm.gd")
const Layout=preload("res://world/layout.gd")
var world:Realm
var districts:Array[Look]=[]
var sun:=DirectionalLight3D.new()
var sky:=Environment.new()
var dusk:=0.
var warmth:=1.
var shafts:=1.
var whole:=false
var chart:=false
var pitch:=90.
var target_region:=0
var cam := Camera3D.new()
var people := People.new()
var look:Look
var target := "A"
var aim := Vector3.ZERO
var activity := ""
var time := 0.
var height := 38.5
var zoom := 26.5
var markers: Array[Node3D] = []
var breadcrumb: Array[MeshInstance3D] = []
var route_length := 0
var beacon := Node3D.new()
var caption := Label3D.new()
var me := Label3D.new()
var halo := MeshInstance3D.new()
var anchor := Vector3.ZERO
var hide_marks := false
var map_overlay := false
var reduced := false
var vista := 0.
var yaw := 0.
var progress := 0.
var idle := true
var group := []
const Framing = preload("res://world/framing.gd")
var overview_pose: Transform3D
var full_pose: Transform3D

func setup(terrain:Realm) -> void:
    world=terrain
    cam.near=.25
    cam.far=155.
    cam.environment=sky
    sky.background_mode=Environment.BG_COLOR
    sky.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
    sky.fog_enabled=true
    sky.fog_mode=Environment.FOG_MODE_DEPTH
    sky.tonemap_mode=Environment.TONE_MAPPER_FILMIC
    add_child(cam)
    cam.current=true
    add_child(sun)
    sun.shadow_enabled=true
    sun.directional_shadow_max_distance=68.
    sun.shadow_blur=1.25
    sun.shadow_bias=.055
    sun.shadow_normal_bias=.43
    for area in world.areas:
        var n:=area.number
        var district:=Look.new()
        district.name="District%d"%n
        add_child(district)
        # Mesh banking uses the imported transforms. Offset only once,
        # after baking. No original blockout needs to remain in the tree.
        var blockout:Node3D=load("res://world/maps/%02d/blockout.glb"%n).instantiate()
        district.add_child(blockout)
        district.build(area,blockout,world.source[n-1],cam,sun)
        blockout.free()
        district.position=Layout.origin(n)
        district.air.layer.hide()
        districts.append(district)
    var hills:=preload("res://world/watershed.gd").new()
    add_child(hills)
    hills.build(world,districts[0].buildings.palette,districts[1].river.surface)
    var grove:=preload("res://world/woodland.gd").new()
    add_child(grove)
    grove.plant(hills,districts[0].buildings.base,districts[0].foliage.material)
    var roads:=preload("res://world/causeways.gd").new()
    add_child(roads)
    roads.build(world,districts[0].buildings)
    add_child(people)
    people.build(world)
    land=world.areas[0]
    _landmarks()

func select_region(n:int) -> void:
    land=world.areas[n-1]
    look=districts[n-1]
    var subjects:=Framing.landmarks(land,look.buildings.installed)
    overview_pose=Framing.overview(subjects).translated(Layout.origin(n))
    full_pose=Framing.overview(subjects,Framing.FULL_AREA).translated(Layout.origin(n))
    var keys:=land.anchors.keys()
    for i in markers.size():
        var tag:=markers[i] as Label3D
        tag.hide()
        if i>=keys.size():continue
        tag.text=keys[i]
        tag.position=world.address(n,keys[i])+Vector3.UP*.76

func _daylight(active:Look,dt:float,wide:bool) -> void:
    var alpha:=1. if dt<=0. or wide else 1.-exp(-2.3*dt)
    var goal:=active.env
    var noon:=whole
    # Carry exposure, reflection colour and post-processing together over
    # each threshold, even when the active particle set changes.
    dusk=lerpf(dusk,1. if active.dark and not noon else 0.,alpha)
    warmth=lerpf(warmth,1. if active.scheme in ["dawn","garden","harbour"] else 0.,alpha)
    shafts=lerpf(shafts,0. if active.dark else (.24 if active.scheme=="rain" else 1.),alpha)
    active.air.lens.set_shader_parameter("night",dusk)
    active.air.lens.set_shader_parameter("daylight",warmth)
    active.air.lens.set_shader_parameter("shafts",shafts)
    sky.fog_enabled=not whole
    sky.tonemap_white=lerpf(sky.tonemap_white,1.53 if noon else goal.tonemap_white,alpha)
    sky.tonemap_exposure=lerpf(sky.tonemap_exposure,.94 if noon else goal.tonemap_exposure,alpha)
    sky.background_color=sky.background_color.lerp(goal.background_color,alpha)
    sky.ambient_light_color=sky.ambient_light_color.lerp(Color("bad9f9") if noon else goal.ambient_light_color,alpha)
    sky.ambient_light_energy=lerpf(sky.ambient_light_energy,.7 if noon else goal.ambient_light_energy,alpha)
    sky.fog_light_color=sky.fog_light_color.lerp(goal.fog_light_color,alpha)
    sky.fog_density=lerpf(sky.fog_density,goal.fog_density,alpha)
    sky.fog_depth_begin=lerpf(sky.fog_depth_begin,goal.fog_depth_begin,alpha)
    sky.fog_depth_end=lerpf(sky.fog_depth_end,goal.fog_depth_end,alpha)
    sun.light_energy=lerpf(sun.light_energy,1.35 if noon else active.key_energy,alpha)
    sun.light_color=sun.light_color.lerp(Color("ffebc3") if noon else active.key_color,alpha)
    active.air.lens.set_shader_parameter("tint",sun.light_color)
    sun.rotation_degrees=sun.rotation_degrees.lerp(Vector3(-48.,-46.,0.) if noon else active.key_angle,alpha)
    sun.shadow_opacity=lerpf(sun.shadow_opacity,.77 if noon else active.shadow_opacity,alpha)
    sun.directional_shadow_max_distance=650. if noon else (281. if wide else 68.)
    sun.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL if wide else DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS

func _unlit(color: Color,glow: float=0.) -> StandardMaterial3D:
    var mat := StandardMaterial3D.new()
    mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    mat.albedo_color = color
    mat.emission_enabled = glow>0.
    mat.emission = color*glow
    return mat

func _landmarks() -> void:
    var gold := _unlit(Color("ffcf62"),.12)
    var mint := _unlit(Color("81ead2"))
    add_child(beacon)
    var circle := TorusMesh.new()
    circle.inner_radius = .878
    circle.outer_radius = .94
    circle.rings = 32
    circle.ring_segments = 6
    halo.layers = 2
    halo.mesh = circle
    halo.material_override = gold
    halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    halo.position.y = .10
    beacon.add_child(halo)
    beacon.add_child(caption)
    _label(caption,"",28,Color("ffedbe"))
    caption.position.y = 3.17
    _label(me,"◆",28,Color("5cffe9"))
    me.outline_size=10
    me.pixel_size=.10
    me.render_priority=10
    add_child(me)
    me.hide()
    for letter in land.anchors:
        var tag := Label3D.new()
        tag.name = letter
        _label(tag,letter,24,Color("fff0c1"))
        tag.pixel_size = .085
        tag.position = land.target(letter)+Vector3.UP*.76
        add_child(tag)
        markers.append(tag)
        tag.hide()
    var spark := BoxMesh.new()
    spark.size = Vector3(.18,.055,.18)
    for i in 12:
        var part := MeshInstance3D.new()
        part.layers = 2
        part.mesh = spark
        part.material_override = mint
        part.rotation.y = PI*.25
        part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        add_child(part)
        part.hide()
        breadcrumb.append(part)

func _label(tag: Label3D,word: String,size: int,tint: Color) -> void:
    tag.layers = 2
    tag.text = word
    tag.font_size = size
    tag.pixel_size = .017
    tag.outline_size = 8
    tag.outline_modulate = Color("0a181a")
    tag.modulate = tint
    tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    tag.no_depth_test = true
    tag.render_priority = 7
    tag.shaded = false

func reset(p: Vector3) -> void:
    aim = p
    progress = 0.
    mark_route([])
    people.teleport(p)
    vista = _vista(p)
    yaw = _bearing(p)
    _camera(false)

func perform(key: String,cast: Array,fx: String,cue: String) -> void:
    highlight(key)
    activity = fx
    group = cast.duplicate()
    people.perform(world.address(land.number,key),cast,cue)
    for item in districts:item.buildings.cast_positions(people.party)
    look.set_look(activity,aim-look.position)

func highlight(key: String,n:=0) -> void:
    target = key
    target_region=n if n else land.number
    anchor=world.address(target_region,key)
    beacon.position = anchor
    caption.text = "◇ "+str(world.landmarks(target_region)[key].label).get_slice("／",0)

func mark_route(path: Array) -> void:
    route_length = mini(path.size(),breadcrumb.size())
    for i in route_length:
        breadcrumb[i].position = path[i]+Vector3.UP*.09
    for i in breadcrumb.size():
        breadcrumb[i].visible = not hide_marks and i<route_length

# 透视相机沿自身上轴构图。视野在角色脚下恒为 17.8 米，
# 57 像素站姿约占画面高度的 13.4%，变俯角时无需缩放角色。
const FRAME_METRES := 17.8
const FOV := 26.5
const CENTRE_Y := .571
const OVERLOOKS := {1:["A","H","L"],2:["A","O","F"],3:["A","K"],4:["A","J","L"]}

func _bearing(p: Vector3) -> float:
    var yard:=minf(p.distance_to(world.address(2,"O")),p.distance_to(world.address(2,"A")))
    return deg_to_rad(11.5)*(1.-smoothstep(4.,17.,yard))

func _vista(p: Vector3) -> float:
    var amount:=0.
    for n in OVERLOOKS:
        for key in OVERLOOKS[n]:
            amount=maxf(amount,1.-smoothstep(3.,13.,p.distance_to(world.address(n,key))))
    return amount

func _track(p: Vector3, moving: bool, dt: float) -> void:
    if dt<=0.:
        aim=p
        return
    var delta := p-aim
    var lateral := Vector3(delta.x,0.,delta.z)
    aim += lateral - (lateral*exp(-19.*dt)).limit_length(.48)
    # 台阶不带动每一帧上下点头，累计升降后跟进，停下再平稳归中。
    var gap := clampf(delta.y,-1.5,1.5)
    aim.y = p.y-gap if moving else p.y-gap*exp(-4.2*dt)
    var blend := 1.-exp(-3.8*dt)
    vista = lerpf(vista,_vista(p),blend)
    yaw = lerpf(yaw,_bearing(p),blend)

func _camera(wide: bool) -> void:
    if whole:
        var viewport:=get_viewport().get_visible_rect().size
        var axes:=Basis(Vector3.RIGHT,deg_to_rad(-pitch))
        var coverage:=maxf(Layout.BOUNDS.size.y*sin(deg_to_rad(pitch))+cos(deg_to_rad(pitch))*38.,Layout.BOUNDS.size.x*viewport.y/viewport.x)
        var center:=Layout.BOUNDS.get_center()
        if chart:
            var units:=Layout.BOUNDS.size.y/Layout.PANEL.size.y
            coverage=Layout.SCREEN.y*units
            center+=(Layout.SCREEN*.5-Layout.PANEL.get_center())*units
        cam.set_orthogonal(coverage,1.,650.)
        cam.transform=Transform3D(axes,Vector3(center.x,4.,center.y)+axes.z*320.)
        return
    cam.projection=Camera3D.PROJECTION_PERSPECTIVE
    cam.near=.25
    cam.far=375. if wide else 152.
    if wide:
        cam.fov = Framing.FOV
        cam.transform = overview_pose if map_overlay else full_pose
        return
    # 牌楼和谷前的瀑布高出远景，入口用更低的仰望构图，保留完整屋脊与水头。
    height = lerpf(32.5,22.,vista)
    var entrance:=1.-smoothstep(1.5,13.,aim.distance_to(world.address(1,"A")))
    height=lerpf(height,8.2,entrance)
    var valley:=1.-smoothstep(1.5,13.,aim.distance_to(world.address(2,"A")))
    height=lerpf(height,19.,valley)
    height=lerpf(height,38.,1.-smoothstep(1.5,13.,aim.distance_to(world.address(3,"A"))))
    var court:=1.-smoothstep(2.,11.,aim.distance_to(world.address(2,"O")))
    var fall:=1.-smoothstep(2.,12.,aim.distance_to(world.address(2,"F")))
    height=lerpf(height,13.,maxf(court,fall))
    cam.fov = lerpf(FOV,28.,vista)
    zoom = FRAME_METRES/(2.*tan(deg_to_rad(cam.fov*.5)))
    cam.rotation = Vector3(-deg_to_rad(height),yaw,0.)
    var axes := cam.transform.basis
    var offset := 1.16+(CENTRE_Y-.5)*FRAME_METRES
    var side:=1.03*(1.-smoothstep(3.,14.,aim.distance_to(world.address(1,"A"))))
    cam.position = aim+Vector3.UP*.052+axes.x*side+axes.y*offset+axes.z*zoom

func map_layout(wide: bool,overlay:=false,labels:=true) -> void:
    whole=false
    chart=false
    map_overlay=wide and overlay
    hide_marks=wide and (overlay or not labels)
    look.air.lens.set_shader_parameter("sidebar",map_overlay)
    for i in markers.size(): markers[i].visible=wide and not hide_marks and i<land.anchors.size()
    me.visible=wide and not hide_marks
    for i in breadcrumb.size(): breadcrumb[i].visible=not hide_marks and i<route_length

func follow(p: Vector3,dir: Vector2,moving: bool,meters: float,wide: bool,dt: float,running: bool=false) -> void:
    if not reduced: time += dt
    me.position=p+Vector3.UP*2.65
    _track(p,moving,dt)
    _camera(wide)
    caption.visible = not wide and p.distance_to(anchor)>3.4
    caption.position.y = 2.97+.11*sin(time*2.7)
    halo.visible = not hide_marks and (wide or p.distance_to(anchor)>2.2)
    halo.scale = Vector3.ONE*((2. if wide else .97)+.045*sin(time*3.5))
    for i in breadcrumb.size():
        if breadcrumb[i].visible: breadcrumb[i].scale = Vector3.ONE*(1.+.42*sin(time*7.-float(i)))
    var local:=world.district(p)
    var active:=districts[local-1] if local and not wide else look
    var distance:float=(cam.global_position-p).dot(cam.global_transform.basis.z)
    for item in districts:
        item.tick(p,wide,time,dt,distance,reduced,active==item,whole)
    _daylight(active,dt,wide)
    districts[1].river.sync(cam,wide,dusk)
    people.visible=not whole
    people.actor_wash=people.actor_wash.lerp(active.actor_wash,1. if dt<=0. else 1.-exp(-2.3*dt))
    people.reduced=reduced
    people.tick(p,dir,moving,meters,wide,dt,running,cam.transform.basis.y)

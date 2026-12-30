extends Node3D

# The host owns input and the 2-D UI. All world markers and people are meshes.
const Terrain = preload("res://world/terrain.gd")
const People = preload("res://world/people.gd")
const Look = preload("res://world/look.gd")
var land: Terrain
var geometry: Node3D
var cam := Camera3D.new()
var people := People.new()
var look := Look.new()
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

func setup(terrain: Terrain,folder: String,world: Dictionary) -> void:
    land = terrain
    geometry = load(folder+"blockout.glb").instantiate()
    add_child(geometry)
    cam.far = 420.
    cam.near = .25
    add_child(cam)
    cam.current = true
    add_child(look)
    look.build(land,geometry,world,cam)
    add_child(people)
    people.build(land)
    var subjects:=Framing.landmarks(land,look.buildings.installed)
    overview_pose = Framing.overview(subjects)
    full_pose = Framing.overview(subjects,Framing.FULL_AREA)
    _landmarks()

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
    people.perform(land.target(key),cast,cue)
    look.buildings.cast_positions(people.party)
    look.set_look(activity,aim)

func highlight(key: String) -> void:
    target = key
    anchor = land.target(key)
    beacon.position = anchor
    caption.text = "◇ "+str(land.info.points[key].label).get_slice("／",0)

func mark_route(path: Array) -> void:
    route_length = mini(path.size(),breadcrumb.size())
    for i in route_length:
        breadcrumb[i].position = path[i]+Vector3.UP*.09
    for i in breadcrumb.size():
        breadcrumb[i].visible = not hide_marks and i<route_length

func crossing() -> void:
    look.flash(aim)

# 透视相机沿自身上轴构图。视野在角色脚下恒为 17.8 米，
# 57 像素站姿约占画面高度的 13.4%，变俯角时无需缩放角色。
const FRAME_METRES := 17.8
const FOV := 26.5
const CENTRE_Y := .571
const OVERLOOKS := {1:["A","H","L"],2:["A","O","F"],3:["A","K"],4:["A","J","L"]}

func _bearing(p: Vector3) -> float:
    if land.number!=2: return 0.
    var yard := minf(p.distance_to(land.target("O")),p.distance_to(land.target("A")))
    return deg_to_rad(11.5)*(1.-smoothstep(4.,17.,yard))

func _vista(p: Vector3) -> float:
    var amount:=0.
    for key in OVERLOOKS.get(land.number,[]):
        amount=maxf(amount,1.-smoothstep(3.,13.,p.distance_to(land.target(key))))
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
    if wide:
        cam.fov = Framing.FOV
        cam.transform = overview_pose if map_overlay else full_pose
        return
    # 牌楼和谷前的瀑布高出远景，入口用更低的仰望构图，保留完整屋脊与水头。
    height = lerpf(32.5,22.,vista)
    if land.number<=2:
        var entry := 1.-smoothstep(1.5,13.,aim.distance_to(land.target("A")))
        height = lerpf(height,8.2 if land.number==1 else 3.5,entry)
        if land.number==2:
            var court := 1.-smoothstep(2.,11.,aim.distance_to(land.target("O")))
            var fall := 1.-smoothstep(2.,12.,aim.distance_to(land.target("F")))
            height = lerpf(height,13.,maxf(court,fall))
    cam.fov = lerpf(FOV,28.,vista)
    zoom = FRAME_METRES/(2.*tan(deg_to_rad(cam.fov*.5)))
    cam.rotation = Vector3(-deg_to_rad(height),yaw,0.)
    var axes := cam.transform.basis
    var offset := 1.16+(CENTRE_Y-.5)*FRAME_METRES
    var side := 0.
    if land.number==1:
        side = 1.03*(1.-smoothstep(3.,14.,aim.distance_to(land.target("A"))))
    cam.position = aim+Vector3.UP*.052+axes.x*side+axes.y*offset+axes.z*zoom

func map_layout(wide: bool,overlay:=false,labels:=true) -> void:
    map_overlay=wide and overlay
    hide_marks=wide and (overlay or not labels)
    look.air.lens.set_shader_parameter("sidebar",map_overlay)
    for tag in markers: tag.visible=wide and not hide_marks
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
    look.tick(p,wide,time,dt,(cam.global_position-p).dot(cam.global_transform.basis.z),reduced)
    people.actor_wash=look.actor_wash
    people.reduced=reduced
    people.tick(p,dir,moving,meters,wide,dt,running,cam.transform.basis.y)

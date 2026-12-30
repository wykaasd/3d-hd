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
var beacon := Node3D.new()
var caption := Label3D.new()
var me := Label3D.new()
var halo := MeshInstance3D.new()
var anchor := Vector3.ZERO
var center := Vector3.ZERO
var diameter := 90.
var watch := false
var progress := 0.
var idle := true
var group := []
var world_data: Dictionary

func setup(terrain: Terrain,folder: String,world: Dictionary) -> void:
    land = terrain
    world_data = world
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
    var lo := Vector3.INF
    var hi := -lo
    for p in land.positions.values():
        lo = lo.min(p)
        hi = hi.max(p)
    center = (lo+hi)*.5
    diameter = maxf((hi.x-lo.x)/1.65,(hi.z-lo.z)*.93)+10.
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
    circle.inner_radius = .84
    circle.outer_radius = .94
    circle.rings = 32
    circle.ring_segments = 6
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
        part.mesh = spark
        part.material_override = mint
        part.rotation.y = PI*.25
        part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        add_child(part)
        part.hide()
        breadcrumb.append(part)

func _label(tag: Label3D,word: String,size: int,tint: Color) -> void:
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
    watch = false
    progress = 0.
    mark_route([])
    people.teleport(p)
    height = _pitch(p)
    zoom = _range(p)

func perform(key: String,cast: Array,fx: String,cue: String) -> void:
    target = key
    activity = fx
    group = cast.duplicate()
    anchor = land.target(target)
    beacon.position = anchor
    caption.text = "◇ "+str(land.info.points[key].label).get_slice("／",0)
    people.perform(anchor,cast,cue)
    look.set_look(activity,aim)

func mark_route(path: Array) -> void:
    for i in breadcrumb.size():
        var dot := breadcrumb[i]
        dot.visible = i<path.size()
        if dot.visible:
            dot.position = path[i]+Vector3.UP*.09

func crossing() -> void:
    look.flash(aim)

func _pitch(p: Vector3) -> float:
    var angle: float = [36.,40.,41.,39.,44.,43.][land.number-1]
    for cue in world_data.camera.cues:
        var distance := p.distance_to(Vector3(cue.x,cue.y,cue.z))
        var blend := 1.-smoothstep(.1,float(cue.radius),distance)
        angle = lerpf(angle,clampf(float(cue.settings.pitch),32.,48.),blend*.56)
    return lerpf(angle,28.5,_facade(p))

func _range(p: Vector3) -> float:
    var distance := 26.
    for cue in world_data.camera.cues:
        var d := p.distance_to(Vector3(cue.x,cue.y,cue.z))
        var blend := 1.-smoothstep(.1,float(cue.radius),d)
        distance = lerpf(distance,clampf(float(cue.settings.distance),23.,31.),blend)
    return lerpf(distance,33.5,_facade(p))

func _facade(p: Vector3) -> float:
    var weight:=0.
    for anchor_key in {1:["H"],2:["K","D"],4:["J"]}.get(land.number,[]):
        var d:=p.distance_to(land.target(anchor_key))
        weight=maxf(weight,1.-smoothstep(2.,9.,d))
    return weight

func follow(p: Vector3,dir: Vector2,moving: bool,meters: float,wide: bool,dt: float,running: bool=false) -> void:
    time += dt
    if wide!=watch:
        for tag in markers: tag.visible = wide
        watch = wide
    me.visible=wide
    me.position=p+Vector3.UP*2.65
    if dt<=0.:
        aim = p
    else:
        aim = aim.lerp(p,1.-exp(-19.*dt))
        var lag := aim-p
        if lag.length()>.48: aim = p + lag.normalized()*.48
    height = lerpf(height,_pitch(p),1.-exp(-4.*dt))
    zoom = lerpf(zoom,_range(p),1.-exp(-3.8*dt))
    var pitch := deg_to_rad(60. if wide else height)
    var pivot := center+Vector3(0.,1.8,diameter*.18) if wide else aim+Vector3.UP*1.1
    cam.projection = Camera3D.PROJECTION_ORTHOGONAL if wide else Camera3D.PROJECTION_PERSPECTIVE
    if wide: cam.size = diameter*1.65
    cam.fov = 27.
    cam.position = pivot+Vector3(0.,sin(pitch),cos(pitch))*(112. if wide else zoom)
    cam.rotation.x = -pitch - (0. if wide else deg_to_rad(2.38))
    caption.visible = not wide and p.distance_to(anchor)>3.4
    caption.position.y = 2.97+.11*sin(time*2.7)
    halo.scale = Vector3.ONE*((2. if wide else .97)+.07*sin(time*3.5))
    for i in breadcrumb.size():
        if breadcrumb[i].visible: breadcrumb[i].scale = Vector3.ONE*(1.+.42*sin(time*7.-float(i)))
    people.tick(p,dir,moving,meters,wide,dt,running,cam.transform.basis.y)
    look.tick(p,wide,time,dt)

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
var reduced := false
var vista := 0.
var yaw := 0.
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
    # Orthographic height in metres. Fit the map into the left 1290 × 710
    # of the 1600 × 900 view, allowing for the top strip and the key on the right.
    diameter = maxf((hi.x-lo.x+10.)*900./1240.,((hi.z-lo.z)*.866+(hi.y-lo.y)*.5+10.)*900./696.)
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
    watch = false
    progress = 0.
    mark_route([])
    people.teleport(p)
    vista = _vista(p)
    yaw = _bearing(p)
    height = _pitch(p)
    zoom = _range(p)

func perform(key: String,cast: Array,fx: String,cue: String) -> void:
    highlight(key)
    activity = fx
    group = cast.duplicate()
    people.perform(land.target(key),cast,cue)
    look.set_look(activity,aim)

func highlight(key: String) -> void:
    target = key
    anchor = land.target(key)
    beacon.position = anchor
    caption.text = "◇ "+str(land.info.points[key].label).get_slice("／",0)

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
    var low:=12.5
    if land.number==1: low-=5.1*_approach(p)
    if land.number==2: low-=6.1*_approach(p)+3.8*(1.-smoothstep(2.,10.,p.distance_to(land.target("O"))))
    return lerpf(lerpf(angle-5.,26.,_facade(p)),low,_vista(p))

func _bearing(p: Vector3) -> float:
    if land.number!=2: return 0.
    var yard:=1.-smoothstep(3.,17.,p.distance_to(land.target("O")))
    return deg_to_rad(11.5)*maxf(_approach(p),yard)

func _approach(p: Vector3) -> float:
    return 1.-smoothstep(3.,14.,p.distance_to(land.target("A"))) if land.number<=2 else 0.

# Open the horizon at gateways and overlooks. The overhead map and
# close-quarters encounters retain their own projection and bearings.
const VIEWS := {1:["A","H","L"],2:["A","E","J","K","D","O","F"],3:["A","K"],4:["A","J","L"]}
func _vista(p: Vector3) -> float:
    var amount:=0.
    for key in VIEWS.get(land.number,[]):
        amount=maxf(amount,1.-smoothstep(2.5,12.,p.distance_to(land.target(key))))

    return amount

func _range(p: Vector3) -> float:
    var distance := 26.
    for cue in world_data.camera.cues:
        var d := p.distance_to(Vector3(cue.x,cue.y,cue.z))
        var blend := 1.-smoothstep(.1,float(cue.radius),d)
        distance = lerpf(distance,clampf(float(cue.settings.distance),23.,31.),blend)
    return lerpf(lerpf(distance,33.5,_facade(p)),23.8+4.2*_approach(p),_vista(p))

func _facade(p: Vector3) -> float:
    var weight:=0.
    for anchor_key in {1:["H"],2:["K","D"],4:["J"]}.get(land.number,[]):
        var d:=p.distance_to(land.target(anchor_key))
        weight=maxf(weight,1.-smoothstep(2.,9.,d))
    return weight

func follow(p: Vector3,dir: Vector2,moving: bool,meters: float,wide: bool,dt: float,running: bool=false) -> void:
    if not reduced: time += dt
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
    vista = lerpf(vista,_vista(p),1.-exp(-3.8*dt))
    height = lerpf(height,_pitch(p),1.-exp(-4.*dt))
    zoom = lerpf(zoom,_range(p),1.-exp(-3.8*dt))
    var pitch := deg_to_rad(60. if wide else height)
    var pivot := aim+Vector3.UP*1.1
    if not wide:
        pivot+=Vector3.UP*(.96 if land.number==1 else 1.65)*_approach(aim)
        if land.number==1: pivot+=Vector3.RIGHT*1.03*_approach(aim)
    if wide:
        var screen_up := Vector3(0.,cos(pitch),-sin(pitch))
        pivot = center + (Vector3.RIGHT*155. + screen_up*47.) * diameter / 900.
    cam.projection = Camera3D.PROJECTION_ORTHOGONAL if wide else Camera3D.PROJECTION_PERSPECTIVE
    if wide: cam.size = diameter
    cam.fov = 29.+4.6*vista
    yaw=lerpf(yaw,_bearing(p),1.-exp(-3.8*dt))
    var bearing:=0. if wide else yaw
    cam.position = pivot+Vector3(0.,sin(pitch),cos(pitch)).rotated(Vector3.UP,bearing)*(112. if wide else zoom)
    cam.rotation = Vector3(-pitch - (0. if wide else deg_to_rad(2.38-2.95*vista)),bearing,0.)
    caption.visible = not wide and p.distance_to(anchor)>3.4
    caption.position.y = 2.97+.11*sin(time*2.7)
    halo.visible = wide or p.distance_to(anchor)>2.2
    halo.scale = Vector3.ONE*((2. if wide else .97)+.045*sin(time*3.5))
    for i in breadcrumb.size():
        if breadcrumb[i].visible: breadcrumb[i].scale = Vector3.ONE*(1.+.42*sin(time*7.-float(i)))
    people.tick(p,dir,moving,meters,wide,dt,running,cam.transform.basis.y)
    look.tick(p,wide,time,dt,zoom,reduced)

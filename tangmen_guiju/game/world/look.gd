extends Node3D

const Terrain = preload("res://world/terrain.gd")
const Architecture = preload("res://world/architecture.gd")
const Understory = preload("res://world/understory.gd")
const Air = preload("res://world/atmosphere.gd")
var air := Air.new()
var peaks := preload("res://world/peaks.gd").new()
var falls := preload("res://world/cascade.gd").new()
var banks := Understory.new()
var foliage := preload("res://world/foliage.gd").new()
var buildings := Architecture.new()
var land: Terrain
var sun := DirectionalLight3D.new()
var camera: Camera3D
var env := Environment.new()
var lamps: Array[OmniLight3D] = []
var dark := false
var actor_wash := Color.WHITE
var mode := ""
var flash_left := 0.
var wave := OmniLight3D.new()
const Reflection = preload("res://world/reflection.gd")
var river: Reflection

func build(terrain: Terrain,geo: Node3D,data: Dictionary,cam: Camera3D) -> void:
    land = terrain
    camera = cam
    add_child(buildings)
    buildings.build(land,geo,data)
    add_child(banks)
    banks.build(buildings,data)
    buildings.contacts.upload(buildings.base)
    add_child(peaks)
    add_child(falls)
    if land.number<=4: peaks.build(land.number)
    falls.build(land,data)
    add_child(foliage)
    if land.number<=4:
        foliage.plant(land,buildings.installed,buildings.bamboo_tips)
        buildings.palette.append(foliage.material)
    camera.environment = env
    env.background_mode = Environment.BG_COLOR
    env.background_color = Color("163239")
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.fog_enabled = true
    env.fog_mode = Environment.FOG_MODE_DEPTH
    env.fog_density = .86
    add_child(sun)
    sun.rotation_degrees = Vector3(-38.,-47.,0.)
    sun.shadow_enabled = true
    sun.directional_shadow_max_distance = 68.
    sun.shadow_opacity = .90
    sun.shadow_blur = 1.25
    sun.shadow_bias = .055
    sun.shadow_normal_bias = .43
    var sources: Array = data.lights.duplicate()
    for p in banks.lantern_lights:
        sources.append({"x":p.x,"y":p.y,"z":p.z})
    for l in sources:
        var light := OmniLight3D.new()
        light.position = Vector3(l.x,l.y+land.rise(l.x,l.z),l.z)
        light.light_color = Color("ff9a4b")
        light.light_energy = 2.1
        var indoor:=land.number>=5
        var phase:=fposmod(l.x*.327+l.z*.137,1.)
        light.omni_range = lerpf(5.65,7.35,phase) if indoor else 7.8
        light.omni_attenuation = lerpf(1.16,1.59,phase) if indoor else 1.42
        light.shadow_caster_mask=1
        light.shadow_normal_bias=.21
        light.shadow_bias=.033
        light.shadow_opacity=.91
        light.shadow_blur=1.38
        light.omni_shadow_mode=OmniLight3D.SHADOW_CUBE
        add_child(light)
        lamps.append(light)
    if land.number in [2,3,4]:
        river = Reflection.new()
        add_child(river)
        river.build(banks.ground_mesh,cam,land.number,buildings.coast)
    add_child(air)
    air.build(land.number,cam,lamps)
    add_child(wave)
    wave.light_color = Color("8ffae0")
    wave.omni_range = 10.
    wave.visible = false
    set_look("",Vector3.ZERO)

# Key, sky fill and distant mist are deliberately independent. For example,
# a cold sky still lights the shaded side of an amber sunlit stair.
const LIGHTS := {
    "rain": ["b1d7ff",.58,"a8bee5",.59,"687fa1","ffc075"],
    "dawn": ["ffe4b8",.79,"bed4ef",.69,"b5cfdf","ffb95c"],
    "sunset": ["ffd395",.88,"bbcae8",.64,"d4c6ab","ffb266"],
    "garden": ["ffebc3",.77,"b3cdec",.71,"a7c7db","ffb454"],
    "harbour": ["ffdc9f",.81,"a5cfe9",.71,"c1dcd8","ffba67"],
    "night": ["98cbff",.57,"9ba8de",.51,"667da4","ffaf5f"],
    "study": ["a9d4ff",.52,"9a9ecb",.50,"6f7390","ffb365"],
    "poison": ["98ebcf",.63,"8eaaba",.52,"6bada1","dfec83"],
    "blood": ["ffa698",.52,"9991c8",.48,"934752","ff7736"],
    "soul": ["b0dbff",.59,"83bcde",.53,"4b9aad","76f7d6"],
}
var scheme := ""
var fog_amount := .68

func set_look(fx: String,p: Vector3) -> void:
    mode = fx
    _palette(p)

func _palette(p: Vector3) -> void:
    var key: String = ["dawn","garden","garden","harbour","study","blood"][land.number-1]
    if land.number==6:
        if p.z<17.: key = "soul"
    elif land.number<=4:
        if mode=="雨": key = "rain"
        elif mode=="毒" and land.number==3: key = "poison"
        elif mode in ["夜","血","魂"]: key = "poison" if land.number==3 else "night"
        elif mode=="晨": key = "dawn"
        elif mode=="暮": key = "sunset"
    if key==scheme: return
    scheme = key
    dark = key in ["night","study","poison","blood","soul"]
    # Filmic handles the shoulder. Only day scenes receive a warm key boost.
    env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
    env.tonemap_exposure=.98 if dark else .934
    env.tonemap_white=3.4 if dark or key=="rain" else (1.41 if key=="garden" else 1.66)
    var swatch: Array = LIGHTS[key]
    var reflected := Color(swatch[4]).lerp(Color(swatch[0]),.36) if dark else Color(swatch[0]).lerp(Color(swatch[2]),.27)
    actor_wash = Color.WHITE.lerp(reflected,.25 if dark else .16)
    env.background_color = Color(swatch[4])
    fog_amount = .78 if dark else (.57 if land.number==2 else .68)
    sun.shadow_opacity = .82 if dark else .87
    sun.rotation_degrees=Vector3(-23.,-61.,0.) if key=="sunset" else Vector3(-38.,-47.,0.)
    sun.light_color = Color(swatch[0])
    sun.light_energy = float(swatch[1]) * (1.0 if dark or key=="rain" else 1.62)
    env.ambient_light_color = Color(swatch[2])
    env.ambient_light_energy = float(swatch[3]) if dark or key=="rain" else sun.light_energy*.485
    env.fog_light_color = Color(swatch[4])
    for lamp in lamps: lamp.light_color = Color(swatch[5])
    air.lens.set_shader_parameter("shafts",0. if dark else (.24 if key=="rain" else 1.))
    air.lens.set_shader_parameter("tint",Color(swatch[0]))
    air.lens.set_shader_parameter("daylight",key in ["dawn","garden","harbour"])

func flash(at: Vector3) -> void:
    flash_left = .64
    wave.position = at+Vector3.UP*2.

func tick(p: Vector3,wide: bool,t: float,dt: float,zoom: float,reduced: bool) -> void:
    _palette(p)
    env.fog_density=fog_amount*(.41 if wide else 1.)
    env.fog_depth_begin = zoom + (-18. if wide else 1.8)
    env.fog_depth_end = zoom+(104. if wide else (86. if land.number<=2 else (39. if land.number<5 else 22.)))
    air.lens.set_shader_parameter("focus_depth",zoom)
    if reduced: flash_left=0.
    if land.number<=4:
        foliage.material.set_shader_parameter("clock",t)
    buildings.tick(p,wide,dark,mode=="雨",t)
    if land.number==6:
        banks.set_spirit(p.z<17.)
        banks.bed.set_shader_parameter("atlas",wide)
    if land.number==1: banks.bed.set_shader_parameter("night",dark)
    flash_left = maxf(0.,flash_left-dt)
    air.tick(p,wide,dark,t,mode,flash_left)
    if reduced: air.dust.hide()
    peaks.set_sky(wide,dark,mode=="暮")
    falls.tick(t,wide,dark)
    if river: river.sync(camera,wide,dark)
    wave.visible = flash_left>0.
    wave.light_energy = 14.*sin(flash_left*PI/.64)
    for i in lamps.size():
        var light := lamps[i]
        var distance:=p.distance_to(light.position)
        var fade:=smoothstep(12.5,19.5,distance) if land.number>=5 else smoothstep(25.,32.,distance)
        light.visible=not wide and fade<1.
        if land.number==6 and (light.position.z<17.)!=(p.z<17.): light.visible=false
        if land.number==5 and preload("res://world/grounds.gd").upstairs_light(p,light.position):
            light.visible=false
        # Indoor walls always block local light. Outside, spend shadow faces
        # only on nearby night lamps, with a fade when leaving their radius.
        var shadow:=land.number>=5 or (dark and distance<14.)
        if light.shadow_enabled!=shadow: light.shadow_enabled=shadow
        if not light.visible: continue
        if land.number<5 and shadow: light.shadow_opacity=.88*(1.-smoothstep(9.,14.,distance))
        var energy:=1.92 if dark else (1.02 if mode=="暮" else .58)
        if land.number>=5: energy*=.81
        light.light_energy=(1.-fade)*(energy+.12*sin(t*4.3+i*4.7)+.06*sin(t*11.2+i))

extends Node3D

const Terrain = preload("res://world/terrain.gd")
const Architecture = preload("res://world/architecture.gd")
const Understory = preload("res://world/understory.gd")
const Air = preload("res://world/atmosphere.gd")
var air := Air.new()
var banks := Understory.new()
var buildings := Architecture.new()
var land: Terrain
var sun := DirectionalLight3D.new()
var camera: Camera3D
var env := Environment.new()
var lamps: Array[OmniLight3D] = []
var dark := false
var mode := ""
var flash_left := 0.
var wave := OmniLight3D.new()

func build(terrain: Terrain,geo: Node3D,data: Dictionary,cam: Camera3D) -> void:
    land = terrain
    camera = cam
    add_child(buildings)
    buildings.build(land,geo,data)
    add_child(banks)
    banks.build(land,buildings.base,data,buildings.installed)
    camera.environment = env
    env.background_mode = Environment.BG_COLOR
    env.background_color = Color("163239")
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color("71a4b4")
    env.ambient_light_energy = .68
    env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
    env.fog_enabled = true
    env.fog_mode = Environment.FOG_MODE_DEPTH
    env.fog_depth_begin = 21.
    env.fog_depth_end = 55.
    env.fog_density = .89
    env.fog_light_color = Color("68938e")
    add_child(sun)
    sun.rotation_degrees = Vector3(-49.,-40.,0)
    sun.light_color = Color("ffd6a6")
    sun.light_energy = 1.36
    sun.shadow_enabled = true
    sun.directional_shadow_max_distance = 56.
    sun.shadow_opacity = .76
    for l in data.lights:
        var light := OmniLight3D.new()
        light.position = Vector3(l.x,l.y,l.z)
        light.light_color = Color("ff9a4b")
        light.light_energy = 2.1
        light.omni_range = 6.7
        light.omni_attenuation = 1.5
        add_child(light)
        lamps.append(light)
    add_child(air)
    air.build(land.number,cam,lamps)
    add_child(wave)
    wave.light_color = Color("8ffae0")
    wave.omni_range = 10.
    wave.visible = false
    set_look("",Vector3.ZERO)

func set_look(fx: String,p: Vector3) -> void:
    mode = fx
    dark = land.number>=5 or land.number==3 or mode in ["夜","魂","血"]
    sun.light_color = Color("69a7bf") if dark else (Color("e2d2b8") if land.number==4 else Color("91c2ce"))
    sun.light_energy = .36 if dark else (.61 if land.number==4 else .48)
    env.ambient_light_energy = .32 if dark else .38
    env.fog_light_color = Color("254850") if dark else Color("2a5158")

func flash(at: Vector3) -> void:
    flash_left = .64
    wave.position = at+Vector3.UP*2.

func tick(p: Vector3,wide: bool,t: float,dt: float) -> void:
    buildings.tick(p,wide,dark,mode=="雨",t)
    banks.set_spirit(land.number==6 and p.z<17.)
    env.fog_enabled = not wide
    flash_left = maxf(0.,flash_left-dt)
    air.tick(p,wide,dark,t,mode,flash_left)
    wave.visible = flash_left>0.
    wave.light_energy = 14.*sin(flash_left*PI/.64)
    for i in lamps.size():
        var light := lamps[i]
        light.light_energy = (1.62 if dark else 1.45)+.17*sin(t*4.3+i*4.7)+.06*sin(t*11.2+i)

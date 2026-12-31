extends SubViewport

# One shared half-resolution view for the entire river system. Layer 2 holds the surface,
# overlays and camera effects so sampling this viewport cannot feed back.
var mirror := Camera3D.new()
var surface := ShaderMaterial.new()
var river_y := 0.

func build(basin: MeshInstance3D, main: Camera3D, coast: Texture2D) -> void:
    size = Vector2i(480,270)
    render_target_update_mode = SubViewport.UPDATE_DISABLED
    screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
    world_3d = main.get_world_3d()
    mirror.cull_mask = 1 | 4
    mirror.environment = main.environment
    mirror.near = .24
    mirror.far = 67.
    add_child(mirror)
    mirror.current = true
    basin.layers = 2
    river_y = -.48
    basin.position.y = river_y
    surface.shader = preload("res://world/water.gdshader")
    surface.set_shader_parameter("mirror",get_texture())
    surface.set_shader_parameter("coast",coast)
    surface.set_shader_parameter("valley_origin",preload("res://world/layout.gd").origin(2))
    basin.material_override = surface

func sync(main: Camera3D,overview: bool,night: float) -> void:
    render_target_update_mode = SubViewport.UPDATE_DISABLED if overview else SubViewport.UPDATE_ALWAYS
    surface.set_shader_parameter("wide",overview)
    surface.set_shader_parameter("night",night)
    if overview: return
    var p := main.global_position
    p.y = river_y*2.-p.y
    mirror.global_position = p
    mirror.rotation = Vector3(-main.rotation.x,main.rotation.y,0.)
    mirror.fov = main.fov

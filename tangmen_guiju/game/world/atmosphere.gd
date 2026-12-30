extends Node3D
const Lens = preload("res://world/lens.gdshader")
const Mist = preload("res://world/haze.gdshader")
const Motes = preload("res://world/motes.gdshader")
var layer := MeshInstance3D.new()
var lens := ShaderMaterial.new()
var jewels: Array[Sprite3D] = []
var halos: Array[Sprite3D] = []
var dust := MultiMeshInstance3D.new()
var sparks := ShaderMaterial.new()
var haze := MeshInstance3D.new()
var thin := ShaderMaterial.new()
var mist := MeshInstance3D.new()
var deep := ShaderMaterial.new()
var number := 1
var light_tint := Color("ff9f3a")
var last := ""
var active := 0
var air_alt := 0.
var sparkle: Texture2D
var glare: Texture2D
var motes_count := 0

func build(n: int,cam: Camera3D,lamps: Array) -> void:
    number = n
    var quad:=QuadMesh.new()
    quad.size=Vector2(2.,2.)
    lens.shader=Lens
    lens.set_shader_parameter("map_id",number)
    lens.render_priority=-118
    layer.layers=2
    layer.mesh=quad
    layer.material_override=lens
    layer.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    layer.extra_cull_margin=2048.
    layer.position.z=-1.
    layer.name="TiltShift"
    cam.add_child(layer)
    glare=_glow(80)
    sparkle=_glow(20)
    for light in lamps:
        var pos: Vector3=light.position
        var glow:=_flare(pos+Vector3(0,.04,.39),4.65,glare)
        var core:=_flare(pos+Vector3(0,.015,.42),.78,sparkle)
        halos.append(glow)
        jewels.append(core)
    var mesh:=MultiMesh.new()
    var mote:=QuadMesh.new()
    sparks.shader=Motes
    sparks.render_priority=3
    mote.material=sparks
    mesh.transform_format=MultiMesh.TRANSFORM_3D
    mesh.use_custom_data=true
    mesh.mesh=mote
    mesh.instance_count=680
    var rng:=RandomNumberGenerator.new()
    rng.seed=5172+number
    for i in mesh.instance_count:
        var q:=Vector3(rng.randf_range(-13.,13.),rng.randf_range(.15,4.45),rng.randf_range(-12.,10.))
        mesh.set_instance_transform(i,Transform3D(Basis.IDENTITY,q))
        mesh.set_instance_custom_data(i,Color(rng.randf(),rng.randf(),rng.randf(),rng.randf()))
    dust.layers=2
    dust.multimesh=mesh
    dust.extra_cull_margin=12.
    dust.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(dust)
    _plane(mist,deep,185.)
    _plane(haze,thin,49.)
    mist.position=Vector3(45.,[-2.25,-.29,-.98,-.38,-1.4,-.39][number-1],32.)
    air_alt=[.21,.19,.43,.18,.2,.26][number-1]

func _plane(piece: MeshInstance3D,mat: ShaderMaterial,size: float) -> void:
    mat.shader=Mist
    mat.render_priority=-30 if size>50. else -28
    var plane:=PlaneMesh.new()
    plane.size=Vector2.ONE*size
    piece.layers=2
    piece.mesh=plane
    piece.material_override=mat
    piece.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(piece)

func _glow(size: int) -> Texture2D:
    var img:=Image.create(size,size,false,Image.FORMAT_RGBA8)
    for x in size:
        for y in size:
            var distance: float=(Vector2(x+.5,y+.5)/float(size)-Vector2(.5,.5)).length()*2.
            var amount:=pow(maxf(0.,1.-distance),2.43)
            img.set_pixel(x,y,Color(1.,1.,1.,amount))
    return ImageTexture.create_from_image(img)

func _flare(at: Vector3,size: float,image: Texture2D) -> Sprite3D:
    var sprite:=Sprite3D.new()
    sprite.texture=image
    sprite.pixel_size=size/image.get_width()
    sprite.billboard=BaseMaterial3D.BILLBOARD_ENABLED
    sprite.position=at
    sprite.render_priority=1
    sprite.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    var material:=StandardMaterial3D.new()
    material.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
    material.blend_mode=BaseMaterial3D.BLEND_MODE_ADD
    material.albedo_texture=image
    material.vertex_color_use_as_albedo=true
    material.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
    material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
    material.disable_fog=true
    material.render_priority=2
    sprite.material_override=material
    add_child(sprite)
    return sprite

func _set_ambience(fx: String,night: bool,soul: bool) -> void:
    var code:=fx+str(night)+str(soul)
    if code==last:return
    last=code
    active=int({"毒":1,"火":2,"魂":3,"夜":4,"雨":5,"血":6,"晨":7}.get(fx,0))
    if soul: active=3
    if number==3 and active in [0,4]: active=1
    if number==6 and not soul and active==0:active=6
    light_tint=Color("ff9d39")
    if active==3:light_tint=Color("6fffd5")
    elif active==6:light_tint=Color("ff6238")
    elif active==1:light_tint=Color("a5ed85")
    var haze_color:=Color(["447583","50985d","b4744d","409e94","336177","698f99","8e3945","6d9298"][active])
    if not night: haze_color = Color("f4faf0")
    deep.set_shader_parameter("hue",haze_color)
    thin.set_shader_parameter("hue",haze_color)
    deep.set_shader_parameter("density",[.42,.11,.26,.08,.23,.36][number-1])
    thin.set_shader_parameter("density",[.045,.24,.14,.22,.12,.14,.16,.08][active])
    sparks.set_shader_parameter("mode",active)
    sparks.set_shader_parameter("glow",Color(["edd979","9df27f","ff9c2d","82ffe8","ffdf6d","a4cbda","ff5933","e5e19a"][active]))
    motes_count=[82,192,201,276,102,680,172,106][active]
    dust.multimesh.visible_instance_count=motes_count
    lens.set_shader_parameter("damp",active==5)
    lens.set_shader_parameter("night",night)
    lens.set_shader_parameter("red",active==6)
    lens.set_shader_parameter("spirit",soul)

func tick(p: Vector3,wide: bool,night: bool,t: float,fx: String,flash: float) -> void:
    var soul:=number==6 and p.z<17.
    _set_ambience(fx,night,soul)
    lens.set_shader_parameter("overview",wide)
    dust.visible=not wide
    haze.visible=not wide
    mist.visible=not wide
    if not wide:
        dust.position=p
        haze.position=p+Vector3.UP*air_alt
        lens.set_shader_parameter("bloom",sin(flash*PI/.64))
        sparks.set_shader_parameter("clock",t)
        thin.set_shader_parameter("clock",t)
        deep.set_shader_parameter("clock",t)
    for i in halos.size():
        var spot:=halos[i]
        var core:=jewels[i]
        var near:=p.distance_squared_to(spot.position)<620. and not wide
        if number==6 and (spot.position.z<17.)!=soul:near=false
        if number==5 and preload("res://world/grounds.gd").upstairs_light(p,spot.position):
            near=false
        spot.visible=near
        core.visible=near
        if not near:continue
        var flicker:=.78+.068*sin(t*6.41+1.1*i)+.033*sin(t*11.2+1.7*i)
        if not night and fx!="暮": flicker*=.39
        spot.modulate=Color(light_tint,flicker*.57)
        core.modulate=Color(light_tint.lightened(.39),flicker*.99)

extends Node3D

const Terrain = preload("res://world/terrain.gd")
var land: Terrain
var frames: Script
var eight_frames := false
var iso_frames := false
var cycle := 0.0
var hero: Node3D
var last_point := Vector3.ZERO
var party: Array[Node3D] = []
var extras: Array = []
var textures := {}
var cue := Label3D.new()
var pulse := 0.
var clock := 0.
var prev := -1
var shade: Texture2D
var stay := Vector3.ZERO
var ensemble: Array = []
var actor_wash := Color.WHITE
const ActorLight = preload("res://world/actor.gdshader")

class ActorSprite extends Sprite3D:
    var lighting := ShaderMaterial.new()
    var grade := Color.TRANSPARENT

    func pose(frame: Texture2D, wash: Color, veiled:=false) -> void:
        if texture!=frame:
            texture=frame
            lighting.set_shader_parameter("frame",frame)
        if grade!=wash:
            grade=wash
            lighting.set_shader_parameter("wash",wash)
        # Only an overlapping partner uses the transparent sprite pass.
        if veiled:
            material_override=null
            alpha_cut=SpriteBase3D.ALPHA_CUT_DISABLED
            modulate=Color(wash,.34)
        elif not material_override:
            material_override=lighting
            alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
            modulate=Color.WHITE

func build(surface: Terrain) -> void:
    land = surface
    if ResourceLoader.exists("res://art/actors.gd"):
        frames = load("res://art/actors.gd")
        eight_frames = frames.has_method("animate")
        iso_frames = frames.has_method("iso")
    var image := Image.create(48,48,false,Image.FORMAT_RGBA8)
    for x in 48:
        for y in 48:
            var d := (Vector2(x,y)-Vector2(23.5,23.5)).length()/24.
            image.set_pixel(x,y,Color(.025,.045,.055,(1.-smoothstep(.05,1.,d))*.78))
    shade = ImageTexture.create_from_image(image)
    hero = _make("三师弟")
    _populate()
    cue.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    cue.no_depth_test = true
    cue.render_priority = 9
    cue.font_size = 36
    cue.pixel_size = .022
    cue.outline_modulate = Color("231b23")
    cue.modulate = Color("ffe9a5")
    cue.outline_size = 11
    hero.add_child(cue)
    cue.hide()

func _make(who: String) -> Node3D:
    var node := Node3D.new()
    node.name = who
    node.set_meta("who",who)
    add_child(node)
    var feet := Sprite3D.new()
    feet.name = "Shade"
    feet.texture = shade
    feet.pixel_size = .025 if who=="三师弟" else .034
    feet.rotation_degrees.x = -90.
    feet.scale.y = .74
    feet.position.y = .055
    feet.render_priority = -5
    feet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    node.add_child(feet)
    var sprite := ActorSprite.new()
    sprite.name = "Actor"
    sprite.lighting.shader=ActorLight
    sprite.pose(_choose(who,Vector2.DOWN,false,false,0),actor_wash)
    sprite.pixel_size = (2.68 if iso_frames else 2.37)/float(sprite.texture.get_height())
    sprite.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
    sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    sprite.position.y = 1.19
    sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
    node.add_child(sprite)
    return node

func _choose(who: String,heading: Vector2,walking: bool,running: bool,column: int) -> Texture2D:
    if iso_frames: return frames.iso(who,heading.normalized(),walking,walking and running,column%8)
    return _image(who,_direction(heading),column,walking)

func _root_sprite(body: Sprite3D,screen_up: Vector3,levitate: float) -> void:
    # Move along the actual camera up vector rather than lifting the entire
    # billboard in world Y. Pixel (32,58) then really projects onto the feet.
    var pixels := 26.0 if iso_frames else 31.0
    body.position=screen_up*(body.pixel_size*pixels)+Vector3.UP*(.052+levitate)

func _image(who: String,face: int,step: int,walk: bool=false) -> Texture2D:
    if eight_frames: return frames.animate(who,face,walk,step%8)
    step = (step/2)%4 if walk else 0
    var key := who+str(face)+str(step)
    if textures.has(key): return textures[key]
    var texture: Texture2D
    if frames: texture = frames.frame(who,face,step)
    if not texture:
        var img := Image.create(24,36,false,Image.FORMAT_RGBA8)
        var ink := Color("161d23")
        var cloth := Color({"唐明伟":"873727","顾嘉诚":"2d73aa","谭祥贵":"966344","残魂":"58b682"}.get(who,"388979"))
        img.fill_rect(Rect2i(5,2,14,13),ink)
        img.fill_rect(Rect2i(9,0,6,3),ink)
        if face!=3: img.fill_rect(Rect2i(6,7,12,7),Color("e7af7b"))
        img.fill_rect(Rect2i(5,15,14,14),ink)
        img.fill_rect(Rect2i(6,15,12,13),cloth)
        img.fill_rect(Rect2i(5,21,14,2),Color("eeb351"))
        img.fill_rect(Rect2i(6,29,5,6-int(step==1)),ink)
        img.fill_rect(Rect2i(13,29,5,6-int(step==3)),ink)
        texture = ImageTexture.create_from_image(img)
    textures[key] = texture
    return texture

func teleport(p: Vector3) -> void:
    last_point = p
    hero.position = p

func perform(at: Vector3,cast: Array,symbol: String) -> void:
    if stay!=at or ensemble!=cast:
        for member in party:
            remove_child(member)
            member.queue_free()
        party.clear()
        ensemble = cast.duplicate()
        stay = at
        var chosen: Array[Vector3] = [at]
        for who in cast:
            if str(who) in ["三师弟","","我"]: continue
            var offset := _slot(at,chosen)
            if not offset.is_finite(): continue
            var person := _make(str(who))
            person.position = offset
            chosen.append(offset)
            party.append(person)
    cue.text = symbol
    pulse = 1.55 if not symbol.is_empty() else 0.
    cue.visible = pulse>0.

func _slot(origin: Vector3,occupied: Array[Vector3]) -> Vector3:
    # At the lower camera angle, the rear speaker and the hero can have
    # identical screen X. Prefer lateral places before a second rank.
    for sideways in [true,false]:
        var chosen:=_party_slot(origin,occupied,sideways)
        if chosen.is_finite(): return chosen
    return Vector3.INF

func _party_slot(origin: Vector3,occupied: Array[Vector3],sideways: bool) -> Vector3:
    for distance in [2.25,1.75,3.1,3.7,4.25]:
        for angle in [35.,145.,90.,0.,180.,315.,225.,270.,65.,115.]:
            var step := Vector2.RIGHT.rotated(deg_to_rad(-angle))*float(distance)
            var q := land.place(origin+Vector3(step.x,0,step.y))
            if not q.is_finite(): continue
            var ok := true
            for p in occupied:
                if sideways and absf(p.x-q.x)<1.37: ok=false
                if Vector2(p.x-q.x,(p.z-q.z)*.74).length()<1.47: ok = false
            if ok: return q
    return Vector3.INF

func _direction(v: Vector2) -> int:
    if absf(v.x)>absf(v.y): return 2 if v.x>0. else 1
    return 0 if v.y>=0. else 3

func tick(p: Vector3,dir: Vector2,moving: bool,meters: float,wide: bool,dt: float,running: bool,screen_up: Vector3) -> void:
    last_point = p
    clock += dt
    pulse = maxf(0.,pulse-dt)
    cue.visible = pulse>0. and not wide
    cue.position.y = 2.9+.29*absf(sin(minf(.44,1.55-pulse)*7.1))
    hero.position = p
    cycle = cycle+dt*(15. if running else 10.5) if moving else 0.
    var pose := int(cycle)%8 if moving else int(clock*4.)%8
    var heading := dir
    if not moving and not party.is_empty() and p.distance_to(stay)<2.8:
        var turn := party[0].position-p
        heading = Vector2(turn.x,turn.z)
    var main: ActorSprite = hero.get_node("Actor")
    main.pose(_choose("三师弟",heading,moving,running,pose),actor_wash)
    _root_sprite(main,screen_up,0.)
    _crowd_tick(p,wide,screen_up)
    for i in party.size():
        var member := party[i]
        var other: ActorSprite = member.get_node("Actor")
        var delta := p-member.position
        var who := str(member.get_meta("who"))
        var spirit := who=="残魂"
        _root_sprite(other,screen_up,.47+.19*sin(clock*2.5) if spirit else 0.)
        member.visible = not wide and delta.length()<21.
        var close := absf(delta.x)<.72 and absf(delta.z)<1.65 and delta.z<=0.
        other.pose(_choose(who,Vector2(delta.x,delta.z),false,false,int(clock*4.+i*2)%8),actor_wash,close)


# Ambient extras have no inventory or plot state. Named story roles are
# supplied by the active scene and never duplicated by this population pass.
func _populate() -> void:
    var cast_table := {
        1: [["记名吏","B",-1.97,-1.1],["候试生","B",-4.4,1.86],["考官","D",-1.54,1.17],["守卫","L",3.1,-.34],["驿卒","K",-2.1,-.14]],
        4: [["车夫","A",2.42,.07],["药行郎中","B",1.19,-2.76],["药行伙计","C",-1.75,.52],["伞摊货郎","D",-1.62,-.61],
            ["武堂弟子","G",2.58,.83],["武堂弟子","H",-4.37,-1.95],["武堂弟子","H",3.89,-2.04],
            ["教头","J",-3.7,-.23],["药贩","E",-2.16,.55],["船夫","L",-2.31,.05],["货郎","M",1.34,-2.54],["药贩","N",-1.8,.58]]
    }
    for entry in cast_table.get(land.number,[]):
        var who:=str(entry[0])
        var origin:=land.target(entry[1])
        var p:=land.place(origin+Vector3(entry[2],0.,entry[3]))
        if not p.is_finite():continue
        var other:=_make(who)
        other.position=p
        other.hide()
        extras.append([other,who,origin])

func _crowd_tick(p: Vector3,wide: bool,screen_up: Vector3) -> void:
    for entry in extras:
        var person: Node3D=entry[0]
        var who: String=entry[1]
        var at: Vector3=entry[2]
        var to_hero:=p-person.position
        var range_sq:=to_hero.length_squared()
        var in_way:=absf(to_hero.x)<.91 and absf(to_hero.z)<1.82
        var shown:=not wide and not in_way and range_sq<440.
        for member in party:
            var offset:=person.position-member.position
            if absf(offset.x)<1.13 and absf(offset.z)<1.87: shown=false
            if member.get_meta("who")==who and member.position.distance_to(person.position)<10.:shown=false
        person.visible=shown
        if not shown:continue
        var on_duty:=at-person.position
        var turn:=to_hero if range_sq<24. else on_duty
        var sprite: ActorSprite=person.get_node("Actor")
        _root_sprite(sprite,screen_up,0.)
        sprite.pose(_choose(who,Vector2(turn.x,turn.z),false,false,int(clock*4.7+at.z)%8),actor_wash)

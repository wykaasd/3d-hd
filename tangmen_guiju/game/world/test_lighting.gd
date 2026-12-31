extends SceneTree
## Run with a graphics driver. The checks use the real sprite and stage shaders.
const Field = preload("res://world/field.gd")
const Contacts = preload("res://world/contact.gd")
var field := Field.new()
var failures := 0
var checks := 0

func _initialize() -> void:
    call_deferred("_run")

func _check(ok: bool, why: String) -> void:
    checks+=1
    if not ok:
        failures+=1
        push_error(why)

func _contact_layers() -> void:
    var test:=Contacts.new()
    var above:=Vector3(8.,4.8,9.)
    test.stamp(above,Vector2(.13,.13),.88,.5)
    var pixel:=Vector2i((Vector2(above.x,above.z)+Contacts.ORIGIN)*Contacts.SCALE)
    var dark:=test.field.get_pixelv(pixel)
    var edge:=test.field.get_pixelv(pixel+Vector2i(5,0))
    _check(dark.b>.48 and dark.r==0. and dark.g==0.,"Cabinet contact leaked to a lower floor")
    _check(edge.b>0. and edge.b<dark.b and test.field.get_pixelv(pixel+Vector2i(15,0)).b==0.,"Contact falloff")
    test.stamp(above-Vector3.UP*2.4,Vector2(.18,.18),.67,.38)
    var overlap:=test.field.get_pixelv(pixel)
    _check(overlap.g>.35 and overlap.b==dark.b and overlap.r==0.,"Independent overlapping contacts")

func _sample(actor: Sprite3D) -> Color:
    for i in 4: await process_frame
    await RenderingServer.frame_post_draw
    var frame:=root.get_texture().get_image()
    var scale:=Vector2(frame.get_size())/root.get_visible_rect().size
    var cam:=field.stage.cam
    var texture:=actor.texture.get_image()
    var total:=Color(0.,0.,0.,0.)
    var samples:=0
    for y in range(5,56):
        for x in range(20,44):
            var pixel:=texture.get_pixel(x,y)
            if pixel.a<.9 or pixel.get_luminance()<.28: continue
            var pos:=actor.global_position+actor.pixel_size*(cam.global_basis.x*(x-31.5)+cam.global_basis.y*(31.5-y))
            total+=frame.get_pixelv(Vector2i(cam.unproject_position(pos)*scale))
            samples+=1
    _check(samples>100,"Empty actor probe")
    return total/float(maxi(1,samples))

func _shadow() -> void:
    field.enter_map(2,"O")
    var stage:=field.stage
    var look:=stage.look
    var field_map:Texture2D=look.buildings.base.get_shader_parameter("contacts")
    var mask:=field_map.get_image()
    _check(look.buildings.contacts.field==null,"Contact image kept on CPU")
    for x in [-1.03,1.03]:
        for z in [-1.03,1.03]:
            var xy:=Vector2i((Vector2(42.+x,39.+z)+Contacts.ORIGIN)*Contacts.SCALE)
            _check(mask.get_pixelv(xy).r>.48,"No shadow under drying rack leg")
    for prop in look.buildings.installed:
        var name:=String(prop.name).get_slice("_",2)
        if name not in ["StoneLamp","Garden","Cargo"]: continue
        var bounds:AABB=prop.global_transform*prop.get_aabb()
        var foot:=bounds.get_center()-look.position
        var xy:=Vector2i((Vector2(foot.x,foot.z)+Contacts.ORIGIN)*Contacts.SCALE)
        var level:=clampi(roundi(bounds.position.y/2.4),0,2)
        _check(mask.get_pixelv(xy)[level]>.37,"Missing floor contact for "+name)
    var actor:Sprite3D=stage.people.hero.get_node("Actor")
    # Eliminate ambient animation and unrelated occluders. The test occluder
    # cannot itself appear in the camera or darken a pixel except by shadow.
    look.air.hide()
    look.air.layer.hide()
    for lamp in look.lamps: lamp.hide()
    look.sun.shadow_caster_mask=8
    var screen:=MeshInstance3D.new()
    var mesh:=BoxMesh.new()
    mesh.size=Vector3(6.,.24,6.)
    screen.mesh=mesh
    screen.layers=8
    screen.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
    stage.add_child(screen)
    screen.position=actor.global_position+look.sun.global_basis.z*6.
    screen.hide()
    var bright:=await _sample(actor)
    screen.show()
    var shade:=await _sample(actor)
    var ratio:=shade.get_luminance()/maxf(.01,bright.get_luminance())
    print("ACTOR shadow_ratio=",snappedf(ratio,.001)," lit=",bright," shade=",shade)
    _check(bright.get_luminance()>.32 and ratio>.60 and ratio<.98,"Actor did not receive a legible directional shadow")
    # Move the actual controller through a dialogue overlap and back.
    field.set_stage("O",["顾嘉诚"],"夜","")
    var other:Node3D=stage.people.party[0]
    var partner:Sprite3D=other.get_node("Actor")
    var prior:=other.position
    other.position=field.point+Vector3.BACK*.4
    field.drive(Vector2.ZERO,.04,false)
    _check(not partner.material_override and partner.modulate.a<.5,"Overlapping partner should be transparent")
    other.position=prior
    field.drive(Vector2.ZERO,.04,false)
    _check(partner.material_override!=null and partner.modulate.a==1.,"Partner material not restored")
    _check(partner.material_override.get_shader_parameter("frame")==partner.texture,"Stale partner frame")
    _check(look.actor_wash.b>look.actor_wash.r,"Cold night did not reach actors")

func _read_floor(pos: Vector3) -> float:
    for i in 4: await process_frame
    await RenderingServer.frame_post_draw
    var frame:=root.get_texture().get_image()
    var scale:=Vector2(frame.get_size())/root.get_visible_rect().size
    var value:=0.
    for z in range(-4,5):
        for x in range(-4,5):
            var pt:=pos+Vector3(x,0.,z)*.045
            var pixel:=Vector2i(field.stage.cam.unproject_position(pt)*scale)
            value+=frame.get_pixelv(pixel).get_luminance()
    return value/81.

# Test a real lamp on the pharmacy floor. The occluder itself is invisible,
# and layer 8 is excluded from sunlight, so it can only affect local shadows.
func _lantern() -> void:
    field.enter_map(5,"F")
    field.set_stage("F",[],"夜","")
    var look:=field.stage.look
    look.air.hide()
    look.air.layer.hide()
    look.sun.shadow_caster_mask=1
    var source: OmniLight3D
    for lamp in look.lamps:
        if lamp.global_position.distance_to(field.point)<2. and lamp.visible:
            source=lamp
        else: lamp.hide()
    _check(source!=null,"No lamp near the sand room")
    if not source: return
    var target:=source.global_position+Vector3(1.36,field.point.y-source.position.y,.1)
    var wall:=MeshInstance3D.new()
    var box:=BoxMesh.new()
    box.size=Vector3(.08,1.12,1.2)
    wall.mesh=box
    wall.layers=8
    wall.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
    field.stage.add_child(wall)
    wall.position=source.global_position.lerp(target,.5)
    var original_mask:=source.shadow_caster_mask
    source.shadow_caster_mask|=8
    wall.hide()
    var open:=await _read_floor(target)
    wall.show()
    var blocked:=await _read_floor(target)
    source.shadow_caster_mask=original_mask
    wall.queue_free()
    print("LANTERN floor=",snappedf(open,.001)," blocked=",snappedf(blocked,.001))
    _check(open>.22 and blocked<open*.96,"Lamp leaked through a solid blocker")

func _room_test() -> void:
    # The upper and lower floor now share a physical stair. All their
    # geometry must still exist on both sides during a crossing.
    var sets:={}
    for node in field.stage.look.find_children("*","MeshInstance3D",true,false):
        var kind:=String(node.name).get_slice("_",0)
        if kind not in ["Terrain","Banks","Kit"]:continue
        var bounds:AABB=node.global_transform*node.get_aabb()
        var z:=bounds.get_center().z-field.offset().z
        sets[kind]=int(sets.get(kind,0)) | (2 if z<17. else 1)
        _check(node.is_visible_in_tree(),"Missing chamber geometry "+node.name)
    for kind in ["Terrain","Banks","Kit"]:
        _check(sets.get(kind,0)==3,"Incomplete room batches for "+kind)

func _lamp_check(n: int, at: String,fx: String) -> void:
    field.enter_map(n,at)
    field.set_stage(at,[],fx,"")
    var look:=field.stage.look
    var visible:=0
    var falloff:={}
    for light in look.lamps:
        if not light.visible: continue
        visible+=1
        falloff[snappedf(light.omni_attenuation,.01)]=true
        _check(light.shadow_enabled and light.shadow_caster_mask==1,"Missing interior shadow")
        _check(light.omni_shadow_mode==OmniLight3D.SHADOW_CUBE,"Compatibility requires cube shadows")
        if n==6: _check(light.global_position.distance_to(field.point)<=19.5,"Distant lamp did not fade")
    _check(visible>0 and falloff.size()>=mini(visible,2),"Interior light distribution")
    if n==6:
        _room_test()
        _check((look.actor_wash.r>look.actor_wash.b)==(at=="J"),"Chamber colour did not switch")
    field.overview(true)
    for light in look.lamps: _check(not light.visible,"Overview still draws a local light")
    if n==6: _room_test()

# Same walk in both directions, from the sunlit herb yard into the
# shaded ridge. A one-frame change to the river is visible from the bridge.
func _ridge_light() -> void:
    var tour:=preload("res://world/journey.gd").new()
    field.enter_map(2,"C")
    tour.bind(field)
    var stage:=field.stage
    var water:=stage.districts[1].river.surface
    var midway:=false
    for trip in [[3,"A"],[2,"C"]]:
        _check(tour.go(trip[0],trip[1]),"start ridge walk")
        for i in 160:
            var before:=stage.dusk
            tour.drive(Vector2.ZERO,1./30.,false)
            _check(absf(stage.dusk-before)<.08,"sudden exposure change")
            _check(is_equal_approx(water.get_shader_parameter("night"),stage.dusk),"water out of phase")
            if stage.dusk>.25 and stage.dusk<.75:midway=true
            if tour.leg.is_empty() and i>115:break
        _check(field.near(trip[1]) and field.map_number==trip[0],"ridge destination")
        _check(stage.dusk>.96 if trip[0]==3 else stage.dusk<.04,"exposure did not settle")
    _check(midway,"no intermediate exposure")

func _run() -> void:
    if DisplayServer.get_name()=="headless":
        quit(2)
        return
    _contact_layers()
    root.add_child(field)
    await _shadow()
    await _lantern()
    _lamp_check(5,"F","夜")
    _lamp_check(6,"J","血")
    _lamp_check(6,"N","魂")
    _ridge_light()
    print("LIGHTING checks=",checks," FAIL=",failures)
    field.free()
    await process_frame
    quit(1 if failures else 0)

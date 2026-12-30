extends SceneTree
const Field = preload("res://world/field.gd")
var fails:=0

func _initialize() -> void:
    call_deferred("_run")

func _run() -> void:
    var field:=Field.new()
    root.add_child(field)
    field.enter_map(1,"B")
    var person:=field.stage.people
    var library: Script=load("res://art/actors.gd")
    var camera:=field.stage.cam
    var hero: Sprite3D=person.hero.get_node("Actor")
    var direct:=library.has_method("iso")
    var seen_per_run: Array = [[],[],[]]
    var maximum:=0.
    var count:=0
    for motion in 3:
        for direction in 8:
            var heading:=Vector2.DOWN.rotated(-direction*PI/4.)
            person.cycle=0.
            for step in 8:
                var moving:=motion!=0
                var run:=motion==2
                person.cycle=step
                person.tick(field.point,heading,moving,0.,false,0.,run,camera.transform.basis.y)
                if direct:
                    var tex: Texture2D=library.iso("三师弟",heading,moving,run,step)
                    if tex!=hero.texture or hero.texture.get_size()!=Vector2(64,64):fails+=1
                if not seen_per_run[motion].has(hero.texture): seen_per_run[motion].append(hero.texture)
                var material:=hero.material_override as ShaderMaterial
                if not material or material.get_shader_parameter("frame")!=hero.texture: fails+=1
                var toes:=hero.global_position-camera.global_transform.basis.y*hero.pixel_size*(26. if direct else 31.)
                var error:=camera.unproject_position(toes).distance_to(camera.unproject_position(field.point+Vector3.UP*.052))
                maximum=maxf(maximum,error)
                count+=1
    if direct and (not person.iso_frames or seen_per_run[0].size()!=8 or seen_per_run[1].size()!=64 or seen_per_run[2].size()!=64): fails+=1
    if maximum>.12: fails+=1
    for heading in [Vector2i(1,1),Vector2i(-1,1),Vector2i(1,-1),Vector2i(-1,-1)]:
        field.restore_position([15,2.4,36])
        field.drive(Vector2(heading),.03,true)
        if field.facing.distance_to(Vector2(heading).normalized())>.001:fails+=1
    print("ISO=",person.iso_frames," CHECKED=",count," UNIQUE=",[seen_per_run[0].size(),seen_per_run[1].size(),seen_per_run[2].size()]," FOOT_ERROR_PX=",maximum," FAIL=",fails)
    field.enter_map(2,"A")
    field.set_stage("A",["谭祥贵","顾嘉诚","唐明伟"],"暮","")
    var members:=field.stage.people.party
    var xs: Array[float]=[field.point.x]
    if members.size()!=3: fails+=1
    for member in members:
        for x in xs:
            if absf(member.position.x-x)<1.37: fails+=1
        xs.append(member.position.x)
    print("VALLEY CAST ",xs," FAIL=",fails)
    field.free()
    await process_frame
    quit(1 if fails else 0)

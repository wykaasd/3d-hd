extends SceneTree
const Field = preload("res://world/field.gd")

func _initialize() -> void:
    call_deferred("_run")

func _run() -> void:
    var field := Field.new()
    root.add_child(field)
    var errors := 0
    var count := 0
    for n in range(1,7):
        field.enter_map(n,"A")
        var surface = field.terrain
        for source in surface.anchors:
            for target in surface.anchors:
                if source==target: continue
                field.restore_position([surface.target(source).x,surface.target(source).y,surface.target(source).z])
                field.set_stage(target,[],"","")
                field.goto_point(target)
                var frame := 0
                while not field.way.is_empty() and frame<500:
                    field.drive(Vector2.ZERO,.10,false)
                    frame+=1
                if not field.near(target) or not field.local_point().is_equal_approx(surface.target(target)):
                    if errors<20: print("FAIL ",n,source," → ",target," at ",field.point," frames ",frame)
                    errors+=1
                count+=1
        print("map ",n," cumulative paths ",count," errors ",errors)
    field.free()
    quit(1 if errors else 0)

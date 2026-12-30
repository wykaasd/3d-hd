extends RefCounted
## Static, soft contact fields built once when a map is assembled. RGB separates
## the three floor levels so furniture upstairs never shades the cellar.
const SCALE := 12.
const ORIGIN := Vector2(16.,16.)
var field := Image.create_empty(1536,1152,false,Image.FORMAT_RGB8)

func stamp(at: Vector3,extent: Vector2,reach:=.68,strength:=.42) -> void:
    var center := (Vector2(at.x,at.z)+ORIGIN)*SCALE
    var edge := extent*SCALE
    var radius := reach*SCALE
    var rect := Rect2i(Vector2i((center-edge).floor()),Vector2i((edge*2.).ceil())).grow(ceili(radius)+1)
    rect=rect.intersection(Rect2i(Vector2i.ZERO,field.get_size()))
    if not rect.has_area(): return
    var plane := clampi(roundi(at.y/2.4),0,2)
    for y in range(rect.position.y,rect.end.y):
        var dy:=maxf(absf(y+.5-center.y)-edge.y,0.)
        for x in range(rect.position.x,rect.end.x):
            var dx:=maxf(absf(x+.5-center.x)-edge.x,0.)
            var t:=1.-sqrt(dx*dx+dy*dy)/radius
            if t<=0.: continue
            var color:=field.get_pixel(x,y)
            color[plane]=maxf(color[plane],strength*t*t)
            field.set_pixel(x,y,color)

func prop(piece: MeshInstance3D,key: String) -> void:
    var bounds: AABB=piece.global_transform*piece.get_aabb()
    var foot:=bounds.get_center()
    foot.y=bounds.position.y
    var span:=Vector2(bounds.size.x,bounds.size.z)
    match key:
        "StoneLamp","Lamp","PalaceLamp1","StonePagoda","Incense1","Tablet","BucketL","ProcessionLamp1":
            stamp(foot,span*.255,.65,.59)
        "Cargo","Garden","Counter","RegisterFrame","StaffRack","Handcart","Stand0","Stand1","Stand2","Remedies","Wine","Teahouse","Steamer":
            stamp(foot,span*.39,.95,.47)
        "EastAxle","WestWindlass","EastTimeBell":
            stamp(foot,span*.37,1.18,.46)
        "Parapet","Wall":
            stamp(foot,span*.46,.57,.39)
        "Parasol","Banner","EastStandard","WestStandard","BannerMapleEast","BannerMapleWest","WestGate","Festival","Awning0","Awning2":
            _posts(piece,foot.y)
        "OldPine":
            stamp(piece.position,Vector2(.29,.29),.96,.32)

# Open arches and awnings have no floor slab. Collect the feet from the
# lowest 18 cm instead of baking a dark rectangle under the whole canopy.
func _posts(piece: MeshInstance3D,base_y: float) -> void:
    var roots:={}
    var model:=piece.global_transform
    for i in piece.mesh.get_surface_count():
        var points:PackedVector3Array=piece.mesh.surface_get_arrays(i)[Mesh.ARRAY_VERTEX]
        for v in points:
            var at:=model*v
            if at.y>base_y+.18: continue
            roots[Vector2i((Vector2(at.x,at.z)*4.).round())]=at
    for foot in roots.values(): stamp(foot,Vector2(.07,.07),.52,.42)

func solid(bounds: AABB,label: String) -> void:
    var extent:=Vector2(bounds.size.x,bounds.size.z)*.49
    var foot:=bounds.get_center()
    foot.y=bounds.position.y
    if "药斗柜" in label:
        # The apothecary cabinets extend all the way down into their supports.
        foot.y=bounds.end.y-1.67
    elif bounds.size.y<.21 or foot.y<-.35 or extent.x*extent.y>8.:
        return
    elif not ("柱" in label or "桩" in label or "箱" in label or "槽" in label or
            "凳脚" in label or "柜" in label or "架" in label or "瓮" in label or
            "炉" in label or "罐" in label or "碑" in label or "座" in label):
        return
    stamp(foot,extent,.85 if extent.length()>1. else .54,.46)

func upload(surface: ShaderMaterial) -> void:
    surface.set_shader_parameter("contacts",ImageTexture.create_from_image(field))
    field=null

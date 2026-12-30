extends Node3D

# Recompose the original modelling kit by named mesh. Its city transforms,
# collision and scripts are intentionally absent from the runtime scene.
const Terrain = preload("res://world/terrain.gd")
const Texels = preload("res://world/texel_layout.gd")
const Mineral = preload("res://world/mineral.gdshader")
const Relief = preload("res://world/surface.gdshader")
var coast: Texture2D
var contacts := preload("res://world/contact.gd").new()
var land: Terrain
var live: Array = []
var palette: Array[ShaderMaterial] = []
var base := ShaderMaterial.new()
var wood := ShaderMaterial.new()
var pine := ShaderMaterial.new()
var facade := ShaderMaterial.new()
var rustic := ShaderMaterial.new()
var soul := ShaderMaterial.new()
var installs := 0
var blockers := 0
var static_batches := 0
var installed: Array[MeshInstance3D] = []
var toggles: Array = []
var inscriptions: Array[Label3D] = []
var previous_plane := -1

class Batch:
    var points := PackedVector3Array()
    var normals := PackedVector3Array()
    var tint := PackedColorArray()
    var style := PackedVector2Array()
    var indices := PackedInt32Array()

    func accept(part: MeshInstance3D, pigment: Color, finish: float, top:float) -> void:
        var transform := part.global_transform
        var arrays := part.mesh.surface_get_arrays(0)
        var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
        var norms: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
        var seen := points.size()
        var tag := Vector2(finish,2. if String(part.name).begins_with("Treads_") else 1.)
        if finish == 14.: tag.y = top
        for i in vertices.size():
            points.append(transform*vertices[i])
            normals.append((transform.basis*norms[i]).normalized())
            tint.append(pigment)
            style.append(tag)
        if arrays[Mesh.ARRAY_INDEX] == null:
            for i in vertices.size(): indices.append(seen+i)
        else:
            for idx in arrays[Mesh.ARRAY_INDEX]: indices.append(seen+idx)

    func bake() -> ArrayMesh:
        var model := ArrayMesh.new()
        var arrays := []
        arrays.resize(Mesh.ARRAY_MAX)
        arrays[Mesh.ARRAY_VERTEX] = points
        arrays[Mesh.ARRAY_NORMAL] = normals
        arrays[Mesh.ARRAY_COLOR] = tint
        arrays[Mesh.ARRAY_TEX_UV] = style
        arrays[Mesh.ARRAY_TEX_UV2] = Texels.panel_edges(points,style)
        arrays[Mesh.ARRAY_INDEX] = indices
        model.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
        return model

func build(soil: Terrain,white: Node3D,world: Dictionary) -> void:
    land = soil
    base.shader = Relief
    base.set_shader_parameter("map_id",land.number)
    for skin in [wood,pine,soul,facade]: skin.shader = Mineral
    facade.set_shader_parameter("facade",true)
    rustic.shader=Mineral
    rustic.set_shader_parameter("weathered",true)
    pine.set_shader_parameter("pine",true)
    soul.set_shader_parameter("spectral",true)
    palette.assign([base,wood,pine,soul,rustic,facade])
    var chart := Texels.pigments(land.number)
    for skin in palette:
        skin.set_shader_parameter("pigments",chart)
        skin.set_shader_parameter("chamber",land.number==6)
    var plans: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://world/sets.json"))
    var plan: Dictionary = plans[str(land.number)]
    var archive := "res://world/kit/valley.glb"
    var imported := ResourceLoader.exists(archive)
    var ignore := {}
    if imported:
        for i in plan.hide: ignore[int(i)] = true
        _install(archive,plan.parts)
    _terrain(white,world,ignore,imported)
    _shadow_map()

func _install(archive: String,parts: Array) -> void:
    var library: Node3D = load(archive).instantiate()
    var meshes := {}
    for child in library.find_children("*","MeshInstance3D",true,false):
        meshes[String(child.name)] = child.mesh
    library.free()
    for row in parts:
        var key: String = row[0]
        if not meshes.has(key):
            push_error("Missing modelling kit mesh %s"%key)
            continue
        var piece := MeshInstance3D.new()
        piece.name = "Kit_%03d_%s"%[installs,key]
        piece.set_meta("use",row[6])
        piece.mesh = meshes[key]
        # A lamp must not eclipse its own source. It still casts a sun shadow.
        if key in ["PalaceLamp1","Lamp","StoneLamp"]: piece.layers=4
        piece.material_override = pine if key=="OldPine" else (soul if row[7]=="float" else wood)
        if key in ["North","West","East","ForgeNorth","ForgeWest","SilkNorth","FeastNorth"]:
            piece.material_override=facade
        if land.number<=2 and key in ["MaplePavilion","EastRotor","EastAxle","WestWindlass","Lamp","StoneLamp","Tablet"]:
            piece.material_override=rustic
        var b := piece.mesh.get_aabb()
        var foot := Vector3(b.get_center().x,b.position.y,b.get_center().z)
        match str(row[8]):
            "stem","local","pivot": foot=Vector3.ZERO
        var size := Vector3(row[4][0],row[4][1],row[4][2])
        var rotation_y := deg_to_rad(float(row[5]))
        var matrix := Basis(Vector3.UP,rotation_y)*Basis.from_scale(size)
        var at := Vector3(row[1],row[3],row[2])
        at.y += land.rise(at.x,at.z)
        # Keep the floating gate's inscription clear of the twin soul fires
        # even at the bottom of its bobbing motion.
        if key=="MountainGate" and row[7]=="float": at.y += 1.14
        piece.transform = Transform3D(matrix,at-matrix*foot)
        add_child(piece)
        installed.append(piece)
        if row[7]=="": contacts.prop(piece,key)
        _inscription(piece,key,str(row[6]))
        if land.number==6: toggles.append([piece,at.z<17.])
        if row[7]!="": live.append([piece,row[7],piece.transform])
        installs+=1

# Keep each room in separate batches. A sloping rock at the threshold
# belongs to its footing even if its crown projects over the gap.
func batch_key(p: Vector3,metres: float) -> Vector2i:
    var origin:=17. if land.number==6 else 0.
    return Vector2i(floori(p.x/metres),floori((p.z-origin)/metres))

func _terrain(white: Node3D,data: Dictionary,skip: Dictionary,imported: bool) -> void:
    var stream:=preload("res://world/grounds.gd").STREAM
    var buckets := {}
    for piece in white.find_children("*","MeshInstance3D",true,false):
        var part: MeshInstance3D = piece
        var tag := String(piece.name).get_slice("_",0)
        var idx := int(String(piece.name).get_slice("_",1))
        var floor_piece := tag=="Floor" or tag=="Treads"
        if tag in ["Post","Light"]:
            if imported: piece.visible = false
            continue
        if not floor_piece and skip.has(idx):
            part.visible = false
            continue
        var spec: Dictionary = data.floors[idx] if floor_piece else data.solids[idx]
        if not floor_piece and land.number==6 and spec.get("name","")=="岩褶":
            # Outcrop.vault uses this same collision outline for its footing.
            part.visible=false
            continue
        if not floor_piece and preload("res://world/grounds.gd").retired(land.number,idx,spec):
            part.visible=false
            continue
        if not floor_piece and tag != "Water":
            part.position.y += land.rise((spec.x+spec.X)*.5,(spec.z+spec.Z)*.5)
            if land.number==6 and spec.get("name","") in ["落下的闸扇","闸骨"]:
                # 闸扇已落入门槽，留下高于可跨步幅的门槛与铜钉。
                part.position.y-=1.48
        if land.number==2 and tag=="Floor" and spec.x>=stream.x and spec.z>=stream.z and spec.X<=stream.X and spec.Z<=stream.Z:
            part.visible=false # The eastern lip of the court now ends at the stream.
            continue
        var pigment := Color(str(spec.get("tint","897969")))
        if tag=="Water":
            # Water is now a continuous plane, including beyond the old GLB shoreline.
            part.visible = false
            continue
        var finish := _finish(tag,spec,pigment,idx)
        if tag=="Treads": pigment=pigment.lightened(.12)
        if floor_piece and finish==0. and pigment.r>.73:
            pigment=pigment.lerp(Color("798880") if land.number!=4 else Color("9c9282"),.45)
        if floor_piece and finish==1. and pigment.b>.56:
            pigment=pigment.lerp(Color("925d40"),.63)
        # The old blockout marked whole action cells in primary colours. Keep
        # their contrasting inlay and a faint stain on the continuous floor.
        if land.number==5 and floor_piece and "阁板" in spec.get("name","") and spec.get("tint","")!="304450":
            pigment=pigment.lerp(Color("c7976c"),.68)
        if land.number>=5 and floor_piece: pigment=pigment.darkened(.13)
        var bounds: AABB = part.global_transform*part.get_aabb()
        if not floor_piece: contacts.solid(bounds,str(spec.get("name","")))
        var location := bounds.get_center()
        var key := batch_key(location,13.)
        if not buckets.has(key): buckets[key]=Batch.new()
        buckets[key].accept(part,pigment,finish,bounds.end.y)
        part.visible=false
    for cell in buckets:
        var mesh := MeshInstance3D.new()
        mesh.name = "Terrain_%d_%d"%[cell.x,cell.y]
        mesh.mesh = buckets[cell].bake()
        mesh.material_override = base
        add_child(mesh)
        if land.number==6: toggles.append([mesh,cell.y<0])
    static_batches = buckets.size()

func _finish(tag: String,spec: Dictionary,c: Color,idx: int) -> float:
    var label := str(spec.get("name",""))
    if tag=="Floor":
        if land.number==1 and label in ["青石山道","旧辙回坡","南脊短径","退场石台","百机坪","退场道阶口"]: return 14.
        if land.number==2 and spec.type=="land": return 14.
        if spec.type in ["deck","bridge","stairs"]:
            if "踏板" in label: return 3.
            return 1.
        if land.number==2 and c.g>c.r and c.g>c.b+.055: return 2.
        if land.number==3 and "渗药" in label: return 2.
        if land.number==4 and ("L1" in label or "L3" in label): return 1.
        if land.number==5 and ("阁板" in label or "门厅" in label): return 1.
        if land.number==6 and c.r>c.g*1.82: return 8.
        return 0.
    if tag=="Treads": return 1.
    if "叶" in label or "竹" in label or "苗" in label: return 7.
    if "魂火" in label or "荧纹" in label or "朱书" in label or "量骨纹" in label or "炉芯" in label or "目珠" in label: return 8.
    if "铜" in label or "金" in label or "钉" in label or "铁" in label: return 6.
    if "岩" in label or "坡" in label or "岭" in label or "溪" in label or (land.number==3 and idx in range(272,280)): return 4.
    if c.r>c.b*1.22 or "柜" in label or "案" in label: return 5.
    return 9.

# Four samples per metre. R controls shoreline foam and B controls path wear.
# The separate, finer contact field is populated by the assembled props.
func _shadow_map() -> void:
    var mask := Image.create_empty(512,384,false,Image.FORMAT_RGB8)
    mask.fill(Color.BLACK)
    for r in range(5,-1,-1):
        for pos in land.positions.values():
            var corner := Vector2i(roundi(pos.x*4.)+58,roundi(pos.z*4.)+58)
            mask.fill_rect(Rect2i(corner,Vector2i(12,12)).grow(r),Color(1.-r*.17,0.,0.))
    for part in installed:
        var bounds: AABB = part.global_transform * part.mesh.get_aabb()
        var middle := bounds.get_center()
        var extent := Vector2(bounds.size.x,bounds.size.z)*.33
        if part.material_override==pine:
            middle = part.position
            extent = Vector2.ONE*.52
        if bounds.size.y<.16 or part.name.ends_with('_Barge'): continue
        var top_left := (Vector2(middle.x,middle.z)+Vector2(16.,16.)-extent)*4.
        var rect := Rect2i(Vector2i(top_left),Vector2i((extent*8.).ceil())).grow(4)
        mask.fill_rect(rect,Color.RED)
    if land.number <= 2: _wear_paths(mask)
    coast = ImageTexture.create_from_image(mask)
    base.set_shader_parameter("coast",coast)

# Foot traffic shares the same graph as the route guide. Stamp each unique
# segment once and keep the strongest wear where two paths meet.
func _wear_paths(mask: Image) -> void:
    var seen := {}
    for id in land.anchors.values():
        var path := land.graph.get_id_path(land.anchors.A,id)
        for i in range(1,path.size()):
            var key := Vector2i(mini(path[i-1],path[i]),maxi(path[i-1],path[i]))
            if seen.has(key): continue
            seen[key] = true
            var from: Vector3 = land.positions[key.x]
            var to: Vector3 = land.positions[key.y]
            var a := Vector2(from.x+16.,from.z+16.)*4.
            var b := Vector2(to.x+16.,to.z+16.)*4.
            var area := Rect2i(Vector2i(a.min(b)),Vector2i((a-b).abs())+Vector2i.ONE).grow(8)
            area = area.intersection(Rect2i(Vector2i.ZERO,mask.get_size()))
            for y in range(area.position.y,area.end.y):
                for x in range(area.position.x,area.end.x):
                    var p := Vector2(x+.5,y+.5)
                    var closest := Geometry2D.get_closest_point_to_segment(p,a,b)
                    var weight := 1.-smoothstep(1.8,8.,p.distance_to(closest))
                    if weight <= 0.: continue
                    var ink := mask.get_pixel(x,y)
                    ink.b = maxf(ink.b,weight)
                    mask.set_pixel(x,y,ink)

# Story actors keep fixed world positions until the next stage change.
# Set these once when the cast changes instead of uploading on every tick.
func cast_positions(party: Array[Node3D]) -> void:
    var cast_spots := PackedVector4Array()
    for member in party:
        var p := member.global_position
        var lift := .48 if member.get_meta("who","")=="残魂" else 0.
        cast_spots.append(Vector4(p.x,p.y,p.z,lift))
        if cast_spots.size()==3: break
    var speakers := cast_spots.size()
    cast_spots.resize(3)
    for mat in palette:
        mat.set_shader_parameter("speaker_count",speakers)
        mat.set_shader_parameter("speakers",cast_spots)

func tick(p: Vector3,wide: bool,night: bool,wet: bool,t: float) -> void:
    for mat in palette:
        mat.set_shader_parameter("hero_at",p)
        mat.set_shader_parameter("atlas",wide)
        if land.number==5: mat.set_shader_parameter("cellar",p.y<1.18)
        mat.set_shader_parameter("dark",night)
        mat.set_shader_parameter("rain",1. if wet else 0.)
    var plane:=2 if wide else (1 if p.z<17. else 0)
    if land.number==6 and previous_plane!=plane:
        for toggle in toggles: toggle[0].visible = wide or toggle[1]==(plane==1)
        previous_plane=plane
    for sign_tag in inscriptions:
        sign_tag.visible = not wide and (sign_tag.global_position.z<=p.z+1. and sign_tag.global_position.distance_to(p)<24.)
    for anim in live:
        var piece: MeshInstance3D=anim[0]
        var xf: Transform3D = anim[2]
        match str(anim[1]):
            "wheel": xf.basis = Basis(Vector3.BACK,t*.35)*xf.basis
            "boat":
                xf.origin.y+=sin(t*1.32+xf.origin.x)*.076
                xf.basis=Basis(Vector3.RIGHT,sin(t*1.24+xf.origin.x)*.021)*xf.basis
            "float": xf.origin.y+=sin(1.57*t+xf.origin.z)*.21
        piece.transform=xf


func _inscription(part: MeshInstance3D,key: String,description: String) -> void:
    var places := {
        "MountainGate": ["唐  门" if "正门" in description or "山门" in description else ("百 机 坪" if land.number==1 else "归  途"),Vector3(0,4.36,2.21),.014],
        "WestForge": ["百 毒 窑",Vector3(0,4.10,3.20),.0105],
        "RegisterBoard": ["应 试 簿",Vector3(0,.321,.20),.0038],
        "AncestralHall": ["武  堂",Vector3(0,3.67,2.19),.0112],
    }
    if not places.has(key): return
    var choice: Array=places[key]
    var tag:=Label3D.new()
    tag.text=choice[0]
    tag.position=choice[1]
    tag.font_size=58
    tag.pixel_size=choice[2]
    tag.outline_size=3
    tag.outline_modulate=Color("45241b")
    tag.modulate=Color("ffd684")
    tag.shaded=false
    tag.render_priority=2
    part.add_child(tag)
    inscriptions.append(tag)

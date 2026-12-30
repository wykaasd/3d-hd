extends SceneTree
## godot --headless --path . --script res://world/texel_audit.gd
## Without --headless also read back a one-metre test chart from the GPU.
const Stage = preload("res://world/stage.gd")
const Terrain = preload("res://world/terrain.gd")
const Grid = preload("res://world/texels.gdshaderinc")
const TARGET := 24.
const TOLERANCE := .10

# In this kit the procedural surface shaders use UV.x as a finish index,
# and the GLB meshes have only vertex colours. Do not interpret these as
# diffuse UVs. Check their actual coordinate source and metric transform.
enum { IMAGE, CARD, OBJECT, PLANE, WORLD }
const PROJECTIONS := {
    "surface": [WORLD, "world_pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;", "texel_point(world_pos);"],
    "mineral": [OBJECT, "local_m=VERTEX*scale_m;", "texel_point(local_m);"],
    "foliage": [CARD, "texel_uv(UV*card_size_m);"],
    "water": [PLANE, "xz=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;", "texel_uv(xz);"],
    "basin": [PLANE, "pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;", "texel_uv(pos);"],
    "peaks": [WORLD, "world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;", "texel_point(world);"],
    "cascade": [WORLD, "resting=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;", "texel_flow(resting,UV);"],
    "cascade_stone": [WORLD, "spot=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;", "texel_point(spot);", "texel_flow(spot,UV);"],
    "cascade_spray": [WORLD, "world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;", "texel_flow(world,UV);"]
}
var ppu := 0.
var failed := 0
var counts := {}
var shaders := {}
var density_range := Vector2(INF,0.)
var triangles := 0

func _initialize() -> void:
    call_deferred("_run")

func check(ok: bool,why: String) -> void:
    if ok: return
    if failed<16: printerr("TEXEL: ",why)
    failed+=1

func _measure(label: String,density: float) -> void:
    check(is_finite(density) and absf(density/TARGET-1.)<=TOLERANCE,"%s %.2f px/m"%[label,density])
    density_range.x=minf(density_range.x,density)
    density_range.y=maxf(density_range.y,density)

func _run() -> void:
    var setting: Dictionary=ProjectSettings.get_setting("shader_globals/TEXEL_PER_M",{})
    ppu=float(setting.get("value",0.))
    check(setting.get("type")=="float" and ppu==TARGET,"TEXEL_PER_M must be 24")
    check("global uniform float TEXEL_PER_M" in Grid.code and "floor(metres*TEXEL_PER_M)" in Grid.code,"grid include disconnected")
    _fixtures()
    if DisplayServer.get_name()!="headless": await _chart()
    var spec: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://world/index.json"))
    for number in range(1,7):
        # Field suppresses the renderer on a headless host. Build the same
        # complete stage here so CI still visits the kit and every leaf card.
        var folder:="res://world/maps/%02d/"%number
        var data: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(folder+"walk-data.json"))
        var terrain:=Terrain.new()
        terrain.build(number,spec.maps[number-1],data)
        var stage:=Stage.new()
        root.add_child(stage)
        stage.setup(terrain,folder,data)
        var seen:=0
        for obj: MeshInstance3D in stage.find_children("*","MeshInstance3D",true,false):
            # The source geometries are hidden after they are batched. All
            # their live replacements below are audited, including both planes.
            if stage.geometry.is_ancestor_of(obj) and not obj.visible: continue
            if not obj.mesh: continue
            for i in obj.mesh.get_surface_count():
                _surface(obj, obj.mesh,i,obj.get_active_material(i))
            seen+=1
        for group: MultiMeshInstance3D in stage.find_children("*","MultiMeshInstance3D",true,false):
            var mesh:=group.multimesh.mesh
            for i in mesh.get_surface_count():
                var mat:=group.material_override if group.material_override else mesh.surface_get_material(i)
                _surface(group,mesh,i,mat)
        for actor: Sprite3D in stage.find_children("Actor","Sprite3D",true,false):
            check(actor.texture_filter==BaseMaterial3D.TEXTURE_FILTER_NEAREST,"actor filtering")
            var mat:=actor.material_override as ShaderMaterial
            check(mat and "filter_nearest" in mat.shader.code and mat.get_shader_parameter("frame")==actor.texture,"lighting frame/filter")
            _measure("Actor",1./(actor.pixel_size*sqrt(actor.global_basis.x.length()*actor.global_basis.y.length())))
            counts.actor=counts.get("actor",0)+1
        check(seen>0 and stage.look.buildings.installs>0,"empty map "+str(number))
        print("TEXEL map ",number," meshes ",seen," errors ",failed)
        stage.free()
    for key in PROJECTIONS:
        check(counts.get(key,0)>0,"unexercised "+key)
    check(counts.get("actor",0)>=6,"actors missing")
    print("TEXEL ",counts," triangles=",triangles," range=",density_range," px/m FAIL=",failed)
    quit(1 if failed else 0)

func _surface(node: GeometryInstance3D,mesh: Mesh,index: int,mat: Material) -> void:
    var label:=str(node.name)+"/"+str(index)
    var pixels:=Vector2.ONE
    var mode:=IMAGE
    var key:="image"
    if mat is BaseMaterial3D:
        var tex:Texture2D=mat.albedo_texture
        if not tex:
            # Secondary-layer guide rings and breadcrumbs have a flat color.
            check(node.layers==2 and mat.shading_mode==BaseMaterial3D.SHADING_MODE_UNSHADED,label+" flat world material")
            return
        pixels=tex.get_size()*Vector2(mat.uv1_scale.x,mat.uv1_scale.y)
        check(mat.texture_filter==BaseMaterial3D.TEXTURE_FILTER_NEAREST,label+" smooth sampling")
    elif mat is ShaderMaterial and mat.shader:
        key=mat.shader.resource_path.get_file().get_basename()
        if key in ["lens","haze","motes"]: return # Screen effects, no world albedo.
        if not PROJECTIONS.has(key):
            check(false,label+" unknown shader "+key)
            return
        var contract:Array=PROJECTIONS[key]
        mode=contract[0]
        if not shaders.has(key):
            var code:String=mat.shader.code.replace(" ","").replace("\n","")
            check("res://world/texels.gdshaderinc" in code and "filter_linear" not in code,key+" grid/filter")
            for i in range(1,contract.size()):
                check(contract[i] in code,key+" missing "+contract[i])
            if mode in [OBJECT,CARD]:
                var axes:=PackedStringArray()
                for axis in (3 if mode==OBJECT else 2):
                    axes.append("length(MODEL_MATRIX[%d].xyz)"%axis)
                var size:="scale_m=vec3" if mode==OBJECT else "card_size_m=vec2"
                check(size+"("+",".join(axes)+");" in code,key+" inaccurate model scale")
            shaders[key]=true
        if key in ["mineral","foliage","surface"]:
            var chart:=mat.get_shader_parameter("pigments") as Texture2D
            check(chart!=null and chart.get_size()==Vector2(7.,4.),label+" missing colour ramps")
    else:
        check(false,label+" missing material")
        return
    var arrays:=mesh.surface_get_arrays(index)
    var group:=node as MultiMeshInstance3D
    var total:=group.multimesh.instance_count if group else 1
    counts[key]=counts.get(key,0)+total
    for j in total:
        var basis:=node.global_basis
        if group: basis=basis*group.multimesh.get_instance_transform(j).basis
        _measure(label,_density(arrays,basis,mode,pixels))

# Both areas omit the common factor 1/2. For colour textures the metric
# is sqrt(Σ Auv * width * height / Σ Aworld). Cards use their measured
# basis sizes. A metric 3-D texture uses all three axes of the sampling
# lattice, so a tilted stone's UV area is the cross product in grid space.
func _density(arrays: Array,basis: Basis,mode: int,pixels: Vector2) -> float:
    var points: PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
    var indices: PackedInt32Array=arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX]!=null else PackedInt32Array()
    var uv: PackedVector2Array=arrays[Mesh.ARRAY_TEX_UV] if arrays[Mesh.ARRAY_TEX_UV]!=null else PackedVector2Array()
    var scale_m:=Vector3(basis.x.length(),basis.y.length(),basis.z.length())
    if mode==CARD: pixels=Vector2(scale_m.x,scale_m.y)*ppu
    if mode in [CARD,IMAGE] and uv.size()!=points.size(): return 0.
    var area:=0.
    var painted:=0.
    var indexed:=not indices.is_empty()
    var size:=indices.size() if indexed else points.size()
    if size%3!=0: return 0.
    for i in range(0,size,3):
        var a:=indices[i] if indexed else i
        var b:=indices[i+1] if indexed else i+1
        var c:=indices[i+2] if indexed else i+2
        var u:=points[b]-points[a]
        var v:=points[c]-points[a]
        var cross:=(basis*u).cross(basis*v)
        var space:=cross.length()
        if space<1.e-10: continue
        area+=space
        match mode:
            IMAGE,CARD:
                painted+=absf((uv[b]-uv[a]).cross(uv[c]-uv[a])*pixels.x*pixels.y)
            OBJECT:
                painted+=(u*scale_m).cross(v*scale_m).length()*ppu*ppu
            PLANE:
                painted+=absf(cross.y)*ppu*ppu
            WORLD:
                painted+=space*ppu*ppu
        triangles+=1
    return sqrt(painted/area) if area>0. else 0.

func _fixtures() -> void:
    # Force the negative case through a real UV mesh. Doubling its width
    # must fail the ten-percent limit, whereas a metric card still passes.
    var quad:=QuadMesh.new()
    var data:=quad.surface_get_arrays(0)
    var wide:=Basis.from_scale(Vector3(2.,1.,1.))
    check(is_equal_approx(_density(data,Basis.IDENTITY,IMAGE,Vector2(24,24)),24.),"UV calibration")
    check(_density(data,wide,IMAGE,Vector2(24,24))<TARGET*(1.-TOLERANCE),"stretched UV not detected")
    check(is_equal_approx(_density(data,wide,CARD,Vector2.ZERO),TARGET),"scaled foliage")
    var skew:=Basis(Vector3.RIGHT,Vector3(2.,1.,0.),Vector3.BACK)
    check(_density(data,skew,OBJECT,Vector2.ZERO)>TARGET*(1.+TOLERANCE),"sheared object not detected")
    check(is_zero_approx(_density(data,Basis.IDENTITY,PLANE,Vector2.ZERO)),"vertical water plane")
    # Both imported boxes and Patch panels must have a bright top rim
    # without a false joint down the diagonal between their triangles.
    var a:=Vector3.ZERO
    var b:=Vector3.RIGHT*2.
    var c:=b+Vector3.UP
    var d:=Vector3.UP
    var style:=PackedVector2Array()
    style.resize(6)
    style.fill(Vector2(4.,0.))
    for corners in [[a,b,c,a,c,d],[a,c,b,a,d,c]]:
        var edges:=preload("res://world/texel_layout.gd").panel_edges(PackedVector3Array(corners),style)
        for i in corners.size():
            var point:Vector3=corners[i]
            check(edges[i]==Vector2(point.x-1.,point.y-.5),"incorrect panel trim")
    triangles=0

func _chart() -> void:
    var vp:=SubViewport.new()
    vp.size=Vector2i(240,240)
    vp.disable_3d=true
    vp.render_target_update_mode=SubViewport.UPDATE_ALWAYS
    root.add_child(vp)
    var shader:=Shader.new()
    shader.code="""shader_type canvas_item;
#include "res://world/texels.gdshaderinc"
void fragment(){
    vec2 uv=texel_uv(UV);
    vec3 p=texel_point(vec3(UV,0.));
    COLOR=vec4(mod(floor(uv.x*TEXEL_PER_M),2.),mod(floor(p.y*TEXEL_PER_M),2.),0.,1.);
}"""
    var mat:=ShaderMaterial.new()
    mat.shader=shader
    var chart:=ColorRect.new()
    chart.material=mat
    chart.size=vp.size
    vp.add_child(chart)
    await process_frame
    await RenderingServer.frame_post_draw
    var img:=vp.get_texture().get_image()
    var bands:=Vector2i.ONE
    for i in range(1,240):
        bands.x+=int(absf(img.get_pixel(i,5).r-img.get_pixel(i-1,5).r)>.5)
        bands.y+=int(absf(img.get_pixel(5,i).g-img.get_pixel(5,i-1).g)>.5)
    check(bands==Vector2i(24,24),"GPU calibration "+str(bands))
    print("TEXEL GPU cells/metre ",bands)
    vp.free()

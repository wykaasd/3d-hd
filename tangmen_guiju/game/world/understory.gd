extends Node3D

# Cosmetic scenery is baked from the same cells as the walkway. Shoreline
# walls stop below its lip and never add a new navigable surface.
const Terrain = preload("res://world/terrain.gd")
const Architecture = preload("res://world/architecture.gd")
const Outcrop = preload("res://world/outcrop.gd")
var land: Terrain
var rng := RandomNumberGenerator.new()
var buildings: Architecture
var floor_y := -2.
var buckets := {}
var lantern_lights: Array[Vector3] = []
var ground_mesh: MeshInstance3D
const Contact = preload("res://world/contact.gd")
var contacts: Contact

class Patch:
    var vertices := PackedVector3Array()
    var normals := PackedVector3Array()
    var colors := PackedColorArray()
    var uv := PackedVector2Array()
    # Encode facade height on wood and lime only, across all the small panels.
    var wall_origin := INF

    func triangle(a: Vector3,b: Vector3,c: Vector3,tint: Color,style: int,up: Vector3=Vector3.ZERO) -> void:
        var face := (c-a).cross(b-a).normalized() if up==Vector3.ZERO else up
        if face.y<-.001: face=-face
        for q in [a,b,c]:
            vertices.append(q)
            normals.append(face)
            colors.append(tint)
            var height: float=wall_origin-q.y-1. if is_finite(wall_origin) and style in [5,13] else 0.
            uv.append(Vector2(style,height))

    func panel(a: Vector3,b: Vector3,c: Vector3,d: Vector3,tint: Color,style: int,normal: Vector3=Vector3.ZERO) -> void:
        triangle(a,b,c,tint,style,normal)
        triangle(a,c,d,tint,style,normal)

    func beam(p: Vector3,span: Vector3,tint: Color,style:=5) -> void:
        var x := Vector3.RIGHT*span.x*.5
        var y := Vector3.UP*span.y*.5
        var z := Vector3.BACK*span.z*.5
        for d in [-1.,1.]:
            var v: Vector3 = p+y*d
            panel(v-x-z,v+x-z,v+x+z,v-x+z,tint,style,Vector3.UP*d)
            v = p+x*d
            panel(v-y-z,v+y-z,v+y+z,v-y+z,tint,style,Vector3.RIGHT*d)
            v = p+z*d
            panel(v-y-x,v+y-x,v+y+x,v-y+x,tint,style,Vector3.BACK*d)

    func mesh() -> ArrayMesh:
        var structure := ArrayMesh.new()
        var arrays := []
        arrays.resize(Mesh.ARRAY_MAX)
        arrays[Mesh.ARRAY_VERTEX] = vertices
        arrays[Mesh.ARRAY_NORMAL] = normals
        arrays[Mesh.ARRAY_COLOR] = colors
        arrays[Mesh.ARRAY_TEX_UV] = uv
        arrays[Mesh.ARRAY_TEX_UV2] = preload("res://world/texel_layout.gd").panel_edges(vertices, uv)
        structure.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
        return structure

func _patch(p: Vector3) -> Patch:
    var key := buildings.batch_key(p,14.)
    if not buckets.has(key): buckets[key]=Patch.new()
    return buckets[key]

func build(architecture: Architecture,data: Dictionary) -> void:
    buildings=architecture
    land=buildings.land
    contacts=buildings.contacts
    rng.seed = 7111+land.number*431
    floor_y = [-4.18,-.55,-1.52,-.61,-2.4,-1.16][land.number-1]
    if land.number==2:
        ground_mesh=MeshInstance3D.new()
        var plane:=PlaneMesh.new()
        plane.size=Vector2(890.,735.)
        ground_mesh.mesh=plane
        ground_mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        add_child(ground_mesh)
    var stairs: Dictionary = {}
    for edge in land.info.stairs:
        var a := land.cell_id(edge[0])
        var b := land.cell_id(edge[1])
        var delta: Vector3 = land.positions[b]-land.positions[a]
        var dir := Vector2i(int(signf(delta.x)),int(signf(delta.z)))
        stairs[Vector3i(a,dir.x,dir.y)]=true
        stairs[Vector3i(b,-dir.x,-dir.y)]=true
    for key in land.positions:
        var at: Vector3=land.positions[key]
        for edge in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
            var alt: int=key+edge.x+edge.y*32
            if land.positions.has(alt): continue
            if stairs.has(Vector3i(key,edge.x,edge.y)):continue
            var outward := Vector3(edge.x,0,edge.y)
            _rim(at,outward)
        if land.number<=3 and rng.randf()<.22:
            var q:=at+Vector3(.93*rng.randf_range(.83,1.34),.055,.93*rng.randf_range(.73,1.25))
            _tufts(q,rng.randf_range(.15,.37),4)
    for i in data.solids.size():
        var row:Dictionary=data.solids[i]
        if preload("res://world/grounds.gd").retired(land.number,i,row):continue
        if land.number==6 and row.get("name","")=="岩褶": Outcrop.vault(self,row)
        if land.number<=4 and row.get("kind","")=="tree":
            var site:=Vector3((row.x+row.X)*.5,row.y,(row.z+row.Z)*.5)
            _rock(site+Vector3.UP*.07,1.68,.98)
            _tufts(site+Vector3(0,.12,.7),.99,15)
    _supports(buildings.installed)
    if land.number<=2: preload("res://world/foothills.gd").new().build(self)
    if land.number==4:
        var dock:=_patch(Vector3(2.6,2.4,32.))
        dock.beam(Vector3(2.6,2.18,32.55),Vector3(5.95,.4,4.1),Color("a77b56"),1)
        for x in [.1,2.6,5.1]:
            for z in [31.,34.22]:
                dock.beam(Vector3(x,.64,z),Vector3(.35,3.45,.35),Color("654536"))
        for row in [[12.,28.,2.4,18.7],[24.,36.,2.4,29.8],[31.,62.,0.,46.8]]:
            _festoon(row[0],row[1],row[2],row[3])
    preload("res://world/landscaping.gd").new().build(self,data)
    preload("res://world/dressing.gd").new().build(self)
    for key in buckets:
        if buckets[key].vertices.is_empty(): continue
        var chunk:=MeshInstance3D.new()
        chunk.name="Banks_%d_%d"%[key.x,key.y]
        chunk.mesh=buckets[key].mesh()
        chunk.material_override=buildings.base
        add_child(chunk)
    buckets.clear()

func _rim(p: Vector3,d: Vector3) -> void:
    if (land.number==1 and p.z<=0.) or (land.number==2 and p.z>61.):return
    if land.number==1 and p.x<20. and p.z>=48.: return
    if land.number==2 and p.z>=33. and p.z<=51. and p.x>=30. and p.x<54.: return
    var q:=p+d*1.49
    var layout=preload("res://world/layout.gd")
    if layout.corridor(q+layout.origin(land.number),1.62):return
    var side:=d.cross(Vector3.UP)
    var top:=q-Vector3.UP*.12
    var h:=maxf(.25,p.y-floor_y+.14)
    var stone:=Color("4d696d") if land.number<5 else Color("394356")
    if land.number==4: stone=Color("786963")
    var patch:=_patch(q)
    if land.number!=3 or p.y<1.:
        var a:=top-side*1.503
        var b:=top+side*1.503
        patch.panel(a,b,b-Vector3.UP*h,a-Vector3.UP*h,stone,9,d)
        if land.number>=5:
            var band:=Vector3.UP*.14
            patch.panel(a+d*.045,b+d*.045,b+d*.045-band,a+d*.045-band,Color("9a7443"),6,d)
    if land.number<=2 or (land.number==3 and p.y<1.):
        if land.number==1 or rng.randf()<.65:
            var offset:=rng.randf_range(.74,1.66)
            var offset_y:=rng.randf_range(.11,minf(.8,h*.55))
            _rock(q+d*offset-Vector3.UP*offset_y,offset*1.03,rng.randf_range(1.11,1.84))
        if rng.randf() < (.38 if land.number==1 else .55):
            for i in rng.randi_range(1,4):
                var sprout:=q+side*rng.randf_range(-1.4,1.4)-d*rng.randf_range(.01,.29)
                if land.number==1 and p.z==51. and p.x>=30.:sprout+=d*.54
                _tufts(sprout+Vector3.UP*.038,rng.randf_range(.25,.78),rng.randi_range(5,13))
    elif land.number==6:
        if rng.randf() < .7:
            var tip:=q+d*1.14-Vector3.UP*rng.randf_range(.23,1.9)
            if p.z<17.:
                # Lower and widen the exposed rocks under the floating altar.
                tip.y-=.29+.34*sin(p.x*1.71)
                _rock(tip,1.78+.52*cos(p.x*1.32),1.87,patch)
            else:
                _rock(tip,1.23,1.57,patch)
    elif land.number==4:
        if rng.randf()<.52:
            _tufts(q+side*rng.randf_range(-1.3,1.3)-d*.02,.28,5)
    elif land.number==3 and rng.randf()<.25:
        _rock(q+d*1.6-Vector3.UP*2.3,1.73,1.13)

func _rock(p: Vector3,rx: float,rz: float,patch: Patch=null) -> void:
    var layout=preload("res://world/layout.gd")
    if layout.corridor(p+layout.origin(land.number),1.91+maxf(rx,rz)*1.06):return
    if patch==null: patch=_patch(p)
    var stone:=Color(["465f5b","657265","434f53","66706a","3f514e","343443"][land.number-1])
    var rings: Array=[]
    var h:=maxf(.38,p.y-floor_y+.28)
    var turn:=rng.randf_range(0.,.68)
    for level in range(3):
        var ring:=PackedVector3Array()
        for i in 7:
            var a:=TAU*i/7.+turn
            var s: float=rng.randf_range(.84,1.13)*[.82,1.,.91][level]
            var y: float= [rng.randf_range(-.17,.024),-h*.32,-h][level]
            ring.append(p+Vector3(rx*cos(a)*s,y,rz*sin(a)*s))
        rings.append(ring)
    var crown:=p+Vector3.UP*.07
    var paints:=PackedColorArray()
    for i in 7: paints.append(stone.darkened(rng.randf()*.19))
    if land.number in [3,6]:
        var edge:=PackedVector3Array()
        for v in rings[1]: edge.append(v-p)
        Outcrop.fracture(patch,crown,edge,h,paints[0].lightened(.04))
        # Short satellite stones emerge at the waterline without changing
        # any of the upstream placement RNG or the walkable deck.
        if h>.95:
            for i in [1,5]:
                var q:=p+edge[i]
                q.y=floor_y+.09+h*(.16 if i==1 else .25)
                Outcrop.rock(patch,q,Vector2(rx*.48,rz*.43),q.y-floor_y+.24,paints[i])
        return
    for i in 7:
        var j: int=(i+1)%7
        var tint:=paints[i]
        patch.triangle(crown,rings[0][i],rings[0][j],tint.lightened(.09),4)
        for k in 2:
            var out: Vector3=(rings[k][i]-p)*Vector3(1.,0.,1.)
            patch.panel(rings[k][i],rings[k+1][i],rings[k+1][j],rings[k][j],tint.darkened(.13*k),4,out.normalized())

func _tufts(p: Vector3,size: float,count: int) -> void:
    var layout=preload("res://world/layout.gd")
    if layout.corridor(p+layout.origin(land.number),1.19+size*1.47):return
    var patch:=_patch(p)
    var green:=Color("61834d") if land.number!=3 else Color("4b8062")
    for i in count:
        var v:=Vector3.RIGHT.rotated(Vector3.UP,rng.randf()*TAU)
        var a:=p+v*size*rng.randf_range(0.,.52)
        var leaf:=size*rng.randf_range(.32,1.03)
        var b:=a+v*leaf*.44+Vector3.UP*leaf*.61
        var c:=a+v*leaf*1.1+Vector3.UP*leaf*.88
        var tangent:=v.cross(Vector3.UP)*leaf*.14
        var tint:=green.lerp(Color("adbd65"),rng.randf()*.82)
        patch.triangle(a,b-tangent,b+tangent,tint.darkened(.26),7,Vector3.UP)
        patch.triangle(b-tangent,c,b+tangent,tint,7,Vector3.UP)
        if i==0 and rng.randf()<.36:
            patch.triangle(c-tangent*.39,c+Vector3.UP*.114,c+tangent*.39,Color("e08055"),8,Vector3(0,.7,.7))

func _supports(dressing: Array) -> void:
    for obj in dressing:
        var key:=String(obj.name).get_slice("_",2)
        if key=="OldPine":
            if str(obj.get_meta("use"))=="坡松":
                _rock(obj.position+Vector3.UP*.09,1.47,1.59)
                _tufts(obj.position+Vector3(.29,.09,.51),.7,9)
            continue
        if key not in ["House0","House1","House2","House3","Infirmary","Kitchen","MaplePavilion","EastBelfry","WestBelfry","WestForge","WestRange","WestFletcher","AncestralHall","North","West","East","ForgeWest","ForgeNorth","SilkNorth","FeastNorth","StonePagoda","TempleWall","Incense1","EastTimeBell"]:continue
        if number_is_spectral(obj):continue
        var footprint:AABB=obj.global_transform*obj.mesh.get_aabb()
        var center:=footprint.get_center()
        center.y=footprint.position.y
        if center.y<floor_y+.06:continue
        var k:=.85
        if key in ["North","East","West","ForgeWest","ForgeNorth","SilkNorth","FeastNorth"]:k=.99
        if key in ["Incense1","EastTimeBell","StonePagoda"]:k=.67
        if key=="MaplePavilion":k=.91
        var sx:=footprint.size.x*.5*k
        var sz:=footprint.size.z*.5*k
        var top:=center-Vector3.UP*.024
        if key not in ["Incense1","EastTimeBell","StonePagoda"]:
            contacts.stamp(center,Vector2(sx,sz)*.99,1.04,.44)
        var patch:=_patch(center)
        var corners:=[top+Vector3(-sx,0.,-sz),top+Vector3(sx,0.,-sz),top+Vector3(sx,0.,sz),top+Vector3(-sx,0.,sz)]
        var foundation:=Color("515e5c") if land.number<=4 else Color("323f49")
        patch.panel(corners[0],corners[1],corners[2],corners[3],foundation.lightened(.09),0,Vector3.UP)
        for i in 4:
            var a:Vector3=corners[i]
            var b:Vector3=corners[(i+1)%4]
            # 药庐秤房的后墙架在经架上方，避免实心承台伸入下层通道。
            var stacked:=land.number==5 and key=="North" and center.y>4.
            var low:=Vector3.UP*(a.y-2.94 if stacked else a.y-floor_y+.31)
            var normal:Vector3=Vector3.UP.cross(b-a).normalized()
            patch.panel(a,b,b-low,a-low,foundation,9,normal)
            var face:=normal*.04
            var trim:=Vector3.UP*.136
            patch.panel(a+face,b+face,b+face-trim,a+face-trim,Color("817568"),9,normal)

func number_is_spectral(obj: Node3D) -> bool:
    return land.number==6 and obj.position.z<17.

# The supporting poles stand outside the clear lane. Small gold collars and
# hanging silk tassels break up the silhouette even at the overview scale.
func _festoon(left: float,right: float,y: float,z: float) -> void:
    var patch:=_patch(Vector3((left+right)*.5,y,z))
    var timber:=Color("61392b")
    for x in [left,right]:
        var pole:=Vector3(x,y+2.17,z)
        patch.beam(pole,Vector3(.125,4.34,.125),timber)
        patch.beam(pole+Vector3.UP*2.1,Vector3(.23,.12,.23),Color("dcac60"),6)
    var n:=ceili((right-left)/2.5)
    var last:=Vector3(left,y+4.1,z)
    for i in range(1,n*4+1):
        var f:=float(i)/(n*4)
        var p:=Vector3(lerpf(left,right,f),y+4.1-.62*sin(f*PI),z)
        var dy:=Vector3.UP*.036
        patch.panel(last,p,p+dy,last+dy,timber,5,Vector3.BACK)
        if i%4==2:
            _lantern(patch,p-Vector3.UP*.45,.93)
            if i%12==6: lantern_lights.append(p+Vector3(0,-.46,.23))
        last=p

func _lantern(patch: Patch,p: Vector3,s: float) -> void:
    for i in 8:
        var a:=Vector3.RIGHT.rotated(Vector3.UP,PI*i/4.)
        var b:=Vector3.RIGHT.rotated(Vector3.UP,PI*(i+1)/4.)
        var normal:=(a+b).normalized()
        var lamp:=Color("ff8333") if i%2 else Color("ed481c")
        for side in [-1.,1.]:
            var offset: Vector3=Vector3.UP*.30*side
            patch.panel(p+a*.32*s,p+b*.32*s,p+(b*.21+offset)*s,p+(a*.21+offset)*s,lamp,10,normal)
    for side in [-1.,1.]:
        patch.beam(p+Vector3.UP*.33*side*s,Vector3(.34,.08,.34)*s,Color("bd8040"),6)
    patch.beam(p-Vector3.UP*.54*s,Vector3(.067,.37,.067)*s,Color("be3621"))
    patch.beam(p+Vector3.UP*.39*s,Vector3(.055,.22,.055)*s,Color("70422c"))

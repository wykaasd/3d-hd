extends Node3D

# Three batches per spring. The stone and the falling sheets share the river's
# reflection layer. Ripple decals, spray and mist sit on the near side only.
var _rng := RandomNumberGenerator.new()
var _stone := SurfaceTool.new()
var _sheets := SurfaceTool.new()
var _air := SurfaceTool.new()
var stone_material:=ShaderMaterial.new()
var _water := ShaderMaterial.new()
var _foam := ShaderMaterial.new()
var _river_y := -.48

func build(land, _data: Dictionary) -> void:
    if land.number not in [2,3]: return
    _rng.seed = 72843 + land.number
    _stone.begin(Mesh.PRIMITIVE_TRIANGLES)
    _sheets.begin(Mesh.PRIMITIVE_TRIANGLES)
    _air.begin(Mesh.PRIMITIVE_TRIANGLES)
    if land.number==2:
        _north_wall()
    else:
        _wheel()
    var rock:=stone_material
    rock.shader = preload("res://world/cascade_stone.gdshader")
    _water.shader = preload("res://world/cascade.gdshader")
    _foam.shader = preload("res://world/cascade_spray.gdshader")
    for mat in [rock,_water,_foam]:
        mat.set_shader_parameter("gorge",land.number==2)
    _foam.render_priority = -17
    _upload(_stone,rock,"Moss",true)
    _upload(_sheets,_water,"Falls")
    _upload(_air,_foam,"Spindrift")

func _upload(patch: SurfaceTool,mat: ShaderMaterial,label: String,solid:=false) -> void:
    var piece := MeshInstance3D.new()
    piece.name = label
    piece.mesh = patch.commit()
    piece.material_override = mat
    if not solid: piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    if mat==_foam:
        piece.layers = 2
        piece.extra_cull_margin = 1.5
    add_child(piece)
    patch.clear()

func tick(t: float,wide: bool,dark: bool) -> void:
    if not _water.shader: return
    _water.set_shader_parameter("clock",t)
    _water.set_shader_parameter("night",dark)
    _foam.set_shader_parameter("clock",t)
    _foam.set_shader_parameter("night",dark)
    _foam.set_shader_parameter("wide",wide)

func _north_wall() -> void:
    # The rock shelf is at 2.20 m. A single fall drops from the notch;
    # the herb garden begins at z=10.5 and the gatehouse at x=34.5.
    for site in [
        [7.1,9.4,2.6,5.3,3.4], [12.2,15.6,1.1,4.5,4.5],
        [16.1,18.3,2.2,3.3,4.8], [20.8,20.9,2.1,4.2,3.8],
        [25.6,23.8,2.3,2.8,4.5], [30.35,19.3,3.5,3.,3.6],
        [34.7,22.6,-1.0,3.1,2.4], [38.1,16.0,-2.9,3.8,3.4],
        [39.1,11.2,-4.0,2.3,3.4], [52.8,7.4,-7.6,2.4,3.9],
        [13.5,9.8,6.0,2.6,1.9], [18.6,12.4,5.6,2.4,2.5],
        [22.5,16.8,6.0,2.7,1.8], [25.9,14.1,6.8,1.6,1.4],
        [27.1,21.8,5.5,1.0,2.1], [33.52,21.1,3.7,.70,3.9],
        [33.4,12.6,6.2,.76,1.7], [27.1,6.2,7.9,1.6,1.1],
        [20.1,5.7,8.0,2.4,1.1], [15.0,4.2,7.6,2.9,1.5]
    ]:
        _slab(Vector3(site[0],site[1],site[2]),site[3],site[4])
    for site in [
        [8.8,2.76,7.2,1.9], [12.2,2.9,8.1,2.1], [15.5,4.2,8.6,1.7],
        [18.6,6.0,8.0,1.7], [21.8,5.4,8.35,1.29], [24.7,2.9,8.2,1.5],
        [26.98,5.9,8.4,1.21], [27.4,2.84,8.95,1.2], [33.69,3.12,8.73,1.2],
        [33.57,12.45,7.23,.94], [25.9,14.1,7.5,1.2], [22.5,16.7,6.85,1.41],
        [17.8,12.6,6.84,1.85], [13.2,9.58,6.9,1.42], [26.7,21.9,6.64,.98]
    ]:
        _shrub(Vector3(site[0],site[1],site[2]),site[3])
    _fall(Vector3(30.5,19.5,7.36),Vector3(30.5,2.23,8.56),4.8,5.12,2.05)
    _impact(Vector3(30.5,2.25,8.66),3.26,1.26,1.97)
    for i in 26:
        var flank := 1. if i%2 else -1.
        var h := _rng.randf_range(3.,4.5) if i<13 else _rng.randf_range(4.5,16.)
        var width := _rng.randf_range(1.55,3.62)
        var pos := Vector3(30.5+flank*_rng.randf_range(.2,3.2),h,9.12)
        _quad(pos,Vector3.RIGHT*width,Vector3.UP*width*.44,Color(.7,_rng.randf(),_rng.randf()))
    # Broken rim of the plunge pool. Keep the low centre clear of the spray.
    for site in [
        [13.6,2.52,.83], [17.9,2.75,1.17], [20.3,2.47,.81], [22.7,2.62,1.53],
        [24.7,2.89,.99], [26.3,2.57,1.08], [27.6,2.68,.63], [28.4,2.49,.64],
        [31.85,2.39,.55], [32.8,2.68,1.04], [33.91,2.84,.78]
    ]:
        _slab(Vector3(site[0],site[1],9.56),site[2],.63)
    for x in [13.7,16.,19.4,21.55,23.47,25.,26.6,27.46,32.66,33.68]:
        _shrub(Vector3(x,_rng.randf_range(2.44,2.73),9.67),_rng.randf_range(.46,.88))
    _ledge()
    _shoulders()

# 瀑唇两侧的岩肩。横向错开断口，水线中间的 4.8 米留空。
func _shoulders() -> void:
    for row in [
        [12.4,14.8,4.2,2.73,2.2], [16.1,17.9,4.4,1.87,2.6],
        [18.9,19.7,5.1,2.,1.6], [21.7,18.4,6.1,1.62,1.6],
        [24.7,20.3,5.4,2.21,2.63], [26.39,17.61,7.22,1.35,1.32],
        [27.26,11.1,7.52,1.03,1.45], [33.93,18.17,5.98,1.47,2.12],
        [33.69,15.7,6.9,.92,1.3], [35.69,16.9,-.9,2.97,3.04],
        [38.65,12.87,-2.66,2.63,2.72], [38.57,13.07,-4.77,2.42,3.62],
        [40.1,10.1,-4.15,1.54,2.81]]:
        var top:=Vector3(row[0],row[1],row[2])
        _crag(top,row[3],row[4])
        var size:float=row[3]*.71
        _shrub(top,size)
        var lip:=top+Vector3(-.26,-.29,.54*row[4])
        _shrub(lip,size*.67)
        _vine(lip,_rng.randf_range(1.6,3.55))
    for x in [22.9,24.7,26.3,33.72,35.69]:
        var root:=Vector3(x,20.3+.69*sin(x*3.4),5.22)
        if x>30.:root.z=.56
        _shrub(root,1.56)

# Trace the three south-facing edges of the solid shelf in walk-data.
# Its 0.32 m clearance keeps the player clear of the fractured outward faces.
func _ledge() -> void:
    var previous := PackedVector3Array()
    var outline := [Vector2(6.,10.),Vector2(13.,10.6),Vector2(26.,10.),Vector2(36.,12.)]
    for j in range(1,outline.size()):
        var left: Vector2 = outline[j-1]
        var right: Vector2 = outline[j]
        var count := ceili((right.x-left.x)/.58)
        for col in range(0 if j==1 else 1,count+1):
            var site := left.lerp(right,float(col)/count)
            var ridge := PackedVector3Array()
            var size := _rng.randf_range(.26,.5) if col%3==0 else _rng.randf_range(.85,1.19)
            var angle := _rng.randf_range(-.63,.63)
            var cap := _rng.randf_range(2.21,2.51)
            var seam := _rng.randf_range(.57,1.57)
            var joint := _rng.randf_range(.03,.28) if col%4<2 else .26
            var tint := Color("9b886b").lerp(Color("747362"),_rng.randf())
            for point in [Vector2(0.,-.21),Vector2(.08,0.),Vector2(.13,.16),Vector2(.08,.25),
                    Vector2(-.08,joint),Vector2(-.13,.24),Vector2(-.23,.22),Vector2(0.,.15)]:
                var x: float = site.x+angle*point.x
                var z: float = lerpf(left.y,right.y,(x-left.x)/(right.x-left.x))+point.y*size
                var height: float = [2.19,cap,cap-.14,seam+.11,seam,seam-.08,.31,-.48][ridge.size()]
                ridge.append(Vector3(x,height,z))
            if not previous.is_empty():
                for i in range(1,ridge.size()):
                    var hue := tint.darkened(_rng.randf_range(.09,.32))
                    _face(previous[i-1],ridge[i-1],ridge[i],hue)
                    _face(previous[i-1],ridge[i],previous[i],hue)
            previous=ridge
            if _rng.randf()<.39:
                _shrub(Vector3(site.x,cap,site.y-.16),_rng.randf_range(.32,.62))
            if _rng.randf()<.23:
                _vine(ridge[2],_rng.randf_range(.54,1.48),true)
    for x in [8.94,14.1,16.3,21.7,23.65,24.,24.45,28.,31.55,32.36]:
        var section := 0 if x<13. else (1 if x<26. else 2)
        var start: Vector2 = outline[section]
        var span: Vector2 = outline[section+1]-start
        var slope := span.y/span.x
        var z: float = start.y+(x-start.x)*slope
        _ivy(Vector3(x,2.32,z+.274),slope)

func _ivy(origin: Vector3,slope: float) -> void:
    # Each mat lies flush to its angled rock face, including the lower leaves.
    var tangent := Vector3(1.,0.,slope)
    var reach := _rng.randf_range(.64,1.69)
    for i in 18:
        var t := _rng.randf()
        var width := lerpf(.51,.13,t)
        var at := origin+tangent*_rng.randf_range(-width,width)-Vector3.UP*t*reach
        at.z+=_rng.randf_range(-.03,.024)
        var radius := width*_rng.randf_range(.42,.95)
        _stone.set_normal(Vector3(0.,.48,.88))
        _stone.set_color(Color("2a502d").lerp(Color("698943"),_rng.randf()))
        for corner in [Vector2(-1,-1),Vector2(-1,1),Vector2(1,-1),Vector2(-1,1),Vector2(1,1),Vector2(1,-1)]:
            _stone.set_uv(corner+Vector2(4.,0.))
            _stone.add_vertex(at+(corner.x*tangent+corner.y*Vector3.UP*.82)*radius)

# Vertical joints break into tilted faces at two uneven sedimentary ledges.
func _slab(top: Vector3,rx: float,rz: float) -> void:
    var tint := Color("918272").lerp(Color("bdae94"),_rng.randf())
    var outline := [Vector2(1.,.34),Vector2(.51,.94),Vector2(-.32,1.),Vector2(-.92,.78),
        Vector2(-1.,-.44),Vector2(-.19,-1.),Vector2(.83,-.82)]
    var prev := PackedVector3Array()
    var drift := _rng.randf_range(-.23,.23)*rx
    for j in 7:
        var face := PackedVector3Array()
        var t: float = [1.,.96,.72,.69,.37,.34,0.][j]
        var scale_xz: float = [.81,.92,.90,1.,.94,1.08,1.13][j]
        for edge in outline:
            var q: Vector3 = Vector3(edge.x*rx,0.,edge.y*rz)*scale_xz
            q.x += drift*(1.-t)
            q.y = -_rng.randf_range(.01,.051)*top.y
            q.y += q.x*.22*sin(top.x*3.+j*.21)
            q.z += _rng.randf_range(-.09,.09)
            face.append(Vector3(top.x,lerpf(-1.7,top.y,t),top.z)+q)
        for i in face.size():
            var k := (i+1)%face.size()
            if j==0:
                _face(top,face[i],face[k],tint)
            else:
                var side := tint.darkened(_rng.randf_range(.06,.28))
                _face(prev[i],face[i],face[k],side)
                _face(prev[i],face[k],prev[k],side)
        prev=face

func _shrub(at: Vector3,size: float) -> void:
    for i in 27:
        var theta := _rng.randf()*TAU
        var center := at+Vector3(cos(theta),_rng.randf_range(-.39,.35),sin(theta)*.43)*size*.71
        var radius := _rng.randf_range(.33,.71)*size
        var right := Vector3.RIGHT.rotated(Vector3.UP,_rng.randf_range(-.51,.51))*radius
        var up := Vector3(0.,.59,-.34)*radius
        _stone.set_normal(Vector3(0.,.82,.57))
        _stone.set_color(Color("325d37").lerp(Color("819645"),_rng.randf()))
        for corner in [Vector2(-1,-1),Vector2(-1,1),Vector2(1,-1),Vector2(-1,1),Vector2(1,1),Vector2(1,-1)]:
            _stone.set_uv(corner+Vector2(4.,0.))
            _stone.add_vertex(center+corner.x*right+corner.y*up)

func _wheel() -> void:
    # Water leaves the edge of the raised bank at x=43. The timber gallery
    # ends at 40.5 and the rotor sweeps through z=34..38.
    for site in [
        [45.52,4.23,26.36,1.7,1.59], [44.11,3.76,27.54,1.16,1.16],
        [43.07,3.34,27.27,.98,1.31], [42.5,2.65,27.87,.92,1.63],
        [45.37,3.07,28.82,1.23,1.32], [44.54,2.82,29.64,1.09,.82],
        [43.56,2.26,30.26,.84,.88], [41.1,.51,29.61,.48,.81],
        [42.85,.12,31.34,.45,.79], [41.09,-.56,31.95,.35,.59],
        [42.68,2.47,29.06,.96,.67], [43.72,2.72,31.42,.85,.67],
        [44.23,2.54,31.72,.52,.49], [43.34,1.46,32.41,.59,1.07]
    ]:
        _crag(Vector3(site[0],site[1],site[2]),site[3],site[4])
    _fall(Vector3(44.32,3.87,27.46),Vector3(42.71,2.59,29.01),1.11,1.44)
    _impact(Vector3(42.77,2.61,29.03),.83,.57,.45)
    _fall(Vector3(42.54,2.64,28.96),Vector3(41.89,_river_y,31.17),1.24,1.56)
    _impact(Vector3(41.83,_river_y+.05,31.27),1.19,1.28,.84)
    _pool(Vector3(41.84,_river_y+.043,33.4),1.48,2.65,.36)
    _vine(Vector3(43.04,2.58,30.58),2.65)
    _vine(Vector3(42.94,2.63,31.41),2.12)

# A cut stone has a flared foot, a fractured shoulder, and a shallow bevel.
func _crag(top: Vector3,rx: float,rz: float) -> void:
    var rings: Array[PackedVector3Array] = []
    var h := top.y-_river_y+.23
    var a := _rng.randf()*.64
    var tilt := Vector3(_rng.randf_range(-.12,.12),0.,_rng.randf_range(-.11,.11))
    var count := _rng.randi_range(6,8)
    var pigment := Color("46686a").lerp(Color("788470"),_rng.randf())
    for j in 4:
        var ring := PackedVector3Array()
        for i in count:
            var angle := a+TAU*i/count
            var radial := Vector3(cos(angle)*rx,0.,sin(angle)*rz)
            var s: float = [0.60,.88,1.,.89][j]*_rng.randf_range(.86,1.08)
            var p := top+radial*s
            p.y += radial.dot(tilt)-h*[.014,.14,.39,1.][j]-_rng.randf()*.046
            ring.append(p)
        rings.append(ring)
    for i in count:
        var k := (i+1)%count
        _face(top,rings[0][i],rings[0][k],pigment)
        for j in 3:
            var tint := pigment.darkened(_rng.randf_range(.04,.18)+.09*j)
            _face(rings[j][i],rings[j+1][i],rings[j+1][k],tint)
            _face(rings[j][i],rings[j+1][k],rings[j][k],tint)
    if rx>.42 and h>1.:
        for i in 3:
            var edge: Vector3=rings[0][_rng.randi_range(0,count-1)]
            _sedge(top.lerp(edge,.8),minf(.45,rx*.37))

func _face(a: Vector3,b: Vector3,c: Vector3,color: Color,leaf:=false) -> void:
    _stone.set_normal(Vector3.UP if leaf else (c-a).cross(b-a).normalized())
    _stone.set_color(color)
    _stone.set_uv(Vector2.ONE if leaf else Vector2.ZERO)
    _stone.add_vertex(a)
    _stone.add_vertex(b)
    _stone.add_vertex(c)

func _sedge(p: Vector3,size: float) -> void:
    for i in 10:
        var axis := Vector3.RIGHT.rotated(Vector3.UP,_rng.randf()*TAU)
        var length := size*_rng.randf_range(.53,1.43)
        var breadth := axis.cross(Vector3.UP)*length*.12
        var middle := p+(axis*.33+Vector3.UP*.53)*length
        var tip := p+(axis*1.01+Vector3.UP*_rng.randf_range(.38,.95))*length
        var color := Color("276d51").lerp(Color("a0b744"),_rng.randf())
        _face(p-Vector3.UP*.04,middle-breadth,middle+breadth,color.darkened(.32),true)
        _face(middle-breadth,tip,middle+breadth,color,true)

func _vine(root: Vector3,reach: float,flush:=false) -> void:
    var depth := .18 if flush else 1.
    for j in 4:
        var p := root+Vector3(j*.125-.25,0.,0.)
        var length := reach*_rng.randf_range(.5,1.09)
        for i in ceili(length*9.):
            var q := p+Vector3(.031*sin(i*.73+j),-.103,depth*(.06 if i<3 else .011))
            var side := Vector3.RIGHT*.019
            _face(p-side,p+side,q,Color("395633"),true)
            var size := _rng.randf_range(.082,.172)*(1.-.32*i/(length*9.))
            var direction := Vector3.RIGHT*(1. if i%2 else -1.)*size
            var mid := p+direction*.6+Vector3.BACK*size*.56*depth
            var tip := q+direction+Vector3(0.,-.07,size*.9*depth)
            var leaf := Color("3a783c").lerp(Color("9ea938"),_rng.randf())
            _face(p,mid,tip,leaf,true)
            _face(p,tip,q,leaf.darkened(.23),true)
            p=q

# Use flight time as v. Horizontal motion is linear, vertical velocity
# increases towards the pool. Each strand has its own broken lip.
func _fall(start: Vector3,end: Vector3,w0: float,w1: float,lip:=0.) -> void:
    var previous := PackedVector3Array()
    var columns := ceili(w0*10.)+4
    var seed := _rng.randf()
    _sheets.set_color(Color(seed,minf(w0*.4,1.),0.))
    _sheets.set_normal(Vector3.BACK)
    for row in 17:
        var t := row/16.
        var current := PackedVector3Array()
        var center := start.lerp(end,t)
        center.z-=lip*(1.-smoothstep(-.052,.168,t))
        center.y = lerpf(start.y,end.y-.094,t*t)
        for i in columns+1:
            var u := float(i)/columns
            var p := center+Vector3.RIGHT*(u-.5)*lerpf(w0,w1,t)
            p.z += .092*sin(u*13.+seed*30.+t*2.)+.043*cos(u*31.+t)+.14*sin(u*PI)
            p.y += .035*sin(u*17.+t)+.018*cos(u*29.)
            current.append(p)
            if i==0 or row==0: continue
            for corner in [0,1,2,2,1,3]:
                var col: int = i-1+corner%2
                _sheets.set_uv(Vector2(float(col)/columns,t if corner>1 else t-.0625))
                _sheets.add_vertex(current[col] if corner>1 else previous[col])
        previous=current

func _quad(p: Vector3,u: Vector3,v: Vector3,params: Color) -> void:
    _air.set_normal(Vector3.UP)
    _air.set_color(params)
    for corner in [Vector2(-1,-1),Vector2(1,-1),Vector2(-1,1),Vector2(-1,1),Vector2(1,-1),Vector2(1,1)]:
        _air.set_uv(corner)
        _air.add_vertex(p+u*corner.x+v*corner.y)

func _pool(p: Vector3,rx: float,rz: float,strength: float) -> void:
    _quad(p,Vector3.RIGHT*rx,Vector3.BACK*rz,Color(0.,strength,_rng.randf()))

func _impact(p: Vector3,rx: float,rz: float,strength: float) -> void:
    _pool(p,rx,rz,1.)
    var up := Vector3(0.,.78,-.62)
    for i in 13:
        var spot := p+Vector3(_rng.randf_range(-.74,.74)*rx,.09,_rng.randf_range(-.21,.34)*rz)
        var radius := strength*_rng.randf_range(.42,1.05)
        _quad(spot,Vector3.RIGHT*radius,up*radius*.66,Color(.5,_rng.randf(),_rng.randf()))
    for i in 70:
        var spot := p+Vector3(_rng.randf_range(-.68,.68)*rx,.027,_rng.randf_range(-.17,.22)*rz)
        var radius := strength*_rng.randf_range(.013,.046)
        _quad(spot,Vector3.RIGHT*radius,up*radius*1.44,Color(1.,_rng.randf(),_rng.randf()))

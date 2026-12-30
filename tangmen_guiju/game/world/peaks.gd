extends Node3D

# The high ridges stand outside the playable grid. Looking north gives real
# parallax between the limestone spurs, the forest and the distant blue range.
const Bank = preload("res://world/understory.gd")
var rng := RandomNumberGenerator.new()
var shader := ShaderMaterial.new()

func build(number: int) -> void:
    rng.seed=6381+number
    shader.shader=preload("res://world/peaks.gdshader")
    shader.set_shader_parameter("harbour",number==4)
    var hills:=Bank.Patch.new()
    for layer in 3:
        var count: int=[27,36,42][layer]
        for i in count:
            var x:=lerpf(-86.,181.,i/float(count))+rng.randf_range(-3.,3.)
            var z: float=[-16.,-41.,-79.][layer]+rng.randf_range(-4.,4.)
            var h: float=rng.randf_range(4.,13.)*(1.+.54*layer)
            h*=.78+.40*sin(x*.207+layer*3.1)
            if number==1 and x>60.: h*=.62
            _peak(hills,Vector3(x,h,z),rng.randf_range(5.1,11.2)+layer*2.7,layer)
    for z in range(-7,66,7):
        for x in [-15.,110.]:
            _peak(hills,Vector3(x,rng.randf_range(3.,14.),z),rng.randf_range(5.,8.),0)
    if number==2:
        for i in 16:
            var x:=float(i*7-7)+rng.randf_range(-2.6,2.6)
            var high:=12.+6.*sin(x*.13)+rng.randf_range(-2.2,7.)
            _peak(hills,Vector3(x,high,-9.),rng.randf_range(7.8,12.3),0)
    hills.panel(Vector3(-200.,-9.,-145.),Vector3(290.,-9.,-145.),Vector3(290.,110.,-145.),Vector3(-200.,110.,-145.),Color.WHITE,4,Vector3.BACK)
    var host:=MeshInstance3D.new()
    host.mesh=hills.mesh()
    host.material_override=shader
    host.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(host)

func _peak(patch: Bank.Patch,summit: Vector3,size: float,layer: int) -> void:
    var tint:=Color("555e65").lerp(Color("a99e88"),rng.randf_range(.12,.66))
    var toe:=summit+Vector3(rng.randf_range(-.42,.42)*size,0,0)
    toe.y=-8.
    var turn:=rng.randf_range(-.62,.62)
    var dirs:=PackedVector3Array()
    var edge:=PackedVector3Array()
    for i in 15:
        var v:=Vector3.RIGHT.rotated(Vector3.UP,TAU*i/15.+turn)
        dirs.append(v*size*rng.randf_range(.68,1.08))
    for level in 6:
        var top:=PackedVector3Array()
        var y: float=[0.,.34,.56,.77,.94,1.][level]
        var radius: float=[1.31,1.,.81,.64,.47,.28][level]
        for i in 15:
            var p:=toe.lerp(summit,y)+dirs[i]*radius*rng.randf_range(.82,1.16)
            p.y+=rng.randf_range(-.81,.19)
            top.append(p)
        if level>0:
            for i in 15:
                var j: int=(i+1)%15
                var face: Vector3=dirs[i].normalized()
                patch.panel(edge[i],edge[j],top[j],top[i],tint,layer,face)
                if level==5:patch.triangle(summit,top[i],top[j],Color("59874f"),layer,Vector3.UP)
                if layer==0 and (level==5 or level>2) and rng.randf()<.45:
                    _fir(patch,top[i],rng.randf_range(.42,1.26))
        edge=top

func _fir(patch: Bank.Patch,root: Vector3,h: float) -> void:
    var color:=Color("255b51").lerp(Color("85aa51"),rng.randf())
    for i in 3:
        var base:=root+Vector3.UP*h*(i*.25-.11)
        var r:=h*(.32-.062*i)
        var top:=base+Vector3.UP*h*.59
        var x:=Vector3.RIGHT*r
        var z:=Vector3.BACK*r
        patch.triangle(base-x,base+x,top,color,3,Vector3.UP)
        patch.triangle(base-z,base+z,top,color,3,Vector3.UP)

func set_sky(wide: bool,night: bool,evening: bool) -> void:
    visible=true
    shader.set_shader_parameter("night",night)
    shader.set_shader_parameter("evening",evening)

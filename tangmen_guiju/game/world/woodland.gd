extends Node3D
## Trees grow in groups on the banks. Bent trunks and shadow hulls share
## one mesh, while the visible sprays use the painted pine and maple cards.
const Bank=preload("res://world/understory.gd")
const Terrain=preload("res://world/watershed.gd")
const Grove=preload("res://world/foliage.gd")
var leaves:=Grove.new()
var rng:=RandomNumberGenerator.new()
var stands:={}
var rocks:={}
var cliff:Mesh
var trunk:Mesh
var shade:=PackedFloat32Array()

func plant(land:Terrain,surface:ShaderMaterial,foliage:ShaderMaterial) -> void:
    rng.seed=93271
    leaves.rng.seed=1670923
    leaves.region=1
    leaves.material=foliage
    add_child(leaves)
    trunk=_trunk()
    cliff=_limestone()
    shade.resize(land.relief.size())
    shade.fill(1.)
    for j in range(14,Terrain.D-13,2):
        for i in range(16,Terrain.W-16,2):
            var k:=j*Terrain.W+i
            var space:=land.clearance[k]
            var high:=land.relief[k]
            if high<-.21 or space<2.9:continue
            var p:=Vector3(i*Terrain.STEP+Terrain.X,high,j*Terrain.STEP+Terrain.Z)
            if p.x< -128. or p.x>316. or p.z>118. or p.z< -231.:continue
            var jitter:=Vector2(rng.randf_range(-1.21,1.21),rng.randf_range(-1.21,1.21))
            p.x+=jitter.x
            p.z+=jitter.y
            var increment:=Vector2(land.relief[k+1]-land.relief[k-1],land.relief[k+Terrain.W]-land.relief[k-Terrain.W])
            p.y+=clampf(jitter.dot(increment)/(2.*Terrain.STEP),-.6,.47)
            var lush:=land.noise.get_noise_2d(p.x*.64+31.,p.z*.69-20.)
            var heat:=land.noise.get_noise_2d(p.x*.39+291.,p.z*.48+68.)
            var flank:=maxf(absf(land.relief[k+1]-land.relief[k-1]),absf(land.relief[k+Terrain.W]-land.relief[k-Terrain.W]))
            var steep:=flank>2.8
            var fall:=heat>.29 and (p.x<25. or p.z< -107. or p.x>172.)
            if (p.x< -9. and p.z< -46. and p.z> -113.):fall=heat>-.22
            if p.x>171. and p.z< -119.:fall=heat>.24
            var dye:=Color("284f43").lerp(Color("97a53c"),clampf(.37+heat*.28+lush*.49+rng.randf_range(-.17,.16),0.,1.))
            if p.z< -147. and not fall:dye=dye.lerp(Color("23655c"),.43)
            if fall:dye=Color("73251a").lerp(Color("b87323"),rng.randf_range(.18,.97))
            var tree:=space>6.1 and rng.randf()<(.39+lush*.53+(.12 if high>8. else 0.))
            if tree:
                var size:=rng.randf_range(4.4,9.4)*(1. if not steep else .69)
                if space<8.:size*=.76
                if p.z>39. and p.x<22. and p.x> -6.:size=minf(2.6,size)
                _pine(p,size,dye,fall)
                _shade(i,j,.42)
            elif steep or (space<5.1 and rng.randf()<.27) or (high<.69 and rng.randf()<.41):
                var scale_m:=minf(rng.randf_range(.71,2.63),space*.37)
                var extent:=Vector3(scale_m,rng.randf_range(.47,1.69)*scale_m,scale_m*rng.randf_range(.68,1.12))
                if high>7. and space>7.:
                    extent*=Vector3(1.85,2.84,1.67)
                _put(rocks,p,extent)
                _shade(i,j,.61)
                if rng.randf()<.67:_bush(p+Vector3.UP*extent.y*.84,minf(1.84,extent.x*.71),dye)
            elif (space<5.9 and rng.randf()<.47) or lush>.11 or rng.randf()<.14:
                var size:=minf(rng.randf_range(.62,3.12),space*.38)
                _bush(p,size,dye)
                _shade(i,j,.76)
    _batch(stands,trunk,surface)
    _batch(rocks,cliff,surface)
    leaves._upload()
    _upload_shade(land)

func _shade(x:int,z:int,strength:float) -> void:
    for dz in range(-2,3):
        for dx in range(-2,3):
            var k:=(z+dz)*Terrain.W+x+dx
            var influence:=smoothstep(.0,5.3,dx*dx+dz*dz)
            shade[k]=minf(shade[k],lerpf(strength,1.,influence))

func _upload_shade(land:Terrain) -> void:
    var ao:=Image.create_from_data(Terrain.W,Terrain.D,false,Image.FORMAT_RF,shade.to_byte_array())
    ao.convert(Image.FORMAT_R8)
    land.ground.set_shader_parameter("canopy",ImageTexture.create_from_image(ao))
    land.ground.set_shader_parameter("extent",Vector4(Terrain.X-.75,Terrain.Z-.75,Terrain.W*Terrain.STEP,Terrain.D*Terrain.STEP))
    shade.clear()

func _put(groups:Dictionary,p:Vector3,extent:Vector3) -> void:
    var k:=Vector2i(floori(p.x/33.),floori(p.z/33.))
    if not groups.has(k):groups[k]=[]
    groups[k].append(Transform3D(Basis(Vector3.UP,rng.randf_range(0.,TAU))*Basis.from_scale(extent),p))

func _batch(groups:Dictionary,mesh:Mesh,paint:ShaderMaterial) -> void:
    for key in groups:
        var mult:=MultiMesh.new()
        mult.transform_format=MultiMesh.TRANSFORM_3D
        mult.mesh=mesh
        mult.instance_count=groups[key].size()
        for i in mult.instance_count:mult.set_instance_transform(i,groups[key][i])
        var node:=MultiMeshInstance3D.new()
        node.multimesh=mult
        node.material_override=paint
        add_child(node)
    groups.clear()

func _pine(p:Vector3,height:float,tint:Color,autumn:bool) -> void:
    var span:=height*(.56 if autumn else .48)
    _put(stands,p,Vector3(height,height,height))
    for i in 15:
        var f:=float(i)/15.
        var facing:=Vector3.RIGHT.rotated(Vector3.UP,i*2.39+p.x)
        var width:=span*lerpf(.87,.56,f)
        var high:=height*(.46+.52*f)
        if autumn:high=height*(.55+.44*f)
        var offset:=facing*(.59-.38*f)*span
        var shade_color:=tint.darkened(.49-.42*f)
        if i>11:shade_color=tint.lerp(Color("cfc64e"),.17)
        leaves._clump(p+offset+Vector3.UP*high,width*1.46,.89,shade_color,1 if autumn or i%4==0 else 0)
    if rng.randf()<.55:_bush(p,span*.44,tint.darkened(.19))

func _bush(p:Vector3,width:float,ink:Color) -> void:
    for i in 5:
        var side:=Vector3.RIGHT.rotated(Vector3.UP,i*1.257+width)
        var at:=p+side*(.28*width)+Vector3.UP*width*(.18+.052*i)
        var pigment:=ink.darkened(.37-i*.091)
        leaves._clump(at,width*rng.randf_range(.86,1.22),.88,pigment,1 if i%3 else 2)

func _trunk() -> Mesh:
    var patch:=Bank.Patch.new()
    var middle:=Vector3(.042,.43,.012)
    _stem(patch,Vector3(0,-.31,0),middle,.044,.024)
    _stem(patch,middle,Vector3(-.03,.91,.02),.026,.009)
    for i in 6:
        var at:=middle+Vector3.UP*(i*.061)
        _stem(patch,at,at+Vector3(.245,.157,.0).rotated(Vector3.UP,i*2.39),.024,.007)
    return patch.mesh()

func _stem(b:Bank.Patch,from:Vector3,to:Vector3,thick:float,thin:float) -> void:
    var ink:=Color("543727")
    for i in 5:
        var d:=Vector3.RIGHT.rotated(Vector3.UP,i*TAU/5.)
        var n:=Vector3.RIGHT.rotated(Vector3.UP,(i+1)*TAU/5.)
        b.panel(from+d*thick,from+n*thick,to+n*thin,to+d*thin,ink,17,(d+n).normalized())

func _limestone() -> Mesh:
    var patch:=Bank.Patch.new()
    var base:=PackedVector3Array()
    var middle:=PackedVector3Array()
    var top:=PackedVector3Array()
    for i in 8:
        var normal:=Vector3.RIGHT.rotated(Vector3.UP,i*PI*.25)
        base.append(normal*rng.randf_range(.84,1.18)+Vector3.DOWN*1.4)
        middle.append(normal*rng.randf_range(.78,1.01)+Vector3.UP*rng.randf_range(.29,.65))
        top.append(normal*rng.randf_range(.47,.62)+Vector3.UP*rng.randf_range(.83,1.07))
    for i in 8:
        var j:=(i+1)%8
        var dye:=Color("536065").lerp(Color("7e8265"),rng.randf_range(.11,.69))
        patch.panel(base[i],base[j],middle[j],middle[i],dye,16)
        patch.panel(middle[i],middle[j],top[j],top[i],dye.lightened(.07),16)
        patch.triangle(top[i],top[j],Vector3.UP,dye.lerp(Color("8e994c"),.46),16,Vector3.UP)
    return patch.mesh()

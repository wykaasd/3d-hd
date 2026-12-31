extends Node3D
## One continuous bank from the entrance to the north ridge. Hills, river
## channels and groves use metres in the same coordinate frame as the paths.
const Realm=preload("res://world/realm.gd")
const Layout=preload("res://world/layout.gd")
const STEP:=1.5
const W:=345
const D:=265
const X:=-168.
const Z:=-261.
const CHUNK:=24
const WATER:=-.48
const HILLS:=[
    # Centre, two radii, height. Solid shoulders overlap under the compounds.
    [48,29,62,26,3.1],[10,44,26,42,2.3],[21,13,46,49,5.7],
    [63,9,20,28,7.],[89,22,28,29,6.4],[68,38,38,14,2.],
    [-22,12,31,43,5.6],[-36,-12,26,29,6.6],[-12,-20,31,21,5.4],
    [93,-5,17,24,6.],[107,-7,16,30,7.],[113,22,30,15,6.2],
    # Valley shoulders and the fork above the waterfall.
    [64,-49,39,34,1.],[91,-53,46,31,3.4],[68,-76,34,20,6.3],
    [103,-77,34,24,6.7],[125,-48,17,41,3.4],[38,-85,21,34,7.7],
    [29,-96,18,42,6.6],[43,-126,27,20,6.],[60,-116,22,32,7.1],
    [93,-145,48,26,3.6],[130,-138,41,40,6.7],[145,-100,18,27,3.],
    # West market, the north cliffs, the monastery on the eastern terraces.
    [-31,-81,52,29,3.9],[-46,-93,35,24,7.],[-1,-93,28,21,7.],
    [-55,-64,22,18,2.2],[-18,-61,26,17,1.2],[3,-57,16,11,2.9],
    [178,-160,18,36,6.5],[209,-156,54,46,6.],[231,-125,29,22,4.],
    [182,-67,49,37,4.4],[188,-83,44,22,2.6],[160,-54,29,21,5.8],
    [147,-38,27,31,4.4],[197,-32,28,33,5.6],[206,-11,33,31,7.9],
    [190,9,32,29,6.5],[145,34,37,16,5.4],[114,29,28,19,5.4],
    [132,-17,22,33,5.],[161,-20,30,12,4.4],
    # The foothills taper into a lake below the southern approach.
    [9,67,17,22,1.6],[-34,37,31,31,8.6],[-68,4,37,59,12.],
    [37,56,6,4,.43],[51,57,5,4,.36],[66,54,3,3,.32],
    [66,64,15,12,1.6],[93,54,17,11,3.4],[192,61,16,14,3.],
    [-93,-27,29,42,5.3],[-57,-35,14,9,2.3],[236,-95,30,44,6.],
    [239,33,44,51,9.5],[264,67,30,38,4.9],
    # Western, northern and eastern ranges.
    [-97,49,46,81,23.],[-105,-77,31,69,27.],[-61,-139,63,51,28.],
    [-36,-118,57,28,13.],[-20,-158,34,51,34.],[11,-151,36,49,25.],
    [34,-172,32,58,17.],[53,-157,24,30,16.],[96,-186,61,27,19.],
    [147,-194,49,32,27.],[224,-206,82,25,23.],[270,-166,35,64,28.],
    [265,-100,41,66,21.],[264,-34,33,51,28.],[242,-47,30,25,18.],
    [-96,87,54,50,17.],[-46,85,28,36,12.],[28,96,22,24,5.],
    [139,103,48,25,7.],[220,96,35,30,17.],[287,69,29,65,27.]
]
# Keep the water in the harbour, herb gardens, fish ponds and millrace.
const POOLS:=[
    [-43,-46,45,10],[-77,-60,12,31],[-38,-61,7,19],[-28,-77,6,22],
    [13,-78,14,6],[26,-47,21,7],[3,-40,13,9],
    [81,-11,12,9],[74,-21,30,7],[81,-96,10,15],
    [94,-133,15,10],[139,-107,27,14],[163,-152,8,12],
    [194,-102,32,9],[163,-76,9,9],[190,-55,10,13],
    [149,12,19,17],[214,40,19,13],[94,47,14,6],
    [6,85,24,12],[94,-38,5,6],[84,-65,5,8],[58,-65,10,8]
]
var relief:=PackedFloat32Array()
var clearance:=PackedFloat32Array()
var ground:=ShaderMaterial.new()
var noise:=FastNoiseLite.new()
var rng:=RandomNumberGenerator.new()
var coast:=Image.create_empty(W,D,false,Image.FORMAT_R8)

func build(world:Realm,palette:Array,river:ShaderMaterial) -> void:
    noise.seed=80941
    noise.frequency=.072
    noise.fractal_octaves=3
    rng.seed=12012
    relief.resize(W*D)
    relief.fill(-3.2)
    clearance.resize(W*D)
    clearance.fill(99.)
    for hill in HILLS:_contour(hill,false)
    for pond in POOLS:_contour(pond,true)
    for site in preload("res://world/precincts.gd").SITES:
        _reserve(site[1],site[2])
    _banks(world)
    ground.shader=preload("res://world/hillside.gdshader")
    ground.set_shader_parameter("grass",preload("res://world/tiles/turf.png"))
    ground.set_shader_parameter("cliff",preload("res://world/tiles/masonry.png"))
    palette.append(ground)
    river.set_shader_parameter("shoreline",ImageTexture.create_from_image(coast))
    river.set_shader_parameter("extent",Vector4(X-STEP*.5,Z-STEP*.5,W*STEP,D*STEP))
    _mesh()

func _contour(s:Array,pond:bool) -> void:
    var width:float=s[2]
    var depth:float=s[3]
    var top:float=0. if pond else s[4]
    var i0:=maxi(0,floori((s[0]-X-width*1.27)/STEP))
    var j0:=maxi(0,floori((s[1]-Z-depth*1.27)/STEP))
    var i1:=mini(W,ceili((s[0]-X+width*1.27)/STEP))
    var j1:=mini(D,ceili((s[1]-Z+depth*1.27)/STEP))
    for j in range(j0,j1):
        var z:=Z+j*STEP
        var b:float=(z-s[1])/depth
        for i in range(i0,i1):
            var x:=X+i*STEP
            var a:float=(x-s[0])/width
            var l:=sqrt(a*a+b*b)
            if l>1.26:continue
            var k:=j*W+i
            var ledge:=noise.get_noise_2d(x,z)
            var ridge:=noise.get_noise_2d(x*.47+117.,z*.47)
            var d:=l+ledge*.14+ridge*.22
            if pond:
                relief[k]=lerpf(-2.1,relief[k],smoothstep(.63,1.12,d))
                continue
            var h:=top*(.87+ridge*.25+ledge*.22)
            var drop:=smoothstep(.33 if top>9. else .56,1.15,d)
            relief[k]=maxf(relief[k],lerpf(h,-3.2,drop))

func _reserve(p:Vector3,size:Vector2) -> void:
    var dx:=ceili((size.x+13.)*.5/STEP)
    var dz:=ceili((size.y+13.)*.5/STEP)
    var cx:=roundi((p.x-X)/STEP)
    var cz:=roundi((p.z-Z)/STEP)
    for row in range(cz-dz,cz+dz+1):
        for col in range(cx-dx,cx+dx+1):
            var k:=row*W+col
            var delta:=(Vector2(X+col*STEP-p.x,Z+row*STEP-p.z).abs()-size*.5).max(Vector2.ZERO)
            var d:=delta.length()
            clearance[k]=minf(clearance[k],d)
            relief[k]=lerpf(p.y-.43,relief[k],smoothstep(.82,6.,d))

func _banks(world:Realm) -> void:
    var cap:=PackedFloat32Array()
    cap.resize(relief.size())
    cap.fill(90.)
    for cell in world.cells:
        var p:Vector3=world.positions[world.cells[cell]]
        var x:=roundi((p.x-X)/STEP)
        var z:=roundi((p.z-Z)/STEP)
        var lane:Dictionary=world.roads.get(cell,{})
        var owner:int=world.districts[cell]
        var ramp:float=absf(lane.get("grade",0.))
        var shoulder:bool=not lane.is_empty() and lane.kind!=Layout.PLANK
        for dz in range(-5,6):
            for dx in range(-5,6):
                var edge:=maxi(absi(dx),absi(dz))
                var k:=(z+dz)*W+x+dx
                var d:=sqrt(float(dx*dx+dz*dz))*STEP
                clearance[k]=minf(clearance[k],d)
                if edge<=1:
                    cap[k]=minf(cap[k],p.y-.14-ramp*.5)
                elif edge<=5:
                    # Keep the south-facing slope below the line joining the
                    # camera and the lip of the path, including on tight bends.
                    var limit:=.16+.68*(edge-2) if dz>0 else .56+1.08*(edge-2)
                    if p.z>42. and p.x<26. and p.x>0.:limit*=.24
                    cap[k]=minf(cap[k],p.y+limit)
                if shoulder and d<8.:
                    var bank:=p.y-.16+noise.get_noise_2d(p.x+dx,p.z+dz)*.79
                    relief[k]=maxf(relief[k],lerpf(bank,-2.4,smoothstep(3.2,8.,d)))
                elif owner in [1,2,5,6] and p.y>1. and d<5.:
                    relief[k]=maxf(relief[k],lerpf(p.y-.61,-2.4,smoothstep(1.1,5.,d)))
    for j in D:
        for i in W:
            var k:=j*W+i
            # The historic gate sits at the foot of an avenue seen nearly
            # horizontally. Keep the approach open between its bamboo banks.
            var x:=i*STEP+X
            var z:=j*STEP+Z
            if z>=49. and z<=105. and absf(x-7.5)<18.:
                var edge:=absf(x-7.5)
                var front:=smoothstep(49.,54.,z)*(1.-smoothstep(68.,76.,z))
                var corridor:=1.-smoothstep(8.1,17.8,edge)
                relief[k]=lerpf(relief[k],-.27,front*corridor)
                if edge<12.:clearance[k]=0.
                if z>70.:
                    var coast_z:=71.+sin(x*.32)*2.+2.*noise.get_noise_2d(x,z)
                    relief[k]=minf(relief[k],lerpf(3.,-2.8,smoothstep(coast_z,coast_z+5.,z)))
            relief[k]=minf(cap[k],relief[k])
            coast.set_pixel(i,j,Color(smoothstep(-2.32,.03,relief[k]),0.,0.))

func _mesh() -> void:
    for z0 in range(0,D-1,CHUNK):
        for x0 in range(0,W-1,CHUNK):
            var columns:=mini(CHUNK+1,W-x0)
            var rows:=mini(CHUNK+1,D-z0)
            var points:=PackedVector3Array()
            var norms:=PackedVector3Array()
            var indices:=PackedInt32Array()
            var tones:=PackedColorArray()
            for j in rows:
                for i in columns:
                    var at:=points.size()
                    var k:=(z0+j)*W+x0+i
                    var p:=Vector3(X+(x0+i)*STEP,relief[k],Z+(z0+j)*STEP)
                    points.append(p)
                    var right:=relief[mini(k+1,relief.size()-1)]-relief[maxi(k-1,0)]
                    var back:=relief[mini(k+W,relief.size()-1)]-relief[maxi(k-W,0)]
                    norms.append(Vector3(-right,2.*STEP,-back).normalized())
                    var n:=noise.get_noise_2d(p.x*.62,p.z*.62)
                    var foot:=smoothstep(.0,7.5,clearance[k])
                    tones.append(Color(.5+.49*n,.61+.33*foot,clampf((p.y-.62)/13.,0.,1.)))
                    if i==0 or j==0:continue
                    if maxf(maxf(p.y,relief[k-1]),maxf(relief[k-W],relief[k-1-W]))<WATER-.05:continue
                    indices.append_array(PackedInt32Array([at-columns-1,at-columns,at,at-columns-1,at,at-1]))
            if indices.is_empty():continue
            var part:=MeshInstance3D.new()
            var arrays:=[]
            arrays.resize(Mesh.ARRAY_MAX)
            arrays[Mesh.ARRAY_VERTEX]=points
            arrays[Mesh.ARRAY_NORMAL]=norms
            arrays[Mesh.ARRAY_COLOR]=tones
            arrays[Mesh.ARRAY_INDEX]=indices
            var mesh:=ArrayMesh.new()
            mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
            part.mesh=mesh
            part.material_override=ground
            add_child(part)

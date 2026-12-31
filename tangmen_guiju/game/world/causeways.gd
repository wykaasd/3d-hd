extends Node3D
## A road record is shared by the collision slab, the A* centre and these
## treads. Each side knows its neighbours, so no railing crosses a junction.
const Layout=preload("res://world/layout.gd")
const Realm=preload("res://world/realm.gd")
const Architecture=preload("res://world/architecture.gd")
const Bank=preload("res://world/understory.gd")
const Roof=preload("res://world/hermitage.gd")
const BRASS:=Color("c2984e")
const PINE:=Color("663823")
const RED:=Color("983923")
const SLATE:=Color("506574")
const LIME:=Color("bab49e")
const INK:=Color("3b2f29")
var chunks:={}
var ground:ShaderMaterial

func _patch(p:Vector3) -> Bank.Patch:
    var id:=Vector2i(floori(p.x/18.),floori(p.z/18.))
    if not chunks.has(id):chunks[id]=Bank.Patch.new()
    return chunks[id]

func build(world:Realm,buildings:Architecture) -> void:
    var palette:=buildings.palette
    var precincts:=preload("res://world/precincts.gd").new()
    add_child(precincts)
    precincts.build(self,buildings)
    ground=palette[0].duplicate()
    ground.set_shader_parameter("map_id",0)
    palette.append(ground)
    for cell in world.roads:
        var rec:Dictionary=world.roads[cell]
        _road(cell,rec)
    # Paving between the terrace and the bell plinth.
    _patch(Vector3(39,2.4,-128)).beam(Vector3(39,2.29,-128),Vector3(3.,.24,1.1),LIME,17)
    # Border the exposed lake edge of the old haul road. The original
    # stone slabs and collision stay in place between the new balusters.
    for i in range(10,24):
        var p:=Vector3(i*3.,0.,51.)
        _railings(Vector2i(i,17),p,[Vector2i.LEFT,Vector2i.RIGHT],Layout.STONE,Vector3.BACK,0.,false)
    _inlay(Vector3(-21.,12.,-156.),7.24,Color("ad8048"),true)
    _inlay(Vector3(-21.,7.2,-126.),3.72,Color("547370"),true)
    _inlay(Vector3(-39.,2.4,0.),4.52,Color("bd7738"),false)
    _inlay(Vector3(162.,4.8,30.),4.65,Color("458887"),true)
    # Pavilion roofs span the road but all four posts stand beyond the edge.
    for lodge in [
        [Vector3(54,0,51),true],[Vector3(27,0,-48),false],[Vector3(27,2.4,-78),true],
        [Vector3(-24,2.4,15),false],
        [Vector3(132,2.4,-45),true],[Vector3(111,4.8,21),false],
        [Vector3(165,4.8,6),true],[Vector3(144,4.8,15),false],
        [Vector3(183,0,-105),false],[Vector3(162,4.8,-147),true]]:
        _pavilion(lodge[0],lodge[1])
    for pair in [[Vector3(81,2.4,-96),false],[Vector3(183,0,-96),false],
            [Vector3(210,0,-114),false],[Vector3(150,4.8,-57),true],
            [Vector3(96,4.8,21),true],[Vector3(0,2.4,42),true]]:
        _arch(pair[0],pair[1])
    for id in chunks:
        var part:=MeshInstance3D.new()
        part.name="Causeway_%d_%d"%[id.x,id.y]
        part.mesh=chunks[id].mesh()
        part.material_override=ground
        add_child(part)
    chunks.clear()

func _road(cell:Vector2i,rec:Dictionary) -> void:
    var p:Vector3=rec.at
    var patch:=_patch(p)
    # The southern lane runs through the existing bamboo approach before
    # it leaves the bank and turns to timber over the water.
    if rec.name=="山门渡" and p.z<=66.:
        patch.beam(p-Vector3.UP*.13,Vector3(3.,.26,3.),Color.WHITE,14)
        return
    var wood:bool=rec.kind==Layout.PLANK
    var garden:bool=rec.kind==Layout.GARDEN
    var jade:bool=rec.kind==Layout.JADE
    var grade:float=rec.grade
    var count:=maxi(1,ceili(absf(grade)/.15))
    var axis:=Vector3.RIGHT if rec.axis=="x" else Vector3.BACK
    var normal:=axis.cross(Vector3.UP).abs()
    var finish:=1 if wood else (14 if garden and count==1 else (17 if jade else 0))
    var stone:=Color("5c9c93") if jade else Color("87816e")
    var depth:=.38 if wood else (.61 if garden else .74)
    if rec.name in ["祖师台","上院门庭","临水台","西岭亭"]:depth=1.52
    for i in count:
        var f:=(i+.5)/count-.5
        var at:=p+axis*(f*3.)+Vector3.UP*(f*grade)
        var span:=normal*3.+axis*(3./count)+Vector3.UP*depth
        patch.beam(at-Vector3.UP*depth*.5,span,Color("995b30") if wood else stone,finish)
        if count>1:
            var edge:=at+axis*(1.5/count-.035)*signf(-grade)
            patch.beam(edge+Vector3.UP*.008,normal*2.94+axis*.074+Vector3.UP*.028,BRASS if wood or jade else LIME,17)
    _railings(cell,p,rec.open,rec.kind,axis,grade,rec.name=="藏灯石廊" or jade)

func _railings(cell:Vector2i,p:Vector3,open:Array,kind:int,axis:Vector3,grade:float,is_dark:bool) -> void:
    var patch:=_patch(p)
    var wood:bool=kind==Layout.PLANK
    var garden:bool=kind==Layout.GARDEN
    var count:=maxi(1,ceili(absf(grade)/.15))
    var tick:=posmod(cell.x+cell.y,4)
    for d:Vector2i in Realm.DIRS:
        if d in open or (d==Vector2i.UP and p in Layout.STEPS):continue
        var side:=Vector3(d.x,0.,d.y)
        var tangent:=side.cross(Vector3.UP)
        var rise:=axis.dot(tangent)*grade
        var centre:=p+side*1.49
        if garden and count==1:
            _bank(patch,centre,side,tangent,tick)
            continue
        var delta:=tangent*1.5+Vector3.UP*(rise*.5)
        var paint:=Color("325b5b") if is_dark else (RED if wood else Color("867e6a"))
        var trim:=INK if wood else (Color("386565") if is_dark else Color("a4977f"))
        var style:=5 if wood else 17
        for h in [-.14,.39,.85]:
            _bar(patch,centre+Vector3.UP*h,delta,side,.19 if h<0. else .095,.18 if h<0. else .107,trim,style)
        var leg:=maxf(.54,p.y+1.44)
        patch.beam(centre+Vector3.UP*((1.-leg)*.5),Vector3(.22,1.+leg,.22),paint,style)
        patch.beam(centre+Vector3.UP*1.04,Vector3(.29,.113,.29),BRASS if wood or is_dark else LIME,17)
        if tick==0 and count==1 and open.size()==2:
            _lamp(patch,centre+Vector3.UP*1.37,is_dark)
        elif wood:
            patch.beam(centre+Vector3.UP*1.16,Vector3(.18,.16,.18),PINE)
        if count==1:
            for hand in [-1.,1.]:
                patch.beam(centre+tangent*hand+Vector3.UP*.44,Vector3(.074,.89,.074),paint,style)

# Low, flush inlays follow the axes of the three courtyards. The open
# middle leaves the existing paving and contact shadows under the hero.
func _inlay(p:Vector3,radius:float,tint:Color,petals:bool) -> void:
    var b:=_patch(p)
    var c:=p+Vector3.UP*.026
    var deep:=Color("3e5455") if petals else Color("764327")
    var edge:=tint.lerp(Color("efcc81"),.38)
    for j in 48:
        var a:=Vector3.RIGHT.rotated(Vector3.UP,j*TAU/48.)*radius
        var d:=Vector3.RIGHT.rotated(Vector3.UP,(j+1)*TAU/48.)*radius
        b.panel(c+a,c+d,c+d*.94,c+a*.94,deep,17,Vector3.UP)
        b.panel(c+a*.94,c+d*.94,c+d*.91,c+a*.91,edge,17,Vector3.UP)
        b.panel(c+a*.85,c+d*.85,c+d*.822,c+a*.822,tint,17,Vector3.UP)
        if j%6 in [0,5]:
            b.panel(c+a*.91,c+d*.91,c+d*.85,c+a*.85,tint,17,Vector3.UP)
        if petals:
            b.panel(c+a*.198,c+d*.198,c+d*.135,c+a*.135,deep,17,Vector3.UP)
    for j in 8:
        var d:=Vector3.RIGHT.rotated(Vector3.UP,j*PI*.25)*radius
        var n:=d.cross(Vector3.UP)
        var tip:=c+d*.777
        var stem:=c+d*(.24 if petals else .61)
        var centre:=c+d*(.49 if petals else .682)
        var wing:=n*(.132 if petals else .057)
        b.triangle(stem,centre+wing,tip,tint,17,Vector3.UP)
        b.triangle(stem,tip,centre-wing,deep,17,Vector3.UP)
        if petals:
            var mid:=Vector3.RIGHT.rotated(Vector3.UP,(j+.5)*PI*.25)*radius
            var across:=mid.cross(Vector3.UP)
            b.panel(c+mid*.565,c+mid*.68+across*.051,c+mid*.795,c+mid*.68-across*.051,edge,17,Vector3.UP)

func _bank(batch:Bank.Patch,p:Vector3,out:Vector3,along:Vector3,tick:int) -> void:
    var offset:=out*.37
    batch.beam(p+offset-Vector3.UP*.125,along.abs()*3.+out.abs()*.76+Vector3.UP*.27,Color("6f8c39"),2)
    for i in 5:
        var step:=out*(.045+.104*posmod(i+tick,3))
        var v:=p+(i-2)*along*.58+Vector3.UP*.012-step
        batch.beam(v,along.abs()*.58+out.abs()*(step.length()*2.+.11)+Vector3.UP*.034,Color("8ea54b"),2)
    if tick!=2:return
    batch.beam(p+out*.49+Vector3.UP*.21,Vector3(.42,.86,.42),SLATE,17)
    batch.beam(p+out*.49+Vector3.UP*.62,Vector3(.53,.11,.53),LIME,17)
    _lamp(batch,p+out*.49+Vector3.UP*.89,false)

func _bar(b:Bank.Patch,p:Vector3,d:Vector3,side:Vector3,w:float,h:float,tint:Color,style:int) -> void:
    var x:=side*(w*.5)
    var y:=Vector3.UP*(h*.5)
    b.panel(p-d+x-y,p+d+x-y,p+d+x+y,p-d+x+y,tint,style,side)
    b.panel(p-d-x-y,p+d-x-y,p+d-x+y,p-d-x+y,tint,style,-side)
    b.panel(p-d-x+y,p+d-x+y,p+d+x+y,p-d+x+y,tint,style,Vector3.UP)
    b.panel(p-d-x-y,p+d-x-y,p+d+x-y,p-d+x-y,INK,style,Vector3.DOWN)

func _lamp(b:Bank.Patch,p:Vector3,blue:bool) -> void:
    b.beam(p,Vector3(.32,.51,.32),Color("62e0c8") if blue else Color("f8aa4e"),10)
    b.beam(p+Vector3.UP*.25,Vector3(.54,.105,.54),SLATE,17)
    b.beam(p+Vector3.UP*.36,Vector3(.34,.135,.34),INK,17)
    b.beam(p+Vector3.UP*.49,Vector3(.11,.16,.11),BRASS,6)

func _pavilion(p:Vector3,turned:bool) -> void:
    var b:=_patch(p)
    var basis:=Basis(Vector3.UP,PI*.5 if turned else 0.)
    for x in [-1.,1.]:
        for z in [-1.,1.]:
            var foot:=p+Vector3(1.77*x,0.,1.77*z)
            b.beam(foot+Vector3.DOWN*.62,Vector3(.57,1.94,.57),SLATE,17)
            b.beam(foot+Vector3.UP*1.97,Vector3(.254,3.36,.254),RED)
            for high in [.4,3.27]:b.beam(foot+Vector3.UP*high,Vector3(.37,.12,.37),BRASS,6)
            b.beam(foot+Vector3.UP*3.52,Vector3(.64,.36,.64),PINE)
        b.beam(p+Vector3(1.77*x,3.62,0.),Vector3(.26,.35,4.7),INK)
        b.beam(p+Vector3(0.,3.62,1.77*x),Vector3(4.7,.35,.26),INK)
        _lamp(b,p+basis*Vector3(1.69*x,3.13,2.26),false)
    Roof._roof(b,Transform3D(basis,p),2.74,2.64,1.48,5.14,3.79)

func _arch(p:Vector3,turned:bool) -> void:
    var b:=_patch(p)
    var axis:=Vector3.BACK if turned else Vector3.RIGHT
    var normal:=axis.cross(Vector3.UP).abs()
    for hand in [-1.,1.]:
        var at:Vector3=p+axis*1.87*hand
        b.beam(at-Vector3.UP*.52,Vector3(.76,2.1,.76),SLATE,17)
        b.beam(at+Vector3.UP*1.96,Vector3(.37,3.6,.37),RED)
        for h in [.63,3.17,3.56]:b.beam(at+Vector3.UP*h,Vector3(.48,.143,.48),BRASS,6)
        _lamp(b,at+Vector3.UP*2.77-axis*.52*hand,false)
    b.beam(p+Vector3.UP*3.45,axis*5.46+Vector3.UP*.4+normal*.39,PINE)
    b.beam(p+Vector3.UP*3.78,axis*5.64+Vector3.UP*.19+normal*.79,INK)
    Roof._roof(b,Transform3D(Basis(Vector3.UP,PI*.5 if turned else 0.),p),3.,.75,1.2,4.61,3.89)

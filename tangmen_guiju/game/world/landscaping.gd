extends RefCounted
## 新增景物与原岸线共同按 14 米分块，避免每级台阶、每丛草都单独提交。
const Grounds = preload("res://world/grounds.gd")
var bank
var rng := RandomNumberGenerator.new()

func build(banks, data: Dictionary) -> void:
    bank = banks
    rng.seed = 83524 + bank.land.number
    for t in bank.land.terraces: _steps(t)
    for at in Grounds.BEDS.get(bank.land.number,[]):
        _bed(at + Vector3.UP * bank.land.rise(at.x,at.z))
    match bank.land.number:
        1:
            _approach()
            _mountainside()
        2:
            _reeds()
            _back_pass()
            _valley_gate()
        3: _gorge(data)
        4: _pier()
        5,6: _gallery()

func _steps(t: Array) -> void:
    var rect: Rect2 = t[0]
    var base: float = t[1]
    var step: float = t[4]
    var stone := Color(["8a8777","9a9782","647d7b","b2a087"][bank.land.number-1])
    var centre := Vector3(rect.get_center().x,base,rect.get_center().y)
    var patch = bank._patch(centre)
    for i in int(t[3]):
        var top := base+(i+1)*step
        var edge := rect.grow(-i*float(t[2]))
        patch.beam(Vector3(centre.x,top-.5*step-.01,centre.z),
            Vector3(edge.size.x,step+.02,edge.size.y),stone.lightened(.042*i),0)
        # 退半寸的阴缝压在外挑石沿下面。
        for side in [-1.,1.]:
            var nose := Vector3(centre.x,top-.038,centre.z+side*edge.size.y*.5)
            patch.beam(nose,Vector3(edge.size.x+.06,.074,.073),stone.lightened(.18),4)
            nose = Vector3(centre.x+side*edge.size.x*.5,top-.038,centre.z)
            patch.beam(nose,Vector3(.073,.074,edge.size.y),stone.lightened(.14),4)

func _bed(at: Vector3) -> void:
    var patch = bank._patch(at)
    bank.contacts.stamp(at,Vector2(.72,.69),.84,.54)
    var stone := Color("777968") if bank.land.number<4 else Color("967659")
    var depth := .51
    patch.beam(at+Vector3.UP*.06,Vector3(1.43,.94,1.37),stone,9)
    patch.beam(at+Vector3.UP*depth,Vector3(1.51,.12,1.45),stone.lightened(.21),4)
    patch.beam(at+Vector3.UP*.58,Vector3(1.28,.04,1.23),Color("624b32"),4)
    for i in 9:
        var p := at+Vector3(rng.randf_range(-.55,.55),.60,rng.randf_range(-.5,.5))
        bank._tufts(p,rng.randf_range(.45,.86),12)
    # 一块竖石和一块卧石，旁留一簇花苞。
    for i in 2:
        var p := at+Vector3(.23-i*.44,.57,-.18)
        var s := .48 if i==0 else .26
        var side := Vector3(.18,0,.055)
        var back := Vector3(-.052,0,.19)
        var tip := p+Vector3(-.071,s,.02)
        for v in [side,-side]:
            patch.triangle(p+v,p+back,tip,stone.darkened(.22),4)
            patch.triangle(p+v,p-back,tip,stone.lightened(.07),4)

# 山道沿竹林渐收，伸到摄影机近端下方；两侧林地再跨八米落到云海。
func _approach() -> void:
    var last := PackedVector3Array()
    for row in range(24):
        var z := 46.50 + 1.92*row
        var shift := 1.62*sin((z-64.)*.17)
        var current := PackedVector3Array()
        for col in range(-6,7):
            var a := absf(col)
            var x := 7.5 + col*3.18 + shift
            var w := smoothstep(4.15,6.,a)
            x += w*(rng.randf_range(.2,3.35)+2.2)*signf(col)
            var y:float = -.004-w*(bank.floor_y*-1.+rng.randf_range(.34,1.2))
            if row>=16: y -= pow((row-15.)/8.,2)*6.2
            if row==0: y -= .16
            current.append(Vector3(x,y,z+rng.randf_range(-.66,.66)*w))
        if row>0:
            for i in range(12):
                var stone := i in [0,11]
                bank._patch(current[i]).panel(last[i],last[i+1],current[i+1],current[i],
                    Color("556757") if stone else Color.WHITE,4 if stone else 14,Vector3.UP)
        last=current
        if row in range(8,17):
            for side in [-1.,1.]:
                var pos:=Vector3(7.+side*rng.randf_range(4.5,7.8)+shift,-.02,z)
                bank._tufts(pos,rng.randf_range(.87,1.68),17)
                bank._tufts(pos+Vector3(.55,0,.34),.86,13)
    # 台地外的竹坡接入远山，避免林下在近景露出云底。
    for side in [-1.,1.]:
        for i in 19:
            var q := Vector3(7.5+side*rng.randf_range(10.,14.),rng.randf_range(.3,1.6),50.+1.1*i)
            bank._rock(q,2.36,1.59)
            bank._tufts(q,1.18,14)
    # 牌楼后沿着旧石阶转弯，覆去登记坪露出的方形地基。
    for i in 16:
        var q := Vector3(3.2+.58*i,rng.randf_range(.46,2.36),47.+rng.randf_range(.1,1.35))
        bank._rock(q,rng.randf_range(.57,1.27),.9)
        bank._tufts(q,.91,11)

func _mountainside() -> void:
    for key in bank.land.positions:
        var p: Vector3 = bank.land.positions[key]
        if p.z<=0. or p.z>=48. or (p.x>31. and p.x<71. and p.z>19.): continue
        for e in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
            if bank.land.positions.has(key+e.x+32*e.y): continue
            var side := Vector3(e.x,0.,e.y)
            var free := true
            for i in range(2,5):
                if bank.land.positions.has(key+(e.x+32*e.y)*i): free=false
            if not free: continue
            var lip := p+1.48*side-Vector3.UP*.21
            var tangent := side.cross(Vector3.UP)
            var toe := lip+side*rng.randf_range(6.8,9.6)
            toe.y=bank.floor_y-.36
            var brow := lip+side*rng.randf_range(2.8,4.6)-Vector3.UP*rng.randf_range(.5,2.)
            var patch = bank._patch(lip)
            patch.panel(lip-tangent*1.54,lip+tangent*1.54,brow+tangent*2.4,brow-tangent*2.4,Color("56724e"),4)
            patch.panel(brow-tangent*2.4,brow+tangent*2.4,toe+tangent*3.2,toe-tangent*3.2,Color("425654"),4)
            bank._rock(brow,rng.randf_range(1.5,2.7),rng.randf_range(1.6,2.8))
            bank._tufts(brow,rng.randf_range(1.,2.1),17)

func _reeds() -> void:
    for edge in [Vector3(41.,-.24,60.54),Vector3(49.,-.36,61.3),Vector3(41.64,-.38,62.53),
                Vector3(35.,-.3,54.),Vector3(58.,-.31,46.2)]:
        for i in 7:
            var p:Vector3 = edge+Vector3(rng.randf_range(-.86,.86),rng.randf_range(-.17,.04),rng.randf_range(-.74,.62))
            var size := rng.randf_range(.27,.9)
            bank._rock(p,size,size*.88)
            bank._tufts(p,size*1.46,13)

# 月门后是折向山里的古道，门外部分是衬景，传送和行走边界留在门槛。
func _back_pass() -> void:
    var patch=bank._patch(Vector3(45.,2.4,1.))
    var stone:=Color("848773")
    for step in 13:
        var at:=Vector3(45.+.92*smoothstep(3.,12.,step),2.3+.15*step,1.31-.53*step)
        patch.beam(at,Vector3(2.95,.41,.59),stone.lightened(.09*rng.randf()),4)
    for i in 15:
        var edge:=float(i%2)*2.-1.
        var x:=45.25+edge*rng.randf_range(2.63,4.21)
        var z:=1.52-.91*floori(i*.5)
        var level:=3.14 if edge<0. else 2.56
        var at:=Vector3(x,level+.14*i+rng.randf_range(-.36,.93),z)
        bank._rock(at,1.45,1.46)
        bank._tufts(at,rng.randf_range(.65,1.37),14)
    for i in 7:
        var at:=Vector3(47.5+i*.77,rng.randf_range(1.28,3.12),5.3+rng.randf_range(-.52,.47))
        bank._rock(at,1.48,1.42)
        bank._tufts(at,.92,11)

# 西坡绕出一截横跨溪流的旧木桥，桥头铁栅落在原可走边界以外。
func _valley_gate() -> void:
    var patch=bank._patch(Vector3(0.,0.,36.))
    for j in 20:
        var at:=Vector3(1.27-j*.51,-.12,36.)
        patch.beam(at,Vector3(.504,.23,2.75),Color("896447"),1)
        if j%4:continue
        for side in [-1.,1.]:
            var post:=at+Vector3(0.,0.,1.38*side)
            patch.beam(post,Vector3(.23,1.87,.21),Color("50362d"))
            patch.beam(post+Vector3.UP*.93,Vector3(.28,.11,.26),Color("977441"),6)
    for side in [-1.,1.]:
        patch.beam(Vector3(-3.6,.68,36.+1.38*side),Vector3(10.38,.13,.15),Color("714b37"))
    for k in 6:
        patch.beam(Vector3(1.47,1.65,34.98+k*.41),Vector3(.095,3.29,.094),Color("393334"),6)
    for h in [.38,2.81]:
        patch.beam(Vector3(1.47,h,36.),Vector3(.15,.15,2.5),Color("855a3b"),6)
    # 高低岸石逐层接入林地，给 2B 和 2G 的侧视角保留一弯水面。
    for i in 42:
        var z:=12.+i*.94
        var x:float=-6.5+2.8*sin(z*.29)+rng.randf_range(-.93,.93)
        if absf(z-36.)<3.:x-=3.8
        var lip:=Vector3(x,rng.randf_range(.54,3.44),z)
        var size:=rng.randf_range(1.44,2.83)
        bank._rock(lip,size,2.47)
        bank._tufts(lip,rng.randf_range(.94,2.74),16)
        var shore:=lip+Vector3(1.39,0.,-.69)
        shore.y=rng.randf_range(-.36,.44)
        bank._rock(shore,1.69,1.25)
        if i%2==1:bank._tufts(shore,1.1,9)

func _gorge(data: Dictionary) -> void:
    # 沿导入的山壁多边形布岩，不遮挡水轮、悬桥或低处栈道。
    for wall in data.solids:
        if not wall.has("outline") or wall.top<.15 or wall.y>-.5: continue
        var points := preload("res://world/terrain.gd").outline(wall)
        for i in points.size():
            var a := points[i]
            var b := points[(i+1)%points.size()]
            var dist := rng.randf_range(.2,1.2)
            while dist<a.distance_to(b):
                var uv := a.move_toward(b,dist)
                var pos := Vector3(uv.x,wall.top+rng.randf_range(-.73,.43),uv.y)
                var size := rng.randf_range(.61,2.15)
                var id := roundi(pos.z/3.)*32+roundi(pos.x/3.)
                if not bank.land.positions.has(id) and pos.y>bank.floor_y+.3:
                    bank._rock(pos,size,.89*size)
                    if rng.randf()<.69: bank._tufts(pos,size*.92,14)
                dist+=rng.randf_range(.85,2.61)

func _pier() -> void:
    # Wet shale buttresses the near bank. Keep the channel into the wharf open.
    var rock:=preload("res://world/outcrop.gd")
    for row in [[-9.72,8.96,38.75,2.47,2.13],[-9.8,5.7,36.4,3.52,4.1],[-8.9,3.7,39.7,3.67,3.82],
            [-7.67,1.24,42.3,3.12,2.02],[-5.6,.36,40.7,1.33,1.64],
            [-4.39,.04,42.83,.86,.95],[-7.2,1.38,33.8,2.24,3.88],[-5.48,.29,35.9,1.2,1.43]]:
        var top:=Vector3(row[0],row[1],row[2])
        var patch=bank._patch(top)
        var stone:=Color("4c6363").lerp(Color("9c8d6c"),rng.randf_range(.1,.51))
        rock.rock(patch,top,Vector2(row[3],row[4]),top.y-bank.floor_y+.21,stone)
        if top.y>.3:
            bank._tufts(top,1.07,9)
            bank._tufts(top+Vector3(.46,-.19,.13),.61,7)
    var wood := Color("654033")
    for x in [18.,30.,45.,60.,76.,86.]:
        var lip := 55.58 if x<72. else 58.63
        for i in 3:
            var p:=Vector3(x+i*.40,-.09,lip+.09*float(i%2))
            var patch=bank._patch(p)
            patch.beam(p,Vector3(.33,1.44-.18*i,.33),wood)
            for dy in [.21,.32]:
                patch.beam(p+Vector3.UP*dy,Vector3(.365,.057,.365),Color("aa8758"),5)
        bank._tufts(Vector3(x-.7,-.31,lip),.93,11)

func _gallery() -> void:
    var vault: bool = bank.land.number==6
    _threshold(vault)
    if not vault: _apothecary()
    for key in bank.land.positions:
        var pos: Vector3=bank.land.positions[key]
        if pos.z<17. and vault: continue
        for edge in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.UP]:
            var step:int = edge.x+32*edge.y
            if bank.land.positions.has(key+step):continue
            var d:=Vector3(edge.x,0,edge.y)
            var lane := false
            for dest in bank.land.graph.get_point_connections(key):
                if d.dot(bank.land.positions[dest]-pos)>1.: lane=true
            if lane: continue
            var at:=pos+d*1.62
            if edge==Vector2i.DOWN and pos.z==60. and absf(pos.x-45.)<2.0: continue
            _retaining(at,d,vault)
            if vault:
                if pos.y>.1 or rng.randf()<.43:
                    var q:=at+d*rng.randf_range(.95,2.1)
                    q.y-=rng.randf_range(.63,1.63)
                    bank._rock(q,1.02,1.25,bank._patch(pos))
                continue
            var patch=bank._patch(at)
            var height := .68
            var ink := Color("50352d")
            var rail := Vector3(3.13,.088,.116) if edge.x==0 else Vector3(.116,.088,3.13)
            var side := d.cross(Vector3.UP)
            for y in [.23,height]:
                patch.beam(at+Vector3.UP*y,rail,ink,5)
            for j in 3:
                var stem:=at+side*(j-1.5)
                patch.beam(stem+Vector3.UP*.34,Vector3(.106,.91,.106),ink,5)
                if j==0:
                    patch.beam(stem+Vector3.UP*.78,Vector3(.18,.084,.18),Color("a98448"),6)

# 下层石券托住悬廊，包住原地板的剖面。所有构件都在可走边界外侧或脚下。
func _retaining(at: Vector3,d: Vector3,vault: bool) -> void:
    var patch=bank._patch(at)
    var t:=d.cross(Vector3.UP)
    var stone:=Color("54424b") if vault else Color("536071")
    var metal:=Color("b07e42")
    var height:float=at.y-bank.floor_y
    var foot:=at-Vector3.UP*height
    var width:=t.abs()*3.025
    patch.beam(at-Vector3.UP*.25,width+d.abs()*.45+Vector3.UP*.24,stone.lightened(.18),4)
    patch.beam(at-Vector3.UP*.49,width+d.abs()*.51+Vector3.UP*.087,metal,6)
    patch.beam(foot+Vector3.UP*.23,width+d.abs()*1.13+Vector3.UP*.61,stone,9)
    patch.beam(foot+Vector3.UP*.57,width+d.abs()*.94+Vector3.UP*.115,stone.lightened(.16),4)
    var column:=at-t*1.47+d*.16
    patch.beam(column-Vector3.UP*height*.5,Vector3(.46,height,.46),stone,4)
    if height>1.8:
        patch.beam(column-Vector3.UP*.63,Vector3(.72,.32,.72),stone.lightened(.08),4)
        patch.beam(column-Vector3.UP*.86,Vector3(.57,.12,.57),metal,6)
        if not vault:
            for sign_x in [-1.,1.]:
                for i in 3:
                    var loc: Vector3=at+t*(sign_x*(1.2-i*.17))+d*.13-Vector3.UP*(1.19-i*.19)
                    patch.beam(loc,t.abs()*(.33+i*.17)+d.abs()*.33+Vector3.UP*.19,stone,4)
    if not vault or at.y<.1: return
    var tip:=column+d*.07
    patch.beam(tip+Vector3.UP*.34,Vector3(.31,.68,.31),stone,9)
    patch.beam(tip+Vector3.UP*.69,Vector3(.44,.105,.44),metal,6)

func _threshold(vault: bool) -> void:
    var origin:=Vector3(45.,0. if vault else 2.4,61.49)
    var patch=bank._patch(origin)
    var stone:=Color("5a4655") if vault else Color("5b6874")
    var brass:=Color("ae7c49")
    var count:=6 if vault else 18
    var rise:=.19 if vault else .26
    var breadth:=7.75 if vault else 3.13
    for i in count:
        var depth:=.54
        var w:=breadth+.2*floori(i/3.)
        var c:=origin+Vector3(0.,-rise*(i+.5),depth*(i+.5))
        patch.beam(c,Vector3(w,rise+.02,depth+.012),stone,9)
        patch.beam(c+Vector3(0.,rise*.5,depth*.42),Vector3(w+.06,.057,.088),stone.lightened(.22),4)
        for side in [-1.,1.]:
            var edge:=c+Vector3(side*(w*.5+.22),.03,0.)
            patch.beam(edge,Vector3(.48,.59,depth+.01),stone.darkened(.19),4)
            if i%3==0:
                patch.beam(edge+Vector3.UP*.46,Vector3(.33,.86,.33),stone.lightened(.1),4)
                patch.beam(edge+Vector3.UP*.91,Vector3(.48,.09,.48),brass,6)
                if i==0: patch.beam(edge+Vector3.UP*1.02,Vector3(.27,.16,.27),Color("df883e"),10)
    for sign_x in [-1.,1.]:
        var axis:=Vector3(sign_x,0.,0.)
        var plinth:=Vector3(45.,-.66 if vault else 1.43,58.14 if vault else 60.1)+axis*(7.32 if vault else 6.3)
        var size:=3.44 if vault else 2.89
        for i in 3:
            patch.beam(plinth-Vector3.UP*(.16+.32*i),Vector3(size+.49*i,.34,size+.49*i),stone.lightened(.07*(2-i)),9)
        if not vault:
            patch.beam(plinth-axis*1.86-Vector3.UP*.76,Vector3(3.,1.28,3.68),stone,9)
            patch.beam(plinth-axis*1.86-Vector3.UP*.15,Vector3(3.14,.19,3.76),stone.lightened(.18),4)

# 顺着两列药斗柜的封顶摆放药包、线装账本与抽屉铭牌。
func _apothecary() -> void:
    for x in [18.,24.]:
        for z in [29.94,36.1]:
            var centre:=Vector3(x,6.605,z)
            var patch=bank._patch(centre)
            patch.beam(centre,Vector3(2.43,.086,1.79),Color("53392d"))
            for j in 3:
                var p:=centre+Vector3(-.45,.14+.16*j,-.12+.061*j)
                patch.beam(p,Vector3(.95,.14,.66),Color("d6c394"),13)
                patch.beam(p+Vector3.UP*.073,Vector3(1.,.041,.73),Color("225052") if j==2 else Color("78422b"))
                patch.beam(p+Vector3(.34,.097,0.),Vector3(.051,.034,.75),Color("d2ae7a"),6)
            for j in 3:
                var jar:=centre+Vector3(.29+(j%2)*.46,.10,.28-.54*floori(j*.5))
                var h:=.47-.079*j
                patch.beam(jar+Vector3.UP*(h*.5-.05),Vector3(.39,h,.38),Color("ad7040"),4)
                patch.beam(jar+Vector3.UP*h,Vector3(.32,.105,.31),Color("512f1f"))
                patch.beam(jar+Vector3(0.,h*.46,.197),Vector3(.14,.18,.024),Color("dfbe7b"),13)
        var seal:=Vector3(x,6.38,37.64)
        var front=bank._patch(seal)
        front.beam(seal,Vector3(1.31,.42,.13),Color("4e2b26"))
        for j in 3:
            front.beam(seal+Vector3(j*.37-.37,0.,.07),Vector3(.21,.17,.044),Color("e4b16c"),6)

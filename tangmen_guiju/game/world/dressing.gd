extends RefCounted
## 近景物件固定在场景里，和建筑一起分块、受光、投影。
const Grounds = preload("res://world/grounds.gd")
const BRASS := Color("b58540")
const IRON := Color("40343b")
const CLAY := Color("965639")
const INK := Color("323344")
var bank
var patch

func build(banks) -> void:
    bank=banks
    match bank.land.number:
        2:
            _stove()
            for at in Grounds.RACKS: _drying_rack(at)
        3:
            for at in Grounds.KILN_BRAZIERS:
                _fire_bowl(at)
        5: _scales()
        6: _shackles()

# 以局部米制截面旋转成型。半径、高度均为真实尺寸。
func _lathe(centre:Vector3,profile:Array,paint:Array,styles:Array,count:=12) -> void:
    for i in count:
        var left:=Vector3.BACK.rotated(Vector3.UP,TAU*i/count)
        var right:=Vector3.BACK.rotated(Vector3.UP,TAU*(i+1)/count)
        for j in range(1,profile.size()):
            var p:Vector2=profile[j-1]
            var q:Vector2=profile[j]
            var tint:Color=paint[j-1]
            var a:=centre+Vector3.UP*p.y
            var b:=centre+Vector3.UP*q.y
            if q.x==0.:
                patch.triangle(a+left*p.x,b,a+right*p.x,tint,styles[j-1])
            else:
                var normal:=((left+right).normalized()*(q.y-p.y)+Vector3.UP*(p.x-q.x)).normalized()
                patch.panel(a+left*p.x,b+left*q.x,b+right*q.x,a+right*p.x,tint,styles[j-1],normal)

func _rod(a:Vector3,b:Vector3,r:float,tint:Color,style:int=6) -> void:
    var d:=(b-a).normalized()
    var normal:=Vector3.UP if absf(d.y)<.99 else Vector3.RIGHT
    var x:=d.cross(normal).normalized()*r
    var z:=x.cross(d)
    for signum_ in [-1.,1.]:
        var offset:Vector3=x*signum_
        patch.panel(a+offset-z,a+offset+z,b+offset+z,b+offset-z,tint,style,offset.normalized())
        offset=z*signum_
        patch.panel(a+offset-x,a+offset+x,b+offset+x,b+offset-x,tint,style,offset.normalized())

func _stove() -> void:
    # 原双炉的石座与两个炉口仍由场景提供。镂空铜箍与盖沿压在炉口上。
    patch=bank._patch(Vector3(76.5,2.4,36.))
    for x in [75.,78.]:
        var at:=Vector3(x,3.58,36.)
        _lathe(at,[Vector2(.62,-.08),Vector2(.77,.01),Vector2(.72,.18),Vector2(.84,.43),
            Vector2(.74,.82),Vector2(.57,.9),Vector2(.61,.98),Vector2(.38,1.09),
            Vector2(.14,1.15),Vector2(.14,1.31),Vector2(0.,1.34)],
            [IRON,BRASS,CLAY,Color("486961"),IRON,BRASS,Color("566750"),BRASS,IRON,BRASS],
            [6,6,6,6,6,6,6,6,6,6],16)
        for sign_x in [-1.,1.]:
            var ear:=at+Vector3(.91*sign_x,.74,0.)
            patch.beam(ear,Vector3(.47,.108,.177),BRASS,6)
            patch.beam(ear+Vector3(.16*sign_x,.125,0.),Vector3(.12,.32,.15),BRASS,6)
        var mouth:=Vector3(x,2.81,37.229)
        patch.beam(mouth,Vector3(1.29,.64,.12),IRON,6)
        patch.beam(mouth+Vector3.BACK*.077,Vector3(.95,.36,.07),Color("ef732d"),10)
        for i in range(-2,3):
            patch.beam(mouth+Vector3(.19*i,0.,.146),Vector3(.064,.44,.065),IRON,6)
    bank.lantern_lights.append(Vector3(76.5,3.05,37.58))

func _drying_rack(at:Vector3) -> void:
    # 紧贴北面窗下，不侵入 z=6 的主路。上架晒叶，下架放药包。
    patch=bank._patch(at)
    for s in [-1.,1.]:
        bank.contacts.stamp(at+Vector3(1.68*s,0.,0.),Vector2(.06,.08),.52,.57)
        patch.beam(at+Vector3(1.68*s,.65,0.),Vector3(.11,1.39,.16),Color("643623"))
    for i in 2:
        var tray:=at+Vector3(0.,.35+.74*i,0.)
        patch.beam(tray,Vector3(3.64,.12,.72),Color("865432"))
        for j in 7:
            var bundle:=tray+Vector3(.47*(j-3),.153,.01)
            if i==1:
                bank._tufts(bundle-Vector3.UP*.095,.29+.07*(j%2),7)
            else:
                patch.beam(bundle,Vector3(.41,.24,.44),Color("bb8d59"),13)
                patch.beam(bundle+Vector3.UP*.016,Vector3(.046,.273,.48),Color("743c32"))

func _fire_bowl(at:Vector3) -> void:
    patch=bank._patch(at)
    bank.contacts.stamp(at,Vector2(.58,.58))
    patch.beam(at+Vector3.UP*.17,Vector3(1.15,.34,1.15),Color("4e6161"),4)
    _lathe(at,[Vector2(.45,.32),Vector2(.32,.69),Vector2(.56,.99),Vector2(.59,1.12),
        Vector2(.42,1.12),Vector2(.28,1.03),Vector2(0.,1.)],
        [IRON,Color("704337"),BRASS,IRON,Color("de6237"),Color("ed8938")],[6,6,6,6,10,10])
    for i in 7:
        var axis:=Vector3.BACK.rotated(Vector3.UP,i*TAU/7.)
        var base:=at+Vector3.UP*1.06+axis*.23
        var tangent:=axis.cross(Vector3.UP)*.16
        var tip:=base+Vector3.UP*(.24+.53*fposmod(i*.716,1.))-axis*.13
        patch.triangle(base-tangent,tip,base+tangent,Color("f27828"),10)
        patch.triangle(base+axis*.064-tangent*.73,base.lerp(tip,.61)+axis*.093,
            base+axis*.064+tangent*.73,Color("ffdd83"),10)
    bank.lantern_lights.append(at+Vector3.UP*1.42)

# 门内两侧悬挂等臂药秤，秤盘位于廊外。
func _scales() -> void:
    for sign_x in [-1.,1.]:
        var axis:=Vector3.RIGHT*float(sign_x)
        var at:=Vector3(45.,0.,65.)+axis*8.86
        patch=bank._patch(at)
        var head:=at+Vector3.UP*16.84
        patch.beam(at+Vector3.UP*7.37,Vector3(.54,19.67,.55),Color("683527"))
        patch.beam(at-Vector3.UP*1.28,Vector3(1.65,2.54,1.65),INK,9)
        for y in [0.,3.9,11.88,12.21,16.07]:
            patch.beam(at+Vector3.UP*y,Vector3(.65,.15,.65),BRASS,6)
        patch.beam(head-axis*1.5,Vector3(4.37,.32,.44),Color("764323"))
        var hook_end:=head+axis*.59
        _lathe(hook_end-Vector3.UP*3.61,[Vector2(.17,0.),Vector2(.23,.19),Vector2(.36,.34),
            Vector2(.36,1.0),Vector2(.24,1.18),Vector2(.24,1.31)],
            [BRASS,CLAY,Color("f38e43"),CLAY,BRASS],[6,6,10,6,6])
        _rod(hook_end-Vector3.UP*2.4,hook_end,.036,BRASS)
        _rod(head-axis*.15-Vector3.UP*1.98,head-axis*1.94,.11,BRASS)
        var pivot:=head-axis*1.82-Vector3.UP*2.53
        _rod(head-axis*1.82,pivot,.049,BRASS)
        _rod(pivot-axis*1.48+Vector3.UP*.11,pivot+axis*1.48-Vector3.UP*.11,.072,BRASS)
        for k in [-1.,1.]:
            var hook:=pivot+(axis*1.26-Vector3.UP*.10)*float(k)
            var base:=hook-Vector3.UP*2.2
            for j in 3:
                _rod(hook,base+Vector3.BACK.rotated(Vector3.UP,j*TAU/3.)*.58,.027,BRASS)
            _lathe(base,[Vector2(.13,-.20),Vector2(.58,-.04),Vector2(.61,.04),Vector2(0.,.035)],
                [BRASS,Color("e5b057"),Color("704425")],[6,6,6])

func _shackles() -> void:
    # 侧鼎上的两根铁索悬向南壁，留出石闸和阵心中间的通视线。
    for sign_x in [-1.,1.]:
        var foot:=Vector3(45.+7.32*sign_x,2.15,58.14)
        var ceiling:=Vector3(45.+12.86*sign_x,19.,65.)
        patch=bank._patch(foot)
        var socket:=ceiling-Vector3.UP*9.32
        patch.beam(socket,Vector3(.71,21.32,.71),IRON,6)
        for y in [1.04,2.21,16.94,18.81,19.24]:
            patch.beam(Vector3(socket.x,y,socket.z),Vector3(.95,.21,.95),BRASS,6)
        var count:=27
        for i in count:
            var t:=(i+.5)/count
            var centre:=foot.lerp(ceiling,t)-Vector3.UP*(sin(t*PI)*1.63)
            var along:=(ceiling-foot-Vector3.UP*(cos(t*PI)*1.63*PI))/count
            var lateral:=along.cross(Vector3.BACK).normalized().rotated(along.normalized(),.41+PI*.5*(i%2))
            for k in 10:
                var a:=TAU*k/10.
                var b:=TAU*(k+1)/10.
                var src:=centre+along*.71*cos(a)+lateral*.236*sin(a)
                var end:=centre+along*.71*cos(b)+lateral*.236*sin(b)
                _rod(src,end,.066,BRASS if i%7==1 else IRON)

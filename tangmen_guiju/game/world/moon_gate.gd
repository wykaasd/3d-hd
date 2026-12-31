extends RefCounted
## Moon opening, collision jambs and the threshold on the road to the
## dispensary all use the same centre. The two end paths remain open.
const ORIGIN:=Vector3(78.,4.8,7.8)
const RADIUS:=2.05
const CENTRE:=1.51
const TOE:=1.38
const HEAD:=4.32
const HALF:=7.53
const STONE:=17
const TRIM:=Color("48433d")
const LIME:=Color("e9ddc0")
const BRICK:=Color("85867d")
const DARK:=Color("38221a")
const RED:=Color("94401e")
const GOLD:=Color("d7a755")
const House=preload("res://world/hermitage.gd")

static func jambs() -> Array:
    var result:=[]
    for s in [-1.,1.]:
        var centre:float=ORIGIN.x+s*(HALF+TOE)*.5
        var span:float=(HALF-TOE)*.5
        result.append({"x":centre-span,"X":centre+span,"z":ORIGIN.z-.295,"Z":ORIGIN.z+.295,
            "y":ORIGIN.y,"top":ORIGIN.y+HEAD})
    return result

static func cut(a:Vector3,b:Vector3) -> bool:
    if (a.z-ORIGIN.z)*(b.z-ORIGIN.z)>=0.:return false
    var x:=absf(a.x-ORIGIN.x)
    return x>TOE and x<HALF

static func build(bank) -> void:
    var patch=bank._patch(ORIGIN)
    # True circular intrados, through opening and individually set voussoirs.
    var spring:=ORIGIN+Vector3.UP*CENTRE
    var angle:=asin(CENTRE/RADIUS)
    for i in 28:
        var a:=lerpf(-angle,PI+angle,i/28.)
        var b:=lerpf(-angle,PI+angle,(i+1)/28.)
        var u:=Vector3(cos(a),sin(a),0.)
        var v:=Vector3(cos(b),sin(b),0.)
        var left:=spring+u*RADIUS
        var right:=spring+v*RADIUS
        var across:=Vector3.BACK*.296
        patch.panel(left-across,left+across,right+across,right-across,TRIM,STONE,-(u+v).normalized())
        var key:=(a+b)*.5
        var outer_a:=Vector3(2.54*u.x,maxf(-CENTRE,u.y*2.54),0.)
        var outer_b:=Vector3(2.54*v.x,maxf(-CENTRE,v.y*2.54),0.)
        for s in [-1.,1.]:
            var front:Vector3=Vector3.BACK*s
            var f:Vector3=front*.25
            var A:=spring+outer_a
            var B:=spring+outer_b
            # Fill between the ring and square returns without obstructing the hole.
            var end_a:Vector3=Vector3(ORIGIN.x+signf(cos(key))*2.55,A.y,ORIGIN.z)
            var end_b:Vector3=Vector3(end_a.x,B.y,ORIGIN.z)
            patch.panel(A+f,B+f,end_b+f,end_a+f,LIME,13,front)
            patch.panel(left+across*s,right+across*s,B+f,A+f,BRICK if i%4 else Color("959489"),STONE,front)
            var k:=front*.299
            patch.panel(left+k,right+k,right+k+v*.11,left+k+u*.11,TRIM,STONE,front)
    for s in [-1.,1.]:
        var c:Vector3=ORIGIN+Vector3(s*5.04,0.,0.)
        patch.beam(c+Vector3.UP*2.16,Vector3(4.99,HEAD,.50),LIME,13)
        patch.beam(c+Vector3.UP*.35,Vector3(5.05,.7,.57),Color("756754"),11)
        patch.beam(c+Vector3.UP*.73,Vector3(5.12,.14,.61),BRICK,STONE)
        for dx in [2.69,7.38]:
            var post:Vector3=ORIGIN+Vector3(dx*s,2.2,0)
            patch.beam(post,Vector3(.25,4.42,.585),TRIM,STONE)
        _window(patch,c+Vector3(0,2.31,.263))
        var lamp:Vector3=ORIGIN+Vector3(2.69*s,3.33,.67)
        patch.beam(lamp+Vector3(0,.53,-.31),Vector3(.11,.115,.74),RED)
        patch.beam(lamp+Vector3.UP*.36,Vector3(.052,.51,.05),DARK)
        bank._lantern(patch,lamp,.92)
        bank.lantern_lights.append(lamp+Vector3.BACK*.18)
        bank.contacts.stamp(c,Vector2(2.64,.36),.83,.38)
    patch.beam(ORIGIN+Vector3.UP*4.22,Vector3(5.12,.41,.50),LIME,13)
    patch.beam(ORIGIN+Vector3.UP*4.33,Vector3(15.64,.25,.79),DARK)
    patch.beam(ORIGIN+Vector3.UP*4.47,Vector3(15.83,.12,.89),RED)
    House._roof(patch,Transform3D(Basis.IDENTITY,ORIGIN),8.12,.46,.99,5.04,4.56)
    patch.beam(ORIGIN+Vector3(0,4.19,.94),Vector3(2.36,.72,.16),GOLD,6)
    patch.beam(ORIGIN+Vector3(0,4.19,1.03),Vector3(2.23,.61,.076),DARK)
    var nameplate:=Label3D.new()
    var font:=SystemFont.new()
    font.font_names=PackedStringArray(["KaiTi","STKaiti","Noto Serif CJK SC","SimSun"])
    nameplate.font=font
    nameplate.font_size=96
    nameplate.text="廬　藥"
    nameplate.pixel_size=.0058
    nameplate.position=ORIGIN+Vector3(0,4.19,1.082)
    nameplate.modulate=Color("ffe6a2")
    nameplate.outline_size=1
    nameplate.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    bank.add_child(nameplate)
    bank.buildings.inscriptions.append(nameplate)
    for i in 6:
        var a:=ORIGIN+Vector3(.12 if i%2 else -.12,-.052,-1.9+i*.89)
        patch.beam(a,Vector3(1.93,.14,.83),Color("958777"),STONE)

static func _window(p,at:Vector3) -> void:
    p.beam(at,Vector3(1.77,1.62,.055),Color("0c0b0a"))
    for s in [-1.,1.]:
        p.beam(at+Vector3(.91*s,0,.033),Vector3(.13,1.86,.15),RED)
        p.beam(at+Vector3(0,.844*s,.033),Vector3(1.95,.13,.15),RED)
        p.beam(at+Vector3(.49*s,0,.063),Vector3(.067,1.61,.082),Color("a77644"))
        p.beam(at+Vector3(0,.49*s,.063),Vector3(1.77,.067,.082),Color("a77644"))
    for i in 4:
        var u:=Vector3.UP.rotated(Vector3.BACK,PI*i*.5)
        var v:=u.rotated(Vector3.BACK,PI*.5)
        var mid:=at+Vector3.BACK*.079
        p.panel(mid+u*.63,mid+v*.63,mid+v*.83,mid+u*.83,RED,5,Vector3.BACK)
    p.beam(at+Vector3(0,-.99,.079),Vector3(2.12,.16,.22),BRICK,STONE)

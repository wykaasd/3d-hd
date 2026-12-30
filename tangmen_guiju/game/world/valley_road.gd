extends RefCounted
## Two ends of the same cliff road. The screen changes at the first pair
## of lanterns. Beyond it, the bridge disappears into the next valley.
const STONE:=Color("908974")
const POST:=Color("863723")
const GOLD:=Color("c39443")
const TIMBER:=Color("45271f")
const TILE:=Color("404b59")
const HIGH:=Vector3(81.,4.8,0.)
const LOW:=Vector3(45.,0.,63.)

static func floor_at(region:int) -> Dictionary:
    var p:=HIGH if region==1 else LOW
    return {"x":p.x-1.5,"X":p.x+1.5,"z":p.z-1.5,"Z":p.z+1.5,"y":p.y,"thickness":.4,"axis":""}

static func build(bank) -> void:
    var upper:bool=bank.land.number==1
    var base:Vector3=HIGH if upper else LOW
    var dir:=Vector3.FORWARD if upper else Vector3.BACK
    var beams=bank._patch(base)
    var count:=4 if upper else 9
    for i in count:
        var p:=base+dir*i*3.
        var drop:=(.32 if upper else -.025)*i
        var patch=bank._patch(p)
        patch.beam(p-Vector3.UP*(.23+drop),Vector3(3.,.46,3.),Color("795033"),1)
        for hand in [-1.,1.]:
            if upper and i==3 and hand<0:continue
            var post:Vector3=p+Vector3.RIGHT*1.56*hand
            patch.beam(post-Vector3.UP*3.34,Vector3(.28,9.-2.*drop,.28),POST)
            patch.beam(post+Vector3.UP*(1.06-drop),Vector3(.35,.14,.35),GOLD,6)
            for h in [.34,.87]:
                patch.beam(post+Vector3(0,h-drop,-.07),Vector3(.13,.1,3.23),TIMBER)
            if i%3==0:
                var glow:Vector3=post+Vector3.UP*(1.49-drop)
                patch.beam(glow,Vector3(.44,.58,.41),Color("f0a44e"),10)
                patch.beam(glow+Vector3.UP*.34,Vector3(.67,.12,.66),TILE,17)
                patch.beam(glow+Vector3.UP*.45,Vector3(.34,.17,.33),TILE,17)
                bank.lantern_lights.append(glow)
    if not upper:return
    # A dogleg runs behind the bluff beyond the crossing. Leave the inner
    # rail open where the second span meets the first.
    for i in 4:
        var p:=base+Vector3(-i*3.,-.96,-9.)
        var patch=bank._patch(p)
        if i>0:patch.beam(p-Vector3.UP*.23,Vector3(3.,.46,3.),Color("704630"),1)
        for hand in [-1.,1.]:
            if i==0 and hand>0:continue
            var post:Vector3=p+Vector3.BACK*hand*1.54
            patch.beam(post-Vector3.UP*2.87,Vector3(.28,7.84,.28),POST)
            patch.beam(post+Vector3.UP*1.06,Vector3(.35,.14,.35),GOLD,6)
            for h in [.34,.87]:
                patch.beam(post+Vector3.UP*h,Vector3(3.16,.10,.13),TIMBER)
    for side in [-1.,1.]:
        var foot:Vector3=base+Vector3.RIGHT*side*2.51
        beams.beam(foot+Vector3.UP*.34,Vector3(.87,.68,.9),STONE,17)
        beams.beam(foot+Vector3.UP*2.38,Vector3(.38,4.22,.42),POST)
        for h in [.74,3.76,4.35]:
            beams.beam(foot+Vector3.UP*h,Vector3(.54,.14,.56),GOLD,6)
        beams.beam(foot+Vector3.UP*4.27,Vector3(1.13,.24,1.),TIMBER)
        var lamp:Vector3=foot+Vector3(-side*.64,3.14,.23)
        bank._lantern(beams,lamp,.82)
        beams.beam(lamp+Vector3.UP*.65,Vector3(.065,.64,.065),TIMBER)
        for z in [-5.,-9.,-13.]:
            var bluff:=Vector3(81.+side*(5.9-z*.16),1.8-z*.17,z)
            bank._rock(bluff,3.56,3.98)
            bank._tufts(bluff+Vector3.UP*1.14,1.91,13)
    beams.beam(base+Vector3.UP*4.,Vector3(6.35,.35,.38),TIMBER)
    beams.beam(base+Vector3.UP*4.52,Vector3(7.4,.36,1.23),POST)
    beams.beam(base+Vector3.UP*4.72,Vector3(7.63,.08,1.39),GOLD,6)
    var roof=preload("res://world/hermitage.gd")
    roof._roof(beams,Transform3D(Basis.IDENTITY,base),4.03,.79,1.53,5.64,4.76)
    beams.beam(base+Vector3(0,4.08,.79),Vector3(2.69,.89,.14),GOLD,6)
    beams.beam(base+Vector3(0,4.08,.87),Vector3(2.52,.74,.12),Color("112627"),17)
    var mark:=Label3D.new()
    var font:=SystemFont.new()
    font.font_names=PackedStringArray(["KaiTi","STKaiti","Noto Serif CJK SC","SimSun"])
    mark.font=font
    mark.font_size=108
    mark.text="谷 毒 百"
    mark.position=base+Vector3(0,4.08,.947)
    mark.pixel_size=.0055
    mark.outline_size=2
    mark.modulate=Color("ffe59b")
    mark.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    bank.add_child(mark)

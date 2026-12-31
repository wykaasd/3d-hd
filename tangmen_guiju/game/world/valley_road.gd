extends RefCounted
## Gate and abutments. The sloping span is part of the shared road mesh.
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
    var beams=bank._patch(base)
    beams.beam(base-Vector3.UP*.23,Vector3(3.,.46,3.),Color("795033"),1)
    if not upper:return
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
    bank.buildings.inscriptions.append(mark)

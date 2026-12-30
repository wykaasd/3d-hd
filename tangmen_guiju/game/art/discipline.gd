extends RefCounted
# Stances share a 64x64 canvas and the cast's (32,58) sole anchor.
# Body, rear/front heel, sword hand, blade tip and off hand in sprite pixels.
const DRILL := [
    [30,0,23,38,40,34,54,18,20,35],
    [29,1,22,39,38,30,47,11,21,34],
    [28,2,21,40,36,27,37,6,23,31],
    [27,2,20,40,32,24,19,8,23,29],
    [29,1,19,42,36,21,45,3,20,32],
    [33,3,18,45,43,26,62,17,18,31],
    [35,5,17,46,45,34,63,38,18,30],
    [34,5,17,46,44,38,60,50,18,32],
    [33,4,18,45,43,37,61,46,20,33],
    [31,2,20,41,40,32,60,29,21,32],
    [29,1,22,39,38,33,55,22,22,33],
    [30,0,23,38,40,34,54,18,20,35]
]
const BEATS := [0,0,1,2,3,3,4,5,6,7,7,8,9,10,11,11]
const DARK := Color("171421")
const EDGE := Color("ffe399")
const BRASS := Color("be7731")
const SKIN := Color("f3b37a")
const BLUE := [Color("263350"),Color("465d83"),Color("88aacc"),Color("d6e5ed")]
const JADE := [Color("183138"),Color("246256"),Color("6da286"),Color("d7dfb4")]
const RED := [Color("421e31"),Color("823627"),Color("b35d37"),Color("ebbb74")]
const ACTORS=preload("res://art/actors.gd")
static var cache := {}
var page := Image.create_empty(64,64,false,Image.FORMAT_RGBA8)

static func draw(who:String,duty:String,mirrored:bool,t:float,colour:int) -> Texture2D:
    var beat:=posmod(floori(t*7.5),BEATS.size())
    var pose:int=BEATS[beat] if duty=="drill" else posmod(int(t*3.),8)
    var key:=[who,duty,mirrored,pose,colour]
    if not cache.has(key):
        var brush:=new()
        if duty=="drill": brush._sword(pose,[BLUE,JADE,RED][colour%3])
        elif duty=="guard": brush._sentry(who,pose)
        else: brush._herbs(who,pose)
        if mirrored: brush.page.flip_x()
        cache[key]=ImageTexture.create_from_image(brush.page)
    return cache[key]

func _rect(x:int,y:int,w:int,h:int,colour:Color) -> void:
    var area:=Rect2i(x,y,w,h).intersection(Rect2i(0,0,64,64))
    if area.has_area(): page.fill_rect(area,colour)

func _stroke(a:Vector2i,b:Vector2i,size:int,colour:Color) -> void:
    var steps:=maxi(1,maxi(absi(a.x-b.x),absi(a.y-b.y)))
    var start:=-floori(size*.5)
    for i in steps+1:
        var pt:=Vector2(a).lerp(Vector2(b),float(i)/steps).round()
        _rect(int(pt.x)+start,int(pt.y)+start,size,size,colour)

func _limb(a:Vector2i,b:Vector2i,c:Vector2i,tint:Array) -> void:
    _stroke(a,b,7,DARK)
    _stroke(b,c,6,DARK)
    _stroke(a,b,5,tint[1])
    _stroke(a+Vector2i.UP*2,b+Vector2i.UP*2,1,tint[2])
    _stroke(b,c,4,tint[0])
    _stroke(b+Vector2i.UP,c+Vector2i.UP,1,tint[2])

func _hand(at:Vector2i) -> void:
    _rect(at.x-2,at.y-2,5,5,DARK)
    _rect(at.x-1,at.y-1,3,3,SKIN)
    _rect(at.x-1,at.y-1,2,1,EDGE)

func _sword(frame:int,colours:Array) -> void:
    var stance:Array=DRILL[frame]
    var x:int=stance[0]
    var dy:int=stance[1]
    var hilt:=Vector2i(stance[4],stance[5])
    var point:=Vector2i(stance[6],stance[7])
    var back:=Vector2i(stance[8],stance[9])
    var hip:=Vector2i(x,36+dy)
    for i in 2:
        var boot:=Vector2i(stance[i+2],55)
        var knee:=Vector2i(roundi(lerpf(x,boot.x,.66))+(3 if i==1 else 1),46+dy)
        _limb(hip,knee,boot,colours)
        _rect(boot.x-3,54,8,5,DARK)
        _rect(boot.x-2,55,5,2,Color("654139"))
        _rect(boot.x-2,54,4,1,Color("ba8756"))
        var skirt:=Vector2i(knee.x+(-2 if i==0 else 1),44+dy)
        _stroke(hip,skirt,8,DARK)
        _stroke(hip,skirt,6,colours[1])
        _stroke(hip+Vector2i.LEFT*2,skirt+Vector2i.LEFT*2,2,colours[2])
        _rect(skirt.x-3,skirt.y+2,6,1,colours[3])
    _limb(Vector2i(x-4,26+dy),Vector2i(x-9,28+dy),back,colours)
    _hand(back)
    _rect(x-7,23+dy,14,14,DARK)
    _rect(x-6,24+dy,12,9,colours[1])
    _rect(x-3,25+dy,7,6,colours[2])
    _stroke(Vector2i(x+3,24+dy),Vector2i(x-2,32+dy),3,colours[3])
    _rect(x-6,34+dy,12,2,Color("582f26"))
    _rect(x+1,34+dy,3,2,BRASS)
    # Keep the disciple’s face and ponytail attached to the shoulder.
    var head:=ACTORS.iso("武堂弟子",Vector2(1,1),false,false,0).get_image()
    page.blend_rect(head,Rect2i(14,1,32,22),Vector2i(x-18,1+dy))
    _limb(Vector2i(x+3,25+dy),Vector2i(x+6,30+dy),hilt,colours)
    _rect(x+1,24+dy,7,4,colours[2])
    _rect(x+2,24+dy,5,2,colours[3])
    var along:=Vector2(point-hilt).normalized()
    var normal:=Vector2(along.y,-along.x)
    var grip:=hilt-Vector2i((along*5.).round())
    var guard:=hilt+Vector2i((along*3.).round())
    var side:=Vector2i((normal*3.).round())
    _stroke(grip,point,3,DARK)
    _stroke(guard,point,2,Color("72acb5"))
    _stroke(guard+Vector2i(normal.round()),point,1,Color("e5ffff"))
    _stroke(guard-side,guard+side,3,DARK)
    _stroke(guard-side,guard+side,1,EDGE)
    _rect(grip.x-1,grip.y-1,3,3,BRASS)
    _hand(hilt)
    if frame==5 or frame==6:
        var glint:=Color("c1f7ef")
        if frame==5:
            _stroke(Vector2i(48,4),Vector2i(55,8),1,glint)
            _stroke(Vector2i(55,8),Vector2i(60,14),1,glint)
        else:
            _stroke(Vector2i(57,17),Vector2i(61,25),1,glint)
            _rect(62,27,1,7,glint)

func _sentry(who:String,frame:int) -> void:
    var looking:=frame in [3,4,5]
    var img:=ACTORS.iso(who,Vector2(1,1) if looking else Vector2.DOWN,false,false,0).get_image()
    page.blit_rect(img,Rect2i(0,0,64,64),Vector2i.ZERO)
    # Replace the old hanging sleeve before lifting the hand to the spear.
    _rect(38,31,9,9 if looking else 11,Color.TRANSPARENT)
    _rect(37,33,1,6 if looking else 8,DARK)
    var raised:=int(frame in [2,3,4,5])
    var x:=44-raised
    var y:=32-raised*3
    _stroke(Vector2i(42,57),Vector2i(x,10),3,DARK)
    _stroke(Vector2i(42,57),Vector2i(x,10),1,Color("b5622d"))
    _rect(x-2,9,5,2,BRASS)
    _rect(x-1,5,3,5,Color("8eaab4"))
    _rect(x,2,1,7,Color("e8f7ed"))
    _rect(x-1,11,4,4,Color("c32820"))
    _stroke(Vector2i(x+1,13),Vector2i(x+4+raised,17),2,Color("94211e"))
    _stroke(Vector2i(36,29),Vector2i(x-2,y),6,DARK)
    _stroke(Vector2i(36,29),Vector2i(x-2,y),4,Color("81272c"))
    _hand(Vector2i(x,y))

func _herbs(who:String,frame:int) -> void:
    var bent:=frame in [2,3,4,5]
    var img:=ACTORS.iso(who,Vector2(1,1),false,false,0).get_image()
    page.blit_rect(img,Rect2i(0,37,64,27),Vector2i(0,37))
    page.blend_rect(img,Rect2i(0,0,64,37),Vector2i(2,3) if bent else Vector2i.ZERO)
    _rect(24,38,6,6,JADE[0])
    _rect(23,40,2,4,DARK)
    _rect(26,39,1,5,JADE[1])
    var at:=Vector2i(44,37)
    _rect(37,36,15,9,DARK)
    _rect(38,37,13,7,Color("906037"))
    _rect(37,36,15,2,Color("dba251"))
    for x in [39,42,45,48]:_rect(x,38,1,5,Color("ffc570"))
    _limb(Vector2i(28,29),Vector2i(29,35),at,JADE)
    var lift: int=[6,4,0,0,0,2,6,8][frame]
    var hand:=at+Vector2i(-5,-lift)
    for i in 3:
        _stroke(hand,hand+Vector2i(i*4-3,-6+absi(i-1)*2),2,Color("9fbc44") if i==1 else Color("448239"))
    _hand(hand)

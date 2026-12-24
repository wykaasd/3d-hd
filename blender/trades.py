from pathlib import Path
exec(compile(Path(__file__).with_name("shop_parts.py").read_text(encoding="utf-8"),"shop_parts.py","exec"))

random.seed(731)
steel="748693"
silver="c4dee1"
night="273242"
coal="232029"
ruby="992433"
flame="ff4b09"
cloths=["176a78","ac3142","254476","d59045","7f4374","559584","ebc698"]

def counter(left,depth,width,tint):
    box(left,.507,depth,width,.95,1.12,walnut)
    for level,material in [(.13,brass),(.91,bronze),(.989,cedar),(1.029,gold)]:
        box(left,level,depth,width+.17,.09,1.25,material)
    for slot in range(3):
        across=left+(slot-1)*width/3.
        frame(across,.516,depth+.527,width/3-.051,.689,tint)
        for side in [-1,1]:
            box(across+side*.088,.512,depth+.67,.047,.154,.023,brass)
    box(left,.222,depth-.963,width,.439,.726,lace)

def sword(left,base,depth,scale,tint):
    for side in [-1,1]:
        face([point(left+scale*across,base+scale*high,depth+front) for across,high,front in [(0,0,0),(.114*side,.29,0),(.118*side,2.03,0),(0,2.03,.064)]],silver if side==1 else steel)
    box(left,base+scale*2.022,depth,.625*scale,.101,.173,brass)
    post(left,base+scale*2.056,depth,.604*scale,.08,tint)
    for index in range(4):
        post(left,base+scale*(2.109+index*.136),depth,.025,.089,bronze)
    post(left,base+scale*2.63,depth,.113,.116,brass)
    rope(left,base+scale*2.697,depth,(left+.2,base+scale*2.449,depth),wine)
    post(left+.2,base+scale*2.09,depth,.363*scale,.037,silk)

def billets(left,depth,base):
    for layer in range(3):
        for slot in range(4-layer):
            across=left+(slot+.5*layer-1.5)*.273
            box(across,base+layer*.165+.08,depth,.257,.157,random.uniform(.61,.79),random.choice([tile,ridge,steel]))

def hearth(left,depth):
    for row in range(10):
        for index in range(6):
            if row in range(2,6) and index in range(1,5): continue
            across=left+(index-2.5)*.53
            box(across,.17+row*.336,depth,.521,.322,1.688,random.choice(["514650","4b4242","403743","473943"]))
    for level in [.48,2.13,3.23]:
        box(left,level,depth,3.339,.17,1.819,coal)
        box(left,level+.083,depth,3.335,.042,1.83,bronze)
    for step in range(5):
        box(left,3.43+step*.18,depth,3.194-step*.46,.18,1.627-step*.132,tile)
    box(left,4.57,depth,1.166,.66,.95,coal)
    box(left,1.33,depth-.23,2.159,1.35,.123,coal)
    box(left,.654,depth+.57,2.038,.119,.843,flame)
    for lump in range(48):
        post(left+random.uniform(-.904,.904),.679,depth+random.uniform(.345,.956),random.uniform(.07,.236),.105,random.choice([flame,"ffaf18",coal,"b3200d"]))
    for index in range(21):
        across=left+(index-10)*.091
        level=random.uniform(1.097,1.825)
        beam(point(across,.823,depth+.629),point(across+random.uniform(-.188,.188),level,depth+.454),.152,flame,6,.012)
        beam(point(across,.82,depth+.814),point(across-.09,level*.796,depth+.698),.114,"ffaf18",7,.011)
    for index in range(8):
        across=left+(index-3.5)*.28
        box(across,.909,depth+.945,.041,.72,.05,coal)
    box(left,.993,depth+.945,2.336,.057,.054,coal)

shell("Forge")
for left in [-.421,3.733]:
    frame(left,2.27,-3.878,3.884,3.36,night)
    for level in [1.11,2.64]:
        box(left,level,-3.695,3.64,.131,.174,bronze)
    for slot in range(5):
        sword(left+(slot-2)*.695,.677,-3.522,.991 if slot%2==0 else .859,cloths[slot])
frame(.36,4.214,-3.565,3.16,.981,coal)
for side in [-1,1]:
    lantern(.36+1.866*side,3.743,-3.22,.719)
section="ForgeFloor"
for row in range(12):
    for col in range(13):
        box((col-6)*.936,.013,(row-5.5)*.672,.92,.025,.659,random.choice(["42414c","4d4b51","48444a","494249"]))
hearth(-4.133,-2.81)
counter(1.11,-1.474,4.12,night)
billets(2.379,-1.44,1.074)
books(.084,1.08,-1.373,2)
candle(1.28,1.081,-1.557)
for left,depth in [(-3.271,.461)]:
    post(left,.034,depth,.689,.649,cedar)
    for level in [.139,.569]: post(left,level,depth,.091,.667,coal)
    for level,width,span,tint in [(.794,1.19,.823,tile),(.968,.743,.647,night),(1.142,1.193,.78,tile),(1.294,1.562,.849,steel)]:
        box(left,level,depth,width,.185,span,tint)
    beam(point(left-.737,1.233,depth),point(left-1.391,1.367,depth),.222,steel,8,.021)
    rope(left+.273,1.512,depth-.204,(left+.81,1.459,depth+.446),cedar,.069)
    box(left+.268,1.561,depth-.19,.524,.32,.286,night)
for across in [4.072,5.276]:
    post(across,.04,-1.945,1.06,.478,cedar)
    for level in [.217,.968]:post(across,level,-1.945,.104,.495,coal)
    for shift in [-.26,0,.26]: sword(across+shift,.607,-1.92,.697,walnut)
for index in range(5):
    post(-4.99+index*.123,.037,1.818,.112,.109,coal)
for depth in [2.39,2.871]:
    for tier in [.21,.563]:
        rope(-3.156,tier,depth,(-3.128,tier,depth),bronze,.132)
table(4.23,.757,2.36,1.223)
billets(4.654,.814,1.016)
for index in range(4):
    rope(3.387+index*.118,1.072,.221,(3.617+index*.12,1.067,1.262),steel,.049)
for index in range(3):
    depth=2.215+index*.39
    for tier in range(2):
        rope(-5.239,.224+tier*.353,depth,(-3.17,.224+tier*.353,depth),cedar,.195)

def robe(left,depth,tint,edge):
    post(left,.046,depth,.122,.605,walnut)
    post(left,.157,depth,2.643,.082,bronze)
    rope(left-1.15,2.72,depth,(left+1.15,2.72,depth),brass,.047)
    for side in [-1,1]:
        def piece(coords,offset,color):
            face([point(left+side*across,level,depth+offset) for across,level in coords],color)
        piece([(0,.376),(.76,.376),(.426,1.624),(0,1.624)],.14,tint)
        piece([(0,.432),(.738,.432),(.716,.513),(0,.513)],.165,edge)
        for pleat in range(1,4):
            piece([(.169*pleat,.517),(.169*pleat+.053,.517),(.085*pleat,1.54)],.18,edge)
        piece([(0,1.49),(.42,1.49),(.507,2.121),(.971,1.341),(1.376,1.657),(.619,2.701),(.187,2.808),(0,2.769)],.21,tint)
        piece([(.971,1.341),(1.376,1.657),(1.295,1.769),(.894,1.464)],.237,edge)
        if side==1:
            piece([(.154,2.808),(.289,2.78),(-.311,1.796),(-.409,1.853)],.271,ivory)
        else:
            piece([(.154,2.808),(.289,2.78),(-.043,2.253),(-.073,2.419)],.247,ivory)
        piece([(0,1.756),(.385,1.756),(.401,1.98),(0,2.034)],.209,tint)
        piece([(.38,2.62),(.44,2.54),(.38,2.46),(.32,2.54)],.241,brass)
    for level,color in [(1.558,edge),(1.657,brass),(1.747,walnut)]:
        box(left,level,depth+.184,1.006,.097,.311,color)
    box(left,1.665,depth+.355,.21,.209,.064,brass)
    rope(left+.138,1.659,depth+.373,(left+.256,.913,depth+.381),brass,.018)
    post(left+.26,.786,depth+.381,.201,.048,edge)

def bolt(left,base,depth,tint):
    rope(left,base,depth-.437,(left,base,depth+.412),tint,.153)
    rope(left,base,depth+.411,(left,base,depth+.446),paper,.088)
    rope(left,base,depth+.446,(left,base,depth+.452),ink,.037)

shell("Silk")
for side in [-1,1]:
    for slot in range(6):
        across=side*(1.219+.816*slot)
        tint=cloths[(slot+3*side)%7]
        box(across,2.407,-3.84,.801,3.72,.18,tint)
        for shift in [-.329,.329]:
            box(across+shift,2.412,-3.74,.022,3.69,.023,brass)
        for level in [1.195,1.473,3.17]:
            face([point(across+.164*cos(index*pi*.5),level+.233*sin(index*pi*.5),-3.718) for index in range(4)],gold)
    swags(.038*side,5.96*side,4.719,-3.22,"933859")
    lantern(1.79*side,3.214,-2.718,.792)
    lantern(4.929*side,3.264,-2.67,.842)
frame(0,3.62,-3.094,3.078,1.038,"5b2443")
section="SilkFloor"
runner(0,1.465,3.754,4.338,"742653")
counter(0,-1.578,3.893,"81365b")
for index in range(6):
    bolt(-1.423+index*.315,1.239,-1.588,cloths[index])
books(1.189,1.083,-1.567,3)
for side in [-1,1]:
    box(side*3.94,.135,-1.831,3.263,.27,2.214,walnut)
    box(side*3.94,.286,-1.831,3.29,.044,2.23,brass)
    robe(side*3.943,-1.711,cloths[0 if side==-1 else 1],gold)
    table(side*4.319,1.442,2.388,1.342)
    for slot in range(7):
        bolt(side*(3.356+slot*.319),1.168,1.42,cloths[slot])
        if slot<6:bolt(side*(3.52+slot*.319),1.444,1.419,cloths[6-slot])
    for index in range(5):
        box(side*(3.412+.476*index),.717,2.094,.427,.612,.035,cloths[5-index])
        box(side*(3.412+.476*index),.469,2.118,.411,.034,.024,gold)

shell("Feast")
moon(0)
for side in [-1,1]:
    frame(side*3.927,2.57,-3.87,3.86,3.024,wine)
    for level in [1.189,2.113,3.036]:
        box(side*3.934,level,-3.389,3.637,.126,.842,walnut)
        for index in range(5):
            jar(side*(2.562+.684*index),level+.068,-3.37,.88)
    swags(.13*side,5.966*side,4.91,-2.942,wine)
    for index in range(3):
        lantern(side*(1.749+1.63*index),3.543-index%2*.247,-2.64,.92)
frame(0,4.24,-2.818,3.084,.941,wine)
section="FeastFloor"
counter(0,-1.846,4.32,red)
for side in [-1,1]:
    table(4.072*side,-1.91,2.986,1.272)
    dinner(3.216*side,1.344)
    for spot in [-1.16,1.16]: candle(4.072*side+spot,1.,-1.91)
    post(side*1.539,1.082,-1.862,.104,.389,ivory)
    for index in range(8):
        post(side*1.539+.221*cos(index*pi/4),1.191,-1.862+.221*sin(index*pi/4),.146,.107,random.choice(["e79d34","97b828","bc3a18"]))
for tier in range(3):
    post(-4.071,1.+tier*.238,-1.902,.227,.738,bronze)
    post(-4.071,1.173+tier*.238,-1.902,.044,.757,gold)
post(-4.071,1.703,-1.902,.019,.679,lace)
for slot in range(7):
    angle=slot*2.399
    radius=.21*(slot**.5)
    across=-4.071+cos(angle)*radius
    front=-1.902+sin(angle)*radius
    post(across,1.709,front,.128,.184,ivory)
    beam(point(across,1.837,front),point(across,1.956,front),.18,paper,10,.069)
for across in [3.624,4.503]:
    jar(across,1.011,-1.957,1.293)
books(.498,1.079,-1.659,2)
for across in [-1.591,1.591]:
    box(across,.026,1.337,.056,.019,5.386,bronze)
    for index in range(8):
        box(across,.039,-.997+index*.647,.127,.024,.142,gold)
export_rooms("trades")

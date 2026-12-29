"""A family of recognisable street frontages. Preserve lot widths and thresholds."""
from towncraft import *

# Roof profile, ground floor lattice, roof colour, accent, facade, shopfront,
# balcony shape. Entrances stay centred at the old interaction coordinates.
HOUSES={
'Post':('saddle',1,'415361','a43b2d','eed3a9','inn','none'),
'Reed':('split',3,'9c773c','608050','e1c598','basket','none'),
'Loom':('horse',0,'435074','834865','e8c7ab','fabric','none'),
'Garden':('gable',2,'4b5964','526e6b','eedec2','plants','none'),
'River':('wing',1,'526267','367a78','d8c8a1','fish','none'),
'Theatre':('crown',2,'4c414e','ae3824','dfc193','stage','none'),
'Wine':('saddle',0,'373f56','a93426','e8be91','wine','open'),
'Scroll':('horse',3,'495266','484d60','ede1cb','books','boxed'),
'Forge':('split',1,'3c404c','8b4830','b2987d','metal','hoist'),
'Pottery':('wing',2,'3b576a','825037','d6c4aa','pots','landing'),
'Academy':('crown',0,'3e535d','295b59','e9debd','scrolls','school'),
'Tea':('lantern',2,'324e5b','38736a','ecd6ae','tea','open'),
'Herbs':('wing',2,'30435e','245557','e3d0a8','medicine','dispensary'),
'Silk':('saddle',1,'3e405d','985567','f4d3b9','fabric','draped'),
'Guild':('crown',0,'345061','8b392a','d6c8b2','merchants','school'),
'Overlook':('lantern',1,'42646a','9a5140','efd1a1','tea','landing'),
'Books':('horse',3,'374652','3c6272','e8dec9','books','library'),
'Court':('gable',2,'4f626b','546356','ebe4c6','garden','boxed'),
'Jewels':('lantern',0,'483751','93415d','f0c491','jewels','none'),
'Home':('horse',2,'3f5356','407666','d7ccbb','plants','none'),
'Warehouse':('split',1,'565057','83502e','d9b386','cargo','none'),
'Brew':('saddle',3,'443944','924136','deba9b','wine','none')
}

def stepped(g,w,eave,base,tone):
    # White stepped gables: the top, segment ends, laps and dark coping
    # stones are visible above the rear roof as well as the street face.
    for s in [-1,1]:
        for row in range(-2,3):
            h=eave+2.083-.538*abs(row)
            p=P(s*(w*.5+.164),base,(row*1.296)-.131)
            g.plank(p+Y*((h-base)*.5),(.279,h-base,1.32),'Chalk',tone)
            g.plank(p+Y*(h-base-.168),(.298,.061,1.349),'Lacquer',WALNUT)
            g.plank(p+Y*(h-base+.013),(.359,.167,1.394),'Tile',SLATE)
            for i in range(6):
                c=p+P(0,h-base+.095,(i-2.5)*.229)
                g.rod(c-X*.198,c+X*.198,.052,'Tile','61717b',6)
            if row==0:
                g.plank(p+Y*(h-base+.164),(.414,.083,1.514),'Shale',INK)
                for sign in [-1,1]:
                    q=p+Y*(h-base+.156)+Z*sign*.697
                    g.beam(q,q+Z*.116*sign+Y*.154,.119,.152,'Tile',INK)

def shutters(g,c,d,w,h,accent):
    # Side rooms, where roof end-walls would otherwise be blank.
    g.plank(c,(.097,h,w),'Paper','b59874')
    for s in [-1,1]:
        g.plank(c+Y*s*h*.516,(.17,.11,w+.17),'Teak',WALNUT)
        g.plank(c+Z*s*w*.517,(.151,h+.089,.11),'Teak',WALNUT)
    for i in range(5):g.plank(c+Z*(i-2)*w*.172,(.146,h,.039),'Lacquer',accent)
    g.plank(c+X*d*.089,(.044,.07,w+.041),'Teak',WALNUT)

def frame_body(g,w,h,storeys,cut,tone,accent,job):
    depth=5.247;center=P(0,0,-.241)
    front=center.z+depth*.5
    half=w*.5
    rich=job in ['wine','stage','inn','merchants','jewels']
    stone=GRANITE if job not in ['metal','cargo'] else '756656'
    beam=WINE if rich else CEDAR
    # Footing matches the collision line. A raised entry does not cross it.
    g.plank(P(0,-.032,-.084),(w+.441,.47,5.744),'Ashlar',stone,fade=.25)
    g.plank(P(0,.226,-.083),(w+.454,.103,5.751),'Teak',WALNUT)
    g.plank(P(0,.138,2.898),(1.96,.153,.255),'Slab',MORTAR)
    g.plank(P(0,.253,2.678),(1.778,.131,.294),'Teak',OAK)
    for level in range(storeys):
        o=center+Y*h*level
        side_width=w
        if level and cut=='split':
            side_width=w*.737
            o-=X*(w*.127)
        panel='Chalk' if job not in ['metal','cargo'] or level else 'Teak'
        g.plank(o+Y*(h*.5),(side_width,h,depth),panel,tone if panel=='Chalk' else '89563c',fade=.24)
        for high,width,shade in [(.32,.137,WALNUT),(.785,.081,beam),(h-.43,.106,accent),(h-.073,.186,beam)]:
            g.plank(o+Y*high,(side_width+.12,width,depth+.122),'Lacquer',shade)
        for s in [-1,1]:
            c=o+X*s*side_width*.496
            for t in [-1,0,1]:
                g.plank(c+Z*t*depth*.498+Y*(h*.5),(.142,h+.06,.161),'Teak',WALNUT)
            for z in [-1.233,1.188]:
                shutters(g,c+Z*z+Y*(h*.493)+X*s*.037,s,1.328,1.056,accent)
            # Rear elevation has its own service window and opposing beams.
            p=o+P(s*side_width*.277,1.53,-depth*.5-.059)
            g.plank(p,(1.426,1.193,.037),'Paper','beb08b')
            for j in range(-3,4):g.plank(p+X*(j*.218)-Z*.067,(.051,1.154,.051),'Teak',CEDAR)
            for j in [-1,1]:g.plank(p+Y*(j*.591)-Z*.061,(1.608,.091,.121),'Teak',WALNUT)
    # Deep-set shop entrance and vertical beams.
    g.plank(P(0,1.349,front+.031),(2.027,2.141,.113),'Teak',DEEP)
    if job in ['plants','garden','cargo','books','scrolls','jewels']:
        door(g,P(0,.267,front+.068),1.811,1.846,beam)
    else:
        g.plank(P(0,1.103,front+.119),(1.503,1.72,.051),'Lacquer','2b2630')
        g.plank(P(0,1.32,front+.143),(.973,1.379,.051),'Teak','492f31')
        for side in [-1,1]:
            p=P(side*.778,1.174,front+.304)
            g.plank(p,(.388,1.821,.12),'Lacquer',beam,basis(-side*.806))
            for k in [-1,1]:
                g.plank(p+Y*.593*k,(.437,.065,.14),'Teak',WALNUT,basis(-side*.806))
        if job in ['inn','fabric','medicine','tea','wine']:
            cloth(g,P(0,2.139,front+.589),1.648,.343,.052,accent,FLAX,4)
    for s in [-1,1]:
        p=P(s*(half-.186),.259,2.823)
        post(g,p,2.864,.132,beam,stone)
        corner_brace(g,p+Y*2.058,-s,accent)
        g.plank(P(s*1.054,1.472,front+.077),(.197,2.51,.212),'Teak',beam)
        g.plank(P(s*1.054,1.617,front+.197),(.101,1.31,.042),'Lacquer',accent)
        g.beam(P(s*(half-.181),2.767,2.822),P(s*(half-.129),3.148,3.651),.117,.184,'Teak',WALNUT)
        j=P(s*(half*.562+.411),1.516,front+.097)
        size=(half-1.69)*.86
        style=HOUSES[cut_name(g.name)][1]
        screen(g,j,size,1.08,style,WALNUT,CREAM if rich else 'ffeab2')
        g.plank(j-Y*.803,(size+.215,.362,.098),'Teak',beam)
        g.plank(j-Y*.815+Z*.085,(size-.089,.201,.028),'Lacquer',accent)
    g.plank(P(0,3.033,2.944),(w+.302,.171,.261),'Lacquer',accent)
    for i in range(-3,4):
        q=P(i*w*.139,3.082,2.916)
        bracket(g,q,.782 if i%2 else .621,beam if i%2 else accent)
        g.plank(q+P(0,-.024,.299),(.145,.127,.424),'Teak',CEDAR)
    # Proportion the plaque to accept four characters, using exactly the
    # same local Label3D centre as the original shops.
    plaque(g,P(0,2.62,3.872),2.507,.749,DEEP,BRASS)
    for s in [-1,1]:
        g.beam(P(s*.912,2.841,3.774),P(s*.912,3.174,3.227),.086,.107,'Teak',WALNUT)
    return front

def cut_name(key):return key[6:]

def veranda(g,w,h,cut,accent,style,rack,tone):
    # Upper-level infill has three depths. The side room steps back from
    # the balcony, leaving a work gallery in front of the dispensary.
    short=cut=='split'
    half=w*(.368 if short else .5)
    o=P(-w*.127 if short else 0.,h,2.465)
    posts=4 if short or rack in ['boxed','open','hoist'] else 6
    infill=2 if short else 3 if rack in ['library','landing','open'] else 4
    pitch=half*1.862/infill
    for k in range(infill):
        p=o+P((k-(infill-1)*.5)*pitch,1.491,.043)
        screen(g,p,pitch-.311,1.471,style if k%2==1 else (style+1)%4,WALNUT,'ffcd78' if rack in ['open','landing'] else 'dfdab3')
        g.plank(p-Y*.855,(pitch,.18,.144),'Lacquer',accent)
    depth=3.312 if rack in ['open','school','draped'] else 2.833
    extent=half*.942
    for i in range(posts):
        t=i/(posts-1)
        x=extent*(t*2-1)
        p=o+P(x,0.,depth-o.z)
        g.plank(p+Y*h*.477,(.132,h*.991,.148),'Teak',WALNUT)
        bracket(g,p+Y*(h-.041),.977,accent)
        if i in [0,posts-1]:
            g.beam(p+Y*(h-.78),p+Y*(h-.108)+Z*.406,.091,.118,'Lacquer',accent)
        g.plank(p+Y*.226,(.148,.108,.189),'Bronze',BRASS)
    g.plank(o+P(0,h-.206,depth-o.z),(half*2.07,.142,.217),'Teak',WALNUT)
    g.plank(o+P(0,h-.066,depth-o.z),(half*2.12,.088,.233),'Lacquer',accent)
    for sign in [-1,1]:
        q=o+P(sign*extent,.12,depth-o.z)
        if rack in ['boxed','library','hoist']:
            g.plank(q+P(-sign*.431,.667,.049),(.726,1.534,.108),'Teak',CEDAR)
            for i in range(6):
                g.plank(q+P(-sign*.431,.193+i*.196,.112),(.697,.068,.057),'Lacquer',accent)
        else:
            balustrade(g,q,q-Z*(depth-2.18),.731,4,accent)
    g.plank(o+P(0,-.036,.298),(half*2.095,.236,1.364),'Teak',OAK)
    if rack in ['open','school','landing']:
        a=o+P(-extent,.018,depth-o.z+.064);b=a+X*extent*2
        guard(g,a,b,1,6,.783)
    elif rack in ['boxed','hoist','library']:
        for s in [-1,1]:
            p=o+P(s*extent*.59,.482,.489)
            g.plank(p,(half*.782,.854,.196),'Lacquer',WALNUT)
            g.plank(p+Z*.117,(half*.697,.726,.032),'Teak',OAK)
            if rack=='library':paper_scrolls(g,p+Y*.473,9)
        balustrade(g,o+P(-extent*.26,.047,.531),o+P(extent*.26,.047,.531),.853,6,JADE)
    else:
        g.plank(o+P(0,.273,.522),(half*1.991,.479,.209),'Lacquer',accent)
        g.plank(o+P(0,.479,.546),(half*2.041,.064,.22),'Bronze',BRASS)
    if rack=='draped':
        for i,hue in enumerate(['935991','468c8d','e5bf72','ad5239','5e588a']):
            p=o+P((i-2)*half*.369,2.836,.914)
            cloth(g,p,half*.33,1.32+.297*sin(i*1.83),.167,hue,FLAX,2)
    if rack in ['dispensary','school']:
        cloth(g,o+P(0,2.721,.762),extent*2.04,1.087 if rack=='dispensary' else .538,.071,accent,GOLD,7,True)
    if rack in ['dispensary','open','landing','draped']:
        for s in [-1,1]:bloom_box(g,o+P(s*extent*.558,.766,.959),1.328,'e69063' if s<0 else 'd96b98')
    if rack=='open':
        for i in range(7):
            p=o+P((i-3)*extent*.285,2.875,.962)
            hanging(g,p,.577+.162*sin(i*pi/6),.83,'f85b2c' if i%2 else 'ffa242')
    if rack=='hoist':
        p=o+P(half+.096,.331,-.47)
        g.plank(p+Y*.713,(.18,1.623,.18),'Teak',WALNUT)
        g.beam(p+Y*1.393,p+P(1.92,1.818,0),.142,.179,'Teak',CEDAR)
        g.beam(p+Y*.379,p+P(1.541,1.704,0),.127,.139,'Teak',OAK)
        line(g,p+P(1.877,1.799,0),p+P(1.861,-.028,0),.123,.022,'Bronze',SLATE)
        g.rod(p+P(1.83,1.819,-.099),p+P(1.83,1.819,.101),.193,'Bronze',BRASS,12)

def cover(g,w,h,tall,cut,tile,accent,job):
    eave=(2 if tall else 1)*h+.097
    peak=1.297 if cut=='horse' else 1.612
    if tall:
        # Shallow front awning below the balustrade, not a duplicate upper roof.
        for i in range(4):
            a,b=i/4,(i+1)/4
            def coverpt(t,s):return P(s*(w*.5+.451),h+.045+.269*(1.-t)**1.37,2.27+t*1.608)
            g.face([coverpt(a,1),coverpt(a,-1),coverpt(b,-1),coverpt(b,1)],'Tile',tile,Y+Z*.186,X)
        for j in range(round(w/.223)+1):
            x=(j/round(w/.223)-.5)*(w+.877)
            p=P(x,h+.314,2.273);q=P(x,h+.039,3.886)
            g.rod(p,q,.057,'Tile',vary(tile,1.332),6,.068)
            disk(g,q,.059,GRANITE,'Slate',8)
        g.plank(P(0,h-.069,3.854),(w+.997,.174,.209),'Lacquer',WALNUT)
        g.plank(P(0,h+.002,3.966),(w+1.02,.035,.039),'Bronze',BRASS)
    if cut in ['split','wing']:
        x=-w*.127 if cut=='split' else 0.
        span=w*.744 if cut=='split' else w-.051
        p=P(x,0.,-.15)
        roof(g,p,span+1.046,6.817,eave,peak,tile,accent,.372,.101,.294,1)
        gable(g,p,span,5.221,eave-.135,eave+peak,'dfcfa8')
        if cut=='split':
            second=P(w*.359,0,-.189)
            roof(g,second,w*.287+1.167,6.494,h+.091,1.178,vary(tile,1.48),CEDAR,.33,.082,.233,1,job in ['basket','cargo'])
            gable(g,second,w*.286,5.175,h-.086,h+1.178,'d0b48f')
        else:
            # Set one raised canopy against the upper wing.
            q=P(-w*.197 if job=='medicine' else w*.161,0,1.724)
            cap(g,q,w*.422,3.663,eave+.102,1.511,vary(tile,1.31),.346,accent,1,True,False)
    elif cut=='crown':
        cap(g,P(0,0,.097),w+1.181,7.164,eave-.04,1.53,tile,.612,accent,1)
        cap(g,P(0,0,.097),w*.542,3.87,eave+1.083,1.054,tile,.38,accent,1)
    elif cut=='horse':
        roof(g,P(0,0,-.15),w+.263,6.625,eave,peak,tile,accent,.187,.017,.316,1,False,False)
        stepped(g,w,eave,0.,'eddfba')
    else:
        roof(g,P(0,0,-.023),w+1.227,7.075,eave,peak,tile,accent,.536,.104,.293,1)
        gable(g,P(0,0,-.182),w-.047,5.148,eave-.094,eave+peak,'e2d3ab')
        if cut=='saddle':
            roof(g,P(.027,0,2.673),w*.438,2.574,eave+.073,.954,vary(tile,1.046),accent,.304,.108,.203,1)
        if cut=='lantern':
            # Octagonal skylight breaks the ridge above the high tea room.
            p=P(-w*.167,0,-.242)
            g.rod(p+Y*(eave+.904),p+Y*(eave+1.929),.924,'Lacquer',WALNUT,8,.877,turn=pi/8)
            for i in range(8):
                v=ring(i*tau/8);center=p+v*.871+Y*(eave+1.63)
                g.plank(center,(.489,.397,.054),'Window',CREAM,basis(i*tau/8-pi/2))
                g.plank(center+v*.053,(.044,.408,.039),'Teak',DEEP,basis(i*tau/8-pi/2))
            cap(g,p,2.59,2.67,eave+1.943,.872,SLATE,.282,JADE,1)
    if job in ['inn','wine','metal','pots','tea']:
        k=eave+1.733 if job!='metal' else eave+2.124
        flue(g,P(w*(-.334 if job=='metal' else .334),k,-1.37),eave-.36,.628 if job in ['metal','pots'] else .438)

def fittings(g,w,front,accent,job):
    # Countertop clutter is placed behind z=3.05. Only the lanterns and the
    # sign boards project over the lane. No solids are installed at runtime.
    r=w*.249+.39
    for sign in [-1,1]:
        p=P(sign*r,.28,2.611)
        if job in ['plants','garden','scrolls','stage']:
            trough(g,p,1.283)
            bloom_box(g,p+Y*.492,1.102,'e38c6c')
        elif job in ['wine','inn','tea']:
            for i in range(3):
                q=p+X*(i-1)*.452
                size=.221-.04*abs(i-1)
                jar(g,q,size,.548 if i==1 else .41,['836048','785442','506d6a'][i])
                if job=='wine':
                    height=.554 if i==1 else .418
                    g.rod(q+Y*height,q+Y*(height+.068),size*.677,'Silk','c54832',9,size*.521)
                    g.plank(q+P(0,height*.543,size*.983),(.146,.162,.023),'Paper','e6c68d')
        elif job in ['books','medicine','jewels']:
            register(g,p,1.49,.606,.569,WALNUT if job=='medicine' else OAK,True)
            if job=='books':
                stacks(g,p+P(-.396,.647,-.046),5,True)
                paper_scrolls(g,p+P(.314,.667,.021),5)
            elif job=='jewels':
                for i in range(5):
                    q=p+P(.293*(i-2),.656,.037)
                    g.rod(q,q+Y*.064,.118,'Porcelain',JADE,9)
                    disk(g,q+Y*.122,.072,GOLD,'Bronze',9)
            else:
                basket(g,p+P(-.382,.66,0),.209,.164,FLAX,True)
                for i in range(3):jar(g,p+P(.062+i*.189,.648,.048),.089,.167+i*.029,'789992')
        elif job=='fabric':
            g.plank(p+Y*.294,(1.406,.588,.444),'Teak',WALNUT)
            stacks(g,p+P(.328,.593,0),4,False)
            for i in range(3):
                q=p+P(-.514+i*.174,.604,0)
                g.rod(q,q+Y*(.478+.126*sin(i*2.461)),.083,'Silk',['b9634b','638e86','e8b250'][i],7)
                g.rod(q+Y*.092,q+Y*.124,.086,'Silk',CREAM,7)
        elif job=='metal':
            if sign==1:
                g.rod(p,p+Y*.42,.281,'Teak',DEEP,8)
                g.plank(p+Y*.531,(.59,.223,.299),'Bronze',INK)
                g.plank(p+Y*.673,(.824,.096,.311),'Bronze',GRANITE)
                g.rod(p+P(-.361,.683,0),p+P(-.581,.72,0),.093,'Bronze',GRANITE,7,.019)
            else:
                for i in range(4):
                    v=p+X*((i-1.5)*.227)
                    g.beam(v,v+Y*1.102,.059,.124,'Bronze',SLATE,Z)
                    g.plank(v+Y*.952,(.201,.042,.087),'Bronze',BRASS)
                    g.rod(v+Y*.986,v+Y*1.321,.043,'Lacquer',WINE,7)
                g.plank(p+P(0,.534,.079),(1.016,.091,.081),'Teak',OAK)
        elif job in ['cargo','merchants']:
            for k in range(2 if sign<0 else 3):
                q=p+P((k%2-.5)*.703,.263+(k//2)*.558,0)
                g.plank(q,(.647,.523,.556),'Teak',OAK)
                for s in [-1,1]:
                    g.plank(q+X*.228*s,(.048,.537,.588),'Woven',FLAX)
                    g.plank(q+Y*.178*s,(.676,.054,.584),'Teak',CEDAR)
        elif job in ['fish','basket']:
            for i in range(2):
                q=p+X*(i-.5)*.439
                basket(g,q,.213,.343 if i else .454,FLAX,False)
                if i:
                    for j in range(6):
                        c=q+ring(tau*j/6)*.1
                        t=c+Y*g.rng.uniform(.954,1.771)+X*g.rng.uniform(-.213,.16)
                        g.rod(c,t,.029,'Reed','869552',6,.019)
        elif job=='pots':
            for i in range(3):
                q=p+X*(i-1)*.43
                jar(g,q,.211,g.rng.uniform(.372,.739),['738ea1','718e8a','b35942'][i])
        z=2.919 if job in ['inn','garden','metal'] else 2.74
        q=P(sign*(w*.5-.662),3.041,z)
        if job not in ['metal','cargo','basket']:
            hue='ff692d' if job in ['fabric','wine','inn','stage'] else 'ffbf65'
            hanging(g,q,.603,1.158 if job in ['wine','stage'] else .961,hue,job in ['books','scrolls','medicine'])
        if job in ['tea','stage','jewels','inn','fish','medicine','fabric']:
            cloth(g,P(sign*r,2.573,2.61),min(1.842,w*.213),.382,.195,accent,FLAX,3,job in ['stage','medicine'])
        if job=='wine':
            for j in range(3):
                q=P(sign*(w*.5-.892),3.124,2.847)-X*sign*(j+1)*.532
                hanging(g,q,.337+.094*j,.817,'ed522e')
    if job=='stage':
        for s in [-1,1]:
            g.rod(P(s*.728,.291,2.536),P(s*.729,.778,2.536),.226,'Lacquer',CINNABAR,12)
            g.rod(P(s*.728,.781,2.536),P(s*.728,.819,2.536),.234,'Woven',LIME,12)

def shop(row,width,origin):
    key=row['model'];style=row['style'];family=cut_name(key)
    g=Part(key,origin,folder=['01 · 入市人家','02 · 酒坊商楼','03 · 木阁书斋','04 · 仓街小店'][style])
    cut,lattice,tile,accent,tone,job,rack=HOUSES[family]
    levels=2 if style in [1,2] else 1
    height=3.22
    front=frame_body(g,width,height,levels,cut,tone,accent,job)
    if levels==2:veranda(g,width,height,cut,accent,lattice,rack,tone)
    cover(g,width,height,levels==2,cut,tile,accent,job)
    fittings(g,width,front,accent,job)
    from counters import counters
    counters(key,width,origin,job,accent)

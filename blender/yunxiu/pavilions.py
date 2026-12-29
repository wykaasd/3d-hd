"""Individual roof curves, window frames, light fittings and timber connections."""
from joinery import *

OAK='a46746'; WALNUT='714134'; DEEP='482c30'; EBONY='362432'
CINNABAR='b54a35'; WINE='8b342c'; JADE='467378'; VERDIGRIS='306367'
GOLD='dfa254'; BRASS='be8448'; CREAM='ffdc96'; LIME='fee7c0'
CLAY='c09373'; MORTAR='ad9d86'; GRANITE='888693'; SLATE='545569'; INK='364053'
TEA='be7350'; CEDAR='8e5239'; FLAX='ddaf72'; MOSS='758453'

def post(g,p,end,r=.105,wood=CEDAR,foot=GRANITE,collar=True):
    g.plank(p+Y*.076,(r*3.08,.152,r*3.07),'Fieldstone',foot)
    g.rod(p+Y*.13,p+Y*.245,r*1.5,'Slab',foot,8,r*1.21,turn=pi/8)
    g.rod(p+Y*.226,p+Y*end,r,'Lacquer',wood,10,r*.945)
    if collar:
        for h,k,width in ((.244,BRASS,.038),(.293,DEEP,.049),(end-.14,DEEP,.077),(end-.22,GOLD,.028)):
            g.rod(p+Y*h,p+Y*(h+width),r*1.14,'Bronze' if k in (BRASS,GOLD) else 'Teak',k,10)
def bracket(g,c,scale=1.,color=CEDAR):
    def box(x,y,z,w,h,d,col):
        g.plank(c+P(x,y,z)*scale,(w*scale,h*scale,d*scale),'Lacquer',col,fade=.23)
    box(0,-.19,0,.31,.126,.31,DEEP)
    box(0,-.104,0,.51,.102,.19,color)
    box(0,.003,.0,.188,.131,.54,JADE)
    for s in (-1,1):
        box(s*.213,-.044,0,.132,.14,.215,JADE)
        box(0,.085,s*.233,.218,.119,.157,color)
        box(s*.361,.069,0,.117,.115,.155,color)
    box(0,.027,0,.78,.096,.131,color)
    box(0,.143,0,.87,.082,.187,DEEP)
    box(0,.063,.089,.15,.073,.042,GOLD)
def lantern(g,c,s=1.,hue='ff7035',box=False,tassel=True):
    # Centroid marks the actual light source.
    if box:
        g.plank(c,(.262*s,.378*s,.255*s),'SilkLamp',hue)
        for a in (-1,1):
            for b in (-1,1):
                g.plank(c+P(.126*a,0,.124*b)*s,(.029*s,.4*s,.03*s),'Teak',WALNUT)
        for d in (-1,1):
            g.plank(c+Y*.19*s*d,(.319*s,.051*s,.31*s),'Lacquer',DEEP)
            g.plank(c+Y*.142*s*d,(.287*s,.022*s,.28*s),'Bronze',GOLD)
    else:
        sections=((- .213,.097),(-.17,.132),(-.08,.171),(.073,.171),(.177,.13),(.212,.09))
        g.lathe(c,[(h*s,r*s)for h,r in sections],'SilkLamp',hue,12)
        for j in range(8):
            v=ring(j*pi/4)
            for (y,r),(h,t) in zip(sections,sections[1:]):
                g.beam(c+(v*r+Y*y)*s,c+(v*t+Y*h)*s,.009*s,.009*s,'Silk','c64a21')
        for sign in (-1,1):
            g.rod(c+Y*sign*.195*s,c+Y*sign*.246*s,.105*s,'Bronze',DEEP,10,.084*s)
            g.rod(c+Y*sign*.18*s,c+Y*sign*.202*s,.126*s,'Bronze',GOLD,10,.105*s)
    if tassel:
        g.rod(c-Y*.203*s,c-Y*.301*s,.014*s,'Silk',GOLD,6)
        g.rod(c-Y*.291*s,c-Y*.33*s,.042*s,'Bronze',GOLD,6)
        g.rod(c-Y*.326*s,c-Y*.493*s,.018*s,'Silk',CINNABAR,6,.042*s)
def roof(g,origin,width,depth,eave,rise,hue=SLATE,lacquer=CEDAR,flare=.49,hip=.05,
         rolls=.205,fine=2,straw=False,finial=True):
    # Upturned wings are part of the load-bearing profile. Underside, rafters,
    # scalloped drip tiles, fascia, overlaps and a weather cap follow that curve.
    half=width/2;reach=depth/2
    div=max(6,round(width/rolls)); rings=7 if fine>1 else 5
    tiles='Reed' if straw else 'Tile'
    thick=min(.168,.072+width*.012)
    def sample(x,t,side):
        outer=abs(x)**3.8
        span=half-hip*(1.-t)
        y=eave+rise*(1.-t)**1.57+flare*outer*(.27+.76*t**2.65)
        return origin+P(x*span,y,side*(t*reach+.074*outer*t*t))
    def edge(g,p,q,k,tone,side):
        g.beam(p,q,k*.92,k*1.5,'Lacquer',tone)
        if fine>0:g.beam(p+Y*k*.25+Z*.706*k*side,q+Y*k*.25+Z*.706*k*side,k*.165,k*.182,'Bronze',BRASS)
    for side in (-1,1):
        for i in range(div):
            a,b=[2*j/div-1 for j in [i,i+1]]
            col=vary(hue,g.rng.uniform(.875,1.078))
            for j in range(rings):
                lo=j/rings;hi=(j+1)/rings
                v=[sample(u,t,side)for u,t in ((a,lo),(a,hi),(b,hi),(b,lo))]
                v0=(i%8)/8; v1=v0+.125
                t0=lo*reach/SPAN[tiles];t1=hi*reach/SPAN[tiles]
                g.face(v,tiles,col,Y,uv=[(v0,-t0),(v0,-t1),(v1,-t1),(v1,-t0)])
                back=[p-Y*thick for p in v]
                g.face(back,'Teak',WALNUT,-Y,X)
                if i==0 or i==div-1:
                    aa,bb=(0,1)if i==0 else (3,2)
                    s= -1 if i==0 else 1
                    g.face([v[aa],v[bb],back[bb],back[aa]],'Lacquer',lacquer,X*s)
                    p,q=v[aa]+Y*.026,v[bb]+Y*.026
                    g.beam(p,q,.101,.103,'Tile',vary(hue,1.12))
                    if fine and not straw:g.beam(p+X*.06*s,q+X*.06*s,.029,.036,'Bronze',BRASS)
                if not straw and fine and (fine>1 or i%2==0):
                    r=.031 if fine==2 else .042
                    p,q=v[0]+Y*.008,v[1]+Y*.008
                    g.rod(p,q,r,'Shale',vary(col,1.37),5,cap=False,turn=pi/10)
                    if j==rings-1:
                        g.rod(q-Z*side*.02,q+Z*side*.043,r*1.36,'Shale',vary(col,1.44),8)
                        if i%2==0 and fine>1:g.rod(q+Z*side*.044,q+Z*side*.061,r*.77,'Bronze',BRASS,6)
                if j==rings-1:
                    g.face([v[1],v[2],back[2],back[1]],tiles,vary(col,.74),Z*side)
                    if fine:
                        g.beam(back[1]-Y*.044-Z*side*.1,back[2]-Y*.044-Z*side*.1,.102,.112,'Lacquer',lacquer)
                        if i%2==0:
                            g.beam(back[0]-Y*.063,back[1]-Y*.063,.079,.074,'Teak',OAK)
                            p=back[1]-Y*.063
                            g.beam(p,p+Z*side*.036,.062,.062,'Bronze',FLAX)
            if fine or i%2==0:
                edge(g,sample(a,.932,side)-Y*(thick+.12),sample(b if fine else min(1.,b+2/div),.932,side)-Y*(thick+.12),.117,lacquer,side)
        if straw:
            for v in (.17,.39,.62,.849):
                for j in range(10):
                    a=sample(j/5-1,v,side)+Y*.013
                    b=sample((j+1)/5-1,v,side)+Y*.013
                    g.beam(a,b,.045,.057,'Teak',WALNUT)
        if hip>.13:
            for s in [-1,1]:
                # Hipped ends meet the two wings on the same side curve.
                back=sample(s,1,-1);front=sample(s,1,1)
                for d in [-1,1]:
                    low=project(back,front,.5)
                    for k in range(rings):
                        g.face([sample(s,k/rings,d),sample(s,(k+1)/rings,d),low],tiles,hue,X*s)
    ridge='Shale' if not straw else 'Woven'
    for i in range(12):
        a=sample(i/6-1,0,1);b=sample((i+1)/6-1,0,1)
        g.beam(a,b,.18,.224,ridge,hue)
        g.rod(a+Y*.082,b+Y*.082,.098,ridge,vary(hue,1.17),8)
        if fine:g.beam(a+Y*.059+Z*.119,b+Y*.059+Z*.119,.027,.032,'Lacquer',BRASS)
    if not finial:return
    for s in (-1,1):
        p=sample(s,0,1)
        u=X*s
        g.beam(p-u*.14+Y*.101,p+u*.146+Y*.164,.135,.193,'Shale',hue)
        if not straw:
            g.beam(p+u*.096+Y*.156,p+u*.251+Y*.361,.111,.128,'Shale',hue)
            g.beam(p+u*.241+Y*.391,p+u*.359+Y*.389,.064,.084,'Bronze',BRASS)
            g.rod(p+Y*.183-u*.055,p+Y*.329-u*.055,.055,'Bronze',BRASS,7,.008)
        for d in (-1,1):
            q=sample(s,1,d);tip=q+P(.094*s,.124,.052*d)
            g.beam(q-Y*.064,tip,.081,.122,'Lacquer',lacquer)
            g.rod(tip,tip+Y*.051,.043,'Bronze',GOLD,6,.012)

def window(g,p,w,h,style=0,wood=CEDAR,hue=CREAM):
    """Front face points down the +Z street, lattice and joinery stand proud of the paper."""
    g.plank(p-Z*.048,(w,.001+h,.064),'Window',hue)
    for d in (-1,1):
        g.plank(p+X*d*(w*.5+.014),( .076,h+.137,.123),'Teak',wood)
        g.plank(p+Y*d*(h*.5+.023),(w+.183,.107,.133),'Teak',wood)
    foot=p-Y*(h*.5+.092)
    g.plank(foot+Z*.04,(w+.24,.075,.226),'Lacquer',DEEP)
    if style==0:
        g.plank(p,(w,.044,.066),'Lacquer',wood)
        for j in (-1,1):
            g.plank(p+X*w*j*.307,(.047,h,.068),'Lacquer',wood)
            g.plank(p+X*w*j*.427,(.027,h,.068),'Lacquer',wood)
            g.plank(p+Y*h*j*.34,(w,.034,.067),'Lacquer',wood)
        for s in (-1,1):
            for t in (-1,1):
                g.beam(p+X*w*s*.242,p+Y*h*t*.326,.046,.048,'Lacquer',wood)
    elif style==1:
        for i in range(1,7):
            g.plank(p+X*w*(i/7-.5),(.031,h,.056),'Teak',wood)
        for d in (-.31,.255,.334):
            g.plank(p+Y*h*d,(w,.033,.075),'Lacquer',wood)
    elif style==2:
        r=min(w,h)*.428
        for i in range(16):
            a=i*tau/16;t=(i+1)*tau/16
            g.beam(p+(X*cos(a)+Y*sin(a))*r,p+(X*cos(t)+Y*sin(t))*r,.053,.074,'Lacquer',wood,Z)
        g.plank(p,(.031,h,.054),'Teak',wood)
        g.plank(p,(w,.031,.056),'Teak',wood)
    else:
        n=max(3,round(w/.193))
        for i in range(n):
            x=p+X*((i+.5)/n-.5)*w
            g.plank(x,(.037,h,.066),'Lacquer',wood)
        g.plank(p,(w,.044,.05),'Lacquer',wood)
        for s in (-1,1):
            g.plank(p+Y*s*.366*h,(w,.028,.061),'Lacquer',wood)

def hanging(g,p,drop,scale=1.,hue='ff7434',box=False):
    q=p-Y*drop
    g.rod(p,q+Y*.17*scale,.013*scale,'Bronze',WALNUT,5)
    lantern(g,q,scale,hue,box)

def gable(g,p,wide,deep,eave,peak,hue=LIME,wood=CEDAR):
    for sign in (-1,1):
        core=p+X*sign*wide/2
        g.face([core-Z*deep/2+Y*eave,core+Z*deep/2+Y*eave,core+Y*(peak-.1)],'Chalk',hue,X*sign,Z)
        g.plank(core+Y*eave,(.156,.172,deep+.12),'Lacquer',wood)
        for f in [-.3,0,.3]:
            a=core+Z*deep*f+Y*eave
            g.beam(a,a+Y*(peak-eave)*(.93-abs(f)*2),.106,.13,'Teak',wood)
        for s in (-1,1):
            g.beam(core+Y*(peak-.1),core+Y*eave+Z*s*deep*.48,.111,.147,'Teak',wood)

def flue(g,p,base,width=.435):
    h=p.y-base
    g.plank(p-Y*h*.5,(width,h,width*.81),'Ashlar',MORTAR)
    for f in (0.,.22):
        g.plank(p-Y*f,(width+.102,.087,width*.81+.09),'Slab',SLATE)
    for s in (-1,1):
        g.plank(p+P(0,-.11,(width*.405+.003)*s),(.63*width,.124,.03),'Cut','2b2935')
    g.plank(p+Y*.043,(width*.65,.008,width*.6),'Cut',INK)

def finial(g,q,s=1.,hue=BRASS):
    g.lathe(q,[(t*s,r*s)for t,r in [(0,.096),(.065,.115),(.122,.075),(.145,.062),(.213,.012)]],'Bronze',hue,8)

def basket(g,p,r=.215,h=.344,hue=FLAX,grain=False):
    g.lathe(p,[(0,r*.7),(h*.82,r),(h*.93,r*1.04),(h,r*.982)],'Woven',[hue,WALNUT,FLAX],12)
    g.rod(p+Y*h,p+Y*(h+.002),r*.875,'Woven',DEEP,12)
    if grain:
        for _ in range(24):
            a=g.rng.random()*tau;t=g.rng.random()*r*.72
            pt=p+ring(a)*t+Y*(h+.07-.07*t/r)
            g.rod(pt-Y*.032,pt+Y*.028,r*.19,'Reed',g.rng.choice(['e2a445','ffcf73','ba762c']),6,r*.129)
    for s in (-1,1):
        c=p+X*s*r*.917+Y*h
        for d in [-1,1]:
            g.beam(c+Z*d*.08-Y*.023,c+Y*.093,.025,.018,'Teak',OAK)
def jar(g,p,r,h,hue='737f81'):
    outline=[(0,.6),(.06,.72),(.39,.94),(.67,1),(.84,.88),(.913,.56),(.971,.57),(1,.63)]
    g.lathe(p,[(a*h,b*r)for a,b in outline],'Porcelain',[DEEP,hue,hue,hue,hue,hue,BRASS],12)
    g.rod(p+Y*h,p+Y*(h+.004),.52*r,'Porcelain',DEEP,12)

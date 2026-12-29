"""The pond stays inside its surveyed polygon. Pad shape and flower age vary."""
from timber import *

def inside(row,x,z):
    odd=False
    for j,(a,b) in enumerate(row):
        c,d=row[j-1]
        if (b>z)!=(d>z) and x<(c-a)*(z-b)/(d-b)+a:odd=not odd
    return odd

def pad(g,c,r,rot,flower=False,droop=0.):
    spread=[rot+.206+t*(tau-.382)/13 for t in range(14)]
    pts=[]
    for k,a in enumerate(spread):
        v=ring(a)*(r*g.rng.uniform(.911,1.048))
        pts.append(c+v+Y*(r*(.061+.1*sin(a*2)+droop)*.761))
    hue=g.rng.choice(['37735b','688649','7d984b','63894d','678c5f','389077','769d57'])
    for j in range(1,14):
        a,b=pts[j-1],pts[j]
        g.face([c,a,b],'Silk',vary(hue,g.rng.uniform(.851,1.18)),Y)
        if j%3==0:
            g.face([c+Y*.004,c.lerp(a,.884)+Y*.005,c.lerp(a,.482)+ring(spread[j]+pi/2)*.009+Y*.006],'Silk',vary(hue,1.48),Y)
    g.rod(c-Y*.031,c+Y*.013,r*.078,'Silk','b1af55',6)
    if not flower:return
    end=c+Y*g.rng.uniform(.121,.383)+ring(rot)*.096
    g.rod(c-Y*.092,end,.015,'Lacquer','63844a',5,.01)
    rose=g.rng.choice([['d04252','ff8f96','ffccb5'],['bc4261','f26786','ff97a5'],['e39180','ffddb2','fff7d6']])
    scale=g.rng.uniform(.981,1.465)
    depth=1 if g.rng.random()<.227 else 2
    for layer in range(depth):
        n=6+layer
        for j in range(n):
            a=rot+(j+layer*.501)*tau/n
            u,v=ring(a),ring(a+pi/2)
            extension=(.152-.077*layer) if depth>1 else .044
            mid=end+(u*extension*.55+Y*.047)*scale
            top=end+(u*extension+Y*(.107+.09*layer if depth>1 else .184))*scale
            p,q=mid+v*(.059*scale),mid-v*(.059*scale)
            tip=mid+u*.045*scale
            for tri,color in [([end,p,tip],rose[0]),([end,tip,q],rose[1]),([p,top,tip],rose[1]),([tip,top,q],rose[2])]:
                g.face(tri,'Silk',color,u)
    g.rod(end+Y*.043,end+Y*.138,.032,'Silk',GOLD,6,.028)
    g.rod(end+Y*.14,end+Y*.169,.029,'Silk','ffe274',6,.018)

def flowerbeds(world):
    pool=world['solids'][-1]
    outline=pool['outline']
    paths=world['floors'][10:]
    def outside(x,z,edge):
        return not any(row['x']-edge<x<row['X']+edge and row['z']-edge<z<row['Z']+edge for row in paths)
    g=Part('Lotus_Garden',folder='03 · 藕花汀')
    seeds=[]
    for x,z,r in [(58.32,8.75,.317),(59.64,9.13,.381),(59.965,8.33,.327),(60.49,8.83,.218),
                  (57.46,9.94,.273),(56.47,9.43,.215),(61.23,9.86,.35),(59.44,7.46,.364),(62.75,8.489,.218),
                  (52.47,7.42,.225),(60.52,9.89,.223),(62.413,9.184,.338)]:
        spot=P(x,pool['top']+.038,z)
        pad(g,spot,r,g.rng.uniform(-pi,pi),True)
        seeds.append((spot,r))
    for x,z in [(51.6,7.524),(53.108,7.166),(52.521,10.12),(56.637,8.38),(57.691,7.384),
                (57.883,9.173),(61.852,7.298),(62.762,9.948),(63.402,8.67),(59.321,13.036)]:
        for k in range(31):
            spot=P(x,pool['top'],z)+ring(g.rng.random()*tau)*g.rng.uniform(.012,1.679)
            r=g.rng.uniform(.078,.297)
            if spot.z<8.36 and abs(spot.x-(58.9-.139*(spot.z-6.9)))<.43:continue
            if not outside(spot.x,spot.z,r*.673) or not inside(outline,spot.x,spot.z):continue
            if any((a-spot).length<(b+r)*.845 for a,b in seeds):continue
            seeds.append((spot,r))
            spot.y+=g.rng.uniform(.012,.067)
            pad(g,spot,r,g.rng.uniform(-pi,pi),r>.139 and g.rng.random()<.453,g.rng.uniform(-.09,.13))
    g=Part('Lotus_Rockery',folder='03 · 藕花汀')
    lake=P(57.24,pool['top'],9.331)
    # Stagger rocks and iris leaves; leave bridge abutments completely clear.
    for j,(x,z) in enumerate(outline):
        a=P(x,pool['top'],z);b=P(outline[j-1][0],pool['top'],outline[j-1][1])
        n=ceil((a-b).length/.236)
        for i in range(n):
            c=a.lerp(b,i/n)
            outer=(c-lake).normalized()
            p=c+outer*g.rng.uniform(-.088,.249)
            if not outside(p.x,p.z,.268):continue
            k=g.rng.uniform(.302,.629)
            g.stone(p-Y*.073,k,k*g.rng.uniform(.443,.878),k*.89,'Fieldstone',
                    g.rng.choice(['696656','778164','626f5e','737363']),.246,g.rng.uniform(-pi,pi))
            if i%2:continue
            for s in range(5):
                center=p-outer*.244+ring(s*1.635)*.147-Y*.013
                u=ring(s*2.02);v=Y.cross(u)
                h=g.rng.uniform(.221,.636)
                col=g.rng.choice(['627543','829a46','869443','506a4b'])
                tip=center+Y*h+u*h*.476
                mid=center+Y*(h*.69)+u*.152*h
                g.face([center-v*.014,mid-v*.046,tip,mid+v*.03,center+v*.014],'Silk',col,u)
                if s==2:
                    stem=center+Y*h*1.109+u*.075
                    g.rod(center,stem,.011,'Reed',col,5)
                    g.rod(stem,stem+Y*h*.257,.021,'Reed','8e542f',6,.026)

def wetland(world):
    floors=world['floors']
    g=Part('Lotus_Gangway',folder='03 · 藕花汀')
    for i in [12,13,14,15]:
        floorboard(g,floors[i],'z' if i==13 else 'x',.273)
    for a,b in [((50.71,.21,7.94),(53.99,.52,7.94)),((55.77,.52,7.94),(55.77,.52,10.61)),
                ((58.65,.52,10.92),(63.31,.2,10.92)),((53.52,.52,10.82),(53.52,.52,13.16))]:
        guard(g,P(*a),P(*b))
    for a,b in [((50.84,.22,9.56),(53.9,.515,9.56)),((58.68,.52,12.76),(63.22,.21,12.76)),
                ((53.59,.52,13.16),(55.01,.52,13.16)),((57.19,.52,13.16),(58.53,.52,13.16))]:
        guard(g,P(*a),P(*b),2)
    for x,z in [(54.12,7.96),(57.67,10.83),(63.22,12.8)]:
        p=P(x,.52 if x<60 else .21,z)
        post(g,p,1.798,.072,CEDAR,GRANITE)
        g.beam(p+Y*1.601-X*.139,p+Y*1.601+X*.389,.07,.081,'Teak',JADE)
        g.beam(p+Y*1.31,p+Y*1.557+X*.181,.042,.048,'Lacquer',BRASS)
        finial(g,p+Y*1.78,.869)
        hanging(g,p+Y*1.58+X*.292,.391,.869,'ffc078')
    # Small fishing implements. Anchor the reel at the outside rail.
    basket(g,P(53.789,.52,12.771),.268,.317,FLAX)
    jar(g,P(53.769,.52,12.367),.112,.25,'477373')
    a=P(53.62,.827,12.834)
    b=P(51.87,1.457,11.79)
    g.rod(a,b,.032,'Teak','bb9250',7,.014)
    line(g,b,P(51.603,.136,11.62),.007,.006,'Silk','e4cc8b')
    for i in range(4):
        c=P(53.82,.548+i*.014,13.036)
        for k in range(11):
            g.rod(c+ring(k*tau/11)*.189,c+ring((k+1)*tau/11)*.189,.017,'Woven',FLAX,6,cap=False)
    # Drying net on the pre-existing stone west side of the lotus path.
    a=P(50.813,.112,7.274);b=P(52.508,.141,6.848)
    for p in [a,b]:
        g.rod(p-Y*.118,p+Y*1.681,.053,'Teak',OAK,7,.041)
        for t in [1.41,1.445,1.48]:
            g.rod(p+Y*t,p+Y*(t+.026),.062,'Woven',FLAX,7)
    def knot(t,y):return a.lerp(b,t)+Y*(1.436-.198*sin(t*pi)-.782*y)+Z*.053*sin(y*pi)
    line(g,knot(0,0),knot(1,0),.194,.021)
    for i in range(12):
        c=knot(i/11,0)
        g.rod(c-Y*.059,c+Y*.047,.039,'Teak',CINNABAR if i%2 else FLAX,7,.048)
        g.rod(knot(i/11,.985),knot(i/11,1.064),.026,'Bronze',SLATE,6)
        for j in range(5):
            end=(i+(.49 if j%2==0 else -.49))/11
            p=knot(i/11,j/5);q=knot(end,(j+1)/5)
            g.rod(p,q,.009,'Woven','bba174',4,cap=False)
            g.rod(p,knot((2*i/11-end),(j+1)/5),.006,'Woven','e7c089',4,cap=False)
    flowerbeds(world)

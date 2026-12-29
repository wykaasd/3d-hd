"""Qinghe southern wards. All positions in native pixel units.

The winding north lane, four separate bridges, two working sea piers and
the elevated porcelain court are one walking surface. The river, the kiln
and the theatre are original models. No source assets are required.
"""
from math import sin, cos, atan2, pi, tau, ceil, hypot
from random import Random
import orchard

# Facade centre, doorstep, width, depth, eave, style, shop board.
# W = stepped fire walls, H = enclosed timber balcony, A = waterside annex,
# C = open arcade, P = porcelain workshop, S = shipwright's ventilated shed.
HOUSES = (
    (79,1152,158,114,65,'W',''),
    (337,1131,112,90,56,'A','织春'),
    (514,1160,170,122,76,'W','云衣'),
    (86,1341,131,94,47,'A',''),
    (541,1349,120,70,48,'H',''),
    (826,1160,122,116,77,'H','锦弦'),
    (1413,1129,104,83,70,'C','酒'),
    (1662,1184,191,135,72,'S','行栈'),
    (1858,1121,106,82,53,'A',''),
    (2157,1169,213,130,72,'S','百舸坞'),
    (2402,1122,130,76,53,'W',''),
    (2704,1142,182,105,51,'P','坊'),
    (84,1690,142,100,75,'W','听泉'),
    (342,1683,116,80,54,'A',''),
    (513,1724,156,137,73,'W',''),
    (143,1911,211,122,62,'H','书院'),
    (628,1925,134,93,57,'W',''),
    (835,1676,144,90,63,'H','梨园'),
    (808,1930,101,93,52,'C','茶'),
    (1434,1782,143,100,73,'H','酬客楼'),
    (1417,1991,179,117,57,'C','灯彩'),
    (2718,1370,146,114,54,'P','青窑'),
    (2706,1754,144,119,65,'W',''),
    (2514,1835,154,130,57,'P','听瓷'),
    (2715,1993,129,96,47,'A',''),
)
# Low screen walls double as sight lines into courtyards.
WALLS = (
    (128,1213,182,1213,30),(262,1213,296,1213,30),(300,1241,381,1241,41),(459,1241,622,1241,41),
    (301,1160,301,1241,29),(624,1139,624,1241,29),(13,1392,138,1392,23),
    (37,1764,202,1764,27),(281,1764,382,1764,34),(458,1764,589,1764,34),
    (280,1764,280,1947,26),(280,1947,377,1947,31),(470,1947,566,1947,31),
    (319,2003,660,2003,29),(741,1122,741,1279,24),(1423,1215,1486,1215,32),
    (1317,1215,1353,1215,32),(1008,1190,1008,1246,38),(1292,1190,1292,1246,38),
    (2610,1589,2785,1589,30),(2430,1674,2523,1674,26),
    (2563,1996,2750,1996,21),
)
# Planted islands either shelter a shop or break a long street into several yards.
GROVES = (
    (165,1158,41,'pink'),(286,1261,34,'jade'),(370,1325,37,'willow'),
    (625,1326,40,'plum'),(108,1384,28,'tea'),(482,1181,22,'jade'),
    (739,1289,38,'gold'),(883,1202,34,'red'),(964,1347,35,'plum'),
    (1312,1270,31,'gold'),(1438,1388,34,'red'),(1329,1108,33,'willow'),
    (1560,1272,32,'jade'),(1809,1167,28,'gold'),(2300,1128,41,'jade'),
    (66,1742,37,'willow'),(256,1668,36,'gold'),(600,1606,38,'willow'),
    (316,1816,46,'plum'),(492,1821,40,'jade'),(233,1966,35,'pink'),
    (94,2014,37,'jade'),(598,1969,31,'willow'),(691,1774,38,'gold'),
    (752,1603,33,'red'),(956,1722,27,'jade'),(914,1905,31,'gold'),
    (1033,1996,32,'plum'),(1214,1925,31,'red'),(1351,1812,26,'pink'),
    (1457,1663,29,'willow'),(1549,1944,31,'jade'),(1518,2015,28,'red'),
    (2211,1223,36,'jade'),(2437,1291,30,'gold'),(2758,1431,39,'pink'),
    (2709,1543,30,'jade'),(2451,1637,31,'red'),(2625,1663,22,'tea'),
    (2580,1866,33,'plum'),(2434,1957,32,'jade'),(2759,2033,40,'willow'),
    (2303,1818,31,'willow'),(2280,1631,24,'jade'),
)
# Bridge x, width, southern landing, crown height. Heads at z=1430.
BRIDGES = ((220,70,1560,18),(690,72,1560,8),(1150,91,1690,28),(1510,66,1560,11))
# Massive masonry under the granite aprons. Eastern quay is dog-legged.
BANKS = (
    (-525,1020,750,1430,'aea895'),(750,1020,1580,1430,'bfa58d'),
    (1580,1020,2310,1430,'ac9174'),(2310,1020,3330,1250,'c3a688'),
    (2310,1250,2410,2460,'a29475'),(2410,1250,3330,2460,'c49470'),
    (-525,1560,750,2460,'a6a894'),(750,1560,930,1690,'b89d88'),
    (1370,1560,1580,1690,'b69a7e'),(750,1690,1580,2460,'c09e87'),
    (1580,1690,1660,1920,'ad8a6e'),(2210,1690,2310,1920,'ab9479'),
    (2250,1430,2310,1690,'aa917c'),(2240,1920,2310,2460,'ab967a'),
)
PIERS = (
    (1627,1429,1731,1640),(1731,1566,1819,1640),
    (1811,1429,2012,1479),(1897,1479,2012,1548),
    (2148,1429,2249,1629),(2087,1429,2148,1510),
    (1660,1771,2210,1860),(1717,1860,1808,2032),
    (1977,1860,2164,1946),(1980,1946,2061,2043),
    (1407,1429,1460,1510),(299,1429,407,1468),
)
STAIRS = ((1322,82),(1584,72),(1908,78))
STALLS = ((827,1320,2),(1389,1316,1),(792,1780,3),(927,1820,2),
          (1030,1794,0),(1138,1990,3),(1282,1955,2),(1241,1754,1))
LOOMS = ((524,1384,85),(85,1182,83),(180,1715,83),(126,1964,126))
RACKS = ((2718,1411),(2730,1625),(2509,1650),(2685,1843),(2487,2018))
CARGO = ((1610,1211,58),(1859,1165,50),(2123,1205,118),(2215,1369,55),
         (1675,1488,43),(1766,1597,47),(1857,1449,48),(2188,1500,55),
         (1610,1744,60),(1729,1798,53),(1769,1965,51),(2036,1905,72),
         (2114,1798,42),(2189,1590,58),(2243,1888,44))
CRANES = ((1603,1367,1),(2107,1337,-1),(2019,1800,-1),(2248,1723,-1))
LAMPS = ((182,1099),(269,1153),(455,1275),(164,1405),(550,1405),
         (652,1120),(892,1359),(1024,1288),(1276,1288),(1366,1412),
         (1504,1161),(2021,1093),(2290,1220),(2474,1138),(2585,1138),
         (264,1614),(633,1642),(461,1905),(719,1889),(903,1733),
         (978,1903),(1135,1819),(1284,1844),(1346,1641),(1554,1724),
         (1601,1867),(1779,1842),(2136,1925),(2191,1784),
         (2425,1378),(2571,1269),(2620,1590),(2560,1710),(2473,1888),(2428,2014))
TABLES = ((984,1232),(1337,1161),(893,1377),(1477,1875),
          (904,1974),(1028,1924),(1172,1890),(1311,1815),(808,2004))
ROUTE = ((220,1020),(690,1020),(1150,1020),(1510,1020),(1970,1020),(2530,1020))
ACTORS = ((251,1370),(420,1197),(420,1880),(1090,1315),(1270,1360),
          (1020,1850),(1750,1375),(2060,1380),(1880,1818),(2610,1300),
          (2480,1550),(2560,1920))
SIGHTS = ((420,1275),(1150,1300),(1150,1560),(1950,1510),(2530,1530))


def plan(draw):
    """Write only the southern half. Keep a safety margin around every quay."""
    def rect(a,b,c,d,fill=0):
        x,z=max(0,round(a)),max(1020,round(b))
        if c>=x and d>=z:draw.rectangle((x,z,round(c),round(d)),fill)
    def block(x,z,u,v):
        rect(x-u,z-v,x+u,z+v)
    def disk(x,z,r):
        draw.ellipse((x-r,z-r,x+r,z+r),0)
    rect(0,1020,2815,2111)
    for x,_ in ROUTE: rect(x-32,1020,x+32,1090,255)
    rect(32,1081,2780,1416,255)
    rect(32,1575,916,2064,255)
    rect(916,1704,1438,2064,255)
    rect(1384,1575,1565,2064,255)
    rect(1540,1704,1655,1906,255)
    rect(2263,1400,2780,2064,255)
    rect(2254,1910,2330,2064,255)
    rect(2217,1703,2323,1906,255)
    # Platform risers, climbable at one north and three west flights.
    rect(2303,1229,2423,2098)
    rect(2308,1150,2815,1262)
    rect(2496,1130,2564,1280,255)
    for z,d in STAIRS:rect(2276,z-d/2+10,2428,z+d/2-10,255)
    for x,w,end,h in BRIDGES:rect(x-w/2+11,1408,x+w/2-11,end+25,255)
    for x,z,u,v in PIERS:
        if z==1771:rect(x-13,z+9,u+14,v-9,255)
        elif x==1731:rect(x-21,z+10,u-8,v-9,255)
        elif x==2087:rect(x+9,z-18,u+14,v-9,255)
        else:rect(x+10,z-19,u-10,v-10,255)
    for x,z,w,d,h,sty,board in HOUSES:block(x,z-d/2,w/2+6,d/2+8)
    for x,z,a,b,h in WALLS:rect(x-8,z-8,a+8,b+8)
    for x,z,r,p in GROVES:disk(x,z,round(r*.48))
    for x,z,g in STALLS:block(x,z,46,19)
    for x,z,w in LOOMS:block(x,z,w/2+3,8)
    for x,z in RACKS:block(x,z,53,15)
    for x,z,w in CARGO:block(x,z,w/2+3,19)
    for x,z,d in CRANES:block(x,z,22,20)
    for x,z in LAMPS:disk(x,z,9)
    for x,z in TABLES:disk(x,z,26)
    for x,z,length,_ in BEDS:block(x,z,length/2+2,11)
    for x,z,angle,_ in CARTS:block(x,z,30,19)
    for x,z in ((742,1818),(972,1748),(1176,1778),(1322,1787),(954,1961),(1180,2015),(1310,1976)):
        disk(x,z,6)
    block(1150,1201,135,76)                  # theatre
    block(1754,1306,122,47)                  # half-built vessel
    block(2529,1421,65,88)                   # climbing kiln
    block(2625,1440,36,48)                   # firewood
    block(419,1839,45,18)                    # lily basin
    block(1103,1881,28,20)                   # street drum
    for x,z in ((379,1241),(461,1241),(382,1764),(458,1764)):disk(x,z,13)


def altitude(x,z):
    if z>=1250 and x>=2410:return 42
    if x>=2310 and z>=1150:
        if z<1250 and abs(x-2530)<=44:return (z-1150)*.42
        if any(abs(z-a)<=w/2 for a,w in STAIRS):return 42*min(1,(x-2310)/100)
        return 0
    if z>=1430:
        for bx,width,end,h in BRIDGES:
            if abs(bx-x)<=width*.5 and z<=end:
                v=(z-1430)/(end-1430)
                return h*4*v*(1-v)
    return 0


DARK, BEAM, OAK, APRICOT, RED = '332932','542c29','945036','cd8245','ab3431'
INDIGO, COBALT, MINT, JADE, OLIVE = '2a3d52','365a70','4c9c88','24716c','657442'
GILT, SUN, RICE, ROSE = 'dfa44c','ffcc74','ffe5ac','d65036'
SLATE, BRICK, MARBLE, MORTAR = '51575c','927961','c6b496','e0d2b8'
WATER=-20


def group(label,x,z,hide=True):
    G(('hide_south_' if hide else 'land_south_')+'%s_%d_%d'%(label,x,z))


def patch(x,z,y,w,d,c,k='stone',angle=0):
    cs,sn=cos(angle),sin(angle)
    F([(x+u*cs-v*sn,y,z+v*cs+u*sn) for u,v in
       [(-w/2,-d/2),(w/2,-d/2),(w/2,d/2),(-w/2,d/2)]],c,k)


def placard(x,y,z,width,height,text,color=SUN,back='19394b'):
    if hasattr(t,'sign_ink'):t.sign_ink(x,y,z,width,height,text,color,back)
    else:t.plaque(text,x,y,z,width,height,back)


def edge(a,b,color=MARBLE,kind='stone',rails=False):
    """Capstone, chipped coursing, tide marks, occasional mooring ring."""
    x,z=a; u,v=b
    steps=max(1,round(hypot(u-x,v-z)/25))
    dx,dz=(u-x)/steps,(v-z)/steps
    sa=atan2(dz,dx)
    def p(j,h=0):return x+dx*j,h,z+dz*j
    for i in range(steps):
        cx,y,cz=p(i+.5)
        B(cx,-.8,cz,hypot(dx,dz)-.45,2.9,9,tint(color,roll(-12,9)),sa,kind)
        for j in range(3):
            xx,yy,zz=p(min(i+.5+j%2*.38,steps-.5),-6.2-j*8.2)
            B(xx,yy,zz,hypot(dx,dz)-.45,7.9,7,tint('80837a',roll(-12,9)-j*9),sa,'stone')
        if rails:
            if i%2==0 or i==steps-1:
                for j in ([i,steps] if i==steps-1 else [i]):
                    B(*p(j,8),4,16,4,BEAM,'wood')
                    B(*p(j,16),5,2.5,5,APRICOT,'wood')
                    B(*p(j,18),3,2.1,3,GILT,'gold')
            for h in (5,14):L(p(i,h),p(i+1,h),2.5,OAK,'wood')


def carpet(x,z,y,r,blades,base,accent):
    """Inlaid compass rose assembled from slivers of coloured stone."""
    t.circle(x,y,z,r,0,base,48,'slate')
    for i in range(blades):
        def p(offset,k,dy):
            a=(i+offset)*tau/blades
            return x+cos(a)*k*r,y+dy,z+sin(a)*k*r
        F([p(0,.11,.09),p(.27,.42,.09),p(0,.84,.09),p(-.27,.42,.09)],accent,'stone')
        T(p(0,.11,.18),p(.27,.42,.18),p(0,.84,.18),tint(accent,-29),'stone')
        F([p(.5,.43,.12),p(.69,.72,.12),p(.5,.87,.12),p(.31,.72,.12)],tint(base,34),'stone')
    for d,c in ((.15,accent),(.88,accent),(.94,tint(base,26)),(.99,accent)):
        t.band(x,y+.29,z,r*d,1.6,c,48,'stone')


def paving(x,z,u,v,color):
    """A street mosaic, using a different bond for each ward."""
    y=42 if x>=2410 and z>=1250 else 0
    group('base',x,z,False)
    B((u+x)/2,(y-31)/2,(v+z)/2,u-x,y+30.4,v-z,tint(color,-44),'stone')
    if v<=1020:return
    course,pitch=((15,30) if x<750 else (18,32) if x<1580 else (15,36) if x<2310 else (13,25))
    for q in range(z,v,course):
        d=min(v-q,course)
        if d<1.2:continue
        group('pavers',x,q//240,False)
        a=x
        while a<u-1:
            b=min(u-a,pitch*roll(.77,1.3)*( .53 if a==x and (q-z)//course%2 else 1))
            if b<1:break
            hue=tint(color,roll(-10,13))
            if -120<a<2960 and q<2250:
                h=y+roll(-.05,.06)
                chip=min(d*.4,b*.29,roll(.58,2.4))
                F([(a+.25,h,q+.28),(a+b-chip,h,q+.28),(a+b-.25,h,q+chip),
                   (a+b-.25,h,q+d-.25),(a+chip,h,q+d-.25),(a+.25,h,q+d-chip)],hue,'stone')
                if rand.random()<.39:
                    patch(a+b/2,q+d-.59,h+.09,b-.9,.49,tint(hue,21))
                if rand.random()<.085:
                    s=a+b*.53
                    T((s,h+.13,q),(s+1,h+.13,q),(s-3,h+.13,q+6),tint(hue,-34),'stone')
            a+=b
    # A running border at the water's edge.
    if v==1430 or z in (1560,1690) or y:
        row=v-14 if v==1430 else z+16
        for dz in (-5,5):patch((x+u)/2,row+dz,y+.21,u-x,1.5,tint(color,-41),'slate')
        for a in range(x+7,u-7,15):
            patch(a,row,y+.23,12,7,tint(color,-15),'slate')
            if a%3==0:patch(a,row,y+.29,4,4,tint(color,17),'stone',pi/4)


def terrain():
    G('land_oldRiver')
    Q((-630,WATER,1401),(3330,WATER,1401),(3330,WATER,2620),(-630,WATER,2620),'19747e','water')
    for bank in BANKS:paving(*bank)
    for i,(a,b,s) in enumerate((
            ((-520,1430),(183,1430),False),((257,1430),(652,1430),False),
            ((728,1430),(1104,1430),True),((1196,1430),(1475,1430),True),
            ((1545,1430),(1625,1430),False),((1732,1430),(1811,1430),False),
            ((2012,1430),(2087,1430),False),((-520,1560),(183,1560),True),
            ((257,1560),(652,1560),True),((728,1560),(930,1560),True),
            ((930,1560),(930,1690),False),((930,1690),(1104,1690),True),
            ((1196,1690),(1370,1690),True),((1370,1690),(1370,1560),False),
            ((1370,1560),(1475,1560),True),((1545,1560),(1580,1560),True),
            ((1580,1560),(1580,1690),False),((1580,1690),(1660,1690),False),
            ((1660,1690),(1660,1771),True),((1660,1860),(1660,1920),True),
            ((1660,1920),(1580,1920),False),((1580,1920),(1580,2450),False),
            ((2250,1430),(2250,1690),False),((2250,1690),(2210,1690),False),
            ((2210,1690),(2210,1770),False),((2210,1860),(2210,1920),True),
            ((2210,1920),(2240,1920),False),((2240,1920),(2240,2450),False))):
        group('quay',*a)
        edge(a,b,rails=s)
    for x,z,r,n,a,b in [(420,1315,55,12,'657479','dec697'),(1150,1350,65,16,'7f5349','deb978'),
                        (1150,1779,52,10,'9c6b50','e2bc82'),(2545,1552,41,12,'4a7771','ddc799'),
                        (690,1195,28,8,'8d8676','d6c399'),(1957,1331,45,8,'7b664e','d4a36b')]:
        group('rosette',x,z,False)
        carpet(x,z,altitude(x,z)+.45,r,n,a,b)
    # Walking routes picked out in paired bands of darker blue-grey pavers.
    for x,z,end,wid in ((220,1020,1410,40),(690,1020,1410,41),(1150,1020,1110,43),
                        (1510,1020,1410,39),(1970,1020,1410,43),(2530,1020,1150,41),
                        (220,1585,1736,34),(1150,1712,1825,43),(1510,1570,1650,32)):
        group('curb',x,z,False)
        for sign in (-1,1):
            a=x+wid*sign
            for q in range(z,end-8,25):
                d=min(end-q,25)
                patch(a,q+d/2,.21,6,d-.6,tint('807a68',roll(-12,11)),'slate')
                patch(a+sign*5,q+d/2,.24,1.5,d-.3,'d1b997')
                if q%5==0:patch(a,q+3,.29,3.7,3.7,'b3aa87','stone',pi/4)


def small_lamp(x,y,z,r=4,cloth='f67732',lit=False):
    """Octagonal paper lamp. Shorter and cheaper than the large festival lanterns."""
    for i in range(8):
        def p(dx,h,k):
            a=(i+dx)*pi/4
            return x+cos(a)*r*k,y+r*h,z+sin(a)*r*k
        for h,a,hh,b in [(-1.13,.53,-.66,1),(-.66,1,.66,1),(.66,1,1.13,.53)]:
            Q(p(0,h,a),p(1,h,a),p(1,hh,b),p(0,hh,b),tint(cloth,17 if i%2 else 0),'glow')
    for d in [-1,1]:
        B(x,y+d*r*1.16,z,r*1.19,r*.25,r*1.19,DARK,'wood')
        t.panel(x,y+d*r*.73,z+r+.2,1.56*r,.64,SUN,'gold')
    T((x-1.1,y-r,z),(x+1.1,y-r,z),(x-.4,y-2.42*r,z),ROSE,'silk')
    if lit:m.light(x,y,z+3,'ff9b42',r*10,.86)


def wire(a,b,n,drop=10,r=4):
    def p(v):
        return tuple(u+(w-u)*v-(drop*4*v*(1-v) if j==1 else 0) for j,(u,w) in enumerate(zip(a,b)))
    for j in range(n+1):
        u,v=p(j/(n+1)),p((j+1)/(n+1))
        L(u,v,.7,BEAM,'wood')
        if j<n:
            x,y,z=v
            L(v,(x,y-4,z),.48,GILT,'gold')
            small_lamp(x,y-r-4,z,r,('df3822','fb8629','e94423','ffbf51')[j%4])


def tiled(x,y,zc,width,depth,rise,key,stepped=False,far=False):
    """A barrel tile roof and two stepped, ridge-capped firewalls."""
    dark,mid,edgec,trim=t.ROOFS[key]
    n=round(width/(10 if far else 5.5))
    r=width/2; d=depth/2
    for side in (-1,1):
        def p(i,u,h=0):
            a=i*2/n-1
            return x+a*r,y+(1-u)*rise*(1-.56*u)+h+(0 if stepped else 6*u*abs(a)**5),zc+side*d*u
        cuts=(0,.41,.72,1.) if side==1 and not far else (0,.58,1.)
        for j in range(n):
            shade=tint(mid,roll(-11,12))
            for q,v in zip(cuts,cuts[1:]):
                Q(p(j,q),p(j+1,q),p(j+1,v),p(j,v),shade,'roof')
                if not far and side>0:
                    Q(p(j,q,.82),p(j+.22,q),p(j+.22,v),p(j,v,.82),dark,'roof')
                    Q(p(j,q,.82),p(j-.18,q),p(j-.18,v),p(j,v,.82),edgec,'roof')
                    Q(p(j,q,.12),p(j+1,q,.12),p(j+1,q+.013,.12),p(j,q+.013,.12),tint(dark,11),'roof')
            Q(p(j,1),p(j+1,1),p(j+1,1,-4),p(j,1,-4),dark,'roof')
            if side==1 and not far:
                a,b,c=p(j,1)
                t.ring(a,b-.66,c+.34,1.33,.73,edgec,7,'roof')
                t.panel(a,b-2.9,c+.22,5.6,.52,trim,'roof')
                T((a+.9,b-3,c+.24),(a+3.8,b-3,c+.24),(a+2.6,b-5,c+.61),trim,'roof')
        B(x,y-4.2,zc+side*(d-4),width,2.4,8,BEAM,'wood')
        for sign in (-1,1):
            xx=x+r*sign
            p0=(xx,y-4,zc)
            for q,v in zip(cuts,cuts[1:]):
                f,g=p(0 if sign<0 else n,q),p(0 if sign<0 else n,v)
                T(p0,f,g,'d1c0a0' if stepped else OAK,'plaster' if stepped else 'wood')
                L(f,g,2.6,edgec,'roof')
            if stepped:
                for q,v,h in [(0,.39,1.),(.39,.75,.67),(.75,.99,.35)]:
                    a=xx-2.7*sign
                    top=y+rise*h+7
                    centre=zc+side*d*(v+q)/2
                    B(a,(top+y-6)/2,centre,6,top-y+6,d*(v-q),MORTAR,'plaster')
                    for dy,w,c in ((0,8,SLATE),(2,10,INDIGO),(3.6,7,COBALT)):
                        B(a,top+dy,centre,w,2,d*(v-q)+6,c,'roof')
                    L((a,top+4,zc+side*d*v),(a,top+7,zc+side*(d*v+5)),4,INDIGO,2,'roof')
                    if side>0:
                        B(a,top-2,zc+d*v,5.7,3.3,4,'b5a791','stone')
    B(x,y+rise+1,zc,width+4,4,6,dark,'roof')
    B(x,y+rise+3.3,zc,width+6,1.5,4,edgec,'roof')
    for sign in (-1,1):
        L((x+sign*r,y+rise+1,zc),(x+sign*(r+7),y+rise+8,zc),4,dark,3,'roof')


def louver(x,y,z,w,h,color=BEAM):
    t.panel(x,y,z,w,h,DARK,'wood')
    n=round(h/3.1)
    for i in range(n):
        yy=y+((i+.5)/n-.5)*h
        Q((x-w/2,yy+1,z+.3),(x+w/2,yy+1,z+.3),(x+w/2,yy-1,z+2),(x-w/2,yy-1,z+2),
          tint(color,roll(-12,15)),'wood')
        t.panel(x,yy-1,z+2.1,w,.67,tint(color,30),'wood')
    for d in (-1,1):
        B(x+d*w/2,y,z,2,h+3,4,BEAM,'wood')


def ceramic(x,y,z,r,kind=0,hero=False):
    """Painted celadon with cobalt lining and an unglazed foot."""
    if not hero:
        body=('b6ded2','f1e5be','63b8b1','91c7c0','c4d4b1')[kind%5]
        hi=t.vase(x,y,z,r,body,kind%3)
        t.band(x,hi+.26,z,r*(.85,.68,.53)[kind%3],.65,COBALT,9,'slate')
        return
    profile=[(0,.57),(.16,.61),(.23,.56),(.32,.65),(.61,.94),(1,1.03),(1.43,.78),
             (1.7,.44),(2.07,.39),(2.14,.45),(2.23,.47),(2.26,.37)]
    for i in range(16):
        def p(a,v):
            h,k=profile[v]
            return x+cos((i+a)*pi/8)*r*k,y+h*r,z+sin((i+a)*pi/8)*r*k
        for j in range(len(profile)-1):
            col=BRICK if not j else '234c79' if j in (1,6,9) or (i+j)%6==3 and j==4 else 'bbe2da'
            Q(p(0,j),p(1,j),p(1,j+1),p(0,j+1),col,'slate')
    t.circle(x,y+2.22*r,z,.37*r,0,'254359',16,'slate')


def ware_row(x,y,z,width,n):
    for j in range(n):
        a=x+((j+.5)/n-.5)*width
        ceramic(a,y,z,min(6,width/n*.4)*roll(.78,1.08),j+rand.randrange(4))


def house(x,z,width,depth,h,style,sign):
    group('house'+style,x,z)
    y=altitude(x,z)
    front=z-12
    cy=z-depth/2
    paste=pick(['e0dcc4','e6ddc1','d4d0ba']) if style in 'WA' else 'cb955e' if style in 'SC' else 'e4c28f'
    timber=BEAM if style in 'WSA' else RED if style=='H' else OAK
    tintkey={'W':'smoke','A':'dusk','H':'reed','C':'rust','P':'reed','S':'smoke'}[style]
    key=('755e50' if style=='S' else '777873')
    B(x,y+2.2,cy,width+3,5,depth,key,'stone')
    B(x,y+5.1,cy,width+5,1.66,depth+1,MARBLE,'stone')
    B(x,y+h*.5+2,cy-6,width-6,h-5,depth-12,paste,'plaster')
    B(x,y+10,cy-6,width-3,9,depth-10,tint(key,-6),'slate')
    B(x,y+14.8,cy-6,width,1.37,depth-8,'aaa493','stone')
    baycount=5 if width>139 else 3
    pitch=(width-10)/baycount
    height=h-20
    high=y+h
    double=style=='H'
    for j in range(baycount):
        a=x+(j-(baycount-1)/2)*pitch
        if style=='S':
            if 0<j<baycount-1:
                # Slip doors stacked on either side of a shadowed boat shed.
                t.panel(a,y+h*.45,front+1.19,pitch,h*.75,'291f28','wood')
                for k in (0,1):
                    t.chest(a+(k-.5)*14,y+6,front+5,13)
                for k in (0,1,2):
                    e=a+pitch*(k-1)*.23
                    t.panel(e,y+h*.66,front+1.35,pitch*.17,h*.13,'d68d44','paper')
            else:louver(a,y+34,front+1.2,pitch-3,34,OAK)
        elif j==baycount//2:
            t.door(a,y+6,front+1.3,pitch-3,32 if double else min(h-17,43),style in 'HC')
            for i in range(2):
                B(a,y+1.1+i*2.6,z+5-i*4,pitch+8-i*2,2.6,5.4,MARBLE,'stone')
        elif style=='P' or (style=='C' and j%2==0):
            t.panel(a,y+32,front+1,pitch-2,37,DARK,'wood')
            for k in range(2):
                B(a,y+16+14*k,front+4,pitch-2,2,10,OAK,'wood')
                ware_row(a,y+17+14*k,front+4,pitch-4,3)
        elif style=='W' and j%2:
            t.panel(a,y+31,front+1.2,pitch-4,24,'ada68e','stone')
            louver(a,y+31,front+1.4,pitch-8,20,OAK)
        else:
            wh=21 if double else min(height-9,30)
            t.lattice(a,y+wh/2+16,front+1.1,pitch-6,wh,(j+2)%4,style=='H')
            B(a,y+14,front+2,pitch-1,2.5,6,BEAM,'wood')
        if double:
            t.lattice(a,high-16,front+1.2,pitch-4,20,2)
            for k in (-1,0,1):
                B(a+k*pitch*.28,high-24,z+3,1.6,11,1.6,GILT,'gold')
    for j in range(baycount+1):
        a=x+(j-.5*baycount)*pitch
        B(a,y+h*.5+3,front+4,4.2,h-5,4.8,timber,'wood')
        if style!='W':
            B(a,y+8.4,front+4,6,5.5,6,'999387','stone')
            L((a,high-13,front+5),(a,high,front+17),2.8,OAK,'wood')
        if style in ('C','H'):t.dougong(a,high-2,front+5,13)
    if double:
        B(x,high-32,front+8,width+10,3,18,OAK,'wood')
        B(x,high-30,z+3,width+10,2.4,3,APRICOT,'wood')
        B(x,high-19,z+3,width+12,2.2,2.7,RED,'wood')
        for a in range(-4,5):
            B(x+a*width/8,high-24,z+3,3.2,15,3.2,RED,'wood')
            B(x+a*width/8,high-17,z+3,4,1.65,4,GILT,'gold')
        for i in range(ceil(width/5)):
            a=x-width/2+i*5
            L((a,high-32,z),(a,high-38,z+17),4.8,COBALT,1.8,'roof')
    for signum in [-1,1]:
        xx=x+signum*(width*.5-1.8)
        for j in range(3):
            a=cy-6+(j-1)*(depth-16)/3
            B(xx,y+32,a,2,24,(depth-18)*.23,BEAM,'wood')
            B(xx+signum,y+32,a,1.2,21,(depth-18)*.21,'dcc195','paper' if j%2==0 else 'plaster')
            for k in [-1,0,1]:B(xx+1.8*signum,y+32,a+k*(depth-17)*.055,1.2,21,1.5,BEAM,'wood')
            if style!='W':B(xx,y+h/2,a-(depth-18)/6,4.5,h,4.5,timber,'wood')
        B(xx,high-5,cy-4,5,6,depth+4,timber,'wood')
    for dh,w,c in [(1,9,BEAM),(4,11,OAK)]:
        B(x,high+dh,cy,width+w,3.2,depth+w,c,'wood')
    B(x,high-4,front+5,width+1,7,5,timber,'wood')
    B(x,high-8.1,front+6,width+3,1.7,5.9,APRICOT,'wood')
    if style=='S':
        for a in (-.25,.25):
            tiled(x+width*a,high+5,cy,width*.5+7,depth+19,24,tintkey)
            louver(x+width*a,high-9,front+10,width*.43,13,APRICOT)
        B(x,high+7,cy,4,15,depth+16,DARK,'wood')
    elif style in 'HC':
        t.roof(x,high+6,cy,width+25,depth+22,31 if double else 26,tintkey,1,11)
    else:
        tiled(x,high+6,cy,width+(1 if style=='W' else 16),depth+15,30 if style=='W' else 25,tintkey,style=='W')
    if sign:
        sy=high-(36 if double else 10)
        placard(x,sy,z+6,max(38,len(sign)*16),16,sign,SUN,INDIGO if style!='P' else JADE)
    for side in (-1,1):
        a=x+pitch*.94*side
        start=high-(33 if double else 0)
        L((a,start+2,z+6),(a,start-12,z+6),.92,BEAM,'wood')
        small_lamp(a,start-15,z+6,4.9,'ea572e' if style!='P' else 'ffba63',side==1)
    # Grow climbers only on the western lime plaster.
    if x<750:
        for j in [-1,1]:
            a=x+j*(width/2-8)
            for k in range(4):
                u=a-j*k*3
                orchard.trail(m,(u,high-3,front+7),(u+roll(-3,3),high-roll(15,35),front+8),7,'tea',rand,k==0)
            t.vase(a,y+6,z-3,5.8,t.JADE)
            t.spray(a,y+15,z-3,10)


def screen(x,z,u,v,h):
    group('screen',x,z)
    y=altitude(x,z)
    a,b=(x+u)/2,(z+v)/2
    w=hypot(x-u,z-v)
    turn=atan2(v-z,u-x)
    B(a,y+h/2,b,w,h,6,'e3d9bc',turn,'plaster')
    for dh,wide,depth,c,k in [(5,10,8,'7f8379','slate'),(h,2,10,INDIGO,'roof'),(h+2,2.3,7,COBALT,'roof')]:
        B(a,y+dh,b,w+1,wide,depth,c,turn,k)
    n=max(1,round(w/49))
    for i in range(n+1):
        xx=x+(u-x)*i/n; zz=z+(v-z)*i/n
        B(xx,y+h*.5,zz,8,h+3,8,MORTAR,'plaster')
        B(xx,y+h+2.8,zz,10,2.3,10,INDIGO,'roof')
    for i in range(round(w/5)):
        xx=x+(i+.5)*cos(turn)*5; zz=z+(i+.5)*sin(turn)*5
        B(xx,y+h+2,zz,3.6,1.7,11,tint(COBALT,roll(-11,13)),turn,'roof')
    if z==v and h>=27:
        for i in range(n):
            xx=x+(i+.5)*w/n
            t.panel(xx,y+h*.59,z+3.1,17,14,INDIGO,'wood')
            for j in range(4):t.panel(xx+(j-1.5)*4,y+h*.59,z+3.24,2.6,11,'d5bd8e','paper')
            t.panel(xx,y+h*.59,z+3.5,17,1.4,BEAM,'wood')
            if xx<750:
                for j in [-1,1]:
                    orchard.trail(m,(xx+j*11,y+h+2,z+6),(xx+j*13,y+h-10,z+7),5,'fern',rand,True)


def moon_gate(x,z,r,label):
    group('roundGate',x,z)
    for j in range(44):
        a=j*tau/44; b=(j+1)*tau/44
        def p(q,k,d):
            return x+cos(q)*k,r*.68+sin(q)*k,z+d
        def outer(q):return min((r+12)/(abs(cos(q))+.001),(r+9)/(abs(sin(q))+.001))
        if sin((a+b)/2)<-.75:continue
        Q(p(a,r+5,4),p(b,r+5,4),p(b,outer(b),4),p(a,outer(a),4),MORTAR,'plaster')
        Q(p(a,r,5),p(b,r,5),p(b,r,-5),p(a,r,-5),SLATE,'stone')
        Q(p(a,r+5,4),p(b,r+5,4),p(b,r+5,-4),p(a,r+5,-4),MORTAR,'plaster')
    t.ring(x,r*.68,z+5.3,r+6,6,INDIGO,44,'slate')
    t.ring(x,r*.68,z+5.6,r+4,1.2,GILT,44)
    for sign in (-1,1):
        xx=x+sign*(r+8)
        B(xx,22,z,10,44,10,MORTAR,'plaster')
        B(xx,6,z,11,12,11,SLATE,'stone')
        B(xx,45,z,14,3,15,INDIGO,'roof')
        small_lamp(xx,34,z+10,4.2,'ea5a2c',sign==1)
        B(xx,41,z+6,2.2,2.2,14,BEAM,'wood')
    placard(x,r*1.68+5,z+6,44,13,label)


def stairs():
    # Cut-stone courses and balusters along the platform.
    group('terrace',2408,1180)
    for x in (2326,2385,2443,2612,2679,2743):
        group('upperMargin',x,1193)
        for j in range(5):
            a=x+roll(-18,18); z=roll(1163,1223)
            E(a,5,z,14,roll(9,21),13,'85816b',6,3,'stone')
            orchard.crown(m,a-2,15,z,17,12,15,pick(['fern','tea','mint']),1)
        if x in (2385,2679):t.bamboo(x,1198,75,5)
    for sign in (-1,1):
        xa,xb=((2410,2486) if sign<0 else (2574,3000))
        for i in range(5):
            a=xa
            while a<xb-1:
                u=min(xb-a,roll(18,34))
                B(a+u/2,3.9+8.3*i,1249,u-.4,7.9,5.8,tint('958979',roll(-12,11)),'stone')
                a+=u
        B((xa+xb)/2,43,1250,xb-xa+3,4,10,MARBLE,'stone')
    for z0,z1 in [(1250,1280),(1364,1547),(1621,1868),(1948,2390)]:
        for i in range(5):
            a=z0
            while a<z1-1:
                u=min(z1-a,roll(16,31))
                B(2408,3.9+8.3*i,a+u/2,6,7.9,u-.55,tint('998c76',roll(-14,12)),'stone')
                a+=u
        B(2409,43,(z0+z1)/2,12,4,z1-z0+2,MARBLE,'stone')
        w.railing((2410,44,z0),(2410,44,z1),True,36)
    for z,d in STAIRS+((1150,88),):
        north=z==1150
        def p(t,h,u):
            return (2530+u,t*42+h,z+100*t) if north else (2310+t*100,t*42+h,z+u)
        group('stair',2400,z)
        for j in range(16):
            u=(j+.5)/16
            B(*p(u,-1.2-u*21,0),d if north else 6.4,2.4+42*u,6.4 if north else d,'b09070','stone')
            for k in (-1,1):
                B(*p(u,.6,k*d/4),d*.5-.47 if north else 6.45,1.3,
                  6.45 if north else d*.5-.47,tint('dac398',roll(-11,9)),'stone')
        for sign in (-1,1):
            c=sign*(d*.5-1)
            L(p(0,-4,c),p(1,-4,c),7.5,SLATE,14,'stone')
            L(p(0,3,c),p(1,3,c),8,MARBLE,2,'stone')
            w.railing(p(0,3,c),p(1,3,c),True,31)
    for z in (1430,1729,2030):
        group("embankment",2368,z)
        for j in range(11):
            x=roll(2322,2397)
            zz=z+roll(-38,38)
            r=roll(10,23)
            E(x,7,zz,r,roll(8,23),r*.78,SLATE,7,3,'stone')
            orchard.crown(m,x-3,17,zz,r*.84,11,r*.83,pick(['fern','jade','moss']),0)
        t.bamboo(2355,z,90,4)


def bridge(x,wid,end,h):
    group('span',x,end)
    fest=x==1150
    stone=x==220
    n=32 if fest else 17
    d=end-1430
    plank='9c5b32' if x!=690 else '82523a'
    hand=MARBLE if stone else 'bb3930' if fest else OAK
    hh=wid/2
    def p(i,dx=0,dy=0):
        u=i/n
        return x+dx,4*h*u*(1-u)+dy,1430+u*d
    for j in range(n):
        shade=tint('c6b495' if stone else plank,roll(-13,14))
        Q(p(j,-hh,-1),p(j+1,-hh,-1),p(j+1,hh,-1),p(j,hh,-1),DARK,'stone' if stone else 'wood')
        for a,b in ((-hh,-4),(-4,hh)) if stone else ((-hh,hh),):
            Q(p(j+.02,a+.2),p(j+.98,a+.2),p(j+.98,b-.2),p(j+.02,b-.2),shade,'stone' if stone else 'wood')
            Q(p(j+.02,a+.2,.09),p(j+.11,a+.2,.09),p(j+.11,b-.2,.09),p(j+.02,b-.2,.09),tint(shade,20),'stone' if stone else 'wood')
        for side in (-1,1):
            c=(hh-2)*side
            below=13 if not stone else 20+18*(2*j/n-1)**2
            Q(p(j,c,-below),p(j,c),p(j+1,c),p(j+1,c,-below),tint(SLATE if stone else BEAM,roll(-10,12)),'stone' if stone else 'wood')
            L(p(j,c,1),p(j+1,c,1),5,hand,3,'stone' if stone else 'wood')
            L(p(j,c,15),p(j+1,c,15),3.1,hand,2.8,'stone' if stone else 'wood')
            L(p(j,c,7),p(j+1,c,7),1.9,'b3ac96' if stone else BEAM,'stone' if stone else 'wood')
            L(p(j,c+side*2,-4),p(j+1,c+side*2,-4),2.1,MARBLE if stone else APRICOT,'stone' if stone else 'wood')
            if fest:
                L(p(j,c,16.6),p(j+1,c,16.6),1.23,GILT,'gold')
                L(p(j,c,6),p(j+1,c,14),1.4,APRICOT,'wood')
            a,b,z=p(j+.5,c-side*5)
            B(a,b+.22,z,1.4,.38,1.4,GILT if fest else BEAM,'gold' if fest else 'wood')
            if j%3==0 or j==n-1:
                for q in ((j,n) if j==n-1 else (j,)):
                    if not stone and q%6==0:
                        xx,top,zz=p(q,c)
                        B(xx,(top-24)/2,zz,5.5,24+top,5.5,BEAM,'wood')
                    B(*p(q,c,10),4,20,4,hand,'stone' if stone else 'wood')
                    B(*p(q,c,20),5.4,2.4,5.4,MARBLE if stone else GILT,'stone' if stone else 'gold')
                    E(*p(q,c,23),2.2,3.6,2.2,MARBLE if stone else GILT,6,3,'stone' if stone else 'gold')
    for side in (-1,1):
        c=(hh-2)*side
        for j in ((0,8,16,24,n) if fest else (0,n)):
            xx,yy,zz=p(j,c)
            if fest:
                B(xx,yy+31,zz,3.1,62,3.1,RED,'wood')
                B(xx+side*5,yy+59,zz,15,2.3,3.4,GILT,'gold')
                L((xx,yy+49,zz),(xx+side*9,yy+58,zz),1.9,BEAM,'wood')
                B(xx,yy+63,zz,5.2,3,5.2,APRICOT,'wood')
                small_lamp(xx+side*10,yy+50,zz,5.4,'ec4726',j%16==0)
                if j:wire(p(j-8,c,59),p(j,c,59),3,7.5,3.25)
            elif stone:t.chime(xx,yy+21,zz+2,7)
            else:small_lamp(xx,yy+25,zz,4,'ff8b26')


def pier(x,z,a,b):
    group('pier',x,z)
    along=(a-x)>(b-z)
    n=ceil((b-z if along else a-x)/8)
    u,d=a-x,b-z
    for j in range(n):
        y=roll(-.22,.18)
        xx=x+u*(.5 if along else (j+.5)/n)
        zz=z+d*((j+.5)/n if along else .5)
        B(xx,y-1.15,zz,u if along else u/n-.38,2.3,d/n-.38 if along else d,tint('955730',roll(-11,14)),'wood')
        for sign in (-1,1):
            px=xx+sign*(u/2-8) if along else xx
            pz=zz if along else zz+sign*(d/2-8)
            patch(px,pz,y+.09,1.42,1.42,DARK,'gold')
    for i in (-1,1):
        line=z+d*.5+(d*.5-5)*i
        n=max(1,round(u/66))
        B(x+u*.5,-4,line,u+2,5,6,BEAM,'wood')
        for j in range(n+1):
            xx=x+6+j*(u-12)/n
            if x==1660 and j not in (0,n) and i==1 and (1710<xx<1810 or 1974<xx<2167):continue
            if i<0 and z in (1429,1479,1860,1946):continue
            t.pole(xx,-25,line,33,3.6,'50372f',7,mat='wood')
            for k in range(3):t.pole(xx,3+1.2*k,line,1,3.94,'ceac73',7)
    if d>104:
        for side in (-1,1):
            xx=x+u/2+side*(u/2-6)
            B(xx,-4.3,z+d/2,7,5,d,BEAM,'wood')


def theatre():
    x=1150
    group('theatre',x,1240)
    # Painted drum-shaped podium, deep stage and two independently roofed wings.
    B(x,9,1199,248,18,128,'a66036','wood')
    for y,h,off,c in [(3,5,3,SLATE),(10,7,0,RED),(15,2,2,GILT),(18,3,5,BEAM)]:
        B(x,y,1201,248+off,h,128+off,c,'wood' if c!=GILT else 'gold')
    for j in range(17):
        B(x,20,1139+j*7.5,247,1.25,7.22,tint('ae6840',roll(-14,14)),'wood')
    for j in range(9):
        a=x+(j-4)*25
        t.panel(a,9.6,1266.1,18,7.1,BEAM,'wood')
        t.ring(a,9.6,1266.6,3.4,1.09,GILT,10)
    B(x,61,1155,215,88,27,'773031','wood')
    B(x,51,1189,153,74,4,'633337','wood')
    # A moonlit painted river inside the stage.
    t.panel(x,55,1192,146,66,'294960','brocade')
    for j in range(6):
        a=j*pi/3
        t.ring(x,56,1193.8,24-j*2,2.2,'ffce65',38,'glow' if j>2 else 'gold')
    F([(x+cos(j*tau/32)*14,56+sin(j*tau/32)*14,1193.87) for j in range(32)],RICE,'paper')
    for k in range(3):
        for j in range(11):
            a=x-70+j*12.5
            y=25+10*(2-k)+roll(-4,6)
            F([(a-19,22,1194+k*.32),(a-8,y-7,1194+k*.32),(a+4,y+3,1194+k*.32),
               (a+18,22,1194+k*.32)],pick([('537d86','418289'),('2d6766','25676b'),('164456','253e4a')][k]),'brocade')
        for j in range(20):
            t.panel(x+roll(-61,61),roll(22,26),1195.3,roll(2,9),.58,pick([GILT,MINT,MARBLE]),'gold')
    for side in (-1,1):
        xx=x+side*97
        B(xx,58,1182,48,76,84,'cb7553','plaster')
        t.lattice(xx,69,1225,34,31,2,True)
        t.lattice(xx,38,1225,36,24,3)
        for j in range(3):t.column(xx+(j-1)*21,20,1240,70,2.9,RED)
        t.roof(xx,92,1194,83,121,27,'rust',1,12)
        # The velvet tabs bunch into tied folds and spill out over the wings.
        for j in range(10):
            def p(a,u):
                fold=sin(a*2.4)
                k=42+23*u+6*sin(u*pi)
                return x+side*(k+a*(3.6-2.4*sin(pi*u))),98-74*u+2.6*fold*u,1239+3.4*fold+6*sin(u*pi)
            for q in range(8):
                a=q/8; b=(q+1)/8
                Q(p(j,a),p(j+1,a),p(j+1,b),p(j,b),tint('a92133',sin(2.4*j)*29),'silk')
            L(p(j,.61),p(j+1,.61),3,GILT,'gold')
            L(p(j,1),p(j+1,1),1.45,SUN,'gold')
        t.column(x+side*72,19,1249,90,4.6,RED)
        t.dougong(x+side*72,108,1250,23)
        for j in range(2):
            a=x+side*(90+22*j)
            L((a,87,1253),(a,75,1253),1,GILT,'gold')
            t.lamp(a,68,1253,6.8,'ed4b25',True)
        B(xx,28,1257,41,2.7,3,RED,'wood')
        for j in range(6):B(xx+7*(j-2.5),24,1257,2,10,2,GILT,'gold')
        t.vase(xx+7,20,1245,7,MINT,2)
    # Tall central pavilion and a second golden crown above the proscenium.
    B(x,102,1201,156,18,113,BEAM,'wood')
    for j in range(-4,5):t.dougong(x+j*17,108,1257,14)
    t.roof(x,113,1193,190,149,45,'king',1,16)
    for j in (-1,1):
        t.chime(x+j*83,116,1265,12)
        t.column(x+j*32,149,1193,20,2.6,RED,0)
    B(x,157,1189,65,16,34,RED,'wood')
    t.roof(x,165,1190,99,58,21,'rust',1,11)
    L((x,183,1190),(x,199,1190),2.4,GILT,'gold')
    E(x,197,1190,5.76,6.8,5.76,SUN,9,4,'gold')
    B(x,93,1256,146,9,8,INDIGO,'brocade')
    for j in (-1,1):
        a=x+48*j
        t.ring(a,93,1261,4,1,GILT,12)
        for k in range(10):
            xx=a+11*j+k*.9*j
            t.panel(xx,93,1261,1,3+3*sin(k),GILT,'gold')
    placard(x,97,1264,76,23,'听潮台',SUN,'29273c')
    m.light(x,50,1232,'ff9246',94,1.14)
    wire((1014,89,1261),(1286,89,1261),12,7,3.3)


def build(town,waterward):
    """Append only; never save, reset the caller's geometry or reseed its streets."""
    global t,w,m,G,B,Q,F,T,E,L,C,rand,pick,roll,tint
    t,w=town,waterward
    m=t.m
    G,B,Q,F,T,E,L,C=m.group,m.box,m.quad,m.face,m.tri,m.ell,m.beam,m.tube
    tint=t.tint
    rand=Random(419014)
    pick,roll=rand.choice,rand.uniform
    tm,wm,prev=t.rng.getstate(),w.rand.getstate(),m.current
    try:
        t.rng.seed(441557)
        w.rand.seed(882311)
        terrain()
        stairs()
        for r in HOUSES:house(*r)
        for r in WALLS:screen(*r)
        moon_gate(420,1241,31,'浣花里')
        moon_gate(420,1764,30,'听泉')
        for r in BRIDGES:bridge(*r)
        for r in PIERS:pier(*r)
        theatre()
        shipping()
        kiln()
        street_furniture()
        for r in GROVES:tree(*r)
        streams()
        lived_in()
        horizon()
    finally:
        t.rng.setstate(tm)
        w.rand.setstate(wm)
        G(prev)


def sail(x,y,z,height,r,col,emblem=False):
    """A junk sail with sewn bamboo battens, a bellying luff and a forked pennant."""
    L((x,y,z),(x,y+height+11,z),3.3,BEAM,'wood')
    L((x,y+height+8,z),(x+40,y+height+8,z),1.35,GILT,'gold')
    E(x,y+height+11,z,2.55,4,2.55,GILT,7,3,'gold')
    for j in range(12):
        def flag(k,v):
            return x+k*3.7,y+height+7.8-v*(12-4*(k/12)**3)+sin(k*.8),z+sin(k*1.12)*3.6
        for u,v,c in ((0,.13,GILT),(.13,.91,RED),(.91,1,SUN)):
            Q(flag(j,u),flag(j+1,u),flag(j+1,v),flag(j,v),c,'silk')
    def p(s,t,h=0):
        # The peak leans forward; the foot sweeps back to the sheet.
        a=r*(.77+.25*t-.28*abs(t-.5))
        return (x+s*a-9+16*t+6*sin(pi*t),y+height*(.96-.74*t)+s*(7-14*t)+5*s*s,
                z+4+16*sin(pi*t)+8*(1-s*s)+1.35*sin(t*8*pi)+h)
    for j in range(8):
        u,v=j/8,(j+1)/8
        for m0 in range(12):
            a,b=m0/6-1,(m0+1)/6-1
            for c,d in [(u,u+.041),(u+.041,v)]:
                color=tint(col,(7 if c>u else -6)+6*sin(a*3))
                if (j in (0,7) and c==u) or m0 in (0,11):color=GILT
                Q(p(a,c),p(b,c),p(b,d),p(a,d),color,'silk')
            L(p(a,u,1),p(b,u,1),1.12,BEAM,'wood')
            if j==7:L(p(a,v,1),p(b,v,1),1.7,GILT,'gold')
        for side in (-1,1):
            L(p(side,u),p(side,v),1.9,OAK,'wood')
            L(p(side,u),p(side*1.14,u),1.2,BEAM,'wood')
            L(p(side*1.14,u),p(side*1.14,v),.65,RICE,'silk')
    for side in (-1,1):
        L((x,y+height+6,z),p(side,0),.79,'e0c28a','silk')
        L(p(side,1),(x+side*r*1.42,y,z-9),.87,'e1c588','silk')
        L((x,y+height*.84,z),(x+side*r*1.21,y,z-19),.86,'d9b979','silk')
    if emblem:
        # Sun wheel painted in the curved coordinates of the canvas.
        def mark(a,s):
            return p(cos(a)*s*.47,.48+sin(a)*s*.18,2.1)
        for j in range(32):
            a,b=j*pi/16,(j+1)*pi/16
            Q(mark(a,1),mark(a,.88),mark(b,.88),mark(b,1),RICE,'silk')
            T(mark(a,.44),mark(b,.44),mark(a,0),SUN,'silk')
        for j in range(8):
            a=j*pi/4
            T(mark(a,.82),mark(a-.2,.51),mark(a+.2,.51),RICE,'silk')


def vessel(x,z,width,frame=False):
    """A launched twin-masted trader and a second keel laid out on trestles."""
    group('slipway' if frame else 'vessel',x,z)
    half=width*.5
    base=10 if frame else -23
    def p(k,side,b):
        q=k*2-1
        rise=13*q**4+(9 if q>.0 else 4)*q**6
        reach=(1-abs(q)**2.8)*width*.116+3
        return (x+q*(half-9*(1-b)), base+rise+b*29,z+side*reach*(.39+.61*b))
    n=21
    for j in range(n):
        u,v=j/n,(j+1)/n
        if frame and j%4==2:
            a,_,_=p(u,0,0)
            B(a,5.2,z,6,10.4,81,BEAM,'wood')
            for s in (-1,1):L((a,7,z+s*37),p(u,s,.62),4,OAK,'wood')
        if not frame:
            Q(p(u,-1,1),p(v,-1,1),p(v,1,1),p(u,1,1),tint('975330',roll(-12,12)),'wood')
        L(p(u,0,0),p(v,0,0),4.2,BEAM,'wood')
        for side in (-1,1):
            if frame:
                L(p(u,0,0),p(u,side,0),2.8,BEAM,'wood')
                for k in range(3):
                    L(p(u,side,k/3),p(u,side,(k+1)/3),3.7,OAK,'wood')
                if j%2==0:L(p(u,side,1),p(u,side,1.32),3.1,APRICOT,'wood')
            else:
                L(p(u,side,1),p(u,side,1.29),1.9,RED,'wood')
                L(p(u,side,1.29),p(v,side,1.29),2.6,APRICOT,'wood')
            L(p(u,side,1),p(v,side,1),2.7,BEAM if frame else GILT,'wood')
            for lane in range(6):
                if frame and lane>1 and 1<j<n-3:continue
                a,b=lane/6,(lane+1)/6
                c=pick(['6a3f2b','704333','8c422d']) if frame else ('452f33','5e3227','88392c','ca7b34','8e2a29','2e4649')[lane]
                Q(p(u,side,a),p(u,side,b),p(v,side,b),p(v,side,a),tint(c,roll(-9,10)),'wood')
    if frame:
        for j in range(6):
            B(x-8+j*1.4,2.4+j*1.4,z+33,126,2.1,5,APRICOT if j%2 else OAK,.02*j,'wood')
        # Pulley frames and props. A hanging lantern identifies the busy slip.
        for sx in (-1,1):
            a=x+sx*76
            for sz in (-1,1):
                B(a,38,z+sz*36,4.2,76,4.2,BEAM,'wood')
                L((a+21*sx,0,z+sz*36),(a,32,z+sz*36),3.1,OAK,'wood')
                B(a,66,z+sz*36,6,3.8,6,APRICOT,'wood')
            B(a,73,z,5,5,89,OAK,'wood')
            for sz in (-1,1):L((a,72,z),(a,30,z+24*sz),1.3,MARBLE,'silk')
            small_lamp(a,64,z+41,4.1,'ff932f',sx==-1)
        return
    # A raised aftercastle, cabin, sculling sweeps and carved fish eyes.
    a=x-90
    B(a,13,z,57,13,43,BEAM,'wood')
    B(a,20,z,62,4,45,APRICOT,'wood')
    B(a,34,z,53,26,35,RED,'wood')
    t.lattice(a,36,z+18,44,15,2,True)
    t.roof(a,48,z,79,62,19,'reed',1,9)
    for side in (-1,1):
        small_lamp(a+side*25,42,z+24,4.8,'e84428',True)
        B(x+96*side,13,z,24,5,22,BEAM,'wood')
    for j in range(6):
        a=x+(j-2)*26
        if j<5:t.chest(a,6,z+11,13)
        L((a,14,z+22),(a-22,-19,z+55),2.1,BEAM,'wood')
        L((a-18,-13,z+49),(a-27,-23,z+61),5.4,OAK,2.3,'wood')
    sail(x-55,6,z,141,46,'be4625',True)
    sail(x+83,9,z,109,39,'e38831')
    for j in range(4):
        a=x+113+j*6
        L((a,15+j*5,z),(a+6,18+(j+1)*5,z),5.5,GILT,'gold')
    L((x+137,34,z),(x+157,52,z),5,GILT,'gold')
    E(x+156,52,z,5,6,5,SUN,8,4,'gold')
    wire((x-99,55,z+22),(x+113,43,z+17),8,10,3.6)
    m.light(x+45,23,z+31,'ff8742',84,.9)


def crane(x,z,d):
    group('crane',x,z)
    t.pole(x,0,z,5,17,SLATE,10,mat='stone')
    t.pole(x,5,z,7,14,OAK,10,mat='wood')
    t.pole(x,12,z,91,5.1,BEAM,8,4.1,'wood')
    for dy in [13,19,68,87,99]:
        t.pole(x,dy,z,2.6,5.8,GILT,8,mat='gold')
    for side in (-1,1):
        L((x+side*17,2,z),(x,36,z),4,OAK,'wood')
        L((x-23*d,65,z+side*3),(x+67*d,88,z+side*3),4,APRICOT,'wood')
        L((x,101,z+side*4),(x+62*d,88,z+side*4),1.2,'e5c89a','silk')
    L((x,32,z),(x+d*46,83,z),4.2,OAK,'wood')
    B(x-17*d,62,z,14,13,15,SLATE,'stone')
    t.ring(x,32,z+7,11,2.5,BEAM,22,'wood')
    for j in range(4):
        a=pi*j/4
        L((x-10*cos(a),32-10*sin(a),z+7),(x+10*cos(a),32+10*sin(a),z+7),1.4,APRICOT,'wood')
    a=x+60*d
    for dx in (-2,2):L((a+dx,86,z),(a+dx,45,z),1,'ebc89c','silk')
    for dy in [86,45]:
        C((a,dy,z-4),(a,dy,z+4),4,DARK,8,mat='wood')
        t.ring(a,dy,z+4.25,3.1,1.3,GILT,12)
    t.ring(a,39,z+1,4,1.4,SLATE,12,'slate',-.47,5.32)
    small_lamp(x-12*d,52,z,4,'ee542b',True)


def shipping():
    for r in CRANES:crane(*r)
    vessel(1754,1306,216,True)
    vessel(1965,1650,274)
    for x,z,d in CARGO:
        group('cargo',x,z)
        for j in range(max(1,round(d/19))):
            a=x-d/2+10+j*19
            c=pick([OAK,DARK,COBALT])
            if (x+j)%3==0:
                t.pole(a,0,z,21,7,OAK,9,mat='wood')
                for h in (2,16,20):t.pole(a,h,z,1.4,7.5,BEAM,9,mat='wood')
                for h in (19,21,23):t.band(a,h,z,7,1.5,'d2a75e',15,'silk')
            else:
                t.chest(a,0,z,17,.11*(-1)**j)
                if j%2:
                    t.chest(a,12.6,z,16,-.074)
                    t.panel(a,18,z+7.44,6,6,RICE,'paper')
                    t.panel(a,18,z+7.79,2.36,2.36,RED,'silk')
                else:
                    for k in range(3):
                        C((a-9,15+k*4,z),(a+9,15+k*4,z),2.5,tint(c,k*25),8,mat='silk')
    for x,z,width,c,rig in ((493,1501,105,COBALT,False),(817,1483,112,'bf6837',False),
              (1372,1495,107,JADE,False),(1908,1964,109,JADE,True),
              (1878,2053,115,COBALT,False),(2140,2006,115,'cd682f',False),(1643,2121,115,RED,True),
              (2131,2171,117,JADE,True),(1940,2248,126,RED,False),(1634,2319,126,JADE,False)):
        w.skiff(x,z,width,c,rig)


def kiln():
    x,y,z=2530,42,1491
    group('dragonKiln',x,z)
    # The kiln climbs toward the paired kiln stacks. Thick stepped firebrick
    # arches, their cracked courses, and individual iron hoops catch the light.
    for i in range(4):
        r=51-4*i
        zz=z-i*32
        e=y+16+i*10
        B(x,(e+y)*.5,zz-17,r*2,e-y,36,tint('894c34',-3*i),'slate')
        def point(k,depth=0,dr=0):
            a=pi*k/22
            return x+(r+dr)*cos(a),e+(r+dr)*sin(a)*.89+.12*depth,zz-depth
        for j in range(22):
            F([(x,e,zz),point(j),point(j+1)],'80432f','slate')
            for k in range(5):
                u,v=k*7,k*7+7
                hue=tint('af6241',roll(-21,12)-i*6)
                Q(point(j,u),point(j,v),point(j+1,v),point(j+1,u),hue,'slate')
                Q(point(j+.025,u,1),point(j+.025,v-.4,1),point(j+.975,v-.4,1),point(j+.975,u,1),hue,'stone')
            for k in (2,24):
                L(point(j,k,1.3),point(j+1,k,1.3),2.6,'442e31',1.8,'slate')
        for side in (-1,1):
            a=x+side*(r-5)
            B(a,(e+y)*.5+4,zz-14,13,e-y+8,21,tint('97563a',roll(-11,12)),'stone')
            B(a,e+9,zz-14,16,3,23,'553d3b','slate')
    # Dark recess, ember bed and the round firebrick mouth.
    for i in range(15):
        a,b=i*pi/15,(i+1)*pi/15
        s=x+35*cos((a+b)/2); q=y+14+31*sin((a+b)/2)
        B(s,q,z+1.1,6.7,5.9,4,'9d5838','stone')
    for r,c,d in [(27,'603233',1.5),(21,'351f29',2),(16,'792820',2.4),(13,'ef3921',2.6)]:
        F([(x+r*cos(pi*k/28),y+12+sin(pi*k/28)*r,z+d) for k in range(29)],c,'glow' if r==13 else 'slate')
        t.panel(x,y+6,z+d,2*r,12,c,'glow' if r==13 else 'slate')
    for j in range(19):
        a,b=j*pi/19,(j+1)*pi/19
        t.ring(x,y+12,z+3.4,31,9,tint('d08754',roll(-21,17)),1,'stone',a+.007,b-a-.014)
    for j in range(35):
        dx=roll(-13,13)
        yy=roll(1,15)
        T((x+dx-3,y+1,z+3),(x+dx+2,y+1,z+3),(x+dx+roll(-3,3),y+yy,z+3),pick(['ff8b22','ffeb79','ff4e1f']),'glow')
    for j in range(-2,3):
        B(x+j*5,y+8,z+4.2,.9,16,.8,DARK,'slate')
    B(x,y+3,z+5,35,6,12,'542d2c','slate')
    B(x,y+7,z+6,36,2.5,13,'7f3e29','stone')
    for j in range(8):
        E(x-13+4*j,y+9,z+7,2,1.4,1.9,pick(['ffb039','fe5a21','ffdd73']),6,3,'glow')
    m.light(x,y+20,z+13,'ff6823',118,1.8)
    for side in (-1,1):
        xx=x+side*23
        zz=z-117+side*11
        h=(162 if side<0 else 123)
        n=round((h-49)/6.7)
        for i in range(n):
            r=18-6*i/n
            t.pole(xx,y+49+i*6.7,zz,6.8,r,tint('9d573d',roll(-14,11)),12,r-6/n,'slate')
            t.pole(xx,y+49+i*6.7,zz,1,r+.22,'5d3631',12,mat='slate')
            for j in range(10):
                a=(j+i*.5)*tau/10
                B(xx+r*cos(a),y+52.4+i*6.7,zz+r*sin(a),.6,6.3,.7,'523633','stone')
        for dh,r in [(0,16),(4,18),(8,16),(12,17)]:t.pole(xx,y+h-2+dh,zz,4.5,r,BRICK if dh%8 else BEAM,12,mat='stone')
        t.circle(xx,y+h+14.57,zz,13,0,'341f2c',16,'stone')
        for j in range(11):
            a=j*tau/11
            t.pole(xx+cos(a)*15,y+h+12,zz+sin(a)*15,8,2.3,'985a37',5,mat='stone')
        for dh in (0,32):
            t.pole(xx,y+81+dh,zz,2.8,17.3-dh*.043,DARK,12,mat='slate')
        a=x+side*45
        B(a,y+19,z+3,5,38,6,BEAM,'wood')
        t.chime(a,y+34,z+9,6)
    placard(x,y+53,z+2,63,16,'青瓷窑',RICE,'296565')
    for j in range(7):
        for k in range(7-j//2):
            a=2626+(k-3+j*.18)*7
            zz=1454+roll(-3,3)
            C((a,45+j*6,zz-29),(a,45+j*6,zz+24),3.42,BEAM,7,mat='wood')
            C((a,45+j*6,zz+24),(a,45+j*6,zz+24.37),2.88,tint('d49655',roll(-18,12)),7,mat='wood')
    for x,z in RACKS:
        group('rack',x,z)
        for j in (-1,1):
            for k in (-1,1):
                B(x+44*j,61,z+8*k,2.5,38,2.5,BEAM,'wood')
            L((x+44*j,44,z-8),(x+44*j,68,z+8),2.3,OAK,'wood')
        for k in range(3):
            B(x,46+14*k,z,96,2,19,tint(OAK,roll(-16,17)),'wood')
            ware_row(x,47+14*k,z,85,7+k%2)
        ceramic(x-41,75,z,7,0,True)
    group('vase',2490,1862)
    for a in (-1,1):
        ceramic(2514+a*52,42,1848,13 if a<0 else 11,0,True)
        ceramic(2514+a*32,42,1845,7,2)


def tree(x,z,r,key,far=False):
    group('garden',x,z)
    y=altitude(x,z)
    h=r*roll(1.78,2.54)
    base=(x,y,z); elbow=(x-5,y+h*.37,z+3); neck=(x+4,y+h*.62,z)
    if far:
        C(base,neck,r*.11,BEAM,7,r*.063,'wood')
    else:
        orchard.trunk(m,base,elbow,neck,r*.135,key)
    for i in range(6 if far else 9):
        a=i*2.39
        u,v=cos(a),sin(a)
        k=r*roll(.38,.78)
        end=(x+u*k,y+h*(.61+.099*(i%4)),z+v*k)
        joint=(x+u*k*.54,end[1]-r*.25,z+v*k*.64)
        C(elbow if i%2 else neck,joint,r*.067,BEAM,5,r*.042,'wood')
        C(joint,end,r*.043,OAK,5,r*.022,'wood')
        sz=roll(.42,.68)*r
        orchard.crown(m,*end,sz,sz*.77,sz*.94,key,1+(i%3==0),int(i%4==0))
        if not far:
            orchard.crown(m,end[0]+v*sz*.5,end[1]+sz*.37,end[2]-u*sz*.38,sz*.7,sz*.44,sz*.65,key,1)
            if key=='willow':
                orchard.willow(m.parts[m.current,'leaf'],(end[0]+u*sz*.7,end[1],end[2]+v*sz*.7),a,34,0,rand)
    orchard.crown(m,x-4,y+h,z,r*.67,r*.47,r*.56,key,2)
    if far:return
    # A low, mossy planting bed and leaf litter that spills across the paving.
    for j in range(8):
        a=tau*j/8
        q=r*.35
        u=x+q*cos(a); v=z+q*sin(a)
        B(u,y+1.46,v,3.7,3.33,q*.78,tint('828478',roll(-12,9)),a,'stone')
        orchard.floor_rosette(m,u,y+2,v,roll(6,12),rand,'fern',8)
        if j%2:orchard.crown(m,u,y+6,v,12,7,9,pick(['tea','fern','moss']),0)
        if j%3==0:orchard.bloom(m,(u,y+8,v),2.2,orchard.BLOOMS[j%4],rand)
    for j in range(49):
        a=roll(0,tau); k=r*roll(.31,1.66)
        u=x+cos(a)*k; v=z+sin(a)*k*.66
        if abs(altitude(u,v)-y)>.1:continue
        patch(u,v,y+.72+j*.001,roll(1.1,2.8),roll(.76,1.61),orchard.band(key,rand.randint(2,5)),'grass',a)


def street_light(x,z):
    group('lamp',x,z)
    y=altitude(x,z)
    style=0 if x<750 else 1 if x<1580 else 2 if x<2280 else 3
    h=(44,59,42,39)[style]
    c=(BEAM,RED,OAK,JADE)[style]
    B(x,y+3,z,11,6,11,SLATE,'stone')
    B(x,y+6.5,z,12.3,2.3,12.3,MARBLE,'stone')
    B(x,y+h/2+4,z,3.1,h,3.1,c,'wood')
    for yy in [10,h-10,h-6,h+2]:B(x,y+yy,z,4.1,1.3,4.1,GILT,'gold')
    if style==3:
        # Square porcelain pagoda lantern on a stone base.
        B(x,y+h-3,z,10,16,10,'ffb459','glow')
        for i in (-1,1):
            for j in (-1,1):
                B(x+i*5,y+h-3,z+j*5,1.2,16,1.2,INDIGO,'slate')
        for yy in (h-12,h+5):B(x,y+yy,z,14,2.5,14,JADE,'roof')
        t.pole(x,y+h+5,z,7,12,JADE,4,2.7,'roof')
        E(x,y+h+13,z,1.94,2.57,1.94,GILT,6,3,'gold')
        m.light(x,y+h,z,'ffb865',70,.73)
        return
    B(x+5,y+h-2,z,25,2.4,2.5,OAK,'wood')
    L((x,y+h-14,z),(x+10,y+h-2,z),1.6,BEAM,'wood')
    L((x+14,y+h-2,z),(x+14,y+h-10,z),.86,GILT,'gold')
    t.lamp(x+14,y+h-15,z,5.5,'fd6231' if style==1 else 'fd9b37',True)
    if style==1:
        B(x,y+h+5,z,6,3,6,GILT,'gold')
        E(x,y+h+8,z,2.7,4,2.7,SUN,6,3,'gold')


def street_furniture():
    for j,(x,z,g) in enumerate(STALLS):t.stall(410+j,x,z,g,False)
    for x,z in TABLES:
        group('cafe',x,z)
        t.pole(x,0,z,12,4,BEAM,7,mat='wood')
        t.pole(x,12,z,2.6,15,OAK,10,mat='wood')
        t.band(x,14.65,z,14,1.7,APRICOT,12,'wood')
        for j in range(3):
            u,v=cos(j*tau/3),sin(j*tau/3)
            ceramic(x+7*u,14.7,z+7*v,2.2,j)
            a,b=x+21*u,z+21*v
            B(a,8,b,10,2.5,10,RED,'wood')
            for d in (-1,1):B(a+d*3.2,3.7,b,2.5,7,6.7,OAK,'wood')
        t.vase(x,14.7,z,3.1,MINT,2)
        if x in (893,1477,1028,1311,808):t.parasol(x-5,z-4,28,x%3)
    for x,z in LAMPS:street_light(x,z)
    for x,z,wid in LOOMS:
        group('dye',x,z)
        for sign in (-1,1):
            B(x+sign*wid*.5,21,z,3,42,3,OAK,'wood')
            B(x+sign*wid*.5,2,z,8,4,8,SLATE,'stone')
        B(x,39,z,wid+12,2.4,2.4,BEAM,'wood')
        n=round(wid/23)
        for j in range(n):
            a=x+wid*((j+.5)/n-.5)
            c=pick(['447686','d47c6e','e6b56a','6d9c83','5d6799'])
            h=roll(21,34)
            def p(k,v):
                return (a+(k/5-.5)*(wid/n-5)+v*v*2,39-h*v+sin(1.52*k)*v,
                        z+1.5+sin(k*2.5)+v*4)
            for k in range(5):
                for s,u in [(0,.5),(.5,.76),(.76,.86),(.86,1)]:
                    Q(p(k,s),p(k+1,s),p(k+1,u),p(k,u),RICE if s==.76 else tint(c,sin(2*k)*13),'silk')
    for x,z in ((1103,1881),(1100,1242),(1200,1242)):
        group('drum',x,z)
        y=20.7 if z==1242 else 0
        for a in (-1,1):
            B(x+a*11,y+8,z,4,16,22,RED,'wood')
            L((x+a*11,y+12,z),(x-a*11,y+3,z),2,GILT,'gold')
        C((x,y+25,z-9),(x,y+25,z+9),14.3,RED,14,mat='wood')
        C((x,y+25,z+9),(x,y+25,z+10),13.5,'efc78d',18,mat='silk')
        t.ring(x,y+25,z+10.12,11.4,1.3,BEAM,19,'wood')
        for k in range(14):
            a=tau*k/14
            t.panel(x+12*cos(a),y+25+12*sin(a),z+10.18,1.8,1.8,GILT,'gold')
        for a in (-1,1):L((x+a*18,y+13,z+10),(x+a*6,y+28,z+13),2.1,OAK,'wood')
    # A lantern canopy across the evening bazaar.
    group('lightCanopy',1140,1790)
    for a,b in [((742,1818),(972,1748)),((972,1748),(1176,1778)),((1176,1778),(1322,1787)),
                ((954,1961),(1180,2015)),((1180,2015),(1310,1976))]:
        for x,z in [a,b]:
            B(x,36,z,2.8,72,2.8,BEAM,'wood')
            B(x,71,z,5,3,5,GILT,'gold')
        wire((a[0],70,a[1]),(b[0],70,b[1]),round(hypot(a[0]-b[0],a[1]-b[1])/19),11,4.1)
    # Fish lanterns are offset from the bridge and the path.
    for x,z,y,d in [(968,1480,19,1),(1285,1534,25,-1),(1041,1635,6,1),(1344,1437,37,-1),
                    (1312,1821,59,-1),(1079,1810,62,1)]:
        group('koi',x,z)
        E(x,y,z,23,11,8,'e95728',13,6,'glow')
        for j in (-1,1):
            E(x+d*14,y+2,z+j*6,4.1,4.5,1.6,RICE,9,3,'glow')
            E(x+d*15,y+2,z+j*7.1,2,2.2,1.4,DARK,8,3)
            for i in range(4):
                u=x+d*(6-i*6)
                t.ring(u,y-.5,z+8.4,5,1.3,SUN,9,'gold',pi*.55,pi*.92)
            T((x-d*15,y,z),(x-d*37,y+j*15,z+1),(x-d*31,y,z),ROSE,'silk')
            L((x-d*16,y,z),(x-d*37,y+j*15,z+1),1.2,GILT,'gold')
        T((x+8*d,y+9,z),(x-14*d,y+17,z),(x-13*d,y+6,z),GILT,'gold')
        if z<1700:
            L((x,y-10,z),(x,-19,z),1.1,GILT,'gold')
            B(x,-18,z,20,4,11,BEAM,'wood')
        else:L((x,y+11,z),(x,74,z-33),.9,BEAM,'wood')
    group('lilypond',420,1839)
    for d,col in ((1,SLATE),(.94,MARBLE),(.85,JADE)):
        t.circle(420,2+7*(1-d)*4,1839,47*d,0,col,32,'stone',20*d)
    t.circle(420,6.4,1839,39,0,'318a7b',32,'slate',16)
    for j in range(16):
        a=j*2.38
        x,z=420+31*cos(a),1839+10*sin(a)
        t.circle(x,6.56+j*.02,z,4,0,'76993c',7,'leaf')
        if j%3==0:orchard.bloom(m,(x,9,z),3,orchard.BLOOMS[1],rand)


def streams():
    """Mats of reeds, little lotus lamps and coloured paper floats."""
    for x,z,r in ((70,1458,38),(311,1537,33),(577,1459,39),(819,1543,30),
                  (1055,1454,31),(1241,1661,29),(954,1616,27),(1325,1636,28),
                  (1595,1532,22),(2206,1670,20),(2230,1957,20),(1664,1990,25)):
        group('lilies',x,z)
        for j in range(21):
            a=tau*j/21
            u=x+r*roll(.44,1.15)*cos(a); v=z+r*roll(.19,.56)*sin(a)
            k=roll(3,7)
            yy=WATER+.77+.041*j
            c=pick(['437d53','8aa13e','548849','acc450','346f51'])
            for i in range(8):
                def p(k0):
                    return u+cos(a+k0)*k,yy+.48,v+sin(a+k0)*k*.81
                T((u,yy,v),p(i*.71),p((i+1)*.71),tint(c,roll(-8,11)),'leaf')
            if j%4==1:
                for i in range(8):
                    a=i*pi/4
                    t.blade(u,yy+.4,v,cos(a)*4,sin(a)*4,4,2.2,'fa94a5','leaf')
                    t.blade(u,yy+.4,v,cos(a)*2.9,sin(a)*2.9,6,1.7,'ffe6b7','leaf')
                E(u,yy+6,v,1.55,1.55,1.55,'ffd54a',6,2,'glow')
    for i,(x,z,u,v,n) in enumerate(((45,1440,174,1550,23),(265,1475,402,1550,24),
                                    (468,1447,633,1545,22),(734,1440,925,1544,33),
                                    (945,1443,1089,1672,61),(1213,1447,1353,1678,54),
                                    (1411,1511,1466,1551,5),(1562,1438,1612,1550,10),
                                    (1819,1689,2152,1767,16),(2072,1949,2203,2080,13))):
        group('floats',x,z,False)
        for j in range(n):
            xx=roll(x,u); zz=roll(z,v)
            if any(abs(xx-a)<d and abs(zz-b)<21 for a,b,d in ((493,1501,65),(817,1483,64),(1372,1495,62),(2140,2006,69))):continue
            k=roll(2.5,4.5)
            t.pole(xx,WATER+.04,zz,1,k,DARK,6,mat='wood')
            t.pole(xx,WATER+.86,zz,3,k*.59,'ed8023',6,k*.93,'glow')
            E(xx,WATER+4,zz,k*.54,k*.61,k*.54,'ffe57a',6,2,'glow')
            for m0 in range(3):
                patch(xx+roll(-3,3),zz+k+m0*2,WATER+.6,m0+2.7,.5,'dba859','glow')
    for x,z,d in ((14,1430,1),(118,1560,-1),(360,1560,-1),(592,1430,1),(807,1560,-1),
                  (943,1430,1),(1226,1690,-1),(1370,1430,1),(1532,1560,-1),
                  (1580,2040,1),(2235,1940,-1)):
        group('quayHerbs',x,z)
        for i in range(10):
            a=x+roll(-19,21)
            orchard.floor_rosette(m,a,.43,z-d*6,roll(6,12),rand,'fern',8)
            orchard.trail(m,(a,1,z+d*4),(a+3,-13,z+d*7),6,'moss',rand)
            if i%2==0:orchard.floor_rosette(m,a,-21.3,z+d*8,16,rand,'rush',11)


def planters(x,z,span,style):
    """Broken garden bed, no regular rows. The lichen climbs from the soil
    up the shaded faces of a few tall stones, not over every wall."""
    group('bed',x,z)
    y=altitude(x,z)
    n=max(3,round(span/12))
    for j in range(n):
        a=x+((j+.5)/n-.5)*span
        off=roll(-3,3)
        B(a,y+.7,z+off,span/n+2,2.2,14,'5e613d','stone')
        B(a,y+1.2,z+off+8,span/n+.5,3.4,3.2,tint('928879',roll(-11,10)),roll(-.14,.14),'stone')
        if j%4==1 and style==0:
            for u in [-1,1]:
                h=roll(9,22)
                E(a+4*u,y+h*.41,z,7,h*.65,6,'636e64',6,4,'stone')
                E(a+4*u-1,y+h*.84,z,5,h*.33,5,'90927a',6,3,'stone')
        else:
            orchard.crown(m,a,y+6,z,roll(7,13),roll(5,11),roll(6,10),pick(['jade','fern','tea']),0)
        for k in range(4):
            px=a+roll(-5.7,6); pz=z+roll(1,10)
            orchard.floor_rosette(m,px,y+1,pz,roll(5,10),rand,'fern',7)
            if style==1 or k==3:
                c=orchard.BLOOMS[(j//3+style)%4]
                orchard.bloom(m,(px,y+roll(7,11),pz),roll(1.42,2.12),c,rand)
        if style==0:orchard.fern(m,(a,y+3,z),roll(-pi,pi),13,rand)


def handcart(x,z,angle,style=0):
    group('cart',x,z)
    y=altitude(x,z)
    co,si=cos(angle),sin(angle)
    def p(u,h,v):return x+u*co-v*si,y+h,z+u*si+v*co
    for side in [-1,1]:
        L(p(-22,9,side*9),p(43,6,side*9),2.3,BEAM,'wood')
        B(*p(-10,14,side*11),34,6,2,OAK,angle,'wood')
        for i in range(11):
            def spoke(k):return p(-8+cos(tau*k/11)*9,9+sin(tau*k/11)*9,side*14)
            L(spoke(i),spoke(i+1),2.1,DARK,'wood')
            L(spoke(i),p(-8,9,side*14),1.15,APRICOT,'wood')
        C(p(-8,9,side*12),p(-8,9,side*16),2.9,BRICK,8,mat='wood')
        B(*p(side*16-10,14,0),2,7,22,OAK,angle,'wood')
    B(*p(-10,10,0),35,3,23,APRICOT,angle,'wood')
    for j in range(4):
        a=(j%2)*13-16; b=(j//2)*10-5
        if style==0:ceramic(*p(a,12,b),5.5,j,False)
        if style==1:
            E(*p(a,17,b),7,6,6,'ba9258',8,4,'silk')
            t.band(*p(a,21,b),4,.92,'704238',9,'silk')
        if style==2:
            t.vase(*p(a,12,b),6,JADE,2)
            t.spray(*p(a,23,b),8)


BEDS = ((79,1222,75,1),(320,1255,58,0),(543,1254,107,1),(86,1358,68,0),
        (706,1324,44,1),(95,1777,135,0),(308,1778,52,1),(524,1778,99,0),
        (332,1935,65,1),(536,1959,39,0),(502,2016,246,1),(118,1926,104,1),
        (938,1115,52,1),(1430,1147,63,1),(809,1694,75,1),(1455,1802,60,0),
        (820,1947,66,0),(1382,2015,76,1),(2153,1181,60,0),
        (2718,1602,132,1),(2665,1776,61,0),(2700,2008,110,1),
        (2463,1263,41,0),(2415,1141,77,0),(1519,1939,30,0))
CARTS=((334,1389,-.14,2),(592,1214,-.13,1),(164,1818,.26,2),
       (527,1602,.23,0),(835,1244,.2,1),(1075,2040,-.2,2),
       (1054,1726,.13,1),(1899,1246,.12,1),(2177,1294,-.23,1),
       (2253,1754,-.17,0),(2712,1494,.2,0),(2709,1890,-.19,0))


def lived_in():
    for r in BEDS:planters(*r)
    for r in CARTS:handcart(*r)
    # Every paving surface gets repairs suited to the trade. Light shards
    # for the porcelain quarter, planing chips at the slip, theatre confetti.
    for i,(x,z,a,b,r,n,colors) in enumerate((
            (45,1102,750,1408,22,43,['89855e','927359','d5818c']),
            (46,1601,692,2033,27,53,['737953','727445','cf8a8e']),
            (788,1290,1486,1406,30,28,['e8bf5c','a3422d','c47035']),
            (900,1748,1551,2044,35,34,['b78242','a35143','dec17a']),
            (1574,1171,2222,1391,19,60,['a86b3f','c38a4a','daa367']),
            (2428,1269,2767,2024,23,49,['ad7859','d9d7b5','719e96']))):
        group('litter',x,z,False)
        for _ in range(n):
            u=roll(x,a); v=roll(z,b); c=pick(colors)
            for j in range(7):
                dx=roll(-r,r)
                dz=roll(-r*.55,r*.55)
                patch(u+dx,v+dz,altitude(u,v)+.46+.012*j,
                      roll(.83,3.79)*(1.41 if i==4 else 1),roll(.51,1.48),tint(c,roll(-14,13)),'stone',roll(0,pi))
    # Inset doorsill rugs; varying widths distinguish private doors from shops.
    for i,(x,z,d,_,h,k,board) in enumerate(HOUSES):
        group('threshold',x,z,False)
        y=altitude(x,z)
        if k in ('A','W','P','S'):
            for j in range(4):
                patch(x+roll(-1,1),z+11+j*5,y+.34,roll(25,31),4.63,tint('817964',roll(-14,9)),'slate')
        else:
            patch(x,z+19,y+.37,38,20,'803331','brocade')
            for j in (-1,1):
                patch(x,z+19+j*8,y+.46,36,1.24,GILT,'gold')
                patch(x+j*16,z+19,y+.46,1.24,18,GILT,'gold')
            patch(x,z+19,y+.51,8.2,8.2,APRICOT,'brocade',pi/4)
            patch(x,z+19,y+.59,5,5,RED,'brocade',pi/4)
        if k in ('W','A','P'):
            for side in [-1,1]:
                a=x+side*(d/2-11)
                for j in range(5):
                    orchard.floor_rosette(m,a+roll(-6,6),y+.33,z+roll(1,8),roll(6,12),rand,'sedge',10)
    # Coil lines, nets and bait baskets on three ends of the long pier.
    for x,z in ((1701,1624),(1784,2017),(2014,2023),(2196,1797),(1883,1785)):
        group('nets',x,z)
        for k in range(6):
            t.band(x,.47+k*.28,z,9-.63*k,.92,'d8b66e',18,'silk',.7*k,5.78,.81)
        for k in range(5):
            u=x+roll(-9,9)
            B(u,2,z+8+roll(-2,2),6.8,1.4,2,'8ab3aa',roll(-.32,.32),'slate')
        a=x+17
        t.pole(a,0,z,10,6.4,'b47e42',9,7.4,'wood')
        t.circle(a,10.52,z,6.7,0,DARK,9,'wood')
        for k in range(4):t.pole(a,k*3+.3,z,.99,6.72+.32*k,'705035',9,mat='wood')


def horizon():
    # Move the silhouette behind the last reachable street. Separate western
    # lanes and workshop roofs continue beyond the walk mask in all directions.
    for x,z,u,v,h in ((20,1030,20,1428,37),(22,1558,22,2090,35),
                      (2789,1027,2789,1230,33),(2791,1250,2791,2110,37),
                      (-190,2079,619,2079,23),(623,2084,1578,2084,30),
                      (2407,2078,3070,2078,29)):
        screen(x,z,u,v,h)
    for side in (-1,1):
        for j in range(7):
            z=1160+j*153
            if 1410<z<1650 and side<0:continue
            a=-135 if side<0 else 2885
            for k in range(2):
                x=a+side*k*199
                y=altitude(x,z)
                group('edgeHouse',x,z)
                h=roll(43,81)
                B(x,y+h/2,z,179,h,115,pick(['b79665','c6a277','d8c59e']),'plaster')
                tiled(x,y+h,z,197,144,35,pick(['dusk','reed','smoke']),k==1,True)
            tree(a-side*127,z+64,roll(41,69),pick(['jade','red','pine','gold']),True)
            tree(a+side*91,z+9,roll(58,86),'jade',True)
    for j in range(16):
        x=-299+j*196
        if 1504<x<2320:continue
        for k in range(2):
            z=2268+145*k+roll(-11,11)
            a=x+roll(-10,12)
            h=roll(39,67); y=altitude(a,z)
            group('southRoof',a,z)
            B(a,y+h/2,z,170,h,105,'bca073','plaster')
            tiled(a,y+h,z,187,127,33,pick(['dusk','reed','smoke','rust']),x<710,True)
        for i in range(3):
            tree(x+68*i-60,2173+roll(-18,17),roll(29,44),pick(['jade','pine','gold','red','mint']),True)
        for j2 in range(6):
            a=x+33*j2-86; z=2109+roll(-7,15)
            group('fore',a,z)
            orchard.crown(m,a,altitude(a,z)+16,z,roll(20,34),roll(13,23),25,pick(['tea','moss','jade']),2)
    for x,z in ((51,1067),(477,1062),(751,1062),(1200,1056),(1368,1050),(1838,1079),
                (2048,1061),(2222,1080),(2664,1053)):
        # Low stone margins at the six entries; neither stairs nor screen walls
        # intrude into the first clear sixty units of their approach.
        group('entrybed',x,z)
        for j in range(4):
            orchard.crown(m,x+11*j,10,z,14,10,14,pick(['tea','jade','fern']),0)

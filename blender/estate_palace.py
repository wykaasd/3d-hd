"""The palace on the summit. Dimensions are in metres relative to its terrace."""
from math import cos, sin, pi, tau

from tang_school import (p, up, beam, turned, box, face, complete, plaque,
                         lantern, ink, timber, red, vermilion, gold, brass,
                         stone, pale, grey, teal)
from tang_gate import canopy, wing_tips, PINE, JADE, TURQUOISE, SUN, BRONZE
from tang_hall import INDIGO, LACQUER, RIGHT, FRONT, medallion, screen, strip


ORIGIN = (164, -196.8, 40.8)
DECK = 1.56
GILT = 'edac39'
BLUE = '153f53'
SHADOW = '4f423e'
IVORY = 'e4d9bd'


def enamel(base, point, width, normal=FRONT, gold_field=False):
    """A fluted, inlaid bronze plume with a small turquoise ocellus."""
    axis = point - base
    side = normal.cross(axis).normalized() * width
    def at(t, w=0., d=0.):
        return base + axis*t + side*w + normal*(width*d)
    # The outer silhouette consists of two castings with a visible central rib.
    for s, c in ((1, SUN), (-1, GILT)):
        face([base, at(.48, .78*s), at(.68, s), at(.58, 0, .14)], c)
        face([at(.58, 0, .14), at(.68, s), at(.83, .68*s), point], c)
        face([at(.15, 0, .09), at(.50, .50*s, .096), at(.71, .76*s, .10),
              at(.92, 0, .085), at(.57, 0, .18)], BRONZE if gold_field else PINE)
        face([at(.53, 0, .196), at(.69, .59*s, .159), at(.834, 0, .14),
              at(.69, 0, .22)], JADE if s == 1 else TURQUOISE)
    face([at(.572, 0, .234), at(.687, .332, .225),
          at(.764, 0, .219), at(.687, -.332, .225)], BLUE)


def fan(y, z, rx, ry, count, crown=False):
    """Peacock with a curved throat, sweeping paired wings and a stepped tail."""
    start = p(0, y, z)
    for j in range(-count, count+1):
        u = j/count
        a = u*1.49
        root = start + RIGHT*(u*rx*.143) - FRONT*(.012*abs(j))
        end = start + p(rx*sin(a), ry*cos(a), -.12*abs(u))
        enamel(root, end, min(rx*.093, ry*.16)*(1.-.36*abs(u)), FRONT, j % 2 == 0)
    for s in (-1, 1):
        for i in range(4):
            root = start + p(.13*rx*s, .09*ry, .119+i*.027)
            end = start + p((.72-.089*i)*rx*s, (.076+i*.152)*ry, .121+i*.027)
            enamel(root, end, .104*ry, FRONT, True)
    # Profile of the bird in gilded relief. Its breast stands proud of the fan.
    center = start + FRONT*.322 + up*(ry*.038)
    turned(center, [(h*ry, r*ry, c) for h,r,c in [
        (-.047,.042,BRONZE), (.043,.142,GILT), (.168,.169,SUN), (.31,.112,GILT),
        (.425,.072,TURQUOISE), (.53,.062,PINE), (.582,.072,gold)]], 10)
    head = center + up*(ry*.601)
    beam(head-RIGHT*(ry*.076), head+RIGHT*(ry*.102), ry*.092, gold, 8, ry*.078)
    beam(head-RIGHT*(ry*.044), head-p(.208*ry,.047*ry,0), .065*ry, SUN, 5, .009*ry)
    beam(head+FRONT*(ry*.077), head+FRONT*(ry*.104), ry*.033, INDIGO, 7)
    for i in range(3):
        top = head + p((.042+i*.079)*ry, (.238-i*.047)*ry, 0)
        beam(head, top, .019*ry, gold, 5, ry*.011)
        beam(top, top+up*(ry*.053), .04*ry, JADE if i == 1 else SUN, 6, .015*ry)
    for s in (-1, 1):
        a = center+p(s*.097*ry,.196*ry,.106*ry)
        for j in range(3):
            end = center + p(s*(.501-j*.093)*ry, (.409+.083*j)*ry, .084*ry+j*.03)
            enamel(a, end, .081*ry, FRONT, True)
    if crown:
        turned(start, [(-.173,1.24,BRONZE), (.017,1.30,GILT), (.132,1.12,INDIGO),
                       (.29,.89,gold)], 12)


def pillar(x, z, bottom, top, r, detail=True):
    height = top-bottom
    turned(p(x,bottom,z), [(h,r*k,c) for h,k,c in [
        (-.04,1.62,grey), (.16,1.69,stone), (.29,1.34,pale),
        (.367,1.35,BRONZE), (.453,1.25,gold), (.706,1.09,LACQUER),
        (height-.906,1.,vermilion), (height-.819,1.12,brass),
        (height-.657,1.2,red), (height-.572,1.24,gold),
        (height-.3,1.31,PINE), (height,1.46,red)]], 10 if detail else 8)
    if not detail:
        return
    sign = 1 if z > 0 else -1
    for i, c in enumerate((timber, PINE, vermilion, TURQUOISE)):
        reach = (.468+i*.34)
        y = top-.727+i*.238
        box(x, y, z + sign*reach*.5, .482, .184, reach, c)
        box(x, y+.079, z + sign*reach, .993+i*.399, .202, .305, c)
        for s in (-1,1):
            box(x+s*(.413+i*.193), y+.142, z+sign*reach, .169, .126, .351, gold)
    for s in (-1, 1):
        a = p(x, top-1.54, z+sign*.085)
        b = a + p(s*1.37, 1.226, .289*sign)
        beam(a,b,.179,timber,4)
        beam(a+FRONT*(sign*.172), b+FRONT*(sign*.172), .052, brass, 4)


def rail(a, b, sections, stonework=True):
    """Carved parapet with a pierced space beneath the cap rail."""
    inset = (b-a)*(.073/sections)
    for i in range(sections+1):
        foot = a.lerp(b, i/sections)
        turned(foot, [(0,.145,grey),(.093,.163,pale),(.186,.112,stone),
                      (.949,.103,pale),(1.017,.149,IVORY),(1.074,.124,BRONZE),
                      (1.213,.099,GILT),(1.331,.02,gold)], 6)
        if i == sections:
            continue
        left = foot + inset
        right = a.lerp(b,(i+1)/sections) - inset
        mid = (left+right)*.5
        if stonework:
            beam(left+up*.301, right+up*.301, .291, pale, 4)
            beam(left+up*.547, right+up*.547, .063, IVORY, 5)
        else:
            for sign in (-1, 1):
                beam(mid+up*.267, mid+(right-left)*(.45*sign)+up*.764, .051, brass, 4)
    beam(a+up*.116, b+up*.116, .111, stone if stonework else red, 4)
    beam(a+up*.89, b+up*.89, .132, IVORY if stonework else red, 5)


def steps():
    # Ten treads and an imperial relief ramp flanked by stone balusters.
    for y,w,h,d,c in [(.127,29.14,.452,11.38,grey), (.328,29.32,.151,11.58,stone),
                      (.854,28.95,.924,11.32,grey), (1.368,29.239,.18,11.46,stone),
                      (1.501,29.427,.118,11.63,pale)]:
        box(0,y,-.506,w,h,d,c)
    for sign in (-1,1):
        for i in range(4):
            x = sign*(7.547+i*1.864)
            box(x,.857,5.179,1.752,.758,.164,stone)
            box(x,.857,5.279,1.514,.533,.068,grey)
            enamel(p(x-.655,.857,5.33),p(x+.655,.857,5.33),.231)
        rail(p(sign*6.75,DECK,5.052), p(sign*14.317,DECK,5.052), 5)
        rail(p(sign*14.317,DECK,5.052), p(sign*14.317,DECK,-5.715), 6)
        for x in (1.639,6.51):
            rail(p(sign*x,0,8.433), p(sign*x,DECK,5.115), 3)
        for i in range(10):
            z = 8.493-.343*i
            y = (i+1)*DECK/10
            box(sign*4.086,y-.095,z,4.825,.193,.356,stone)
            box(sign*4.086,y-.008,z+.041,4.864,.052,.308,IVORY)
        # Two tall cast-bronze votive lanterns at the foot of the stairs.
        x = sign*7.169
        turned(p(x,0,7.969), [(-.063,.601,grey),(.212,.58,stone),(.34,.497,pale),
                (.483,.411,BRONZE),(.549,.343,GILT),(.89,.165,PINE),(1.769,.133,teal),
                (1.926,.281,brass),(2.03,.46,gold),(2.154,.502,PINE),(2.241,.423,BRONZE),
                (2.831,.473,'ffcc74'),(2.926,.519,gold),(3.002,.681,BLUE),
                (3.256,.339,PINE),(3.41,.195,gold),(3.661,.025,GILT)],8)
        for i in range(8):
            a = p(sin(tau*i/8+pi/8),0,cos(tau*i/8+pi/8))
            beam(p(x,2.18,7.969)+a*.421, p(x,2.905,7.969)+a*.479,.047,BRONZE,4)
    low, high = p(0,.174,8.648), p(0,1.773,5.203)
    normal = RIGHT.cross(high-low).normalized()
    for half, off, c in [(1.584,0,stone),(1.478,.022,brass),(1.414,.052,INDIGO)]:
        a = low+normal*off
        b = high+normal*off
        face([a-RIGHT*half,a+RIGHT*half,b+RIGHT*half,b-RIGHT*half],c)
    face([low-RIGHT*1.584-up*.196,low+RIGHT*1.584-up*.196,low+RIGHT*1.584,low-RIGHT*1.584],grey)
    for s in (-1,1):
        for j in range(5):
            along = .063+j*.141
            a = low.lerp(high,along)+RIGHT*(s*.08)+normal*.097
            b = low.lerp(high,along+.222)+RIGHT*(s*1.334)+normal*.113
            enamel(a,b,.22,normal,True)
    enamel(low.lerp(high,.077)+normal*.174,high+normal*.174,.204,normal)


def side_walls(w,d,bottom,top,n):
    """Recessed shutters on the ends, visible on the return journey."""
    h = top-bottom
    y = (bottom+top)*.5
    box(0,y,0,w*2,h,d*2,LACQUER)
    for sign in (-1,1):
        x = w*sign
        for j in range(n):
            z = d*2*((j+.5)/n-.5)
            span = d*1.72/n
            box(x+sign*.021,y,z,.182,h*.764,span,timber)
            box(x+sign*.139,y,z,.084,h*.69,span*.91,BLUE)
            for k in (-1,0,1):
                box(x+sign*.207,y,z+k*span*.271,.06,h*.69,.039,brass)
            for t in (-1,1):
                box(x+sign*.207,y+h*.245*t,z,.072,.077,span*.96,gold)
    for j in range(-n,n+1):
        x = j*w/(n+.61)
        pitch = w/(n+.61)
        box(x,y,-d-.036,pitch*.896,h*.696,.129,ink)
        box(x,y,-d-.118,pitch*.821,h*.628,.072,PINE)
        for sign in (-1,1):
            box(x+sign*pitch*.25,y,-d-.176,.068,h*.632,.051,brass)
        box(x,y,-d-.16,.125,h*.641,.121,red)


def fascia(y, w, d):
    for delta, depth, c in [(-.646,.152,red),(-.521,.096,gold),(-.302,.34,PINE),
                            (-.081,.102,brass),(.026,.119,timber)]:
        box(0,y+delta,0,2*w,depth,2*d,c)
    for i in range(-13,14):
        at = p(w*i/14,y-.303,d+.026)
        face([at-RIGHT*.324,at+up*.133,at+RIGHT*.324,at-up*.133],SUN)


def hall():
    steps()
    side_walls(13.327,3.452,DECK,6.932,5)
    box(0,4.161,3.562,6.904,5.037,.271,ink)
    for s in (-1,1):
        box(1.551*s,4.115,3.727,3.053,4.799,.174,red)
        for i in range(5):
            for j in range(6):
                if i<2 and j in (1,2,3):
                    continue
                a = p(s*(.343+.561*i),2.066+.709*j,3.824)
                beam(a,a+FRONT*.115,.101,gold,6,.056)
        for j in range(6):
            x = s*(4.257+1.629*j)
            screen(x,3.529,4.414,1.556,3.149,4)
            box(x,2.241,3.531,1.542,1.073,.162,timber)
            box(x,2.241,3.642,1.306,.873,.108,red)
            for t in (-1,1):
                for u in (-1,1):
                    strip(p(x+t*.532,2.241,3.724),p(x,2.241+.338*u,3.724),.067,gold)
        for x in (3.517,6.757,10.048,13.258):
            pillar(s*x,4.674,DECK,7.024,.334)
            pillar(s*x,-4.856,DECK,7.024,.278,False)
        for x in (4.82,8.316,11.73):
            lantern(p(x*s,6.532,5.56),1.839)
        # Two deep enamel pennants for the outer bays.
        for x in (9.587,12.785):
            x *= s
            box(x,4.375,5.092,.781,3.664,.073,brass)
            box(x,4.375,5.154,.697,3.589,.074,INDIGO)
            enamel(p(x,2.702,5.242),p(x,6.047,5.242),.309)
    medallion(0,3.382,3.854,1.239,11)
    fascia(7.141,13.97,5.242)
    # Free space for the runtime calligraphy at (0, 5.72, 5.932).
    plaque(0,5.72,5.724,6.518,1.754)
    for s in (-1,1):
        box(s*2.586,6.277,5.269,.198,.905,.95,timber)
        enamel(p(s*2.822,5.083,5.923),p(s*2.822,6.36,5.923),.261)
    complete('PalaceHall', *ORIGIN)


def eave(level, w, d, inside, depth, rise, curl, tiles):
    canopy(level,w,d,inside,depth,rise,curl,tiles)
    for side in (-1,1):
        for end in (-1,1):
            out = p((w-inside)*side,0,(d-depth)*end).normalized()
            anchor = p(w*side,level+curl,d*end)
            wing_tips(anchor+out*.203+up*.182,out,1.437)
            if end == 1:
                lantern(anchor-out*.564-up*.398,1.405)
            for i in range(4):
                t = .149+i*.136
                a = p((w+(inside-w)*t)*side,
                      level+rise*t**1.8+curl*(1-t)**2,
                      (d+(depth-d)*t)*end)
                turned(a+up*.066, [(0,.134,BRONZE),(.145,.182,brass),
                       (.301,.123,PINE),(.416,.157,gold),(.574,.04,SUN)],6)
                beam(a+up*.391,a-out*.273+up*.639,.093,GILT,5,.027)
    # Gilt fern tips inside the four corners accentuate the rise of the eaves.
    for side in (-1,1):
        for j in range(3):
            u = .878-j*.063
            a = p(w*u*side,level+curl*u**4-.076,d+.079)
            beam(a,a-up*.181,.057,BRONZE,5)
            beam(a-up*.156,a-up*.351,.103,gold,6,.024)


def gallery():
    side_walls(11.648,3.537,9.346,12.645,4)
    fascia(12.98,12.176,4.294)
    box(0,9.519,0,23.943,.242,8.49,BLUE)
    box(0,9.676,0,24.061,.079,8.612,brass)
    box(0,11.153,3.713,11.982,2.903,.241,INDIGO)
    for s in (-1,1):
        for x in (7.293,10.022):
            screen(x*s,3.61,11.062,2.462,2.38,6)
        for x in (6.018,8.64,11.434):
            pillar(x*s,3.925,9.498,12.549,.225,False)
            box(x*s,12.31,4.156,1.166,.278,.811,red)
        rail(p(6.16*s,9.625,4.099),p(11.401*s,9.625,4.099),5,False)
        lantern(p(10.585*s,12.756,4.647),1.238)
    fan(9.937,4.344,5.96,2.471,9)
    eave(13.249,13.514,5.555,9.309,3.171,1.836,1.671,46)
    complete('PalaceGallery', *ORIGIN)


def spire():
    side_walls(9.043,2.745,14.956,17.002,3)
    box(0,15.209,0,18.98,.227,6.423,red)
    box(0,15.337,0,18.98,.099,6.447,gold)
    for i in range(-3,4):
        screen(i*2.466,2.81,16.146,2.25,1.626,6)
    for s in (-1,1):
        for i in range(4):
            x = s*(1.239+i*2.472)
            box(x,16.211,3.03,.338,2.153,.44,red)
            box(x,16.711,3.031,.572,.184,.632,brass)
            box(x,16.88,3.036,.927,.223,.854,PINE)
    fascia(17.61,9.522,3.316)
    eave(17.78,11.361,4.623,6.175,.148,2.957,1.915,40)
    for h, r, c in [(20.724,.253,PINE),(20.951,.126,gold)]:
        beam(p(-6.249,h,0),p(6.249,h,0),r,c,10)
    # Ogee-shaped ridge ends and three backward-swept gilded fins per side.
    for sign in (-1,1):
        root = p(5.786*sign,20.763,0)
        neck = root+p(.622*sign,.412,0)
        tip = neck+p(.245*sign,.827,0)
        beam(root,neck,.297,BRONZE,8,.343)
        beam(neck,tip,.336,gold,8,.127)
        beam(tip,tip+p(-.322*sign,.168,0),.154,SUN,6,.028)
        for j in range(3):
            a = neck+up*(j*.206)
            beam(a,a+p((1.013-.149*j)*sign,.143+.254*j,0),
                 .184,TURQUOISE if j==1 else gold,6,.03)
        for i in range(3):
            x = 3.69+.584*i
            turned(p(x*sign,20.989,0),[(0,.143,BRONZE),(.211,.177,gold),
                   (.358,.094,teal),(.589+i*.09,.018,SUN)],6)
    fan(20.988,.033,4.105,2.966,8,True)
    complete('PalaceSpire', *ORIGIN)


def build_palace():
    hall()
    eave(7.484,15.78,6.888,12.01,4.259,2.032,1.721,54)
    complete('PalaceEaves', *ORIGIN)
    gallery()
    spire()

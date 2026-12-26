"""天机阁 • five octagonal galleries, time bell and eight-vane great wheel.

Godot world coordinates in metres. EastRotor's pivot is the axle, with +Z
pointing out of the dial towards the southern cliff.
"""
from math import cos, sin, tan, tau
from random import Random

from tang_school import (beam, box, brass, complete, face, gold, grey, ink,
                         lantern, p, pale, plaque, red, slab, stone, timber,
                         turned, up, vermilion)
from tang_gate import BRONZE, INDIGO, JADE, PINE, TILES, TURQUOISE, wing_tips

BASE = 43.8
FRONT = p(0, 0, 1)
RIGHT = p(1, 0, 0)
LIGHT = 'ffcc74'
HALF = tau/16
RUN = tan(HALF)


def ray(angle):
    return p(sin(angle), 0, cos(angle))


def band(rows):
    """Octagonal stack. Dimensions specify the apothem at each level."""
    turned(p(0, 0, 0), [(y, w/cos(HALF), c) for y, w, c in rows], 8)


def dial(origin, a, b, r, w, color, count=32):
    last = a
    for i in range(1, count+1):
        v = a*cos(tau*i/count)+b*sin(tau*i/count)
        face([origin+last*(r-w), origin+last*r, origin+v*r, origin+v*(r-w)], color)
        last = v


def oct_roof(y, radius, neck, rise, curl, divisions=7):
    """Glazed courses with a cast lip, gilded hips and swept brass vanes."""
    for k in range(8):
        n = ray(k*2*HALF)
        side = up.cross(n)
        def pt(u, t):
            r = radius+(neck-radius)*t
            return n*r + side*(r*RUN*u) + up*(y+rise*t**1.87+curl*u**4*(1-t)**2)

        for i in range(divisions):
            u, v = 2*i/divisions-1, 2*(i+1)/divisions-1
            a, b = pt(u, 0), pt(v, 0)
            for low, high, paint in [(-.21, -.102, red), (-.102, -.048, gold), (-.048, .01, PINE)]:
                face([a+up*low, b+up*low, b+up*high, a+up*high], paint)
            for j in range(4):
                c, d = pt(v, (j+1)/4), pt(u, (j+1)/4)
                face([a, b, c, d], TILES[(i+j//2) % 4])
                face([a-up*.21, d-up*.21, c-up*.21, b-up*.21], ink)
                lip = .073 if i == 0 else .026
                tint = gold if i == 0 else '4a7880'
                face([a-lip*side, a+up*lip, d+up*lip, d-lip*side], tint)
                face([a+up*lip, a+lip*side, d+lip*side, d+up*lip], brass if i == 0 else PINE)
                a, b = d, c
        tip = pt(-1, 0)
        wing_tips(tip, ray(k*2*HALF-HALF), .82)
        # Graduated wind chimes at each corner.
        turned(tip-up*.82, [(0,.026,red), (.22,.052,red), (.28,.04,gold),
                            (.32,.126,brass), (.45,.081,gold), (.48,.016,ink),
                            (.8,.014,brass)], 5)


def gallery(index, y, top, width):
    """Chamfered lacquer posts, slatted paper lights, gold apron and balustrade."""
    bottom = y+.27
    sill = y+.61
    lintel = top-.79
    band([(y, width+.38, INDIGO), (y+.074, width+.48, gold),
          (bottom, width+.45, timber), (bottom+.027, width+.47, brass),
          (bottom+.03, width, PINE), (sill, width, red), (lintel, width, timber),
          (lintel+.06, width+.18, gold), (top-.36, width+.2, PINE),
          (top-.29, width+.68, brass), (top-.12, width+.78, red)])
    for k in range(8):
        n = ray(k*2*HALF)
        t = up.cross(n)
        def panel(x0, x1, y0, y1, delta, color):
            a = n*(width+delta)
            face([a+t*x0+up*y0, a+t*x1+up*y0, a+t*x1+up*y1, a+t*x0+up*y1], color)
        span = width*RUN-.153
        if index == 0 and k == 0:
            for sign in (-1, 1):
                x = .731*sign
                box(x, 2.103, width+.105, 1.424, 2.781, .199, red)
                for row in range(4):
                    for col in range(3):
                        pos = p((.227+col*.474)*sign, 1.05+row*.635, width+.206)
                        beam(pos, pos+FRONT*.046, .064, brass, 6, .041)
                dial(p(.266*sign, 2.057, width+.258), RIGHT, up, .16, .052, gold, 12)
                beam(p(2.23*sign, 4.054, 4.346), p(2.23*sign, 4.871, 4.346), .023, brass, 4)
                lantern(p(2.23*sign, 4.054, 4.346), 1.05)
        else:
            panel(-span, span, sill+.085, lintel-.04, .021,
                  LIGHT if (k+index)%3 else 'eeac55')
            panel(-span, span, sill+.243, sill+.302, .037, red)
            panel(-span, span, lintel-.286, lintel-.235, .037, timber)
            for i in range(7):
                x = span*(i/3-1)
                w = .065 if i%3 == 0 else .023
                panel(x-w, x+w, sill, lintel, .046, ink)
            for sign in (-1, 1):
                p0 = n*(width+.064)+t*(span*.507*sign)+up*((sill+lintel)*.5)
                for r, offset, tint in [(.238, 0, ink), (.167,.01, gold), (.123,.02,PINE)]:
                    a = p0+n*offset
                    face([a-t*r, a-up*r*1.447, a+t*r, a+up*r*1.447], tint)
        e = ray(k*2*HALF-HALF)
        anchor = e*((width+.076)/cos(HALF))
        turned(anchor, [(bottom,.174,BRONZE), (bottom+.13,.163,brass), (lintel,.137,vermilion),
                        (lintel+.088,.162,gold), (top-.319,.187,red)], 6)
        beam(anchor+up*(lintel-.25), anchor+up*(top-.174)+e*.932, .139, timber, 4)
        if index:
            a = n*(width+.419)
            w = (width+.419)*RUN
            for h, paint in [(.203, PINE), (.559, gold)]:
                beam(a-t*w+up*(bottom+h), a+t*w+up*(bottom+h), .047, paint, 4, caps=False)
            for j in range(4):
                x = a+t*w*(j*.5-1.)
                beam(x+up*bottom,x+up*(bottom+.68),.058 if j == 0 else .036,red,4)


def tower():
    band([(-.16,5.14,grey), (.2,5.14,stone), (.246,5.19,pale), (.49,5.,grey),
          (.546,5.08,brass), (.664,5.03,stone), (.717,5.08,pale)])
    for j in range(5):
        box(0, .075+j*.14, 6.04-j*.27, 4.115, .151, .423, pale if j%2 else stone)
    for s in (-1, 1):
        beam(p(s*1.956, .105, 6.118),p(s*1.956, .84,4.992), .152, grey, 4)
        box(1.181*s, 3.931, 4.629, .224, .345, 1.749, timber)
    plaque(0, 3.75, 5.481, 3.723, 1.181)
    # Five progressively narrower lantern galleries. The fifth roof closes
    # around a miniature bronze armillary sphere rather than a plain finial.
    for i in range(5):
        y = .441 if i == 0 else 5.682+(i-1)*3.843
        top = 4.748+i*3.843
        width = 3.935-i*.421
        gallery(i, y, top, width)
        oct_roof(top, width+1.759, width-.573 if i < 4 else .27,
                 1.05 if i < 4 else 2.394, .669 if i < 4 else .745, 8-i)
    turned(up*22.434, [(0,.476,BRONZE), (.182,.449,gold), (.246,.35,TURQUOISE),
           (.41,.391,brass), (.61,.196,gold), (2.92,.065,BRONZE),
           (3.025,.189,gold), (3.19,.129,TURQUOISE), (3.666,.013,gold)], 8)
    center = up*24.15
    for i,(u,v,r,c) in enumerate([(up,RIGHT,1.23,gold), (up,FRONT,1.18,brass),
            (FRONT,(RIGHT+up*.438).normalized(),1.38,TURQUOISE)]):
        last = center+u*r
        for j in range(1,21):
            a = j*tau/20
            pt = center+r*(u*cos(a)+v*sin(a))
            beam(last,pt,.069 if i == 2 else .055,c,5,caps=False)
            last=pt
    turned(center,[(-.52,.082,gold),(-.306,.389,brass),(.0,.484,LIGHT),
                    (.32,.389,LIGHT),(.52,.082,gold)],10)
    complete('EastTower',203,-195.7,BASE)


def belfry():
    # A separate open bell stand counts the watches beside the west approach.
    band([(-.11,1.94,grey), (.242,1.94,stone), (.32,1.974,pale),
          (.652,1.807,PINE), (.777,1.941,brass), (.855,1.941,timber)])
    for i in range(4):
        anchor = ray((2*i+1)*tau/8)*1.894
        turned(anchor,[(.817,.28,grey),(1.074,.254,pale),(1.185,.22,brass),
                       (5.447,.169,red),(5.58,.207,gold),(6.166,.211,PINE)],8)
        beam(anchor+up*4.65, anchor*.379+up*5.934, .113, timber, 4)
    box(0,5.955,0,3.698,.306,.428,red)
    box(0,6.213,0,3.094,.387,3.084,PINE)
    band([(6.23,1.605,BRONZE),(6.325,1.813,brass),(6.484,1.935,PINE),
          (6.567,2.013,gold),(6.684,1.952,timber)])
    oct_roof(6.538,2.476,.182,1.742,.481,4)
    turned(up*8.246,[(0,.329,brass),(.246,.22,PINE),(.41,.275,gold),(.901,.016,gold)],8)
    turned(up*2.163,[(0,1.12,BRONZE),(.128,1.152,gold),(.251,1.011,BRONZE),
           (.407,.962,PINE),(.64,.908,TURQUOISE),(.718,.878,gold),(1.74,.79,BRONZE),
           (1.814,.801,gold),(2.29,.737,PINE),(2.54,.588,brass),(2.7,.27,gold),
           (2.99,.242,BRONZE),(3.08,.138,gold),(3.907,.087,timber)],16)
    for j in range(12):
        n=ray(tau*j/12)
        for h in (3.163,3.561):
            beam(up*h+n*.791,up*h+n*.907,.084,gold,6,.038)
    for s in (-1,1):
        beam(p(s*1.3,6.163,1.663),p(s*1.3,6.518,1.663),.024,brass,4)
        lantern(p(s*1.3,6.163,1.663),.977)
    complete('EastTimeBell',194.45,-192.35,BASE)


def mechanism():
    # The stand and rear clutch stay fixed as the toothed wheel turns.
    for y,w,h,d,c in [(.152,5.547,.356,2.938,grey),(.363,5.411,.098,2.855,pale),
                      (.488,5.296,.182,2.764,PINE),(.602,5.401,.063,2.85,brass)]:
        box(0,y,0,w,h,d,c)
    for s in (-1,1):
        beam(p(s*2.091,.533,-.735),p(0,3.219,-.735),.229,timber,6)
        beam(p(s*1.608,.544,-.728),p(.16*s,3.18,-.728),.134,brass,6)
        box(2.33*s,.912,-.691,.457,.641,.914,BRONZE)
    beam(p(0,3.2,-1.162),p(0,3.2,-.144),.519,INDIGO,12)
    beam(p(0,3.2,-.61),p(0,3.2,.599),.281,brass,12)
    complete('EastAxle',210.5,-184.2,BASE)

    def rim(theta, radius, depth):
        return p(sin(theta)*radius, cos(theta)*radius, depth)
    for i in range(32):
        a, b = i*tau/32, (i+1)*tau/32
        profile=[(1.79,-.17),(2.08,-.17),(2.08,.17),(1.79,.17)]
        for j, paint in enumerate((PINE,BRONZE,brass,BRONZE)):
            s,t = profile[j-1],profile[j]
            face([rim(a,*s),rim(b,*s),rim(b,*t),rim(a,*t)],paint)
        tooth=[]
        for depth in (-.126,.126):
            row=[rim(a+(b-a)*q,r,depth) for q,r in ((.145,2.044),(.24,2.362),
                                                      (.76,2.362),(.855,2.044))]
            face(row if depth < 0 else row[::-1], gold)
            tooth.append(row)
        for k in range(3):
            face([tooth[0][k],tooth[0][k+1],tooth[1][k+1],tooth[1][k]],BRONZE)
        beam(rim(a,1.938,.163),rim(a,1.938,.227),.062,gold,5,.041)
    for s in (-1,1):
        dial(FRONT*.185*s,RIGHT,up,2.064,.048,gold)
        dial(FRONT*.193*s,RIGHT,up,1.874,.066,TURQUOISE)
    for i in range(8):
        a=i*tau/8
        # Bent openwork spokes carry small cloisonné feather eyes.
        outline=[(0,.478),(-.155,1.098),(-.071,1.534),(.214,1.866),
                 (.369,1.828),(.202,1.388),(.291,1.093),(.294,.441)]
        edge=[rim(a+theta,r,.119) for theta,r in outline]
        for j,q in enumerate(edge):
            n = edge[j-1]
            face([n,q,q-FRONT*.238,n-FRONT*.238],BRONZE)
        for s in (-1,1):
            row=[v+FRONT*(.119*(s-1)) for v in edge]
            for j in range(3):
                face([row[j],row[j+1],row[-2-j],row[-1-j]],PINE if j == 1 else TURQUOISE)
            center=rim(a+.041,1.101,.139*s)
            v=up*cos(a)+RIGHT*sin(a)
            u=RIGHT*cos(a)-up*sin(a)
            for w,d,paint in ((.213,.0,gold),(.132,.013,JADE),(.071,.026,INDIGO)):
                m=center+FRONT*(d*s)
                face([m-v*(2.032*w),m+u*w,m+v*(2.032*w),m-u*w],paint)
    beam(-FRONT*.281, FRONT*.282,.598,BRONZE,16)
    beam(FRONT*.28,FRONT*.372,.523,gold,8,.486)
    beam(FRONT*.37,FRONT*.54,.473,PINE,8,.322)
    beam(FRONT*.533,FRONT*.673,.309,gold,8,.158)
    complete('EastRotor',210.5,-184.2,47.)


def terrace():
    rng=Random(713)
    box(0,-.383,0,24,.772,23,grey)
    for y,h,c in [(-.72,.089,PINE),(-.619,.081,brass),(-.132,.139,stone)]:
        box(0,y,0,24.16,h,23.16,c)
    for i in range(16):
        for j in range(23):
            slab((i-7.5)*1.5, j-11,1.492,.992,.013,
                 rng.choice(('a3a296','a6a69c','b6b1a3','bdb4a1','b7b29e')),'807869')
    # Bronze sundial inlaid at the intersection of the bridge and tower axes.
    origin=p(0,.018,6.5)
    for r,w,c in [(3.817,.083,BRONZE),(3.648,.533,PINE),(3.08,.079,brass),
                  (2.43,.113,BRONZE),(1.07,.21,PINE),(.808,.105,brass)]:
        dial(origin,RIGHT,-FRONT,r,w,c,64)
    for k in range(32):
        v=ray(k*tau/32)
        u=up.cross(v)
        point=origin+v*3.389+up*.004
        width=.127 if k%4 == 0 else .048
        face([point-u*width,point-v*.234,point+u*width,point+v*.234],gold)
        if k%4 == 0:
            a=origin+v*1.743+up*.006
            face([a-v*.833,a+u*.463,a+v*1.191,a-u*.463], PINE)
            face([a-v*.833+up*.005,a+u*.463+up*.005,a+v*1.191+up*.005],brass)
    complete('EastCourt',203,-190.5,BASE)

    # Leave the west bridge open from z=-186.3 to -181.7.
    for a,b,n in [((-11.77,-11.27),(11.77,-11.27),15),
                  ((11.77,-11.27),(11.77,11.27),14),
                  ((11.77,11.27),(-11.77,11.27),15),
                  ((-11.77,-11.27),(-11.77,4.07),10),
                  ((-11.77,8.93),(-11.77,11.27),2)]:
        start,end=p(a[0],0,a[1]),p(b[0],0,b[1])
        for h,r,c in [(.136,.141,stone),(.488,.051,PINE),(.928,.086,red),(.997,.029,gold)]:
            beam(start+up*h,end+up*h,r,c,4)
        for j in range(n):
            at=start.lerp(end,j/n)
            beam(at,at+up*1.11,.114,timber,4)
            if j%5 == 0:
                turned(at,[(1.04,.171,brass),(1.18,.205,PINE),(1.546,.169,LIGHT),
                           (1.61,.261,INDIGO),(1.816,.031,gold)],6)
            else:
                beam(at+up*1.062,at+up*1.175,.131,brass,4,.026)
    for z in (4.07,8.93):
        turned(p(-11.77,0,z),[(0,.227,grey),(.362,.196,stone),(1.891,.119,red),
               (1.992,.23,brass),(2.579,.212,LIGHT),(2.631,.323,PINE),
               (2.943,.03,gold)],6)
    complete('EastRail',203,-190.5,BASE)


def build_east():
    terrace()
    tower()
    belfry()
    mechanism()

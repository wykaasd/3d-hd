"""The cliff foundry, bolt makers' court and sighting range, in world metres."""
from math import pi, tau, cos, sin
from random import Random

from tang_school import (p, up, beam, box, turned, face, slab, plaque, facade,
                         crest, lantern, complete, ink, red, timber, brass, gold,
                         grey, pale, stone, vermilion)
from tang_gate import canopy, feather, INDIGO, PINE, JADE, BRONZE

LEVEL = 27.6
IRON = '343741'
FIRE = 'ff4d0b'
ASH = '555057'
IVORY = 'ddd3a9'


def _pier(x, z, top):
    turned(p(x, 0, z), [(0,.28,grey),(.39,.26,pale),(.49,.21,brass),
           (.57,.19,ink),(.64,.19,gold),(top-.62,.173,vermilion),
           (top-.54,.19,red),(top-.48,.22,gold),(top-.21,.21,PINE),
           (top,.24,red)],8)
    for h,w,c in [(.35,.86,red),(.22,1.14,brass),(.12,1.38,PINE)]:
        box(x,top-h,z,w,.135,.48,c)


def _wheel(x, y, z, r, n=12):
    # A hand-cut gear: the spaces between the eight spokes are open.
    centre=p(x,y,z)
    def at(a, radius, depth=0):
        return centre+p(r*radius*sin(a), r*radius*cos(a), depth)
    for k in range(n*3):
        a,b=k*tau/(3*n),(k+1)*tau/(3*n)
        outer=1. if k%3==1 else .864
        for inner, edge, colour in [(.64,.71,BRONZE),(.71,.81,gold),(.81,outer,brass)]:
            face([at(a,inner),at(b,inner),at(b,edge),at(a,edge)],colour)
        face([at(a,outer),at(b,outer),at(b,outer,-.13),at(a,outer,-.13)],BRONZE)
    for k in range(8):
        a=k*pi*.25
        beam(at(a,.12,-.035),at(a,.71,-.035),r*.068,brass,5,caps=False)
    beam(centre-p(0,0,.21),centre+p(0,0,.06),r*.26,BRONZE,12)
    beam(centre+p(0,0,.055),centre+p(0,0,.11),r*.182,gold,8)
    beam(centre+p(0,0,.10),centre+p(0,0,.15),r*.095,JADE,8)


def _stack(x):
    # Open bronze spark arrestor above a tapered, banded brick chimney.
    origin=p(x,0,-.64)
    turned(origin, [(4.70,1.02,ASH),(7.92,.93,ASH),(8.18,1.03,BRONZE),
            (8.28,1.03,gold),(8.36,.86,IRON),(10.78,.74,ASH),
            (10.92,.88,IRON),(11.16,.88,BRONZE),(11.23,.83,gold),
            (11.28,.79,IRON),(11.31,.594,FIRE),(12.16,.57,FIRE),
            (12.24,1.06,BRONZE),(12.32,1.068,gold),(12.46,.99,PINE),
            (13.02,.37,INDIGO),(13.10,.41,gold),(13.21,.27,BRONZE),
            (13.51,.14,JADE),(13.84,.02,gold)],8)
    for k in range(8):
        v=p(sin(tau*(k+.5)/8),0,cos(tau*(k+.5)/8))
        beam(origin+v*.905+up*8.30,origin+v*.77+up*10.84,.053,BRONZE,4)
        beam(origin+v*.71+up*11.23,origin+v*.69+up*12.21,.093,IRON,5)
        beam(origin+v*.99+up*12.38,origin+v*1.25+up*12.68,.09,brass,5,.012)
    for i in range(3):
        r=.842-i*.028
        turned(origin+up*(8.88+i*.636),[(0,r,IRON),(.095,r,BRONZE)],8)


def _hearth(x):
    # Projecting stone firebox. A horseshoe of cut voussoirs frames the coals.
    box(x,2.20,1.75,2.63,3.45,1.04,ASH)
    box(x,1.66,2.336,2.08,2.39,.24,ink)
    box(x,1.21,2.506,1.64,1.22,.109,'bd3214')
    for s in (-1,1):
        for j in range(4):
            box(x+s*1.013,.784+j*.312,2.408,.399,.294,.45,grey if j%2 else '807569')
    for j in range(11):
        a,b=j*pi/11+.009,(j+1)*pi/11-.009
        def arch(t,r,z):
            return p(x+r*cos(t),1.88+r*sin(t),z)
        face([arch(a,.82,2.64),arch(a,1.209,2.64),arch(b,1.209,2.64),arch(b,.82,2.64)],
             brass if j == 5 else ('796e61' if j%2 else '918377'))
        face([arch(a,.82,2.64),arch(b,.82,2.64),arch(b,.82,2.40),arch(a,.82,2.40)],ASH)
    for i in range(-4,5):
        a=p(x+i*.165,.92,2.567+.008*(i%3))
        h=(1.25-.12*abs(i))*(.82+.21*cos(i*2.47))
        for dy, scale, tone in [(0.,1.,FIRE),(.012,.58,'ffca53')]:
            at=a+p(0,0,dy)
            face([at-p(.156*scale,0,0),at+p(.121*scale,0,0),
                  at+p(.164*scale,h*.46*scale,0),at+p(-.054,h*scale,0)],tone)
        beam(p(x+i*.171,.834,2.79),p(x+i*.171,1.27,2.667),.031,IRON,5)
    for y,h,d,c in [(.59,.18,1.37,grey),(.75,.16,1.43,IRON),(.874,.10,1.48,brass)]:
        box(x,y,2.34,2.62,h,d,c)
    for i in range(11):
        turned(p(x+.188*(i-5),.92,2.67+.079*sin(i*3.1)),
               [(0,.126,'de3212'),(.064,.101,FIRE),(.109,.062,'ffaf3c')],5)
    beam(p(x-.82,1.24,2.685),p(x+.82,1.24,2.685),.043,IRON,6)
    _wheel(x,3.511,2.482,.40,9)


def _forge():
    for y,h,w,d,c in [(.102,.31,14.64,6.16,grey),(.31,.114,14.78,6.22,pale),
                     (.415,.133,14.38,5.94,ASH),(2.67,4.47,13.76,3.35,red)]:
        box(0,y,-.62 if y>1 else 0,w,h,d,c)
    for j in range(3):
        box(0,.105+j*.15,3.604-.31*j,4.01,.15,.47,(stone,pale,stone)[j])
    facade(p(-1.99,.49,1.065),p(1.99,.49,1.065),3.78,3,True)
    for s in (-1,1):
        _hearth(s*3.75)
        _stack(s*5.14)
        for x in (2.039,5.409,6.84):
            _pier(s*x,2.60,4.80)
        _pier(s*6.84,-2.59,4.8)
        lantern(p(s*6.117,4.183,2.81),1.19)
        for z in (-1.94,-.63,.68):
            box(s*6.948,2.45,z,.18,2.81,1.12,INDIGO)
            for i in (-1,0,1):
                box(s*7.041,2.45,z+.29*i,.08,2.49,.161,'ffbd64')
        for j in range(6):
            beam(p(5.81*s,.56,1.5+j*.154),p(6.536*s,.56,1.5+j*.154),.101,timber,6)
    for h,thick,w,d,c in [(4.19,.296,14.17,5.61,PINE),(4.41,.125,14.61,5.80,gold),
                          (4.66,.37,14.51,6.07,red),(4.91,.15,14.73,6.29,INDIGO)]:
        box(0,h,0,w,thick,d,c)
    plaque(0,4.10,3.019,3.76,1.07)
    complete('WestForge',118.4,-158.15,LEVEL)

    canopy(5.114,7.94,3.88,4.73,1.84,1.95,.98,30)
    box(0,7.975,0,7.652,2.31,3.49,red)
    for s in (-1,1):
        box(0,7.976,s*1.784,7.106,1.926,.13,INDIGO)
        for x in range(-3,4):
            box(x*1.15,7.96,s*1.884,.124,2.06,.156,brass)
        for i in (1,2,3):
            feather(s*(1.054+i*.506),7.339,1.975,.54*s,1.442,.204)
        lantern(p(s*3.325,8.929,2.015),.935)
    _wheel(0,7.957,2.04,1.23)
    canopy(9.21,4.976,2.557,3.12,.126,1.89,.95,20)
    crest(0,11.12,0,3.128)
    complete('WestForgeRoof',118.4,-158.15,LEVEL)


def _fletcher():
    box(0,.124,0,8.127,.324,4.86,stone)
    box(0,.337,0,8.19,.13,4.98,brass)
    box(0,2.112,-.74,7.61,3.41,2.756,red)
    facade(p(-3.63,.422,.667),p(3.63,.422,.667),3.29,5,True)
    for s in (-1,1):
        for x in (1.146,3.749):
            _pier(s*x,2.044,3.91)
        lantern(p(s*1.51,3.637,2.216),.87)
        for h in (.59,1.45):
            box(s*2.58,h,1.643,1.908,.115,.633,timber)
        for j in range(7):
            x=s*(1.88+j*.226)
            height=2.03+.36*sin(j*pi/6)
            beam(p(x,.627,1.791),p(x,height,1.504),.036,'cb9560',5)
            beam(p(x,height,1.504),p(x,height+.30,1.469),.107,JADE,4,.007)
            box(x,height-.086,1.511,.08,.145,.081,vermilion)
    for j in range(2):
        box(0,.133+j*.176,2.727-.242*j,2.12,.184,.409,(stone,pale)[j])
    for h,w,d,c in [(3.56,7.74,4.29,PINE),(3.74,8.11,4.48,red),(3.92,8.22,4.71,brass)]:
        box(0,h,0,w,.181,d,c)
    canopy(4.174,4.709,3.15,2.84,.17,1.758,.736,18)
    crest(0,5.97,0,2.84)
    complete('WestFletcher',132.64,-158.97,LEVEL)


def _targets():
    # +Z in this local frame points east, down the shooting lane.
    box(0,.12,0,7.715,.31,4.53,grey)
    box(0,.32,0,7.791,.118,4.61,stone)
    box(0,1.603,-1.015,7.279,2.454,1.56,BRONZE)
    for x in [-3.61,-1.21,1.21,3.61]:
        _pier(x,1.55,3.15)
    for x in (-2.41,0,2.41):
        for s in (-1,1):
            beam(p(x+.66*s,.385,1.663),p(x,2.41,1.08),.082,timber,5)
        for i,c in enumerate([BRONZE,'b59462',IVORY,red,IVORY,INDIGO,red,gold]):
            depth=1.475+i*.023
            beam(p(x,1.58,depth-(.38 if i==0 else .029)),p(x,1.58,depth),
                 (.885,.813,.733,.584,.447,.318,.202,.088)[i],c,20)
        for i in range(3 if x else 5):
            start=p(x+.25*cos(4*i),1.58+.239*sin(i*2),1.597)
            end=start+p(.13*sin(i),.14*cos(i*5),.814)
            beam(start,end,.024,timber,5)
            beam(end,end+p(0,.016,.161),.044,red,4,.025)
    box(0,3.04,0,7.98,.24,4.09,PINE)
    box(0,3.193,0,8.11,.072,4.14,gold)
    canopy(3.373,4.407,2.728,2.712,.143,1.31,.622,18)
    crest(0,4.72,0,2.715)
    complete('WestRange',114.02,-146.20,LEVEL,pi/2)


def _ballista():
    # Twin laminated recurve arms and a geared bronze turntable.
    turned(p(0,.025,0),[(0,1.441,grey),(.149,1.493,stone),(.201,1.418,brass),
              (.236,1.27,INDIGO),(.323,1.26,BRONZE),(.432,1.11,IRON),
              (.486,.96,gold),(.687,.84,PINE),(.769,.894,brass)],20)
    for i in range(16):
        v=p(cos(i*pi/8),0,sin(i*pi/8))
        beam(v*1.072+up*.346,v*1.321+up*.346,.093,BRONZE,4,.098)
    for s in (-1,1):
        box(.368*s,1.069,0,.196,.76,1.17,timber)
        beam(p(.339*s,1.407,0),p(.589*s,1.407,0),.308,brass,12)
        for y in (1.343,1.686):
            row=[p(0,y,.87),p(s*.653,y,.886),p(s*1.25,y,.72),
                 p(s*1.618,y,.29),p(s*1.838,y,.326)]
            for j,(a,b) in enumerate(zip(row,row[1:])):
                beam(a,b,.122-j*.017,PINE if j in (0,2) else BRONZE,6,.103-j*.017)
                beam(a+up*.081,b+up*.065,.024,gold,5)
            beam(row[-1],p(0,y,-.998),.018,IVORY,5)
        beam(p(s*1.619,1.247,.29),p(s*1.619,1.789,.29),.064,gold,6)
        beam(p(s*1.836,1.279,.326),p(s*1.836,1.758,.326),.039,JADE,5)
        box(.159*s,1.529,0,.105,.343,3.117,BRONZE)
        box(.159*s,1.731,0,.112,.072,3.117,gold)
    box(0,1.448,0,.27,.221,3.116,IRON)
    beam(p(0,1.662,-1.26),p(0,1.662,1.581),.074,'d5a870',8)
    beam(p(0,1.662,1.569),p(0,1.662,1.976),.144,JADE,4,.008)
    _wheel(0,1.53,-1.58,.425,10)
    complete('WestWindlass',126.86,-146.2,LEVEL,-pi/2)


def _parapet(a,b,count,first=True,last=True):
    for i in range(count+1):
        base=a.lerp(b,i/count)
        if (first or i) and (last or i<count):
            turned(base,[(0,.174,grey),(.24,.157,pale),(.304,.12,brass),
                  (.842,.106,red),(.929,.148,BRONZE),(.988,.125,gold),(1.143,.022,PINE)],6)
        if i<count:
            end=a.lerp(b,(i+1)/count)
            for dy,r,c in [(.141,.149,stone),(.382,.041,timber),(.811,.074,red),(.883,.026,gold)]:
                beam(base+up*dy,end+up*dy,r,c,4,caps=False)
            for j in (1,2,3):
                start=base.lerp(end,j*.25)
                beam(start+up*.369,start+up*.798,.034,BRONZE,4,caps=False)


def _terrace():
    rng=Random(44281)
    box(0,-.491,0,27.96,.976,20.94,grey)
    # A pale arrival path from the bridge, three firing lanes in the south.
    for i in range(20):
        for j in range(21):
            x,z=-13.3+i*1.4,j-10
            if z < -4 and x<2: continue
            if z < -5 and x>4: continue
            c=rng.choice(('a7a195','b3a99a','b9afa1','a8a296'))
            if -3<=z<=-1 and x>1: c='c3b6a2'
            slab(x,z,1.39,.988,.012,c,'797776')
    for z in (2.89,5.30,7.71):
        for x in range(-6,1,2):
            for s in (-1,1):
                beam(p(x+.222,.018,z+s*.212),p(x-.163,.018,z),.028,brass,4)
        for s in (-1,1):
            box(-3.19,.016,z+s*1.099,7.73,.007,.092,'5c6f6a')
    for z in (-3.51,-.49):
        box(7.7,.018,z,12.56,.008,.09,BRONZE)
    complete('WestPaving',124.,-151.5,LEVEL)
    _parapet(p(-13.68,0,-10.14),p(-13.68,0,10.18),10)
    _parapet(p(-13.68,0,-10.14),p(13.68,0,-10.14),14,False,False)
    _parapet(p(13.68,0,-10.14),p(13.68,0,-4.04),3)
    _parapet(p(13.68,0,1.04),p(13.68,0,10.18),5)
    complete('WestRail',124.,-151.5,LEVEL)
    _parapet(p(-13.68,0,10.18),p(13.68,0,10.18),14,False,False)
    complete('WestWaterfallRail',124.,-151.5,LEVEL)


def build_west():
    _terrace()
    _forge()
    _fletcher()
    _targets()
    _ballista()

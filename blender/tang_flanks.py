"""Raised watch galleries and peacock standards on the outer curtain wall."""
from math import sin, cos
from tang_gate import canopy, wing_tips, PINE, INDIGO, JADE, BRONZE, TURQUOISE
from tang_school import p, up, turned, box, face, beam, lantern, red, ink, brass, gold, pale, grey, complete


def tower(sign):
    # The open storey sits astride the wall, clear of the sloping side roofs.
    for s in [-1, 1]:
        for t in [-1, 1]:
            center = p(1.38*s, 0, 1.08*t)
            turned(center, [(-.25,.216,grey),(.32,.245,pale),(.41,.185,brass),
                            (2.76,.143,red),(2.84,.18,gold),(4.01,.123,red),
                            (4.12,.19,gold),(4.35,.22,PINE)],8)
            beam(center+up*3.69,center+up*4.19+p(-s*.53,0,0),.08,BRONZE,5)
            beam(center+up*3.69,center+up*4.19+p(0,0,-t*.53),.08,BRONZE,5)
        for x in [-1.03,-.52,0,.52,1.03]:
            box(x,3.18,s*1.12,.064,.54,.068,red)
            box(1.37*s,3.18,x*.84,.068,.54,.064,red)
        box(0,3.42,s*1.12,3.12,.095,.10,gold)
        box(s*1.37,3.42,0,.10,.095,2.41,gold)
        lantern(p(s*1.612,4.2,1.41),.77)
    for y,h,w,d,col in [(2.54,.33,3.28,2.65,PINE),(2.75,.1,3.68,2.92,gold),
                        (2.88,.16,3.55,2.85,ink),(4.24,.24,3.54,2.8,red),
                        (4.36,.06,3.64,2.84,gold)]:
        box(0,y,0,w,h,d,col)
    # A bronze warning bell hangs between the lacquered pillars.
    turned(p(0,3.14,0),[(0,.46,gold),(.08,.44,BRONZE),(.14,.36,PINE),
                        (.51,.31,PINE),(.56,.319,gold),(.76,.26,BRONZE),
                        (.83,.12,gold),(1.07,.068,ink)],12)
    canopy(4.54,2.34,1.95,.67,.089,1.31,.83,16)
    for s in [-1,1]:
        wing_tips(p(.6*s,5.844,0),p(s,0,0),.86)
    turned(up*5.85,[(0,.24,PINE),(.11,.25,gold),(.19,.135,BRONZE),
                    (.33,.18,JADE),(.5,.076,gold),(.86,.008,gold)],8)
    complete('EastBelfry' if sign>0 else 'WestBelfry',sign*10.28,7.90)


def standard(sign):
    # Each feather follows the folds of the same silk panel.
    def cloth(x, t, layer=0.):
        return p(x+.096*sign*sin(4.1*t)*t,4.42-t*(3.87-.46*abs(x)),
                 .05+.113*t*sin(6*x+2.3*t)+.148*t+layer*.012)
    for j in range(24):
        x=-.72+j*.06
        for u,v,col in [(0,.046,BRONZE),(.046,.069,gold),(.069,.88,INDIGO),
                        (.88,.90,gold),(.90,.967,PINE),(.967,1.,brass)]:
            shade = (gold if j in (1,22) else PINE if j in (0,23) else col)
            for k in range(1+int((v-u)*22)):
                a=u+(v-u)*k/(1+int((v-u)*22))
                b=u+(v-u)*(k+1)/(1+int((v-u)*22))
                face([cloth(x,a),cloth(x,b),cloth(x+.06,b),cloth(x+.06,a)],shade)
    for i in [-1,0,1]:
        # Pierced jade feather in a gilt outline, split at silk folds.
        for layer,(d,w,col) in enumerate([(0,.18,gold),(.048,.133,TURQUOISE),(.104,.085,INDIGO)]):
            def blade(u,t):
                return cloth(i*(.125+.36*t)+u*w*sin(3.14159*t),
                             .778-d-t*(.61-.143*abs(i)-2*d),layer+1)
            for j in range(12):
                a,b=j/12,(j+1)/12
                if j==0:face([blade(0,a),blade(-1,b),blade(1,b)],col)
                elif j==11:face([blade(-1,a),blade(0,b),blade(1,a)],col)
                else:face([blade(-1,a),blade(-1,b),blade(1,b),blade(1,a)],col)
    turned(p(0,0,-.18),[(-.65,.41,grey),(.10,.35,pale),(.35,.23,BRONZE),
                         (.51,.125,gold),(4.64,.073,red),(4.81,.17,brass),
                         (5.17,.115,JADE),(5.52,.007,gold)],8)
    beam(p(-.91,4.42,0),p(.91,4.42,0),.065,BRONZE,8)
    for s in [-1,1]:
        beam(p(0,4.78,-.18),p(s*.79,4.42,0),.021,gold,5)
        beam(p(.885*s,4.42,0),p(1.098*s,4.42,0),.098,gold,6,.012)
    complete('EastStandard' if sign>0 else 'WestStandard',sign*6.42,9.32)


def build_flanks():
    for sign in [-1,1]:
        tower(sign)
        standard(sign)
        for j in range(3):
            box(sign*7.13,-.30-.46*j,8.73,9.69,.44,.59,'5b6262' if j%2 else '71777a')
        box(sign*7.13,-.059,8.77,9.8,.12,.72,'aba794')
        complete('EastPlinth' if sign>0 else 'WestPlinth')

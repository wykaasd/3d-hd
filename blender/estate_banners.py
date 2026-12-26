"""Processional standards on the two upper landings."""
from math import sin, pi
from tang_school import beam, turned, p, face, gold, brass, pale, grey, red, complete
from tang_gate import INDIGO, PINE, TURQUOISE, BRONZE, JADE


def banner(sign, summit):
    phase = (.43 if summit else 1.64) + .24*sign
    turned(p(0,0,-.18), [(-.07,.493,grey),(.149,.513,pale),(.277,.456,grey),
        (.389,.338,pale),(.526,.233,BRONZE),(.613,.192,gold),(.81,.148,PINE),
        (1.08,.128,brass),(5.737,.082,red),(5.915,.145,gold),(6.042,.18,BRONZE),
        (6.147,.122,red),(6.27,.173,gold),(6.495,.125,JADE),(6.812,.009,gold)],8)
    beam(p(-1.011,5.854,0),p(1.011,5.854,0),.071,BRONZE,7)
    for s in (-1,1):
        beam(p(0,6.234,-.18),p(s*.84,5.854,0),.027,gold,5)
        beam(p(s*.961,5.854,0),p(s*1.183,5.854,0),.109,gold,6,.012)
        turned(p(s*.949,5.84,0),[(-.523,.081,red),(-.256,.042,'e32e19'),
               (-.199,.061,gold),(-.132,.08,red),(-.068,.039,brass),(0,.026,red)],6)

    def cloth(u,t,layer=0):
        wave = sin(phase+4.5*t+3.12*u)
        sway = t*(.74+.143*wave) + .156*t*sin(phase+6*t)
        hem = abs(u) if summit else 1-abs(u)
        return p(.853*u+sign*sway, 5.841-t*(4.178-.442*hem)+.148*t*wave,
                 t*(.321+.219*wave)+.022*layer)

    rows=[0,.039,.059]+[.059+j*.841/17 for j in range(1,18)]+[.923,.972,1.]
    for i in range(20):
        u,v=i/10-1,(i+1)/10-1
        for j,(a,b) in enumerate(zip(rows,rows[1:])):
            c = {0:BRONZE,1:gold,19:gold,20:PINE,21:brass}.get(j,INDIGO)
            if i in (0,19): c = PINE
            if i in (1,18): c = gold
            face([cloth(u,a),cloth(u,b),cloth(v,b),cloth(v,a)],c)
    # Gilded feather markings follow the folds all the way to the tip.
    for i in (-1,0,1):
        for k,(start,stop,width,c) in enumerate([
                (0,1,.222,gold),(.091,.905,.157,TURQUOISE),
                (.437,.819,.114,JADE),(.519,.741,.081,INDIGO)]):
            def edge(t,side):
                h=start+(stop-start)*t
                return cloth(i*(.087+.506*h)+side*width*sin(pi*t),
                             .822-h*(.697-.169*abs(i)),k+1)
            for j in range(12):
                a,b=j/12,(j+1)/12
                quad=[edge(a,-1),edge(b,-1),edge(b,1),edge(a,1)]
                face(quad[:3] if j==0 else [quad[0],quad[1],quad[3]] if j==11 else quad,c)
    # Two silk streamers tied at the spear collar.
    for i in range(2):
        def silk(t,s):
            return p(sign*(1.664+.42*i)*t,6.149-.592*t-.354*i*t+
                     .184*sin(7*t+phase)*t+s*.095*(1-.765*t),-.186+.297*t)
        for j in range(14):
            a,b=j/14,(j+1)/14
            face([silk(a,-1),silk(b,-1),silk(b,1),silk(a,1)],'eb3721' if not i else 'b21a14')
    name='Banner'+('Palace' if summit else 'Maple')+('East' if sign>0 else 'West')
    reach,y,z=(10.35,40.8,-181.3) if summit else (8.43,35.8,-170.2)
    complete(name,164+sign*reach,z,y)


def build_banners():
    for summit in (True,False):
        for sign in (-1,1):
            banner(sign,summit)

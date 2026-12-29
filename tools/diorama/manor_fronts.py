"""New sills on the public path. House names and speech remain in the story data."""
import json,math
from craft import DEST

def build(t):
    import southcity,waterward
    m=t.m
    B,L,C=m.box,m.beam,m.tube
    marks=json.loads((DEST/'thresholds.json').read_text('utf8'))
    # Offset the side entrances from neighbouring stalls and ceremonial arches.
    sills={3:(786,168),4:(990,195),6:(1204,313),11:(1446,232),12:(1756,232),
           15:(2374,234),16:(2644,233),22:(139,1339),23:(572,1348),
           28:(2161,1214),40:(2680,1365),43:(2701,1994),45:(2564,1495)}
    for j,(x,z) in enumerate(marks):
        def y_at(a,b):
            if b>=1020:return southcity.altitude(a,b)
            return waterward.height(a,b)
        y=y_at(x,z)
        dark,trim,honey='352131','c28248','f6c76b'
        accent=['31545b','8a3234','305b60','754534','7a4762'][j%5]
        m.group('hide_sill_%d'%j)
        if j in sills:
            u,v=sills[j]
            h=y_at(u,v)
            if j==3:h=y
            if j==4:h=25
            # A recessed timber frame against the wall, projecting copper caps.
            w=25 if j in (3,6,22,40,45) else 30
            B(u,h+20,v-4,w+7,42,9,dark,'wood')
            t.door(u,h+1,v+.6,w,36,j in [3,4,15,16])
            for d in (-1,1):
                a=u+d*(w*.5+2)
                B(a,h+19,v+2,3,39,4,accent,'wood')
                B(a,h+4,v+2,5,8,5,'766558','stone')
                for k in range(3):
                    B(a,h+36+k*2.3,v+3,4+k*2,2.3,6+k*3,trim if k==1 else accent,'wood')
            B(u,h+39,v+3,w+5,4,7,accent,'brocade')
            if j not in (6,22,40):
                t.roof(u,h+42,v-3,w+16,21,8,['dusk','reed','rust','smoke'][j%4],1,3.8)
            for k in range(2):B(u,h+.42+k*1.21,v+9-k*3,w+6-2*k,1.5,7,'978674','stone')
            t.lamp(u+(1 if j%2 else -1)*(w/2+2),h+33,v+7,3.94,'ff8126',False)
        if j in (29,30):
            # The pottery lane runs between the two workshops. The doors
            # turn into the lane, so strips of stone lead sideways.
            direction=-1 if j==29 else 1
            for k in range(5):
                B(x+direction*5*k,y+.86,1114-k*2,4.65,1.7,19,'b59a77','stone')
            u=2476 if j==29 else 2604
            for t0 in (1090,1119):
                B(u,27,t0,4,54,4,dark,'wood')
                B(u,42,t0,6,7,6,trim,'gold')
            B(u,51,1104,9,5,43,accent,'brocade')
        # Each doorstep catches light from an inset brass plate on the ground.
        m.group('land_thresholds')
        if j in [29,30]:continue
        for s in [-1,1]:
            u=x+13*s
            B(u,y+.74,z-1,1.7,.4,12,trim,'gold')
            C((u,y+.72,z+4),(u,y+1.12,z+4),1.47,honey,8,None,'gold')
        B(x,y+.62,z-1,25,.39,11.4,accent,'silk')
        for n in range(4):
            a=n*math.pi*.5
            def p(ang,r):return x+math.cos(ang)*r,y+.98,z-1+math.sin(ang)*r
            m.tri(p(a,4),p(a+.62,2),p(a-.62,2),honey,'gold')

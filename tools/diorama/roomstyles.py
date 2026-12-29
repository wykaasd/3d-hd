"""Additional household-specific silhouettes, working light, screens and gardens."""
from math import cos,sin,tau,pi
from random import Random
from craft import Model
from brushwork import Brush,landscape,lotus,sprig,crane,screen
import numpy as np
OPEN={0,4,7,8,10,11,12,13,18,19,22,26,28,31,33,35,41}
HEAVY={1,3,6,9,15,16,17,27,30,38,40,43,45}
FESTIVE={2,5,14,21,25,29,36,39,44}
NARROW={3,6,9,15,20,22,27,30,35,38,41,43}
def treatment(j):
    return 'open' if j in OPEN else 'iron' if j in HEAVY else 'drape' if j in FESTIVE else 'quiet'
def extras(m,j,style,colors):
    dark,wood,gold,accent,wall=colors
    B,L,C,E,Q=m.box,m.beam,m.tube,m.ell,m.quad
    rng=Random(12387+j)
    m.group('detail')
    if j in OPEN:
        # Oblique sightline from the dolly crosses all three layers. Keep
        # the entire landscape within the jambs, including at a low angle.
        B(0,28,-206,306,92,1.8,'f9d999' if j%2 else 'bee2d8','paper')
        for i in range(3):
            y0=46-i*13
            prev=None
            for k in range(26):
                x=k*12.32-154
                y=y0+sin(k*.62+j)*7+sin(k*1.32+i*2.1)*5+rng.random()*6
                z=-191+27*i
                if prev:
                    Q(prev,(x,y,z),(x,-18,z),(prev[0],-18,z),['9abec4','6a9493','356764'][i],'solid')
                    L(prev,(x,y,z),.82,['c6d7bf','89b39a','739263'][i],'leaf')
                prev=(x,y,z)
        B(0,-4,-152,319,3,89,'3c8d94','solid')
        for i in range(80):
            x=rng.uniform(-147,147)
            B(x,-2,-rng.uniform(113,180),rng.uniform(3,17),.25,.78,'93ccd2','solid')
        y=11
        for x in range(-154,156,14):B(x,y,-111,3,24,3,wood,'wood')
        for y in [7,20,24]:B(0,y,-111,327,3.5,6,dark if y!=24 else gold,'wood')
        d=1 if j%2 else -1
        for k in range(3):
            x=d*(132-k*12)
            C((x,-8,-126),(x+d*7,109-k*12,-141),2.6,'64703a',7,1.2,'wood')
            for a in range(7):
                h=13+a*8
                C((x+d*4,h,-133),(x+d*4,h+1,-133),2.8,'b29848',6,None,'wood')
                for l in range(4):
                    u=rng.choice([-1,1])*rng.uniform(8,24)
                    q=x+u*.44
                    B0=(x,h,-133)
                    m.tri(B0,(q,h+4,-131),(x+u,h-5,-135),rng.choice(['547f39','79aa5c','375d38']),'leaf')
        for i in range(5):
            x=-d*(149-i*15)
            z=-121-i*3
            L((-d*138,4,-135),(x,24+i*5,z),4.5,dark,'wood')
            for a in range(9):
                E(x+rng.uniform(-14,14),22+i*5+rng.uniform(-9,9),z+rng.uniform(-9,4),10,7,9,
                    rng.choice(['e68373','d9b78a','f9abb0'] if j%3==1 else ['d9a24a','bf5e31','c98933'] if j%3==0 else ['6d8336','7eab53','3b6d43']),6,3,'leaf')
        # Recessed pair of folding shutters
        for s in [-1,1]:
            for a in range(3):
                x=s*(152-a*12)
                B(x,53,-111,13.6,54,2,wood,-.37*(-1)**a,'wood')
                for y in [31,72]:B(x,y,-108,13,2,2,gold,'gold')
        if j in [4,12,13,33,35]:
            for k in range(3):
                x=(k-1)*29
                B(x,60,-106,23,51,1,'f8dda9','silk')
                for h in [34,86]:B(x,h,-106,26,2,2,dark,'wood')
                b=Brush(m,lambda u,v,e:(x+u,v+60,-105.25+e))
                landscape(b,10,23,k==2,j+k)
    if j in HEAVY:
        # Coursed stone piers, different voussoir colours and a stepped lintel.
        for s in [-1,1]:
            for k in range(11):
                B(s*116,4+k*8,-103,12+k%2*3,7.8,10,rng.choice(['553832','673f35','503c39','764738']),'slate')
            for k in range(6):
                B(s*(115-k*4.5),72+k*3,-102,17,3.1,9,dark,'wood')
            for k in range(11):
                z=10+k*8
                B(157*s,39,z,5,64,7.8,rng.choice(['623b2d','402632','5a302c']),'wood')
            for a in range(3):
                x=s*(130-a*12)
                L((x,84,-32),(x,39+a*7,-32),1.4,'452d21','wood')
                for k in range(6):E(x+cos(k*1.1)*2,43+a*7+k*3,-32,2,3.6,2,gold if j%2 else 'a12b18',7,3,'silk')
        B(0,66,-103,76,18,3,accent,'brocade')
    if j in FESTIVE or style=='inn':
        # Gathered stage drapes and pleated hems. The tiebacks are separate.
        silk=['9e2733','3b577c','87334a','355955','513357'][j%5]
        for d in [-1,1]:
            x=145*d
            for i in range(8):
                def hem(k,h):
                    v=h/14
                    return (d*(149-4*k-(1-v)*k*1.1+sin(pi*v)*8),100-58*v+k*1.31,-55+2.7*sin(k*2.3)-v*8)
                for h in range(14):Q(hem(i,h),hem(i+1,h),hem(i+1,h+1),hem(i,h+1),silk,'silk')
                L(hem(i,14),hem(i+1,14),1.3,gold,'gold')
            C((d*108,102,-55),(d*158,102,-55),2.1,'a7753b',9,None,'gold')
            L((d*144,47,-62),(d*133,19,-61),1.9,gold,'gold')
            E(d*133,19,-61,3.3,7,3.2,accent,7,4,'silk')
    if j%4 in [1,3] and j not in HEAVY:
        # A mat laid in two directions and an inset border with open corners.
        for side in [-1,1]:
            for k in range(3):
                a=side*(20+38*k)
                B(a,.35,7,36,.35,108,'bb9060' if k!=1 else 'a07a51','silk')
                for i in range(2):B(a,.61,-44+i*102,36,.12,1.8,accent,'silk')
                for i in range(8):B(a,.61,-35+i*12,34,.12,.45,'896838','wood')
    if j in HEAVY:
        for a in [-1,1]:
            for i in range(7):
                B(a*(78+3*sin(i*.6)),.43,77-i*21,11,.42,18,'917354','slate')
                B(a*83,.72,77-i*21,1,.15,17,'b89468','wood')
    # Edge of the cutaway. Change the outer profile without putting furniture
    # into the path. The kneewall of each gallery stops well below the actors.
    if style in ('shrine','hall','stage'):
        for s in [-1,1]:
            # Vermilion side colonnade, three-tiered cloud capitals.
            for z in (10,80):
                x=s*119
                C((x,0,z),(x,76,z),4.4,'892f25',12,3.75,'wood')
                for y,r in ((1,7),(6,6),(12,5),(66,5),(70,6)):
                    C((x,y,z),(x,y+2,z),r,gold if y>7 else 'ada082',10,None,'gold' if y>7 else 'stone')
                for k in range(3):
                    B(x,73+4*k,z,10+k*6,4,10+k*6,[gold,accent,'b35b36'][k],'wood')
            B(s*119,86,45,8,6,95,dark,'wood')
            B(s*119,89,45,9,.9,98,gold,'gold')
            for i in range(5):
                B(s*120,75,26+i*10,2,14+i%3*4,8,accent,'brocade')
    if style in ('garden','dock','inn'):
        for s in [-1,1]:
            for x in range(39,160,24):
                B(s*x,11,110,4,22,4,dark,'wood')
                E(s*x,23,110,3,3,3,gold,7,4,'gold')
                if x<151:
                    for a in (-1,1):L((s*(x+12-a*10),3,110),(s*(x+12+a*10),15,110),1.36,wood,'wood')
            B(s*99,17,110,122,3,4,accent,'wood')
            B(s*99,19,110,122,1,4,gold,'gold')
    if style in ('study','shop','home'):
        for s in [-1,1]:
            if j%3!=0 and s==(-1 if j%2 else 1):continue
            for k in range(3):
                x=s*(144-13*k)
                z=75+4*(k%2)
                B(x,25,z,13,42,2,dark,'wood')
                B(x,26,z+1.3,11,35,.8,'dea569' if j%2 else '96b6a6','silk')
                L((x-4,17,z+2),(x+4,30,z+2),1.24,wood,'wood')
                for i in range(6):
                    E(x+1+sin(i*2.4)*4,28+cos(i*2.4)*4,z+2.5,1.8,1.7,.5,['a0292e','f9c886','345648'][j%3],6,3,'silk')
                for y in (3,7,40,46):B(x,y,z,14,1.3,3,gold,'wood')
                B(x,3,z,8,4,5,dark,'wood')
    if style in ('kiln','kitchen'):
        for s in [-1,1]:
            for k in range(6):
                B(s*(42+21*k),6+k%2,110,20.65,9.6,8,'934637' if j%2 else '71615b','stone')
            B(s*95,12,110,127,3.4,10,'595051','stone')
    # Turf pots with articulated stalks at the threshold.
    for side in [-1,1]:
        if j in HEAVY and side>0:continue
        x=149*side;z=94
        C((x,1,z),(x,13,z),6,accent,9,10,'gold')
        C((x,12,z),(x,14,z),11,gold,9,None,'gold')
        for k in range(19):
            a=tau*k/19
            r=rng.uniform(5,16)
            h=rng.uniform(17,33)
            m.tri((x,13,z),(x+r*cos(a)-4,h,z+r*sin(a)),(x+r*cos(a),h+8,z+r*sin(a)),rng.choice(['89b04b','387142','34644b']),'leaf')
            if k%4==1:E(x+r*cos(a),h+6,z+r*sin(a),2.6,2,2.4,'ea9444' if j%2 else 'ed8b8d',6,3,'solid')
    # Compress the outer bays of narrow plots without changing aisle clearance.
    sx=[.92,1.15,1.0,1.31][j%4] if j not in NARROW else .82
    h=[.94,1.03,1.15,1.0,.89][j%5]
    for b in m.parts.values():
        a=np.frombuffer(b.pts,dtype=np.float32).reshape(-1,3)
        a[:,0]+=np.sign(a[:,0])*np.maximum(abs(a[:,0])-104,0)*(sx-1)
        a[:,1]*=h
    for p in m.lights:
        p[0]+=np.sign(p[0])*max(abs(p[0])-104,0)*(sx-1)
        p[1]*=h

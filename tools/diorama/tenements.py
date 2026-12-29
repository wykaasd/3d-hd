"""Playable lower storeys for Qinghe. Dimensions in craft units, +z is south.
Each survey row fixes the stairwell, passage, central furniture and window bay.
Geometry, obstacles and light apertures are generated from the same plan."""
from math import cos,sin,tau,pi
from random import Random
import numpy as np
from craft import Model,hexcol
from brushwork import screen,Brush,lotus,sprig,landscape
from eastbank import ink_sign
import north_rooms,south_rooms,stockroom
import vestibules
UP={1,2,3,4,5,6,8,9,10,13,14,15,16,18,19,20,21,23,24,25,26,27,29,32,34,35,36,37,38,39,42,43,44}
YARD={0,1,4,5,6,7,8,9,11,12,13,16,17,18,19,20,22,23,25,26,27,28,30,31,32,33,34,37,38,40,41,43,44,45}
# Hand-placed anchor, north elevation, floor, stair run, inclination of the eye.
LOTS=[
# tea, bread, orrery, watch, road office, embroidery
('tea',-60,26,'river','mat',1,7),('bake',55,12,'brick','ash',1,-9),
('dial',-53,9,'moon','star',-1,5),('map',50,37,'slit','stone',-1,-5),
('desk',-51,19,'screen','slat',-1,8),('silk',49,16,'drape','mat',1,6),
# wine, lotus, boat lunch, incense, colours, vat, paper
('casks',-59,10,'slit','ash',1,-7),('pool',67,17,'river','reed',-1,-5),
('tea',49,11,'river','slat',-1,-8),('smoke',-48,34,'moon','ash',1,5),
('silk',-52,25,'drape','star',-1,-7),('vat',55,20,'slit','stone',1,7),
('desk',62,32,'river','reed',1,-8),('school',-48,8,'shelves','slat',1,4),
# bell, copper, casting, bellows, go
('dial',59,16,'slit','stone',-1,-8),('ore',54,11,'brick','ash',1,9),
('bake',-56,33,'screen','slat',-1,7),('ore',-60,26,'brick','stone',1,5),
('go',54,22,'moon','reed',1,-8),
# south bank
('silk',-54,37,'river','mat',1,-6),('silk',61,24,'screen','slat',-1,6),
('dress',-44,8,'drape','reed',1,10),('vat',-66,34,'river','ash',1,-3),
('smoke',54,17,'screen','mat',-1,-9),('music',-52,27,'moon','slat',-1,-6),
('casks',51,28,'drape','stone',1,-6),('map',-61,21,'shelves','ash',1,5),
('cargo',62,31,'slit','slat',-1,8),('cargo',-58,17,'river','ash',1,-7),
('shrine',49,24,'moon','star',1,-5),('pots',54,32,'brick','stone',1,4),
('pool',-63,21,'river','mat',1,-9),('dress',54,25,'slit','reed',-1,5),
('desk',-55,16,'moon','mat',1,5),('school',53,11,'shelves','reed',-1,-7),
('dial',-55,27,'screen','star',1,6),('dress',53,13,'drape','star',-1,-6),
('tea',-48,13,'screen','reed',-1,8),('bake',57,27,'brick','slat',1,-6),
('shrine',-53,13,'drape','slat',1,-8),('vat',60,9,'brick','ash',-1,5),
('pots',-56,27,'river','slat',-1,7),('pots',61,12,'shelves','star',1,6),
('tea',-64,36,'slit','mat',-1,9),('music',54,15,'drape','ash',1,-7),
('ore',58,24,'brick','ash',-1,8)]
assert len(LOTS)==46 and UP|YARD==set(range(46))
assert UP&YARD==set(vestibules.PORCHES)
# Placement of the craft bench and the owner is independent of the staircase.
REVERSE={1,3,5,7,8,11,13,15,17,20,23,24,27,29,31,34,36,38,41,43,44}
def entry(j):
    return (1 if LOTS[j][1]<0 else -1)*[0,27,42,18,34,5,47,22][j%8]
GOLD='cc883f';PALE='ffda84';INK='2d1b25';CREAM='f0cc92';RED='9c2720';JADE='337065';METAL='485355'
def tint(c,d):
    return tuple(min(255,max(0,v+d)) for v in hexcol(c))
def floor(m,j,w,e,f,wood,dark,accent):
    B=m.box;L=m.beam;C=m.tube
    rng=Random(j*7+25)
    hard=f in ['ash','stone']
    m.group('plinth')
    # A shortened side wing or a projecting landing changes the footprint.
    run=101+(j%4)*5
    for a,b,end in [(-w,-103,run-(0,28,18,46,11)[j%5]),(-103,103,run),(103,e,run-(27,13,0,33)[j%4])]:
        B((a+b)/2,-12,(end-111)/2,b-a,23,111+end,'433039' if not hard else '42404a','stone')
        for k in range(7):
            if a==-103 and abs(a+(k+.5)*(b-a)/7-entry(j))<29:continue
            B(a+(k+.5)*(b-a)/7,-9,end,(b-a)/7-.42,15,3,rng.choice(['534345','423539','624b42','51434b']),'stone')
        B((a+b)/2,-1,end,b-a+1,4,4,dark,'wood')
        B((a+b)/2,.65,end+2,b-a,1,1,GOLD if not hard else '928067','gold')
        step=(end+110)/(11 if hard else 16)
        for k in range(11 if hard else 16):
            z=-110+step*(k+.5)
            cuts=[a]+list(np.arange(a+21+(k%3)*11,b-10,34 if hard else 63))+[b]
            for l,r in zip(cuts,cuts[1:]):
                c=tint(('736360' if f=='ash' else '606167') if hard else '975239' if f=='slat' else '673c30',rng.randint(-14,14))
                B((l+r)/2,-.65,z,r-l-.26,1.48,step-.2,c,'slate' if hard else 'wood')
    sill=run+vestibules.PORCHES.get(j,(0,))[0]
    for i in range(3):
        B(entry(j),-2-i*4,sill+4+7*i,70+7*i,5,8,dark if i%2 else wood,'wood')
        B(entry(j),.55-i*4,sill+7+7*i,70+7*i,.91,1,GOLD,'gold')
    if f=='star':
        # Segmented inlaid pavement instead of a rectangular carpet.
        for side in range(16):
            a=side*tau/16
            def p(k,d,y=.45):return (d*cos(k),y,d*sin(k)+5)
            m.tri((0,.45,5),p(a,60),p(a+tau/16,60),accent if side%2 else tint(accent,13),'slate')
            for r in (35,54,61):L(p(a,r,.77),p(a+tau/16,r,.77),1.15,GOLD,'gold')
            m.tri(p(a-.08,28,.69),p(a,52,.69),p(a+.08,28,.69),PALE,'gold')
        for r,c in [(25,dark),(23,GOLD),(20,accent)]:C((0,.52,5),(0,.84-r*.004,5),r,c,32,None,'gold')
    elif f in ('mat','reed'):
        for i in range(4):
            for k in range(2 if f=='mat' else 3):
                x=-68+45*i;z=(-30+63*k if f=='mat' else -46+45*k)
                length=61 if f=='mat' else 43
                B(x,.38,z,44,.54,length,('bd8d52','c79b64','cda06b')[(i+k)%3],'silk')
                for d in (-1,1):B(x+d*21,.75,z,1.95,.26,length,accent,'brocade')
                for t in range(8):B(x,.72,z+length*(t-4)/8,39,.18,.41,'987043','wood')
    elif f=='slat':
        x=-(1 if LOTS[j][1]>0 else -1)*15
        B(x,.4,2,56,.48,165,accent,'silk')
        for d in (-1,1):
            for a in [24,27]:B(x+d*a,.72,2,1,.16,165,GOLD,'gold')
            for t in range(13):
                L((x+d*17,.78,t*12-75),(x+d*21,.78,t*12-69),1.1,CREAM,'silk')
    else:
        for s in (-1,1):
            for k in range(8):
                B(s*31,.27,k*18-54,7,.6,17.5,tint('937c62',rng.randint(-22,24)),'stone')

def stair(m,d,j,wood,dark,accent):
    B,L,C=m.box,m.beam,m.tube
    x=132*d
    m.group('stepflight')
    # A stair section is traversed by walking. It ends at the upper landing.
    sandstone=j in [2,3,14,15,16,24,29,38,42]
    if sandstone:wood,dark,accent='887464','58494a','693d31'
    for n in range(12):
        h=5.25*(n+1); z=60-8*n
        openwork=(j%3==1 and not sandstone)
        B(x,h-1.5 if openwork else h*.5,z,45,3 if openwork else h,8,dark,'stone' if sandstone else 'wood')
        B(x,h-.7,z,46,1.7,8.6,tint(wood,17),'stone' if sandstone else 'wood')
        if j in (2,5,8,9,13,14,18,21,23,29,35,36,39,44):
            B(x,h+.32,z,26,.47,8,accent if not sandstone else RED,'silk')
            for s in (-1,1):B(x+s*11,h+.65,z,.83,.25,8,GOLD,'gold')
        B(x,h-.7,z+4.35,46,.85,.62,GOLD,'gold')
        for s in (-1,1):
            if n%2==1:continue
            C((x+21*s,h,z),(x+21*s,h+21,z),1.5,accent,8,None,'wood')
    for s in [-1,1]:
        for dh,c in [(0,dark),(19,wood),(21,GOLD)]:L((x+21*s,3+dh,64),(x+21*s,66+dh,-34),2.25,c,'wood')
        if j%3!=0:
            for i in range(5):
                q=x+21*s
                for k in (-1,1):
                    L((q,9+i*10.5,57-i*16),(q,21+i*10.5+3*k,57-i*16-6*k),1.6,wood,'wood')
    B(x,61,-57,56,6,47,wood,'wood')
    for z in (-78,-49):
        B(x+d*23,33,z,5,66,6,dark,'wood')
        B(x,59,z,54,4,6,accent,'brocade')
    for k in range(6):B(x,65,-38-7*k,54,1,6.8,tint(wood,8-k*3),'wood')
    for s in [-1,1]:
        C((x+21*s,0,64),(x+21*s,27,64),2.8,dark,8,None,'wood')
        m.ell(x+21*s,28,64,3.4,3,3.4,PALE,9,4,'gold')
    B(x,86,-76,49,45,6,'383541','wood')
    for t in range(8):B(x-18+5*t,86,-72,1.6,41,1,wood,'wood')
    B(x,106,-58,59,5,47,dark,'wood')
    B(x,104,-33,61,6,4,accent,'brocade')
    for k in range(6):B(x-20+8*k,96,-35,7.6,11+3*sin(k),2,accent,'silk')
    m.light(x,88,-31,'ffa456',79,1.7)

def hanging(m,x,y,z,c,dark,rad=7):
    B,L,C,E=m.box,m.beam,m.tube,m.ell
    C((x,y,z),(x,y+28,z),.62,dark,6,None,'wood')
    for h in [-11,10]:C((x,y+h,z),(x,y+2+h,z),rad*.76,dark,10,None,'wood')
    E(x,y,z,rad,11,rad,c,12,6,'glow')
    for k in range(10):
        a=tau*k/10
        for s in (-1,1):
            L((x+cos(a)*rad,y,z+sin(a)*rad),(x+cos(a)*rad*.57,y+10*s,z+sin(a)*rad*.57),.45,'77321f','wood')
    C((x,y-11,z),(x,y-22,z),.94,RED,6,2.15,'silk')
    m.light(x,y-6,z+3,'ff9e48',106,1.33)

def portal(m,d,j,wood,dark,accent):
    # A covered link with a proper opening in the party wall.
    B,L,C,E=m.box,m.beam,m.tube,m.ell
    m.group('gardenwalk')
    x=d*145; z=20
    for i in range(8):
        B((158+i*8)*d,-2,z,7.85,4,55,wood if i%2 else dark,'wood')
    for s in [-1,1]:
        for k in range(4):
            p=(156+k*16)*d
            B(p,11,z+27*s,3,26,3,dark,'wood')
            E(p,24,z+27*s,2.5,2.5,2.5,PALE,7,3,'gold')
        B(d*183,19,z+27*s,60,3,3,accent,'wood')
        B(x,47,z+35*s,7,94,8,dark,'wood')
        for y in [3,78,84]:B(x,y,z+35*s,10,4,10,GOLD,'gold')
        for t in range(5):
            w=4+t*3
            B(x,71+t*3,z+(36-w*.47)*s,6,3,w,wood,'wood')
    B(x,85,z,9,9,85,accent,'brocade')
    for k in range(15):
        C((x-11,93,z-42+6*k),(x+11,93,z-42+6*k),3.3,'35515a',8,None,'roof')
    if j%3==1:
        for s in [-1,1]:
            for k in range(13):
                def p(a):return x,34+35*sin(a),z+s*36*cos(a)
                L(p((k-6)*.23),p((k-5)*.23),3.9,wood,'wood')
    hanging(m,x-d*4,59,z-32,'ffb940',dark,6.3)
    for k in range(7):
        u=d*(206+sin(k)*8)
        a=z+(-1 if k%2 else 1)*(28+k*2)
        C((u,-14,a),(u,38+k*3,a+8),1.72,'718343',6,None,'wood')
        for v in range(5):
            h=16+v*6
            m.tri((u,h,a+4),(u+8,h+7,a+4),(u-3+v*5,h+11,a-6),'7f9e44','leaf')

def elevation(m,j,w,e,style,f,dark,wood,gold,accent,wall,step,gate):
    B,L,C,E=m.box,m.beam,m.tube,m.ell
    m.group('frame')
    rng=Random(j+1114)
    height={'river':94,'screen':104,'drape':116,'brick':92,'slit':111,'shelves':119,'moon':105}[style]+j%4*3
    hh=height
    if style!='river':B((e-w)/2,hh/2,-111,e+w,hh,5,wall if style!='brick' else '713c36','plaster')
    if style=='brick':
        for k in range(10):
            for x in range(-148+(k%2)*13,153,28):
                B(x,5+k*10,-107,27.2,9.5,4,tint('734b41',rng.randint(-23,18)),'stone')
        for x in [-79,12,93]:
            B(x,52,-103,52,18,3,'ffcf7c','paper')
            for i in range(6):B(x+10*i-25,52,-101,2.7,22,3,dark,'wood')
            for h in [41,63]:B(x,h,-102,58,4,5,dark,'wood')
    elif style=='moon':
        # Moon window showing a freestanding landscape and carved plum branch.
        x=(-25,24,0,32)[j%4]
        C((x,58,-108),(x,58,-104),42,dark,48,None,'wood')
        C((x,58,-104),(x,58,-103),38,'ffe29f',48,None,'paper')
        b=Brush(m,lambda u,v,t:(u+x,58+v,-102+t))
        sprig(b)
        for s in [-1,1]:
            screen(m,x+s*73,57,-105,34,63,j%2,True)
            for t in range(6):B(x+42*s+2*s*t,56,-105,.96,71,2,wood,'wood')
    elif style=='shelves':
        for x in [-109,-48,13,74,135]:
            for k in range(5):
                B(x,10+k*22,-105,61,3,9,wood,'wood')
                for n in range(10):
                    c=rng.choice(['a84b36','d3ac68','5a7879','885240','e9cf9a'])
                    h=rng.uniform(10,18)
                    B(x-26+5.7*n,11+k*22+h/2,-104,4.6,h,7,c,'silk')
                    B(x-26+5.7*n,15+k*22,-100,4.6,.83,1,CREAM,'silk')
            B(x-30,58,-102,3,113,7,dark,'wood')
        screen(m,0,64,-96,49,89,True,False)
    elif style=='river':
        # Three cut banks and a canopy seen behind open shutters.
        B(0,34,-177,332,93,1,'f3db9d','paper')
        for layer in range(3):
            z=-163+layer*17
            for t in range(24):
                def ridge(k):return -162+k*13.5,52-13*layer+6*sin(k*.83+layer+j)+4*sin(k*2.37),z
                a,b=ridge(t),ridge(t+1)
                m.quad(a,b,(b[0],-10,z),(a[0],-10,z),['8eb1ae','55827c','346167'][layer],'solid')
        for d in [-1,1]:
            for k in range(7):
                x=d*(146-k*13)
                L((d*142,0,-118),(x,29+4*k,-120),3.1,'6c412f','wood')
                for a in range(9):
                    E(x+rng.uniform(-12,12),28+k*4+rng.uniform(-8,7),rng.uniform(-132,-116),rng.uniform(5,11),6,7,
                    rng.choice(['cf746b','eea18c','ffd9b6'] if j%3==1 else ['789343','596c28','d7aa43']),7,3,'leaf')
        for x in range(-150,151,30):B(x,15,-109,3,30,4,wood,'wood')
        B(0,25,-107,310,4,5,accent,'brocade')
        B(0,hh-9,-109,320,17,6,accent,'brocade')
        for x in [-90,-29,31,98]:B(x,hh/2,-108,3,hh,5,dark,'wood')
    else:
        for x in [-92,0,92]:
            width=41 if style=='slit' else 81
            high=61 if style!='drape' else 71
            B(x,58,-106,width,high,3,'ffd996','paper')
            for k in range(11):
                u=x+width*(k-5)/10
                B(u,58,-103,1.58,high,3,wood,'wood')
            for h in [-.5,-.4,.28,.41,.5]:B(x,58+h*high,-103,width,2,3,dark,'wood')
            for k in range(5):
                for s in [-1,1]:
                    p=x+(k-2)*width/5
                    L((p,50,-102),(p+s*width/10,60,-102),1.58,dark,'wood')
                    L((p,70,-102),(p+s*width/10,60,-102),1.58,dark,'wood')
        if style=='drape':
            for x in [-122,-42,42,122]:
                for k in range(9):
                    def cloth(i,t):return x+(i-4)*4.3*(.35+.62*t*t),43+t*67,-92+4*cos(2.4*i)+sin(5*t)*3
                    for a in range(8):m.quad(cloth(k,a/8),cloth(k+1,a/8),cloth(k+1,(a+1)/8),cloth(k,(a+1)/8),accent,'silk')
                    L(cloth(k,.1),cloth(k+1,.1),1.32,GOLD,'gold')
        if style=='slit':
            for x in [-48,48]:screen(m,x,64,-102,32,73,True)
    for s,bound in [(-1,w),(1,e)]:
        for x in (s*(bound-4),s*(108 if style=='brick' else 137)):
            C((x,0,-103),(x,hh+4,-103),4.1,dark,8,None,'wood')
            for y in [7,hh-21,hh-12]:B(x,y,-103,11,3.4,11,gold,'gold')
        x=s*bound
        if s not in (gate,step):continue
        if s==gate:portal(m,s,j,wood,dark,accent)
        if s==step:stair(m,s,j,wood,dark,accent)
        length=(101+(j%4)*5)-((0,28,18,46,11)[j%5] if s<0 else (27,13,0,33)[j%4])
        for l,u in ([(-109,-17),(57,length)] if s==gate else [(-109,length)]):
            if u<=l+2:continue
            # Wood parapets alternate with glazed banks, and high loft returns.
            height=94 if s==step else (38 if style=='river' else 76)
            B(x,height*.49,(l+u)/2,5,height,u-l,wood if style=='brick' else wall,'plaster')
            for y in [5,21,height]:B(x-s*2,y,(l+u)/2,5,4,u-l+4,dark,'wood')
            for z in [l,u]:B(x,height*.5,z,7,height+7,6,dark,'wood')
            if u-l>=50 and height>50:
                B(x-3*s,(height+21)/2,(l+u)/2,2,height-27,u-l-6,'fbc16d','paper')
                for z in range(l+5,u,9):B(x-4*s,(height+21)/2,z,2,height-22,1.6,wood,'wood')
                B(x-4*s,41,(l+u)/2,2,2,u-l,dark,'wood')
    for y,r,c in [(4,5,wood),(hh-5,10,dark),(hh+1,3,accent),(hh+3,1,gold)]:
        B((e-w)*.5,y,-104,w+e+7,r,11,c,'wood')
    if style in ('screen','slit','brick','shelves'):
        for x in range(-143,146,38):
            for k in range(3):
                B(x,hh-14+k*3,-100+k*2,9+k*6,3,12+k*3,wood if k!=1 else gold,'wood')
    return hh

def island(m,j,kind,x,z,dark,wood,accent):
    m.group('salon')
    B,L,C,E=m.box,m.beam,m.tube,m.ell
    rng=Random(120+j)
    def urn(x,y,z,r,col):
        for a,b,h,k in [(.46,.83,0,.35),(.83,1,.35,1.27),(1,.48,1.27,1.63),(.48,.46,1.63,1.9),(.55,.54,1.9,2.07)]:
            C((x,y+h*r,z),(x,y+k*r,z),a*r,col if h!=1.9 else GOLD,12,b*r,'slate')
        C((x,y+2*r,z),(x,y+2.1*r,z),.4*r,INK,10,None,'wood')
        C((x,y+r,z),(x,y+1.1*r,z),r,CREAM,12,None,'slate')
    def planks(x,z,w,d,h):
        for s in [-1,1]:
            for a in [-1,1]:B(x+s*(w*.5-4),h*.5,z+a*(d*.5-3),4,h,4,dark,'wood')
            B(x+s*(w*.5-4),h*.3,z,3,3,d,wood,'wood')
        B(x,h-3,z,w-3,6,d-3,dark,'wood')
        B(x,h,z,w,2,d,wood,'wood')
        B(x,h-2,z+d/2,w,.81,.71,GOLD,'gold')
    w,d=54,34
    if kind in ('tea','go','smoke'):
        w=d=44
        h=18 if kind!='smoke' else 28
        for a,b,r,c in [(0,4,16,dark),(4,h,6,wood),(h,h+3,22,dark),(h+3,h+4,21,wood)]:
            C((x,a,z),(x,b,z),r,c,12,None,'wood')
        h+=4
        if kind=='go':
            B(x,h+1,z,28,2,28,'d59e56','wood')
            for i in range(13):
                B(x+i*2-12,h+2.2,z,.35,.22,24,INK)
                B(x,h+2.2,z+i*2-12,24,.22,.35,INK)
            for k in range(45):
                E(x+2*rng.randint(-5,5),h+2.6,z+2*rng.randint(-5,5),.96,.74,.96,INK if k%2 else CREAM,8,4)
        elif kind=='smoke':
            C((x,h,z),(x,h+8,z),9,'3c6567',12,13,'gold')
            C((x,h+8,z),(x,h+9,z),14,GOLD,12,None,'gold')
            for i in range(9):L((x+i*.74-4,h+6,z),(x+i*1.12-5,h+31+sin(i),z+i*.58),.65,RED,'wood')
        else:
            E(x,h+6,z,7,6,7,accent,12,5,'slate')
            C((x,h+10,z),(x,h+12,z),5,PALE,12,None,'slate')
            C((x+4,h+5,z),(x+14,h+10,z),2.2,accent,8,1,'slate')
            for a in range(3):
                u=x+13*cos(a*1.98);v=z+13*sin(a*1.98)
                C((u,h,v),(u,h+4,v),2.37,CREAM,12,4.1,'slate')
                C((u,h+4,v),(u,h+4.2,v),3.3,'9f381c',10,None,'solid')
    if kind in ('pool','vat'):
        w,d=48,51
        C((x,0,z),(x,14,z),20,'705345' if kind=='vat' else '48606b',18,24,'stone')
        for h in [4,12,14]:C((x,h,z),(x,h+1.4,z),22+h/4,GOLD if h<14 else dark,18,None,'wood')
        C((x,14,z),(x,15.4,z),22,'265576' if kind=='vat' else '37837a',18,None,'water')
        if kind=='pool':
            for k in range(8):
                a=k*2.4
                u=x+cos(a)*k*2.3;v=z+sin(a)*k*2.3
                C((u,15,v),(u,16,v),6,'618333',10,None,'leaf')
                if k%2:
                    L((u,15,v),(u,28,v),.9,JADE,'wood')
                    for n in range(7):E(u+3*cos(n),28+sin(k),v+3*sin(n),1.7,3,1.7,'ffa695',6,3,'silk')
        else:L((x-8,10,z-3),(x+17,37,z+9),3,wood,'wood')
    if kind in ('casks','ore','cargo','pots'):
        w,d=56,37
        B(x,3,z,w,6,d,dark,'wood')
        if kind=='ore':
            for i in range(38):
                E(x+rng.uniform(-20,20),rng.uniform(5,15),z+rng.uniform(-14,14),5,rng.uniform(4,9),5,rng.choice([METAL,'814135','58817a','c37d44']),5,3,'stone')
        elif kind=='cargo':
            for k in range(3):
                u=x+(-13 if k==0 else 13 if k==1 else 0);h=14+16*(k==2)
                B(u,h,z,25,16,26,wood,'wood')
                for s in [-1,1]:B(u+7*s,h,z,2,17,27,CREAM,'silk')
                B(u,h,z+13.5,5,9,1.1,RED,'silk')
        else:
            for k in range(3):
                u=x+16*(k-1)
                urn(u,6,z+(-6 if k==1 else 6),[8,12,9][k],rng.choice([JADE,'34527e',CREAM]) if kind=='pots' else '7f4332')
                if kind=='casks':B(u,7+[16,24,18][k],z+(-6 if k==1 else 6),11,2,11,RED,'silk')
    if kind in ('dial','shrine'):
        w=d=39
        for a,y,r,c in [(0,6,21,dark),(6,9,18,GOLD),(9,23,9,accent),(23,26,17,GOLD),(26,29,18,dark)]:
            C((x,a,z),(x,y,z),r,c,8,None,'wood')
        if kind=='dial':
            C((x,29,z),(x,30,z),17,JADE,32,None,'gold')
            for i in range(24):
                a=tau*i/24
                L((x+cos(a)*12,30.6,z+sin(a)*12),(x+cos(a)*16,30.6,z+sin(a)*16),.71,PALE,'gold')
            L((x,30,z),(x+6,46,z-7),1.5,PALE,'gold')
        else:
            hanging(m,x,48,z,'ff933a',dark,10)
            for s in [-1,1]:B(x+s*14,49,z,2,39,3,wood,'wood')
            B(x,68,z,33,4,8,dark,'wood')
    if kind in ('dress','silk'):
        w,d=52,22
        for s in [-1,1]:
            B(x+s*22,28,z,3,56,3,wood,'wood')
            B(x+s*22,2,z,6,4,22,dark,'wood')
        L((x-26,50,z),(x+26,50,z),3.2,wood,'wood')
        for k in range(5):
            u=x+8*k-16;h=rng.uniform(26,44) if kind=='silk' else 18+24*(0<k<4)
            c=rng.choice([accent,'bd513f','d6aa66',JADE,CREAM]) if kind=='silk' else accent
            B(u,51-h/2,z,7.92,h,4,c,'silk')
            B(u,53-h,z+2.2,7.76,1.4,.75,GOLD,'gold')
            for y in [36,41]:B(u,y,z+2.3,1.5,1.5,.8,PALE,'silk')
    if kind in ('map','school','music','desk','bake'):
        w,d=62,26
        planks(x,z,w,d,27 if kind in ('map','bake') else 18)
        y=28 if kind in ('map','bake') else 19
        if kind=='music':
            B(x,y+2,z,55,4,13,'522131','wood')
            for i in range(7):B(x,y+5,z-5+1.65*i,54,.4,.52,CREAM,'gold')
            for s in [-1,1]:B(x+23*s,y+5,z,2,1,14,GOLD,'gold')
        elif kind=='bake':
            for k in range(6):
                u=x+(k%3-1)*17;v=z+(k//3-.5)*11
                E(u,y+2,v,6,2.6,5,'e5a24e' if j!=16 else '853521',8,4,'stone')
                for n in range(6):E(u+cos(n)*3,y+4,v+sin(n)*2,.53,.62,.55,CREAM,5,3)
        else:
            B(x,y+.6,z,39,1,21,CREAM,'silk')
            for k in range(10):
                for i in range(3):B(x+k*3-14,y+1.3,z-5+4*i,1.2,.38,rng.uniform(1.3,3.74),INK,'wood')
            for s in [-1,1]:C((x+s*19,y+2,z-11),(x+s*19,y+2,z+11),2.4,GOLD,8,None,'wood')
            if kind=='school':
                planks(x,z+23,48,10,9)
                d+=18;z+=9
    return [x-w/2-7,z-d/2-7,x+w/2+7,z+d/2+7]

def build(m,j,r,colors):
    dark,wood,gold,accent,wall=colors
    kind,x,z,style,f,run,angle=LOTS[j]
    accent=['244253','963129','2c6562','80344b','28575e','413653','305574'][j%7]
    step=run if j in UP else 0
    gate=-run if j in YARD else 0
    # An open side has its own depth and junction with the entrance porch.
    w=164 if step==-1 else 152 if gate==-1 else 163
    e=164 if step==1 else 152 if gate==1 else 163
    floor(m,j,w,e,f,wood,dark,accent)
    h=elevation(m,j,w,e,style,f,dark,wood,gold,accent,wall,step,gate)
    # Reuse each trade's actual instruments. Side stores occupied by stairs
    # or the covered passage are removed without touching any dialogue table.
    flip=-1 if j in REVERSE else 1
    class Fit(Model):
        def face(self,pts,color,mat='solid'):
            centre=flip*sum(p[0] for p in pts)/len(pts)
            if abs(centre)>103:return
            if flip<0:pts=[(-x,y,z) for x,y,z in reversed(pts)]
            m.face(pts,color,mat)
        def group(self,name):m.group(name)
        def light(self,x,y,z,*args):
            if abs(x)<103:m.light(x*flip,y,z,*args)
    m.group('interior')
    gear=Fit()
    (north_rooms if j<19 else south_rooms).build(gear,r['id'])
    if j<19:stockroom.extras(gear,j)
    m.group('lanterns')
    if style in ('river','screen','slit','brick'):
        ink_sign(m,(j%3-1)*33,h-10,-94,77,14,r['name'],gold,dark)
    for n in range(1+j%3):
        u=[-91,78,-17][n]
        z0=-49 if n%2 else -65
        y=65+8*((j+n)%3)
        m.beam((u,y+28,z0),(u,h-4,-102),2.95,dark,'wood')
        hanging(m,u,y,z0,'ff6723' if j%2 else 'ffb030',dark,6+n%2*2)
    if x*gate>0:
        size=38 if kind in ('map','school','music','desk','bake') else 35
        x=gate*min(abs(x),85-size)
    blocks=[island(m,j,kind,x,z,dark,wood,accent)]
    m.light(54*flip,48,-48,'ffcd8a',87,.7)
    wings(m,j,h,blocks,wood,dark,accent)
    front=101+j%4*5
    if step and gate:
        bay=vestibules.build(m,j,entry(j),front,dark,wood,accent)
        porch=vestibules.PORCHES[j][0]
    else:
        import wingrooms
        s=-(step or gate)
        length=front-((0,28,18,46,11)[j%5] if s<0 else (27,13,0,33)[j%4])
        m.group('hide_side')
        bay=wingrooms.build(m,j,s,length,wood,dark,accent)
        porch=0
    threshold(m,j,wood,dark,accent)
    # A section through neighbouring tiled eaves and the dark waterside lane.
    m.group('hide_eaves')
    for s in (-1,1):
        for i in range(17):
            u=s*(179+4*i)
            v=157+i*1.8+22*(s>0)
            m.box(u,12+1.29*i,v,5,5,79,'233143','roof')
            m.tube((u,15+1.29*i,v-41),(u,15+1.29*i,v+40),1.56,'42525a',7,None,'roof')
    return dict(step=step,gate=gate,blocks=blocks,angle=angle,flip=flip,entry=entry(j),bay_rect=bay,porch=porch,span=435+9*(j%4)+porch*.46,
                window=style,wall=h,opening=run*(1 if j%3 else -1),height=101+j%4*5)

def wings(m,j,h,blocks,wood,dark,accent):
    """Broken front bays. Keep the side exits at (94,19) & (94,70) clear."""
    kind,x,z,style,f,run,angle=LOTS[j]
    B,L,C,E,Q=m.box,m.beam,m.tube,m.ell,m.quad
    d=1 if x>0 else -1
    rng=Random(8101+j)
    front=101+j%4*5
    m.group('hide_wings')
    # The threshold is off centre. Claustra, rails or a veranda close the extra bay.
    for s in [-1,1]:
        u,v=(entry(j)+35,102) if s>0 else (-102,entry(j)-35)
        if v<=u:continue
        rail=10 if f in ['ash','stone'] else 17
        B((u+v)/2,4,front,v-u,7,5,dark,'wood')
        for height,c in [(rail,wood),(rail+2,GOLD)]:
            B((u+v)/2,height,front,v-u,2,4,c,'wood')
        for n in range(int((v-u)/12)+1):
            t=u+n*(v-u)/max(1,int((v-u)/12))
            B(t,rail*.5,front,2.1,rail,2.1,wood,'wood')
        post=entry(j)+s*35
        C((post,0,front),(post,rail+6,front),3.4,dark,8,None,'wood')
        E(post,rail+7,front,3.3,2.6,3.3,PALE,7,4,'gold')
    if j in [2,3,4,5,6,8,9,10,13,14,16,18,19,21,23,25,26,29,34,35,36,38,39,43,44]:
        # Inner arcade: a lintel over a section of the trading floor. Its
        # paired columns are structural and cannot be walked through.
        s=d
        z0=50 if z<24 else 61
        post=s*(51+4*(j%5))
        height=72+6*(j%3)
        B((post+104*s)/2,height,z0,abs(104*s-post)+14,5,7,dark,'wood')
        B((post+104*s)/2,height-4,z0,abs(104*s-post)+14,3,7,accent,'brocade')
        for t in [post,104*s]:
            C((t,1,z0),(t,height+5,z0),3.16,wood if j%3 else '852924',10,3.3,'wood')
            for y0,r,c in [(4,5,'796761'),(9,4.2,GOLD),(height-8,5,GOLD),(height-4,6,wood),(height+4,5,GOLD)]:
                C((t,y0-2,z0),(t,y0+1,z0),r,c,8,None,'gold' if c==GOLD else 'wood')
            for a in (1,-1):L((t,height-15,z0),(t+13*a,height-3,z0),2.37,wood,'wood')
        blocks.append([post-9,z0-9,post+9,z0+9])
        if s not in (run if j in UP else 0,-run if j in YARD else 0):
            blocks.append([104*s-9,z0-9,104*s+9,z0+9])
        if j in (5,9,10,19,21,23,25,36,39,43,44):
            for k in range(6):
                u=post+(104*s-post)*(k+.5)/6
                length=15+16*abs((k-2.5)/3)**1.7
                B(u,height-5-length*.5,z0,abs(104*s-post)/6, length,1.2,accent,'silk')
                B(u,height-5-length,z0+.24,abs(104*s-post)/6,.83,1.5,GOLD,'gold')
        else:
            for k in range(7):
                u=post+(104*s-post)*(k+.5)/7
                B(u,height-9,z0,2,12,2,wood,'wood')
            B((post+104*s)/2,height-14,z0,abs(104*s-post),1,2,GOLD,'gold')
    if j in (0,7,8,18,19,22,28,31,33,37,40,41):
        # A recessed bed of moss below a broken lattice. Different species
        # at the laundry, print shop and riverside teahouses.
        t=d*69
        B(t,4,87,49,7,17,'55433a','stone')
        for k in range(22):
            u=t+rng.uniform(-22,22)
            v=87+rng.uniform(-7,7)
            E(u,8,v,4,2+rng.random()*5,3,'567339' if k%3 else '8c9272',6,3,'stone')
            y=rng.uniform(17,35)
            L((u,9,v),(u+5,y,v),.86,'486337','wood')
            for n in range(2):
                m.tri((u+3,y-6,v),(u-7+n*18,y,v+3),(u-5+n*17,y+6,v),'729537','leaf')
            if k%3==0:E(u+5,y+2,v,3,2,3,'f48b67' if j%2 else 'f7cf8f',7,3,'silk')
        blocks.append([t-31,74,t+31,101])
    elif j in (1,6,11,15,16,17,24,26,27,30,38,42,45):
        # A second low counter across the front wing with an opening at the side.
        u=d*58
        for a in [-1,1]:B(u+a*27,9,89,4,18,14,wood,'wood')
        B(u,16,89,64,4,17,dark,'wood')
        B(u,18,89,65,2,18,wood,'wood')
        for i in range(5):
            v=u+(i-2)*11
            if j in [1,38,42,30,6]:
                C((v,19,89),(v,24,89),2.3,CREAM if j!=30 else 'b36338',10,5,'slate')
                C((v,24,89),(v,24.5,89),4.22,'93402a' if j!=42 else JADE,10,None,'slate')
            else:
                for n in range(3):
                    B(v,20+2.45*n,89,8,2,10,rng.choice([METAL,wood,'7a6247']),'stone')
        blocks.append([u-37,74,u+37,102])
    else:
        # Slide a painted screen across one bay, and open a second from its end.
        u=d*66
        for k in range(3):
            v=u+(k-1)*17
            B(v,3,88,12,5,9,dark,'wood')
            screen(m,v,23,88+(k%2)*3,16,35,k==1)
        blocks.append([u-31,77,u+31,100])
    # The lane below a cut wall stays in shadow. Offset stonework and plants
    # soften the silhouette without enclosing the camera in a second room.
    m.group('neighbours')
    for s in [-1,1]:
        for i in range(14):
            u=s*rng.uniform(182,246)
            v=rng.choice([-97,-80,75,106,141])+rng.uniform(-16,16)
            E(u,-17,v,rng.uniform(12,28),rng.uniform(8,18),rng.uniform(13,27),'29333d',7,4,'stone')
            for n in range(3):
                E(u+rng.uniform(-17,17),rng.uniform(-10,16),v+6*n,12,9,12,rng.choice(['1d3930','20352a','274040','333633']),7,3,'leaf')
    for k in range(6):
        B(0,-20,133+k*13,510,5,13,'151d29','stone')
    for s in [-1,1]:
        q=s*168
        B(q,-13,-3,62,17,295,'1a2531','stone')

def threshold(m,j,wood,dark,accent):
    # Fully model the eave on the street side. It rises out of the line of
    # sight during the entry dolly, with the rear beams staying in place.
    B,L,C=m.box,m.beam,m.tube
    x=entry(j);z=102+5*(j%4)+vestibules.PORCHES.get(j,(0,))[0]
    m.group('portico')
    for d in [-1,1]:
        C((x+d*35,5,z),(x+d*35,84,z),3.6,dark,10,None,'wood')
        for i in range(4):
            B(x+d*35,70+i*3,z,10+i*5,3.1,9+i*5,accent if i%2 else wood,'wood')
    B(x,76,z,125,8,10,accent,'brocade')
    B(x,80,z,134,2,11,GOLD,'wood')
    for k in range(29):
        u=x+(k-14)*5
        v=83+abs((k-14)/14.)**3*12
        L((u,v+15,z-27),(u,v,z+15),6.5,'273946','roof')
        C((u,v+18,z-27),(u,v+3,z+15),1.5,'41545a',7,None,'roof')
        C((u,v+2,z+14),(u,v+2,z+17),2.12,GOLD if k%5==0 else '546466',8,None,'roof')

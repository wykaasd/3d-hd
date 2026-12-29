"""Zhenxing, the two-masted courier moored at Luoxia's cedar pier.
Generate from the project root using python river/ruins/airship.py.
"""
from pathlib import Path
from math import cos,sin,pi,tau
from random import Random
import sys
HERE=Path(__file__).resolve().parent
sys.path.insert(0,str(HERE.parents[1]/'tools'/'diorama'))
import craft
craft.DEST=HERE
m=craft.Model()
beam,tube,ell,box,tri,quad=m.beam,m.tube,m.ell,m.box,m.tri,m.quad
gold='ffce75'
jade='a6ffda'
bronze='d68a3e'
black='352338'
red='ce4327'
ocean='144559'
rng=Random(3712)
def plus(a,x=0,y=0,z=0):return (a[0]+x,a[1]+y,a[2]+z)
def link(a,b,t):return tuple(x+(y-x)*t for x,y in zip(a,b))
def cord(a,b,thick=.55,c=black,dip=3):
    first=a
    for j in range(1,10):
        t=j/9
        q=plus(link(a,b,t),0,-dip*sin(t*pi),0)
        beam(first,q,thick,c,mat='wood')
        first=q
def panel(verts,offset,c,mat='wood'):
    m.shell(verts,[plus(p,0,0,offset) for p in verts],c,mat)
def lamp(x,y,z,r):
    ell(x,y,z,r,r*1.24,r,'ff9a53',10,5,'glow')
    ell(x,y,z+r*.66,r*.58,r*.9,r*.47,'ffe297',8,4,'glow')
    for i in (-1,1):
        tube((x,y+i*r,z),(x,y+i*1.42*r,z),.65*r,black,8)
        tube((x,y+i*r,z),(x,y+i*1.16*r,z),.78*r,gold,8,mat='gold')
    beam((x,y-r*1.3,z),(x+1,y-r*2.3,z),1.26,red,mat='leaf')
def gem(x,y,z,r,s=1,c=jade):
    for k,col in enumerate((gold,ocean,c)):
        a=r*(1-.28*k)
        Z=z+k*s*.69
        vertices=[(x-a,y,Z),(x,y+a*.77,Z),(x+a,y,Z),(x,y-a*.77,Z)]
        quad(*vertices,col,mat='glow' if k==2 else 'gold')

def hull():
    # Broad shoulder and fine run towards the head. All the stringers follow the sheer.
    def p(t,h,s=1):
        aft=max(0.,-t)
        bow=max(0.,t)
        height=7*aft**4+18*bow**3
        width=22.5*(1.-.85*abs(t)**2.7)
        return 99*t*(1.-h*.17)+2*h,height-23*h,width*(1-h*h*.92)*s
    n=36
    for i in range(n):
        a=i*2/n-1
        b=(i+1)*2/n-1
        for j in range(8):
            side=j/4-1
            col=rng.choice(('996044','a7684c','b37548','ae735a'))
            quad(p(a,0,side),p(b,0,side),p(b,0,side+.245),p(a,0,side+.245),col,'wood')
        for s in (-1,1):
            for j,col in enumerate(['59303c','6c3032','994330','783d32','b36d42','b57346','9d6141','552a31']):
                lo=j/8
                hi=(j+1)/8
                quad(p(a,lo,s),p(a,hi,s),p(b,hi,s),p(b,lo,s),col,'wood')
            for f,w,c in [(0,2.7,gold),(.43,1.3,bronze),(.73,1.15,'ffedbc'),(.91,1.5,black)]:
                beam(p(a,f,s),p(b,f,s),w,c,mat='gold')
            if i%2==0 and .13<a+1<1.86:
                gem(*plus(p(a,.23,s),0,0,.74*s),3.55,s)
            if 5<i<32:
                h=11
                A=plus(p(a,0,s),0,h,0)
                B=plus(p(b,0,s),0,h,0)
                beam(A,B,1.57,bronze,mat='gold')
                beam(plus(A,0,-1.4),plus(B,0,-1.4),1.08,black)
                if i%2==0:
                    beam(p(a,0,s),A,2.15,ocean)
                    ell(*A,1.43,1.7,1.43,gold,6,3,'gold')
        if i%3==0:
            beam(p(a,.98,-1),p(a,.98,1),2.4,black)
    for s in (-1,1):
        quad(p(s,0,1),p(s,.99,1),p(s,.99,-1),p(s,0,-1),'733531','wood')
    # Four articulated green-gold fins.
    for side in (-1,1):
        for k in [-1,1]:
            X=22*k
            for i in range(6):
                a=(X+i*4-12,-11,17*side)
                b=(X+i*7-47,-29+2*i,side*(36+3*i))
                c=(X+(i+1)*7-47,-27+2*i,side*(39+3*i))
                d=(X+i*4-8,-11,17*side)
                quad(a,b,c,d,['28636d','258991','4fbbad','327c84','285361','122d4e'][i],'gold')
                beam(a,b,.83,bronze if i%2 else jade,mat='glow' if i%2==0 else 'gold')
            gem(X,-11,22*side,4.8,side)
    for s in (-1,1):
        box(-90,13,s*6,6,17,5,'593239','wood')
        beam((-90,19,s*6),(-107,27,s*7),2.6,bronze,mat='gold')
        beam((-89,9,s*6),(-105,26,s*7),4.4,wood)
    lamp(-94,24,7,4)
    # Dragon's carved crest, made of tapered facets.
    for s in (-1,1):
        def f(x,y,z):return (x,y,s*z)
        panel([f(68,3,7),f(95,30,7),f(108,27,7),f(86,4,7)],-7*s,'173149')
        panel([f(70,11,7.4),f(94,40,7.4),f(113,28,7.4),f(94,26,7.4)],-7.4*s,'185665')
        panel([f(89,31,7.7),f(113,39,7.7),f(124,30,7.7),f(112,24,7.7)],-7.7*s,ocean)
        panel([f(76,11,8.2),f(82,12,8.2),f(97,31,8.2),f(93,29,8.2)],-1*s,'328f89','gold')
        panel([f(88,29,8.7),f(75,40,8.7),f(94,33,8.7)],-3*s,bronze,'gold')
        poly=[(70,11),(94,40),(101,35),(113,39),(124,30),(112,24),(104,25),(86,4)]
        for a,b in zip(poly,poly[1:]):
            beam(f(*a,8),f(*b,8),1.3,gold,mat='gold')
        gem(*f(108,32,8.7),3.9,s)
        cord(f(121,30,6),f(136,34,7),.76,gold,4)
        cord(f(119,29,6),f(131,28,9),.76,gold,2)
    tube((83,22,0),(83,53,0),1.2,wood,7)
    lamp(83,50,0,4.1)

def house():
    x=-63
    for i in (-1,1):
        for j in (-1,1):
            box(x+i*19,14,12*j,3,27,3,'71352e','wood')
            box(x+i*19,23,12*j,4,2,4,gold,'gold')
    for s in (-1,1):
        box(x,15,s*12,37,19,2,'ffcc7a','glow')
        for k in range(8):
            box(x+k*5-17.5,15,s*13,1.35,20,1.5,'70302a','wood')
        for dy in [-9,-3,5,9]:
            box(x,15+dy,s*13,38,1.12,1.41,'9b402c','wood')
        box(x+19*s,13,0,3,22,24,wood,'wood')
        box(x+20*s,14,0,2,12,13,'ffa659','glow')
        for k in range(-2,3):
            box(x+21*s,14,k*3,1.2,12,.83,wood,'wood')
    for s in (-1,1):
        for end in (True,False):
            def p(t,v):
                h=25+11*(1-v)**2+5*v*v*abs(t)**4
                if end:return x+s*(5+22*v),h,t*18*v
                return x+t*(5+22*v),h,s*v*18
            for i in range(16):
                a,b=i/8-1,(i+1)/8-1
                for j in range(5):
                    c,d=j/5,(j+1)/5
                    quad(p(a,c),p(b,c),p(b,d),p(a,d),ocean,'roof')
                    beam(p(a,c),p(a,d),.98,'38647a' if i else gold,mat='roof')
                beam(p(a,1),p(b,1),1.34,gold,mat='gold')
                beam(plus(p(a,1),0,-2),plus(p(b,1),0,-2),2.4,wood,mat='wood')
    tube((x,33,0),(x,45,0),1.2,gold,7,mat='gold')
    ell(x,40,0,3.3,3,3,jade,8,4,'glow')

def sail(x,scale,main):
    s=scale
    h=114*s
    tube((x,0,0),(x,h,0),2*s,wood,8,1.08*s,'wood')
    for j in range(7):
        Y=6+j*16*s
        tube((x,Y,0),(x,Y+2*s,0),2.3*s,gold,7,mat='gold')
    tube((x,h-2,0),(x,h+5*s,0),3.2*s,gold,6,0,'glow')
    def p(t,v):
        dx=(67*t+12*sin(v*pi)-7*(1-t)*(1-v))
        dy=33+66*v+15*t
        return x+dx*s,dy*s,2*s+s*(sin(t*pi)*12-(t-.5)*6+sin(2*pi*v)*2)
    for i in range(14):
        a,b=i/14,(i+1)/14
        for j in range(12):
            v,w=j/12,(j+1)/12
            c=['f16739','fc9652','fa8041','de552b'][j%4] if main else ['af332c','b93d29','bd3b2b','992733'][j%4]
            quad(p(a,v),p(b,v),p(b,w),p(a,w),c,'leaf')
            if j%2==0 or j==11:
                if j==11:v=1
                beam(plus(p(a,v),0,0,.65),plus(p(b,v),0,0,.65),1.13*s,gold if j%4==0 else wood,mat='gold')
        for edge in (0,1):
            beam(p(edge,a),p(edge,b),1.54*s,red if edge else gold,mat='wood')
    for j in range(7):
        a=p(0,j/6)
        beam(a,(x,a[1],0),.93*s,wood)
    if main:
        def seal(a,r):return plus(p(.54+cos(a)*r,.46+sin(a)*r),0,0,1.7)
        for i in range(40):
            a=tau*i/40
            b=tau*(i+1)/40
            tri(seal(0,0),seal(a,.191),seal(b,.191),'d03a1e')
            beam(seal(a,.191),seal(b,.191),1.24,gold,mat='glow')
            if i%5==0:ell(*seal(a,.152),.76,.76,.76,'ffdc76',6,2,'glow')
        quad(*[plus(seal(i*pi*.5,.112 if i%2 else .046),0,0,1.) for i in range(4)],'fff4b3','glow')
    for j in range(16):
        def pennant(t,k):
            return (x-t*48*s,h-6*s+sin(t*6)*4*s-7*t*s+s*k*(1-t*.69),1.2*s+sin(6*t)*3*s)
        a=j/16
        b=(j+1)/16
        quad(pennant(a,0),pennant(a,6),pennant(b,6),pennant(b,0),red,'leaf')
        beam(pennant(a,6),pennant(b,6),.56,bronze)
    cord((x,h-3,0),(90,17,-3) if main else (-95,19,-2),.7,black,2.3)
    cord((x,h-6,0),(-92,13,3) if not main else (-35,69,0),.64,black,3)
    if main:cord(p(1,0),(91,27,0),1.,'ceb170',3)

wood='6b3633'
hull()
house()
sail(-46,.62,False)
sail(2,1.,True)
for i in range(14):
    beam((-38+i*5,1,-16),(-38+i*5,2,16),1.27,'db9a5a',mat='wood')
for s in [-1,1]:
    for j in range(13):
        def tail(t,v):
            return -78-56*t,-10-12*t+sin(7*t)*4+v,10*s+sin(6*t)*8
        a=j/13
        b=(j+1)/13
        quad(tail(a,0),tail(a,2.5),tail(b,2.5),tail(b,0),jade if s==1 else gold,'leaf')
m.save("airship")

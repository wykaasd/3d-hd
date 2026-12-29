"""The missing note. A shrine high above the cloud line."""
from craft import Model
from math import sin,cos,tau,pi
from random import Random
r=Random(1753)
rnd=r.uniform
m=Model()
B,T,E,F=m.box,m.tube,m.ell,m.beam
slate=['394969','445477','363f63','344765','303d60']
jade=['79eccd','9affa9','5adbc3']
gold='e6b769'
copper='ac6744'
m.group('Beyond')
for i in range(120):
    x=rnd(-1200,1860)
    z=rnd(-1640,-650)
    t=rnd(-450.,690)
    T((x,-360,z),(x,920,z),rnd(50,175),r.choice(['3d637d','355973','4e7c93']),9,rnd(0,61))
for i in range(24):
    B(320, -240+i*52,-709,2850,55,8,tuple(int(v+(i**.84)*4.1) for v in [45,72,105]))
for i in range(88):
    x=rnd(-510,1202)
    z=rnd(-642,-174)
    if abs(x-320)<125:continue
    rad=rnd(45,101)
    t=rnd(-90,153)
    T((x,-380,z),(x,t,z),rad,r.choice(['426184','304b70','32405f','4e6c8b']),9,rad*.54)
    T((x,t,z),(x+rnd(-26,26),t+rnd(23,90),z),rad*.55,'455c80',9,rad*.2)
    E(x,t+27,z,rad*.59,rnd(12,56),rad*.78,'7095ae',7,4)
for i in range(600):
    x=rnd(-487,1149)
    z=rnd(-617,340)
    h=rnd(-117,-44) if z>-86 else rnd(-77,72)
    E(x,h,z,rnd(42,134),rnd(8,30),rnd(20,61),r.choice(['96b7bb','96adc7','b0cacc','a8bbcf','729aba']),8,4,'falls')
for i in range(493):
    x,y,z=rnd(-288,908),rnd(-15,382),rnd(-523,126)
    s=rnd(.3,1.8)
    B(x,y,z,s,s,s,r.choice(['ffb969','76eac5','fbf8b1']),0,'glow')
m.group('Stairs')
for j in range(16):
    z=102+j*21
    for i in range(-3,4):
        x=320+i*28
        B(x,-8,z,27.62,16,20.7,r.choice(slate),0,'stone')
        for k in range(4):
            B(x+rnd(-10,10),.07,z+rnd(-9,9),rnd(.52,4.4),.18,rnd(.19,.56),'6a7a8d')
    for sign in (-1,1):
        for dx,sz,c in [(93,2,gold),(88,1,copper),(42,1.2,'d7ac71'),(39,1,'b59059')]:
            B(320+sign*dx,.35,z,sz,.66,21,c)
        if j%2==0:
            x=320+sign*98
            for y,w,h,c in [(3,13,6,slate[2]),(7,16,2,gold),(14,10,14,slate[3]),(23,16,4,slate[1]),(26,12,2,'ffb247'),(33,10,12,'ffb447'),(39,16,3,copper),(42,20,3,slate[2])]:
                B(x,y,z,w,h,w,c,0,'glow' if y==33 else 'stone')
            T((x,43,z),(x,49,z),14,slate[0],4,3)
            E(x,51,z,2,4,2,gold)
            if j<=4:m.light(x,31,z,'ffc665',82,1.29)
m.group('SkySeal')
for i in range(4):
    B(320,2+i*4,142-i*7,178-i*9,4,55,slate[i],0,'stone')
    B(320,4+i*4,170-i*7,178-i*9,.86,2,gold)
for sign in (-1,1):
    x=320+sign*102
    for y,h,sz,c in [(15,30,23,slate[0]),(32,6,26,gold),(107,145,17,slate[2]),(178,5,22,gold),(188,17,24,slate[1])]:
        B(x,y,123,sz,h,sz,c)
    for dx in (-10,10):
        B(x+dx,108,133,1.5,136,2,'d18a50',0,'gold')
    B(x,108,133,2,113,2,'79eccd',0,'glow')
    for h in [47,91,135,179]:
        B(x,h,122,23,4,24,gold,0,'gold')
    for z in (146,182,222):
        xx=x+sign*(26+z*.07)
        T((xx,-85,z),(xx,68,z),18,'213852',8,7)
        E(xx,70,z,4,6,4,'ffca61',8,4,'glow')
for rad,th,yoff,mat,k in [(85,8,-5,'stone','243253'),(88,2,1,'gold',gold),(81,1,1,'glow','e5ba67'),(74,8,0,'stone','234458'),(71,1.6,6,'glow','6ab8bf'),(64,2,3,'glow','80f2d1'),(60,1,3,'glow','9debc7')]:
    def at(a,q=rad):return 320+q*cos(a),88+q*sin(a),140+yoff
    for i in range(108):
        a=tau*i/108
        F(at(a),at(a+tau/108),th,k,mat=mat)
        if rad==74:
            p=at(a,75)
            B(p[0],p[1],146,1.45 if i%3 else 3,1.45 if i%3 else 3,2,gold,0,'glow')
        if rad==85 and i%9==0:
            x,y,z=at(a)
            E(x,y,146,5,5,5,gold,8,4,'gold')
            E(x,y,150,3,3,3,'ffeba2',6,3,'glow')
# Nested seals over a deeply recessed, luminous, teal star field.
for i in range(33):
    s=62-i*1.85
    T((320,88,124+i*.28),(320,88,124.2+i*.28),s,(25+i*2,73+4*i,87+3*i),58,None,'glow')
for i in range(29):
    a=tau*i/29
    q=40+sin(a*4)*7
    x=320+q*cos(a)
    y=88+q*sin(a)
    B(x,y,142,1.5,3,1,'c5fbd7',a,'glow')
for i in range(180):
    a=tau*i/180.
    b=a+tau/180.
    F((320+32*cos(a),88+32*sin(a),143),(320+32*cos(b),88+32*sin(b),143),.84,'dcffd3',mat='glow')
for i in range(8):
    a=tau*i/8
    def ring(q,d):return 320+q*cos(d),88+q*sin(d),145.
    m.quad(ring(4,a),ring(12,a-.57),ring(29,a),ring(12,a+.57),'a6ffdf','glow')
E(320,88,147,6,6,6,'fff4aa',10,6,'glow')
m.light(320,64,191,'54fada',205,2.68)
m.save('summit')

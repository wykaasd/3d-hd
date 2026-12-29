"""Qingxi apothecary's cottage. Open cutaway on the south wall."""
from craft import Model
from random import Random
from math import sin, cos, pi, tau
m=Model()
R=Random(174)
pick=R.choice
rand=R.uniform
box,ell,tube,beam=m.box,m.ell,m.tube,m.beam
oak=['823722','8e432d','a35230','a45836','914329','995132']
grains=['c77843','cb8245','d58855','b86b42','bb724a','cf8851']
dark='491f26'
wood='9c462b'
trim='d38a49'
gold='e8b453'
white='ffeaba'
green='225c67'
def timber(x,y,z,w,h,d,c=None,ang=0):
    box(x,y,z,w,h,d,c or pick(oak),ang,'wood')
def post(x,z,h=120):
    timber(x,h/2,z,10,h,10,'672c21')
    for y,sz,k in [(4,14,'523137'),(8,12,trim),(12,11,'73302a'),(h-15,11,trim),(h-13,13,wood),(h-7,16,'773123')]:
        timber(x,y,z,sz,2,sz,k)
    timber(x+3.5,h*.5,z+5,.8,h-26,.8,trim)
def jar(x,y,z,s,kind=0):
    a,b,c=[('1c4349','34837c','6aafa2'),('622d27','a94830','dc8141'),('324466','7387a0','a7d3cb'),('82542f','b98142','fcc163')][kind]
    for h,H,r,r2,k in [(0,4,6,8,a),(4,12,8,9,b),(12,16,9,5,b),(16,18,5,5,a),(18,19,6,6,c),(19,19.3,4.7,4.7,dark)]:
        tube((x,y+s*h,z),(x,y+s*H,z),s*r,k,12,s*r2)
    for h in (5,11):tube((x,y+h*s,z),(x,y+(h+.72)*s,z),s*(8.45 if h==5 else 9.1),c,12)
def flowers(x,y,z,s):
    jar(x,y,z,s,0)
    for i in range(20):
        theta=rand(0,tau)
        t=rand(6,18)*s
        u=x+cos(theta)*t
        v=z+sin(theta)*t
        j=y+s*rand(25,43)
        beam((x,y+18*s,z),(u,j,v),.84*s,'44643a')
        for k in range(3):
            tip=(u+rand(-7,7)*s,j+rand(-3,4)*s,v+rand(-6,6)*s)
            beam((u,j,v),tip,2*s,pick(['325a38','557933','809641','91b64e']),1.1*s,'leaf')
        if i%3==1:
            ell(u,j+2*s,v,2.2*s,1.3*s,2.4*s,pick(['ff994e','ffd494','f5b9a0']),6,3)
def lantern(x,y,z,r=10):
    for i in range(10):
        a=i*tau/10
        b=(i+1)*tau/10
        def pos(t,h,s):return x+r*s*cos(t),y+r*h,z+r*s*sin(t)
        for h,j,w,q in [(-1.,-.65,.54,.88),(-.65,.63,.88,.88),(.63,1.,.88,.54)]:
            m.quad(pos(a,h,w),pos(b,h,w),pos(b,j,q),pos(a,j,q),'ff862d','glow')
            beam(pos(a,h,w),pos(a,j,q),.57,'b33820')
    for sign in [-1,1]:
        tube((x,y+sign*r,z),(x,y+sign*r*1.17,z),r*.67,'833128',12)
        tube((x,y+sign*r*1.17,z),(x,y+sign*r*1.21,z),r*.53,gold,12)
    beam((x,y+1.2*r,z),(x,y+3.7*r,z),1.2,dark)
    beam((x,y-r,z),(x,y-r*2.4,z),1.4,'c54424')
    ell(x,y-1.64*r,z,1.5,1.5,1.5,gold)
    m.light(x,y,z+7,'ff8d38',82,1.66)
def window(x,z,w):
    for a in [-1,1]:timber(x+a*w/2,69,z,6,83,9,'622325')
    for y in [29,106]:
        timber(x,y,z,w+11,6,10,'682f22')
        timber(x,y+3,z,w+14,1.4,13,trim)
    # Translucent rice paper panels of varying luminosity behind the hardwood lattice.
    for i in range(6):
        u=x-w/2+(i+.5)*w/6
        for y in range(4):
            box(u,41.5+18*y,z-3,w/6+.1,18.3,1,pick(['ffdda0','ffefb2','fff4cd','ffdc8b']),0,'paper')
    for j in range(11):
        px=x+rand(-w*.42,w*.42)
        for i in range(5):
            p=(px,rand(48,100),z-2)
            a=rand(-12,12)
            k=rand(4,9)
            m.tri(p,(px+a,p[1]+k,z-2),(px+a*.42,p[1]+k*.22,z-2),'ffc679','glow')
    for j in range(7):
        u=x-w/2+j*w/6
        timber(u,68,z,2 if j%3 else 4,73,3,'914f2a')
        if j<6:
            for y in [44,94]:
                p=[(u+w/12,y+7,z+1),(u+w/6,y,z+1),(u+w/12,y-7,z+1),(u,y,z+1)]
                for i in range(4):beam(p[i-1],p[i],1.2,'96552d')
    for y in [37,51,68,87,101]:timber(x,y,z+1,w,1.7,3,'974d23')
    m.light(x,61,z+24,'ffc565',171,.87)

m.group('StoneFootings')
box(320,-17,220,611,29,275,'462d30')
box(320,-2.5,221,585,3,250,'432029')
m.group('OldPineFloor')
for i in range(21):
    z=102+12*i
    x=23
    while x<612:
        w=min(rand(69,158),619-x)
        timber(x+w/2,-1.19,z,w-.39,2.36,11.65,pick(grains))
        for j in range(int(w/9)):
            a=x+rand(.5,w-.5)
            b=min(w+x-.15,a+rand(1.8,23))
            v=z+rand(-5.6,5.6)
            m.quad((a,.03,v),(b,.03,v),(b,.03,v+.18),(a,.03,v+.24),pick(['a76038','d89357','aa6139']))
        for v in [-3.65,3.65]:box(x+1.5,.02,z+v,.65,.06,.65,'6c4530')
        x+=w
m.group('Lattice')
for x in [30,204,308,456,609]:post(x,97,132)
for a,b in [(30,204),(204,308),(308,456),(456,609)]:
    for i in range(12):
        x=a+(i+.5)*(b-a)/12
        timber(x,15,96,(b-a)/12-.48,30,5)
    timber((a+b)*.5,115,96,b-a,20,5,wood)
    if a not in [30,308]:box((a+b)*.5,65,95,b-a,83,4,'dcad70')
    else:
        window((a+b)*.5,98,b-a-41)
        for d in [-1,1]:timber((a+b)*.5+d*(b-a-20)*.5,65,94,21,81,5,'873823')
for y,h in [(5,9),(29,4),(115,9),(127,13)]:
    timber(320,y,99,589,h,7,'5c2921')
    timber(320,y+h*.38,103,589,1.3,2,trim)
for x in (46,193,319,449,589):lantern(x,82,117,10)
for x in (30,612):
    for i in range(22):
        z=101+i*10
        timber(x,28,z,6,56,9.85)
    for y in (5,54):timber(x,y,205,11,6,229,dark)
    for z in (186,289):post(x,z,74)
for x in (232,276):
    box(x,70,100,33,67,3,'855234')
    box(x,71,102,27,61,1,'ffe0a3')
    for y in (38,104):timber(x,y,101,37,3,4,dark)
    for i in range(13):
        a=x+sin(i*.56)*3
        b=49+i*3.3
        beam((a,b,103),(x+sin((i+1)*.56)*3,b+3.4,103),.9,'465e42')
        if i%2==0:
            m.tri((a,b,103),(x+(-1)**(i//2)*11,b+7,103),(a+1.5,b+4,103),pick(['476138','7e913b']))
    box(x+8,48,103,4,5,1,'b8321b')
m.group('Needlework')
for size,depth,y,c in [(188,102,.13,'52212a'),(185,99,.24,'ac4131'),(174,88,.32,'e7a657'),(171,85,.41,'963b2c'),(161,75,.50,'e3a357'),(159,73,.61,'bb5339')]:
    box(323,y,200,size,.14,depth,c)
for x in range(235,413,7):
    for z in [153,247]:box(x,.43,z,2.6,.12,2.6,'ffc677',.785)
for x in range(232,417,3):
    for z in [148,252]:box(x,.16,z,1.4,.14,3,trim)
# A low four-poster with slatted ends and a folded lotus quilt.
m.group('Bed')
for x in [70,192]:
    for z in [119,217]:
        timber(x,18,z,7,35,7,dark)
        box(x,33,z,7.7,2,7.7,gold)
        ell(x,38,z,4,5,4,'9b4630')
for z in [119,217]:
    for y in [6,18,26]:timber(131,y,z,120,3.5,6,'783026')
    for x in range(77,192,10):timber(x,13,z,5,13,4)
timber(131,14,168,119,8,97)
box(131,21,168,116,8,90,'ffe3ad')
for x in [104,158]:
    box(x,26,137,45,6,18,'ffdc9d')
    for side in [-1,1]:box(x+19*side,26.4,137,3,6.5,18.5,'da914b')
for i in range(30):
    x=72.5+4*i
    top=28+sin(i*.84)*1.15
    box(x,top-3,181,4.1,6,65,pick(['256367','215e68','286d71','275b66']))
    for z in (151,154,205,210):box(x,top+.2,z,4.15,.56,1.45,gold if z==151 or z==210 else '60beba')
    if i%3==1:
        for z in (164,180,196):
            box(x,top+.36,z,6,.62,6,'5dada8',.785)
            box(x,top+.73,z,2.3,.45,2.3,'e2cd77',.785)
timber(129,20,218,123,7,7,wood)
m.group('sleep_blanket')
for i in range(17):
    x=122+4*i
    top=29.6+11.7*sin(pi*i/16)
    end=202
    start=153+sin(i*.97)*1.6
    for j in range(17):
        z=start+(end-start)*j/16
        y=top-(top-27)*(j/16)**1.65
        k=['22646b','206069','2b6f77','2b7278'][i%4]
        box(x,y-2,z,4.24,4,4.7,k)
        if j in (0,1,3):box(x,y+.3,z,4.26,.65,2.77,'efc779' if j==1 else '5eb6ab')
        if j in (6,11) and i%3==2:
            box(x,y+.51,z,5,.9,5,'60aba8',.785)
            box(x,y+1,z,2,.5,2,'ffda87',.785)
m.group('BreakfastTable')
for x in [289,390]:
    for z in [129,170]:
        timber(x,15,z,6,29,6,dark)
        timber(x,3,z,7.5,3,7.5,trim)
for z in [130,170]:timber(339,23,z,106,8,6)
for y,w,h,d,k in [(28,119,5,56,'633029'),(31,122,2.5,59,trim),(33,123,3,60,wood)]:timber(339,y,150,w,h,d,k)
for i in range(8):timber(339,34.5,124+i*7.4,122,.5,7.1,pick(grains))
for x,z,r in [(329,142,13),(352,150,10)]:
    tube((x,35,z),(x,37,z),r*.7,'314c50',16,r)
    tube((x,37,z),(x,39,z),r,'f8e3b6',16)
    tube((x,39,z),(x,39.5,z),r*.85,'a76031',16)
    if x==329:
        tube((x,38,z),(x,44,z),7,'427d82',16,10)
        tube((x,44,z),(x,45,z),10,white,16)
        for i in range(124):
            a,t=rand(0,pi*2),rand(0,8.7)
            ell(x+t*cos(a),45.6-t*.12,z+t*sin(a),.89,.65,.78,pick([white,'fff1d1','efc592']),4,2)
    else:
        for _ in range(26):box(x+rand(-5,5),40+rand(0,1),z+rand(-5,5),2,2,2,pick(['97a334','778428','e9ac41']))
for x in [369,372]:beam((x,36,162),(x+9,36,132),1.6,dark)
jar(297,35,134,.81)
jar(297,35,161,.48,1)
for x in [225,254]:jar(x,0,115,1.23,1)
m.group('Dispensary')
timber(529,48,115,140,92,28,'552621')
for i in range(7):
    for j in range(6):
        x=472+19*i
        y=13+13*j
        timber(x,y,131,18.2,12,6,pick(oak))
        timber(x,y,134,15,9,1,trim)
        timber(x,y,135,14,8,1,pick(oak))
        box(x,y+2,136,6,3,.5,'f3d498')
        box(x,y-.4,137,4,2,2,gold)
        for u in (-1,1):box(x+u,y+2,136.5,.58,1.85,.3,dark)
for y in [5,89,94]:timber(529,y,115,148,4,41,dark)
for x in [482,520,546]:jar(x,96,120,.77,pick([0,2,3]))
flowers(582,96,117,1)
for i in range(5):
    k=pick(['284744','842824','28657b'])
    box(432,1.75+4*i,131,44,3.5,24,white)
    box(432,3.5+4*i,131,45,1,25,k)
    box(432,3+4*i,143,45,3.2,1,k)
    box(444,3+4*i,144,12,1.6,.6,trim)
m.group('Hearth')
box(529,16,199,135,32,95,'433336')
for i in range(4):
    for j in range(6):
        x=474+22*j
        z=161+24*i
        box(x,34,z,21.7,5,23.7,pick(['886157','986c5b','945640','824a3e']))
        if i==0:
            for j2 in range(4):box(x,4+8*j2,247,21.3,7.6,4,pick(['76524c','895a4c','a76c52']))
box(515,13,250,43,26,5,'321e22')
for i in range(27):
    x=rand(497,533)
    tube((x,3,254),(x+rand(-5,5),rand(8,23),254),rand(2,5),pick(['ffa21f','ff5a11','ffe278']),5,0,'glow')
m.light(516,15,262,'ff7426',104,2.2)
for y,r,h,r2,k in [(36,24,7,26,'433638'),(43,23,11,21,'282834'),(54,22,3,9,'5f4b4d'),(57,7,3,4,'2c242a')]:
    tube((519,y,194),(519,y+h,194),r,k,18,r2)
for x in [557,583]:jar(x,36.7,210,1.17,pick([1,3]))
flowers(566,36.7,168,1.24)
for x,z in [(52,185),(208,113),(573,292),(182,280),(411,109)]:flowers(x,0,z,1.29)
for x in [71,107,142]:
    jar(x,0,279,1.91,1)
    tube((x,36,279),(x,38,279),13,'b93f2e',12,8)
m.group('Entry')
for x in [256,393]:
    post(x,317,65)
    lantern(x,52,325,9)
for x,w in [(140,216),(503,217)]:
    for i in range(19):timber(x-w/2+i*12,13,319,5,25,6)
    timber(x,27,319,w+8,4,10,wood)
    timber(x,3,319,w+8,6,10,dark)
for i in range(4):timber(325,-2-i*2.3,349+i*9,146,4,9,trim)
m.group('Forest')
box(320,-60,200,1600,4,1400,'132635')
for i in range(820):
    x,z=rand(-330,920),rand(-390,750)
    if 0<x<637 and 38<z<395:continue
    low=(z>300)
    r=rand(15,52)
    y=rand(-58,-22) if low else rand(-22,67)
    ell(x,y,z,r,r*.93,r,pick(['143338','19373d','23504a','0e2f34','2a574f']),7,4,'leaf')
m.save('home')

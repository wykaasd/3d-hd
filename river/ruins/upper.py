"""Construction of Luoxia's raised galleries, sacred oak, hanging temple,
and fishing wharf. Called from tools/diorama/ridge.py after terrain pass.
"""
from math import sin,cos,tau,pi,hypot,ceil
from random import Random
import passages as grid
import ruins as forms

def build(r):
    m=r.m
    forms.target(m)
    box,beam,ell,tube,quad,tri=m.box,m.beam,m.ell,m.tube,m.quad,m.tri
    shift,link=r.shift,r.link
    random=Random(7013)
    f,pick,choice=random.uniform,random.choice,random.random
    gold='f8c771'
    bronze='c59247'
    iron='405065'
    red='ac3825'
    dark='412934'
    elm='78462c'
    bright='ffc861'
    turquoise='73efd8'

    def rope(a,b,dip=3,w=1.15,c='bd8858',silks=False):
        p=a
        for k in range(1,9):
            q=shift(link(a,b,k/8),y=-dip*sin(pi*k/8))
            beam(p,q,w,c,mat='wood')
            p=q
            if silks and k in (1,3,5,7):
                h=f(7,16)
                p1=shift(q,x=2,z=1.3,y=-h*.55)
                p2=shift(q,x=-1,z=3,y=-h)
                for s,t in [(q,p1),(p1,p2)]:
                    quad(shift(s,x=-1.6),shift(s,x=1.6),shift(t,x=1.7),shift(t,x=-1.7),pick(['d24b2e','bb3528','de6232']),'leaf')
                beam(shift(q,x=-1.5,y=-1.4,z=.4),shift(q,x=1.5,y=-1.4,z=.4),.48,gold)
    def stake(x,y,z,h=17,big=False):
        w=5.5 if big else 4.4
        box(x,y+h/2-1,z,w,h+2,w,red if big else elm,'wood')
        for k,col,radius in [(2,iron,1.1),(h-4,gold,.96),(h-1,dark,1.13),(h,bronze,1.19)]:
            box(x,y+k,z,w*radius,1.23,w*radius,col,'gold' if col!=dark else 'wood')
        if big:
            tube((x,y+h+.7,z),(x,y+h+4,z),3.35,'c35933',8,2.1,'gold')
            ell(x,y+h+5,z,2,2.6,2,gold,8,3,'glow')
    def piers(key):
        path,width=grid.paths[key]
        radius=width/2+7
        for j,((x0,z0),(x1,z1)) in enumerate(zip(path,path[1:])):
            m.group('ridge_decks_'+key)
            def p(t,a,y=0):
                x,z=grid.sample(path,j,t,a)
                return x,grid.height(x,z,key)+y,z
            length=hypot(x1-x0,z1-z0)
            stairs=key in ('west','high')
            count=ceil(length/(6.6 if stairs else 8.))
            # Slab surfaces follow the playable height field. Alternating nosings
            # read as steps without making a walking sprite pop through the floor.
            for i in range(count):
                u,v=(i+.026)/count,(i+.977)/count
                A=radius+f(-.43,.74)
                B=radius+f(-.43,.74)
                verts=[p(u,-A,.15),p(u,B,.15),p(v,B,.15),p(v,-A,.15)]
                # Remove hidden underlap inside terrace footprints.
                if any(all(abs(xx-cx)<a+9 and abs(zz-cz)<b+8 for xx,yy,zz in verts)
                       for cx,cz,a,b in grid.courts.values()):continue
                depth=5.8 if stairs else 4.6
                stone=key=='west'
                c=pick(('848a7c','8c9585','a49880','a7a58e','888f88') if stone else
                       ('a3683e','a9663f','b47741','c37f47','b47644','ab693e'))
                material='stone' if stone else 'wood'
                m.shell(verts,[shift(q,y=-depth) for q in verts],c,material)
                beam(verts[0],verts[1],.61,'d8c996' if stone else 'ebae65',mat=material)
                for l in range(4):
                    t=u+(v-u)*f(.14,.85)
                    a=f(-A+2,B-7)
                    tri(p(t,a,.41),p(t+.28/length,a,.45),p(t,a+f(2,8),.51),
                        r.tint(c,pick((.69,1.18))),material)
                for sign in (-1,1):
                    pt=p((u+v)/2,sign*(radius-5),.59)
                    if not stone:ell(*pt,.66,.39,.66,dark,6,2,'gold')
            m.group('hide_walk_rail')
            for s in (-1,1):
                prev=None
                n=max(1,round(length/32))
                for i in range(n+1):
                    t=i/n
                    X,Y,Z=p(t,s*(radius-2.5),.7)
                    if i:
                        A=p((i-1)/n,s*(radius-5),-6)
                        B=p(t,s*(radius-5),-6)
                        beam(A,B,5.,'713620',mat='wood')
                        # Crossed struts pass below the lane, sometimes through a
                        # hanging beam instead of a vertical pile in the water.
                        if Y>30 and not (key=='west' and Z>328):
                            beam(A,shift(B,y=-23.),2.85,'743622',mat='wood')
                            beam(shift(A,y=-22.),B,2.75,'6d4431',mat='wood')
                    if grid_check(X,Z) or any(abs(X-cx)<a+11 and abs(Z-cz)<b+11 for cx,cz,a,b in grid.courts.values()):
                        prev=None
                        continue
                    if j==0 and i==0:continue
                    if key=="west" and s<0 and Z<283:continue
                    if key=="high" and s<0 and 317<Z<389:
                        prev=None
                        continue
                    if i==0 and j>0:
                        prev=(X,Y+(13 if s==1 else 17),Z)
                        continue
                    if key=='lake' and (382<Z and X<551):continue
                    if key=='west' and Z>349:continue
                    support=s>0
                    if key=='south' and Z>746:continue
                    if key=='high' and Z>390 and X<920:continue
                    if not support and key=='high' and i%2==1:
                        # A spar leading back to the cliff.
                        beam((X,Y-7,Z),(X-13,Y-23,Z-22),4.5,elm,mat='wood')
                    if Y>12:
                        base=max(-7.,min(Y-7,r.g(X,Z)-7))
                        tube((X,base,Z),(X,Y-3,Z),3.65,'653626',8,3.17,'wood')
                        if base<.75:
                            tube((X,-6,Z),(X,6,Z),4.8,iron,8,mat='stone')
                            r.ribbon(X,.59,Z,8,7,.2,6.,.21,'91debb')
                    h=14 if s==1 else 18
                    stake(X,Y,Z,h,not s==1)
                    joint=(X,Y+h-1,Z)
                    if prev:
                        rope(prev,joint,dip=2.3 if not stairs else 1.22,c='e4ad65')
                        rope(shift(prev,y=-6.),shift(joint,y=-6.),dip=1.83,w=.87,c='c08a52')
                    prev=joint
                    if (j+i)%4==1 and s==-1 and key not in ('south','west'):
                        tube((X,Y+8,Z),(X,Y+h+33,Z),1.62,elm,6,mat='wood')
                        beam((X-1,Y+h+32,Z),(X+13,Y+h+34,Z),2.,red)
                        beam((X+11,Y+h+34,Z),(X+11,Y+h+28,Z),.86,iron)
                        r.hanging(X+11,Y+h+22,Z,.68)
                        m.light(X+11,Y+h+20,Z,'ffac62',73,.95)
    def grid_check(x,z):
        return r.dist(x,z)<-1.8
    def court(key,shift_z=0):
        x,z,a,b=grid.courts[key]
        z+=shift_z
        w=a+10
        d=b+9
        stone=key in ('west','lake')
        m.group('terrace_'+key)
        # A rear apron supports temple buildings beyond the playable floor.
        def p(X,Z,h=0):return (X,grid.height(X,Z,key)+h,Z)
        for j in range(ceil(2*d/8)):
            back=z-d+8*j
            front=min(back+7.92,z+d)
            for i in range(ceil(2*w/19)):
                left=x-w+19*i
                right=min(x+w,left+18.92)
                c=pick(('a8a781','a09e81','9d9b83','8e9784','aca78c') if stone else ('b06d40','a87648','bb794b','a2633e'))
                A=[p(left,back,1.01),p(right,back,1.01),p(right,front,1.01),p(left,front,1.01)]
                m.shell(A,[shift(v,y=-5.) for v in A],c,'stone' if stone else 'wood')
                beam(A[2],A[3],.35,'d2c39b' if stone else 'e4ab6a')
        for sign in (-1,1):
            for i in (-1,1):
                X=x+sign*(w-4)
                Z=z+i*(d-4)
                Y=grid.height(X,Z,key)
                tube((X,-8,Z),(X,Y-3,Z),4.1,elm,7,mat='wood')
                box(X,Y-6,Z,12,7,11,red,'wood')
                if not grid_check(X,Z):stake(X,Y,Z,16,True)
            z0=z+sign*d
            prev=None
            for j in range(8):
                X=x-w+2*w*j/7
                Y=grid.height(X,z0,key)
                if prev:
                    beam(prev,(X,Y-5,z0),4.8,elm,mat='wood')
                    beam(shift(prev,y=3), (X,Y-2,z0),1.,bronze,mat='gold')
                    beam(shift(prev,y=-28), (X,Y-5,z0),3.2,'633329',mat='wood')
                prev=(X,Y-5,z0)
                tube((X,-8,z0),(X,Y-5,z0),3.47,'793d2a',8,mat='wood')
    for key in ("lake","south","west","high"):
        piers(key)
    for key in grid.courts:court(key)


    def shrine():
        m.group('hide_hollow_oak')
        x,z,y=156,179,112.
        # Igneous horseshoe and a receding cavity. A broken slab over the
        # arch casts a strong lintel shadow on the prayer drum.
        for s in (-1,1):
            for i in range(8):
                X=x+s*(56+f(8,56))
                Z=z+f(-42,10)
                radius=f(17,32)
                r.polyrock(X,y-18,Z,radius,f(68,129),radius*.89,pick(('486365','435566','57656a')),f(.23,.87),8,True)
        for a in range(26):
            def p(k,radius,depth):
                t=pi*k/26
                return x+cos(t)*radius,y+10+sin(t)*radius*1.25,z+depth
            p1,p2=p(a,34,0),p(a+1,34,0)
            A=[p(a+.025,34,0),p(a+.975,34,0),p(a+.975,49,2),p(a+.025,49,2)]
            m.shell(A,[shift(k,z=-29) for k in A],pick(('516059','7b8373','697677','6e7364')),'stone')
            beam(p(a,32,.5),p(a+1,32,.5),1.6,'b18c53',mat='gold')
            tri((x,y,z-23),p(a,39,-23),p(a+1,39,-23),'182c38')
        box(x,y+5,z-19,78,16,6,'1e3441')
        for i in range(6):
            box(x,y-2+i*1.56,z+15-i*4,59-i*4,3.,4.6,pick(r.stone),'stone')
        # A hollow age-marked gong, the companion to the final temple's giant bell.
        tube((x,y+26,z-16),(x,y+26,z-3),17.3,'795834',24,mat='gold')
        tube((x,y+26,z-3),(x,y+26,z-2),15.,'326260',24,mat='gold')
        for j in range(16):
            a=tau*j/16
            ell(x+13*cos(a),y+26+13*sin(a),z-1,1,1,1,gold,6,3,'gold')
        tube((x,y+26,z-1),(x,y+26,z+4),7.,'bb7e46',12,4.65,'gold')
        ell(x,y+26,z+4,4.,4.,2.,turquoise,8,4,'glow')
        m.light(x,y+33,z+6,'ffc277',86,1.72)
        for s in (-1,1):
            X=x+s*39
            forms.column(X,y,z+2,63,3.8)
            r.hanging(X-s*10,y+37,z+5,.91)
            beam((X-s*10,y+47,z+5),(X-s*10,y+61,z+5),.92,elm)
            r.lamp(x+s*59,y,204,.67,True)
        forms.cap(x,y+71,z,57,21,21)
        forms.plaque(x,y+67,z+22,'问山窟',12)
        # Ancient tree, grafts, weathered roots and prayers at the west shoulder.
        X=x-86
        r.tree(X,y-8,z-3,124,'gold',True,False)
        for i in range(14):
            tip=(X+f(-38,34),y+2,z+f(2,25))
            anchor=(X+f(-4,5),y+f(20,46),z+4)
            knot=shift(link(anchor,tip,.53),x=f(-7,7),y=-f(3,8),z=f(0,8))
            tube(anchor,knot,5.1,'4a3530',6,3.15,'wood')
            tube(knot,tip,3.6,'5c3f31',6,.5,'wood')
        for i in range(13):
            X=x+f(-65,65)
            Z=z+f(-25,-4)
            r.spray(X,y+64+f(-1,28),Z,f(7,19),f(5,10),11,pick(['jade','elm','moss']),3,8,3)
        rope((91,y+34,193),(122,y+35,196),5,1.2,bronze,True)
        m.group('hide_waygate')
        # The same vermilion gateway is visible from both switchbacks.
        for s in (-1,1):
            X=114+s*23
            Z=301+s*10
            Y=grid.height(X,Z,'west')
            forms.column(X,Y-3,Z,153-Y,3.1)
            r.hanging(X,133,Z+7,.65)
            beam((X,151,Z+7),(X,141,Z+7),.84,elm)
        beam((84,150,288),(144,150,314),4.3,red,mat='wood')
        beam((83,154,288),(145,154,314),2.2,bronze)
        rope((89,147,291),(139,147,311),3.,1.3,bronze,True)
    shrine()

    def temple():
        # A timber frame hanging from the high northern bank. Passages emerge on
        # the forecourt from the left so the complete facade can be seen below.
        x,y,z=1002,111,197
        m.group('hide_hanging_temple')
        for s in (-1,1):
            for j in range(3):
                X=x+s*(87+f(12,34))
                Z=z+f(-63,-13)
                r.karst(X,Z,f(22,42),f(156,247),34,21)
            r.tree(x+s*97,113,z+8,85,'maple' if s<0 else 'pine',True,s>0)
        box(x,y-7,z+1,168,15,60,'49585b','stone')
        box(x,y,z+1,161,4,60,'999d89','stone')
        box(x,y+4,z,137,5,45,'9d5932','wood')
        for i in range(-4,5):
            X=x+i*18
            box(X,y+30,z,17.91,50,32,elm,'wood')
            if i==0:
                for side in [-1,1]:
                    box(X+side*4.5,y+27,z+16,8.5,41,2,'862c26','wood')
                    ell(X+side*2.6,y+23,z+18,1.31,1.6,1.22,gold,6,3,'gold')
            else:
                box(X,y+32,z+16.6,15,23,2,'ffd087','glow')
                for k in range(-2,3):
                    box(X+k*3,y+32,z+18,1,24,.65,'843328','wood')
                for k in range(-1,2):box(X,y+32+7*k,z+18.2,15.8,1.4,.9,'8c4132','wood')
                box(X,y+14,z+17.1,15,11,1,'9a4529','wood')
        for j in range(-3,4):
            X=x+j*24
            if j!=0:forms.column(X,y+3,z+22,55,3.6)
            for k in range(4):
                box(X,y+46+3*k,z+25+2*k,9+k*3,2.7,9+k*2,'bb4b2f' if k%2 else '488475','wood')
        for h,col in ((52,red),(56,'245763'),(60,bronze)):
            box(x,y+h,z+21,167,4,7,col,'wood')
        forms.cap(x,y+60,z+4,102,36,25)
        for i in range(-3,4):
            X=x+i*13
            box(X,y+88,z+1,13,28,25,'99472c','wood')
            box(X,y+93,z+14,10,13,2,'ffd48e','glow')
            for j in (-1,1):box(X+2*j,y+93,z+15,1.4,13,1.4,red,'wood')
        forms.cap(x,y+102,z,61,29,27)
        forms.plaque(x,y+64,z+45,'悬灯寺',15)
        for s in (-1,1):
            for j in range(3):
                X=x+s*(38+j*20)
                Y=y+42+j*2
                beam((X,y+60,z+33),(X,Y,z+33),.7,elm)
                r.hanging(X,Y,z+33,.8)
            r.lamp(x+77*s,y,243,.82,True)
        m.light(x,y+32,z+38,'ffab62',98,1.44)
        m.light(837,82,422,'ffaf58',94,1.93)
        m.light(898,74,399,'ff9754',75,1.23)
        m.light(166,135,197,'ffb15f',81,1.44)
        for i in range(4):
            box(x,y+.8+i*1.4,z+33-3.5*i,56-i*6,1.5,3.8,pick(r.stone),'stone')
        # Buttresses and diagonal struts over the abyss are as important from
        # the lower walkway as the roof is from the upper landing.
        for x0 in range(930,1080,28):
            beam((x0,28,214),(x0,106,274),6.3,elm,mat='wood')
            beam((x0,32,269),(x0,91,214),4.7,red,mat='wood')
        for j in range(6):r.hanging(921+j*30,94,277,.74)
        m.group('hide_cliff_rail')
        for i in range(5):
            X=834+i*24
            y0=104+3*i
            r.polyrock(X,48,227,24,56+i*3,26,'455f66',.55,8,True)
            box(X,y0,243,25,4,29,elm,'wood')
            r.hanging(X,y0-10,258,.68)
            forms.column(X-8,y0,252,32,2.)
            box(X,y0+33,243,27,4,29,'324b56','roof')
            beam((X-12,y0+34,258),(X+13,y0+36,258),1.54,bronze)
        r.pavilion(813,114,260,24,False,True)
        r.polyrock(812,0,255,28,119,28,'475d61',.63,9,True)
        r.tree(781,100,264,69,'pine',True,True)
        for j in range(5):
            X=834+j*24
            beam((X,67,230),(X,103+j*3,256),4.4,elm,mat='wood')
            box(X,107+j*3,255,24.5,4,3,elm,'wood')
            box(X,110+j*3,255,24.5,1.6,3,bronze,'gold')
            for z0 in (230,255):
                box(X,134+j*3,z0,25,2.4,3,red,'wood')
                box(X,136+j*3,z0,25,1.6,4,gold,'gold')
            for i in range(4):
                xx=X-11+i*6
                beam((xx,139+j*3,229),(xx,139+j*3,258),1.25,'4a7388',mat='roof')
    temple()

    def sampan(cx,cz):
        # Six-strake cedar skiff with an arched split-bamboo cabin, sweeps,
        # wicker creels and a single red night light.
        def point(x,y,z):
            return cx+.932*x-.362*z,y,cz+.362*x+.932*z
        def hull(u,v):
            w=(1.08-.92*abs(u)**2.25)*(9.5+2.5*abs(v))
            return point(u*46,.32+abs(v)*7.4+(2.2+4*abs(v))*u**4,w*v)
        for i in range(22):
            a=i/11-1
            b=(i+1)/11-1
            for j in range(-3,3):
                v=j/3;w=(j+1)/3
                quad(hull(a,v),hull(a,w),hull(b,w),hull(b,v),pick(['86422a','7b4029','703223']),'wood')
                beam(hull(a,v),hull(b,v),1.15,'9c5b2d',mat='wood')
            for s in (-1,1):
                beam(hull(a,s),hull(b,s),1.64,'e8a552',mat='wood')
                beam(hull(a,s*.71),hull(b,s*.71),.94,red,mat='wood')
            if i in (4,8,13,17):
                a1=shift(hull(a,1),y=-2.25)
                a2=shift(hull(a,-1),y=-2.25)
                beam(a1,a2,4.4,'b57c48',mat='wood')
        def hood(u,k):
            return point(-21+u*28,6.1+sin(k*pi)*14.,cos(k*pi)*10.8)
        for i in range(12):
            u=i/12;v=(i+1)/12
            for j in range(14):
                a=j/14;b=(j+1)/14
                quad(hood(u,a),hood(u,b),hood(v,b),hood(v,a),pick(['b67038','da9a4e','d49452','cd8841']),'wood')
                if i%3==0:beam(hood(u,a),hood(u,b),1.36,'673323',mat='wood')
                if i==11:beam(hood(v,a),hood(v,b),1.57,'5a3727',mat='wood')
            for j in range(1,7):beam(hood(u,j/7),hood(v,j/7),.54,'f6b050',mat='wood')
        beam(point(35,7,3),point(39,37,4),1.72,elm,mat='wood')
        beam(point(31,37,1),point(46,37,4),1.56,elm,mat='wood')
        beam(point(45,37,4),point(45,29,4),.64,dark)
        r.hanging(*point(45,25,4),.58)
        beam(point(-34,9,6),point(-50,1,32),1.6,elm,mat='wood')
        beam(point(-45,3,25),point(-50,1,33),3.8,'b76432',mat='wood')
        for x,z,y in [(13,5,6),(20,-4,5),(23,6,5)]:
            tube(point(x,y,z),point(x,y+8,z),3.1,'a66437',10,4.2,'wood')
            for k in range(3):
                tube(point(x,y+2.5*k+2,z),point(x,y+2.5*k+2.9,z),3.58+.44*k,'fec26e',10,mat='wood')
            tube(point(x,y+7.94,z),point(x,y+8.1,z),3.46,dark,10,mat='wood')
        rope(point(-41,11,1),(854,24,578),5.,1.16,'e6a861')
        for i in range(6):
            r.ribbon(cx,.39+i*.07,cz,39+i*2.,12+i*2.,f(.04,.76),f(3.4,5.8),.026,'77c8b2')

    def lotus(x,z,k):
        # Translucent folded lotus lanterns with a wick and a little circle of light.
        def p(a,R,h):return x+k*R*cos(a),k*h,z+k*R*sin(a)
        tube((x,.46,z),(x,k*2,z),4.22*k,'ac4722',8,5.03*k,'wood')
        tube((x,k*1.58,z),(x,k*2.33,z),5.26*k,'ffad49',8,mat='glow')
        for j in range(8):
            a=j*tau/8
            A=p(a,3.8,2.)
            B=p(a+.48,5.7,3.3)
            C=p(a,7.5,6.)
            D=p(a-.48,5.7,3.3)
            tri(A,B,C,'ff8a41','glow')
            tri(A,C,D,'ef4e2a','glow')
            tri(B,A,p(a+.3,3,4.8),'ffc04a','glow')
        ell(x,k*4.7,z,1.76*k,3.92*k,1.76*k,'ffdb7b',7,3,'glow')
        tri(p(0,1.,6.),p(pi,1.,6.),p(.71,.5,10.),'fff784','glow')
        r.ribbon(x,.57,z,7*k,7*k,.25,5.63,.44,'dbea90')
        r.ribbon(x,.5,z+1.,9*k,8*k,1.,3.1,.23,'a4ffe3')

    def wharf():
        m.group('hide_wish_quay')
        m.group('hide_sampan')
        sampan(898,579)
        m.group('hide_wish_quay')
        # Stilt posts and hanging paired lanterns mark the ends of the deck.
        for side in [-1,1]:
            x=798+side*54
            forms.column(x,13,573,51,3)
            box(x,64,573,13,2.6,11,elm,'wood')
            tube((x,65,573),(x,71,573),8.7,'345569',8,2.35,'roof')
            ell(x,72,573,1.9,3.2,2.,gold,8,4,'gold')
            for j in (-1,1):
                X=x+j*12
                beam((x,57,573),(x+j*16,61,573),2.56,red,mat='wood')
                beam((X,60,573),(X,54,573),.72,dark,mat='wood')
                r.hanging(X,47,573,.76)
            m.light(x,42,574,'ff8944',63,1.38)
            rope((x,37,573),(x,32,640),4.,1.36,bright,True)
            r.lamp(x,15,638,.58)
        for j in range(5):
            x=798-32+j*16
            box(x,16,571,4,16,5,elm,'wood')
            box(x,24,571,4.86,1.55,5.7,gold,'gold')
            if j:beam((x-16,22,571),(x,22,571),2.6,red,mat='wood')
        # A folded net is strung from a bamboo frame on the rocks below.
        for dx in [0,32]:
            beam((693+dx,1,570+dx/2),(694+dx,43,570+dx/2),2.5,'9b602e',mat='wood')
        def net(i,j):
            return (694+32*i,39-21*j-6*sin(pi*i)+3*j*j,570+16*i+4*sin(pi*j))
        for i in range(12):
            a=i/12;b=(i+1)/12
            beam(net(a,0),net(b,0),1.5,bronze)
            for j in range(6):
                q=j/6;t=(j+1)/6
                beam(net(a,q),net(a,t),.44,'f2c676')
                beam(net(a,q),net(b,q),.38,'cfab65')
            if i%2==0:ell(*net(a,.97),.84,1.2,.84,iron,6,3,'gold')
        m.group('floating_wicks_0')
        lights=[]
        for i in range(160):
            X=f(578,990)
            Z=f(498,671)
            if r.dry(X,Z)>-16 or r.dist(X,Z)<26:continue
            if 841<X<959 and 543<Z<611:continue
            if any(hypot(X-a,Z-b)<22 for a,b in lights):continue
            if r.g(X,Z)>-.7 or X<625:continue
            lights.append((X,Z))
            m.group('floating_wicks_'+str(len(lights)%4))
            lotus(X,Z,f(.68,1.2))
        for X,Z in [(761,555),(817,550),(878,535),(971,547)]:
            m.light(X,9,Z,'ffb65e',38,1.67)
    wharf()

    def arrival():
        # Three-bay ridge threshold. Its thin outline stays legible against
        # the lake when walking up from town, with a return plaque on the rear.
        m.group('hide_rose_pass')
        x,z=900,866
        y=r.g(x,z)+3.25
        for s in [-1,1]:
            X=x+s*42
            box(X,y-2,z,17,9,15,'525f60','stone')
            box(X,y+2,z,18,3,16,'8f9886','stone')
            forms.column(X,y,z,86,4.41)
            for j in range(4):
                box(X,y+75+3*j,z,14+4*j,3,9+4*j,[red,'4a7e6d',red,bronze][j],'wood')
            for t in (-1,1):
                beam((X,y+71,z),(X+t*21,y+84,z),3.,red,mat='wood')
                beam((X,y+73,z),(X+t*22,y+86,z),1.,gold,mat='gold')
                xx=X+17*t
                yy=y+69+t*s*4
                beam((xx,y+86,z+8),(xx,yy+9,z+8),.82,elm)
                r.hanging(xx,yy,z+8,.81)
            m.light(X,y+43,z+9,'ffb74c',79,1.18)
            beam((X,y+35,z),(X+s*18,y+6,z),5.,elm,mat='wood')
            box(X+s*18,y+1,z,14,10,13,'667f79','stone')
        box(x,y+85,z,136,6.,9.,'943223','wood')
        box(x,y+78,z,129,6.6,6.6,'285262','wood')
        for level in (74,81,88):box(x,y+level,z,135,1.34,10,bronze,'gold')
        forms.cap(x,y+89,z,75,19,17)
        forms.plaque(x,y+82,z+20,'落霞岭',13)
        # Decorative reverse of the inscription, visible when coming downhill.
        box(x,y+82,z-8,41,9,3,red,'wood')
        for i in range(-2,3):
            ell(x+i*8,y+82,z-10,1.44,1.44,.87,gold,6,3,'gold')
    arrival()

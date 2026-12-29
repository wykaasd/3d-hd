"""Playable open-air courtyards for Qinghe.

Unit numbers are indices in river/houses.json. All buildings are on the far
side of the player. Facing -Z, the open gap between two stone gateposts
always leads back to the host. Every use position is in front of its prop.
"""
from random import Random
from math import sin, cos, pi, tau, hypot
import orchard as trees
from brushwork import Brush, sprig, lotus, crane, swallow, bell, ceramic, landscape

# short title, type of view, borrowed colour, side of the working bay
_PLANS = {
 0: ('春水茶圃','hill','tea',1),
 1: ('芝麻小灶','wall','gold',-1),
 4: ('驿桥晒图台','river','willow',1),
 5: ('梅下绷架','moon','plum',-1),
 6: ('曲水酒窖','wall','gold',1),
 7: ('满塘清露','lake','willow',-1),
 8: ('渡头渔棚','river','jade',1),
 9: ('百草香畦','hill','plum',1),
 11:('靛青染池','mill','willow',-1),
 12:('桂影晒笺院','river','gold',-1),
 13:('杏坛后圃','moon','pink',1),
 16:('双鱼翻砂院','wall','jade',1),
 17:('淬铜凉棚','mill','red',-1),
 18:('松下弈亭','lake','pine',1),
 19:('桑下蚕房','hill','mint',-1),
 20:('锦机东廊','moon','plum',1),
 22:('水巷浣衣埠','river','willow',1),
 23:('金桂满庭','moon','gold',-1),
 25:('石榴酒坪','hill','red',-1),
 26:('通海栈桥','river','jade',-1),
 27:('盘缆坞','mill','mint',1),
 28:('百舸船坞','river','pine',1),
 30:('淘泥小院','mill','gold',-1),
 31:('竹泉石庭','lake','mint',1),
 32:('燕尾风坪','hill','willow',-1),
 33:('落梅砚池','lake','plum',-1),
 34:('曝书台','moon','jade',1),
 37:('听雨茶廊','lake','jade',-1),
 38:('菜畦井院','wall','tea',1),
 40:('百色试釉架','wall','gold',1),
 41:('碎瓷花圃','moon','pink',-1),
 43:('栀子晒被场','hill','mint',1),
 44:('听潮练功台','river','red',-1),
 45:('守火柴场','wall','pine',1),
}
COURTS=set(_PLANS)
INK='25303d'; DARK='412833'; OAK='864327'; HONEY='bc7435'; CLAY='a85a3f'
RIM='ab6935'; GOLD='efb044'; WHEAT='ffda79'; MILK='ffe6b4'; CREAM='fff4cf'
TEAL='175257'; JADE='3a8980'; MINT='91d7c1'; BLUE='365788'; GRAY='706765'
PLUM='9e3243'; RED='c8382c'; PINK='fe897d'; GREEN='64963e'; FIRE='ff8627'
STONE=['736962','7a7064','8e8171','958678','877466','a7977e']
ROCK=['4c5559','536166','6f7167','647070','686359']
DUSK=['774533','6a3f2a','704733','945230']
SLATE=['364457','434858','495b65','415565']
PIGMENT=[MINT,TEAL,JADE,BLUE,MILK,RED,PLUM]


def build(m,j):
    title,view,hue,side=_PLANS[j]
    rng=Random(8327+j*6629)
    r,pick,ri=rng.uniform,rng.choice,rng.randint
    B,C,L,E,F,T,Q=m.box,m.tube,m.beam,m.ell,m.face,m.tri,m.quad
    def disk(x,y,z,s,c,mat='wood',h=1,top=None,n=12):
        C((x,y,z),(x,y+h,z),s,c,n,top,mat)
    def gem(x,y,z,s,c,k='solid'):
        E(x,y,z,s,s,s,c,7,3,k)
    def board(x,y,z,w,h,d,c=OAK):
        B(x,y,z,w,h,d,c,'wood')
    def arc(x,y,z,s,c,w=1.8,start=0,end=tau,k='gold',n=22):
        def p(i):
            a=start+(end-start)*i/n
            return x+cos(a)*s,y+sin(a)*s,z
        for q in range(n):L(p(q),p(q+1),w,c,k)
    def rope(a,b,c=HONEY,w=1.12):
        L(a,b,w,c,'wood')
    def plant(x,z,s,h,phase=0):
        for k in range(8):
            a=tau*k/8+phase
            p=(x,1,z);tip=(x+s*cos(a),h+r(-3,4),z+s*sin(a))
            T(p,(tip[0]+2*sin(a),tip[1]*.63,tip[2]-2*cos(a)),tip,pick(['79983b','55854c','b3c43d']),'leaf')
    def tree(x,z,h,s,key,detail=0):
        k=r(-.21,.21)*h
        mid=(x+k*.86,h*.46,z+6)
        neck=(x+k,h*.79,z-3)
        if detail<0:
            C((x,0,z),neck,h*.08,'563638',7,h*.04,'wood')
        else:trees.trunk(m,(x,-1,z),mid,neck,h*.072,key)
        for q in range(5 if detail>=0 else 3):
            a=2.4*q+1.3; w=s*r(.47,.74)
            u=x+k+cos(a)*w;v=z+sin(a)*w;y=h*r(.66,.98)
            C(mid,(u,y,v),h*.034,'603931',5,h*.008,'wood')
            trees.crown(m,u,y,v,w*1.31,w*.74,w,key,detail,int(q==1))
            if key=='willow' and detail>=0:
                for a1 in range(3):
                    p=(u+w*cos(a1),y,v+w*sin(a1))
                    for t in range(7):
                        a2=(p[0]+sin(t*.7)*1.16,p[1]-r(3,6),p[2]+.5)
                        T(p,(p[0]+2,p[1]-2,p[2]),a2,trees.band('willow',ri(2,5)),'leaf')
                        p=a2
        trees.crown(m,x+k,h,z,s*.77,s*.51,s*.67,key,detail)
    def ridge(x,z,s,h):
        # Basalt with a mossy crown and pale flakes along the fracture.
        c=pick(ROCK)
        rings=[]
        for t,scale in ((-.08,.92),(.49,1),(.90,.67),(1,.41)):
            row=[]
            for q in range(7):
                a=tau*(q+.25*t)/7
                row.append((x+(scale*cos(a)-.17*t)*s,t*h+r(-.05,.05)*h,z+s*scale*.8*sin(a)))
            if rings:
                for q in range(7):Q(row[q-1],row[q],rings[-1][q],rings[-1][q-1],pick([c,c,pick(ROCK)]),'cliff')
            rings.append(row)
        F(rings[-1],'82895d','stone')
        trees.floor_rosette(m,x+s*.66,.15,z+s*.38,min(10,s*.67),rng)
    def lamp(x,z,h=43):
        disk(x,0,z,8,GRAY,'stone',4,7)
        disk(x,4,z,2.19,DARK,h=h-5)
        for a in (-1,1):
            disk(x,h+a*9,z,7.3,RIM,h=2,n=8)
            disk(x,h+a*7.52,z,7.52,GOLD,'gold',1,n=8)
        E(x,h+.8,z,7.7,10,7.7,'ff9c34',10,5,'glow')
        for q in range(5):
            a=q*1.2566
            board(x+7.42*cos(a),h,z+7.42*sin(a),.72,16,.72,DARK)
        disk(x,h+11,z,10.2,INK,'roof',4,3,8)
        gem(x,h+16,z,2.17,GOLD,'gold')
        m.light(x,h,z+5,'ffab4f',110,1.25)
    def picket(x,z,y=0,h=22):
        board(x,y+h*.5,z,4.52,h,4.52,DARK)
        board(x,y+h-2,z,5.6,1.5,5.6,RIM)
        disk(x,y+h,z,4.38,GOLD,'gold',3,1,5)
    def rail(x,z,w,y=0):
        n=max(2,round(w/31))
        for q in range(n+1):picket(x+w*(q/n-.5),z,y)
        for h in (6,17):board(x,y+h,z,w,3,3,HONEY if h==17 else OAK)
        for q in range(n):
            u=x+w*(q/n-.5)
            for d in (-1,1):rope((u,y+12+d*5,z),(u+w/n,y+12-d*5,z),OAK,1.7)
    def bench(x,z,w=64,d=31,h=18):
        for a in (-1,1):
            for b in (-1,1):
                board(x+a*(w/2-4),h/2,z+b*(d/2-4),4,h,4)
            board(x,h-6,z+a*(d/2-4),w-4,3,3,DARK)
        for k in range(4):
            board(x,h-1.68,z+(k-1.5)*d*.25,w,3.36,d*.25-.33,pick([HONEY,'a05e34','9f592c']))
        return h
    def basket(x,y,z,s,h,c=HONEY):
        disk(x,y,z,s*.78,c,h=h,top=s)
        for q in range(12):
            a=tau*q/12
            rope((x+s*.78*cos(a),y+.37,z+s*.78*sin(a)),(x+s*cos(a),y+h,z+s*sin(a)),RIM,1.28)
        for t in (.15,.75,.98):
            disk(x,y+t*h,z,s*(.83+.216*t),OAK if t!=.98 else GOLD,h=1.13)
        disk(x,y+h+.17,z,s*.89,DARK)
        return y+h+1.2
    def fill(x,y,z,s,colors,mat='leaf'):
        for k in range(36):
            a=2.4*k; d=s*(k/36)**.5*.89
            E(x+d*cos(a),y+(s-d)*.35,z+d*sin(a),s*.19,r(.9,2.5),s*.28,pick(colors),5,2,mat)
    def trestle(x,z,w,h=58):
        for a in (-1,1):
            u=x+w*.5*a
            board(u,h*.5,z,3.63,h,3.63)
            board(u,2,z,6,4,23,DARK)
            rope((u,19,z),(u,3,z+10),HONEY,2.3)
            disk(u,h-3,z,3.5,GOLD,'gold',2)
        board(x,h-6,z,w+11,3,4,HONEY)
    def line(x,z,w,colors,paper=False):
        trestle(x,z,w)
        for q,c in enumerate(colors):
            l=x+w*((q+.5)/len(colors)-.5)*.86
            width=w*.80/len(colors)
            high=r(30,40)
            def p(k,t):
                return l+(k/6-.5)*width+t*3,53-high*t,z+2+sin(k*.92+t)*1.35+t*4
            for k in range(6):
                for a,b in ((0,.6),(.6,.82),(.82,.89),(.89,1)):
                    Q(p(k,a),p(k+1,a),p(k+1,b),p(k,b),GOLD if a==.82 and not paper else c,'paper' if paper else 'silk')
            for d in (-1,1):board(l+d*width*.31,52,z+2,2.6,8,3,OAK)
            if paper:
                for t in range(7):
                    u,v,f=p(r(1,5),r(.14,.87))
                    gem(u,v,f+.77,r(.47,1.42),pick([GOLD,HONEY,PINK]))
    def garden(x,z,w,d,key='tea',rows=3):
        B(x,2,z,w,4,d,'68402a','stone')
        for a in (-1,1):
            board(x+a*w*.5,4,z,3.6,8,d+3,HONEY)
            board(x,4,z+a*d*.5,w,8,3.6)
        n=max(3,int(w/17))
        for q in range(rows):
            for t in range(n):
                u=x+((t+.5)/n-.5)*w;v=z+((q+.5)/rows-.5)*d
                if key=='herb':plant(u,v,7,r(8,17),q)
                else:trees.crown(m,u,r(8,12),v,10,7.4,9,key,0)
                if (q+t)%3==0:trees.bloom(m,(u,14,v),2.36,trees.BLOOMS[0],rng)
    def water(x,z,w,d,y=-9):
        Q((x-w/2,y,z-d/2),(x+w/2,y,z-d/2),(x+w/2,y,z+d/2),(x-w/2,y,z+d/2),'317978','water')
        for k in range(min(66,int(w*d/840))):
            B(x+r(-.48,.48)*w,y+.46,z+r(-.49,.49)*d,r(3,16),.21,r(.6,1.36),pick(['66aaa4','96c7af','438e8d']),'slate')
    def eaves(x,y,z,w,d,h):
        # Articulated gable with alternating channels and turned-up tips.
        n=round(w/7)
        def p(a,t,q,off=0):
            return (x+w*(a/n-.5)*(1-.22*t),y+h*t*t+9*abs(2*a/n-1)**4*(1-t)+off,z+q*d*(1-t)*.5)
        for q in (-1,1):
            for a in range(n):
                color=pick(SLATE)
                for k in range(3):
                    u,v=k/3,(k+1)/3
                    Q(p(a,u,q),p(a+1,u,q),p(a+1,v,q),p(a,v,q),color,'roof')
                    L(p(a,u,q,.78),p(a,v,q,.78),1.89,'637175','roof')
                L(p(a,0,q,-1.5),p(a+1,0,q,-1.5),3.4,OAK,'wood')
            for a in (0,n):
                for k in range(3):L(p(a,k/3,q,1),p(a,(k+1)/3,q,1),4,INK,'roof')
                pt=p(a,0,q,1.7)
                L(pt,(pt[0]+(6 if a else -6),pt[1]+5,pt[2]+q*3),3,GOLD,'gold')
        board(x,y+h,z,w*.84,5,6,INK)
        board(x,y+h+2.8,z,w*.84,1.18,4,HONEY)
        for a in (-1,1):gem(x+a*w*.412,y+h+4,z,3.6,GOLD,'gold')
    def portico(x,z,w=112,d=73,h=61,pergola=False):
        B(x,1,z,w-12,2,d-8,pick(STONE),'stone')
        for sign in (-1,1):
            for q in (-1,1):
                u=x+sign*(w*.5-15);v=z+q*(d*.5-12)
                disk(u,2,v,7.86,GRAY,'stone',7,6,8)
                disk(u,9,v,5.4,HONEY,'wood',2)
                board(u,(h+11)/2,v,7,h-11,7,'783728')
                board(u,h-8,v,9,4,9,RIM)
                for k in (1,2,3):board(u,h-6+k*2,v,6+k*4,2,6+k*4,HONEY if k==2 else DARK)
                rope((u,h-18,v),(u-sign*18,h-3,v),OAK,3.56)
            board(x,h-2,z+sign*(d/2-12),w-8,5,7,DARK)
            board(x+sign*(w/2-15),h-2,z,5,6,d-6,OAK)
        if pergola:
            for k in range(12):
                u=x+(k/11-.5)*(w-7)
                board(u,h+3,z,3.5,5.5,d+8,HONEY)
                v=z+r(-d*.4,d*.4)
                trees.crown(m,u,h+7,v,15,6,17,pick(['jade','mint','tea']),0)
                if k%3:
                    for q in range(9):
                        a=2.4*q
                        gem(u+cos(a)*3*(1-q/11),h-q*1.8,v+sin(a)*2.7,2.48 if q<7 else 1.97,
                            pick(['573876','994481','704494'] if j in (6,25) else [RED,FIRE,HONEY]))
        else:
            eaves(x,h+2,z,w+8,d+8,23)
            bell(m,(x+w*.5-19,h-2,z+d*.5-11),1.47,RED)
        deck=bench(x,z,w-50,d*.34,19)
        if j in (1,6,8,11,16,17,27,30,40,45):
            for a in (-1,1):
                vat(x+16*a,deck,z,9,TEAL if a<0 else CLAY,j in (6,8))
            roll(x,deck,z+5,12,MILK)
        elif j in (4,5,12,13,20,26,33,34,41):
            paper_stack(x-10,deck,z,22,4)
            for u in (-5,4):roll(x+12,deck,z+u,16,CREAM)
        else:
            snacks(x,deck,z)
        # A weighted valance between the corner brackets. The bright edge is
        # a separate silk hem, so table clutter cannot flatten its silhouette.
        if not pergola:
            u=(w-47)*.5
            v=z+d*.5-10
            tone=RED if j in (1,5,17,44,45) else TEAL if j%3 else BLUE
            for k in range(8):
                def hem(q,h0):
                    return x+(q/4-1)*u,h-4-(6+8*sin(q*pi/8))*h0,v+1.38*cos(q*pi/2)
                Q(hem(k,0),hem(k,1),hem(k+1,1),hem(k+1,0),tone,'brocade')
                L(hem(k,1),hem(k+1,1),1.23,WHEAT,'silk')
            for q in (-1,1):
                uu=x+q*(w*.5-15)
                disk(uu,h-29,v,3.72,RIM,'gold',2.3)
                for t in range(3):
                    B(uu,h-11-t*3.44,v+3,7.64,1.38,2.7,HONEY,'wood')
                disk(uu,h-25,v+3,1.24,RED,'silk',5.5)
            if j%3!=0:swallow(m,x+side*9,h+27,z,-side,.89)
        E(x,h-15,z+4,7.6,11,7.6,'ff9d46',9,5,'glow')
        for q in (-1,1):disk(x,h-16+q*10,z+4,5,DARK,'wood',2)
        m.light(x,h-16,z+9,'ff9c34',86,1)
    def enclosure():
        # Back wall is pierced all the way through. The moon gate frames
        # either a maple or a lantern behind the wall, visible from the hall.
        center=(-side*22 if view=='moon' else 0)
        rad=40 if view=='moon' else 25
        mid=39 if view=='moon' else 49
        z=-104
        for a in (-1,1):
            u=(center+a*(rad+260))/2
            w=260-rad-a*center
            B(u,40,z,w,80,5,'efd7ab','plaster')
            B(u,8,z+2,w,16,5,'615955','slate')
            for q in range(3):
                xx=center+a*(rad+9+q*80)
                B(xx,42,z+4,6,84,6,OAK,'wood')
                B(xx,12,z+4,10,24,9,GRAY,'stone')
                if view=='moon':continue
                B(xx+a*39,44,z+3,46,34,2,TEAL,'wood')
                for b in range(6):board(xx+a*(18+b*8.3),44,z+5,1.65,35,3,HONEY)
                for b in (-1,1):board(xx+a*39,44+b*17,z+5,47,3,3,DARK)
            for k in range(19):
                def p(t,s):
                    ang=pi*t/19; dx=rad*cos(ang)
                    return center+dx,(mid+a*rad*sin(ang)) if s==0 else (80 if a==1 else 0),z+2.4
                Q(p(k,0),p(k+1,0),p(k+1,1),p(k,1),'efd7ab','plaster')
        arc(center,mid,z+3,rad,INK,6,k='stone',n=36)
        arc(center,mid,z+6,rad+.3,HONEY,1.17,n=36)
        if view=='wall':
            for a in range(-2,3):
                t=a*8
                board(center+t,mid,z-1,2,(rad**2-t*t)**.5*2,3,OAK)
        board(0,80,z,523,5,11,DARK)
        for t in range(-262,264,6):
            B(t,84,z,5.86,6,19,pick(SLATE),'roof')
        tree(center,-135,58,37,hue,0)
        if view=='moon':
            # Pair of actual mineral-pigment stencil panels low on the wall.
            for sign in (-1,1):
                xx=center+sign*82
                B(xx,48,z+3,57,36,1.74,'c79e74','wood')
                B(xx,48,z+4,54,33,1.14,'f1dbb7','plaster')
                art=Brush(m,lambda u,v,e:(xx+u,48+v,z+4.81+e),.57,sign)
                if sign==side:sprig(art,'tea' if j in (13,34) else 'blossom')
                else:lotus(art)
                for pos in (-1,1):
                    B(xx,48+pos*18,z+4,60,2.63,3,OAK,'wood')
        else:
            for sign in (-1,1):
                for q in range(3):
                    xx=center+sign*(rad+9+q*80)
                    bell(m,(xx,79,z+9),1.17,RED if j%2 else JADE)
        for q in range(5):
            u=-100+q*52
            trees.trail(m,(u,79,z+9),(u+7,59-q*3,z+9),8,'jade',rng,True)
        m.light(center,42,-113,'ff9f3e',108,1.04)
    def pool(x,z,w,d,petals=True):
        B(x,2,z,w,4,d,TEAL,'stone')
        water(x,z,w-5,d-5,4.22)
        for a in (-1,1):
            for k in range(6):
                B(x+w*((k+.5)/6-.5),4,z+a*d*.5,w/6-.59,8,5,pick(ROCK),'stone')
                B(x+w*a*.5,4,z+d*((k+.5)/6-.5),5,8,d/6-.54,pick(ROCK),'stone')
        if petals:lilies(x,z,w,d,4.52)
    def lilies(x,z,w,d,y):
        for q in range(min(51,round(w*d/203))):
            u=x+r(-.37,.37)*w;v=z+r(-.34,.34)*d
            c=pick(['366d46','528839','6c9831','2d6d54'])
            s=r(4.5,9)
            for b in range(8):
                def p(f):return u+s*cos(f*.69+q),y+.91+.3*sin(f),v+s*sin(f*.69+q)
                T((u,y+.27,v),p(b),p(b+1),c,'leaf')
            if q%3:continue
            for a in range(7):
                E(u+cos(a*.9)*2.84,y+2.65,v+sin(a*.9)*2.84,2,3.7,2,[PINK,'ffc0aa',CREAM][a%3],6,3,'leaf')
            gem(u,y+5,v,1.86,WHEAT)
    def bamboo(x,z):
        for k in range(9):
            u=x+r(-15,15);v=z+r(-13,13)
            h=r(50,105);t=r(-14,14)
            C((u,0,v),(u+t,h,v),2.12,'587236',6,1.2,'wood')
            for q in range(6):
                y=h*(q+1)/7
                a=u+t*y/h
                disk(a,y,v,2.16,'a6b261','wood',1.12,n=6)
                if q>=2:trees.bamboo_spray(m,(a,y,v),(a+(-1)**q*r(8,19),y+r(2,11),v+3),.68)
    animations={}
    def wheel(x,z,s=41):
        for a in (-1,1):
            board(x,11,z+a*15,5,50,5,DARK)
            board(x,33,z+a*15,9,6,6,HONEY)
        previous=m.current
        animations['wheel']=[x,35,z]
        m.group('millwheel')
        for a in (-1,1):
            arc(x,35,z+a*7,s,HONEY,3.9,k='wood',n=26)
            arc(x,35,z+a*7,s*.70,OAK,2.2,k='wood',n=26)
        for k in range(16):
            a=tau*k/16
            u,v=cos(a),sin(a)
            for q in (-1,1):rope((x,35,z+q*7),(x+u*s,35+v*s,z+q*7),HONEY,2.55)
            L((x+u*s,35+v*s,z-10),(x+u*s,35+v*s,z+10),6.3,OAK,'wood')
        C((x,35,z-13),(x,35,z+13),6,DARK,12,mat='wood')
        C((x,35,z+13),(x,35,z+20),3,GOLD,8,mat='gold')
        m.group(previous)
    def junk(x,z,y=0,s=1,sunshade=True):
        # Raised bow, overlapping hull strakes, canopy ribs and mooring rings.
        def pt(u,v,w=0):return x+s*u,y+s*v,z+w*s
        for q in (-1,1):
            for k in range(4):
                for a in range(8):
                    def hull(t,h):
                        u=(t-4)*12
                        return pt(u*(.86+.048*h),h*3+9*(u/48)**4,q*(9+h*1.73)*(1-(u/49)**4))
                    Q(hull(a,k),hull(a+1,k),hull(a+1,k+1),hull(a,k+1),[DARK,OAK,'934e31',HONEY][k],'wood')
                    if k==3:L(hull(a,4),hull(a+1,4),2*s,WHEAT,'wood')
            for h in (-1,1):
                disk(*pt(32*q,11,10*h),1.47*s,OAK,h=7*s,n=7)
                gem(*pt(32*q,18,10*h),2*s,GOLD)
            T(pt(33*q,11,12),pt(33*q,11,-12),pt(q*49,20),OAK,'wood')
        for k in range(9):
            board(*pt(7*k-28,9),s*6.79,s*2,26*s,pick(DUSK))
        if sunshade:
            for k in range(10):
                def cap(a,u):return pt(u-5,11+18*sin(a*pi/10),14*cos(a*pi/10))
                Q(cap(k,-19),cap(k,19),cap(k+1,19),cap(k+1,-19),pick(['a76b32','c18237','df9d50']),'wood')
                for u in (-19,-10,0,11,19):L(cap(k,u),cap(k+1,u),s*1.2,DARK,'wood')
        rope(pt(32,11,10),pt(-2,22,18),HONEY,2*s)
    def grove():
        for i in range(23):
            u=-300+i*27
            ridge(u,-236+r(-21,22),r(22,42),r(36,82))
            trees.crown(m,u,r(39,69),-240,44,29,38,pick([hue,'pine','jade']),0)
        for q in range(7):
            x=-220+76*q
            tree(x,r(-208,-176),r(47,91),r(29,54),pick(['pine',hue,'mint']),0)
    def panorama():
        if view=='hill':
            for q in range(3):
                y=4+15*q;z=-114-q*34
                B(0,y-10,z,548,20,35,'636944','stone')
                for k in range(21):
                    u=-260+k*26
                    B(u,y-7,z+18,25.43,13,5,pick(ROCK),'stone')
                    trees.crown(m,u+3,y+7,z,19,12,16,hue if j!=0 else 'tea',0)
                    if k%4==0:trees.fern(m,(u,y,z+13),1,9,rng)
            portico(-side*92,-127,110,58,58,True)
            rail(side*115,-87,169)
            for q in range(9):
                u=side*(-17-q*7)
                B(u,3+q*2,-103-q*12,42,5,13,pick(STONE),'slate')
        elif view in ('wall','moon'):
            enclosure()
            if view=='moon':
                bamboo(side*121,-62)
                for q in range(7):
                    ridge(-side*(100+r(0,80)),-75,r(12,22),r(17,54))
                portico(-side*167,42,108,76,67,False)
            else:
                portico(side*178,12,120,116,68,j==6)
                for q in range(8):ridge(-side*r(128,167),r(-83,-34),r(12,22),r(17,44))
        elif view=='mill':
            # Feeder channel, wheel and low spillway between the banks.
            wheel(-side*70,-125,43)
            for q in (-1,1):
                board(-side*159,68,-127+q*11,115,8,4)
            board(-side*159,62,-127,117,5,24,DARK)
            B(-side*158,66,-127,115,2,20,'56a6a2','water')
            for q in range(5):
                u=-side*(103+q*.35)
                a=-137+4*q
                Q((u,66,a),(u,66,a+4),(u+side*8,-9,a+5),(u+side*8,-9,a),pick(['88cfcb','6cb8bf','c0e0cb']),'falls')
            for sign in (-1,1):
                for i in range(12):
                    E(-side*96+r(-11,11),-9,-124+sign*r(0,13),4,r(2,6),3,'cce6cf',6,3,'slate')
            for i in range(7):ridge(-side*(135+i*17),-140,r(21,33),r(45,81))
            rail(side*89,-84,153)
            portico(side*171,2,116,101,65,False)
        else:
            if view=='lake':
                lilies(0,-144,391,122,-8.51)
                for q in range(10):
                    u=-side*r(61,187)
                    ridge(u,r(-192,-164),r(13,34),r(15,58))
                # A shallow arc of stepping stones in the distant garden.
                for q in range(8):
                    u=side*(21+q*12);v=-120-29*sin(q*.32)
                    disk(u,-10,v,8,pick(ROCK),'stone',5,7,7)
                if j==31:bamboo(-side*124,-67)
                else:portico(-side*165,-29,109,95,66)
            if view=='river':
                junk(side*18,-143,-10,1.37)
                junk(-side*190,-177,-9,1.06)
                rail(-side*98,-85,139)
                # The boats are tethered to tall bollards on the waterside.
                for k in (-1,1):
                    x=side*(28+k*60)
                    disk(x,-12,-92,4.13,DARK,h=44,n=9)
                    disk(x,25,-92,4.39,GOLD,h=2,n=9)
                    rope((x,23,-92),(side*18+side*k*50,9,-139),HONEY,1.29)
                if j not in (8,26,28):portico(side*164,5,107,92,61,j==12)
            for k in range(14):
                x=side*(122+11*k)
                ridge(x,-184+r(-24,23),r(13,26),r(21,52))
        if j in (0,7,9,12,19,22,25,30,31,33,38,40):
            # An irregular garden border at the front edge, with pockets of
            # smaller flowering plants at the transition from grass to stone.
            for q in range(71):
                a,b=pick((-1,1))*r(55,156),r(91,145)
                p=(a,.34,b)
                trees.fan(m.parts[m.current,'grass'],p,r(0,tau),r(4,9),2,r(3,8),'sedge',3,rng,7)
                if q%3:
                    h=r(6,14)
                    rope(p,(a,h,b),GREEN,.47)
                    trees.bloom(m,(a,h,b),3.2,trees.BLOOMS[q%5],rng)
        for a in (-1,1):
            rail(a*121,127,135)
            for q in range(10):
                u=a*(53+q*14)
                trees.crown(m,u,7,139+r(-4,4),15,10,14,pick(['jade','fern','mint']),0)
            for q in range(11):
                u=a*r(101,147);v=r(68,91)
                trees.fern(m,(u,.13,v),r(0,tau),r(5,13),rng)
    def vat(x,y,z,s,c,lid=False):
        # Shoulder, lip and inset liquid surface of the glazed storage urns.
        for v,t,a,b in [(0,.15,.61,.73),(.15,.93,.73,1),(.93,1.44,1,.71),(1.44,1.56,.71,.83)]:
            disk(x,y+v*s,z,s*a,c if v!=1.44 else RIM,'slate',(t-v)*s,s*b,12)
        disk(x,y+s*1.56,z,s*.77,INK,'slate',.25)
        h=y+s*1.56
        if lid:
            disk(x,h+.31,z,s*.87,RED,'silk',1.78,s*.77)
            for k in range(7):
                def p(a):return x+s*.89*cos(a*tau/7),h+1,z+s*.89*sin(a*tau/7)
                v=(k+.5)*tau/7
                T(p(k),p(k+1),(x+s*cos(v),h-s*.53,z+s*sin(v)),RED,'silk')
            disk(x,h+2.12,z,s*.55,CLAY,'stone',s*.2,s*.34)
        return h+.4
    def roll(x,y,z,w,c=CREAM):
        for a,b,s,k in [(-.5,.5,2.84,c),(-.09,.09,3.31,RED),(-.56,-.5,1.73,OAK),(.5,.56,1.73,OAK)]:
            C((x+w*a,y+3,z),(x+w*b,y+3,z),s,k,9,mat='silk')
    def ink(x,y,z,w=25,d=16,vertical=False):
        # A page with reversed strokes and a vermilion seal.
        def p(u,v,h):return (x+u,y+v,z+h) if vertical else (x+u,y+h,z+v)
        def patch(u,v,s,t,h,c):
            Q(p(u-s,v-t,h),p(u-s,v+t,h),p(u+s,v+t,h),p(u+s,v-t,h),c,'paper')
        patch(0,0,w*.5,d*.5,.12,MILK)
        for t in range(6):
            for q in range(4):
                patch((t-2.5)*w*.132,(q-1.5)*d*.17,w*r(.012,.047),d*r(.018,.053),.27,INK)
        patch(-w*.37,-d*.37,w*.077,w*.064,.34,RED)
    def brazier(x,z,y,s):
        disk(x,y,z,s*.71,INK,'stone',s*.46,s)
        for k in range(9):
            a=tau*k/9
            L((x+cos(a)*s*.76,y+1,z+sin(a)*s*.76),(x+cos(a)*s,y+s*.82,z+sin(a)*s),s*.29,GRAY,'gold')
        disk(x,y+s*.45,z,s,INK,'gold',s*.43,s*1.1)
        disk(x,y+s*.86,z,s*1.12,RIM,'gold',1.7)
        disk(x,y+s*.95,z,s*.95,DARK,'stone',.73)
        for q in range(17):
            u=x+cos(2.4*q)*s*r(.23,.83);v=z+sin(2.4*q)*s*r(.17,.76)
            C((u,y+s*.96,v),(u+2,y+s*r(1.26,1.76),v),s*.24,pick([FIRE,RED,'ffcb45']),6,.11,'glow')
        m.light(x,y+s*1.56,z+9,'ff7a29',92,1.61)
    def lumber(x,z,n=5):
        for k in range(n-1):
            for q in range(n-k):
                u=x+(q-(n-k-1)*.5)*8;v=4+k*7
                C((u,v,z-13),(u,v,z+14),4,pick(DUSK),8,mat='wood')
                C((u,v,z+14),(u,v,z+14.5),3.3,pick([HONEY,'d9ae6b']),8,mat='wood')
    def coil(x,z,y,s=15):
        for k in range(6):
            for q in range(14):
                def pt(a):
                    t=a*tau/14
                    return x+s*cos(t),y+1.4+2.51*(k+a/14),z+s*sin(t)
                rope(pt(q),pt(q+1),HONEY if k%2 else RIM,2.63)
        rope((x,y+16,z+s),(x-12,y+2,z+s+4),WHEAT,2.38)
    def crate(x,z,y=0,w=32,h=25,c=OAK):
        for q in range(4):board(x,y+h*(q+.5)*.25,z,w,h*.25-.52,w*.85,c)
        for sign in (-1,1):
            board(x+sign*w*.39,y+h/2,z,w*.09,h+1,w*.9,DARK)
            board(x,y+h/2+sign*h*.39,z,w+1,h*.12,w*.9,HONEY)
        rope((x-w*.34,y+.11*h,z+w*.46),(x+w*.34,y+h*.9,z+w*.46),RIM,3.1)
        B(x+w*.2,y+h*.54,z+w*.48,6,11,.7,CREAM,'paper')
        B(x+w*.2,y+h*.54,z+w*.5,2,6,.7,RED,'paper')
    def paper_stack(x,y,z,w=22,n=4):
        for q in range(n):
            u=x+r(-1.4,1.5);v=z+r(-1.5,1.5)
            B(u,y+q*3.46+1.34,v,w,2.68,w*.62,MILK,'paper')
            B(u,y+q*3.46+3,v,w+.2,.88,w*.62+.1,pick([BLUE,JADE,TEAL,PLUM]),'silk')
            B(u-.3*w,y+q*3.46+3.5,v,3,.21,w*.48,CREAM,'paper')
    def floral(x,y,z,key,stem=14,n=8):
        for k in range(n):
            u,v=x+cos(k*2.4)*r(6,13),z+sin(k*2.4)*r(6,12)
            h=y+r(stem*.66,stem*1.5)
            rope((x,y,z),(u,h,v),GREEN,.84)
            trees.fan(m.parts[m.current,'leaf'],(u,h-2,v),k*2.4,6,1.93,-1,'mint',2,rng,5)
            trees.bloom(m,(u,h,v),r(2.42,4.93),trees.BLOOMS[key%6],rng)
    def handcart(x,z,product=OAK):
        for a in (-1,1):
            arc(x,13,z+15*a,12.5,HONEY,2.57,k='wood')
            for q in range(8):
                rope((x,13,z+15*a),(x+12*cos(q*pi/4),13+12*sin(q*pi/4),z+15*a),OAK,1.78)
            gem(x,13,z+16*a,3.4,RIM)
            rope((x+19,16,z+10*a),(x-38,4,z+10*a),OAK,2.84)
        board(x,16,z,41,3.83,27,DARK)
        if product=='logs':lumber(x,z+28,4)
        else:crate(x,z,18,30,23,product)
    def lanterns(x,z,w,h,count,color=RED):
        trestle(x,z,w,h)
        for q in range(count):
            u=x+w*((q+.5)/count-.5)*.82
            v=h-20-(q%2)*9
            rope((u,h-5,z),(u,v,z),DARK)
            E(u,v,z,7.62,9.16,7.62,color,10,5,'silk')
            for t in (-1,1):
                disk(u,v+8.2*t,z,5,DARK,'wood',1.82)
                disk(u,v+5.4*t,z,6.7,WHEAT,'glow',1.41)
            disk(u,v-17,z,2.59,GOLD,'silk',9,1.14)
        m.light(x,h-20,z+11,'ff8645',91,1.26)
    def basin(x,y,z,s,c):
        disk(x,y,z,s*.52,c,'slate',s*.59,s)
        disk(x,y+s*.59,z,s,CREAM,'slate',1)
        disk(x,y+s*.59+1,z,s*.91,c,'slate',.35)
        return y+s*.59+1.42
    def well(x,z):
        disk(x,0,z,19,GRAY,'stone',11)
        disk(x,11,z,16,TEAL,'slate',.5)
        for q in range(12):
            a=q*pi/6
            B(x+18*cos(a),14,z+18*sin(a),5.67,13,9.32,pick(STONE),a,'stone')
        trestle(x,z,45,54)
        C((x-28,39,z),(x+28,39,z),3.1,INK,9,mat='wood')
        for q in range(6):C((x+q*1.9,39,z),(x+1.71+q*1.9,39,z),4.61,HONEY,8,mat='wood')
        rope((x+4,39,z+4),(x+5,12,z+4),HONEY,1.78)
        rope((x+28,39,z),(x+28,32,z),OAK,2.37)
        eaves(x,54,z,59,38,13)
    def snacks(x,y,z,tea=True):
        if tea:ceramic(m,(x-9,y+1.75,z),'tea',.76)
        for a in (-1,1):
            h=basin(x+9,y,z+7*a,6.4,MINT)
            disk(x+9,h,z+7*a,5.3,'8d5131','solid',.25)
    def extra(x,z,w,d):
        # The collision inset compensates for an on-foot character's radius.
        blocks.append([round(x-w/2-4),round(z-d/2-4),round(x+w/2+4),round(z+d/2+4)])
    def entrance():
        # Low, interrupted foreground edges admit the near half of the player.
        # The gateposts below z=80 remain clear from a seven-degree yaw.
        for a in (-1,1):
            if view in ('moon','wall'):
                u=a*134
                B(u,10,138,137,20,15,'ccad80','plaster')
                B(u,4,138,137,9,17,'695b57','slate')
                B(u,21,138,139,4,18,INK,'roof')
                for q in range(20):
                    v=u-66+q*7
                    C((v,22,127),(v,26,148),2.86,pick(SLATE),7,mat='roof')
                for v in (u+a*67,u-a*67):
                    B(v,14,138,9,28,19,INK,'stone')
                    B(v,28,138,13,3,21,HONEY,'gold')
                    gem(v,31,138,3.28,GOLD,'gold')
            elif view in ('river','mill'):
                for q in range(5):
                    u=a*(65+q*21)
                    disk(u,0,129,4.2,DARK,h=27)
                    disk(u,21,129,4.82,HONEY,h=3)
                    if q:
                        rope((u,19,129),(u-10.5*a,15,129),RIM,1.77)
                        rope((u-10.5*a,15,129),(u-21*a,19,129),RIM,1.77)
                if a==side:coil(a*119,94,0,13)
            else:
                for k in range(7):
                    u=a*(58+k*11.4)
                    trees.crown(m,u,r(3,8),118+r(-4,5),11.75,7,12,'fern',0)
                    for t in range(3):
                        trees.bloom(m,(u+r(-4,4),14,117+r(-2,4)),r(2.85,4.1),
                                    trees.BLOOMS[(j+k//3)%5],rng)
            # A different weathered material faces each threshold.
            if view in ('wall','mill'):
                for q in range(5):
                    B(a*(40+q*8),3,91,7.44,6,9,pick(ROCK),'stone')
                for q in range(23):
                    u=a*r(47,91);v=r(68,93)
                    disk(u,.18,v,r(1.27,3.56),pick(STONE),'slate',r(.31,1.37),n=5)
            elif view=='moon':
                disk(a*45,0,93,7.22,TEAL,'slate',9,8.2)
                floral(a*45,9,93,4 if j%3 else 3,9,5)
            elif view=='river' and a==-side:
                for k in range(2):roll(a*64,0,103+k*7,24,TEAL if k else RED)
            for q in range(11):
                u=a*r(45,115);v=r(81,111)
                trees.floor_rosette(m,u,.26,v,r(5,9),rng,'moss',8)
        if j in (5,12,20,32,43,44):
            # One-sided streamers over the stone yard, well above the work bay.
            xf=side*168;xc=side*104
            trestle(xf,-50,66,70)
            for k in range(7):
                def flag(t):
                    return xc+(xf-xc)*t/7,66-10*sin(t*pi/7),-50
                u,y,v=flag(k+.5)
                rope(flag(k),flag(k+1),RIM,1)
                T(flag(k),flag(k+1),(u+3,y-13,v+4),[RED,WHEAT,JADE,PLUM][k%4],'silk')
            board(xc,32,-50,2.87,64,2.87,OAK)
        elif j in (18,31,33,37):
            bamboo(-side*213,88)
            for d in (-1,1):
                u=side*146+d*19
                ridge(u,57,14,r(18,32))
                trees.fern(m,(u,1,46),r(0,tau),15,rng)
        # A few fallen leaves gather near the foot of each wall or column.
        for q in range(4):
            u=pick((-1,1))*r(39,99)
            v=r(40,78)
            for t in range(7):
                x=u+r(-6,6);z=v+r(-7,7)
                c=trees.band(hue,ri(3,5))
                Q((x-1,.29,z),(x+1,.34,z-1.22),(x+3,.28,z),
                  (x+.94,.35,z+1.31),c,'grass')
    def inlay(x,z,width,tone,motif):
        # Stone medallion with inset tesserae. Thin surfaces have separate
        # elevations so that paving joints remain legible at both focal lengths.
        def disc(s,h,c):
            F([(x+s*cos(a*pi/20),h,z+s*sin(a*pi/20)) for a in range(40)],c,'slate')
        disc(width,.165,'564c46')
        disc(width-1.67,.203,'ac9873')
        disc(width-3.8,.248,tone)
        def p(a,s,h=.32):return x+width*s*cos(a),h,z+width*s*sin(a)
        for q in range(20):
            a=q*pi/10
            Q(p(a,.9),p(a+.13,.81),p(a+.29,.9),p(a+.13,.94),'c7b282' if q%2 else '756952','slate')
        if motif=='board':
            # Xiangqi-style diamond at the table feet is only a paving inlay.
            for u in range(-2,3):
                for a in (-1,1):
                    s=width*.59*(1-.102*abs(u));t=u*width*.17
                    u1,v1,u2,v2=(s,t,-s,t) if a<0 else (t,s,t,-s)
                    L((x+u1,.33,z+v1),(x+u2,.33,z+v2),.73,'c7af7a',.09,'slate')
            for i,a in enumerate((-.39,.24,1.33,1.62,2.81,4.31)):
                dx,_,dz=p(a,.41)
                F([(dx+2*cos(k*.785),.47,dz+2*sin(k*.785)) for k in range(8)],'423f3b' if i%2 else MILK,'slate')
        else:
            n={'star':8,'flower':5,'lotus':12,'compass':4,'cloud':6}[motif]
            for q in range(n):
                a=q*tau/n
                s=.15 if n>7 else .32
                edge=.68 if q%2 and n==8 else .76
                Q(p(a,.03),p(a+s,.41),p(a,edge),p(a-s,.41),
                  'c89571' if motif in ('flower','lotus') else 'c0ac80','slate')
                T(p(a,.11,.38),p(a,edge-.12,.38),p(a-s*.78,.44,.38),tone,'slate')
                if n<=6:
                    u,_,v=p(a+pi/n,.57)
                    F([(u+2*cos(k*.785),.37,v+2*sin(k*.785)) for k in range(8)],'dcc395','slate')
            disc(width*.185,.42,'735e47')
            disc(width*.118,.46,'dab47b')
    def paving():
        # Authoring the walkable plane separately lets the stonework and dock
        # materials vary without changing a single step of the navigation.
        state=rng.getstate()
        m.group('land_inlays')
        dock=j in (4,8,22,26,27,28,44)
        garden_site=j in (0,7,9,19,23,25,31,32,37,43)
        brick=j in (1,6,16,17,30,38,40,45)
        laid=not(dock or garden_site)
        under='4f4039' if dock else '654e3c' if brick else '726554' if laid else '697146'
        B(0,-2.71,10,258,4.95,186,under,'stone')
        for k in range(12):
            z=94-k*15
            for q in range(-5,6):
                x=q*24+(k%2)*11
                path=abs(x-side*18*sin(k*.36))<(49 if k<5 else 67) or abs(z)<24
                if not(path or laid):continue
                # Advance the original stream once for each slab; these colour
                # choices stay local, independent of downstream furniture.
                c=pick(STONE);d=r(13.72,14.77);a=r(-.011,.011)
                if garden_site:continue
                if dock:
                    if z<5 or abs(x)<40:continue
                    B(x,-1.05,z,23.4,2.17,d,c,a,'slate')
                elif brick:
                    c=['92684d','926148','966f55','855f4d','8f7358','77604c'][STONE.index(c)]
                    for t in (-1,1):
                        B(x+t*5.91,-1.05,z,11.46,2.18,d,c,a,'slate')
                else:B(x,-1.05,z,23.44,2.18,d,c,a,'slate')
        if dock:
            # Deck boards are staggered and terminate on an underlying runner.
            B(0,-.74,-41,270,.87,87,'382632','wood')
            for k in range(9):
                z=-79+k*9.38
                cuts=[-135,-67+(k%3)*18,30+21*(k%4),135]
                for a,b in zip(cuts,cuts[1:]):
                    B((a+b)/2,-.82,z,b-a-.42,1.87,9,pick(['835039','8d4932','845039','875e42','a76a3e']),'wood')
                    for u in (a+4,b-4):disk(u,.12,z,.71,'bb8b52','gold',.19,n=5)
            for d in (-1,1):
                B(43*d,-.71,45,4.41,1.74,91,HONEY,'wood')
                B(39*d,-.71,45,1.63,1.79,91,'bd9855','wood')
            for k in range(10):
                B(0,-.69,5+k*9,76,1.64,8.56,pick(['9c6044','905136','9c643c','835038']),'wood')
                for u in (-33,33):disk(u,.18,5+k*9,.81,'d29b52','gold',.16,n=6)
            # Three bamboo mats on the stage or spare deck repair stock.
            if j==44:
                for q in (-1,0,1):
                    B(33*q,.23,9,32,.17,59,'8b4537' if q else '9d3831','brocade')
                    for k in (-1,1):
                        B(33*q+k*14.44,.34,9,.94,.13,56,'ddb56a','silk')
            elif j in (4,26,28):inlay(-side*6,25,18,'654332','compass')
        elif garden_site:
            # Split stepping stones, curved approaches and a low stone border
            # around each work station. Each paving stone is cut individually.
            for k in range(10):
                z=77-13.4*k
                t=min(1.,(k/7.1)**1.38)
                u=side*(53*t+sin(k*.78)*6*(1-t))
                for a in (-1,1):
                    x=u+a*(9+1.4*sin(k))
                    d=r(8.71,9.34)
                    F([(x+cos(i*pi*.25+.27)*d,.084+ri(0,2)*.006,z+sin(i*pi*.25+.27)*6.64)
                        for i in range(8)],pick(STONE),'slate')
                for a in (-1,1):
                    x=u+24*a
                    if k%2:trees.floor_rosette(m,x,.16,z,4.2,rng,'rush',6)
            for k in range(5):
                u=-side*(11+17*k)
                v=22-(k/4)**1.31*(52 if j in (0,25,32) else 24)
                disk(u,-.18,v,8.2,pick(STONE),'slate',.23,n=8)
            for q in range(119):
                x=r(-117,117);z=r(-78,90)
                if abs(x)<38:continue
                if abs(x-side*51)<36 and z<1:continue
                trees.fan(m.parts[m.current,'grass'],(x,.14,z),r(0,tau),4.2,1.4,2.4,'moss',2,rng,4)
            if j in (7,23,31,37):inlay(0,12,20,'58726a','lotus' if j in (7,31) else 'flower')
            elif j==32:inlay(3,14,22,'525c69','star')
        elif brick:
            # Dark terracotta borders and several replaced slabs. Narrow strips
            # point toward the gate without marking a second interaction point.
            for a in (-1,1):
                for b in range(11):
                    B(a*31,.13,79-b*13,5.6,.17,12.37,'6f4234','slate')
                    B(a*31,.24,79-b*13,2,.11,7.6,'ad855f','slate')
            if j in (6,16,40):
                inlay(0,17,22,'65463c','star' if j==16 else 'cloud')
        elif j in (5,13,18,20,33,34,41):
            motif={5:'flower',13:'compass',18:'board',20:'cloud',33:'flower',34:'star',41:'lotus'}[j]
            inlay(-side*5,19,23,'4a6766' if j%2 else '6e5147',motif)
        # A broad, low porch apron beyond the exit. No solid obstruction on it.
        for k in range(8):
            h=128+8.74*k
            B(0,-.7,h,92,1.51,8.39,pick(DUSK),'wood')
        for a in (-1,1):B(43*a,-.61,157,3.52,1.67,66,HONEY,'wood')
        rng.setstate(state)
        # Match the earlier subdivision draws exactly in the scenery stream.
        for k in range(12):
            z=94-k*15
            for q in range(-5,6):
                x=q*24+(k%2)*11
                if (abs(x-side*18*sin(k*.36))<(49 if k<5 else 67) or abs(z)<24 or view in ('wall','moon','mill')):
                    pick(STONE);r(13.72,14.77);r(-.011,.011)
        m.group('court')
    # Continuous ground. The far slope is below the viewing frustum's horizon.
    m.group('court')
    lake=view in ('lake','river','mill')
    B(0,-35,0,920,7,790,'3b6260' if lake else '596947','stone')
    B(0,-13,149,808,24,475,'637641' if view=='hill' else '766748','stone')
    if lake:
        water(0,-215,816,260)
        for k in range(29):B(-350+k*25,-9,-88,24.51,17,8,pick(ROCK),'stone')
    else:
        B(0,-9,-200,800,14,260,'56703f','stone')
    paving()
    B(0,.23,76,70,.46,17,'a18f77','stone')
    for x in (-34,34):
        B(x,4,83,13,8,16,GRAY,'stone')
        B(x,10,83,9,6,10,'aa967d','stone')
        B(x,14,83,12,2,13,INK,'roof')
        gem(x,17,83,3.4,GOLD,'gold')
    for h in (94,107,120):
        B(0,-1,h,73,2.2,12,pick(STONE),'slate')
    grove()
    panorama()
    # All foreground masses stay outside the two sight lines through the gate.
    for a in (-1,1):
        tree(a*212,-61,r(72,104),r(40,61),hue if a==-side else 'jade',1)
        tree(a*262,56,87,55,'jade' if a==-1 else hue,0)
        tree(a*202,187,72,49,'jade' if a==1 else hue,1)
        tree(a*112,255,78,61,hue if a==1 else 'mint',0)
        for q in range(8):
            x=a*r(159,273);z=r(-104,228)
            if -98<z<106 and abs(x)<226:x=a*(226+abs(x)%22)
            ridge(x,z,r(12,32),r(13,46))
            trees.crown(m,x+8,18,z+5,24,13,19,pick(['jade','mint',hue]),0)
        for q in range(40):
            x=a*r(109,213);z=r(-76,164)
            trees.floor_rosette(m,x,.12,z,r(6,15),rng)
        for q in range(8):
            x=a*r(43,129);z=r(96,203)
            trees.crown(m,x,r(3,9),z,r(13,29),r(8,16),r(15,29),pick(['fern','mint','tea']),-1)
        lamp(a*(117+(j%4)*2),43+a*(11+j%19),44)
    # The entry uses a low threshold even at the larger workshops.
    m.group('entry')
    details_state=rng.getstate()
    entrance()
    rng.setstate(details_state)
    for k in range(124):
        x=r(-115,115);z=r(-79,78)
        c=trees.band(hue,ri(3,5))
        T((x,.22,z),(x+2,.32,z+1),(x+1,.27,z+3),c,'grass')
    x=side*53; z=-55; focus=28
    blocks=[[x-40,-81,x+40,-31]]
    other=-side*75
    # Independent secondary stations break the straight path without cutting it.
    m.group('workingBay')
    if j==0:
        bench(x,z,76,37,22)
        for q in range(3):
            u=x+(q-1)*24
            h=basket(u,22,z,11,6+q*3)
            fill(u,h,z,10,[GREEN,'b8c54f','a8bc3c','d0d677'])
        garden(-side*82,-36,61,58)
        blocks.append([-116,-69,-47,-3])
        garden(-side*157,42,51,95,'tea',5)
        garden(side*161,15,58,113,'tea',5)
        ceramic(m,(x+27,2,z+10),'tea',.57)
        trestle(x,-77,74,51)
        for q in (-1,0,1):
            u=x+q*19
            rope((u,44,z-22),(u,31,z-22),GREEN)
            for k in range(7):
                trees.fan(m.parts[m.current,'leaf'],(u,35,z-22),k*2.4,10,2.46,-6,'tea',2,rng,4)
            disk(u,37,z-22,2.25,RED,'silk',2.5)
        swallow(m,x+36,51,-77,-1,.92)
        focus=32
    elif j==12:
        line(x,z,68,[MILK,'f2cb96',CREAM],True)
        x2=-side*72
        garden(x2,-26,48,64,'herb',4)
        blocks.append([44,-62,101,10])
        line(x2+62,-42,55,[CREAM,'ffcec3'],True)
        line(x2+81,28,64,[MILK,CREAM,CREAM],True)
        bench(-135,25,48,28,18)
        paper_stack(-144,18,26,18,5)
        h=basket(-124,18,26,9,6)
        fill(-124,h,26,8,[GOLD,RED,PINK])
        for k in range(4):
            roll(x-18,6.01*k,-43,25,CREAM if k%2 else MILK)
        focus=36
    elif j==1:
        # Radial brick hearth. Only the twelve-o'clock cap is a working plate.
        for k in range(5):
            for t in range(14):
                a=tau*(t+.5*(k%2))/14
                if abs(a-pi/2)<.53 and k in (1,2,3):continue
                B(x+17*cos(a),2.7+k*5.4,z+17*sin(a),6,5.11,7.23,pick([CLAY,'74392d','9a5139']),a,'slate')
        disk(x,27,z,21,DARK,'slate',3)
        for q in range(6):
            u=x+13*cos(q*pi/3);v=z+13*sin(q*pi/3)
            E(u,31,v,5.62,2.48,5.62,'eeae4e',10,5)
            for k in range(8):E(u+3*cos(k),33,v+2*sin(k),.43,.31,.68,CREAM,5,2)
        for k in range(8):
            C((x+r(-6,6),6,z+16),(x+r(-6,6),r(12,24),z+15),3.2,pick([RED,FIRE,WHEAT]),7,0,'glow')
        m.light(x,12,z+23,'ff7524',66,1.5)
        lumber(x+29,z,3)
        bench(other,4,54,34,17)
        for q in (-1,1):
            h=basket(other+q*13,17,4,11,8)
            fill(other+q*13,h,4,10,[INK,'553f41'] if q<0 else [CREAM,MILK],'solid')
        extra(other,4,54,34)
        garden(other*2,13,56,85,'herb',5)
    elif j==4:
        trestle(x,-65,69,61)
        board(x,33,-64,61,41,3,DARK)
        B(x,33,-62,56,37,1,MILK,'paper')
        # Pin the two broken halves on a lattice backing; the red route
        # doubles back at the fork depicted on the indoor map.
        art=Brush(m,lambda u,v,d:(x+u,33+v,-61.3+d))
        for q in range(6):
            u,v=r(-20,17),r(-11,9)
            art.wash([(u-6,v),(u,v+7),(u+6,v)],pick([MINT,JADE,'729962']))
        art.stroke([(-24,11),(-10,3),(-14,-1),(4,-12),(17,-10),(26,-14)],3.24,BLUE,.46,1.86)
        art.stroke([(-26,-9),(-15,-12),(2,9),(14,6),(25,14)],1.6,RED,.66,1.23)
        for u,v in [(-15,-12),(2,9),(14,6),(25,14)]:art.dot(u,v,1.8,1.8,GOLD,.8)
        bench(x,-46,61,17,13)
        roll(x-12,13,-46,25,CREAM)
        ink(x+14,13,-46,21,12)
        handcart(other,-24,TEAL)
        extra(other,-24,54,39)
        for q in range(3):crate(-side*146,34,q*21,32-4*q,21,OAK if q%2 else TEAL)
        swallow(m,x+18,57,-65,1,1.2)
        focus=35
    elif j==5:
        trestle(x,z,67,63)
        circle_y=35
        C((x,circle_y,z-2),(x,circle_y,z+1),24,MILK,32,mat='silk')
        arc(x,circle_y,z+2,24.52,OAK,3,k='wood',n=36)
        arc(x,circle_y,z+2,23,GOLD,1,n=36)
        art=Brush(m,lambda u,v,d:(x+u,circle_y+v,z+2+d),.42)
        sprig(art)
        for a in (-1,1):
            rope((x+23*a,circle_y,z),(x+34*a,circle_y,z),DARK,3.3)
            u=x+29*a
            disk(u,0,z+12,4.37,HONEY,h=15)
            disk(u,3,z+12,4.83,PINK if a<0 else JADE,'silk',10)
        line(other,-32,52,[PLUM,'ef9789',CREAM])
        extra(other,-32,53,27)
        vaseh=vat(129,-1,-14,14,JADE)
        floral(129,vaseh,-14,4,26)
        focus=36
    elif j==6:
        # Tall lever press, suspended stone weight and hoop-bound receiving tub.
        trestle(x,z,63,68)
        basket(x-7,0,z,16,24,OAK)
        for q in range(2):disk(x-7,7+q*11,z,14.8+q,INK,'gold',2)
        disk(x-7,25,z,15,OAK,h=3)
        board(x-7,36,z,8,18,7,DARK)
        rope((x-35,53,z),(x+31,33,z),HONEY,6.2)
        rope((x+24,35,z),(x+24,22,z),RIM,2)
        E(x+24,17,z,8,10,9,GRAY,9,5,'stone')
        rope((x-6,23,z+16),(x+6,16,z+21),HONEY,1.71)
        basin(x+5,0,z+14,8,JADE)
        for a in (-1,1):
            vat(other,1,-12+a*22,17,DARK,True)
            vat(other*2,0,-5+a*24,20,CLAY,True)
        extra(other,-12,37,79)
        ceramic(m,(other+3,2,39),'wine',.8)
        extra(other+3,39,21,21)
        focus=34
    elif j==7:
        pool(x,z,71,45,False)
        for k in range(12):
            a=2.4*k
            u=x+cos(a)*r(15,24);v=z+sin(a)*r(10,15);y=6+r(2,18)
            rope((x,4,z),(u,y,v),GREEN,1.15)
            if k%3:
                disk(u,y,v,r(5.9,9.8),pick([GREEN,'84a840','477d3e']),'leaf',.72)
                gem(u+2,y+.9,v,1.17,MINT)
            else:
                for q in range(8):
                    t=q*tau/8
                    E(u+cos(t)*3.44,y,v+sin(t)*3.44,2.22,5.2,2.41,pick([PINK,'ffaeb3',CREAM]),7,3,'leaf')
                gem(u,y+2.9,v,2.35,WHEAT)
        crane(m,(x-24,8,z-13),1,.86)
        pool(other,-2,50,87)
        extra(other,-2,55,92)
        tree(159,-51,87,34,'willow',1)
        focus=17
    elif j==8:
        trestle(x,-62,67,57)
        for k in range(7):
            u=x+8.23*(k-3)
            rope((u,51,-62),(u,45,-60),RIM)
            v=36+4*sin(k*3.86)
            E(u,v,-60,3.61,9.75,3.25,pick(['74959f','789389',MINT]),10,5,'slate')
            T((u-5,v+12,-60),(u+5,v+12,-60),(u,v+6,-60),TEAL,'slate')
            for q in range(4):rope((u-2,v+q*2-2,-57),(u+2,v+q*2,-57),CREAM,.54)
            gem(u,v-6,-57,1,INK)
        for a in (-1,1):
            h=basket(x+a*15,0,-46,12,12)
            fill(x+a*15,h,-46,11,[GRAY,MINT,CREAM],'slate')
        trestle(other,-18,49,56)
        for q in range(9):
            u=other-22+q*5.5
            for k in range(7):
                rope((u,49-k*5,-18),(u+2.5,44-k*5,-14),HONEY,.77)
                rope((u,49-k*5,-18),(u-2.5,44-k*5,-14),HONEY,.77)
            gem(u,13,-14,1.82,GRAY)
        extra(other,-18,52,24)
        junk(-side*174,10,2,.99)
        coil(-side*133,57,0,12)
        focus=35
    elif j==9:
        trestle(x,z-8,68,67)
        for k in range(7):
            u=x+(k-3)*8.82
            rope((u,61,z-8),(u,47,z-8),RIM)
            for q in range(9):
                v=z-8+sin(q*2.4)*4
                p=(u+cos(q*2.4)*4,r(28,39)+5*(k%2),v)
                rope((u,52,z-8),p,GREEN,.63)
                trees.fan(m.parts[m.current,'leaf'],p,2.4*q,5.6,1.63,-5,'fern',2,rng,5)
                if q%2:trees.bloom(m,p,2.74,trees.BLOOMS[(k+2)%6],rng)
            B(u,50,z-8,5,3,4,RED,'silk')
        for k in range(3):
            u=x+(k-1)*21
            h=basket(u,0,-46,10,9)
            fill(u,h,-46,9,([GREEN,'628d43'],[PINK,RED],[FIRE,WHEAT])[k])
        garden(other,-16,46,84,'herb',5)
        extra(other,-16,46,84)
        for k in range(3):garden(-side*146,-55+k*51,48,43,'tea',2)
        focus=35
    elif j==11:
        for q in (-1,1):
            u=x+20*q
            h=vat(u,0,z,17,TEAL if q<0 else INK)
            disk(u,h,z,12.76,'245b9b','silk',.32)
            rope((u,15,z),(u+11*q,49,z-4),OAK,2.83)
            Q((u-7,h+.52,z),(u+7,h+.52,z),(u+7,h,z+15),(u-7,h,z+15),JADE,'silk')
            Q((u-7,h,z+15),(u+7,h,z+15),(u+8,h-16,z+18),(u-7,h-14,z+18),BLUE,'silk')
        line(other,7,51,[TEAL,JADE,BLUE])
        extra(other,7,55,24)
        garden(151,-29,52,75,'herb',5)
        focus=21
    elif j==13:
        # Outdoor school. A class of five with different copybook stacks.
        bench(x,z,69,35,24)
        for k in range(3):
            u=x+(k-1)*22
            if k==0:paper_stack(u,24,z,18,4)
            else:ink(u,24,z,18,23)
        trestle(x,z-18,62,62)
        for k in range(4):
            u=x+(k-1.5)*14
            ink(u,42,z-15,12,24,True)
            board(u,56,z-15,2.71,7,3,OAK)
        for q in range(2):
            for k in range(2):
                u=other+(k-.5)*26
                v=-47+60*q
                bench(u,v,24,20,14)
                if k==q:ink(u,14,v,18,14)
                else:paper_stack(u,14,v,16,2)
                disk(u,0,v+19,6.71,OAK,h=8)
                disk(u,8,v+19,7.4,JADE,'silk',2)
            extra(other,-37+60*q,53,36)
        swallow(m,x+12,57,z-18,-1,1)
        focus=36
    elif j==16:
        # Two wet clay halves on a turning bed. A copper fish marks the seam.
        bench(x,z,68,37,14)
        for a in (-1,1):
            u=x+a*16
            disk(u,14,z,15,INK,'stone',3)
            disk(u,17,z,14,CLAY,'stone',25,9)
            for k in (18,26,39):disk(u,k,z,14.8-(k-18)*.18,HONEY,'gold',1.71)
            disk(u,42,z,10,CLAY,'stone',4)
            disk(u,46,z,7,DARK,'stone',.37)
            E(u,32,z+11,6,3.1,2,TEAL,8,4,'gold')
            T((u+4*a,32,z+12),(u+10*a,37,z+10),(u+10*a,27,z+12),GOLD,'gold')
            gem(u-4*a,33,z+12,1.27,WHEAT)
        bench(other,-14,49,36,17)
        for q in (-1,1):
            h=basket(other+q*12,17,-14,12,5)
            fill(other+12*q,h,-14,10,[HONEY,CLAY,GOLD],'stone')
        extra(other,-14,53,38)
        crate(-side*135,38,0,33,24,TEAL)
        vat(-side*161,0,39,12,CLAY)
    elif j==17:
        # Quench tank and a casting ladle caught over the water.
        pool(x-13,z,44,37,False)
        brazier(x+22,z,0,12)
        for q in (-1,1):
            board(x-11,18,z+13*q,3,36,3,DARK)
        C((x-11,31,z-16),(x-11,31,z+16),1.93,GRAY,9,mat='gold')
        h=basin(x-11,21,z,12,DARK)
        disk(x-11,h,z,10,FIRE,'glow',1.53)
        L((x+5,38,z),(x-2,27,z),2.83,GRAY,'gold')
        L((x+5,38,z),(x+18,41,z),3.2,HONEY,'wood')
        C((x-20,h,z),(x-25,5,z),1.37,WHEAT,7,.72,'glow')
        bench(other,8,47,34,14)
        for q in range(3):
            for t in range(3-q):
                B(other+(t-(2-q)*.5)*12,17+6*q,8,11,6,25,RIM,'gold')
                B(other+(t-(2-q)*.5)*12,20+6*q,8,5,.5,12,GOLD,'gold')
        extra(other,8,48,37)
        lumber(-side*135,-32,6)
        vat(-side*124,0,36,14,GRAY)
        focus=26
    elif j==18:
        bench(x,z,69,43,17)
        board(x,18.2,z,39,2.4,37,HONEY)
        for k in range(13):
            board(x+k*2.6-15.6,19.53,z,.37,.21,31.5,INK)
            board(x,19.54,z+k*2.6-15.6,31.6,.24,.39,INK)
        cells=[]
        for q in range(2):
            for a in range(8):
                for b in range(6):
                    if r(0,1)<.50 and q*12+(1-2*q)*a<=12:
                        spot=(q*12+(1-2*q)*a,q*12+(1-2*q)*b)
                        if spot not in cells:cells.append(spot)
        for a,b in cells:
            E(x-15.6+a*2.6,20.21,z-15.6+b*2.6,1.23,.73,1.21,pick([CREAM,INK]),7,3)
        for a in (-1,1):
            h=basin(x+a*27,17,z,6.6,DARK)
            fill(x+a*27,h,z,5.2,[INK if a==-1 else MILK],'slate')
            disk(x+a*25,0,z+15,7.17,OAK,h=12)
        bench(other,-9,49,33,17)
        snacks(other,17,-9)
        extra(other,-9,49,33)
        ridge(-side*124,36,13,33)
        focus=20
    elif j==19:
        # Slatted mulberry shelves with cocoons and fresh leaves on two levels.
        trestle(x,z,65,63)
        for q in range(3):
            h=8+q*19
            for k in range(10):board(x+(k-4.5)*6.4,h,z,5.7,2,27,HONEY)
            board(x,h+1,z+14,69,3,2,OAK)
            for k in range(21):
                u=x+r(-26,26);v=z+r(-11,11)
                if q or k%2:
                    trees.fan(m.parts[m.current,'leaf'],(u,h+2,v),r(0,tau),7.42,2.81,2,'tea',2,rng,3)
                if q!=1:
                    E(u,h+4,v,1.79,1.86,3.14,MILK,7,3,'silk')
        garden(other,-9,53,76,'mint',3)
        extra(other,-9,56,78)
        tree(-side*158,3,72,38,'mint',1)
        for a in (-1,1):
            h=basket(side*141,0,a*23,17,19)
            fill(side*141,h,a*23,16,[MILK,CREAM] if a<0 else [GREEN,'7fb342'])
        focus=32
    elif j==20:
        trestle(x,z,65,62)
        for k in range(7):
            u=x+(k-3)*8.5
            color=[BLUE,JADE,TEAL,MILK,'e58d58',PLUM,RED][k]
            for t in range(3):
                a=(t-1)*2
                L((u+a,55,z),(u+a,9,z+6),1.84,color,'silk')
                L((u+a,9,z+6),(u+a,7,z-6),1.92,color,'silk')
            board(u,54,z,2,5,12,HONEY)
            disk(u,12,z+5,3.56,GOLD,'silk',3)
        bench(other,-31,48,30,16)
        for k in range(4):roll(other,16,-41+k*7,36,PIGMENT[k])
        for k in range(3):roll(other,21,-38+7*k,36,PIGMENT[k+3])
        extra(other,-31,51,35)
        line(-side*111,23,49,[TEAL,PLUM])
        extra(-side*111,23,50,24)
    elif j==22:
        # Wash pit with embedded rubbing stones, ribbed boards and paddles.
        pool(x,z,70,41,False)
        for k in (-1,1):
            u=x+18*k
            for q in range(10):
                L((u-10,8+q*2,z+6-q*1.4),(u+10,8+q*2,z+6-q*1.4),2.42,HONEY if q%2 else OAK,'wood')
            Q((u-10,11,z+4),(u+4,11,z+4),(u+5,6,z+16),(u-9,6,z+14),BLUE if k>0 else MILK,'silk')
            L((u,8,z+8),(u-10,28,z+8),3.41,OAK,'wood')
        line(other,-17,54,[BLUE,MINT,MILK])
        extra(other,-17,53,26)
        h=basket(other,0,23,12,13)
        fill(other,h,23,10,[MINT,BLUE,CREAM],'silk')
        extra(other,23,26,26)
        focus=16
    elif j==23:
        # A golden osmanthus growing through a raised curb. Real flecks overlap
        # the leaf fans so the fragrance source remains visible at dolly range.
        disk(x,0,z,20,GRAY,'stone',7,22)
        disk(x,7,z,21,'563923','stone',.5)
        tree(x,z,52,24,'tea',2)
        for q in range(82):
            a=q*2.4;d=r(4,26)
            u=x+d*cos(a);v=z+d*sin(a)
            h=53+r(-3,4)-d*.38
            trees.bloom(m,(u,h,v),r(1.48,3),trees.BLOOMS[q%2],rng)
            trees.bloom(m,(u,8 if d<20 else 1,v),r(1,2.35),trees.BLOOMS[0],rng)
        for k in (-1,1):
            h=basket(x+27*k,0,z+8,8,9)
            fill(x+27*k,h,z+8,7,[HONEY,GOLD,WHEAT])
        bench(other,-23,52,30,21)
        ceramic(m,(other-9,23,-23),'incense',.79)
        basin(other+14,21,-21,7,HONEY)
        extra(other,-23,53,32)
        focus=36
    elif j==25:
        # Pomegranate press with screwed crossbeam and a trickle into a jug.
        trestle(x,z,58,63)
        basket(x,0,z,17,19,OAK)
        disk(x,20,z,16,HONEY,h=3)
        disk(x,23,z,4.1,DARK,h=47)
        for t in range(12):disk(x,23+t*2.71,z,5.43,RIM,h=1.21)
        board(x,65,z,42,3,4,OAK)
        for a in (-1,1):
            u=x+a*28
            gem(x+a*21,65,z,2.8,GOLD)
            vat(u,0,z+4,9,CLAY,True)
        B(x,12,z+15,4,3,9,OAK,'wood')
        C((x,12,z+19),(x,4,z+19),.69,RED)
        basin(x,0,z+15,6,PLUM)
        bench(other,-32,45,36,16)
        h=basket(other,16,-32,17,7)
        for q in range(13):
            a=q*2.4;u=other+sin(a)*q;v=-32+cos(a)*q
            gem(u,h+3,v,4.22,pick([PLUM,RED,'dd552f']))
            disk(u,h+6,v,1.73,HONEY,h=2,top=.71,n=5)
        extra(other,-32,47,37)
        for q in range(2):vat(side*146,0,-33+53*q,19,DARK,True)
        focus=33
    elif j==26:
        # Difference balance. The right tray is weighed down by the last crate.
        disk(x,0,z,11,INK,'gold',6,8)
        disk(x,6,z,2,HONEY,h=68)
        rope((x-26,64,z),(x+26,54,z),RIM,3.61)
        gem(x,60,z,4.14,GOLD)
        for a in (-1,1):
            u=x+a*23;h=28-a*5
            for t in range(3):
                rope((u,59-a*5,z),(u+10*cos(t*2.1),h,z+10*sin(t*2.1)),HONEY,.88)
            disk(u,h,z,11,RIM,'gold',2)
            if a>0:crate(u,z,h+2,12,12,TEAL)
            else:
                for q in range(3):disk(u+3*(q-1),h+2,z,1.6+q,INK,'gold',3+q*2)
        for q in range(2):
            for k in range(2-q):crate(other,-51+36*q,k*23,30,23,TEAL if k else OAK)
        extra(other,-33,35,72)
        portico(-side*176,37,108,83,72)
        handcart(side*151,34,TEAL)
        focus=42
    elif j==27:
        # A three-strand winding frame. The coloured ends show the twist.
        trestle(x,z,56,49)
        C((x-33,28,z),(x+35,28,z),5,INK,9,mat='wood')
        for a in (-1,1):
            C((x+22*a,28,z),(x+25*a,28,z),17,HONEY,18,mat='wood')
        for q in range(240):
            def p(t):
                u=t*tau/16
                return x-20+t*.165,28+cos(u)*12,z+sin(u)*12
            rope(p(q),p(q+1),RIM if q//16%3 else WHEAT,2.53)
        rope((x+35,28,z),(x+35,15,z),OAK,3)
        coil(other,2,0,18)
        coil(other,-43,0,14)
        extra(other,-19,47,84)
        trestle(-side*158,19,67,64)
        for q in range(4):
            arc(-side*158+q*16-24,33,22,6.92,HONEY,3,k='wood',n=22)
        focus=26
    elif j==28:
        bench(x,z,58,29,10)
        junk(x,z,9,.73,False)
        disk(x-4,16,z,1.72,OAK,h=60)
        for q in range(6):
            def p(k,a):return x-4+(.82-k*.037)*a*25,22+k*8+(a*k*.43),z+5+sin(k*.83)*3
            Q(p(q,-1),p(q,1),p(q+1,1),p(q+1,-1),'f39439' if q%2 else 'f6ae45','silk')
            rope(p(q,-1),p(q,1),RIM,1.33)
        for d in (-1,1):rope((x-4,73,z),(x+32*d,19,z),DARK,.72)
        trestle(other,-29,48,49)
        for q in range(4):
            u=other+(q-1.5)*12
            rope((u,4,-22),(u+9,55,-26),OAK,2.7)
            L((u,4,-22),(u+4,23,-24),7.47,HONEY,1.7,'wood')
        extra(other,-29,54,26)
        coil(other,12,0,15)
        extra(other,12,34,34)
        lumber(168,38,6)
        junk(-side*159,-39,3,1.03,False)
        focus=40
    elif j==30:
        # Rinse screen on the lip of a settling basin. Shelves face the wheel.
        pool(x,z,69,39,False)
        B(x,5.5,z,63,1.12,34,'b28661','slate')
        for q in range(2):
            v=z+13*(q*2-1)
            board(x,10,v,65,3,3.54,OAK)
        for q in range(13):
            u=x+3.66*(q-6)
            board(u,12,z,3.17,1.55,28,HONEY)
        for q in range(5):
            E(x-14+6*q,15,z+r(-5,5),r(3,7),r(3,9),5,CLAY,8,4,'slate')
        L((x-15,22,z-15),(x+28,14,z+6),1.61,WHEAT,'wood')
        trestle(other,-18,51,45)
        for k in range(2):
            board(other,6+20*k,-18,49,2.7,21,OAK)
            for q in range(3):vat(other+15*(q-1),8+20*k,-18,6.41,'c1805e')
        extra(other,-18,52,23)
        handcart(other*1.85,71,HONEY)
        focus=16
    elif j==31:
        pool(x,z,72,42)
        for q in (-1,1):
            disk(x,4,z+7*q,2.23,HONEY,h=31)
            disk(x,29,z+7*q,2.7,GOLD,h=1.54)
        C((x,30,z-9),(x,30,z+9),1.86,OAK,9,mat='wood')
        C((x-29,13,z),(x+25,46,z),4.94,'839332',10,mat='wood')
        for k in range(3):
            C((x-23+18*k,17+11*k,z),(x-22+18*k,17.6+11*k,z),5.44,'cba645',10)
        disk(x+30,5,z,3.4,'859337',h=56)
        C((x+30,60,z),(x+18,55,z),3.71,'618736',10,mat='wood')
        disk(x+18,42,z,1.37,'89c4be','falls',13)
        for q in range(7):gem(x-27+r(-3,3),r(6,11),z+r(-3,3),1.56,'8cd6c8')
        for a in range(4):ridge(other+r(-13,11),-45+11*a,r(12,17),r(25,54))
        extra(other,-28,56,70)
        bench(other,35,46,23,12)
        snacks(other,12,35)
        extra(other,35,46,23)
        focus=27
    elif j==32:
        # Swallow and dragonfly kites, with separate bow spars, eyes and tails.
        trestle(x,z,68,82)
        for a in (-1,1):
            def pt(u,v):return x+a*u,v,z+.1*u
            center=(x,50,z+5)
            outline=[(0,69),(10,54),(33,65),(25,47),(10,39),(20,21),(0,34)]
            for q in range(6):
                u,v=pt(*outline[q]),pt(*outline[q+1])
                T(center,u,v,[INK,JADE,BLUE,WHEAT,RED,PLUM][q],'paper')
                rope(u,v,RIM,1.16)
            rope(pt(20,21),pt(26,8),RED,2)
            rope(pt(26,8),pt(22,3),GOLD,2)
            gem(x+5*a,61,z+4,2,CREAM)
            gem(x+a*19,53,z+4,3.72,HONEY)
        rope((x,77,z),(x,26,z),HONEY)
        bench(other,-16,49,32,16)
        for v in (-25,-16,-7):roll(other,16,v,38,pick([TEAL,RED,MILK]))
        extra(other,-16,52,35)
        trestle(other*1.93,13,66,69)
        u=other*1.93
        for a in (-1,1):
            for k in (-1,1):
                Q((u,46,17),(u+24*a,46+k*16,19),(u+27*a,46+k*7,19),(u,46,15),JADE if k>0 else RED,'paper')
        rope((u,64,17),(u,12,17),HONEY,2.2)
        focus=45
    elif j==33:
        trestle(x,z-8,64,69)
        board(x,38,z-8,55,43,3,TEAL)
        B(x,38,z-6,50,38,1,CREAM,'paper')
        sprig(Brush(m,lambda u,v,d:(x+u,38+v,z-5.33+d),.5))
        bench(x,z+9,61,18,12)
        for q,c in enumerate([INK,RED,JADE]):
            h=basin(x-21+14*q,12,z+9,5.47,MINT)
            disk(x-21+14*q,h,z+9,4.7,c,'slate',.43)
        vat(x+22,12,z+9,6,TEAL)
        for q in range(5):
            rope((x+22,21,z+9),(x+19+q*2,32+q,z+10),HONEY,1.37)
            gem(x+19+q*2,32+q,z+10,.92,INK)
        pool(other,4,48,72,False)
        extra(other,4,51,75)
        for q in range(23):trees.bloom(m,(other+r(-16,16),4.84,4+r(-27,27)),r(1.47,3.6),trees.BLOOMS[4],rng)
        tree(-side*146,-48,74,46,'plum',1)
        focus=36
    elif j==34:
        # Three sloping sunning boards separated by rattan book rests.
        trestle(x,z-7,68,45)
        for k in range(3):
            u=x+(k-1)*21
            def p(t,h,y=0):return u+t,7+h*33+y,z+16-23*h
            Q(p(-10,0),p(10,0),p(10,1),p(-10,1),OAK,'wood')
            for a in (-1,1):
                Q(p(a,.07,.9),p(a*9,.07,.9),p(a*9,.89,.9),p(a,.89,.9),MILK,'paper')
                for q in range(3):
                    for b in range(5):
                        v=.19+b*.129
                        rope(p(a*(2.25+q*2.56),v,1.46),p(a*(2.25+q*2.56),v+r(.027,.082),1.46),INK,.74)
            board(u,9,z+16,22,2.3,2,TEAL)
        for k in range(2):
            bench(other,17-60*k,53,30,19)
            for t in range(2):paper_stack(other+12*(t*2-1),19,18-60*k,18,rng.randint(2,5))
            extra(other,17-60*k,54,32)
        swallow(m,x-14,40,z-7,1,.9)
        focus=25
    elif j==37:
        bench(x,z,72,38,21)
        snacks(x+12,21,z)
        brazier(x-21,z,21,9)
        # A turned oil-paper parasol, vent, sixteen ribs and silk tassels.
        disk(x-13,1,z-11,1.48,OAK,h=71)
        for k in range(16):
            def pt(t,s):
                return x-13+cos(t*pi/8)*s,72-s*.39,z-11+sin(t*pi/8)*s*.72
            T(pt(k,0),pt(k,32),pt(k+1,32),[RED,PLUM,'eb5c37','df6c31'][k%4],'silk')
            rope(pt(k,0),pt(k,32),HONEY,1.39)
            rope(pt(k,32),pt(k+1,32),WHEAT,1.43)
            if k%4==3:
                u,v,t=pt(k,32)
                disk(u,v-9,t,1.69,GOLD,'silk',9,.71)
        gem(x-13,73,z-11,2.76,GOLD)
        pool(other,-6,49,84)
        extra(other,-6,51,86)
        ladder=bench(-side*165,52,71,33,17)
        snacks(-side*165,ladder,52)
        focus=36
    elif j==38:
        well(x,z)
        h=basket(x+28,0,z+10,9,11)
        disk(x+28,h,z+10,7,'478384','slate',.63)
        garden(other,-18,54,91,'herb',5)
        for q in range(14):
            u=other+r(-19,18);v=r(-54,22)
            E(u,9,v,3.47,5.4,3.63,pick([FIRE,CLAY,RED]),7,3,'leaf')
        extra(other,-18,55,93)
        line(other*1.89,-5,60,[CREAM,MILK])
        vat(-side*135,0,37,16,CLAY)
        focus=26
    elif j==40:
        # Glaze test board sorted by kiln position, not a repeated bookcase.
        trestle(x,z-7,66,66)
        for k in range(3):
            h=55-k*14
            board(x,h,z-7,63,2.64,3,HONEY)
            for a in range(8):
                u=x+(a-3.5)*7.52
                c=trees.band(['jade','mint','willow'][k],min(6,1+int(.75*a)))
                rope((u,h,z-6),(u,h-6,z-1),GOLD,1.2)
                B(u,h-8,z-1,6.6,10,2,c,'slate')
                B(u,h-6,z+.1,2.42,1.3,.84,MILK,'slate')
        bench(x,z+9,63,18,11)
        for q in range(4):basin(x+(q-1.5)*13,11,z+10,6.42,[BLUE,TEAL,JADE,MINT][q])
        for q in range(3):
            u=other+9*(q%2)
            v=-49+q*38
            vat(u,0,v,15,pick([DARK,CLAY,TEAL]))
            rope((u,4,v),(u+12,35,v),OAK,2)
        extra(other+4,-11,46,109)
        focus=36
    elif j==41:
        bench(x,z,71,38,16)
        # A low garden bowl assembled from alternating shards with gold joins.
        for k in range(16):
            def p(a,v):return x+(10+7*v)*cos(a*pi/8),16+20*v,z+(10+7*v)*sin(a*pi/8)
            Q(p(k,0),p(k+1,0),p(k+1,1),p(k,1),PIGMENT[(k*3)%5],'slate')
            rope(p(k,0),p(k,1),GOLD,1.23)
            rope(p(k,1),p(k+1,1),WHEAT,1.4)
        disk(x,35,z,16,DARK)
        floral(x,36,z,2,21,14)
        for u in (-26,25):
            for q in range(5):
                t=q*1.43
                T((x+u,17,z),(x+u+6*cos(t),17,z+6*sin(t)),(x+u+8*cos(t+1),18,z+8*sin(t+1)),pick(PIGMENT),'slate')
        garden(other,1,48,74,'herb',3)
        extra(other,1,49,77)
        for q in range(4):floral(other+r(-9,9),10,-24+q*17,q,11,6)
        focus=35
    elif j==43:
        line(x,z-6,67,['df8476',TEAL],False)
        for q in range(2):
            u=x-14+28*q
            for k in range(5):
                v=u+r(-8,8);h=r(29,47)
                trees.bloom(m,(v,h,z+1),2.8,trees.BLOOMS[3],rng)
        h=basket(x+20,0,z+13,11,8)
        fill(x+20,h,z+13,10,[MILK,CREAM,'f2d096'])
        bench(other,-9,51,43,15)
        for q in range(3):
            B(other,18+q*5,-8,43,5,28,[PINK,TEAL,CREAM][q],'brocade')
            B(other-15,19+q*5,-8,2,5,28.5,WHEAT,'silk')
        extra(other,-9,51,43)
        for q in range(3):
            u=-side*136
            v=-37+41*q
            vat(u,0,v,13,TEAL)
            floral(u,20,v,3,14,10)
        focus=31
    elif j==44:
        # Temporary open-air proscenium with embroidered flags and practice drum.
        trestle(x,z-13,67,76)
        for a in (-1,1):
            u=x+25*a
            for k in range(5):
                v=u-9+3.52*k
                B(v,43,z-12+sin(k*1.4)*2,4,47,2.77,[PLUM,RED,'e0593a'][k%3],'silk')
                B(v,23,z-10+sin(k*1.4)*2,4,3,3,GOLD,'silk')
            gem(u,68,z-10,3.24,GOLD)
        bench(x,z+3,49,31,12)
        disk(x,12,z+3,13,RED,'wood',23,16,18)
        disk(x,35,z+3,16.48,GOLD,'gold',1)
        disk(x,36,z+3,15.22,CREAM,'silk',.7)
        for q in range(13):
            a=tau*q/13
            gem(x+15.5*cos(a),32,z+3+15.5*sin(a),1.24,GOLD)
        for q in (-1,1):rope((x+q*9,37,z+15),(x-q*4,38,z-5),OAK,1.69)
        lanterns(other,-21,49,68,3,RED)
        extra(other,-21,54,25)
        for q in range(2):crate(other+q*5,26,q*21,31-3*q,21,PLUM if q else RED)
        extra(other,26,41,35)
        portico(side*155,11,98,89,63)
        lanterns(-side*173,36,82,77,4,PLUM)
        focus=37
    elif j==45:
        # Uneven soot-blackened brick arch. The stepping fuel rack is separate.
        for q in (-1,1):
            for k in range(4):
                B(x+q*24,4+8*k,z,13,7.7,36,pick([CLAY,'8c5943','653c34']),'slate')
        for k in range(11):
            a=pi*k/11;b=pi*(k+1)/11
            L((x+24*cos(a),30+24*sin(a),z),(x+24*cos(b),30+24*sin(b),z),36,pick([CLAY,'733e2b']),13,'slate')
        B(x,17,z+11,36,34,1,INK,'stone')
        C((x,30,z+11),(x,30,z+12),18,INK,20,mat='stone')
        for k in range(3):
            u=x-11+k*11
            disk(u,53,z,4.76,CLAY,'slate',13+k*5,4)
            disk(u,66+k*5,z,5.4,GRAY,'slate',2)
        for q in range(27):
            u=x+r(-14,14)
            h=r(10,40)-abs(x-u)*.45
            C((u,1,z+14),(u+r(-4,4),h,z+13),4,pick([RED,FIRE,'f4431e']),7,0,'glow')
            C((u,1,z+18),(u+2,h*.46,z+17),2.6,WHEAT,6,0,'glow')
        m.light(x,17,z+28,'ff6428',127,2.26)
        for q in (-1,1):lumber(other,-4+q*24,6)
        extra(other,-4,51,84)
        for k in range(3):lumber(-side*169,-32+k*36,7-k)
        focus=25
    else:
        raise ValueError('Missing working bay for unit %s'%j)
    return dict(blocks=blocks,spot=[x,-14],focus=[x,z,focus],title=title,span=490,angle=(-5,3,0,5,-3,6,-2)[j%7],**animations)

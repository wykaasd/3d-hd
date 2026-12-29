"""Quadrangular, overhanging roof with corner-lift and tiered rafter seats."""
from timber import *
from neighbours import balustrade

def cap(g,c,w,d,y,rise,col=SLATE,flare=.698,edge=JADE,fine=2,metal=True,pin=True):
    # Build each hipped face from the same corner profile, all the way from
    # square eaves to the small square mortise under the finial.
    for k in range(4):
        u,_,v=basis(k*pi*.5)
        length,span=(w,d)if k%2==0 else(d,w)
        def q(x,t):
            outer=abs(x)**3.251
            radius=t*.98+.02
            h=y+rise*(1.-t)**1.55+flare*outer*radius**3
            return c+u*(x*length*.5*radius)+Y*h+v*(span*.5*radius)
        pieces=max(8,round(length/(.246 if fine==2 else .343)))
        courses=6 if fine else 4
        for i in range(pieces):
            x0=i*2/pieces-1;x1=(i+1)*2/pieces-1
            tone=vary(col,g.rng.uniform(.807,1.12))
            for j in range(courses):
                t=j/courses;t1=(j+1)/courses
                a,b,d0,e=q(x0,t),q(x1,t),q(x1,t1),q(x0,t1)
                g.face([a,b,d0,e],'Tile',tone,Y+v*.39,u)
                g.face([p-Y*.122 for p in (a,b,d0,e)],'Teak',WALNUT,-Y-v*.39,u)
                if fine and (j>=2 or i%2==0):
                    g.rod(a,e,.039*(t+.21),'Tile',vary(col,1.42),6,.039*(t1+.21),cap=False)
                if i==0:
                    g.beam(a,e,.141,.114,'Tile',INK)
                    if metal:g.beam(a+Y*.071,e+Y*.071,.035,.071,'Bronze',BRASS)
                if fine==2 and j>2 and i%2==0:
                    g.beam(a-Y*.148,e-Y*.148,.071,.062,'Teak',CEDAR)
            a=q(x0,1);b=q(x1,1);p=a.lerp(b,.5)
            g.beam(a-Y*.072,b-Y*.072,.169,.121,'Lacquer',edge)
            g.beam(a+Y*.009,b+Y*.009,.048,.164,'Bronze' if metal else 'Lacquer',BRASS if metal else CINNABAR)
            if fine:
                g.rod(p-Y*.061,p+v*.086-Y*.061,.046,'Tile',GRANITE,7,.052)
                g.plank(p-Y*.197,(.064,.069,.167),'Teak',OAK,(u,Y,v))
        left=q(-1.,1.)
        spur=left+(v-u)*.125+Y*.246
        g.beam(left,spur,.096,.122,'Tile',INK)
        g.rod(spur-Y*.042,spur+Y*.044,.049,'Bronze',GOLD,7)
        if fine==2:
            g.rod(left-Y*.137,left-Y*.439,.014,'Bronze',WALNUT,6)
            g.lathe(left-Y*.556,[(0,.099),(.034,.081),(.096,.074),(.142,.027)],'Bronze',BRASS,8)
            g.plank(left-Y*.764,(.087,.31,.019),'Silk',CINNABAR if k%2 else JADE,(u,Y,v))
    top=c+Y*(y+rise)
    g.plank(top-Y*.064,(.23,.161,.23),'Tile',INK)
    if pin:
        g.lathe(top,[(0,.216),(.074,.193),(.128,.137),(.17,.156),(.272,.105),(.309,.063),(.514,.016)],'Bronze',[SLATE,BRASS,JADE,GOLD,BRASS,GOLD],10)

def wangshan(world):
    detail='04 · 望山亭'
    o=P(73,0,-.96)
    turn=.065
    g=Part('Wangshan_Stone',o,turn,folder=detail)
    for i in range(7):
        for j in range(5):
            p=P((i-3)*.633,.076,(j-2)*.64)
            g.stone(p,.648,.218,.645,'Ashlar',g.rng.choice(['989082','b2a591','b6aba1','988d80']),.032)
    for q,h,d in [(1.589,.097,.196),(1.752,.037,.225)]:
        for j in [-1,0,1]:
            g.stone(P(j*.684,h,q),.683,.142,d,'Slab',MORTAR,.021)
    g=Part('Wangshan_Tea',o,turn,folder=detail)
    for s in [-1,1]:
        for t in [-1,1]:
            p=P(s*1.773,.19,t*1.269)
            post(g,p,2.619,.127,'884535',SLATE)
            bracket(g,p+Y*2.531,.971,JADE)
            g.plank(p+P(0,1.366,.127),(.173,1.24,.035),'Lacquer',DEEP)
            for k in range(7):
                g.plank(p+P(0,.917+k*.15,.144),(.06,.062,.009),'Bronze',BRASS)
            for v in [-s*X,-t*Z]:
                g.beam(p+Y*1.779,p+v*.621+Y*2.331,.086,.139,'Lacquer',WINE)
                g.beam(p+Y*1.894,p+v*.476+Y*2.247,.037,.147,'Bronze',GOLD)
        balustrade(g,P(s*1.761,.213,-1.213),P(s*1.761,.213,1.244),.612,6,JADE)
        g.plank(P(0,2.593,s*1.264),(4.118,.169,.178),'Lacquer',JADE)
        g.plank(P(s*1.777,2.593,0),(.186,.179,3.12),'Lacquer',CEDAR)
        g.plank(P(0,2.47,s*1.29),(3.779,.06,.149),'Lacquer',CINNABAR)
        hanging(g,P(s*1.522,2.611,1.566),.525,1.106,'ff893a')
        g.plank(P(s*1.346,.587,.117),(.449,.083,1.597),'Teak',OAK)
        for z in [-.537,.653]:g.plank(P(s*1.346,.366,z),(.298,.38,.11),'Teak',WALNUT)
    balustrade(g,P(-1.67,.196,-1.266),P(1.67,.196,-1.266),.687,8,CEDAR)
    g.plank(P(0,2.326,1.341),(1.436,.422,.107),'Teak',WALNUT)
    g.plank(P(0,2.321,1.405),(1.364,.376,.031),'Lacquer',VERDIGRIS)
    for k in [-1,1]:
        g.plank(P(0,2.316+k*.161,1.428),(1.32,.019,.019),'Bronze',BRASS)
    # The emblem is a pair of mountain peaks with a waning moon between.
    for x,h in [(-.303,.188),(.04,.231),(.282,.153)]:
        a=P(x,2.214,1.427)
        g.beam(a-X*.198,a+Y*h,.023,.021,'Bronze',GOLD,Z)
        g.beam(a+Y*h,a+X*.149,.024,.023,'Bronze',GOLD,Z)
    g.rod(P(-.129,2.367,1.425),P(-.129,2.367,1.439),.051,'Bronze',CREAM,11)
    c=P(.19,.186,-.637)
    g.rod(c,c+Y*.58,.137,'Teak',WALNUT,8)
    g.rod(c+Y*.514,c+Y*.619,.452,'Teak',OAK,14,.493)
    jar(g,c+Y*.619,.117,.197,JADE)
    for i in range(3):jar(g,c+Y*.619+ring(.725+i*1.41)*.298,.066,.101,CREAM)
    g=Part('Wangshan_Crown',o,turn,folder=detail)
    cap(g,O,5.24,3.977,2.795,1.325,'414d63',.595,WINE,2)

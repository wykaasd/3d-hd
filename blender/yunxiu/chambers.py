"""Shop furnishings in cutaway groups, retained in Blender's room-local space.
Floor, chairs, work surfaces and the animation of four independent walls
stay aligned with each original room's 8 cm contact-occlusion volume.
"""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from pigments import *

PEAR='7d4d37'; RED='95392d'; DEEP='412938'
GOLD='d2a464';JADE='306967'

def accounts(g,p):
    g.plank(p+Y*.032,(.721,.049,.426),'Teak',DEEP)
    for s in (-1,1):
        g.plank(p+P(.347*s,.064,0),(.031,.055,.427),'Teak',RED)
        g.plank(p+P(0,.064,.201*s),(.711,.059,.031),'Teak',RED)
    for k in range(9):
        a=p+P((k-4)*.071,.097,0)
        g.rod(a-Z*.196,a+Z*.184,.008,'Bronze',GOLD,4)
        gap=g.rng.randrange(2,6)
        for i in range(6):
            shift=(i-3)*.049+.058*float(i>=gap)
            v=a+Z*shift
            g.rod(v-Z*.021,v+Z*.019,.023,'Porcelain','bea071' if k%3 else 'b75334',6)
    g.plank(p+P(0,.113,-.047),(.674,.041,.026),'Teak',PEAR)

def seal(g,p):
    g.plank(p+Y*.032,(.139,.059,.158),'Porcelain','c1a070')
    g.lathe(p,[(.061,.062),(.104,.045),(.166,.061),(.19,.034)],'Porcelain',JADE,7)
    a=p+X*.208
    g.lathe(a,[(0,.089),(.05,.122),(.083,.107)],'Porcelain','acb6a8',10)
    g.rod(a+Y*.084,a+Y*.088,.089,'Lacquer',RED,10)

def brush(g,p,length=.648,a=0.):
    v=ring(a)
    g.rod(p,p+v*length,.018,'Teak','a06d43',6)
    for offset in [.016,.083,length-.065]:
        g.rod(p+v*offset,p+v*(offset+.03),.022,'Bronze',GOLD,6)
    g.rod(p+v*length,p+v*(length+.079),.022,'Woven','d3c0a1',6,.029)
    g.rod(p+v*(length+.077),p+v*(length+.137),.029,'Woven','34343a',6,.003)

def roll(g,p,r=.064,span=.577):
    g.rod(p-Z*span*.5,p+Z*span*.5,r,'Paper','ded0aa',10)
    for s in (-1.,1.):
        t=p+Z*span*.5*s
        g.rod(t,t+Z*s*.048,r*.43,'Teak','6c3c27',8)
        g.rod(t+Z*s*.048,t+Z*s*.077,r*.473,'Bronze','c9904b',8)
    for t in (-.057,.056):
        g.rod(p+Z*(t-.016),p+Z*(t+.016),r*1.085,'Silk',RED,10)

def brackets(g,side):
    for z in (-3.947,-.98,2.3,3.957):
        x=side*5.819
        top=P(x,4.473,z)
        for t in (-1.,1.):
            u=top+Z*t*.455
            g.beam(top-Y*.586,u,.106,.086,'Teak',PEAR)
            g.beam(top-Y*.536+Z*t*.009,u-Y*.125,.045,.052,'Lacquer',RED)
        for y,w,h,c in [(-.116,.713,.101,JADE),(-.04,1.087,.075,GOLD),(.065,1.129,.137,RED)]:
            g.plank(top+Y*y,(.311,h,w),'Lacquer' if c!=GOLD else 'Bronze',c)
        for s in [-1.,1.]:
            a=top+P(-side*.158,.059,s*.353)
            g.rod(a,a-X*side*.036,.054,'Bronze',GOLD,8,.03)
    for z in (-2.43,.64):
        for side_z in (-1.,1.):
            p=P(side*5.768,1.406,z+side_z*.958)
            for t in (-1.,1.):
                g.beam(p+Z*.213*t,p+Y*.189,.031,.033,'Teak','9f5e36')
                g.beam(p+Z*.213*t,p-Y*.189,.031,.033,'Teak','9f5e36')

def tray(g,p):
    g.lathe(p,[(0,.116),(.071,.167),(.09,.172)],'Porcelain','9daead',10)
    g.rod(p+Y*.086,p+Y*.096,.138,'Porcelain','5e3422',10)
    for i in range(3):
        c=p+ring((i+.07)*tau/3)*.063+Y*.112
        g.rod(c,c+Y*.056,.064,'Porcelain',('c78231','e7c157','a63931')[i],6,.036)

def border(g):
    for i,(h,w,d,y,c,m) in enumerate([(.074,12.752,8.714,-.073,'653931','Teak'),
                (.101,12.825,8.814,-.142,'554044','Lacquer'),
                (.027,12.787,8.756,-.216,'b5844b','Bronze'),
                (.139,12.74,8.677,-.298,'472e2b','Teak'),
                (.083,12.834,8.799,-.405,'312535','Teak')]):
        g.plank(P(0,y,0),(w,h,d),m,c)
    for side in [-1.,1.]:
        for end in [-1.,1.]:
            p=P(side*6.372,-.241,end*4.364)
            for axis in (X*side,Z*end):
                g.beam(p,p-axis*.46,.306,.068,'Bronze','936648')
                g.beam(p-axis*.446,p-axis*.49,.29,.051,'Bronze',GOLD)
    # Iron nails occur in alternate boards near the threshold, in pairs.
    for i in range(-9,11,2):
        for s in (-1,1):
            for t in (-.081,.081):
                p=P(5.822*s,.002,(i+.5)*.38+t)
                g.rod(p-Y*.003,p+Y*.004,.018,'Slate','624843',6)

def furnish(g):
    name=g.name
    if name.endswith('East') or name.endswith('West'):
        brackets(g,1 if name.endswith('East') else -1)
    if name.endswith('Floor') or name=='Room':border(g)
    if name=='Counter':
        accounts(g,P(-2.008,1.171,-1.388))
        brush(g,P(-.659,1.195,-1.368),.462,-.538)
        seal(g,P(1.112,1.171,-1.721))
        roll(g,P(-.944,1.244,-1.473))
        # Pharmacist stands on the same type of dais as the other hosts.
        g.plank(P(0,.154,-2.561),(1.776,.31,.948),'Teak',PEAR)
        for k in range(4):g.plank(P(0,.317,-2.919+.231*k),(1.788,.027,.223),'Teak','985635')
    elif name=='InnFloor':
        accounts(g,P(-2.934,1.25,-1.374))
        seal(g,P(-.381,1.25,-1.516))
        brush(g,P(-2.37,1.286,-1.734),.565,.09)
    elif name=='SuiteFloor':
        roll(g,P(2.051,1.065,-2.619))
        brush(g,P(2.426,1.075,-2.233),.42,.646)
    elif name=='SilkFloor':
        for i in range(3):
            p=P(1.561+i*.18,1.077,-1.693)
            g.lathe(p,[(0,.074),(.036,.082),(.064,.051),(.221,.051),(.234,.076),(.261,.081)],'Teak','8b5241',8)
            g.rod(p+Y*.052,p+Y*.223,.069,'Silk',['9f3b56','4b777f','eacf94'][i],8)
    elif name=='FeastFloor':
        tray(g,P(-.86,1.077,-1.452))
        tray(g,P(.958,1.077,-1.73))
    elif name=='TeaFloor':
        roll(g,P(-.376,1.067,-1.66))
        tray(g,P(.208,1.,-1.733))
    elif name=='ForgeFloor':
        for i in range(3):
            p=P(-.894+.146*i,1.107,-1.604)
            g.rod(p-Z*.252,p+Z*.259,.036,'Teak','8e5843',8)
            g.rod(p+Z*.091,p+Z*.159,.046,'Bronze','ae9155',8)
            g.rod(p+Z*.158,p+Z*.367,.024,'Slate','89939b',6,.01)

reset('--gray' in sys.argv)
for name in ('hospitality','trades','pharmacy'):
    recover(name,name.title(),detail=furnish,interior=True)
publish('yunxiu_chambers',P(0,1.27,0),14.35,.526,.0)

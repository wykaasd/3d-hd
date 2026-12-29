"""旧药道. Same surveyed signs, surviving trunk, rope and eroded spurs."""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from scree import *
from levels import sample,road,margin

def at(x,z,dy=0):return P(x,sample(x,z)+dy,z)
def plant(g,p,scale=1.):
    r=g.rng.uniform
    for j in range(9):
        v=ring(j*2.4+r(-.3,.3))
        q=p+v*scale*r(.079,.145)
        d=v.cross(Y)*scale*r(.024,.059)
        h=scale*r(.109,.25)
        middle=q+v*scale*.017+Y*h*.681
        end=middle+Y*h*.136+v*scale*r(.076,.183)
        tone=g.rng.choice(['697535','779346','809344','547646','8b8f42'])
        g.face([p,middle-d,end,middle+Y*.026],'Moss',tone,Y)
        g.face([p,middle+d,end,middle+Y*.026],'Moss',vary(tone,1.29),Y)
    for j in range(3):
        top=p+scale*(ring(j*2.1)*.106+Y*r(.277,.443))
        g.rod(p,top,.007*scale,'Moss','7f8a4f',3)
        g.rod(top-Y*.051*scale,top,.031*scale,'Silk','cb9be3',5,.018*scale)

def bend(name,points,h):
    g=Part(name,folder='OldRoad')
    last=None
    for x,z in points:
        p=at(x,z)
        g.rod(p-Y*.319,p+Y*h,.104,'Teak','81543a',8,.081)
        g.rod(p+Y*h,p+Y*(h+.017),.083,'Cut','dfa869',8)
        for offset in (.082,.131,.18):
            g.rod(p+Y*(h-offset-.044),p+Y*(h-offset),.105,'Woven','caa45f',8)
        end=p+Y*(h-.17)
        if last is not None:
            g.beam(last,end,.126,.101,'Teak','965537')
            line(g,last-Y*.14,end-Y*.14,.088,.021)
        last=end
        if g.rng.random()<.56:plant(g,p-X*.112,.859)

def tagged(name,x,z):
    g=Part(name,at(x,z),folder='Signs')
    foot=P(0,0,-.108)
    g.rod(foot-Y*.462,foot+Y*2.306,.124,'Teak','94563d',8,.117)
    g.rod(foot-Y*.087,foot+Y*.334,.172,'Slate','62554c',8,.144)
    for y in [.34,.389,1.289,1.336,1.383,2.229]:
        g.rod(foot+Y*y,foot+Y*(y+.041),.133,'Woven','d6a45c',8)
    for h,w,y,d,c,k in [(.688,1.966,1.79,.128,'74412c','Teak'),(.558,1.861,1.79,.141,'583529','Lacquer'),
                         (.086,2.13,2.135,.292,'422e30','Teak'),(.097,2.22,2.205,.33,'52616a','Slate')]:
        g.plank(P(0,y,0),(w,h,d),k,c)
    for s in (-1,1):
        g.beam(P(s*.73,1.441,-.037),P(0,1.192,-.064),.077,.071,'Teak','955936')
        g.plank(P(0,1.79+s*.256,.076),(1.829,.027,.028),'Bronze','e5ad6b')
        g.plank(P(.903*s,1.79,.076),(.028,.529,.031),'Bronze','e5ad6b')
        for j in (-1,1):
            a=P(s*.79,1.79+j*.167,.074)
            g.rod(a,a+Z*.042,.039,'Bronze','da925b',6,.028)
        g.plank(P(s*.996,2.196,.021),(.069,.111,.361),'Bronze','ab7946')
        a=P(-.801,1.497,.026)
        for i in range(5):
            b=a+P(.026*s,-.1,.049*sin(i*1.016))
            g.beam(a,b,.071,.018,'Silk','c24729',X)
            a=b
    for i in range(4):
        a=ring(i*1.576+.17)
        p=a*(.251 if i%2 else .319)-Y*.149
        block(g,p,.361,.302,g.rng.uniform(.245,.381),moss=.74,n=6)
    plant(g,P(-.323,-.046,.103))

def ravine():
    bend('RoadGuard',[(151.8,-132.3),(153.19,-133.5),(156.36,-134.55),(157.92,-135.53)],.72)
    bend('RimGuard',[(161.42,-128.5),(162.66,-127.58),(163.44,-126.93),(165.3,-126.54),(166.5,-127.12),(167.8,-127.48)],1.18)
    g=Part('ScreeBank',folder='OldRoad')
    rand=g.rng.uniform
    for i in range(9):
        p=at(151+i*.98,-140.83-i*.32,-.463)
        d=min(.871,margin(p.x,p.z)-.296)
        if d<.299:continue
        block(g,p,2.11*d,1.71*d,.78+d*.84,g.rng.choice(BLUES),n=8,moss=.783,splinters=1)
        for j in range(3):
            q=p+ring(.17+j*2.447)*d*.917
            q=at(q.x,q.z,-.203)
            block(g,q,.79*d,1.021*d,rand(.18,.51)+.176,g.rng.choice(SHALE),moss=.63)
            plant(g,q+Y*.196,rand(.73,1.31))
    g=Part('Gully',folder='OldRoad')
    base=sample(164,-132)-.38
    for i in range(8):
        p=at(165.81+(.74*i-1.23),-129.21-.7*(.74*i-1.23),-.236)
        r=min(.771,sample(p.x,p.z,'distance')-.29)
        if r>.29:block(g,p,r*1.84,r*1.43,r*1.65,g.rng.choice(SHALE),moss=.68)
    for i in range(10):
        t=i*.285-.44
        p=P(164+3.18*cos(t),base,-132-3.18*sin(t))
        block(g,p,rand(1.53,1.86),1.354,rand(.92,1.89),g.rng.choice(BLUES),moss=.47,splinters=2)
        block(g,p.lerp(P(164,base,-132),.19),.84,.629,rand(.62,.94),g.rng.choice(SHALE),moss=.76)
    p=at(166.58,-130.41,-.203)
    tip=p+P(.07,.894,.04)
    g.rod(p,tip,.324,'Teak','754437',8,.209)
    g.rod(tip,tip+Y*.017,.186,'Cut','c89c66',8)
    for i in range(9):
        v=ring(tau*i/9)
        a=tip+v*.159
        g.rod(a-Y*.134,a+Y*rand(.093,.329)-v*.08,.071,'Cut','bc8557',5,.012)
        g.rod(p+Y*.309,p+v*.656,.108,'Teak','734430',6,.038)
        plant(g,p+v*.449+Y*.211)

reset('--gray' in sys.argv)
tagged('HerbTrailLow',151.64,-120.22)
tagged('HerbTrailHigh',170.5,-138.6)
ravine()
publish('yunxiu_waymarks',P(163,22,-141.1),22.,.41)

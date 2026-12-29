"""The broken north span is framed by an open bronze lunar instrument."""
from paifang import *
from reedbank import rushes
from levels import sample

def celestial():
    center=P(201.,33.01,-164.48)
    g=Part('Cliff_Dial',folder='08 · 悬霞石')
    def at(a,r,depth=0.):
        return center+P(cos(a)*r,sin(a)*r,depth)
    def arc(r,h,d,tone,depth=0.,count=72,material='Bronze'):
        for i in range(count):
            a=tau*i/count;b=tau*(i+1)/count
            g.beam(at(a,r,depth),at(b,r,depth),h,d,material,tone,Z)
    # Dark ceramic core, a recessed band of bronze and two gilt bead mouldings.
    arc(1.407,.195,.227,'224751',material='Porcelain')
    for rad in [1.306,1.505]:
        arc(rad,.218,.031,BRASS)
        arc(rad,.033,.024,'f7ce77',.113)
        arc(rad,.029,.028,GOLD,-.112)
    arc(1.451,.045,.019,'6b997c',.096)
    arc(1.34,.042,.015,'4c8c86',.10)
    for i in range(72):
        theta=i*tau/72
        prominent=i%6==0
        p=at(theta,1.361,.126)
        q=at(theta,1.474 if prominent else 1.429,.126)
        g.beam(p,q,.037,.048 if prominent else .019,'Bronze',CREAM if prominent else GOLD,Z)
        if i%6==3:
            p=at(theta,1.414,.133)
            disk(g,p,.047,'edad5e',n=6)
            disk(g,p+Z*.023,.024,'b83223','Lacquer',n=5)
        if prominent:
            a=at(theta,1.412,.156)
            disk(g,a,.104,BRASS,n=8)
            disk(g,a+Z*.019,.082,'893128','Lacquer',n=8)
            disk(g,a+Z*.038,.036,'ffc379','SilkLamp',n=4)
            g.rod(at(theta,1.486),at(theta,1.596 if i%18 else 1.682),
                  .081,'Bronze',GOLD,5,.011)
        for k in [-1,1] if i in [0,18,36,54]else []:
            outer=at(theta+k*.163,1.517)
            middle=at(theta+k*.121,1.617)
            g.beam(outer,middle,.051,.038,'Bronze',BRASS,Z)
            g.beam(middle,at(theta,1.569),.034,.031,'Bronze',GOLD,Z)
    # Crescent suspended below the meridian, with a real open centre.
    a=center+P(0,1.117,.059)
    g.rod(a+Y*.314,a+Y*.177,.019,'Bronze',GOLD,5)
    disk(g,a,.186,GOLD,n=24)
    disk(g,a+P(.038,.024,.018),.141,JADE,'Porcelain',20)
    coin(g,a+P(.047,.031,.039),.085,CREAM,2)
    for s in [-1,1]:
        p=P(201.+s*1.47,31.08,-164.48)
        g.lathe(p,[(-.536,.461),(.096,.435),(.179,.419),(.249,.326),(.698,.294),
               (.787,.331),(.949,.343),(1.033,.279)],'Slab',
               [INK,'b3a99b','898383',GRANITE,'9a9383',INK,GOLD],8)
        g.lathe(p,[(.742,.345),(.791,.378),(.912,.373),(.948,.343)],'Porcelain',[GOLD,VERDIGRIS,JADE],8)
        g.rod(p+Y*.973,p+Y*2.611,.142,'Lacquer',VERDIGRIS,8,.127,turn=pi/8)
        for h in [1.02,1.093,1.739,2.063,2.369,2.577]:
            g.rod(p+Y*h,p+Y*(h+.043),.167,'Bronze',GOLD,8,turn=pi/8)
        finial(g,p+Y*2.619,1.28,GOLD)
        g.beam(p+Y*2.467,p+P(s*1.031,2.497,0),.119,.134,'Lacquer',VERDIGRIS)
        g.beam(p+Y*2.536,p+P(s*1.103,2.573,0),.041,.148,'Bronze',GOLD)
        for j in range(4):
            t=j/4;u=t+.25
            def curve(t):return p+P(s*(.068+.754*t**1.91),1.27+1.243*t,0)
            g.beam(curve(t),curve(u),.11,.096,'Lacquer',JADE)
            g.beam(curve(t)+Z*.054,curve(u)+Z*.054,.032,.019,'Bronze',BRASS,Z)
        bell(g,p+P(s*.956,2.438,0),1.683,WINE)
        lantern(g,p+P(0,.613,.367),.758,'ffbe64',True)
        g.plank(p+P(0,.414,.314),(.269,.054,.413),'Lacquer',DEEP)
        for k in [1,-1]:
            v=p+P(k*.191,.418,.231)
            g.beam(v,v+Y*.331,.044,.038,'Bronze',GOLD)
            disk(g,v+Y*.204,.058,'d5a45f',n=8)
        for j in range(3):
            x=p.x+s*(j*.231+.409);z=p.z-.124*j
            level=sample(x,z)
            g.stone(P(x,level-.056,z),.731,.46,.688,'Fieldstone','938b7e',.221,.38)
            if j==2:rushes(g,P(x,level+.124,z),.644,1.066)
    # The lip stops shy of the measured endpoint and leaves the view clear.
    for i in range(7):
        x=201+(i-3)*.377
        g.plank(P(x,31.101,-164.796),(.366,.132,.32),'Slab','858384')
        g.plank(P(x,31.172,-164.76),(.24,.016,.061),'Bronze',BRASS)

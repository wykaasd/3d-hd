"""Qingxi's cambered footbridge, waterwheel, steps and rope landing."""
from pavilions import *

def moon_bridge():
    # Each board follows the original quadratic foot height, including both
    # zero-height ends. Runners have the same camber as the deck. No proxy ramp.
    g=Part('Creek_MoonBridge',folder='02 · 溪桥')
    def path(x,t,z):
        return P(x,slope(x)+t,3+z)
    count=31
    for i in range(count):
        x0=.25+6.5*i/count;x1=.25+6.5*(i+1)/count
        a,b=path(x0,.001,0),path(x1,.001,0)
        length=2.051+g.rng.uniform(-.036,.025)
        g.beam(a-Y*.114-X*.006,b-Y*.114+X*.006,.029,length-.042,'Teak',DEEP)
        g.beam(a-Y*.051,b-Y*.051,.102,length,'Teak',g.rng.choice(['aa7052','af7454','a16a4e','8b5944','ac714a']))
        for sign in [-1,1]:
            q=path((x0+x1)*.5,.003,.677*sign)
            g.rod(q,q+Y*.011,.026,'Bronze','563d37',6)
            if i%2==1:
                # Exposed sleepers cross the load bearing stringers.
                t=path((x0+x1)*.5,-.156,1.115*sign)
                g.beam(t-Z*sign*.55,t,.115,.127,'Teak',WALNUT)
                g.beam(t,t+Z*sign*.033,.081,.082,'Lacquer',CLAY)
    for z in [-.847,-.39,.39,.847]:
        for i in range(14):
            x0=.25+6.5*i/14;x1=.25+6.5*(i+1)/14
            a,b=path(x0,-.26,z),path(x1,-.26,z)
            g.beam(a-X*.013,b+X*.013,.244,.19,'Teak',WALNUT)
            for h in (-.11,.109):
                if abs(z)>.5:g.beam(a+Y*h,b+Y*h,.038,.215,'Lacquer','aa5435')
    for sign in [-1,1]:
        # Ruby lacquer outside, pale blackwood in the hand and gilded lotuses.
        z=.921*sign
        for i in range(9):
            t=i/8;x=.25+6.5*t;p=path(x,-.08,z)
            cap=i in (0,8);r=.099 if cap else .066
            h=.951 if cap else .827
            g.plank(p+Y*h*.5,(r*2,h,r*2),'Lacquer',WINE if cap else CINNABAR)
            for f,c in [(.169,DEEP),(h-.086,DEEP),(h-.05,GOLD)]:
                g.plank(p+Y*f,(r*2.33,.045,r*2.33),'Bronze',c)
            g.plank(p+Y*h,(r*2.67,.051,r*2.67),'Lacquer',DEEP)
            finial(g,p+Y*(h+.006),.82 if cap else .573,GOLD if cap else BRASS)
            if i==8:continue
            u=x+6.5/8;q=path(u,-.08,z)
            for level,w,d,tex,col in ((.195,.089,.106,'Lacquer',WINE),(.653,.091,.112,'Lacquer',CINNABAR),(.705,.055,.13,'Teak',WALNUT)):
                g.beam(p+Y*level,q+Y*level,w,d,tex,col)
            for t in [.263,.5,.737]:
                r=p.lerp(q,t)
                g.beam(r+Y*.227,r+Y*.64,.045,.052,'Lacquer',CEDAR)
            m=p.lerp(q,.5)+Y*.428
            for a in [-1,1]:
                for b in [-1,1]:
                    g.beam(m+X*a*.171,m+Y*b*.182,.036,.048,'Lacquer','b35e39')
        # The four ledges sit under the bridge, no pier through the clear span.
        for side in [-1,1]:
            p=P(3.5+side*3.16,-.66,3+sign*.862)
            for j in range(3):
                g.stone(p+P(side*j*.071,j*.226,0),.81-j*.105,.236,.719-j*.082,'Fieldstone',g.rng.choice([GRANITE,SLATE,'80736d']),.109)
            g.beam(p-X*.088*side,p-X*1.225*side+Y*.771,.162,.175,'Teak',WALNUT)
            g.beam(p+X*side*.23,p-X*.094*side+Y*.475,.113,.139,'Teak',OAK)
    # Bracket lanterns are on the north railing. No post on the playable curb.
    g=Part('Creek_BridgeLights',folder='02 · 溪桥')
    for sign in [-1,1]:
        p=P(3.5+sign*3.232,.83,2.068)
        g.rod(p,p+Y*.744,.055,'Lacquer',DEEP,8)
        g.beam(p+Y*.677+X*.048*sign,p+Y*.726-X*.369*sign,.071,.072,'Lacquer',CEDAR)
        g.beam(p+Y*.423,p+Y*.709-X*.214*sign,.04,.05,'Lacquer',OAK)
        hanging(g,p+Y*.708-X*.293*sign,.289,.631,'ffb13c',True)

def water_mill(data):
    x,z,y=data['mill'];axis=P(x,y,z)
    g=Part('Creek_MillFrame',axis,folder='03 · 水碓')
    for sign in (-1,1):
        u=Z*sign*.553
        g.stone(u-Y*1.67,1.008,.517,.51,'Fieldstone',SLATE)
        for d in (-1,1):
            a=u+X*d*.397-Y*1.411;b=u+X*d*.144+Y*.137
            g.beam(a,b,.174,.159,'Teak',WALNUT)
            g.beam(a+Y*.565,u+Y*.024,.111,.116,'Teak',OAK)
        g.beam(u-X*.391-Y*.137,u+X*.391-Y*.137,.151,.201,'Teak',OAK)
        g.plank(u+Y*.013,(.434,.256,.231),'Teak',CEDAR)
        for d in [-1,1]:
            g.plank(u+Y*.123+X*d*.168,(.039,.167,.246),'Bronze',BRASS)
    g.rod(-Z*.861,Z*.793,.109,'Teak',OAK,12)
    g.rod(Z*.769,Z*.817,.122,'Bronze',BRASS,10,.093)
    g.rod(Z*.82,Z*.865,.051,'Bronze',DEEP,6)
    # A segmented, pegged double ring with scoops between opposing rims.
    g=Part('Creek_Scoops',axis,folder='03 · 水碓')
    def rim(a):
        return X*cos(a)+Y*sin(a)
    for d in (-1,1):
        k=Z*d
        g.rod(O,k*.344,.256,'Teak',CEDAR,12,.197)
        g.rod(k*.301,k*.36,.208,'Bronze',BRASS,12,.185)
        for i in range(20):
            t=i*tau/20;u=t+tau/20
            a,b=rim(t),rim(u)
            m=k*.297
            for r in (1.144,1.294):
                g.beam(m+a*r,m+b*r,.069,.077,'Teak',OAK if i%3 else CEDAR,Z)
            g.beam(m+a*.104,m+a*1.351,.057,.057,'Teak',CEDAR if i%2 else OAK,Z)
            g.rod(m+a*1.162,m+a*1.162+k*.061,.028,'Bronze',GOLD,6)
            if i%2==0:
                g.beam(m+(a+b)*.639,m+(a+b)*.66,.073,.119,'Lacquer',VERDIGRIS,Z)
    for i in range(20):
        t=i*tau/20;u=t+tau/20
        a,b=rim(t),rim(u)
        m=(a+b)*.5
        g.beam(a*1.251-Z*.36,a*1.251+Z*.36,.247,.066,'Teak',g.rng.choice([OAK,CEDAR,'ac6e49']),a)
        g.beam(m*1.143-Z*.305,m*1.143+Z*.305,.056,.396,'Teak',WALNUT,m.normalized())
        if i%2==0:
            # Bamboo cups are tilted to empty at the top of the turn.
            q=a*1.329
            g.rod(q-Z*.286,q+Z*.302,.096,'Reed','d6a635',8,.089)
            g.rod(q+Z*.301,q+Z*.312,.066,'Teak',WALNUT,8)
            for d in (-1,1):
                g.rod(q+Z*d*.163,q+Z*d*.206,.109,'Woven','735131',8)

def landing(data):
    g=Part('Creek_Landing',folder='03 · 水碓')
    x,Xend,z,Zend,y=(data[k] for k in ('x','X','z','Z','y'))
    center=P((x+Xend)*.5,y,(z+Zend)*.5)
    w=Xend-x;d=Zend-z
    g.plank(center-Y*.102,(w,.031,d-.04),'Teak',DEEP)
    for j in range(13):
        g.plank(center+P(w*((j+.5)/13-.5),-.045,0),(w/13-.004,.09,d),'Teak',g.rng.choice([OAK,'ac7a55',CEDAR,'a37058']),grain=Z)
    for sign in (-1,1):
        g.plank(center+P(0,-.139,sign*.677),(w,.161,.157),'Teak',WALNUT)
        anchors=[P(xx,y,center.z+sign*.783) for xx in ([.86,1.802,2.766] if sign==1 else [.375,1.559,2.766])]
        for q in anchors:
            g.rod(q-Y*.961,q+Y*.552,.082,'Teak',CEDAR,9,.074)
            g.rod(q+Y*.542,q+Y*.568,.086,'Cut',FLAX,9)
            for h in (.387,.413,.439):
                g.rod(q+Y*h,q+Y*(h+.032),.093,'Woven','d3a771',9)
        for a,b in zip(anchors,anchors[1:]):
            for j in range(6):
                def cord(t):return a.lerp(b,t)+Y*(.417-.46*t*(1.-t))
                g.beam(cord(j/6),cord((j+1)/6),.032,.032,'Woven','d7b684')
    basket(g,P(2.471,.076,.123),.184,.264)
    # Loop of hemp line and dipper set back from the approach.
    a=P(2.415,.076,1.139)
    for r in [.13,.168,.208]:
        for i in range(12):
            g.beam(a+ring(i*pi/6)*r,a+ring((i+1)*pi/6)*r,.034,.039,'Woven',FLAX)
    g.beam(a-X*.462+Y*.059,a+X*.122+Y*.117,.051,.043,'Teak',CEDAR)
    g.rod(a-X*.481+Y*.041,a-X*.481+Y*.116,.088,'Reed',OAK,9,.119)
def well(data):
    p=P(data['well'][0],0.,data['well'][1])
    g=Part('East_Spring',p,folder='04 · 井巷')
    for j in range(4):
        for i in range(12):
            a=(i+(j%2)*.5)*tau/12
            g.plank(ring(a)*.602+Y*(.088+j*.167),(.218,.164,.316),'Fieldstone',g.rng.choice([GRANITE,'9d9386','b7a697']),basis(a))
    g.rod(Y*.43,Y*.436,.544,'Porcelain','294a59',18)
    g.rod(Y*.657,Y*.711,.758,'Slab','b9a993',14)
    g.rod(Y*.713,Y*.719,.494,'Porcelain','213b44',14)
    for s in (-1,1):
        post(g,P(.756*s,0,0),2.118,.092,CEDAR,GRANITE)
        bracket(g,P(.764*s,2.029,0),.69)
    g.beam(P(-.923,2.194,0),P(.923,2.194,0),.147,.153,'Teak',WALNUT)
    roof(g,O,2.294,1.74,2.217,.448,'586274',WALNUT,.22,.112,.17,1,False,False)
    g.rod(P(-.904,1.545,0),P(1.018,1.545,0),.064,'Teak',OAK,10)
    for j in range(8):
        q=P(-.154+j*.042,1.545,0)
        g.rod(q,q+X*.039,.098,'Woven','d9b06c',10)
    g.beam(P(.109,1.546,.105),P(.109,1.094,.099),.026,.023,'Woven',FLAX)
    g.plank(P(1.033,1.665,0),(.056,.303,.073),'Teak',CEDAR)
    g.rod(P(1.029,1.803,0),P(1.217,1.803,0),.043,'Teak',OAK,8)
    basket(g,P(.1,.776,.109),.171,.319,'c18752')
    hanging(g,P(-.77,2.214,.623),.381,.667,'ff9941',True)
def washing(data):
    g=Part('West_Indigo',P(data['rack'][0],0.,data['rack'][1]),folder='04 · 井巷')
    for s in (-1,1):
        g.rod(P(s*.983,0.,0.),P(s*.944,1.918,.018),.059,'Teak',CEDAR,8)
        g.stone(P(s*.981,.084,0.),.278,.216,.283,'Slab',GRANITE)
    g.beam(P(-1.163,1.796,0.),P(1.166,1.799,.016),.06,.059,'Teak',OAK)
    for j,c in enumerate(['476f7a','f2dfaf','ad5140','4e5d78']):
        x=-.69+j*.454;end=[.855,1.137,.593,.741][j]
        def p(u,t):return P(x+(u-.5)*.431+.057*t*t,1.836-t*end+.031*sin(u*5.+2)*t,.034+.024*cos(u*15.3)+.091*t*t)
        for k in range(5):
            for t,b,mat,col in [(0,.823,'Silk',c),(.823,.956,'Lozenge',CREAM),(.956,1,'Silk',c)]:
                g.face([p(k/5,t),p((k+1)/5,t),p((k+1)/5,b),p(k/5,b)],mat,col,Z)
        for s in (-1,1):
            g.plank(P(x+.144*s,1.819,.047),(.051,.128,.044),'Teak',FLAX)

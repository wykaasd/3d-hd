"""The miller's house. Preserve the doorway, cooking stove and sewing corner."""
from pavilions import *

def cottage(data):
    # Floors stop at the same three 85 mm risers as hero.gd.
    g=Part('Home_Platform',folder='01 · 青溪人家')
    g.plank(P(-4,.08,-1.55),(5.83,.356,4.82),'Ashlar','96877a')
    for i in range(20):
        p=P(-4,.299,-3.96+.1205+i*.241)
        g.plank(p,(5.82,.082,.237),'Teak',g.rng.choice([OAK,'aa7154',CEDAR,'8e594a']),grain=X)
    for i in range(3):
        h=.255-i*.085
        c=P(-4,h*.5,.985+.25*i)
        g.plank(c,(2.64,h,.25),'Shale','a19a8b')
        for j in range(3):
            g.stone(c+P((j-1)*.88,h*.5-.008,0),.89,.034,.262,'Slab',g.rng.choice(['aaa594','a6a5a0','969389']),.034)
    for d in (-1,1):
        for j in range(3):
            g.stone(P(-4+d*1.399,.127-j*.044,.97+.25*j),.181,.334-j*.083,.25,'Fieldstone',GRANITE,.049)
        g.plank(P(-4+d*2.087,.287,.863),(1.54,.093,.095),'Teak',WALNUT)
    g.plank(P(-4,.29,.856),(2.66,.088,.06),'Teak',CEDAR)
    # Mortised columns, plaster panels and wainscot; a low shelf at the rear.
    g=Part('Home_Walls',folder='01 · 青溪人家')
    for s in (-1,1):
        x=-4+s*2.834
        g.plank(P(x,1.421,-2.),(.128,2.164,3.88),'Chalk',LIME)
        for h in (.43,.94,2.32,2.5):
            g.plank(P(x,h,-2.),(.188,.113,3.94),'Teak',CEDAR)
        for j in range(18):
            g.plank(P(x,.683,-3.81+j*.211),(.158,.442,.205),'Teak',g.rng.choice([CEDAR,WALNUT,OAK]))
        for z in (-3.9,-2.08,-.072):
            g.plank(P(x,1.446,z),(.206,2.253,.201),'Teak',WALNUT)
    g.plank(P(-4,1.446,-3.891),(5.68,2.214,.111),'Chalk','f1d9ae')
    for x in [-6.754,-5.406,-4.838,-3.242,-2.648,-1.246]:
        g.plank(P(x,1.446,-3.88),(.142,2.245,.231),'Teak',CEDAR)
    for h in [.425,.79,2.302,2.497]:
        g.plank(P(-4,h,-3.87),(5.853,.112,.206),'Teak',WALNUT)
    for i,x in enumerate((-5.994,-2.035)):
        window(g,P(x,1.643,-3.731),1.091,1.08,1-i,WALNUT,'ffdc98')
    # Hanging ink scroll. Paper, mount, cords and wooden rollers are separate.
    g.plank(P(-4,1.567,-3.802),(.693,1.212,.045),'Lozenge',JADE)
    g.plank(P(-4,1.564,-3.771),(.55,1.019,.036),'Silk','f5dab3')
    for s in (-1,1):
        p=P(-4,1.567+.6*s,-3.76)
        g.rod(p-X*.41,p+X*.41,.044,'Teak',WALNUT)
    for i in range(12):
        q=i*tau/12
        g.beam(P(-4+.186*cos(q),1.608+.186*sin(q),-3.747),P(-4+.186*cos(q+tau/12),1.608+.186*sin(q+tau/12),-3.747),.026,.014,'Silk','b06447',Z)
    g.plank(P(-3.822,1.148,-3.737),(.084,.097,.018),'Lacquer',CINNABAR)
    # Split the high street screen at the door; this entire unit comes away
    # inside. Keep the central 1.32 metres clear even with both doors folded.
    g=Part('Home_Screen',folder='01 · 青溪人家')
    for s in (-1,1):
        mid=-4+s*1.818
        g.plank(P(mid,1.423,-.052),(2.054,2.164,.171),'Chalk','eed6b4')
        g.plank(P(mid,.678,.036),(2.022,.686,.127),'Teak',CEDAR)
        for j in range(9):
            g.plank(P(mid-.896+j*.224,.686,.109),(.036,.633,.035),'Teak',WALNUT)
        for x in [-4+s*.766,-4+s*2.79]:
            g.plank(P(x,1.429,-.059),(.152,2.2,.242),'Lacquer',WALNUT)
        for y in (.476,1.023,2.187,2.453):
            g.plank(P(mid,y,.031),(2.08,.126,.19),'Lacquer',WALNUT)
        window(g,P(mid+s*.039,1.581,.125),1.326,.875,0,DEEP,'ffbe67')
        # Half-open door leaves, brass nails and two elongated diamond panels.
        a=-.815*s
        u,_,v=basis(a)
        p=P(-4+.847*s,1.237,-.097)-v*.305+u*.163*s
        g.plank(p,(.432,1.812,.079),'Teak',CEDAR,basis(a),Y)
        for t in (-1,1):
            g.plank(p+u*t*.175+v*.04,(.052,1.86,.045),'Lacquer',WALNUT,basis(a))
        for t in (-.728,-.139,.638):
            g.plank(p+Y*t+v*.049,(.452,.066,.052),'Teak',WALNUT,basis(a))
            for d in (-1,1):
                q=p+v*.081+u*.121*d+Y*t
                g.rod(q,q+v*.021,.018,'Bronze',GOLD,6)
        g.plank(P(-4+1.304*s,2.245,.097),(1.066,.128,.132),'Lacquer',JADE)
    g.plank(P(-4,2.406,-.023),(5.901,.224,.246),'Teak',WALNUT)
    for i in range(9):
        g.plank(P(-4+(i-4)*.159,2.237,-.091),(.063,.145,.108),'Teak',OAK)
    g.plank(P(-4,2.152,-.039),(1.566,.112,.158),'Teak',CEDAR)
    g.plank(P(-4,.368,.021),(1.5,.053,.18),'Teak',WALNUT)
    # Exterior posts belong to the porch; they do not vanish with the tiles.
    g=Part('Home_Veranda',folder='01 · 青溪人家')
    for s in (-1,1):
        p=P(-4+s*2.657,.34,.56)
        post(g,p,2.304,.124,WALNUT,MORTAR)
        for sign in (-1,1):
            q=p+P(sign*.104,1.25,.122)
            g.beam(q-Y*.461,q+Y*.509,.025,.031,'Bronze',BRASS)
        g.plank(p+P(0,1.29,.139),(.189,1.137,.019),'Lacquer','982d25')
        for j in range(6):
            q=p+P(0,.87+j*.16,.154)
            g.plank(q,(.056,.062,.012),'Bronze',GOLD,basis(0))
        jar(g,P(-4+s*2.183,.346,.465),.173,.421,'764335' if s<0 else '396566')
        for j in range(4):
            q=P(-4+s*2.181,.72,.468)
            g.beam(q,q+P(-.113+j*.078,.234-.017*(j%2),j*.026),.014,.012,'Teak','a38146')
    g=Part('Home_Eaves',folder='01 · 青溪人家')
    g.plank(P(-4,2.672,.552),(5.98,.217,.241),'Teak',WALNUT)
    g.plank(P(-4,2.59,.693),(5.813,.055,.07),'Lacquer',JADE)
    g.plank(P(-4,2.693,.68),(5.718,.023,.062),'Bronze',BRASS)
    for s in (-1,1):
        q=P(-4+s*2.66,2.506,.568)
        bracket(g,q,.969)
        g.beam(q-Y*.472,q-X*s*.593,.096,.124,'Teak',CEDAR)
        g.beam(q-Y*.261,q-X*s*.358+Y*.039,.071,.132,'Lacquer',JADE)
        hanging(g,P(-4+s*2.063,2.597,.6),.477,1.05,'ff6a27')
        # Small hanging brass wind chimes, a different length on each corner.
        bell=q+X*s*.471+Y*.36+Z*.349
        g.rod(bell,bell-Y*.402,.014,'Silk',WALNUT,5)
        g.lathe(bell-Y*.547,[(0,.118),(.036,.113),(.094,.079),(.145,.048)],'Bronze',BRASS,8)
        g.beam(bell-Y*.53,bell-Y*.824,.024,.014,'Silk',FLAX)
        g.plank(bell-Y*.799,(.079,.181,.017),'Silk',JADE if s<0 else CINNABAR)
    gable(g,P(-4,0,-1.96),5.68,3.88,2.47,4.21,LIME,WALNUT)
    # A slender repeated fan rail under the front, grouped in three bays.
    for j in range(13):
        q=P(-4+(j-6)*.324,2.526,.595)
        for s in (-1,1):
            g.beam(q-X*s*.101,q+Y*.117,.033,.032,'Lacquer',OAK)
    g=Part('Home_Roof',folder='01 · 青溪人家')
    roof(g,P(-4,0,-1.988),6.926,6.056,2.985,1.203,'516478',CEDAR,.544,.113,.213,2)
    flue(g,P(*data['flue']),3.259,.431)
    # Small projecting saddle over the porch; its tile courses break against
    # the main slope rather than floating on a billboard.
    roof(g,P(-4,0,.392),2.47,2.033,2.889,.552,'466479',WALNUT,.234,.045,.178,1,False,False)
    for s in (-1,1):
        p=P(-4+s*1.051,2.675,.706)
        g.beam(p,p+P(.044*s,.083,.516),.099,.094,'Teak',CEDAR)
        g.beam(p-Y*.211,p+P(.037*s,.064,.407),.086,.079,'Lacquer',JADE)
    # Carved cloud-ring ornament on the ridge over the door.
    g.rod(P(-4,2.877,1.318),P(-4,2.877,1.434),.161,'Bronze',BRASS,12)
    g.rod(P(-4,2.877,1.439),P(-4,2.877,1.461),.108,'Porcelain',VERDIGRIS,8)
    g.rod(P(-4,2.877,1.462),P(-4,2.877,1.49),.047,'Bronze',GOLD,4)

def hearth():
    g=Part('Home_Furnishings',folder='01 · 青溪人家')
    # Bed, blue stitched cover, pillow, shelf and clay stove.
    p=P(-5.932,.341,-2.635)
    g.plank(p+Y*.211,(1.465,.37,2.095),'Teak',DEEP)
    for x in [-.707,.707]:
        for z in [-1.025,1.025]:
            g.plank(p+P(x,.313,z),(.128,.626,.126),'Teak',CEDAR)
        g.plank(p+P(x,.523,-.052),(.076,.072,1.986),'Teak',CEDAR)
    g.plank(p+Y*.468,(1.361,.16,2.013),'Woven','e1bc8f')
    g.plank(p+Y*.58+Z*.262,(1.378,.124,1.361),'Lozenge','376585')
    for x in (-.599,.599):
        g.plank(p+P(x,.649,.262),(.037,.015,1.371),'Silk','dfac76')
    g.plank(p+P(0,.598,-.689),(.969,.148,.352),'Silk','ebcb9b')
    g.plank(p+P(0,.651,-.306),(1.387,.073,.148),'Woven','94b3bb')
    for i in (0,1):
        q=P(-4.024,.528+i*.327,-3.525)
        g.plank(q,(1.057,.333,.433),'Teak',WALNUT)
        for d in (-1,1):
            g.plank(q+P(d*.257,0,.234),(.472,.246,.057),'Lacquer',OAK)
            g.rod(q+P(d*.257,0,.264),q+P(d*.257,0,.319),.036,'Bronze',GOLD,8)
    for i in range(3):
        g.plank(P(-4.19,1.047+i*.05,-3.532),(.434,.048,.261),'Silk',[JADE,LIME,SLATE][i],basis(.28-i*.13))
    jar(g,P(-3.716,1.021,-3.472),.093,.198,'81a092')
    g.plank(P(-1.945,.618,-2.95),(1.374,.56,1.371),'Ashlar','c5a482')
    g.plank(P(-1.945,.912,-2.95),(1.431,.076,1.429),'Slab','8b8177')
    g.plank(P(-2.642,.565,-3.154),(.017,.266,.412),'Bronze',DEEP)
    for i in range(4):
        q=P(-2.674,.446,-3.325+i*.109)
        g.rod(q,q+Y*(.128+.113*sin(i*4.2)),.061,'SilkLamp','ff6425',5,.028)
    g.rod(P(-1.882,.951,-3.215),P(-1.882,1.073,-3.215),.227,'Bronze',INK,16,.336)
    g.rod(P(-1.882,1.073,-3.215),P(-1.882,1.142,-3.215),.323,'Teak',OAK,16,.09)
    g.rod(P(-1.882,1.141,-3.215),P(-1.882,1.198,-3.215),.047,'Bronze',DEEP,8,.059)
    for i in range(2):
        q=P(-1.372,1.361+i*.525,-1.254)
        g.plank(q,(.367,.074,1.763),'Teak',CEDAR)
        for j in range(4):
            jar(g,q+P(-.034,.038,-.643+j*.439),.119,.249+.053*((i+j)%3),['759c9a','d8d4b8','965942','74473a'][(j-i)%4])
    hanging(g,P(-3.091,2.48,-3.316),.644,.81,'ffbb52',True)
    basket(g,P(-6.283,.345,-.778),.224,.341,FLAX,True)
    # Tea table stands inside the unwalkable left corner, off the doorway.
    g.plank(P(-6.303,.825,-1.191),(.618,.087,.545),'Teak',CEDAR)
    for a in (-1,1):
        for b in (-1,1):
            g.plank(P(-6.303+.218*a,.57,-1.191+.19*b),(.077,.473,.067),'Teak',WALNUT)
    jar(g,P(-6.337,.88,-1.193),.117,.184,'7b978e')

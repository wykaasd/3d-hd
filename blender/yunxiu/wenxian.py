"""Wenxian. Seven different octagonal storeys around a central king post."""
from paifang import *

tangent=sin(pi/8)/cos(pi/8)
CRIMSON='9a392e'
PINE='37575d'

def band(g,y,rise,apothem,mat,hue,end=None):
    g.rod(Y*y,Y*(y+rise),apothem/cos(pi/8),mat,hue,8,
          (end if end!=None else apothem)/cos(pi/8),turn=pi/8)

def vault(g,deck,r,level):
    # Collar and eight individual plies. Curves climb from the centre of each
    # overhang to the meeting point with the adjoining hip, sharing one vertex.
    final=level==6
    ledge=r+1.372
    summit=(.19 if final else r-.521)
    rise=3.699 if final else 1.218
    flare=.522 if not final else .77
    shade=['36475c',PINE,'424967'][level%3]
    for k in range(8):
        u,_,v=basis(k*pi/4)
        def q(x,t):
            d=summit+(ledge-summit)*t
            return (v+u*tangent*x)*d+Y*(deck+rise*(1.-t)**1.631+flare*abs(x)**3.79*t**2.84)
        n=14 if level==0 else 9
        for j in range(n):
            x0=2*j/n-1;x1=x0+2/n
            tone=vary(shade,g.rng.uniform(.822,1.189))
            for i in range(5):
                t=i*.2;v1=t+.2
                a,b,c,d=q(x0,t),q(x1,t),q(x1,v1),q(x0,v1)
                g.face([a,b,c,d],'Tile',tone,Y+v*.25,u)
                g.face([p-Y*.152 for p in (a,b,c,d)],'Teak',DEEP,-Y,u)
                if (level==0 and i>1) or (j%2==0 and i==4):
                    g.rod(a+Y*.002,d+Y*.002,.037,'Shale',vary(tone,1.306),5,cap=False)
                if j==0:
                    g.beam(a,d,.144,.141,'Shale',INK)
                    g.beam(a+Y*.081,d+Y*.081,.039,.09,'Bronze',GOLD)
            a=q(x0,1);b=q(x1,1)
            g.beam(a-Y*.088,b-Y*.088,.184,.11,'Lacquer',WINE)
            g.beam(a,b,.049,.131,'Bronze',GOLD)
            if level==0 or j%2==0:
                p=a.lerp(b,.5)
                g.rod(p-Y*.086,p-Y*.086+v*.093,.076,'Tile',GRANITE,7,.062)
                g.beam(p-Y*.193,p-v*1.085-Y*.264,.083,.083,'Teak',CEDAR)
        c=q(-1.,1.)
        spur=c+(v-u*tangent)*.182+Y*.346
        g.beam(c,spur,.147,.097,'Shale',INK)
        finial(g,spur-Y*.042,.941)
        bell(g,c-Y*.117,1.161,JADE if level%2 else WINE)
        # Octagonal lattice carry beam and short lookouts.
        c=Y*(deck-.364)+v*(r+.469)
        g.plank(c,((r+.47)*tangent*2.,.226,.292),'Lacquer',JADE,(u,Y,v))
        g.plank(c+v*.145,((r+.594)*tangent*2.,.05,.064),'Bronze',GOLD,(u,Y,v))
        for side in [-1,1]:
            x=side*(r+.031)*tangent*.676
            g.beam(c+u*x-Y*.387-v*.46,c+u*x+Y*.187+v*.347,.178,.158,'Teak',CRIMSON)

def entry(g,c,u,v,d,big=False):
    for j in [-1,1]:
        p=c+u*j*d*.234
        g.plank(p,(d*.457,2.513,.127),'Teak',WINE,(u,Y,v))
        for k in range(4):
            tile=p+u*(k-1.5)*d*.107
            g.plank(tile+v*.078,(d*.095,2.337,.047),'Lacquer',vary(CRIMSON,g.rng.uniform(.674,.86)),(u,Y,v))
            for t in (-1,1):
                disk(g,tile+Y*.747*t+v*.113,.032,GOLD,n=6,axis=v)
        for h in [-1.13,-.744,.744,1.165]:
            g.plank(p+v*.113+Y*h,(d*.458,.074,.066),'Bronze',BRASS,(u,Y,v))
        latch=c+u*j*.183+v*.173
        disk(g,latch,.122,GOLD,n=10,axis=v)
        disk(g,latch+v*.025,.076,EBONY,n=10,axis=v)
        g.plank(c+u*j*d*.5,(.13,2.743,.342),'Lacquer',WALNUT,(u,Y,v))
    g.plank(c+Y*1.321,(d+.222,.172,.29),'Lacquer',VERDIGRIS,(u,Y,v))
    if big:
        for s in [-1,1]:
            p=P(s*1.192,.647,5.747)
            g.plank(p+Y*.109,(.506,.22,.51),'Slab',MORTAR)
            g.lathe(p,[(.211,.252),(.322,.217),(.432,.16),(.758,.13),(.827,.19),(.931,.272)],'Slab',
                [GRANITE,'9c938b','7e7c82',MORTAR,'a6a195'],8)
            lantern(g,p+Y*1.127,.843,'ffb750',True,False)
            g.rod(p+Y*1.291,p+Y*1.438,.29,'Shale',SLATE,8,.119)
            finial(g,p+Y*1.419,1.)
def floor_face(g,k,y,deck,r,level):
    u,_,v=basis(k*pi/4)
    axes=(u,Y,v)
    w=r*tangent*2
    # Door threshold on the front axis under the original sign socket.
    foot=Y*y+v*r
    post_at=foot-u*(w*.5)
    g.rod(post_at,post_at+Y*(deck-y-.231),.158 if level else .225,'Lacquer',CRIMSON,10)
    for a in [y+.186,deck-.724]:
        g.rod(post_at+Y*(a-y),post_at+Y*(a-y+.08),.178 if level else .252,'Bronze',GOLD,10)
    if level==0:bracket(g,post_at+Y*(deck-y-.336),1.32,WINE)
    h=deck-y-.876
    c=foot+Y*(h*.5+.15)
    g.plank(c,(w,h,.167),'Lacquer',WINE,axes)
    if level==0 and k%2==0:
        entry(g,foot+Y*1.314+v*.102,u,v,1.819,k==0)
        ranges=[(-.337,.161),(.337,.161)]
    else:
        ranges=[(-.275,.197),(0,.261),(.275,.197)]
    for dx,size in ranges:
        p=c+u*w*dx+v*.114
        g.plank(p,(w*size,h*.634,.067),'Window',CREAM,axes)
        for d in [-1,1]:
            g.plank(p+u*size*w*.5*d,(.073,h*.713,.149),'Teak',DEEP,axes)
            g.plank(p+Y*h*.321*d,(w*size+.07,.091,.161),'Lacquer',DEEP,axes)
            g.plank(p+Y*h*.206*d+v*.046,(w*size,.043,.047),'Teak',CEDAR,axes)
        bars=3 if level==0 else 2
        for j in range(bars):
            g.plank(p+u*w*size*((j+1)/(bars+1)-.5)+v*.05,(.034,h*.614,.05),'Lacquer',WALNUT,axes)
    g.plank(foot+Y*(deck-y-.69),(w,.186,.368),'Lacquer',CRIMSON,axes)
    if level==0:
        for sign in [-1,1]:
            hanging(g,foot+u*sign*1.467+Y*3.315+v*.752,.758,1.264,'ff8936',True)
        if k==0:
            for x in [-1.066,1.066]:
                g.plank(P(x,3.741,5.296),(.148,.188,1.684),'Lacquer',WINE)
                g.beam(P(x,3.86,4.642),P(x,3.276,5.923),.104,.111,'Teak',WALNUT)
            plaque(g,P(0,3.36,5.993),2.631,.87,DEEP,GOLD)
    else:
        # Real elevated veranda, gold capped corner posts and overlapping rails.
        edge=foot+v*.55
        width=2.*tangent*(r+.55)
        for h0 in [.177,.719]:
            g.plank(edge+Y*h0,(width,.082,.132),'Lacquer',CRIMSON,axes)
        for j in range(7):
            p=edge+u*width*(j/7-.5)
            g.plank(p+Y*.409,(.072,.819 if not j else .715,.09),'Lacquer',WINE,axes)
            if j==0:finial(g,p+Y*.76,.769)
        if k%2==level%2:hanging(g,foot+Y*(deck-y-.345)+v*.729,.679,1.021,'ff9235',True)

def tower(g):
    for y,h,r,tone in [(-.41,.58,6.08,'726d72'),(.169,.162,5.829,'928e8c'),(.33,.159,5.519,'a0978a'),(.486,.166,5.216,MORTAR)]:
        band(g,y,h,r,'Fieldstone',tone)
        band(g,y+h-.049,.051,r+.026,'Slab','b3ada2')
    # Base portal extends to the front steps, still entirely inside the r=6.8 reserve.
    for i in range(4):
        g.plank(P(0,.64-.157*i,5.469+.281*i),(1.989,.163,.314),'Slab','b3aaa2')
    g.rod(O,Y*32.083,.464,'Teak',DEEP,12)
    for level in range(7):
        y=.65 if level==0 else 5.769+(level-1)*4.092
        r=4.528 if not level else 4.136-level*.308
        deck=y+(4.17 if level==0 else 3.213)
        band(g,y-.123,deck-y+.642,r-.07,'Teak',WALNUT)
        if level:
            band(g,y-.302,.218,r+.668,'Lacquer',CRIMSON)
            band(g,y-.096,.121,r+.72,'Teak',CEDAR)
            band(g,y-.029,.059,r+.731,'Bronze',BRASS)
        for k in range(8):floor_face(g,k,y,deck,r,level)
        vault(g,deck,r,level)
    c=Y*33.111
    g.lathe(c,[(0,.49),(.183,.406),(.274,.314),(.351,.384),(.491,.278),(.708,.141),(1.924,.081),
                 (2.184,.157),(2.309,.274),(2.499,.379)],'Bronze',[GOLD,JADE,BRASS,BRASS,GOLD,BRASS],12)
    for i in range(6):
        p=c+Y*(.732+.196*i)
        g.rod(p,p+Y*.091,.435-.035*i,'Bronze',GOLD,12,.299-.029*i)
    for i in range(8):
        e=ring(pi*i/4+pi/8)
        line(g,c+Y*1.832,c+e*3.83-Y*2.88,.641,.021,'Bronze',BRASS)
        g.beam(c+e*.23+Y*2.349,c+e*.59+Y*2.571,.079,.091,'Bronze',BRASS)

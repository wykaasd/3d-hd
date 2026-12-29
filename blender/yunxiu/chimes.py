"""Real metal fittings. All castings sit within the existing footprint."""
from pigments import *
brass='c18949'
gold='edc881'
deep='543c34'
patina='336966'

def pendant(g,p,k=1.):
    # Paired split-bamboo leaf clapper below a six-sided hanging bell.
    a=p-Y*k*.392
    g.rod(a,p,k*.019,'Bronze',deep,5)
    for y,r in [(-.31,.032),(-.14,.046),(-.078,.032)]:
        g.rod(p+Y*y*k,p+Y*(y+.04)*k,r*k,'Bronze',gold,6)
    g.lathe(a,[(k*y,k*r)for y,r in [(-.338,.162),(-.304,.169),(-.251,.124),
              (-.184,.11),(-.077,.083),(-.047,.058),(-.031,.035),(.029,.026)]],
              'Bronze',[gold,brass,deep,patina,brass,gold,gold],6)
    g.rod(a-Y*k*.49,a-Y*k*.236,k*.014,'Bronze',brass,6)
    for s in (-1,1):
        tip=a+k*P(.031*s,-.714,.043*s)
        side=a+k*P(.082*s,-.549,.012*s)
        g.face([a-Y*.418*k,side,tip,a-Y*k*.599],'Bronze',patina,Z)
        g.rod(tip,side,.013*k,'Bronze',gold,4)
    g.rod(a-Y*.456*k,a-Y*.41*k,k*.052,'Bronze',gold,6,.041*k)

def border(g,w,d,y,lift,n):
    # Protruding rafters and burnt clay drip edges. The rise is quartic on
    # the original eave. Do not cut the beam short at the lifted corners.
    for side in (-1,1):
        for i in range(-n,n+1):
            t=.942*i/n
            front=P(t*w,y+lift*t**4,side*d)
            col='775342' if i%3 else '89593e'
            g.beam(front-P(t*.209,.314,side*.49),front-P(0,.257,side*.032),
                   .129,.128,'Teak',col)
            a=front+P(0,-.246,side*-.041)
            g.rod(a,a+Z*.029*side,.057,'Bronze',brass,6)
        for s in (-1,1):
            pendant(g,P(w*.981*s,y+lift*.927-.15,d*.971*side),min(1.4,.623+w*.059))

def furniture(g):
    if g.name=='MountainGate':
        border(g,5.288,2.036,5.248,.724,13)
        border(g,3.902,1.473,6.223,.531,10)
    elif g.name.endswith('Belfry'):
        border(g,2.34,1.95,4.54,.83,6)
    elif g.name=='PalaceEaves':border(g,15.78,6.888,7.484,1.721,36)
    elif g.name=='WestForgeRoof':border(g,7.94,3.88,5.114,.98,18)
    elif g.name.startswith('Incense'):
        border(g,2.61,2.61,4.10,1.16,6)
        for i in range(9):
            axis=ring(tau*i/9)
            g.rod(axis*.67+Y*1.615,axis*.746+Y*1.684,.078,'Bronze',brass,6,.055)
        for s in (-1,1):
            a=P(.739*s,1.18,.014)
            b=P(1.03*s,1.316,.014)
            c=P(.958*s,1.619,.014)
            for p,q in ((a,b),(b,c),(c,a+Y*.304)):
                g.rod(p,q,.066,'Bronze',gold,6)
    elif g.name=='PalaceHall':
        for s in (-1,1):
            p=P(1.541*s,3.462,3.819)
            g.rod(p,p+Z*.128,.26,'Bronze',brass,8,.218)
            g.rod(p+Z*.128,p+Z*.183,.156,'Bronze',deep,8,.147)
            g.rod(p+Z*.183,p+Z*.34,.081,'Bronze',gold,8)
            a=p+Z*.257-Y*.238
            for i in range(14):
                def rim(t):return a+X*.234*sin(t*tau/14)+Y*.234*cos(t*tau/14)
                g.rod(rim(i),rim(i+1),.042,'Bronze',gold,6,cap=False)
    elif g.name=='WestForge':
        for s in (-1,1):
            # Iron strapped bellows, handles, supply of billets and tongs.
            base=P(6.182*s,.569,2.52)
            for y,w,h,d,c in [(.107,.95,.18,.68,'66422b'),(.412,.79,.461,.528,'b78455'),(.646,.891,.081,.61,'9d6743')]:
                g.plank(base+Y*y,(w,h,d),'Teak',c)
            for x in (-.268,.268):
                g.plank(base+Y*.414+X*x,(.076,.612,.551),'Slate','575054')
            g.rod(base+Y*.425-X*.3*s,base+Y*.425-X*1.97*s,.116,'Bronze',deep,7,.057)
            for k in range(4):
                a=base+P(k*.186-.23,.724,-.06)
                g.beam(a-Z*.218,a+Z*.181,.075,.114,'Slate','7e7b7e')
            p=base+P(-.393*s,.721,.054)
            for k in (-1,1):
                g.rod(p+X*k*.092,p+Y*.61-X*k*.072+Z*.11,.021,'Slate','514c50',5)
                g.rod(p+Y*.6-X*k*.072+Z*.11,p+Y*.94-X*k*.097+Z*.17,.038,'Teak','895439',6)
            for j in range(22):
                a=P(3.75*s+g.rng.uniform(-.727,.727),.957,g.rng.uniform(2.715,2.895))
                g.stone(a,g.rng.uniform(.079,.141),g.rng.uniform(.053,.125),.132,
                        'Slate' if j%3 else 'SilkLamp','413846' if j%3 else 'ff6921',a=g.rng.random())

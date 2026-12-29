"""Three-bay pailou on the surveyed column centres. Widths in metres."""
from towncraft import *

PORTALS=[
    ('WestGate',CINNABAR,'3a515c',JADE,'ff8430'),
    ('WestGateRidge',WALNUT,'384965','617874','ffbc4d'),
    ('WestGateEast',WINE,'43556d','31536b','fa702d'),
    ('WestGateSouth',VERDIGRIS,'343951','9f4831','ffa142')]

def bell(g,root,scale=1.,silk=CINNABAR):
    g.rod(root,root-Y*.221*scale,.012*scale,'Bronze',WALNUT,6)
    c=root-Y*.391*scale
    g.lathe(c,[(a*scale,b*scale)for a,b in [(0,.089),(.032,.092),(.08,.063),(.148,.048),(.179,.017)]],
            'Bronze',[GOLD,BRASS,'b68950',GOLD],8)
    g.rod(c-Y*.083*scale,c+Y*.02*scale,.015*scale,'Bronze',GOLD,6)
    g.plank(c-Y*.168*scale,(.071*scale,.204*scale,.032*scale),'Silk',silk,basis(-.3))

def gate(g,i=0):
    _,wood,tiles,detail,glow=PORTALS[i]
    # Lower stone drums, sockets, footing stones and the flared bases of the columns.
    for side in (-1,1):
        for bay in range(2):
            x=side*(2.15+bay*2.04)
            o=X*x
            top=4.86-1.25*bay
            r=.249-.067*bay
            g.plank(o+Y*.093,(.937,.347,.971),'Ashlar','646877',fade=.22)
            g.plank(o+Y*.283,(.904,.077,.936),'Slab','b5aa95',fade=.16)
            g.lathe(o,[(.31,.462),(.405,.423),(.478,.378),(.637,.386),(.71,.397),(.817,.29)],'Slab',
                ['85808a','b5ab96','99918b','b1a389','6f6971'],8)
            g.rod(o+Y*.758,o+Y*(top+.237),r,'Lacquer',wood,12,r*.869)
            for a,b,tone in ((.774,.084,BRASS),(.85,.129,DEEP),(.976,.049,GOLD),(1.094,.019,BRASS),
                    (top-.616,.057,BRASS),(top-.513,.141,DEEP),(top-.377,.046,GOLD)):
                g.rod(o+Y*a,o+Y*(a+b),r*1.071,'Bronze' if tone!=DEEP else 'Lacquer',tone,12)
            bracket(g,o+Y*top,1.42 if not bay else 1.22,wood)
            for direction in (-1,1):
                pt=o+Z*direction*(r+.044)
                if not bay:
                    # Vertical nameboard and gilded key motif, folded silk on the outer bay.
                    g.plank(pt+Y*2.536,(.249,1.998,.086),'Lacquer',DEEP)
                    for d in [-1,1]:
                        g.plank(pt+P(.117*d,2.536,.046*direction),(.024,1.995,.026),'Bronze',BRASS)
                        g.plank(pt+P(0,2.536+.967*d,.046*direction),(.271,.042,.028),'Bronze',GOLD)
                    for j in range(5):
                        t=pt+P(0,1.859+j*.339,.059*direction)
                        g.plank(t,(.091,.092,.017),'Bronze',GOLD,(X*.707+Y*.707,Y*.707-X*.707,Z))
                        disk(g,t+Y*.112,.024,BRASS,n=6)
                else:
                    g.plank(pt+P(0,2.216,0),(.226,1.894,.05),'Silk',detail)
                    for j in [-1,1]:
                        g.plank(pt+P(0,2.24+.808*j,.028*direction),(.238,.045,.014),'Silk',GOLD)
                g.beam(o+Y*(top-.621)+Z*.097*direction,o+Y*(top+.118)+Z*1.026*direction,.106,.153,'Teak',wood)
            g.plank(o+Y*(top+.224),(.276,.157,2.56),'Lacquer',detail)
            for sign in [-1,1]:
                corner_brace(g,o+Y*(top-.99),sign,detail,1.09)
        # Each lower roof stops beneath the higher central eave.
        center=P(side*3.349,0,0)
        for y,h,d,hue in [(3.048,.116,.376,wood),(3.268,.292,.304,detail),(3.451,.069,.327,BRASS),(3.59,.164,.327,wood)]:
            g.plank(center+Y*y,(2.467,h,d),'Lacquer',hue)
        for j in range(3):
            c=center+X*(j-1)*.419
            for direction in [-1,1]:
                disk(g,c+P(0,3.275,.159*direction),.073,GOLD,n=8)
        roof(g,center,3.057,2.608,3.982,.829,tiles,wood,.341,.517,.226,1,finial=False)
        for direction in (-1,1):
            hanging(g,center-X*.176*side+P(0,3.821,.972*direction),.806,1.27,glow,i%2==1)
            bell(g,center+P(side*1.496,4.149,1.31*direction),.96,detail)
    for y,h,d,c,z in [(3.841,.148,.49,DEEP,.137),(3.947,.059,.536,GOLD,.175),(4.313,.685,.524,detail,.216),
                       (4.684,.081,.561,GOLD,.184),(4.861,.265,.569,wood,.137),(5.133,.192,.623,DEEP,.067)]:
        g.plank(P(0,y,z),(4.672,h,d),'Lacquer',c)
    for x in [-1.61,-.837,0,.837,1.61]:
        bracket(g,P(x,4.897,0),1.173,detail)
        g.plank(P(x,5.184,0),(.211,.163,2.793),'Teak',wood)
    for s in (-1,1):
        if s<0:
            for dx in [-.908,.908]:
                g.plank(P(dx,4.31,-.354),(.154,.314,.616),'Lacquer',DEEP)
        plaque(g,P(0,4.31,.529 if s>0 else -.648),2.31,.874,EBONY,GOLD,True,s)
        for side in (-1,1):
            coin(g,P(side*1.707,4.318,.524 if s>0 else -.081),.226,GOLD,i%3)
            hanging(g,P(side*2.093,5.333,s*1.343),.93,1.498,glow,False)
            bell(g,P(side*2.73,5.731,1.724*s),1.199,wood)
    roof(g,O,5.594,3.386,5.374,.748,tiles,wood,.501,.637,.214,2)
    if i in [0,2]:
        for j in [-1,1]:
            p=P(j*1.53,6.223,0)
            finial(g,p,1.34,GOLD)
    else:
        finial(g,P(0,6.231,0),1.819,GOLD)

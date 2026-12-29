"""The six background plots measured from the original scene, in their survey order."""
from pavilions import *
def door(g,p,w,h,wood=CEDAR,transom=True):
    g.plank(p+Y*h*.5,(w,h,.11),'Teak',DEEP)
    for d in (-1,1):
        mid=p+Y*h*.494+X*d*w*.246+Z*.069
        g.plank(mid,(w*.462,h*.941,.112),'Lacquer',wood,grain=Y)
        for i in (-1,0,1):
            g.plank(mid+X*w*i*.142+Z*.061,(.027,h*.862,.023),'Teak',WALNUT)
        for i in [-.38,-.04,.39]:
            g.plank(mid+Y*h*i+Z*.061,(w*.489,.082,.045),'Teak',WALNUT)
        g.rod(mid-X*d*w*.14+Z*.055,mid-X*d*w*.14+Z*.13,.042,'Bronze',GOLD,6)
    if transom:
        g.plank(p+Y*(h+.122),(w,.223,.105),'Window',CREAM)
        for j in range(1,9):
            g.plank(p+Y*(h+.122)+X*w*(j/9-.5)+Z*.066,(.028,.231,.077),'Lacquer',WALNUT)

def balustrade(g,a,b,h=.65,div=6,col=CEDAR):
    for y in [h*.158,h*.954]:
        g.beam(a+Y*y,b+Y*y,.082,.093,'Teak',col)
    for i in range(div+1):
        p=a.lerp(b,i/div)
        w=.058 if i not in (0,div) else .092
        g.beam(p,p+Y*(h+.035),w,w,'Teak',col)
        if w>.09:finial(g,p+Y*h,.54,BRASS)
def awning(g,base,w,h,d,hue=JADE,n=7):
    for i in range(n):
        x=w*(i+.5)/n-w*.5
        a=base+X*x+Y*h
        b=a+Z*d-Y*.325
        c=hue if i%3!=1 else LIME
        g.beam(a,b,.053,w/n+.008,'Silk',c)
        g.plank(b-Y*(.082+.036*(i%3)),(w/n,.183+.075*(i%3),.046),'Lozenge',c)
    for s in (-1,1):
        p=base+X*w*s*.478+Z*(d-.053)
        g.rod(p,p+Y*(h-.213),.06,'Teak',WALNUT,7)
    g.beam(base-X*(w*.5)+Z*d+Y*(h-.351),base+X*(w*.5)+Z*d+Y*(h-.351),.089,.069,'Teak',CEDAR)
def neighbor(row):
    n=row['station']; turn=row['angle']
    source=P(row['x'],0,row['z'])
    role=['Kiln','HerbDryer','DyersLoft','FerryStore','Granary','Weavers'][n-1]
    g=Part('House_'+role,source,turn,folder='05 · 六户')
    w=row['width']*.82
    d=w*([.687,.732,.625,.891,.638,.679][n-1])
    peak=row['roof']+row['width']*.119
    rise=row['width']*[.21,.228,.167,.167,.201,.153][n-1]
    eave=peak-rise
    y=[.633,.166,.412,.19,.19,.28][n-1]
    floor_y=min(.092+y,eave*.315)
    style=[0,1,3,1,2,0][n-1]
    color=[WALNUT,OAK,WINE,DEEP,CEDAR,WALNUT][n-1]
    light=['ffbf72','ffc766','ff9a55','e7be83','ffcf91','ffd98c'][n-1]
    plaster=['f5dfc2','eece8f','ece3c4','af7652','eaca9e','f4d9ac'][n-1]
    roof_color=['5c6c78','c59858','485b66','907548','bf965e','566373'][n-1]
    # A different base material and joint level at each doorway.
    g.plank(P(0,(floor_y-.2)*.5,0),(w+.188,floor_y+.2,d+.24),'Ashlar',MORTAR if n%2 else GRANITE)
    g.plank(P(0,(eave+floor_y)*.5,0),(w,eave-floor_y,d),'Teak' if n==4 else 'Chalk',plaster)
    for s in (-1,1):
        for j in range(4 if n in (1,3,6) else 3):
            x=-w/2+w*j/(3 if n in (1,3,6) else 2)
            g.plank(P(x,eave*.508,d*.5*s),(.142,eave,.13),'Teak',color)
        for h in [floor_y+.22,eave-.201]:
            g.plank(P(0,h,d*.5*s),(w+.198,.13,.133),'Lacquer',color)
            g.plank(P(w*.5*s,h,0),(.154,.137,d+.055),'Lacquer',color)
        for zz in (-.285,.0,.285):
            g.plank(P(w*.5*s,(eave+floor_y)*.5,d*zz),(.119,eave-floor_y,.093),'Teak',color)
    gable(g,O,w,d,eave-.105,peak,plaster,color)
    z=d*.5+.079
    door_x=w*[-.27,.198,.0,-.18,.231,-.296][n-1]
    door_h=min(1.849,eave-floor_y-.14)
    door(g,P(door_x,floor_y,z),.946,door_h,color,eave>2.8)
    for i in range(3):
        h=(3-i)*floor_y/3
        g.plank(P(door_x,h*.5,z+.182+i*.215),(1.132,h,.229),'Slab',MORTAR)
    for x in ([.018,.299] if n in [1,6] else [-.273,.281] if n==3 else [-.224] if n in [2,5] else [.241]):
        h=min(.85,eave-floor_y-.499)
        window(g,P(w*x,floor_y+(eave-floor_y)*.49,z+.042),w*.193,h,style,color,light)
    if n in (1,3,6):
        # Lean-to, timber gallery, and weave loft have different levels and depths.
        depth=.672 if n==1 else .83 if n==3 else .518
        g.plank(P(0,floor_y,z+depth*.5),(w+.18,.131,depth),'Teak',OAK)
        for s in [-1,1]:
            q=P(w*.48*s,0,z+depth-.083)
            post(g,q,eave-.044,.083,color)
            g.beam(q+Y*(eave-.27),q+Y*(eave-.119)-X*.442*s,.118,.093,'Lacquer',color)
            hanging(g,q+Y*(eave-.247)-X*.276*s,.365,.711,light,n==3)
        if n==3:
            # Dye cloth drying from the sheltered east loggia.
            awning(g,P(.38,floor_y,z+.053),w*.47,eave-floor_y-.089,.954,'487d86',6)
            for j in range(4):
                g.plank(P(.447+j*.31,1.215,z+.698),(.269,1.16-.138*(j%3),.034),'Lozenge',[JADE,CINNABAR,LIME,SLATE][j])
        elif n==1:
            roof(g,P(0,0,z+.243),w*1.089,1.33,eave-.572,.244,'596b7d',color,.093,.0,.31,0,False,False)
            balustrade(g,P(door_x+.68,floor_y,z+depth),P(w*.468,floor_y,z+depth),.635,10)
            for j in range(3):jar(g,P(.068+j*.46,floor_y+.066,z+.381),.168,.58+(.21 if j%2 else 0.),VERDIGRIS)
        else:
            balustrade(g,P(-.61,floor_y,z+depth),P(w*.47,floor_y,z+depth),.658,8,JADE)
            awning(g,P(.441,.011,z),w*.484,eave-.124,.793,'b44f44',4)
    elif n==2:
        for x in (-1.442,-.763,-.022):
            basket(g,P(x,.06,z+.387),.273,.456,TEA,True)
            g.beam(P(x,.16,z+.18),P(x+.114,.95,z+.133),.04,.038,'Teak',OAK)
    elif n==4:
        g.plank(P(.883,.451,z+.322),(.674,.792,.696),'Teak',CEDAR)
        g.beam(P(.568,.13,z+.671),P(1.171,.816,z+.671),.073,.065,'Teak',DEEP)
    else:
        awning(g,P(-.749,.04,z),2.207,eave-.045,.757,'7a553f',5)
        for j in range(4):basket(g,P(-1.565+j*.486,.07,z+.374),.186,.375,FLAX,True)
    roof(g,O,row['width'],d+1.118,eave,rise,roof_color,color,.191 if n in (2,4,5) else .34,
         .424 if n==3 else .0,.259,1 if n in (3,6) else 0,n in (2,4,5),n in (1,3,6))
    if n==1:
        roof(g,P(.491,0,.519),2.113,1.529,peak-.335,.481,'576573',CEDAR,.116,.282,.28,0,False,False)
    chimney=P(*row['flue'])-source
    a,_,b=basis(turn)
    flue(g,P(chimney.dot(a),chimney.y,chimney.dot(b)),eave-.27,.349 if n!=1 else .664)

def sheaves(data):
    for country in [False,True]:
        g=Part('Harvest_Coils' if country else 'Village_Coils',folder='06 · 粮垛')
        for x,y,z in data['stack']:
            if (x>19.2)!=country:continue
            r=(.552 if x<19.2 else .685)*g.rng.uniform(.841,1.02)
            p=P(x,0.,z)
            h=y*2.
            for i in range(3):
                q=p+Y*(i*h/3)
                g.rod(q,q+Y*(h*.348),r*(.919+i*.026),'Reed',g.rng.choice(['c59a53','cfab5b','e0b365']),12,r*.847)
                g.rod(q+Y*.042,q+Y*.076,r*.963,'Woven','957244',12)
            for i in range(3):
                q=p+Y*(h+i*r*.272)
                g.rod(q,q+Y*r*.36,r*(1.09-i*.343),'Reed','d0a253',12,r*(.666-i*.32))
            g.rod(p+Y*(h+r*.78),p+Y*(h+r*1.086),.087,'Teak',OAK,7,.057)
            for sign in [-1,1]:
                u=ring(sign*1.11)
                g.beam(p+u*r*.973,p+Y*h+u*r*.906,.042,.035,'Woven',WALNUT)

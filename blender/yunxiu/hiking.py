"""Luoxia's bridge, plank walk and stairs, in the same space as land.gd.
The terrace height, footprint and number of stair treads are surveyed in Godot.
"""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from scree import *
from crossings import arch,stone_point
from dial import celestial
from levels import sample,road,margin,Data
from reedbank import rushes

SCENE=json.loads((Root/'luoxia.json').read_text(encoding='utf8'))
GREY=['939195','aba396','908e90','a1968a','9a999a','b3aaa2','928f8a']
RIM=['afb1b0','b6b2ab','c3b9a7','bdb3a9']
def creeper(g,root,scale,front=Z):
    # Vine tips and paired blades catch rim light at the edges of the rock.
    side=Y.cross(front)
    r=g.rng.uniform
    for stem in range(g.rng.randrange(3,7)):
        a=root+side*r(-.25,.25)*scale
        count=g.rng.randrange(5,15)
        direction=side*r(-.058,.058)
        for i in range(count):
            b=a+(direction+front*(.134 if i<2 else r(-.007,.027))-Y*.107)*scale
            g.beam(a,b,.019*scale,.016*scale,'Moss','64703f')
            for d in [1,-1]:
                c=b+side*d*.017*scale
                tip=c+scale*(side*d*r(.053,.164)-Y*r(.032,.151)+front*r(.044,.126))
                mid=c.lerp(tip,.51)
                w=(side*d*.64+Y)*scale*r(.034,.073)
                tone=g.rng.choice(['688851','72944c','88ab58','829d55','687d47'])
                g.face([c,mid+w,tip],'Moss',tone,front)
                g.face([c,mid-w,tip],'Moss',vary(tone,.694),front)
            a=b

def retaining(g,p,q,width,side):
    # Stone behind a tread must touch the lower hillside at the switchback,
    # even if the ground drops by several metres across its width.
    mid=p.lerp(q,.5)
    base=min(sample(v.x,v.z)for v in [p,q,mid])-1.03
    if base>=min(p.y,q.y)-.96:return
    left=side*.143
    for sign in [1,-1]:
        a=p+left*sign-Y*.131;b=q+left*sign-Y*.131
        c=P(b.x,base,b.z);d=P(a.x,base,a.z)
        g.face([a,b,c,d],'Ashlar',g.rng.choice(SHALE),side*sign)
    for v,e in [(p,-1),(q,1)]:
        a=v+left-Y*.13;b=v-left-Y*.13
        g.face([a,b,P(b.x,base,b.z),P(a.x,base,a.z)],'Fieldstone','777576',(q-p)*e)

def stairs(flight,index):
    a,b=flight['start'],flight['end']
    o=P(a[0],0,a[1])
    end=P(b[0],0,b[1])
    tops=flight['tops']; count=len(tops)
    span=(end-o).length
    width=flight['width']
    stride=span/count
    d=(end-o).normalized()
    side=Y.cross(d)
    orientation=(side,Y,d)
    gallery=index in (0,1)
    g=Part('Flight_%02d'%(index+1),folder='01 · 石磴')
    rand=g.rng.uniform
    courses=max(3,round(width/1.334))
    for i,h in enumerate(tops):
        mid=o+d*((i+.5)*stride)+Y*h
        # Alternating courses of granite, each with a projecting worn nosing.
        # Backing hides the seams where the ground bends around cut steps.
        depth=max(.338,.063+abs(h-tops[max(0,i-1)]))
        g.plank(mid-Y*(.083+depth*.57),(width-.029,depth+.067,stride+.007),'Shale',SLATE,orientation)
        offset=-width*.5
        for k in range(courses+i%2):
            last=k==courses+i%2-1
            w=width/courses
            if i%2 and k==0:w*=rand(.354,.589)
            if last:w=width*.5-offset
            p=mid+side*(offset+w*.5)
            pigment=g.rng.choice(GREY)
            g.plank(p-Y*(depth*.5),(w-.012,depth,stride-.005),'Slab',pigment,orientation,side,.23)
            g.plank(p-Y*.031-d*(stride*.5-.017),(w-.006,.056,.054),'Slab',g.rng.choice(RIM),orientation,side)
            if k%3==1 and i%3==2:
                g.plank(p+side*(w*.284)-Y*.008-d*(stride*.5-.014),(.104,.018,.059),'Fieldstone',SLATE,orientation,side)
            offset+=w
        if gallery:
            # Bronze binding wraps each fold of the procession runner.
            for x,w,tone,dy in [(0,2.745,'882d28',0),(0,2.461,'9e392b',.002),
                   (-1.298,.047,GOLD,.007),(1.298,.047,GOLD,.007),
                   (-1.182,.028,'c0733a',.008),(1.182,.028,'c0733a',.008)]:
                g.plank(mid+side*x-Y*(depth*.499-.006-dy)-d*dy,
                        (w,depth,stride+.046+dy*.94),'Silk' if w>1 else 'Bronze',tone,orientation)
            if i%5==2:
                for s in [1,-1]:
                    for k in range(3):
                        p=mid+side*(.983-.125*k)*s+Y*.014
                        g.rod(p,p+Y*.006,.112-k*.027,'Silk',BRASS,4)
    def at(t,k):
        ii=max(0,min(count-1,round(min(1.,t)*count)))
        return o.lerp(end,t)+side*(width*.5+.012)*k+Y*tops[ii]
    for k in [-1,1]:
        # A continuous strip of coping follows the incline, not the terrain
        # below the step. Lamps follow the sockets of the old handrail.
        groups=10 if index==0 else 6 if index==1 else max(2,round(span/1.43))
        for i in range(groups):
            p=at(i/groups,k);q=at((i+1)/groups,k)
            if not gallery:retaining(g,p,q,width,side)
            g.beam(p-Y*.142,q-Y*.142,.211 if not gallery else .411,.423,'Fieldstone',g.rng.choice(SHALE))
            g.beam(p+Y*.054,q+Y*.054,.244 if not gallery else .428,.059,'Slab',g.rng.choice(RIM))
            if gallery:
                g.beam(p+Y*.199,q+Y*.199,.184,.101,'Shale','525666')
                g.beam(p+Y*.917,q+Y*.917,.15,.128,'Slab','b9b5a2')
                g.beam(p+Y*.863,q+Y*.863,.168,.04,'Bronze',BRASS)
                for j in [1,2,3]:
                    c=p.lerp(q,j*.25)
                    g.rod(c+Y*.231,c+Y*.823,.047,'Slab',g.rng.choice(RIM),6)
            if i==0 or i==groups-1 or gallery:
                for c in ([p,q]if i==groups-1 else [p]) if gallery else [p if i==0 else q]:
                    if gallery:
                        far=(c-o).dot(d)/span
                        stone_point(g,c+Y*.064,min(abs(far),abs(.5-far),abs(1.-far))<.017)
                    elif index in (4,5,6,7,8,9):
                        g.plank(c+Y*.101,(.261,.381,.256),'Fieldstone','777782',orientation)
                        g.rod(c+Y*.263,c+Y*.421,.183,'Slab','b3af9f',8,.12)

def footbridge():
    arch(Part('Lake_Arch',P(174,8.9,-99),pi/2,folder='02 · 照枫湖'),8.,1.85)
    g=Part('Rain_Passage',folder='03 · 听瀑栈道')
    floorboard(g,dict(x=125,X=144,z=-134.75,Z=-131.25,y=19),'x',.272,True,pile_foot=14.422)
    for s in [-1,1]:
        z=-133.+1.646*s
        guard(g,P(125.12,19,z),P(143.88,19,z),1,12,.872)
        # Load-bearing diagonal braces reach the foot of each flanking pile.
        for i in range(6):
            x=125.72+2.926*i
            p=P(x,16.228,z-.311*s)
            q=p+X*2.926
            g.beam(p,q+Y*2.41,.165,.174,'Teak',WALNUT)
            g.beam(p+Y*2.41+Z*.134,q+Z*.134,.171,.157,'Teak',CEDAR)
        # Square lanterns along the rear rail, only two on the camera side.
        for x in ([125.37,130.32,138.68,143.63]if s<0 else [125.37,143.63]):
            p=P(x,19.,z)
            post(g,p,1.399,.083,WINE)
            g.plank(p+Y*1.323,(.34,.126,.33),'Lacquer',DEEP)
            lantern(g,p+Y*1.642,1.284,'ffd288',True,False)
            g.rod(p+Y*1.942,p+Y*2.132,.491,'Tile',INK,4,.084,turn=pi/4)
            finial(g,p+Y*2.11,.805)
        for x in [125.,144.]:
            g.plank(P(x,18.223,z),(.864,1.344,.758),'Ashlar','7b7a7f')
            g.plank(P(x,18.764,z),(.946,.219,.787),'Slab','98989a')

def derelict():
    for i,(z,f) in enumerate([(-160,-1),(-179,1)]):
        g=Part('Lost_Span_'+str(i+1),folder='04 · 断桥')
        p=P(210,28.5,z)
        def at(t,x=0.,h=0.):return p+Z*f*t+X*x+Y*h
        for side in [-1,1]:
            s=side*1.212
            g.beam(at(0,s,-.26),at(5.133,s,-.32),.252,.287,'Teak',WALNUT)
            g.beam(at(4.832,s,-.297),at(5.691,s,-.661),.218,.111,'Teak',OAK)
            for j in (0,1):
                a=at(.39+j*2.816,s,-.261)
                g.rod(a-Y*7.54,a,.176,'Teak','674032',9,.144)
                g.beam(a-Y*2.081,a+Z*(1.236*f),.174,.226,'Teak','915234')
                for k in range(3):
                    b=a-Y*(.699+.061*k)
                    g.rod(b,b+Y*.057,.182,'Woven','a67854',9)
            guard(g,at(.119,1.343*side),at(3.56,1.343*side),0,2,.837)
            line(g,at(3.56,1.343*side,.711),at(4.985,1.226*side,.04),.103,.021,'Woven','866141')
            line(g,at(4.985,1.226*side,.04),at(5.335,1.182*side,-1.466),.17,.022,'Woven','b3916b')
        g.plank(at(2.466,0,-.098),(2.542,.047,4.934),'Teak',DEEP)
        for k in range(16):
            t=(k+.5)*.311
            w=2.873 if k<14 else g.rng.uniform(2.42,2.83)
            g.plank(at(t,0,-.066),(w,.132,.307),'Teak',g.rng.choice(['935b3f','965b46','84533c','886449']),fade=.241)
            for s in [-1,1]:
                q=at(t,s*1.166)
                g.rod(q,q+Y*.006,.031,'Bronze',INK,6)
        for k in range(10):
            q=at(4.943,(k-4.5)*.275,-.06)
            end=q+Z*f*g.rng.uniform(.073,.641)-Y*g.rng.uniform(.0,.32)
            g.beam(q,end,.268,.122,'Teak',g.rng.choice(['ae7e59','ab7454','83553d']))
    g=Part('Lost_Plaque',folder='04 · 断桥')
    p=P(211.31,29.68,-160.85)
    g.plank(p-Y*.507,(.149,1.864,.153),'Teak',DEEP)
    g.plank(p,(1.245,.49,.082),'Teak',WALNUT)
    g.plank(p+Z*.037,(1.153,.384,.025),'Lacquer','74271d')
    for s in [-1,1]:
        g.plank(p+P(0,s*.204,.044),(1.197,.025,.023),'Bronze',GOLD)
        g.plank(p+P(s*.587,0,.044),(.027,.423,.025),'Bronze',GOLD)
    g.plank(p+Y*.264,(1.371,.081,.189),'Tile',INK)
    for x in [207.8,211.3]:
        a=P(x,20,-169);b=P(x+.81,25,-169.42)
        g.rod(a,b,.216,'Teak',WALNUT,8,.188)
        g.rod(b-Y*.049,b+Y*.101,.162,'Cut','b49472',7,.129)
        for k in range(4):
            c=a.lerp(b,.87+.014*k)
            g.rod(c,c+Y*.066,.207,'Woven','927357',8)

def cascade():
    # Stone shelves beside two separate chutes. Heights taper towards the
    # central brow. The terrace north of z=-141.8 belongs to the forge.
    g=Part("Gorge_Cliff",folder='03 · 听瀑栈道')
    for x,z,w,d,top in [(124.75,-139.08,4.14,3.941,26.741),(127.69,-139.93,4.38,3.63,27.614),
            (130.431,-139.706,2.97,3.57,27.191),(131.279,-139.816,2.21,2.99,26.746),
            (137.49,-139.99,2.32,3.61,27.583),(139.447,-139.167,3.11,3.99,26.167),
            (141.343,-139.27,3.74,4.64,26.81),(143.792,-139.147,3.142,3.327,24.883),
            (128.495,-137.58,2.736,2.31,21.416),(130.48,-137.31,2.486,2.47,19.337),
            (137.511,-137.68,2.84,2.41,20.318),(139.893,-137.322,2.816,2.573,22.438),
            (126.777,-137.421,2.54,2.83,23.116),(142.09,-137.427,2.517,2.385,21.314)]:
        p=block(g,P(x,14.354,z),w,d,top-14.354,g.rng.choice(BLUES),n=8,splinters=2,moss=.61,wet=True)
        vine=p+Z*(d*.318)-Y*.054
        if x<131.45 or x>136.74:
            creeper(g,vine,g.rng.uniform(.95,1.669))
            rushes(g,p-Y*.18,.674,1.19)
        if top<26. and g.rng.random()<.691:rushes(g,p-Y*.12,.517,.81)
        for k in range(3):
            q=P(x+g.rng.uniform(-.37,.37)*w,14.441,z+d*g.rng.uniform(.189,.451))
            block(g,q,w*.48,d*.52,g.rng.uniform(1.,(top-15.)*.87),g.rng.choice(SHALE),n=6,splinters=1,wet=True,moss=.574)
    # Thick lips behind the source hide the hard polygonal line of the cliff.
    for x,z,w,height in [(131.994,-139.828,1.396,27.58),(133.028,-139.727,1.295,27.54),
            (134.32,-139.914,1.546,27.623),(135.76,-139.824,1.574,27.538),(136.822,-139.823,1.119,27.341)]:
        block(g,P(x,25.,z),w,1.622,height-25.,'777882',n=7,splinters=1,moss=.193)
    for x,z,w,d,height in [(131.939,-137.33,1.423,2.036,2.955),(132.713,-136.62,1.889,1.646,1.727),
            (135.343,-137.057,1.544,1.534,2.351),(136.498,-136.822,1.725,1.571,1.924),
            (133.929,-136.324,1.271,1.524,1.061)]:
        block(g,P(x,14.421,z),w,d,height,g.rng.choice(BLUES),wet=True,moss=.113)
    # One narrow cleft channels a second, smaller fall on the left shelf.
    for x,z,w,d,height in [(129.14,-138.01,1.83,2.497,23.156),(130.855,-138.478,1.797,1.954,23.104)]:
        block(g,P(x,15.249,z),w,d,height-15.249,'6b7576',wet=True,moss=.57,splinters=1)
def banks():
    for i,(x,z,w,d,y) in enumerate(SCENE['pools']):
        g=Part('Tarn_'+str(i+1),folder='05 · 岸石与芦苇')
        r=g.rng.uniform
        n=round((w+d)*2.74)
        for j in range(n):
            t=tau*(j+r(-.3,.3))/n
            px=x+cos(t)*w*r(.844,1.078)
            pz=z+sin(t)*d*r(.844,1.078)
            if i==1 and pz<-136.:continue
            k=r(.438,1.38)
            if i==2:k*=1.591
            if sample(px,pz,'distance')<k*.797+.281:continue
            if sample(px,pz)>y+1.19:continue
            p=P(px,y-.755,pz)
            hue=g.rng.choice(SHALE+BANK)
            top=block(g,p,k*1.393,k,r(.873,1.548),hue,wet=True,moss=.613)
            if g.rng.random()<.39:rushes(g,top-Y*.194,r(.56,.838),r(.817,1.457))
            for m in range(2):
                q=p+ring(r(0,tau))*k*.658
                s=r(.368,1.084)
                block(g,q,s,s*.817,.518+s*.592,g.rng.choice(BLUES),wet=True,moss=.266,n=6)
                if m==0:rushes(g,q+Y*.659,r(.591,.873),1.)
    g=Part("Lake_Pine_Roots",folder='02 · 照枫湖')
    for x,z,w,d,h in [(156,-102,2.24,2.003,1.586),(155.18,-102.34,1.26,1.457,1.506),
            (156.796,-101.76,1.519,1.471,1.359),(155.845,-101.618,1.388,1.456,1.621),
            (155.326,-101.472,1.181,.916,1.302),(156.28,-103.022,1.046,1.416,1.43)]:
        block(g,P(x,7.13,z),w,d,h,g.rng.choice(SHALE),wet=True,moss=.66)
    for j in range(8):
        tip=ring(j*tau/8)
        b=P(156.,8.951,-102.)+tip*.216
        g.rod(b,b+tip*.461-Y*.449,.096,'Teak',DEEP,6,.044)
    for x,z in [(155.139,-102.473),(156.756,-101.83),(155.697,-101.251),(156.231,-102.95)]:
        rushes(g,P(x,8.46,z),.423,.876)
    g=Part("Mist_Plinth",folder='06 · 栖云楼')
    g.plank(P(139,42.48,-193),(9.3,1.04,6.9),'Ashlar','72747d')
    for y,w,h,c in [(41.986,9.54,.228,'6b6f78'),(42.841,9.471,.13,'77747b'),(42.976,9.539,.076,'b1ada1')]:
        g.plank(P(139,y,-193),(w,h,6.957),'Ashlar' if y>42.9 else 'Slab',c)
    for i in [-1,1]:
        g.plank(P(139,43.018,-193+i*3.378),(9.461,.014,.097),'Shale',INK)
        g.plank(P(139+i*4.652,43.018,-193),(.079,.014,6.726),'Shale',INK)

def slopes():
    pieces={}
    placed=[]
    path_a=P(161,0,-169);path=P(139,0,-193)-path_a
    def set_block(x,z,diam,h,big=False):
        if margin(x,z)<diam*.702+.238:return
        if sample(x,z,"deck")>0 or z>-75.:return
        if -143.<z<-126.5 and 122.<x<145.:return
        v=P(x,0,z)-path_a
        if (v-path*min(1.,max(0.,v.dot(path)/path.length_squared))).length<4.3:return
        if any((x-a)**2+(z-b)**2<(.38*(diam+u))**2 for a,b,u in placed):return
        placed.append((x,z,diam))
        key=(int(x//34),int(-z//26))
        if key not in pieces:pieces[key]=Part("Outcrop_%d_%d"%key,folder='07 · 山石')
        g=pieces[key]
        q=P(x,sample(x,z)-.371*h-.028,z)
        color=g.rng.choice(SHALE+BANK)
        if big:
            ground=min(sample(x+cos(t)*diam*.419,z+sin(t)*diam*.419)for t in [k*tau/8 for k in range(8)])
            foot=min(q.y,ground-.423)
            extra=q.y-foot
            if extra>1.:
                # Split steep faces into a buttress and its sloping shelf.
                block(g,P(x,foot,z),diam*1.081,diam*.89,extra+h*.339,g.rng.choice(BLUES),n=8,splinters=1,lean=.09,moss=.58)
            top=block(g,q,diam,diam*.791,h,color,n=7,splinters=1,moss=.644)
            for j in range(3):
                off=ring(g.rng.uniform(.1,tau))*diam*.348
                point=P(x,foot,z)+off
                block(g,point,diam*.512,diam*.476,extra+h*g.rng.uniform(.32,.78),g.rng.choice(SHALE),n=6,moss=.671)
            if g.rng.random()<.714:creeper(g,top+Z*diam*.226,g.rng.uniform(1.,1.837))
            rushes(g,top-Y*.166,.661,.911)
        else:
            ground=min(sample(x+cos(t)*diam*.4,z+sin(t)*diam*.4)for t in (0,pi*.5,pi,pi*1.5))
            drop=max(.0,q.y-ground+.068)
            block(g,q-Y*drop,diam,diam*.762,h+drop,color,n=6,moss=.377,lean=.135)
            if h>.497 and g.rng.random()<.73:
                block(g,q+ring(g.rng.uniform(0,tau))*diam*.419,diam*.681,diam*.523,h*.839,g.rng.choice(BLUES),n=6,moss=.597)
        if diam>.622 and g.rng.random()<.363:rushes(g,q+Y*h*.818,.394,.638)
    rng=Random(7912);r=rng.uniform
    for x,z,d,h in [(132,-117,3.5,3.1),(134,-179,2.6,3.7),(150,-189,3.1,4.3),(117,-185,3.8,5.2),
             (199,-166,3.1,6.9),(223,-157,3.4,5.1),(162,-121,2.462,3.31),(145,-103,2.1,2.322)]:
        for i in range(11):
            p=P(x,0,z)+ring(r(0,tau))*r(.32,d)
            set_block(p.x,p.z,d*r(.411,1.214),h*r(.714,1.241),True)
    for route in SCENE['routes']:
        if route['kind'] in ['wood','arch']:continue
        for a,b in zip(route['points'],route['points'][1:]):
            start=P(a[0],0,a[1]);end=P(b[0],0,b[1]);v=end-start
            side=Y.cross(v).normalized()
            for j in range(round(v.length*.893)):
                diameter=.249+rng.random()**2*1.181
                offset=.5*(route['width']+diameter)+r(.151,1.669)
                pos=start+v*rng.random()+side*offset*(-1 if j%2 else 1)
                set_block(pos.x,pos.z,diameter,diameter*r(.489,1.194))
    print("Outcrops",len(placed),"in",len(pieces),"sectors")

def main():
    reset('--gray' in sys.argv)
    footbridge()
    derelict()
    celestial()
    for k,f in enumerate(Data['stairs']):stairs(f,k)
    banks()
    cascade()
    slopes()
    publish('yunxiu_hiking',P(134,20.7,-133.),22.846,.482,.025)
if __name__=='__main__':main()

"""Cart at x=28.5, field bands, wayfinding posts and two bamboo fences."""
from timber import *
from shore import boulder
from watergarden import inside

def wagon():
    g=Part('Autumn_Wagon',P(28.5,0,.72),folder='01 · 秋收路')
    n=18
    for s in [-1,1]:
        axle=P(0,.633,.681*s)
        for i in range(n):
            def radial(t):return X*cos(t)+Y*sin(t)
            u=radial(i*tau/n);v=radial((i+1)*tau/n)
            g.beam(axle+u*.566,axle+v*.566,.108,.137,'Teak',WALNUT,Z)
            g.beam(axle+u*.627,axle+v*.627,.129,.032,'Bronze',SLATE,Z)
            if i%2==0:
                g.rod(axle+u*.051,axle+u*.547,.049,'Teak',OAK,6,.034)
                g.rod(axle+u*.571+Z*s*.054,axle+u*.571+Z*s*.087,.025,'Bronze',BRASS,6,.017)
        g.rod(axle-Z*.127*s,axle+Z*.117*s,.112,'Teak',TEA,10,.129)
        g.rod(axle+Z*.114*s,axle+Z*.152*s,.099,'Bronze',BRASS,10,.068)
        g.rod(axle+Z*.147*s,axle+Z*.158*s,.05,'Bronze',SLATE,10)
    g.rod(P(0,.633,-.703),P(0,.633,.703),.101,'Teak',WALNUT)
    for s in [-1,1]:
        g.beam(P(-1.378,.772,s*.443),P(1.409,.772,s*.443),.116,.119,'Teak',CEDAR)
        g.beam(P(.791,.724,s*.419),P(3.409,.941,s*.291),.103,.089,'Teak',OAK)
        for t in [2.854,3.313]:
            p=P(t,.91,s*.329)
            for offset in [0,.044,.088]:
                g.plank(p+X*offset,(.032,.129,.121),'Woven',FLAX)
    for i in range(11):
        g.plank(P((i-5)*.237,.856,0),(.234,.091,1.087),'Teak',g.rng.choice([OAK,CEDAR,TEA]))
    for s in [-1,1]:
        for j in range(5):
            p=P((j-2)*.634,.958,s*.564)
            g.beam(p-Y*.136,p+Y*.418+Z*.05*s,.064,.082,'Teak',WALNUT)
            g.plank(p+Y*.293+Z*s*.04,(.099,.055,.095),'Woven','bd8d59')
        for j in range(2):
            g.plank(P(0,1.071+j*.179,s*(.566+j*.027)),(2.685,.111,.062),'Teak',OAK)
        g.plank(P(s*1.308,1.011,0),(.064,.231,1.109),'Teak',CEDAR)
    # Mark the four harvest bundles as sheaves, tied with red and white
    # reeving, rather than miniature copies of the round grain stacks.
    for i in range(3):
        p=P((i-1)*.765,.924,0)
        roll=p+Y*.289
        g.rod(roll-Z*.449,roll+Z*.446,.351,'Reed','cb944a',15,.331)
        for j in range(23):
            a=j*tau/23
            r=roll+(X*cos(a)+Y*sin(a))*.279
            for s in [-1,1]:
                tip=r+Z*s*g.rng.uniform(.451,.558)
                g.rod(r,tip,.035,'Reed',g.rng.choice([FLAX,'e3af51',OAK]),6,.045)
        for j in [-1,1]:
            q=roll+Z*j*.204
            g.rod(q-Z*.035,q+Z*.035,.363,'Woven',WINE,15)
            g.rod(q+Z*.011,q+Z*.031,.365,'Silk',FLAX,15)
    for j in [-1,1]:
        basket(g,P(.464*j,1.54,0),.342,.347,FLAX,True)
    for t in [-1,1]:
        a=P(t*.689,1.176,-.622);b=P(t*.417,1.951,0);c=P(t*.689,1.177,.62)
        line(g,a,b,-.132,.021)
        line(g,b,c,-.131,.021)
    # Cloth hanging off the back, small iron hook and water canteen.
    g.plank(P(-1.057,1.073,.616),(.301,.531,.025),'Silk',JADE)
    g.plank(P(-1.057,.851,.631),(.308,.052,.021),'Silk',CREAM)
    g.rod(P(-1.268,.897,-.381),P(-1.71,.174,-.381),.047,'Teak',CEDAR,7,.06)
    jar(g,P(-1.588,.004,.196),.16,.348,'718c84')

def roadsides(world,rows):
    # The two boards retain the original game lettering at its exact size.
    g=Part('Autumn_Posts',folder='01 · 秋收路')
    for x,z,marks in [(19.8,1.23,[1.71]),(77.57,.85,[1.71,1.04])]:
        g.stone(P(x,.084,z),.446,.212,.369,'Fieldstone',GRANITE,.067)
        g.plank(P(x,1.095,z),(.151,1.97,.13),'Teak',WALNUT)
        g.plank(P(x,2.071,z),(.284,.092,.277),'Teak',CEDAR)
        finial(g,P(x,2.084,z),.887)
        for y in marks:
            p=P(x,y,z)
            a=P(cos(.025),sin(.025),0);b=P(-sin(.025),cos(.025),0)
            g.plank(p,(2.103,.627,.137),'Teak',WALNUT,(a,b,Z))
            for s in [-1,1]:
                g.plank(p+s*b*.28+Z*.067,(2.037,.042,.021),'Bronze',BRASS,(a,b,Z))
                g.plank(p+s*a*.976+Z*.071,(.046,.491,.023),'Bronze',GOLD,(a,b,Z))
                for t in [-1,1]:
                    q=p+a*s*.918+b*t*.204
                    g.rod(q+Z*.067,q+Z*.096,.019,'Bronze',GOLD,7)
    for x,z,side in [(24.67,.01,1),(47.63,.025,-1),(48.46,5.78,1),(67.91,5.59,-1)]:
        p=P(x,0,z)
        g.stone(p+Y*.087,.302,.19,.313,'Fieldstone',GRANITE)
        g.rod(p+Y*.129,p+Y*1.334,.061,'Teak',WALNUT,7,.054)
        g.plank(p+Y*1.33,(.189,.079,.186),'Teak',CEDAR)
        for t in [-1,1]:
            o=p+Y*1.081+Z*.067*t
            g.plank(o,(.699,.281,.076),'Lacquer',WINE if side<0 else JADE)
            for j in range(2):
                center=o+Z*.051*t+X*(j*.283-.086)*side
                for s in [-1,1]:
                    g.beam(center+X*.053*side,center-X*.053*side+Y*.083*s,.033,.021,'Bronze',CREAM,Z)
        g.plank(p+Y*.694+X*.091*side,(.11,.396,.037),'Silk',CINNABAR if x<48 else JADE)
        g.plank(p+Y*.533+X*.091*side,(.127,.047,.049),'Silk',GOLD)
    g=Part('Autumn_Fencing',folder='01 · 秋收路')
    prior=None
    for row in rows[247]:
        p=P(row[9],0,row[11])
        h=g.rng.uniform(.619,.798)
        tip=p+Y*h+P(g.rng.uniform(-.038,.031),0,g.rng.uniform(-.021,.029))
        g.rod(p-Y*.068,tip,.064,'Teak',WALNUT,7,.048)
        g.rod(tip-Y*.024,tip+Y*.009,.05,'Cut',TEA,7,.041)
        for top in [.514,.547]:
            g.rod(p.lerp(tip,top/h),p.lerp(tip,(top+.026)/h),.072,'Woven',FLAX,7)
        if prior is not None and (p-prior).length<1.18:
            a=p+Y*.455+Z*.035;b=prior+Y*.482+Z*.035
            g.beam(a,b,.089,.051,'Teak',CEDAR)
            g.rod(a-Y*.212,b-Y*.183,.04,'Teak',OAK,6)
            if g.rng.random()<.48:
                g.beam(a-Y*.219,b,.041,.035,'Teak',TEA)
        prior=p

def fieldwork(world,rows):
    g=Part('Autumn_Landings',folder='01 · 秋收路')
    lake=world['solids'][-1]['outline']
    floors=world['floors'][1:]
    def clear(x,z,edge=.201):
        return not inside(lake,x,z) and not any(f['x']-edge<x<f['X']+edge and f['z']-edge<z<f['Z']+edge for f in floors)
    def noise(x,z):
        return cos(x*1.47+sin(z*3.12))*.47+sin(x*.876+z*2.38)*.32+.21*cos(x*4.19+z*1.51)
    # Sunken furrows below the original crop centres. Let the finished
    # surface die into the road verge and overlap the footpath foundation.
    for j,row in enumerate(rows[238][::2]):
        x0,y,z0=row[9:12];w,d=row[0],row[8]
        nx,nz=ceil(w/.85),ceil(d/.743)
        points=[]
        for ix in range(nx+1):
            current=[]
            for iz in range(nz+1):
                x=x0+(ix/nx-.5)*w
                z=z0+(iz/nz-.5)*d
                near=min(ix,nx-ix,iz,nz-iz)
                if ix==0 or ix==nx:x+=.237*noise(x,z)
                if iz==0 or iz==nz:z+=.264*noise(z,x)
                safe=clear(x,z,.112)
                y=-.012 if not near or not safe else .078+.043*noise(x,z)
                current.append(P(x,y,z))
                if not ix or not iz:continue
                pts=[points[ix-1][iz-1],points[ix-1][iz],current[iz],current[iz-1]]
                if max(p.y for p in pts)<0.:continue
                hue=vary(['948050','9f8757','918157','928357'][j%4],.886+.157*noise(x,z))
                for tri in [(0,1,2),(0,2,3)]:
                    g.face([pts[k] for k in tri],'Earth',hue,Y,X)
            points.append(current)
    # Natural chunks run through the terrain, rather than above the foliage.
    for stretch in [(24.51,-6.21,-1.12),(27.13,-4.834,-.08),(45.11,-5.063,-.585),(47.84,-5.986,-.244),
                    (48.29,6.263,10.232),(65.079,6.143,10.807),(68.013,6.054,12.911)]:
        x,start,end=stretch
        for _ in range(15):
            k=g.rng.uniform(.169,.593)
            z=g.rng.uniform(start,end)
            x1=x+noise(x,z)*.292
            if not clear(x1,z,k*.51):continue
            g.stone(P(x1,.053,z),k,k*.529,k*.86,'Fieldstone',
                g.rng.choice(['898766','88935b','78775e','947249']),.293,g.rng.uniform(-pi,pi))
    g=Part('Autumn_Shingle',folder='01 · 秋收路')
    for i in range(550):
        x=g.rng.uniform(19.412,85.297);z=g.rng.uniform(1.11,5.01)
        edge=min(5.19-z,z-.829)
        if edge>.54 and g.rng.random()>.26:continue
        if not clear(x,z,.23):continue
        if not 2.<z<4.:k=g.rng.uniform(.062,.232)
        else:k=g.rng.uniform(.031,.093)
        g.stone(P(x,-.002,z),k,.024,k*.676,'Shale',g.rng.choice(['988262','967f66','a18b67','c9b48e','ac916b']),.199,g.rng.uniform(-pi,pi))
    for site in [[25.84,1.042],[46.551,.898],[49.567,4.871],[66.58,5.069],[73.,1.422],[19.311,2.986]]:
        pos=P(site[0],0,site[1])
        for i in range(5):
            center=pos+ring(g.rng.uniform(-pi,pi))*g.rng.uniform(.107,.627)
            if not clear(center.x,center.z,.326):continue
            g.stone(center,g.rng.uniform(.293,.643),.039,g.rng.uniform(.18,.398),'Slab',
                g.rng.choice(['b1a38f','baad87','b29b73']),.228,g.rng.uniform(-.612,.469))

def roadside(world):
    data=json.loads((Root/'tools/geometry.json').read_text(encoding='utf8'))
    rows=[b['rows']for b in data['groups']if b['category']=='Village']
    wagon()
    roadsides(world,rows)
    fieldwork(world,rows)

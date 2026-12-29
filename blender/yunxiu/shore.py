"""A natural lip to the creek, loose stone courses and non-playable distant ridges."""
from pavilions import *

def boulder(g,p,w,h,d,tint,wet=False,n=7,turn=0.):
    rnd=g.rng
    vs=[]
    for i in range(n):
        a=(i+rnd.uniform(-.216,.216))*tau/n+turn
        vs.append(P(cos(a)*.5*w*rnd.uniform(.81,1.16),rnd.uniform(-.061,.076)*h,sin(a)*.5*d*rnd.uniform(.82,1.12)))
    drift=ring(rnd.random()*tau)*min(w,d)*rnd.uniform(.047,.193)
    layers=[(-.58,.823),(-.27,1.),(.211,.944),(.471,.687)]
    if h>2.:layers=[(-.533,.962),(-.326,1.),(.053,.82),(.31,.968),(.448,.804),(.546,.604)]
    rings=[]
    for j,(y,r) in enumerate(layers):
        rings.append([p+q*(r*rnd.uniform(.84,1.085))+Y*y*h+drift*y for q in vs])
    for j in range(len(layers)-1):
        for i in range(n):
            v=[rings[j][i-1],rings[j][i],rings[j+1][i],rings[j+1][i-1]]
            c=vary(tint,(.68+.408*j/len(layers))*rnd.uniform(.784,1.211))
            if j==0 and wet:c=vary('465951',rnd.uniform(.812,1.194))
            u=safe(vs[i]-vs[i-1],X)
            for f in ([v[0],v[1],v[2]],[v[0],v[2],v[3]]):
                g.face(f,'Fieldstone',c,vs[i-1]+vs[i],u)
    g.face(rings[-1],'Shale',vary(tint,1.26),Y)
    if rnd.random() < (.47 if wet else .32) and w>.169:
        mat=rnd.choice(['93a65c','7d8847','848e56','9c9b59'])
        mid=sum(rings[-1],O.copy())/n+Y*.016
        lip=[q+Y*min(.04,w*.047)for q in rings[-1]]
        for i in range(n):
            if rnd.random()<.325:continue
            a,b=[mid.lerp(q,rnd.uniform(.713,1.02)) for q in [lip[i-1],lip[i]]]
            g.face([a,b,mid],'Moss',mat,Y)
            if rnd.random()<.6:
                g.face([a,b,rings[-2][i].lerp(b,.68)],'Moss',vary(mat,.8),vs[i-1])
def shores():
    for side in (-1,1):
        g=Part('Rocks_West' if side==-1 else 'Rocks_East',folder='00 · 溪岸')
        rand=g.rng.uniform
        seam=3.5+3.25*side
        z=-18.
        while z<20.:
            size=rand(.341,1.106);x=seam-side*rand(.061,.279)
            footpath=side==-1 and -.68<z<1.97 or 1.74<z<4.32
            if footpath:
                z+=.337
                continue
            h=rand(.32,.74)
            base=rand(-.441,-.336)
            large=abs(z)>8.1
            if large and g.rng.random()<.24:
                size*=2.26;h*=1.86
                base+=.224
            boulder(g,P(x,base,z),size*.883,h,size,g.rng.choice(['798283','969486','82817c','9b9a88','7a8277']),True,7)
            if g.rng.random()<.51:
                boulder(g,P(x-side*size*.462,-.456,z+size*.361),size*.433,rand(.171,.386),size*.612,'7f7774',True,6)
            if rand(0,1)<.874 and not large:
                boulder(g,P(seam+side*rand(.011,.111),-.028,z+.244),rand(.137,.374),rand(.074,.191),rand(.168,.439),'aa9a80',False,6)
            z+=size*.806
    g=Part('Rocks_Ford',folder='00 · 溪岸')
    for x,z,r in [(4.88,7.47,.591),(5.37,7.93,.343),(1.889,-6.221,.832),(1.426,-5.901,.388),(6.064,-4.27,.464),(1.383,5.735,.27),
                  (2.74,-14.355,1.323),(3.64,-14.586,1.224),(4.781,-14.674,1.416),(5.121,-15.17,1.961)]:
        boulder(g,P(x,-.419,z),r,r*.735,r*1.361,'858989',True,8)

def hem():
    g=Part('Valley_Hem',folder='07 · 山帷')
    # This ground is outside the old playable rectangle. A darkening bank
    # below the existing floor hides the join when looking back from a doorway.
    for x0,x1 in [(-52,.248),(6.752,19.2),(19.2,89.)]:
        for s in [-1,1]:
            a=14.39 if x1<20. else 15.97
            g.face([P(x,-.016,z*s) for x,z in [(x0,a),(x1,a),(x1,53.),(x0,53.)]],'Grass','95ac68',Y,X)
    g.face([P(x,-.01,z)for x,z in [(-55,-16.),(-19.19,-16.),(-19.19,16.),(-55,16.)]],'Grass','95ac68',Y,X)
    for side in [-1,1]:
        for j in range(3):
            g=Part('Valley_'+('South' if side>0 else 'North')+str(j),folder='07 · 山帷')
            rnd=g.rng.uniform
            x=-37.
            while x<93.:
                w=rnd(3.17,7.65)+j*2.02
                z=side*(16.41+j*8.51+rnd(.738,6.72))
                y=1.47+1.23*sin(x*.29)+j*2.347
                if x<8. and x>0. and j<2:y*=.329
                if 26.<x<39. and j==0:y*=.54
                if j==2:y+=3.*sin(x*.138)+rnd(1.1,7.1)
                h=max(.422,y)*1.32
                boulder(g,P(x,h*.378-.19,z),w,h,w*.78,g.rng.choice(['637570','687576','778487','5e6e66','76808c']),n=8)
                x+=w*rnd(.412,.809)
    g=Part('Valley_Sunset',folder='07 · 山帷')
    for i in range(39):
        p=P(g.rng.uniform(-38.,-22.),0.,g.rng.uniform(-29.,29.))
        h=g.rng.uniform(3.5,13.1)
        boulder(g,p+Y*h*.355,8.32,h,8.04,g.rng.choice(['657175','666f7f','838b8b']),n=7)

def roadside():
    g=Part('Verge_Pavers',folder='04 · 井巷')
    # Broken kerb, short flagstones over the dirt, small fragments and
    # drainage below the wet-wheel landing. Nothing over the first 4 cm.
    def edge(x,z,length,step,side):
        count=ceil(length/step);rng=g.rng
        for j in range(count):
            if rng.random()<.243:continue
            p=P(x+j*step,.002,z+side*rng.uniform(.058,.271))
            g.stone(p,step*rng.uniform(.578,1.31),.026,rng.uniform(.14,.248),'Slab',rng.choice(['ada69a','a39887','8f8b85','9e9588']),.135,rng.uniform(-.26,.26))
    for s in (-1,1):
        for x,w in [(-8.65,3.4),(-2.,2.07),(6.989,4.02),(11.41,4.66)]:
            edge(x,3.+s*.876,w,.474,s)
    for p in [P(-.713,.009,1.362),P(-.479,.006,.921),P(-.195,.006,.558),P(-1.026,.007,1.684),P(-1.513,.006,2.056),
              P(-7.176,.0,2.368),P(-6.547,.004,2.345),P(8.543,.0,.09),P(8.466,.002,-.447),P(8.386,.003,-.865)]:
        g.stone(p,.61,.024,.422,'Slab',g.rng.choice(['b1a796','bab19d','c0b39e']),.21,g.rng.uniform(-.547,.072))
    for s in (-1,1):
        for j in range(6):
            g.stone(P(-4+s*(1.642+.172*j),.008,1.076+j*.036),.191,.059,.233,'Fieldstone',MORTAR,.149)
    g=Part('Verge_Lamps',folder='04 · 井巷')
    # Fixed lights are confined to the existing fence and drying rack plots.
    for x,z,h in [(-5.123,4.931,1.025),(7.654,4.671,.86),(9.681,.966,.88),(-7.14,1.352,.934)]:
        p=P(x,0,z)
        g.stone(p+Y*.091,.368,.174,.351,'Slab',GRANITE)
        g.plank(p+Y*(h*.479),(.176,h*.783,.173),'Shale',SLATE)
        g.plank(p+Y*(h-.184),(.344,.063,.31),'Shale',GRANITE)
        lantern(g,p+Y*h,.782,'ffb14e',True,False)
        g.rod(p+Y*(h+.161),p+Y*(h+.274),.328,'Shale',INK,4,.123,turn=pi/4)
        finial(g,p+Y*(h+.265),.54)

"""Keel, lapstrake planks, woven awnings and hand-bound cargo."""
from towncraft import *
BOATS=['Barge','BargePassenger','BargeSalt']

def hull(g,i):
    def shell(t,h,side):
        arch=abs(t)**3
        x=t*(2.876+h*.362)
        return P(x,-.254+.688*h+.283*arch*(1.+.229*t),side*(.697+.321*h)*(1.-.751*arch))
    for j in range(-11,11):
        a=j/11;b=(j+1)/11
        for side in (-1,1):
            for k in range(5):
                tone=vary([DEEP,WALNUT,TEA,DEEP,'714a3c'][k],g.rng.uniform(.923,1.154))
                p,q,r,s=shell(a,k/5,side),shell(b,k/5,side),shell(b,(k+1)/5,side),shell(a,(k+1)/5,side)
                g.face([p,q,r,s],'Teak',tone,Z*side,X)
                g.beam(s,r,.023,.021,'Teak',DEEP)
            p,q=shell(a,1.,side),shell(b,1.,side)
            g.beam(p,q,.118,.116,'Lacquer',[WINE,WALNUT,DEEP][i])
            g.beam(p+Y*.053,q+Y*.053,.026,.115,'Bronze',BRASS)
            if j%3==0:
                g.beam(p-Y*.211-Z*.061*side,p+Y*.129,.081,.077,'Teak',CEDAR)
                g.plank(p+Y*.083,(.12,.053,.14),'Cut',TEA)
            for sign in (-1,1):
                e,f=(p,q) if sign>0 else (shell(a,0.,side),shell(b,0.,side))
                mid=project(shell(a,.97 if sign>0 else 0.,1),shell(a,.97 if sign>0 else 0.,-1),.5)
                mid1=project(shell(b,.97 if sign>0 else 0.,1),shell(b,.97 if sign>0 else 0.,-1),.5)
                g.face([e,f,mid1,mid],'Teak',vary(OAK,.829+.172*g.rng.random()),Y*sign,Z)
        a0=shell(a,1.,1);a1=shell(a,1.,-1)
        g.beam(a0-Y*.019,a1-Y*.019,.042,.017,'Lacquer',DEEP)
    for sign in [-1,1]:
        p=shell(sign,1.,1);q=shell(sign,1.,-1)
        g.face([p,q,shell(sign,0.,-1),shell(sign,0.,1)],'Teak',DEEP,X*sign)
        g.beam(p,q,.131,.143,'Lacquer',WINE)
        top=p.lerp(q,.5)+Y*.251
        g.beam(top-Y*.353,top,.149,.177,'Teak',WALNUT)
        for h in [.063,.101,.141]:
            g.plank(top-Y*h,(.222,.031,.211),'Woven',FLAX)
    for j in range(2):
        q=P(2.254,.592,.537-j*1.074)
        g.beam(q,q+Y*.217,.1,.11,'Teak',DEEP)
        line(g,q+Y*.172,P(3.171,.825,0),.084,.024)
    g.beam(P(-2.559,.813,-.449),P(-3.227,-.181,-.689),.142,.067,'Teak',OAK)

def awning(g,i):
    shift=-.362 if i!=2 else -.864
    length=[2.832,3.077,1.899][i]
    colors=['41475f','793b32','a57547']
    def arc(t,x):
        return P(shift+x*length,.592+1.166*sin(pi*t),.949*cos(pi*t))
    for j in range(14):
        a=j/14;b=(j+1)/14
        for k in range(6):
            x=k/6-.5;y=x+1/6
            tone=colors[i]
            if i==1 and k in [0,5]:tone='b79465'
            if i==0 and k in [2,5]:tone='676561'
            p,q,r,s=arc(a,x),arc(b,x),arc(b,y),arc(a,y)
            g.face([p,q,r,s],'Woven' if i==2 else 'Reed',vary(tone,g.rng.uniform(.851,1.066)),Y+Z*cos(a*pi)*3.,X)
            if j%2==0:g.beam(p,s,.025,.028,'Woven',vary(tone,1.126))
        for k in [-.5,-.259,.006,.259,.5]:
            g.beam(arc(a,k),arc(b,k),.061,.072,'Teak',FLAX if i!=1 else GOLD)
    for k in [-.5,.5]:
        x=shift+k*length
        for d in [-1,1]:
            g.plank(P(x, .53,.904*d),(.123,.286,.116),'Teak',WALNUT)
        g.plank(P(x,1.524,0),(.078,.077,1.237),'Teak',WALNUT)
        if i==1:
            for j in [-1,0,1]:
                p=P(x+(.03 if k>0 else -.03),1.531+.064*(1-abs(j)),.414*j)
                g.plank(p-Y*.121,(.027,.334,.401),'Silk',CINNABAR)
                g.plank(p-Y*.247,(.037,.032,.403),'Silk',GOLD)
    for d in [-1,1]:
        g.plank(P(shift,.547,.947*d),(length+.14,.171,.093),'Teak',CEDAR)
        if i!=2:
            p=P(shift,.877,.984*d)
            for x in [-.72,0,.72]:
                g.plank(p+X*x,(.491,.405,.068),'Lacquer',DEEP)
                g.plank(p+X*x+Z*.041*d,(.452,.349,.02),'Window',CREAM)
                g.plank(p+X*x+Z*.059*d,(.031,.371,.034),'Teak',CEDAR)
                g.plank(p+X*x+Z*.057*d,(.471,.021,.03),'Teak',CEDAR)
            g.plank(p+Y*.229,(2.117,.081,.104),'Teak',DEEP)

def barge(g,i):
    hull(g,i)
    awning(g,i)
    # Bow light, rope collar and steering pole
    q=P(1.771,.496,-.637)
    pole(g,q,1.35,.056,True)
    g.beam(q+Y*1.257-X*.138,q+Y*1.257+X*.513,.049,.052,'Teak',WALNUT)
    hanging(g,q+Y*1.257+X*.353,.359,.881,'ff933e',i==1)
    g.rod(P(-2.642,.998,.412),P(1.751,.341,.945),.027,'Teak',OAK,7)
    if i==2:
        for k in range(2):
            for j in range(3):
                c=P(.498+k*.762,.668,.52*j-.514)
                g.plank(c,(.682,.451,.495),'Woven',vary(FLAX,.76+.26*g.rng.random()))
                for s in [-1,1]:
                    g.plank(c+X*.185*s,(.043,.475,.511),'Teak',WALNUT)
        for j in [-1,1]:
            c=P(.776,1.096,.284*j)
            g.plank(c,(.712,.396,.519),'Teak',OAK)
            g.plank(c,(.083,.412,.537),'Woven',CREAM)
    elif i==1:
        g.plank(P(1.494,.533,.134),(.339,.178,1.312),'Teak',OAK)
        jar(g,P(2.217,.511,.228),.193,.386,'678e8d')
    else:
        for j in range(3):
            basket(g,P(1.385+.332*j,.456+j*.024,.441-.124*(j%2)),.218,.392,FLAX,j==1)
    for d in [-1,1]:jar(g,P(-2.187,.513,d*.196),.181,.342,'7e7e9e')

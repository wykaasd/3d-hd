"""Rock revetment beneath the western weir. No change to the land/water masks."""
from shore import boulder
from timber import *

def rushes(g,p,tall,s):
    hue=g.rng.choice(['738a54','517548','698746','93a845','95a366'])
    for j in range(14):
        e=ring(tau*j/14+.031*cos(j))
        a=p+e*g.rng.uniform(.008,.109)
        theta=g.rng.uniform(.113,.32)*s
        width=Y.cross(e)*g.rng.uniform(.021,.062)*s
        h=tall*g.rng.uniform(.489,1.079)
        q=a+Y*h*.45+e*theta*.271
        tip=a+Y*h+e*theta
        g.face([a-width*.61,a+width*.61,q+width,q-width],'Moss',vary(hue,.782),e)
        g.face([q-width,q+width,tip],'Moss',vary(hue,g.rng.uniform(.956,1.44)),e)
        if j%5==0 and h>.339:
            g.rod(tip-Y*.017,tip+Y*h*.17+e*.029,.019,'Reed',FLAX,5,.009)

def revetment(g):
    rng=g.rng
    def k(t):return min(1.,max(0.,t))
    for side in [-1,1]:
        # Declination follows the end of the existing grade plane.
        def stretch(z):
            end=-7.301 if side<0 else 9.701
            return k((z-(end-3.))*side*1.14+.25)
        def limit(z):
            return .089+.159*sin(z*1.172)+.06*cos(z*3.48)+k((z-5.6)*.14)*.92 if z>0 else .063+.116*cos(z*1.15)
        t=2.521
        n=0
        while t<20.6:
            n+=1
            size=rng.uniform(.717,1.197)
            z=side*(t+size*.5)
            bank=limit(z)
            drop=stretch(z)*.19
            height=.212-drop
            # Laid courses beneath the turf. Slabs interlock against the old
            # grade, then resume a rough face between the clumps of rushes.
            g.plank(P(bank-.24,height-.517,z),(.84,.91,size+.042),'Ashlar','766e65',fade=.22)
            g.stone(P(bank-.183,height-.119,z),.831,.275,size+.125,'Slab',
                rng.choice(['87877e','928c7e','9a8f7b','786e66']),.104,rng.uniform(-.185,.185))
            r=rng.uniform(.327,.716)
            a=P(bank+.195,-.25,z)
            if t>6 and rng.random()<.51:r*=1.572
            h=r*rng.uniform(.723,1.259)
            boulder(g,a,r*1.21,h,r*1.37,rng.choice(['8b8874','7e796b','979385','a39c81']),True)
            if n%3!=0:
                boulder(g,a+P(r*.486,-.099,r*.511),r*.677,r*.476,r*.594,'887a69',True,6)
            if n%2:
                rushes(g,P(bank-.421,height-.066,z),rng.uniform(.29,.651),1.)
            if t>3.42 and t<10.89:
                rushes(g,P(bank+.249,-.421,z+.351),rng.uniform(.53,.947),1.04)
            if t<7.36 and n%3!=0:
                boulder(g,P(bank-.714,height-.049,z),r*.654,r*.424,r*.782,'9a9182',False,6)
            t+=size
        for j in range(4):
            p=P(-.144,.199,side*(2.708+.488*j))
            g.rod(p-Y*.69,p+Y*.314,.089,'Teak',CEDAR,8,.077)
            g.rod(p+Y*.295,p+Y*.316,.081,'Cut',OAK,8)
            for i in range(3):
                g.rod(p+Y*(.173-.041*i),p+Y*(.201-.041*i),.095,'Woven',FLAX,8)
            if j:line(g,p+Y*.139,p+Y*.139-Z*.488*side,.066,.014)
    # Low verge plants on the town side. The central thoroughfare stays clear.
    for side in [-1,1]:
        for n in range(22):
            t=rng.uniform(3.013,8.731)
            p=P(10.23+rng.uniform(-.064,.384),.117,t*side)
            if n%4==0:boulder(g,p,rng.uniform(.392,.58),.347,.478,'918e72',False,6)
            else:rushes(g,p,rng.uniform(.252,.606),.76)
        for n in range(4):
            t=side*(3.1+1.07*n)
            boulder(g,P(9.913,-.255,t),.536,.472,.652,'89826c',True)
            if n%2:rushes(g,P(9.558,-.415,t+.169),.821,.982)

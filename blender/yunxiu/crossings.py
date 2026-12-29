"""West bridge, central stone arch, plank footbridge and Tingyu's covered passage.
Local X is the travel axis. Each instance receives exact span and crown from layout.
"""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from paifang import *
from reedbank import revetment

def reach(table,x):
    for a,b in zip(table,table[1:]):
        if a[0]<=x<=b[0]:
            t=between(x,a[0],b[0]);t=t*t*(3.-2.*t)
            return a[2]+(b[2]-a[2])*t+.35
    raise ValueError(x)

def stone_point(g,p,lantern_top=False):
    g.plank(p+Y*.037,(.332,.382,.336),'Slab','8c8791')
    g.plank(p+Y*.238,(.368,.071,.353),'Slab','b2aca4')
    g.plank(p+Y*.567,(.233,.698,.236),'Slab','a39c93',fade=.12)
    g.plank(p+Y*.811,(.258,.087,.253),'Shale','797784')
    g.plank(p+Y*.917,(.326,.121,.321),'Slab','c1bdb3')
    if not lantern_top:
        g.lathe(p,[(.956,.136),(1.032,.111),(1.13,.135),(1.246,.055)],'Slab',['999ca4','c8bfb2','aaada7'],8)
        return
    g.plank(p+Y*1.028,(.414,.097,.416),'Teak',DEEP)
    g.plank(p+Y*1.332,(.287,.479,.296),'SilkLamp','ffd27a')
    for x in [-1,1]:
        for z in [-1,1]:
            g.plank(p+P(x*.152,1.339,z*.159),(.037,.536,.037),'Teak',WALNUT)
    for t in (1.136,1.563):
        g.plank(p+Y*t,(.341,.059,.351),'Lacquer',WINE)
        g.plank(p+Y*(t+.029),(.359,.027,.356),'Bronze',BRASS)
    g.plank(p+Y*1.616,(.529,.076,.53),'Shale',INK)
    g.rod(p+Y*1.649,p+Y*1.859,.399,'Tile',SLATE,4,.086,turn=pi/4)
    finial(g,p+Y*1.839,.83,GOLD)

def arch(g,length,width):
    def rise(x):return 1.36*(1.-(x/length)**2)
    def station(x,z):return P(x,rise(x),z)
    def core(t,d,edge=0.):
        depth=1.36*(1.-(t*.82)**2)-.734-1.72*abs(t)**3.4
        return P(t*length,depth+edge,d*width)
    slices=2*round(length/.316)
    for i in range(slices):
        a,b=2*i/slices-1,2*(i+1)/slices-1
        x0=a*length;x1=b*length
        # Continuous backing below individually chamfered slabs, no visible seams
        # to the water even at the crown or along the outer strips of paving.
        g.face([station(x0,-width),station(x1,-width),station(x1,width),station(x0,width)],
            'Slab','585963',Y)
        g.face([core(a,-1),core(b,-1),core(b,1),core(a,1)],'Ashlar','858087',-Y)
        for side in [-1,1]:
            w=side*width
            c,d=core(a,side),core(b,side)
            p,q=station(x0,w),station(x1,w)
            g.face([p,q,d,c],'Ashlar','82858c',Z*side)
            # Individual voussoirs at the soffit. Shorter at the top of the arch.
            t=vary('9c9592',g.rng.uniform(.823,1.144))
            g.beam(c+Y*.106,d+Y*.106,.313,.314,'Slab',t)
            g.beam(p-Y*.151,q-Y*.151,.214,.164,'Fieldstone','bcb3ae')
            g.beam(p-Y*.279,q-Y*.279,.074,.194,'Shale','7c7470')
        z=-width
        total=5 if i%2 else 6
        for k in range(total):
            span=width*.4*(.5 if total==6 and k in [0,5] else 1.)
            p=station(x0,z+span*.5);q=station(x1,z+span*.5)
            center=(p+q)*.5
            path=(q-p).normalized()
            normal=Z.cross(path)
            tint=g.rng.choice(['999a9c','a2a1a1','969495','acaaa3','a19d98','9f9a91'])
            g.plank(center-normal*.064,((p-q).length-.011,.137,span-.012),'Slab',tint,(path,normal,Z))
            z+=span
    for k in [-1,1]:
        g.plank(P(k*(length-.378),-.814,0),(.741,1.461,2*width+.02),'Ashlar','777469')
        g.plank(P(k*(length-.477),-.251,0),(.914,.335,2*width+.14),'Slab','9e9c95')
    for side in [-1,1]:
        z=(width-.157)*side
        n=6 if length<6 else 8
        for k in range(n+1):
            p=station(length*(2*k/n-1),z)
            stone_point(g,p,k in [0,n] or (n==8 and k==n//2))
            if k==0:continue
            q=station(length*(2*(k-1)/n-1),z)
            g.beam(p+Y*.115,q+Y*.115,.144,.244,'Slab','adaaa2')
            g.beam(p+Y*.737,q+Y*.737,.115,.171,'Slab','b5b0a5')
            g.beam(p+Y*.691,q+Y*.691,.053,.184,'Shale','928779')
            for j in [1,2,3]:
                t=p.lerp(q,.25*j)
                g.plank(t+Y*.411,(.073,.561,.089),'Fieldstone','a5a29c')
            c=p.lerp(q,.5)
            g.rod(c+Y*.409-Z*.061,c+Y*.409+Z*.061,.124,'Slab','9d978c',4)
            disk(g,c+Y*.409+Z*side*.068,.062,BRASS,n=7)
        g.plank(P(0,.979,width*side),(.601,.416,.382),'Slab','7d7e82')
        disk(g,P(0,.989,(width+.195)*side),.149,BRASS,n=10)
        disk(g,P(0,.989,(width+.239)*side),.085,JADE,n=8)

def boards(g,length,width,covered):
    count=round(length*2/.274)
    for j in range(count):
        x=length*(2*(j+.5)/count-1)
        g.plank(P(x,-.086,0),(length*2/count-.011,.169,width*2),'Teak',vary(OAK,g.rng.uniform(.71,1.167)),grain=Z,fade=.171)
        for side in [-1,1]:
            g.rod(P(x,-.017,side*(width-.493)),P(x,.002,side*(width-.493)),.028,'Bronze',DEEP,6)
    for k in range(-2,3):
        g.plank(P(0,-.242,k*(width-.271)*.5),(length*2,.217,.271),'Teak',WALNUT)
        p=X*k*(length*.431)
        g.plank(p-Y*.394,(.302,.187,2*width+.089),'Teak',CEDAR)
        for side in [-1,1]:
            q=p+Z*side*(width-.357)
            g.rod(q-Y*2.126,q-Y*.391,.178,'Teak',DEEP,10,.162)
            g.beam(q-Y*1.316,p-Y*.412,.17,.163,'Teak',WALNUT)
            for j in range(3):
                g.rod(q-Y*(.493+.063*j),q-Y*(.543+.063*j),.181,'Woven',FLAX,10)
    for side in [-1,1]:
        dt=(width-.19)*side
        guard(g,P(-length+.142,0,dt),P(length-.142,0,dt),1 if covered else 0,8,h=.911)
        if not covered:
            for d in [-1,1]:
                o=P(d*(length-.169),0,dt)
                g.rod(o-Y*.232,o+Y*.958,.106,'Teak',DEEP,8)
                lantern(g,o+Y*1.139,.89,'ffa24a',True,False)
                g.rod(o+Y*1.32,o+Y*1.477,.22,'Shale',INK,6,.108)

def colonnade(g):
    # The covered span fades as a unit, separately from the floor.
    for i in [-2,-1,0,1,2]:
        x=2.4*i
        g.plank(P(x,3.245,0),(.199,.189,5.562),'Lacquer',WINE)
        g.plank(P(x,3.394,0),(.155,.103,5.781),'Teak',DEEP)
        for side in [-1,1]:
            p=P(x,0,2.061*side)
            post(g,p,3.054,.141,CINNABAR)
            bracket(g,p+Y*3.052,1.1,JADE)
            for d in [-1,1]:corner_brace(g,p+Y*2.214,d,JADE,.916)
            g.beam(p+Y*2.594,p+Y*3.211-Z*.694*side,.123,.138,'Lacquer',CEDAR)
            hanging(g,p+Y*3.273+Z*side*.497,.661,1.123 if i%2==0 else .96,'ff8331' if i%2==0 else 'ffb751',i%2!=0)
    for s in [-1,1]:
        for h,th,col in [(2.913,.164,WINE),(2.999,.037,GOLD),(3.251,.147,DEEP)]:
            g.plank(P(0,h,s*2.052),(10.622,th,.226),'Lacquer',col)
        for i in range(-4,5,2):
            g.plank(P(i*1.2,3.125,s*2.052),(.231,.276,.319),'Lacquer',JADE)
        for end in [-1,1]:bell(g,P(5.569*end,3.808,s*2.971),1.079)
    roof(g,O,11.371,6.021,3.542,1.193,'475267',WINE,.628,.814,.239,2)
    for j in [-1,1]:
        c=X*j*4.796
        g.plank(c+Y*3.836,(.162,.249,2.01),'Lacquer',JADE)
        for d in [-1,1]:
            g.beam(c+Y*3.411+Z*d*1.847,c+Y*4.521,.154,.181,'Lacquer',WINE)
            g.plank(c+Z*.758*d+Y*3.696,(.151,.63,.163),'Teak',CEDAR)

def main():
    reset('--gray' in sys.argv)
    layout=json.loads((Root/'layout.json').read_text(encoding='utf8'))
    table=layout['river']
    arch(Part('WestArch',P(0,.19,0),folder='拱桥'),5.,2.5)
    arch(Part('ClearArch',P(0,.19,9),folder='拱桥'),reach(table,182.),2.75)
    boards(Part('OldPier',P(19,.19,0),folder='西河板桥'),reach(table,135.),2.27,False)
    boards(Part('TingyuPlanks',P(19,.19,9),folder='听雨廊桥'),reach(table,235.),2.27,True)
    revetment(Part('Weir',P(37,0,3),folder='河岸'))
    colonnade(Part('TingyuEaves',P(19,.19,9),folder='听雨廊桥'))
    publish('yunxiu_crossings',P(17.488,1.671,9.81),21.29,.491,-.461)
if __name__=='__main__':main()

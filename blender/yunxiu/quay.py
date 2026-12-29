"""Working Qinghe harbour. Three steps onto the pier and a brass-inlaid landing."""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from paifang import *
from reedbank import rushes
from shore import boulder

def cleat(g,o,h=.426,r=.106):
    g.rod(o-Y*.171,o+Y*h,r,'Teak',WALNUT,9,r*.811)
    g.rod(o+Y*h,o+Y*(h+.038),r*1.11,'Cut',TEA,9)
    for k in [0,1,2]:
        a=o+Y*(h-.089-.031*k)
        g.rod(a,a+Y*.029,r*1.066,'Woven',FLAX,9)
    g.beam(o+Y*h*.548-X*.179,o+Y*h*.548+X*.179,.059,.067,'Bronze',DEEP)

def loop(g,o,scale=1.):
    for j in range(3):
        c=o+Y*j*.035*scale
        for i in range(18):
            def q(k):
                t=tau*k/18
                return c+P(.298*cos(t),.017+.008*sin(t*3.),.249*sin(t))*scale
            g.rod(q(i),q(i+1),.024*scale,'Woven',FLAX if i%3 else 'c79862',6,cap=False)

def landing(world):
    g=Part('Wharf_Deck',folder='01 · 石埠与木栈')
    for i,f in enumerate(world['floors'][1:],1):
        if i<4:
            # The capstones of the real quay are at .19. A 9 mm lip on the
            # first twelve boards keeps the deck above the actual shore mesh.
            f=dict(f,y=.199)
        axis='z' if i<7 or i==8 else 'x'
        floorboard(g,f,axis,.248 if i==8 else .281,rich=(i in [2,5,8]),pile_foot=-1.261)
        at,delta,length,span,u,v=frame(f,axis)
        if i in [7,8,9]:
            for side in [-1,1]:
                g.beam(at(0,side*.492)-Y*.133,at(1,side*.492)-Y*.133,.191,.089,'Teak',WALNUT)
                g.beam(at(0,side*.492)-Y*.053,at(1,side*.492)-Y*.053,.039,.107,'Lacquer',GOLD)
            # Piles and slant struts continue through the water.
            n=max(2,round(length/1.71))
            for j in range(n):
                t=(j+.5)/n
                for side in [-1,1]:
                    p=at(t,.396*side)
                    g.beam(p-Y*1.119,p+v*side*.194+u*.447-Y*.242,.094,.132,'Teak',CEDAR)
                    g.beam(p-Y*1.119,p+v*side*.194-u*.447-Y*.242,.094,.132,'Teak',CEDAR)
                    g.rod(p-Y*.821,p-Y*.571,.145,'Teak',DEEP,8,.132)
                    for w in range(3):
                        q=p-Y*(.533+w*.037)
                        g.rod(q,q+Y*.039,.141,'Woven','ae8663',8)
    g=Part('Wharf_Rails',folder='01 · 石埠与木栈')
    for x,z,reach in [(172,73.66,1.077),(182,74.64,1.125),(192,72.72,1.077)]:
        for s in [-1,1]:
            a=P(x+reach*s,.19,z+.06)
            b=P(x+reach*s,.62,77.397)
            guard(g,a,b,0,3 if x!=182 else 2,.737)
            # Long coping on either side of the stair stringers.
            g.beam(a+Y*.031,b+Y*.031,.083,.132,'Teak',WALNUT)
            p=P(x+s*1.861,.199,z-.258)
            cleat(g,p)
            cleat(g,p-Z*1.722)
            line(g,p+Y*.293,p+Y*.293-Z*1.722,.103,.021)
            if (x==172 and s<0) or (x==192 and s>0):loop(g,p-X*s*.419-Z*.335)
    for a,b in [(173.23,179.41),(184.6,190.73)]:
        guard(g,P(a,.62,77.622),P(b,.62,77.622),1,5,.806)
        guard(g,P(a,.62,79.719),P(b,.62,79.719),2,4,.398)
    for x in [170.96,193.04]:
        guard(g,P(x,.62,77.619),P(x,.62,79.68),0,2,.751)
    for x in [179.607,184.393]:
        guard(g,P(x,.62,79.941),P(x,.62,81.586),2,1,.379)
    for x,z in [(171.33,79.28),(192.71,77.97),(179.98,81.13)]:
        basket(g,P(x,.621,z),.263,.392,'bf915a',True)
    loop(g,P(192.56,.627,79.361),.963)
    loop(g,P(184.041,.627,81.144),.844)

def compass():
    # Brass and blue enamel, inlaid flush enough for the cloth shoes.
    g=Part('Wharf_Lotus',folder='02 · 回灯台')
    p=P(182,.631,79.77)
    g.rod(p-Y*.009,p,1.216,'Teak',WALNUT,40)
    for k in range(32):
        t=k*tau/32;n=(k+1)*tau/32
        for r,d,metal in [(1.196,.041,BRASS),(1.073,.024,GOLD),(.386,.018,GOLD)]:
            a=p+ring(t)*r;b=p+ring(n)*r
            g.beam(a,b,.015,d,'Bronze',metal)
        c=p+ring(t)
        g.beam(p+ring(t)*1.086,p+ring(t)*(1.181 if k%2==0 else 1.141),.019,.024,'Bronze',GOLD)
        if k%2==0:
            r=1.031 if k%4==0 else .778
            d=ring(t)
            a=p+d*.224+Y*.007;b=p+d*r+Y*.007
            for s in [-1,1]:
                q=p+ring(t+s*pi*.053)*.467+Y*.01
                g.face([a,q,b],'Bronze',GOLD if s==1 else BRASS,Y)
            disk(g,p+ring(t+.098)*.998+Y*.006,.024,CREAM,n=6,axis=Y)
    g.rod(p,p+Y*.014,.271,'Porcelain',JADE,20)
    g.rod(p+Y*.01,p+Y*.019,.156,'Bronze',GOLD,20)
    for s in [-1,1]:
        for k in range(8):
            c=p+X*s*(1.832+.1*cos(k*pi))+Z*(k-3.5)*.416
            g.plank(c,(.111,.015,.111),'Bronze',BRASS,basis(pi/4))

def festival():
    g=Part('Wharf_Lanterns',folder='03 · 灯市')
    for x in [171.05,179.88,184.12,192.95]:
        inner=175<x<190
        c=P(x,.62,77.71)
        h=3.691 if inner else 3.352
        s=1 if x<182 else -1
        post(g,c,h,.111,CEDAR)
        g.rod(c-Y*1.58,c+Y*.112,.181,'Teak',DEEP,10,.153)
        for j in range(3):
            t=c+Y*(.61+j*.331)
            g.rod(t,t+Y*.053,.122,'Bronze',BRASS if j==1 else GOLD,10)
        finial(g,c+Y*h,1.12)
        tip=c+Y*(h-.379)
        g.beam(tip-X*.297*s,tip+X*.663*s,.106,.129,'Lacquer',CINNABAR)
        g.beam(tip-Y*.586,tip+X*.447*s,.083,.081,'Teak',WALNUT)
        g.plank(tip+X*.634*s,(.077,.16,.147),'Bronze',GOLD)
        hanging(g,tip+X*.534*s,.589,1.351,'ff932d',False)
        g.plank(tip-X*.184*s-Y*.526,(.194,.877,.037),'Silk',VERDIGRIS)
        for j in [-1,1]:
            g.plank(tip-X*.184*s-Y*(.526+j*.334),(.199,.048,.043),'Silk',GOLD)
    for a,b in [(171.05,179.88),(184.12,192.95)]:
        start=P(a,3.89 if a<175 else 4.21,77.71)
        end=P(b,3.89 if b>190 else 4.21,77.71)
        line(g,start,end,.641,.024,'Woven',WALNUT,24)
        for k in range(7):
            t=.168+k*.664/6.
            p=start.lerp(end,t)-Y*(4.*.641*t*(1.-t))
            hanging(g,p,.392 if k%2==0 else .338,1.047 if k%2==0 else .819,'ff702e' if k%2==0 else 'ffc460',k%2==1)
    for x in [179.68,184.32]:
        p=P(x,.62,81.55);s=-1 if x<182 else 1
        post(g,p,1.84,.093,CINNABAR)
        g.rod(p-Y*1.763,p+Y*.03,.182,'Teak',DEEP,9,.124)
        g.beam(p+Y*1.711-X*.094*s,p+Y*1.711+X*.56*s,.084,.094,'Lacquer',WINE)
        finial(g,p+Y*1.839,1.035,GOLD)
        hanging(g,p+Y*1.687+X*.412*s,.355,1.086,'ffbe57',True)

def margin():
    g=Part('Wharf_Shoal',folder='01 · 石埠与木栈')
    def shoreline(x):
        rows=[[161,74],[172,71],[183,72],[198,69],[212,67]]
        for a,b in zip(rows,rows[1:]):
            if a[0]<=x<=b[0]:
                t=between(x,a[0],b[0]);t=t*t*(3.-2.*t)
                return a[1]+(b[1]-a[1])*t
    for a,b in [(166,169.65),(174.37,179.59),(184.51,189.62),(194.29,197.85)]:
        x=a
        while x<b:
            z=shoreline(x)
            r=g.rng.uniform(.292,.868)
            p=P(x,-.296,z+.372+g.rng.random()*.129)
            boulder(g,p,r,.712*r,r*1.162,g.rng.choice(['806d60','957968','8a8c84']),True)
            if g.rng.random()>.27:
                rushes(g,p+P(.16,-.128,-.091),g.rng.uniform(.495,.882),1.031)
            x+=g.rng.uniform(.429,.981)
    for x,z in [(170.19,72.183),(193.732,70.716),(180.27,73.619),(183.76,73.57)]:
        p=P(x,.201,z)
        pole(g,p,.818,.074,True)
        lantern(g,p+Y*1.036,.769,'ffad45',True,False)
        g.rod(p+Y*1.19,p+Y*1.333,.217,'Tile',INK,4,.079,turn=pi/4)
        finial(g,p+Y*1.321,.619,GOLD)

def main():
    reset('--gray' in sys.argv)
    world=json.loads((Root/'trails/wharf/world.json').read_text(encoding='utf8'))
    landing(world)
    compass()
    festival()
    margin()
    publish('yunxiu_quay',P(182,1.714,78.5),22.131,.477,.09)
if __name__=='__main__':main()

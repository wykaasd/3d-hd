"""Occluding skyline beyond the playable land. The western and eastern rivers
remain open. Does not create travel surfaces or change the heightfield."""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from scree import *
from levels import sample
from reedbank import rushes

def ease(a,b,x):
    t=between(x,a,b)
    return t*t*(3.-2.*t)
def riverbank():
    # The near shoreline and boats are unchanged. Beyond the last berth the
    # far bank turns in and out of the haze, framing the southern view.
    def edge(x):return 95.9+1.92*cos(x*.157)+2.86*sin(x*.114)+1.08*sin(x*.562)
    for group in range(6):
        g=Part('Southern_Water_'+str(group+1),folder='01 · 南江')
        rng=g.rng
        x=101.+group*30.
        while x<131.+group*30.:
            z=edge(x)
            size=rng.uniform(3.857,6.471)
            h=rng.uniform(1.361,3.133)
            cap=rng.choice(MOSSY+SHALE)
            base=P(x,-1.253,z)
            block(g,base,size,size*.882,h,rng.choice(BLUES),cap,n=7,moss=.75,wet=True)
            t=base+P(.28,-.123,3.278)
            block(g,t,size*1.14,size*1.21,h+1.521,rng.choice(BLUES),n=7,moss=.74)
            for j in range(4):
                p=P(x+rng.uniform(-.41,.41)*size,-.759,z-rng.uniform(.221,.638)*size)
                r=rng.uniform(.388,1.893)
                block(g,p,r,r*.831,r*rng.uniform(.52,.862),rng.choice(BANK),n=6,moss=.456,wet=True)
                if j==0:rushes(g,p+P(-.263,.274,-.126),rng.uniform(.677,1.126),1.378)
            x+=size*.727
        # Narrow, taller outcrops behind the line of stone shelves.
        for i in range(4):
            x=104+group*30.+7.34*i
            y=1.84+3.8*cos(x*.101)+1.79*sin(x*.346)
            spire(g,P(x,-.4,edge(x)+9.218),11.449,11.875,8.6+y,True,1.02)
    # A cluster of old marker lights on the opposite rocks.
    for i,(x,z) in enumerate([(151.,92.69),(170.,93.63),(193.42,92.91),(205.2,88.87),(221.,89.7)]):
        g=Part('Southern_Rim_'+str(i+1),folder='01 · 南江')
        p=block(g,P(x,-1.26,z),2.692,2.56,2.14,GRANITE,splinters=1,wet=True,moss=0)
        g.rod(p-Y*.134,p+Y*.651,.448,'Ashlar',GRANITE,7,.297)
        g.plank(p+Y*.729,(.756,.164,.746),'Shale',SLATE)
        lantern(g,p+Y*1.079,1.591,'ffae4c',True,False)
        g.rod(p+Y*1.342,p+Y*1.702,.717,'Tile',INK,4,.158,turn=pi/4)
        finial(g,p+Y*1.686,1.618)
def sidebanks():
    for side in (0,1):
        for section in range(4):
            g=Part('Clumps_'+('West' if not side else 'East')+str(section+1),folder='02 · 清河镇')
            rng=g.rng
            for j in range(7):
                z=-76.02+43.34*section+j*6.014+rng.uniform(-1.,1.)
                if not side and -39.5<z<52.:continue
                if side and (abs(z-43.)<15. or abs(z-3.)<6.):continue
                x=(284.6 if side else 65.9)+rng.uniform(-2.,3.)
                v=1 if side else -1
                y=5.8+9.3*ease(9.,49.,abs(z))
                base=-1.738+ease(26.,62.,-z)*7.
                spire(g,P(x,base,z),rng.uniform(8.,11.3),rng.uniform(6.,9.9),y*rng.uniform(.632,1.076),True,1.07)
                for k in range(2):
                    block(g,P(x-4.63*v,base,z+2.92*k),rng.uniform(4.,7.),rng.uniform(4.,6.9),y*rng.uniform(.218,.482),rng.choice(SHALE),moss=.716)
                if j%2:
                    spire(g,P(x+12.53*v,base,z),17.125,18.49,y*rng.uniform(1.37,2.194),True,1.71)
def rim():
    # Avoid crossing the cut between the real plateau and its distant skyline.
    # Clusters and strata vary in spacing and height on the two slopes.
    for side in [0,1]:
        for section in range(4):
            g=Part('Ridge_'+('East' if side else 'West')+str(section+1),folder='03 · 落霞背岭')
            rng=g.rng
            direction=1 if side else -1
            for k in range(6):
                z=-80.-section*36.4-k*6.251+rng.uniform(-1.497,1.43)
                x=(252.01 if side else 99.93)+rng.uniform(-1.741,2.13)
                # The camera can orbit the forge on the far western ledge.
                # Open a real pass behind it instead of clipping a rock face.
                setback=1.-ease(13.,34.,abs(z+151.8)) if not side else 0.
                x-=setback*9.44
                y=sample(x,max(-220.,z))
                level=ease(72.,183.,-z)
                h=(6.871+level*16.7)*rng.uniform(.39,1.139)*(1.-.742*setback)
                base=max(-2.,y-9.7)
                step=(1.+.318*sin(z*.126+side*1.778))
                spire(g,P(x,base,z),rng.uniform(7.26,12.61),rng.uniform(9.,13.),h*step+y-base,True,3.)
                x+=direction*11.46
                height=(20.+level*34.)*(.888+.214*sin(z*.196)+.124*rng.random())
                spire(g,P(x,-1.831,z),rng.uniform(14.,21.),rng.uniform(14.,17.),height,True,2.)
                if k%2==1:
                    x+=direction*15.794
                    height=(29.+level*48.)*(.793+.381*cos(z*.158+side*3.11)+.094*rng.random())
                    spire(g,P(x,7.,z),23.,26.,height,True,3.)
    for i in range(5):
        g=Part('Ridge_Crown'+str(i+1),folder='04 · 云巅')
        rng=g.rng
        for k in range(6):
            x=84.12+(i*6+k)*6.669
            z=-218.481+3.31*cos(.097*x)+1.382*rng.random()
            pass_depth=1.-ease(5.,24.,abs(x-128.44))
            h=56.111+6.841*sin(x*.225)-27.12*pass_depth
            spire(g,P(x,-.9,z),12.676,15.83,h*rng.uniform(.731,1.13),True,4.)
            if k%2==0:
                flank=9.124*sin(x*.153)+14.7*cos(x*.046)
                spire(g,P(x,8.,z-15.),23.762,24.156,(62.512+flank-19.*pass_depth)*rng.uniform(.83,1.186),True,2.61)
                spire(g,P(x+5.,13.,z-43.),22.787,32.564,(82.114+flank)*rng.uniform(.79,1.054),True,3.74)
def main():
    reset('--gray' in sys.argv)
    riverbank()
    sidebanks()
    rim()
    from massifs import model
    model()
    publish('yunxiu_horizon',P(171.,12.,-124.),248.31,.777,.34)
if __name__=='__main__':main()

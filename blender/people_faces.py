"""青溪肖像。脸、五官及面部细节都围绕同一曲面建立。单位为 cm。"""
from math import tau,sin,cos
from functools import lru_cache
import tangmen as t
from tangmen import SIDE, SKIN, INK, clamp, bump, fade
from people_identity import PORTRAITS
from people_shapes import SHAPES, NOSES, TONES, EYES, MOUTHS
from people_features import Features

class Face(Features):
    def __init__(self, person, row):
        self.p=p=PORTRAITS[person]
        self.tags=p.marks
        self.cowl=row['cut']==1
        self.female=row['body'] in ('girl','granny','aunt')
        self.child=p.build in ('娃','壮童')
        self.aged='老' in self.tags
        self.tone=t.skin=TONES[p.skin]
        self.chin,tip,jaw,angle,cheek,temple,self.power,self.bulge=SHAPES[p.shape]
        self.nose=NOSES[p.nose]
        self.eye=EYES[p.eye]
        self.lip=MOUTHS[p.mouth]
        self.mz=self.chin*.37+88.65+(.34 if self.child else 0)+(.17*self.lip[2])
        self.ear=cheek*.52+temple*.48
        c=self.chin
        self.rings=t.smooth([(c,1.7,3.2,-4.25),(c+.78,tip,7.8,-4.75),
          (c+2.88,jaw,12.47,-3.26), (c+(141.35-c)*.58,angle,16.59,-.69),
          (141.35,cheek,18.37,.47),(148.6,temple,19.04,1),(156,20.2,19.55,1.4),
          (163,19,18.9,1.5),(169.2,15,15.9,1.65),(173.2,8,9,1.8),(174.1,1,1,1.8)],5)
        t.head_w=1.
        t.eyes=p.level

    @lru_cache(maxsize=7500)
    def y(self,x,z):
        half,depth,y0=t.interp(self.rings,z)
        x=abs(x)
        tip,bridge,width,ala,zn=self.nose
        y=y0-depth*t.front(x/half,self.power)
        relief=tip*bump(x,z,0,zn,width,1.65)+bridge*bump(x,z,0,zn+2.78,width*.73,4.36)
        relief+=.77*bump(x,z,ala,zn-.16,1.13,.87)
        relief+=self.bulge*bump(x,z,10.7,141.29,4.75,3.39)
        relief+=.68*bump(x,z,0,self.mz,5.4,1.68)
        relief+=.38*bump(x,z,8.5,self.p.level+4.76,6.11,1.75)
        relief-=.39*bump(x,z,self.p.spacing,self.p.level,5.35,2.74)
        if '窝' in self.tags:relief-=.48*bump(x,z,self.lip[0]+1.05,self.mz+self.lip[1],.88,1.05)
        return y-relief*clamp((half-x)*.56)*clamp((z-self.chin)*.38)

    def point(self,x,z,d=.23):
        return x,self.y(x,z)-d,z

    def line(self,path,r,c,d=.22,m=INK):
        t.g.tube([self.point(x,z,d) for x,z in path],r,c,m,7,1,(0,-1,0),.66)

    def sculpt(self):
        t.part('面部 · Face')
        rows=[]
        for z,rx,ry,cy in self.rings:
            ring=[]
            for i in range(104):
                a=(i-52)*tau/104
                a-=.58*sin(a)
                x=rx*t.spow(sin(a),2/self.power)
                ring.append((x,self.y(x,z) if cos(a)>0 else cy-ry*t.spow(cos(a),2/self.power),z))
            rows.append(ring)
        def tint(pt,i,j):
            x,y,z=pt
            if y>=0:return self.tone
            weight=.7 if '胭' in self.tags else (.36 if self.child or self.female else .18)
            if '戏妆' in self.tags: weight=.58
            a=abs(x)
            blush=weight*bump(a,z,11.55,self.p.level-4.1,4.65,2.74)
            blush+=.29*bump(a,z,0,self.nose[-1]-.1,2.44,1.78)
            blush+=.31*bump(a,z,0,self.mz,4.89,1.31)
            blush+=(.76 if '戏妆' in self.tags else .22)*bump(a,z,10,self.p.level+1.86,5.6,2.5)
            return fade(self.tone,'D04F46',clamp(blush))
        t.g.grid(rows,tint,SKIN)
        for s,_ in SIDE:
            x=s*self.ear
            t.g.orb((x,0,142.05),(3.28,2.99,5.15),self.tone,SKIN,18,10,-s*.15)
            t.g.orb((x+s*1.1,-2.18,142.2),(1.59,.9,2.89),fade(self.tone,'9C3526',.69),SKIN,14,8,-s*.22)
            t.g.orb((x+s*.85,-2.55,141.16),(1.09,.76,1.32),self.tone,SKIN,12,7)
            _,_,_,a,z=self.nose
            self.line([(s*a*u,z+v) for u,v in [(.43,-.77),(.74,-.63),(1,-.67),(1.22,-.49)]],
                      [.04,.16,.124,.016],'924734',.14)
        self.eyes()
        self.mouth()
        self.detail()
        self.beard()
        self.y.cache_clear()


    def beard(self):
        kind=next((k for k in self.tags if k.endswith(('须','髯'))),None)
        if not kind:return
        t.part('须 · Whiskers')
        # Moustache: length, corner drop, thickness and volume.
        span,drop,weight={'弯须':(12.,-1.42,1.36),'八须':(11.7,4.05,1.18),
            '圆髯':(10.6,1.64,1.46),'方髯':(10.9,2.61,1.77),
            '短髯':(8.92,1.38,.88),'山羊须':(8.42,.81,.93),
            '细长须':(11.59,4.75,.95),'蓬须':(13.18,3.69,1.96),
            '分叉须':(11.73,1.43,1.21)}[kind]
        if t.artist in ('宋医官','机弩弟子·五','林伯','陈夫子','锻造弟子'):
            span*=.78
            weight*=.71
        for s,_ in SIDE:
            path=[(.14,2.15),(span*.25,2.41),(span*.52,1.98),
                (span*.77,1.28-.52*drop),(span,-drop)]
            pts=[self.point(s*x,self.mz+z,.77) for x,z in path]
            t.locks(pts,[.29,weight*.81,weight,weight*.75,.035],.82)
        if kind in ('弯须','八须'):return
        breadth,length,tip={'细长须':(6.8,22,.25),'分叉须':(9.9,21,.67),
              '蓬须':(13.8,17,.48),'山羊须':(5.1,11,.1),'方髯':(12.,9,.82),
              '短髯':(8.1,5,.44),'圆髯':(11.83,9,.36)}[kind]
        # Sweep a long beard in front of the three projecting folds of the scarf.
        clearance=5.75 if self.cowl else 1.
        for i in range(-3,4):
            if kind=='分叉须' and i==0:continue
            u=i/3
            v=abs(u)
            x=breadth*u
            z=self.chin+4.62+v*v*(4.19 if breadth>10 else 1.58)
            end=self.chin-length*(1-(.067 if kind=='方髯' else .35)*v*v)
            w=breadth*.274
            dy=2.59*u*u
            side=1 if i>0 else -1
            ride=1.1*sin(i*3.73)
            if kind=='分叉须':
                xend=side*(3+abs(x)*.41)
            else:
                xend=x*tip+ride
            pts=[self.point(x,z,-.47),self.point(x*.97,z-2.04,1.18),
                (x*.88+ride*.39,-17.64+dy-.29*clearance,self.chin-.33),
                (x*.75+ride,-19.68+dy-clearance,(end+self.chin)*.5),
                (xend,-20.57+dy-clearance,end+ride*.77)]
            t.locks(pts,[.71,w*.95,w*1.24,w*.97,.04],.76,shine=i%2==0)
        if kind in ('方髯','蓬须','圆髯'):
            for side,_ in SIDE:
                pts=[self.point(side*x,z,.3) for x,z in [
                     (15.85,141.7),(15.67,138.7),(14.54,135.9),(12.,133.)]]
                pts.append((side*9.12,-16.41,126.83))
                t.locks(pts,[.11,.99,1.85,2.43,.06],.67)

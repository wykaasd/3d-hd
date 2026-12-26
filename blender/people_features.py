from math import sin,cos,pi,sqrt
import tangmen as t
from tangmen import SIDE,SKIN,INK,ENAMEL,fade,clamp
from people_shapes import BROWS, IRIS

class Features:
    def eyes(self):
        p=self.p
        t.part('眼睛 · Gaze')
        ew,upper,lower,lift,power,iris,apex,curve=self.eye
        closed=p.eye=='弯月'
        for s,_ in SIDE:
            ez=p.level
            def lid(u,up):
                h=max(0,1-u*u)
                center=ez+lift*u+curve*h
                return center+h**power*(upper*(1+apex*u) if up else -lower*(1-.18*u))
            def eye(dx,z,grow):
                u=dx/ew
                bulb=.71*max(0,1-u*u-((z-ez-lift*u-curve*(1-u*u))/(upper+.6))**2)
                return self.point(s*(p.spacing+dx),z,.35+bulb+grow)
            if not closed:
                def white(u,v):
                    q=2*u-1
                    return eye(ew*q,lid(q,False)*(1-v)+lid(q,True)*v,0)
                t.g.patch(white,22,8,lambda pt,i,j:fade('FFF6E7','C08477',.41*(i/8)**4+.12*abs(j/11-1)),SKIN,flip=s<0)
                xc=-.44
                zc=ez+.17+curve*.8
                # Clip the iris and the pupil to the two independently drawn lids.
                def disk(r,zbase,layer,hue):
                    def sample(u,v):
                        f=2*u-1
                        dx=xc+r*f
                        h=r*sqrt(max(0,1-f*f))
                        lo=lid(dx/ew,False)+.045
                        hi=lid(dx/ew,True)-.079
                        bot=clamp(zbase-h,lo,hi)
                        top=clamp(zbase+h,lo,hi)
                        return eye(dx,bot+(top-bot)*v,layer)
                    t.g.patch(sample,22,9,hue,ENAMEL,flip=s<0)
                disk(iris,zc,.098,'251A23')
                disk(iris*.84,zc,.158,lambda pt,i,j:fade(IRIS[p.iris],'261729',clamp(i/7)))
                disk(iris*(.63 if self.child else .535),zc+.09,.22,'120F1B')
                for offset,k,v in [(-s*.33,.177,.34),(s*.24,.087,-.51)]:
                    r=iris*k
                    dx=xc+offset*iris
                    low=lid(dx/ew,False)+r+.15
                    high=lid(dx/ew,True)-r-.31
                    if high<low or (upper<1.59 and k<.1):continue
                    t.g.orb(eye(dx,clamp(zc+v*iris,low,high),.28),(r,r*.45,r),'FFFBE2',ENAMEL,10,5)
            for up in ([True] if closed else [True,False]):
                path=[]; widths=[]
                for i in range(23):
                    u=i/11-1
                    path.append(eye(u*ew,lid(u,up),.2))
                    widths.append((.065+.154*(u+1)+.263*(1-u*u))*(1.12 if up and self.female else (1 if up else .4)))
                if up:
                    tail=1.46 if self.female and not self.aged else .64
                    path.append(self.point(s*(p.spacing+ew+tail),ez+lift+tail*(.11 if closed else .78),.47))
                    widths.append(.025)
                t.g.tube(path,widths,'281821' if up else '854335',INK,8)
            if p.eye in ('温','杏','桃花','凤','清','狮','垂','含笑'):
                us=(-.75,-.43,-.08,.31,.58,.87)
                self.line([(s*(p.spacing+u*ew),lid(u,True)+.98+.16*u) for u in us],
                          [.014,.094,.112,.13,.085,.014],fade(self.tone,'73392F',.71))
            if p.eye in ('桃花','猫','圆','杏') and self.female:
                for u in (.74,.89):
                    x=s*(p.spacing+u*ew)
                    z=lid(u,True)
                    t.g.tube([eye(u*ew,z,.23),self.point(x+s*.68,z+.67,.63),self.point(x+s*1.3,z+1.53,.4)],
                             [.24,.186,.016],'312031',INK,6)
        t.part('眉 · Brows')
        x0,x1,h,d,a,w,peak=BROWS[p.brow]
        for s,_ in SIDE:
            pts=[];rs=[]
            for j in range(20):
                u=j/19
                x=x0+u*(x1-x0)
                ss=u/peak if u<=peak else (1-u)/(1-peak)
                arch=ss if p.brow in ('峰','剑','斧') else 1-(1-ss)**2
                z=p.level+h+(u-.5)*d+a*arch
                if p.mouth=='歪笑':z+=s*.68
                z=max(z,lid(clamp((x-p.spacing)/ew,-1,1),True)+1.92)
                r=w*(.21+.84*min(1,u*6)**.5)*(1-.99*u**3.23)
                if '刀眉' in self.tags and s<0 and j in (12,13):r=.04
                pts.append((s*x,z));rs.append(r)
            col=fade(t.hair,'261D23',.26 if self.aged else .07)
            self.line(pts,rs,col,.35)

    def mouth(self):
        t.part('唇 · Lips')
        w,c,gap,b,asym,bow=self.lip
        def lip(u,off,depth=.21):
            q=1-u*u
            z=self.mz+c*u*u+asym*u+q*(off+bow*(-cos(u*5))*.53)
            return self.point(w*u,z,depth)
        if gap>.3:
            t.g.patch(lambda u,v:lip(2*u-1,-gap*v,.23),22,3,'54212B',INK,True)
        if gap>1:
            t.g.patch(lambda u,v:lip((2*u-1)*.82,-gap*(.03+.41*v),.33),19,3,'FFF6E3',SKIN,True)
            if gap>2.5:
                t.g.patch(lambda u,v:lip((2*u-1)*.57,-gap*(.84+.15*v),.34),13,2,'CD6964',SKIN,True)
        tint='BD5050' if self.female and not self.child else 'BF634E'
        def contour(offset,r,hue,depth):
            t.g.tube([lip(i/12-1,offset,depth) for i in range(25)],
                     [.03+r*sin(pi*i/24)**.71 for i in range(25)],hue,SKIN,8,normal=(0,-1,0),flat=.64)
        contour(-gap-b*.66,b*.87,fade(self.tone,tint,.69),.27)
        if self.female and not self.child and not self.aged:contour(.19,b*.64,tint,.274)
        contour(0,.208,'702D30',.432)
        for s,_ in SIDE:
            t.g.orb(lip(s*.98,0,.22),(.23,.19,.206),'863A32',INK,8,5)

    def detail(self):
        t.part('神采 · Character')
        tags=self.tags
        def spot(x,z,r,color):
            t.g.orb(self.point(x,z,.117),(r,.144,r*.95),color,SKIN,10,6)
        if '泪痣' in tags:spot(11.96,self.p.level-3.63,.359,'663629')
        if '颊痣' in tags:spot(-11.24,139.32,.421,'784432')
        if '嘴痣' in tags:spot(6.86,self.mz-.58,.383,'683729')
        if '眉心' in tags or '戏妆' in tags:
            self.line([(0,152.3),(0,153.2),(.18,154.23),(.23,155.02)],[.09,.63,.39,.04],'AC2F32',.24)
        if '雀斑' in tags or '星斑' in tags:
            for s,_ in SIDE:
                for i,(x,z,r) in enumerate([(9.4,140.15,.24),(11.1,140.89,.31),(12.6,139.57,.22),
                     (6.95,140.96,.19),(10.72,139.25,.17),(13.5,141.46,.19),(4.49,140.64,.17)]):
                    if i>2 and '星斑' in tags:break
                    spot(s*x, z+.37*s*cos(i*1.5),r,fade(self.tone,'803A2A',.82))
        if '颊疤' in tags:
            self.line([(-14.01,143.),(-12.17,140.29),(-9.63,137.61)],[.04,.285,.014],'A65340')
            self.line([(-14.26,142.92),(-12.53,140.31),(-9.75,137.58)],[.02,.125,.02],'FBCCAA')
        shadow=fade(self.tone,'873D2D',.58)
        for s,_ in SIDE:
            x=self.p.spacing
            z=self.p.level
            if self.aged or '纹' in tags or '笑纹' in tags or '晒' in tags:
                h=z-self.eye[2]-1.1
                self.line([(s*(x+u),h+v) for u,v in [(-2,.35),(.4,-.29),(2.6,-.28),(4.34,.53)]],
                          [.014,.144,.124,.019],shadow)
            if self.aged:
                for j in (0,1):
                    k=x+self.eye[0]-.32
                    self.line([(s*(k+u),z+v-j*.89) for u,v in [(0,-.72),(1.38,-.41),(3,-.52-.32*j)]],
                        [.034,.168,.014],shadow)
                self.line([(s*u,v) for u,v in [(4.25,139.6),(6.43,137.94),(7.54,135.75),(7.86,134.2)]],
                         [.032,.171,.145,.02],shadow)
            if '窝' in tags or '笑纹' in tags:
                w,c=self.lip[:2]
                self.line([(s*(w+a),self.mz+c+b) for a,b in [(.64,.61),(1.09,.13),(.96,-.58)]],
                         [.02,.24,.02],shadow)
        for kind,style in [('方镜',0),('圆镜',1),('半镜',2)]:
            if kind in tags:
                t.who=style
                t.spectacles()

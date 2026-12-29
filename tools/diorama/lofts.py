"""Upper storeys of Qinghe. Local X to the right, Y up, Z to the stair.
The house index is shared with river/houses.json. No directory or resource I/O.
"""
from math import sin, cos, tau, pi, sqrt, hypot
from random import Random
from brushwork import Brush, flower, landscape, sprig, lotus
from eastbank import ink_sign, ink
from craft import hexcol

INK,TEA,HONEY,GOLD,IVORY='33212a','72332a','bc7139','f2bc59','ffe3a5'
RED,JADE,BLUE,GREEN='ae3131','236263','285476','436b44'
# Name, section, timber palette, centre of exhibit, scenic width, depth
PLANS={
 1:('麦香阁','gable',0,-51,-43,151,99),
 2:('摘星台','star',2,0,-21,168,107),
 3:('听更楼','porch',3,47,-47,143,99),
 4:('雁行阁','bay',4,-34,-33,171,101),
 5:('折梅绣阁','moon',1,45,-38,147,97),
 6:('封坛仓','gable',0,43,-42,160,104),
 8:('归帆席','porch',0,-59,-37,161,101),
 9:('悬草间','bay',5,-28,-40,144,104),
 10:('风帆廊','porch',4,56,-34,173,97),
 13:('习字斋','gallery',5,0,-47,167,107),
 14:('潮音台','star',3,25,-39,156,103),
 15:('鉴石阁','gable',3,-49,-32,148,97),
 16:('双鱼范室','bay',0,39,-41,159,104),
 18:('听雨棋榭','water',4,-45,-21,166,104),
 19:('春蚕房','moon',5,-49,-32,148,98),
 20:('云梭间','gable',4,36,-37,160,100),
 21:('试衣阁','curtain',1,51,-44,173,110),
 23:('木樨香室','moon',0,0,-41,141,95),
 24:('听弦轩','water',5,0,-37,158,103),
 25:('石榴小酌','porch',1,48,-38,157,104),
 26:('望海账房','gallery',3,42,-50,171,107),
 27:('千结间','gable',5,0,-38,147,97),
 29:('听风台','star',5,-38,-34,157,105),
 32:('放鸢楼','porch',4,-39,-47,173,105),
 34:('藏版楼','gallery',4,-51,-34,152,105),
 35:('星河小阁','moon',2,39,-28,147,96),
 36:('照妆阁','curtain',1,-45,-40,156,106),
 37:('煮雨轩','water',3,49,-27,167,101),
 38:('蒸云阁','gable',0,46,-43,149,104),
 39:('金鳞灯阁','curtain',2,0,-33,165,104),
 42:('青花陈阁','gallery',4,49,-41,170,108),
 43:('栀香寝阁','curtain',5,-42,-41,159,110),
 44:('鼓楼后台','bay',1,-33,-35,169,99),
}
LOFTS=set(PLANS)
PALETTE=[
 ('48272a','8b4428','c7894e','853227','e5b97a'),
 ('461e32','863439','ba7347','9a244e','f0c7a1'),
 ('271b36','63313d','885147','214055','8ba0a4'),
 ('282633','5e3d33','986239','315459','bcaf8c'),
 ('202935','614033','b97b46','27476b','c4d7d0'),
 ('2d3332','6b4635','ac8051','2d6454','dbcf96')]
def tone(c,k):return tuple(max(0,min(255,v+k)) for v in hexcol(c))

class Loft:
    def __init__(self,m,j):
        self.m,self.j=m,j
        self.title,self.kind,self.palette,self.x,self.z,self.w,self.d=PLANS[j]
        self.dark,self.wood,self.oak,self.a,self.wall=PALETTE[self.palette]
        self.B,self.L,self.C,self.E,self.Q=m.box,m.beam,m.tube,m.ell,m.quad
        rng=Random(41379+j*839)
        self.u,self.pick=rng.uniform,rng.choice
        self.blocks=[]
        self.h=31
        self.open=self.kind in ('star','porch','water')

    def post(self,x,y,z,r,h,c,mat='wood',n=12,tip=None):
        self.C((x,y,z),(x,y+h,z),r,c,n,tip,mat)

    def block(self,x,z,w,d,pad=6):
        self.blocks.append([round(x-w/2-pad,2),round(z-d/2-pad,2),
                            round(x+w/2+pad,2),round(z+d/2+pad,2)])

    def hoop(self,x,y,z,r,width,c,plane='v',angle=0,n=32):
        def p(i):
            q=i*tau/n
            a,b=r*cos(q),r*sin(q)
            if plane=='h':return (x+a,y,z+b)
            return (x+a*cos(angle),y+b,z+a*sin(angle))
        for i in range(n):self.L(p(i),p(i+1),width,c,'gold')

    def floor(self):
        B,w,d=self.B,self.w,self.d
        # The aperture is open right down to the lower flight.
        for x,z,r,s in [(0,(74-d)/2,2*w,d+74)]+[(u*(w+24)/2,(74+d)/2,w-24,d-74) for u in (-1,1)]:
            B(x,-14,z,r,23,s,self.dark,'wood')
            B(x,-17,z,r+1,3,s+1,self.a,'brocade')
            B(x,-21,z,r+1.4,.9,s+1.4,HONEY,'gold')
            B(x,-4,z,r+1.3,3,s+1.3,self.wood,'wood')
            B(x,-1.6,z,r,2.9,s,self.dark,'wood')
            ns=max(2,round(s/(17 if self.j%2 else 13)))
            for i in range(ns):
                dy=s/ns
                v=z-s*.5+dy*(i+.5)
                pieces=sorted([x-r/2,x+r/2]+[x-r/2+a for a in range(24+(i*37)%61,int(r)-15,87)])
                for a,b in zip(pieces,pieces[1:]):
                    B((a+b)*.5,-.75,v,b-a-.24,1.5,dy-.21,tone(self.oak,int(self.u(-42,-13))),'wood')
                    B(a+3,.026,v,1,.07,1,self.dark,'wood')
        for i in range(8):
            B(0,-2.2-i*3.42,77+i*5.8,48,4.3,6.1,self.wood,'wood')
            B(0,-.29-i*3.42,79.8+i*5.8,48,.64,.9,HONEY,'gold')
        for s in (-1,1):
            a=s*25
            for k in [0,4,7]:
                self.post(a,-3.42*k,76+k*5.8,1.7,18,self.dark)
                self.post(a,16-3.42*k,76+k*5.8,2,1.7,GOLD,'gold')
            self.L((a,18,75),(a,-5.6,117),3.2,self.wood,'wood')
            self.L((a,19.7,75),(a,-4,117),.87,HONEY,'gold')
            self.E(a,21,75,2.8,3.5,2.8,GOLD,8,4,'gold')
            self.rail((a,d),(s*w,d),14 if self.j%3 else 9)
            B(s*(w+24)/2,-2,d,(w-24),5,4,self.wood,'wood')
            for j in range(5):
                x=s*(44+j*(w-53)/4)
                B(x,-14,d+1.2,5,23,4,self.wood,'wood')
                B(x,-12,d+3.5,7,2,1,HONEY,'gold')

    def rail(self,p,q,h=31):
        x,z=p;u,v=q;n=max(1,round(hypot(x-u,z-v)/17))
        for a,w,c in [(h,2.7,self.wood),(h+1.5,.64,GOLD),(h*.44,2,self.dark)]:
            self.L((x,a,z),(u,a,v),w,c,'wood')
        for i in range(n+1):
            a=x+(u-x)*i/n;b=z+(v-z)*i/n
            self.post(a,0,b,1.7 if i%2 else 2.2,h+2,self.dark,n=7)
            if not i%2:self.post(a,h+2,b,2.45,2,HONEY,'gold',7,1.2)

    def lamp(self,x,y,z):
        c=('ff9d3f','fb5462','ed9236','ffbd6c','f9ae45','ffc979')[self.palette]
        self.post(x,y,z,.64,92-y,self.dark)
        self.E(x,y,z,8.4,11.6,8.4,c,12,6,'paper')
        for s in (-1,1):
            self.post(x,y+10*s-1,z,5.8,2.2,self.dark)
            self.post(x,y+8.5*s,z,6.42,1,GOLD,'gold')
        for k in range(8):
            dx,dz=cos(k*tau/8),sin(k*tau/8)
            for sign in (-1,1):
                self.L((x+8.47*dx,y,z+8.47*dz),(x+5.3*dx,y+9.1*sign,z+5.3*dz),.44,RED,'wood')
        self.post(x,y-15,z,.84,5,HONEY,'gold')
        self.post(x,y-24,z,1.85,9,RED,'silk',7,.72)
        self.m.light(x,y-4,z+6,'ffab4e',112,1.41)

    def sky(self):
        # A shallow painted lightbox sits beyond the opening; the lamp,
        # balcony rail, and posts in front give it several planes of parallax.
        z=-self.d-41
        c='233858' if self.kind=='star' else 'c5dfdf'
        self.B(0,20,z,360,146,3,c,'solid')
        b=Brush(self.m,lambda a,v,o:(a,v+20,z+2+o))
        landscape(b,180,73,self.kind=='star',self.j*137+20)
        if self.kind=='star':
            for i in range(85):
                b.dot(self.u(-167,167),self.u(-30,51),.65,.65,IVORY,.86,5)
        self.rail((-self.w,-self.d+2),(self.w,-self.d+2))

    def frame(self):
        w,d,B,L=self.w,self.d,self.B,self.L
        for s in (-1,1):
            x=w*s
            reach=d*(.53 if self.open else 1.41)
            if self.kind in ('gable','gallery','bay'):reach=d*(1.76 if s==1 else 1.42)
            if self.open:
                self.rail((x,-d),(x,d),25)
            else:
                B(x,39,reach/2-d,5,78,reach,self.wall,'plaster')
                for y in [6,28,78,83]:
                    B(x,y,reach/2-d,9,4.7,reach+5,self.wood,'wood')
                for k in range(5):
                    a=-d+k*reach/4
                    B(x,41,a,8,86,6,self.dark,'wood')
                    B(x,21,a,10,3,8,self.oak,'wood')
                self.rail((x,reach-d),(x,d),27)
            for a in [-d+2,0 if self.open else -d+reach-1]:
                self.post(x,0,a,4.1,92,self.wood)
                for y,r in [(1,6),(9,5),(71,5),(78,6),(84,8)]:
                    self.post(x,y,a,r,3,self.dark)
                    self.post(x,y+2,a,r+.5,.9,GOLD,'gold')
            L((x,90,-d),(x,90,0 if self.open else reach-d),8,self.dark,'wood')
        if self.open:self.sky()
        else:
            B(0,43,-d,2*w,86,4,self.wall,'plaster')
            B(0,10,-d+3,2*w,20,3,self.wood,'wood')
            for x in range(-w,w,13):B(x,11,-d+4,1.4,18,1,self.dark,'wood')
            for s in (-1,1):
                x=s*w*.55
                if self.kind=="gallery":continue
                if self.kind in ("moon","bay") and (s<0)==(self.x>0):continue
                B(x,52,-d+3,61,49,3,'ffcc83','paper')
                for a in range(-30,31,10):
                    B(x+a,52,-d+5,1.64,50,2,self.dark,'wood')
                for a in (-24,-18,18,24):
                    B(x,52+a,-d+5,63,2,2,self.dark,'wood')
                for a in range(6):
                    for b in (-1,1):
                        L((x-30+a*10,52,-d+6),(x-25+a*10,52+b*10,-d+6),.85,self.wood,'wood')
                        L((x-25+a*10,52+b*10,-d+6),(x-20+a*10,52,-d+6),.85,self.wood,'wood')
            if self.kind=='moon':
                for r,z,c in [(33,5,self.dark),(31,6,HONEY),(29,7,'fbd78e')]:
                    self.C((0,50,-d+z),(0,50,-d+z+1),r,c,36,None,'paper' if r==29 else 'wood')
                sprig(Brush(self.m,lambda u,v,e:(u+3,50+v,-d+8.5+e),.64))
        for y in [3,21,82,91]:
            B(0,y,-d+2,w*2+11,4.5,9,self.dark,'wood')
            B(0,y+.6,-d+6.9,w*2+11,.84,.8,HONEY,'gold')
        for x in (-w+7,-38,38,w-7):
            self.post(x,0,-d+7,4,94,self.wood)
            for y,r in [(1,6),(8,5),(72,5),(76,6),(81,7)]:
                self.post(x,y,-d+7,r,3,self.dark)
                self.post(x,y+2,-d+7,r+.3,1,GOLD,'gold')
            for k in range(3):
                B(x,77+4*k,-d+9,14+k*9,3.7,8+k*3,self.a if k!=1 else self.oak,'brocade')
        if self.kind=='gable':
            for s in (-1,1):
                L((s*w,86,-d),(0,123,-d),7,self.wood,'wood')
                L((s*w,89,-d),(0,126,-d),1.2,GOLD,'gold')
                L((s*w*.48,105,-d),(s*27,90,-d),4,self.dark,'wood')
        for s in (-1,1):
            u=s*(w-29)
            L((s*w,90,-65),(u,90,-65),4,self.wood,'wood')
            self.lamp(u,62+(self.j+s)%4*3,-65)
        ink_sign(self.m,0,85,-d+14,78,15,self.title,GOLD,self.a)
        self.m.light(13,58,56,'ffdcaa',179,.92)

    def desk(self,x,z,w,d,h=23,register=True):
        B=self.B
        if register:self.block(x,z,w,d)
        B(x,h-2,z,w,4,d,self.oak,'wood')
        B(x,h-4,z,w-1.6,2,d-1.6,self.dark,'wood')
        B(x,h-5,z,w-3,1.1,d-3,HONEY,'gold')
        for s in (-1,1):
            B(x,h-7,z+s*(d/2-4),w-8,4,2,self.wood,'wood')
            for t in (-1,1):
                a=x+s*(w/2-5);b=z+t*(d/2-5)
                B(a,h*.45,b,4,h*.9,4,self.wood,'wood')
                B(a,1.4,b,6,3,6,self.dark,'wood')
                B(a,4,b,4.8,1,4.8,HONEY,'gold')
        return h

    def feature(self):
        x,z,j=self.x,self.z,self.j
        B,E,L=self.B,self.E,self.L
        if j==1:
            self.desk(x,z,88,47)
            self.h=28
            for u in (-20,20):
                self.post(x+u,23,z,18,4,HONEY,n=24)
                self.post(x+u,26,z,16.4,1.3,TEA,n=24)
                self.hoop(x+u,27,z,17,1.5,GOLD,'h')
                for i in range(7):
                    a=i*tau/6
                    p=x+u+(10*cos(a) if i else 0)
                    q=z+(10*sin(a) if i else 0)
                    E(p,29,q,4.8,2.55,4.8,'e59938',12,5,'solid')
                    for k in range(11):
                        v=k*2.4;r=.89*sqrt(k)
                        B(p+r*cos(v),31.53-.072*r*r,q+r*sin(v),.43,.19,1.14,IVORY,v,'solid')
        elif j==2:
            self.block(x,z,71,61)
            self.h=46
            for y,r,c in [(0,36,INK),(4,33,GOLD),(6,31,JADE),(8,26,INK),(10,23,GOLD)]:
                self.post(x,y,z,r,4,c,'gold',24)
            self.post(x,10,z,6,38,HONEY,'gold',12,3)
            for i,t in enumerate((0,.79,1.51,2.1)):
                self.hoop(x,47,z,34-i*4.6,2.3 if i==0 else 1.42,[GOLD,JADE,HONEY,GOLD][i],'v',t,44)
            self.hoop(x,47,z,35.5,2.3,HONEY,'h',n=46)
            for k in range(36):
                a=k*tau/36
                E(x+35.5*cos(a),48,z+35.5*sin(a),1.25,1.25,1.25,RED if k%3 else IVORY,6,3,'gold')
            E(x,47,z,8,8,8,'ffc168',16,9,'glow')
            self.m.light(x+8,48,z+11,'ffb44d',115,1.1)
        elif j==5:
            self.block(x,z,86,32)
            self.h=37
            for s in (-1,1):
                B(x+s*39,30,z,5,60,5,self.wood,'wood')
                B(x+s*39,2,z,9,4,29,self.dark,'wood')
                E(x+s*39,61,z,3.8,4.8,3.8,GOLD,9,5,'gold')
            for v in (15,58):B(x,v,z,88,4,4,HONEY,'wood')
            B(x,36,z,69,41,1,'732e46','silk')
            sprig(Brush(self.m,lambda u,v,e:(x+u,36+v,z+.62+e),.72))
            for u in (-35,35):
                for v in range(17,58,4):L((x+u,v,z+1),(x+u*1.12,v+2,z+1),.44,GOLD,'silk')
        else:self.special()

    def make(self):
        self.m.group('loft')
        self.floor()
        self.frame()
        self.footprint()
        self.m.group("fittings")
        self.feature()
        self.dress()
        self.alcoves()
        return dict(blocks=self.blocks,spot=[self.x+(15 if self.x<=0 else -15),self.z+44],focus=[self.x,self.z,self.h],title=self.title,span=round(2*self.w+138),
                    angle=([-7,6,-4,8,-6,4][self.j%6]),opening=-1 if self.x>0 else 1,
                    window={'moon':'moon','bay':'brick','star':'river','porch':'river',
                            'water':'river','gallery':'slit','curtain':'drape'}.get(self.kind,'bay'),wall=96)

    def vessel(self,x,y,z,r,h,c,jar=False):
        # Thrown in rings, with a dark throat, a rolled foot and twin oxides.
        rows=[(0,.6),(.1,.63),(.18,.68),(.38,.92),(.65,1.),(.80,.85),(.90,.47),(1,.52)] if jar else [(0,.55),(.14,.56),(.35,.67),(.65,.95),(1,1)]
        for (a,u),(b,v) in zip(rows,rows[1:]):
            self.post(x,y+a*h,z,r*u,(b-a)*h,c,'solid',12,r*v)
        self.post(x,y+h,z,r*rows[-1][1]+.19,.52,GOLD,'gold',12)
        self.post(x,y+h+.53,z,r*rows[-1][1]-.45,.16,INK if jar else '752e18','solid',12)
        if jar:
            for a,u in ((.63,1.),(.73,.936),(.13,.687)):
                self.post(x,y+a*h,z,r*u+.13,.54,HONEY,'gold',12)

    def pot(self,x,y,z,r,style='leaf'):
        h=r*1.39
        self.vessel(x,y,z,r,h,'3e877b' if self.j%3 else 'a65239',True)
        for i in range(9):
            a=i*2.4
            s=cos(a);t=sin(a)
            l=r*self.u(.62,1.8)
            f=h+r*self.u(.76,2.77)
            p=(x+s*.4,y+h,z+t*.4)
            q=(x+s*l*.61,y+f,z+t*l*.61)
            end=(x+s*l,y+f-l*.36,z+t*l)
            self.L(p,q,.46,'406135','wood')
            for u in (-1,1):
                k=(q[0]-t*u*r*.35,q[1]-l*.44,q[2]+s*u*r*.35)
                self.Q(p,k,end,q,'748c39' if u>0 else '3c804f','leaf')
            if style=='bloom' and i%2==0:
                for k in range(5):
                    b=k*tau/5
                    self.E(q[0]+cos(b)*2.4,q[1]+sin(b)*2.3,q[2],2,1.87,1.36,'e28174',6,3,'silk')
                self.E(*q,1.68,1.69,2.05,GOLD,6,3,'gold')

    def reel(self,x,y,z,r,h,c):
        self.post(x,y,z,r*.38,h+1.5,self.dark)
        self.post(x,y+.5,z,r,h-1,c,'silk',10)
        for dy in (0,h-1):self.post(x,y+dy,z,r*1.17,1,HONEY)
        for k in range(3):self.post(x,y+2+k*(h-3)/3,z,r+.17,.32,tone(c,23),'silk',10)

    def crate(self,x,y,z,w,h,d):
        B=self.B
        B(x,y+h*.5,z,w,h,d,self.oak,'wood')
        for s in (-1,1):
            for r in (-1,1):
                B(x+s*(w*.5-1),y+h*.5,z+r*(d*.5-1),3,h,3,self.dark,'wood')
            B(x+s*w*.33,y+h*.5,z,2,h+1,d+1,TEA,'wood')
        for k in range(3):
            B(x,y+h*k*.45+1,z+d*.5, w,1.25,1.8,self.wood,'wood')
        B(x,y+h*.58,z+d*.5+1,4,5,.81,GOLD,'gold')
        B(x,y+h*.47,z+d*.5+1.6,2,4,.9,INK,'wood')

    def scroll(self,x,y,z,h,c):
        self.post(x,y,z,2.4,h,c,'silk',9)
        self.post(x,y+h,z,1.1,2,self.dark)
        self.post(x,y+h*.51,z,2.61,1.7,RED,'silk')

    def books(self,x,y,z,n,w=15):
        for k in range(n):
            u=x+self.u(-2,2);v=z+self.u(-1,1)
            c=self.pick([GREEN,BLUE,JADE,TEA,'653644'])
            self.B(u,y+k*3+1.45,v,w,2.8,10,c,'silk')
            self.B(u,y+k*3+1.55,v+.34,w-.34,1.63,9.9,'dbc893','solid')
            self.B(u+w*.3,y+k*3+2.88,v,2,.24,7,IVORY,'silk')

    def rack(self,x,z,w,h,kind,levels=3):
        B=self.B
        d=16
        self.block(x,z,w,d)
        B(x,h/2,z-7,w,h,2,self.dark,'wood')
        for s in (-1,1):
            B(x+s*(w/2-2),h/2,z,4,h+3,d,self.wood,'wood')
            B(x+s*(w/2-2),h/2,z+8,1,h,1,HONEY,'gold')
        for i in range(levels+1):
            y=4+(h-4)*i/levels
            B(x,y,z,w+1,2.2,d+2,self.wood,'wood')
            B(x,y+.6,z+9, w,.68,1,self.oak,'wood')
            if i==levels:break
            y+=1.15
            n=max(2,int((w-4)/(11 if kind in ('spools','paper') else 17)))
            gap=(w-6)/n
            for k in range(n):
                u=x+(k-(n-1)/2)*gap
                c=self.pick([RED,JADE,BLUE,IVORY,'db8c49','aa4361'])
                if kind=='books':
                    if k%3==1:
                        for a in range(3):self.scroll(u-5+a*5.1,y,z+2,self.u(10,15),IVORY)
                    else:self.books(u,y,z+2,4,gap-2)
                elif kind=='spools':self.reel(u,y,z+2,3.9,self.u(8,14),c)
                elif kind=='drawers':
                    for a in [0,1]:
                        Y=y+(h-4)/levels*(.23+a*.44)
                        B(u,Y,z,gap-.65,(h-4)/levels*.44-.28,15,tone(self.wood,int(self.u(2,23))),'wood')
                        B(u,Y,z+7.72,6,3.2,.6,IVORY,'silk')
                        B(u,Y,z+8.2,2,1.6,.82,HONEY,'gold')
                elif kind=='jars':
                    self.vessel(u,y,z+1,5.8,11,self.pick([INK,'77231c','633227']),True)
                    self.post(u,y+11,z+1,4.5,2.1,RED,'silk',7,2.5)
                elif kind=='bread':
                    for a in range(3):self.post(u,y+2.83*a,z+1,6,2.65,'cf8743','solid',10)
                    self.post(u,y+8.54,z+1,4.9,.61,IVORY,'silk')
                elif kind=='paper':
                    for a in (-2.5,2.5):self.scroll(u+a,y,z+2,self.u(9,14),c)
                elif kind=='cargo':self.crate(u,y,z+1,gap-1.6,11,12)
                else:self.vessel(u,y,z+1,5.7,self.u(9,13),c,i!=0)

    def curtain(self,x,y,z,w,h,c,fold=1):
        def p(a,t):
            return (x+a*w+t*(fold*(1-abs(2*a))*2.2),y-t*(h+cos(19*a)*1.1),z+cos(a*30)*2.3+t*.83)
        for i in range(17):
            a=i/17-.5;b=a+1/17
            self.Q(p(a,0),p(a,.98),p(b,.98),p(b,0),tone(c,int(cos(a*30)*13)),'silk')
            self.Q(p(a,.976),p(a,1),p(b,1),p(b,.976),GOLD,'silk')
        self.B(x,y,z,w+6,1.8,3,self.dark,'wood')

    def rug(self,x,z,w,d):
        B=self.B
        for i,c in enumerate((self.dark,GOLD,self.a,HONEY,self.a)):
            B(x,.13+.072*i,z,w-3*i,.095,d-3*i,c,'silk')
        for s in (-1,1):
            for i in range(int(w/4)):
                B(x-w*.5+2+i*4,.21,z+s*(d*.5+1.4),1,.15,3.5,IVORY,'silk')
        b=Brush(self.m,lambda u,v,e:(x+u,.55+e,z-v))
        r=min(w,d)*.38
        if self.kind=='curtain':
            for s in (-1,1):
                lotus(Brush(self.m,lambda u,v,e:(x+u+s*w*.242,.67+e,z-v),.78))
            flower(b,0,0,11,self.j)
            return
        if self.kind=='gallery':
            for i in range(-2,3):
                b.wash([(i*22,17),(i*22-9,0),(i*22,-17),(i*22+9,0)],HONEY)
                b.wash([(i*22,13),(i*22-7,0),(i*22,-13),(i*22+7,0)],self.a,.21)
                b.dot(i*22,0,3.2,3.2,GOLD,.3)
            return
        if self.j==35:
            for i in range(32):
                b.dot(self.u(-52,50),self.u(-26,26),1.42,1.42,GOLD)
            for k in range(4):b.arc(0,0,8+5*k,0,tau,.81,HONEY)
            return
        for a in range(12):
            q=a*pi/6
            def p(i,d):return (cos(q+i)*r*d,sin(q+i)*r*d)
            b.wash([p(0,.94),p(.21,.48),p(0,.29),p(-.21,.48)],GOLD)
            b.wash([p(0,.86),p(.13,.46),p(0,.38),p(-.13,.46)],self.dark,.16)
        b.arc(0,0,r,.1,tau+.1,.78,HONEY)

    def stairsign(self):
        # Raised ledge of the lower stair and small brass guide lights.
        for s in [-1,1]:
            for i in range(3):
                self.B(s*20,-1.4-i*3.42,79.9+i*5.8,3.1,.97,.48,'ffab47','paper')
            self.post(25*s,23,75,1.29,1,GOLD,'gold')
        self.m.light(0,10,89,'ffa649',51,.41)

    def brackets(self):
        B,L,w,d=self.B,self.L,self.w,self.d
        for s in [-1,1]:
            a=s*(w-6)
            for n in (0,1,2):
                L((a,65+n*7,-d+8),(a-s*(23+n*11),89,-d+8),2.4,self.wood,'wood')
            if self.open:
                for i in range(6):
                    r=(i+1)/6
                    B(a-s*12*r,78+10*r,-d+10,18,2.4,14,self.a if i%2 else HONEY,'wood')
                L((a,65,-d+11),(a-s*30,88,-d+11),1.6,GOLD,'gold')
        # High truss of the grain storage rooms carries winnowing baskets.
        if self.kind=='gable':
            for i in range(7):
                x=(i-3)*self.w*.23
                t=33*(1-abs(x)/w)
                B(x,92+t*.5,-d,2.7,t,3,self.dark,'wood')
            for k in range(3):
                x=(k-1)*15
                z=-d+12
                h=57+10*(k%2)
                L((x,79,z),(x,h,z),.74,TEA,'wood')
                for s in (-1,1):
                    for i in range(4):self.E(x+s*1.5,h-i*3,z,2.1,3,1.7,HONEY,6,3,'silk')
        if self.kind in ('moon','curtain','gallery'):
            for s in (-1,1):
                x=s*(w-19)
                self.curtain(x,82,-d+10,23,58,self.a,s)
                for i in range(6):
                    B(x,42+i*.54,-d+13,23,.58,.54,GOLD,'gold')
                self.post(x+s*7,27,-d+15,1.74,16,HONEY,'silk')
        if self.kind=='curtain':
            for s in (-1,1):
                self.curtain(s*87,79,-d+13,23,50,self.a,s)
            self.curtain(0,80,-d+11,156,15,self.a)
        if self.kind in ('gallery','bay','curtain'):
            B(0,46,-d+4,52,47,2,self.a,'brocade')
            B(0,46,-d+5.2,46,41,.8,'edce95','silk')
            for y in (22,70):B(0,y,-d+6,58,2.3,3,self.oak,'wood')
            b=Brush(self.m,lambda u,v,e:(u,46+v,-d+5.65+e))
            landscape(b,22,20,self.j in (4,44),self.j)
        if self.kind=='star':
            for x in [-100,-70,70,100]:
                y=self.u(53,66)
                L((x,84,-d+10),(x,y,-d+10),.52,GOLD,'gold')
                self.hoop(x,y,-d+10,5,.92,GOLD,n=10)
                self.E(x,y,-d+10,2.2,3,2.2,'ffc98d',7,3,'glow')
        if self.kind in ('water','porch'):
            for s in (-1,1):
                self.curtain(s*(w-54),84,-d+13,68,14+(self.j%4)*3,self.a)
                for i in range(6):
                    x=s*(w-87+i*12)
                    self.post(x,60,-d+14,.72,15,HONEY,'silk')
        # A sliding panel in the side wall is sized and faced for the stair.
        if not self.open:
            s=-1 if self.x>=0 else 1
            x=(w-6)*s
            B(x,36,-6,2,70,51,self.dark,'wood')
            for k in (-1,1):
                z=-6+k*12.5
                B(x-s,35,z,2,64,23,self.wood,'wood')
                B(x-2*s,44,z,1,34,19,'e7b573','paper')
                for n in range(4):B(x-3*s,44,z-9+n*6,1.4,35,1.54,self.dark,'wood')
                for n in (26,38,49,60):B(x-3*s,n,z,1.4,1.46,20,self.dark,'wood')
                self.E(x-4*s,22,z-k*7,1.81,2.2,2.1,GOLD,7,3,'gold')

    def bell(self,x,y,z,r,c):
        # Suspended bronze with a rolled mouth and cast bosses.
        for a,b,v,w in [(0,.14,1.06,1.04),(.14,.29,1.02,.87),(.29,1.1,.88,.73),(1.1,1.3,.74,.53),(1.3,1.41,.58,.12)]:
            self.post(x,y+r*a,z,r*v,r*(b-a),c,'gold',16,r*w)
        for a,k in ((.13,1.06),(.35,.88),(.94,.8),(1.06,.77)):
            self.post(x,y+r*a,z,r*k,.056*r,GOLD,'gold',16)
        self.hoop(x,y+1.49*r,z,r*.14,r*.052,GOLD,n=12)
        for k in range(12):
            a=k*tau/12
            for v in (.54,.75):
                self.E(x+cos(a)*r*(.9-v*.1),y+v*r,z+sin(a)*r*(.9-v*.1),r*.068,r*.073,r*.068,GOLD,6,3,'gold')

    def food(self,x,y,z,j):
        if j==38:
            for n in range(3):
                a=y+8*n
                self.post(x,a,z,20,8,self.oak,'wood',28)
                for v in (.21,6.7):self.post(x,a+v,z,20.6,1.1,HONEY,'wood',28)
                for i in range(12):
                    q=i*tau/12
                    self.B(x+20.1*cos(q),a+4,z+20.1*sin(q),1,6,1.6,'ce9450',q,'wood')
            self.post(x,y+23.5,z,18.4,.7,self.dark)
            for k in range(7):
                q=tau*k/6
                a=x+(cos(q)*10.9 if k else 0);b=z+(sin(q)*10.9 if k else 0)
                self.E(a,y+26,b,5.4,4,5.4,'fff1c7',11,5,'solid')
                for n in range(8):
                    s=tau*n/8
                    self.L((a+3.8*cos(s),y+28,b+3.8*sin(s)),(a,y+30.6,b),.59,'e4c798','solid')
            self.C((x+24,y+18,z-14),(x+28,y+18,z-13),16,HONEY,24,None,'wood')
        elif j==37:
            self.B(x,y+1,z,68,2,33,self.dark,'wood')
            for k in range(8):
                self.B(x,y+2,z-13+3.6*k,61,.74,2.9,self.oak,'wood')
            self.E(x-14,y+10,z,11,7.8,10,JADE,16,8,'solid')
            self.post(x-14,y+17,z,7,2,GOLD,'gold')
            self.E(x-14,y+20,z,2,2,2,JADE)
            self.hoop(x-14,y+17,z,12,1.7,TEA,'v',1.49)
            self.C((x-8,y+8,z),(x+4,y+17,z),3.9,JADE,9,1.72,'solid')
            for n in range(3):
                a=x+11+(n%2)*9
                b=z+(n-1)*10
                self.post(a,y+3,b,6.3,.66,HONEY)
                self.vessel(a,y+3.7,b,4.5,4,IVORY)
        elif j==25:
            self.vessel(x-8,y,z,17,28,TEA,True)
            self.post(x-8,y+26,z,12,6,RED,'silk',11,7)
            self.post(x-8,y+30,z,9,1,HONEY)
            b=Brush(self.m,lambda a,v,e:(x-8+a,y+16+v,z+17+e))
            b.wash([(0,8),(8,0),(0,-8),(-8,0)],RED)
            ink(self.m,'酿',x-8,y+16,z+17.3,10,GOLD)
            for i in range(6):
                a=x+18+cos(i*2.4)*8;b=z+sin(i*2.4)*12
                self.E(a,y+4,b,4.97,4.6,4.8,'c5382a',9,5,'solid')
                self.post(a,y+8,b,1.12,1.44,TEA,'wood',5,1.95)
        else:
            for s in (-1,1):
                for a in (-1,1):
                    u=x+s*26;v=z+a*13
                    self.vessel(u,y+.3,v,6,4.84,IVORY)
                    self.post(u,y+4.7,v,4.7,.7,'fcdfae','solid')
                    for k in range(2):self.L((u-s*(9+k*1.6),y+.5,v-7),(u-s*(9+k*1.6),y+.5,v+6),.71,'4b2524','wood')
            self.post(x,y+.3,z,13,.98,JADE)
            self.E(x,y+3,z,11,3.2,5,'c48c44')
            self.m.tri((x-8,y+3,z),(x-15,y+3,z+4),(x-14,y+3,z-4),HONEY)
            self.E(x+8,y+4.7,z,1,1,1,INK)
            for i in range(6):
                self.E(x-6+i*2.1,y+5.9,z+sin(i)*2,1.52,.72,.97,GREEN,6,3,'leaf')

    def clockwork(self,x,z,j):
        B,L,E=self.B,self.L,self.E
        if j==3:
            self.h=36
            self.desk(x,z,78,41,16)
            # Water clock. Three communicating vessels, a float rod and dial.
            for i in range(3):
                a=x+(i-1)*23
                height=16+(2-i)*15
                if i<2:B(a,(height+16)/2,z,20,height-16,22,self.wood,'wood')
                self.post(a,height,z,9,16,'426563','gold',14,10)
                for k in (0,13):self.post(a,height+k,z,10.3,1.66,GOLD,'gold',14)
                self.post(a,height+16,z,9,.4,'529a9a','solid')
                if i<2:
                    L((a+8,height+6,z),(a+22,height+4,z),2.53,HONEY,'gold')
                    L((a+22,height+4,z),(a+22,height,z),.58,'96ddd7','glow')
                else:
                    B(a,54,z,4,51,2,IVORY,'wood')
                    for k in range(18):B(a,36+k*2.4,z+1.1,3 if k%3 else 5,.55,.4,RED,'wood')
                    B(a,43,z+2,7,3,1.4,HONEY,'gold')
        elif j in (14,29):
            self.block(x,z,97,36)
            self.h=45
            for s in (-1,1):
                B(x+s*42,39,z,6,78,7,self.wood,'wood')
                B(x+s*42,4,z,11,8,35,self.dark,'wood')
                for k in [8,68,74]:B(x+s*42,k,z,8,2,8,GOLD,'gold')
                L((x+s*42,49,z),(x+s*18,74,z),4,TEA,'wood')
            B(x,76,z,106,6,8,self.a,'wood')
            B(x,80,z,113,2.6,12,HONEY,'gold')
            if j==14:
                self.bell(x,23,z,27,'83603e')
                L((x,66,z),(x,74,z),2.4,TEA,'wood')
                for t in (23,48):
                    L((x+t,39,z+17),(x+t,78,z),1,INK,'wood')
                self.C((x+12,39,z+17),(x+56,39,z+17),4.3,RED,12,None,'wood')
                for t in [13,18,49,53]:self.C((x+t,39,z+17),(x+t+2,39,z+17),4.6,GOLD,12,None,'gold')
            else:
                for i in range(5):
                    a=x+15*(i-2);y=49+7*sin(i*1.65)
                    L((a,y,z),(a,77,z),.96,GOLD,'gold')
                    self.bell(a,y,z,6,[JADE,TEA,BLUE][i%3])
                    L((a,y,z),(a+1,y-10,z),.63,RED,'silk')
                    B(a+1,y-18,z,4,16,.45,[IVORY,'ea7461','62b5ac'][i%3],'silk')
                    for k in range(3):B(a+1,y-14-k*2,z+.24,1,.95,.18,TEA,'wood')
        elif j==35:
            self.block(x,z,55,49)
            self.h=41
            for a in (0,2.1,4.2):
                L((x+cos(a)*24,1,z+sin(a)*24),(x,36,z),3.2,self.wood,'wood')
            self.hoop(x,41,z,26,2.3,HONEY)
            self.hoop(x,41,z,23,1.8,JADE,'v',1.1)
            self.hoop(x,41,z,29,1.15,GOLD,'h')
            a=(x-12,38,z+1);b=(x+19,61,z-11)
            self.C(a,b,6.6,'a2603f',16,9,'wood')
            self.C(a,(x-18,33,z+3),4.75,GOLD,12,None,'gold')
            self.C(b,(x+21,62.45,z-11.83),10,GOLD,16,None,'gold')
            for i in range(7):
                q=tau*i/7
                E(x+29*cos(q),41,z+29*sin(q),1.9,2,1.9,'ffd475',7,3,'glow')
            self.m.light(x,55,z+12,'b5d8ff',85,.7)
        elif j==44:
            self.h=37
            self.block(x,z,83,49)
            for s in (-1,1):
                B(x+s*30,19,z,6,38,7,RED,'wood')
                B(x+s*30,2,z,11,4,39,self.dark,'wood')
                B(x+s*30,7,z,8,2,8,HONEY,'gold')
            for s in (-1,1):
                self.C((x,38,z),(x,38,z+s*16),28,RED,28,23,'wood')
                self.C((x,38,z+s*16),(x,38,z+s*18),24,HONEY,28,None,'gold')
                self.C((x,38,z+s*18),(x,38,z+s*19),22,'ebbe75',28,None,'silk')
            for k in range(26):
                q=k*tau/26
                E(x+20*cos(q),38+20*sin(q),z+19,1.19,1.19,1.2,INK,6,3,'gold')
            self.hoop(x,38,z+19.2,14,.74,TEA)
            lotus(Brush(self.m,lambda a,b,e:(x+a,38+b,z+19.4+e),.49))
            for i in (-1,1):
                L((x+36*i,5,z+16),(x+27*i,48,z+19),1.53,self.oak,'wood')
                E(x+27*i,48,z+19,2.9,3.7,2.9,RED,9,4,'silk')

    def workbench(self,x,z,j):
        B,L,E=self.B,self.L,self.E
        y=self.desk(x,z,84,44,23)
        self.h=32
        if j in (4,13,26,34):
            B(x-5,y+.41,z,59,.63,36,IVORY,'silk')
            b=Brush(self.m,lambda a,v,e:(x-5+a,y+.78+e,z-v))
            if j==4:
                b.stroke([(-28,13),(-21,6),(-17,3),(-7,1),(2,-6),(13,-6),(23,-11),(29,-15)],3,JADE,.1,2.6)
                route=[(-24,-10),(-9,-8),(-5,6),(11,10),(22,4),(16,-13)]
                b.stroke(route,1.1,RED,.22,1)
                for a,v in route:
                    b.dot(a,v,2.1,2.1,TEA,.36)
                    b.dot(a,v,1.41,1.41,GOLD,.4)
                for k in range(8):
                    a=self.u(-25,23);v=self.u(-12,12)
                    b.wash([(a-3,v),(a,v+5),(a+4,v)],GREEN,.2)
            else:
                if j==34:b.wash([(-28,-16),(28,-16),(28,16),(-28,16)],'562717')
                for k in range(8):
                    for l in range(4):
                        u=-21+6*k;v=-10+6*l
                        if j==13:
                            b.stroke([(u,v+3),(u-1,v),(u-2,v-1)],.83,INK)
                            b.stroke([(u,v+1),(u+2,v-1.6)],.97,INK)
                        else:
                            for t in range(3):
                                b.stroke([(u-1.6,v+t),(u+self.u(.8,2.6),v+t)],.64,HONEY if j==34 else INK)
                    if j==26:b.stroke([(u+3,-13),(u+3,14)],.4,RED,.3,.4)
                b.wash([(19,-14),(24,-14),(24,-9),(19,-9)],RED,.43)
            for k in (-1,1):self.C((x-5+29*k,y+1,z-20),(x-5+29*k,y+1,z+20),1.39,HONEY,8,None,'wood')
            self.post(x+33,y,z-7,4.4,9,TEA)
            for i in range(5):
                a=(x+33,y+7,z-7);q=(x+30+i*1.6,y+18+i%3*2,z-7+(i%2)*4)
                L(a,q,.86,GOLD,'wood')
                self.C(q,(q[0],q[1]+5,q[2]),1.01,INK,6,.05,'silk')
            if j==26:
                B(x+32,y+1,z+9,11,2,11,RED,'wood')
                B(x+32,y+5,z+9,6,7,6,HONEY,'gold')
                E(x+32,y+10,z+9,4,4,4,JADE)
            else:self.books(x+33,y,z+9,3,12)
        elif j==42:
            a=x-14
            self.vessel(a,y,z,14.6,28,'e5e2cb',True)
            self.post(a,y+26,z,6.7,8,IVORY,'solid',20,6.2)
            self.post(a,y+33,z,7.6,1.76,BLUE,'solid',20)
            self.post(a,y+34.72,z,6.1,.34,INK,'solid',20)
            for k in range(16):
                q=k*tau/16
                b=(a+cos(q)*12.4,y+10,z+sin(q)*12.4)
                e=(a+cos(q)*14.05,y+18,z+sin(q)*14.05)
                L(b,e,1.06,BLUE,'solid')
                E(e[0],e[1]+1.3,e[2],1.51,2.21,1.66,BLUE,7,3,'solid')
            for h,r in [(7,11.5),(11,13.8),(22,12.9),(29,6.86)]:
                self.post(a,y+h,z,r,.84,BLUE,'solid',20)
            for k in range(3):
                b=x+16+k%2*9
                v=z+(k-1)*12
                self.vessel(b,y,v,6.6,6+k,'f3eadb')
                self.post(b,y+5+k,v,6.52,.7,BLUE,'solid',14)
            self.h=40
        elif j==18:
            B(x-4,y+2,z,42,4,40,'d89853','wood')
            for i in range(13):
                B(x-4,y+4.08,z-18+i*3,36,.14,.27,INK,'wood')
                B(x-22+i*3,y+4.08,z,.27,.14,36,INK,'wood')
            for i in range(13):
                for k in range(13):
                    if self.u(0.,1.)>.33:continue
                    E(x-22+i*3,y+4.7,z-18+k*3,1.4,.84,1.4,self.pick([INK,IVORY]),7,3,'solid')
            for s in (-1,1):
                u=x+30*s
                self.vessel(u,y,z+9*s,6.6,6,TEA)
                for k in range(12):E(u+4*cos(k*2.4),y+6.6+k*.08,z+9*s+4*sin(k*2.4),1.4,1.15,1.4,INK if s<0 else IVORY,6,3,'solid')
        elif j==24:
            B(x,y+3,z,72,5,18,'552428','wood')
            for s in (-1,1):
                B(x+24*s,y+3,z,9,4,21,TEA,'wood')
                B(x+31*s,y+5,z,2,5,17,HONEY,'gold')
            for i in range(7):
                L((x-32,y+7.7,z-6+i*2),(x+32,y+7.7,z-6+i*2),.38,'ffda89','gold')
                self.post(x+34,y+4,z-6+i*2,.61,4,IVORY,'gold',7)
            for i in range(13):self.post(x-23+i*3.7,y+5.6,z+8,.48,.39,IVORY,'gold',6)
            self.vessel(x+26,y,z-15,4.8,10,JADE,True)
        elif j in (9,23):
            self.post(x,y,z,17,4,INK,'wood',28)
            self.post(x,y+4,z,15,2,'c99957','gold',28)
            for n in range(13):
                a=tau*n/13
                self.post(x+cos(a)*15,y+4,z+sin(a)*15,1.6,2.3,JADE,'gold',7)
            if j==23:
                b=Brush(self.m,lambda a,v,e:(x+a,y+6+e,z-v))
                b.stroke([((1+i*.108)*cos(i*.198),(1+i*.108)*sin(i*.198)) for i in range(113)],1.34,TEA,.48,1.32)
                b.arc(0,0,13,0,tau,.88,GOLD)
                L((x+9,y+7,z+10),(x+26,y+2,z+19),1,GOLD,'gold')
                E(x+9,y+7,z+10,2.8,1.2,1.84,HONEY)
            else:
                self.vessel(x,y+6,z,12,12,'613c29')
                self.C((x-4,y+16,z),(x+14,y+33,z-5),2.6,HONEY,10,4,'wood')
            for s in (-1,1):
                for k in (-1,1):
                    a=x+s*27;v=z+k*9
                    self.vessel(a,y,v,7,7,'c7945f')
                    for i in range(10):
                        E(a+cos(i*2.4)*4,y+8+i%2,v+sin(i*2.4)*4,2.4,1.42,1,
                          [RED,GREEN,'994626','c8852f'][(s+1)+(k+1)//2],6,3,'solid')
        elif j==15:
            for a in (-22,21):
                self.post(x+a,y,z,17,3,HONEY,n=19)
                self.post(x+a,y+2,z,15,1.2,self.dark,n=19)
                for i in range(9):
                    u=x+a+sin(i*2.4)*sqrt(i)*4;v=z+cos(i*2.4)*sqrt(i)*4
                    E(u,y+6,v,5.1,5.8,4.9,self.pick(['735142','776458','484848']),6,3,'stone')
                    E(u+1,y+9.3,v+.6,2.7,2.3,2.6,JADE if a<0 else HONEY,5,3,'gold')
        elif j==16:
            self.bell(x-17,y,z,16,'a77351')
            self.post(x+19,y,z,16,11,'b45836','solid',20,13)
            self.post(x+19,y+11,z,11,1,'552a26','solid',20)
            b=Brush(self.m,lambda a,v,e:(x+19+a,y+12+e,z-v))
            for s in (-1,1):
                b.leaf(-8*s,3*s,14*s,0,3,GOLD,'e7a148')
                b.dot(3*s,3*s,.72,.72,INK,.31)
        elif j==6:
            self.post(x-16,y,z,19,7,TEA,n=22)
            self.post(x-16,y+7,z,17,.8,'dfb465','solid',24)
            for i in range(55):
                a=i*2.4;r=1.97*sqrt(i)
                E(x-16+cos(a)*r,y+7.8,z+sin(a)*r,.9,.43,1.71,self.pick([GOLD,IVORY,HONEY]),6,2,'solid')
            self.vessel(x+18,y,z,13,24,'683327',True)
            self.post(x+18,y+23,z,9,4,RED,'silk',9,6)
            L((x-3,y+17,z+10),(x+15,y+14,z+17),2.1,HONEY,'wood')
        else:self.food(x,y,z,j)

    def special(self):
        x,z,j=self.x,self.z,self.j
        B,L,E=self.B,self.L,self.E
        if j in (3,14,29,35,44):self.clockwork(x,z,j)
        elif j==19:
            self.block(x,z,84,33)
            self.h=33
            for s in (-1,1):
                B(x+s*29,2,z,8,4,23,self.dark,'wood')
                L((x-31,3,z+s*7),(x-10,37,z+s*7),3.5,self.wood,'wood')
                B(x,7,z+s*6,76,4,3,self.oak,'wood')
            B(x+27,20,z,3.1,35,4.6,TEA,'wood')
            for n in range(12):
                q=n*tau/12
                L((x-10,35,z),(x-10+24*cos(q),35+24*sin(q),z),1.7,self.oak,'wood')
            for a in (-2.5,2.5):self.hoop(x-10,35,z+a,24,2.4,HONEY,n=32)
            self.C((x-10,35,z-9),(x-10,35,z+11),5,self.dark,10,None,'wood')
            self.C((x-10,35,z+9),(x-10,35,z+13),3.6,GOLD,10,None,'gold')
            for k in range(4):
                L((x-10,58,z+(k-1.5)),(x+27,34,z+1),.38,IVORY,'silk')
            self.post(x+26,4,z,11,6,self.oak)
            for n in range(21):
                r=sqrt(n)*1.93
                E(x+26+cos(n*2.4)*r,11+n%3,z+sin(n*2.4)*r,1.95,2.5,2.26,'ffefd0',7,4,'silk')
        elif j==20:
            self.block(x,z,86,54)
            self.h=32
            for s in (-1,1):
                u=x+s*38
                for p,q in [(-21,58),(19,24)]:B(u,q/2,z+p,4,q,4,self.wood,'wood')
                L((u,56,z-21),(u,22,z+18),3,HONEY,'wood')
                B(u,16,z,4,4,50,self.wood,'wood')
                for k in (-1,1):
                    self.C((u-3,34+k*3,z-21),(u+3,34+k*3,z-21),2.2,GOLD,7,None,'gold')
            for p,h,c in [(-21,53,TEA),(18,22,TEA),(-2,39,HONEY)]:
                self.C((x-45,h,z+p),(x+45,h,z+p),2.7,c,11,None,'wood')
            for k in range(41):
                u=x+(k-20)*1.49
                c=JADE if k%6<3 else IVORY
                L((u,53,z-19),(u,23,z+17),.66,c,'silk')
            for p in (1,9,17):
                L((x-32,37-.75*p,z+p),(x+32,37-.75*p,z+p),1.16,GOLD,'gold')
            E(x+11,36,z+5,12,2.4,2.8,RED,11,5,'wood')
        elif j in (10,21,27,32):
            self.block(x,z,90,32)
            self.h=40
            for s in (-1,1):
                B(x+s*39,33,z,4,68,4,self.wood,'wood')
                B(x+s*39,2,z,9,4,26,self.dark,'wood')
            B(x,67,z,93,3,5,self.dark,'wood')
            for s in (-1,1):
                self.E(x+45*s,67,z,3.2,3.1,3.1,GOLD,7,3,'gold')
            b=Brush(self.m,lambda a,v,e:(x+a,39+v,z+2.5+e))
            if j==10:
                B(x,43,z,69,42,1,JADE,'silk')
                b.stroke([(-33,-15),(33,-15),(33,24),(-33,24),(-33,-15)],1,IVORY,.13,1)
                b.arc(0,5,15,0,tau,1.45,GOLD)
                b.leaf(-12,1,24,6,7,GOLD,'fb9247',.36)
                b.dot(7,7,1.54,1.3,INK,.4)
                b.wash([(-7,1),(-18,10),(-18,-4)],GOLD,.39)
                for i in (-1,1):
                    self.bell(x+i*31,11,z,5,TEA)
                    L((x+i*31,17,z),(x+i*31,25,z),1,HONEY,'silk')
            elif j==21:
                # Closed robe with a folded collar, long cuffs and pearl frogs.
                for s in (-1,1):
                    b.wash([(0,23),(14*s,21),(18*s,-25),(0,-25)],'a3294c' if s==1 else 'c54454')
                    b.wash([(12*s,21),(36*s,14),(32*s,-7),(15*s,0)],'ba3055')
                    b.stroke([(8*s,23),(0,9),(0,-24)],2.5,GOLD,.42,1.4)
                    b.stroke([(33*s,-7),(36*s,14)],3,GOLD,.45,3.6)
                    flower(b,10*s,-13,4.8,s+4)
                for i in range(5):
                    b.dot(1,7-i*5,1.25,1.19,IVORY,.63)
                    b.stroke([(1,7-i*5),(5,7-i*5)],.7,GOLD,.48,.71)
                L((x-25,56,z),(x,66,z),1.37,self.oak,'wood')
                L((x+25,56,z),(x,66,z),1.37,self.oak,'wood')
            elif j==27:
                B(x,40,z,69,49,3,self.oak,'wood')
                for k in range(4):
                    for n in range(4):
                        self.C((x-18+12*n,21+12*k,z),(x-18+12*n,21+12*k,z+5),1.62,INK,8,None,'wood')
                for s in (-1,1):
                    pts=[(-27*s,-19),(-20*s,6),(-6*s,21),(7*s,7),(7*s,-7),(-7*s,-7),(-7*s,7),(7*s,21),(20*s,6),(6*s,-19),(-7*s,-19)]
                    b.stroke(pts,2.14,IVORY if s>0 else RED,3+s*.67,2.14)
            else:
                L((x,15,z+1),(x,66,z+1),1.44,HONEY,'wood')
                L((x-35,54,z+1),(x+35,54,z+1),1.42,HONEY,'wood')
                for s in (-1,1):
                    b.wash([(0,13),(36*s,24),(27*s,4),(0,-8)],BLUE,.3)
                    b.wash([(0,3),(27*s,4),(17*s,-8),(0,-6)],'df6b36',.48)
                    b.wash([(0,2),(17*s,-19),(0,-8)],JADE,.48)
                    b.leaf(3*s,8,24*s,7,3.76,IVORY,GOLD,.51)
                    b.stroke([(16*s,-17),(21*s,-21),(19*s,-28),(25*s,-32)],1.42,GOLD,.52,.6)
                b.dot(0,16,5.2,6.8,INK,.58)
                b.dot(1,18,1.23,1.48,IVORY,.63)
                b.wash([(0,21),(6,23),(3,19)],GOLD,.53)
        elif j==36:
            y=self.desk(x,z,74,41)
            self.h=44
            self.hoop(x,49,z-16,25,2.44,HONEY)
            self.C((x,49,z-18),(x,49,z-17),25,'c5d6c9',26,None,'gold')
            self.post(x,y,z,14,3,self.dark)
            self.post(x,y+1,z,5,12,HONEY)
            E(x,40,z,17,12,13,RED,15,8,'silk')
            for k in range(7):
                a=x+(k-3)*4.7
                y=57-abs(k-3)*3
                self.post(a,42,z+8,1.44,y-42,GOLD,'gold')
                E(a,y,z+8,3.2,4,3.4,'57b4a5',8,4,'gold')
                E(a,y,z+11,1.6,1.82,1.65,GOLD,6,3,'gold')
            for s in (-1,1):
                for n in range(8):
                    E(x+s*15,45-n*2.76,z+10,1.4,1.45,1.39,IVORY if n%2 else GOLD,7,3,'gold')
                b=Brush(self.m,lambda a,v,e:(x+a,37+v,z+9+e))
                b.stroke([(s*11,6),(s*18,23),(s*26,38),(s*38,43)],1.3,JADE,.3,.3)
                for k in range(8):b.leaf(s*(17+k*2),19+k*3,s*8,3,1.73,JADE,BLUE,.5)
        elif j==39:
            self.h=41
            self.block(x,z,96,33)
            for s in (-1,1):
                B(x+s*44,34,z,4,68,4,self.dark,'wood')
                B(x+s*44,2,z,9,4,30,self.wood,'wood')
            B(x,67,z,94,4,6,HONEY,'wood')
            for a in (-20,20):L((x+a,42,z),(x+a,67,z),.63,GOLD,'gold')
            E(x,40,z,32,18,13,'ec5729',24,12,'paper')
            for i in range(7):
                for k in range(4):
                    u=-19+i*5.5+2.2*(k%2)
                    v=8-5*k
                    w=13*sqrt(max(.05,1-(u/32)**2-(v/18)**2))
                    E(x+u,40+v,z+w,3.5,3,.92,'e8872d' if (i+k)%3 else GOLD,9,4,'gold')
            for s in (-1,1):
                self.m.tri((x-24,40,z),(x-42,40+18*s,z+4),(x-44,40,z+4),RED,'silk')
                L((x-24,40,z),(x-42,40+18*s,z+4),1.58,GOLD,'gold')
                E(x+21,45,z+10*s,4.6,4.9,2.8,IVORY,10,5,'paper')
                E(x+23,45,z+12*s,2.3,2.75,1.3,INK,8,4,'solid')
            self.m.light(x,40,z+22,'ff5b1a',88,.93)
        elif j==43:
            self.h=29
            self.block(x,z,96,52)
            B(x,8,z,96,16,52,self.wood,'wood')
            B(x,17,z,94,5,50,'f1c89a','silk')
            B(x+11,21,z,67,6,51,self.a,'brocade')
            B(x+32,24,z,4,1,52,HONEY,'gold')
            E(x-34,23,z,9,5,19,'f1c389',12,5,'silk')
            for s in (-1,1):
                for t in (-1,1):
                    self.post(x+46*s,0,z+24*t,2.5,68,self.dark)
                    self.post(x+46*s,65,z+24*t,3.6,4,HONEY)
                B(x,65,z+s*24,98,3,3,self.wood,'wood')
                B(x+s*46,65,z,3,3,50,self.wood,'wood')
                self.curtain(x+s*39,65,z+24,14,45,'d5756a',s)
            self.curtain(x,67,z-20,94,45,'a74d4b')
            self.curtain(x,67,z+23,94,9,TEA)
            b=Brush(self.m,lambda a,v,e:(x+5+a,24+e,z-v))
            for i in range(4):
                for n in range(3):flower(b,-20+i*13,-15+n*14,3.3,i*3+n)
        else:self.workbench(x,z,j)

    def footprint(self):
        # Chamfer projecting bays and cut the outside corners of the balcony.
        # Remap only shell vertices beyond the 200-unit public aisle. All
        # fittings, stairs, railings, and prop collisions retain local scale.
        import numpy as np
        kind=self.kind
        for (group,_),bucket in self.m.parts.items():
            if group!='loft':continue
            p=np.frombuffer(bucket.pts,dtype='f4').reshape(-1,3)
            x,y,z=p.T
            side=np.sign(x)
            r=np.maximum(0.,abs(x)-104.)/(self.w-104)
            edge=np.minimum(1.,np.maximum(0.,(z-33)/(self.d-33)))
            if kind=='star':
                x-=side*r*edge*31
                z-=r*np.maximum(0.,z-56)*.33
            elif kind=='water':
                z-=r*np.maximum(0.,z-24)*.37
            elif kind in ('moon','curtain','gallery'):
                z-=r*np.maximum(0.,z-22)*(.26 if kind=='gallery' else .43)*(side==(1 if self.j%2 else -1))
            elif kind=='porch':
                x-=side*r*edge*21
            elif kind=='gable':
                z-=r*np.maximum(0.,z-44)*.34
                x-=r*side*np.maximum(0.,z-45)*.20

    def eaves(self,x,y,z,w,d,rise,clr):
        # Short brackets, pitched clay tiles and individual drip caps.
        B,L,Q=self.B,self.L,self.Q
        n=round(w/5.4)
        def p(u,v,dy=0.):
            return x+w*.5*u*(1.-.12*v),y+rise*(v*.52+v*v*.48)+u**6*5*(1-v)+dy,z-d*v
        for k in range(n):
            l=k*2/n-1;r=(k+1)*2/n-1
            for v in (0,.5):
                Q(p(l,v),p(r,v),p(r,v+.5),p(l,v+.5),tone(clr,int(self.u(-12,12))),'roof')
                L(p(l,v+.5,.3),p(l,v,.3),1.06,tone(clr,23),'roof')
            Q(p(l,0),p(l,0,-3),p(r,0,-3),p(r,0),INK,'wood')
            L(p(l,0,-2),p(r,0,-2),.67,HONEY,'gold')
            self.E(*p(l,0,-.5),.96,1.12,.95,GOLD if k%3==1 else self.oak,6,3,'gold')
        for s in [-1,1]:
            L(p(s,.82),p(s,0,1.42),2.3,GOLD,'gold')
            L(p(s,0,1.42),p(s*1.06,0,4.4),2.1,GOLD,'gold')
            L((x+w*.32*s,y-12,z-d),(x+w*.32*s,y-1,z),3,self.wood,'wood')

    def alcoves(self):
        B,L,w,d,j=self.B,self.L,self.w,self.d,self.j
        s=-1 if self.x>0 else 1
        a=self.a
        if self.kind=='star':
            # Open drum tower, with dragon-beam corners and overhanging eaves.
            for t in [-1,1]:
                for i in range(4):
                    B(t*(w-i*5),81+i*3,-d*.47,11,3.24,d+11,GOLD if i==1 else self.a,'wood')
                self.eaves(t*(w-19),89,-d+27,86,31,10,self.a)
                for v in (-d+12,-d*.10):
                    B(t*(w-5),79,v,28,5,11,TEA,'wood')
                    L((t*w,46,v),(t*(w-19),78,v),3.8,TEA,'wood')
                self.bell(t*(w+13),63,-d+19,7.3,'8e5331')
                self.post(t*(w+13),74,-d+19,.74,17,GOLD,'gold')
                self.post(t*(w+13),45,-d+19,1.27,18,RED,'silk')
            self.eaves(0,95,-d+14,158,19,7,self.a)
            for i in range(2):
                z=8+i*23
                self.B(-s*80,1.1,z,32,2,18,self.a,'brocade')
                self.block(-s*80,z,30,17,2)
                self.post(-s*80,1.7,z,8,1.5,HONEY,'wood',14)
            self.m.light(0,64,-85,'6dbeff',100,.96)
        elif self.kind=='gable':
            # An exposed truss and sloping roof over the pantry only.
            x=s*(w-55)
            self.eaves(x,72,-d+52,102,54,23,'794430' if j in [6,38] else '3d525b')
            for k in [-1,1]:
                B(x+k*44,38,-d+41,4.8,76,5,self.wood,'wood')
                L((x+43*k,55,-d+41),(x+26*k,72,-d+41),3,HONEY,'wood')
            for n in range(5):
                x0=x-31+n*16
                top=69-4*(n%3)
                self.post(x0,top,-d+47,.47,74-top,GOLD,'gold')
                self.post(x0,top-8,-d+47,1.31,9,RED if j%2 else HONEY,'silk')
            # Half-timbered wainscoting and exposed rafter feet.
            for t in [-1,1]:
                for k in range(3):
                    vz=-d+37*k
                    L((t*(w-6),31,vz),(t*(w-6),76,vz+37),3.2,self.wood,'wood')
                    L((t*(w-6),76,vz),(t*(w-6),31,vz+37),2.4,self.wood,'wood')
            if j in (1,6,38):
                for n in range(3):
                    ax=-s*(w-32);az=-52+n*22
                    self.post(ax,1,az,9.5,17,self.oak,'wood',12,10)
                    for y in (4,15):self.post(ax,y,az,10.4,1.42,self.dark)
                    self.post(ax,18,az,8.74,1.61,IVORY,'solid')
                    self.block(ax,az,18,18)
                    if n==0:
                        L((ax-4,18,az),(ax+4,36,az),2,HONEY,'wood')
                        self.E(ax+4,36,az,4,5,2,TEA)
            else:
                self.crate(-s*(w-31),0,-42,37,24,32)
                self.crate(-s*(w-39),24,-42,21,15,20)
                self.block(-s*(w-31),-42,37,32)
        elif self.kind=='gallery':
            # Twin floor-to-rafters stacks and a ladder running on a brass bar.
            stock='pots' if j==42 else 'books'
            self.rack(-s*(w-45),-d+17,59,73,stock,4)
            x0=s*(w-76);z=-d+35
            for k in (-1,1):
                L((x0+k*12,1,z+29),(x0+k*12,78,z),2.8,HONEY,'wood')
            for k in range(9):
                y=8+k*8
                L((x0-12,y,z+29-y*.372),(x0+12,y,z+29-y*.372),2.45,self.oak,'wood')
            self.block(x0,z+14,25,30)
            B(s*81,75,-d+32,119,3.75,4,HONEY,'gold')
            self.eaves(s*88,82,-d+35,142,42,12,BLUE)
            self.eaves(-s*(w-48),81,-d+34,93,40,10,BLUE)
            if j in (13,34):
                for k in [-1,1]:
                    u=k*68
                    self.desk(u,39,49,24,14)
                    self.books(u+8,14,39,2,14)
                    B(u-11,14.28,39,13,.51,17,IVORY,'silk')
                    for n in range(4):B(u-15+n*2.4,14.61,38,.62,.26,11,self.dark,'wood')
        elif self.kind=='porch':
            # The gallery is open on the far side and closed on the stock side.
            x=s*w
            B(x,37,-d*.5,5,74,d,self.wood,'wood')
            for i in range(10):
                z=-d+(i+.5)*d/10
                B(x-s*3,47,z,2.3,42,d*.08,IVORY,'paper')
            self.eaves(s*86, 80,-d+46,136,45,13,'345563')
            B(s*30,41,-d+41,6,81,6,self.wood,'wood')
            self.rail((s*31,-d+43),(s*68,-d+43),17)
            self.block(s*50,-d+43,39,7)
            for t in (-1,1):
                L((t*w,89,-d+6),(t*(w-18),109,-d+7),2.72,HONEY,'wood')
                self.curtain(t*(w-19),106,-d+7,26,30,RED if t>0 else self.a)
            if j==8:
                for i in [-1,0,1]:
                    self.stool(-s*57+i*28,27,9,self.a)
            if j==25:
                for i in range(3):
                    self.vessel(-s*83+i*19,0,37,8,18,TEA,True)
                    self.post(-s*83+i*19,17,37,7,4,RED,'silk',10,3)
                self.block(-s*83+19,37,57,16)
        elif self.kind=='water':
            # Low arched bridge over a side rill with individual lily pads.
            q=-s
            B(q*(w+15),-12,-2,39,19,d*1.81,'384d4c','stone')
            B(q*(w+15),-2.4,-2,37,.4,d*1.8,'287573','solid')
            for k in range(3):
                B(q*(w+34),-3+k*2,-2,3,3,d*1.86,self.wood,'wood')
            for i in range(16):
                a=q*(w+self.u(6,27));b=self.u(-d*.84,d*.85)
                self.post(a,-2,b,self.u(2.6,6),.54,self.pick(['43734e','727f36','54975a']),'leaf',8)
                if i%3==0:
                    for n in range(5):
                        self.E(a+cos(n*1.26)*2,0,b+sin(n*1.26)*2,1.7,2.2,1.8,'e7868b',5,3,'silk')
            for k in range(3):
                self.eaves((k-1)*101,94+abs(k-1)*4,-d+28,104,36,13,JADE)
            for t in (-1,1):
                x=t*(w-3)
                L((x,86,-d),(x,86,51),4.1,self.wood,'wood')
                self.post(x,0,49,3,88,self.wood)
                for n in range(6):
                    self.B(x,76,-d+23*n,3,24,19,'cb9d62','silk')
                    for h in range(4):B(x-t*2,66+6*h,-d+23*n,1.1,.9,19,self.dark,'wood')
            for t in (-1,1):self.stool(61*t,40,13,self.a)
        elif self.kind=='curtain':
            # A stage proscenium with fabric swags, rather than another shelf.
            for t in [-1,1]:
                L((t*38,91,-d+14),(t*(w-9),91,-d+14),6,HONEY,'gold')
                for i in range(9):
                    x=t*(49+10*i)
                    lo=88-20*sin(i*pi/10)
                    self.curtain(x,88,-d+25,12,89-lo+7,'9b273a',t)
                    self.post(x,lo-12,-d+25,.91,6,GOLD,'gold')
                self.curtain(t*(w-19),82,-d+28,26,74,RED,t)
                self.B(t*(w-19),38,-d+31,28,3,2,HONEY,'gold')
            for k in range(6):
                u=-s*(w-46)
                v=-d+54+k*14
                self.B(u,78,v,58,2,13,'702132' if k%2 else '992831','silk')
            self.post(-s*(w-24),0,-d+130,3,81,self.wood)
            self.post(-s*(w-24),76,-d+130,4.2,2,GOLD,'gold')
        elif self.kind=='bay':
            # Side study with a small glazed screen and brass-framed cabinets.
            for k in range(3):
                x=-s*(w-35)-s*k*8;v=2-k*21
                B(x,29,v,2.5,55,19,self.a,'brocade')
                B(x+s*1.4,30,v,.61,43,16,IVORY,'silk')
                B(x,56,v,4,2.2,21,HONEY,'gold')
                for a in (-1,1):B(x,29,v+a*9,4,59,2,self.dark,'wood')
                self.block(x,v,6,19)
                b=Brush(self.m,lambda u,y,e:(x+s*(1.9+e),y+30,v+u),.32)
                lotus(b)
            self.eaves(s*(w-60),82,-d+34,111,38,14,JADE)
            self.rack(-s*(w-52),-d+15,76,31,'paper',1)
        else:
            # Moon-viewing room with a curtained corner couch.
            q=-s
            a=q*(w-35)
            for y,u,c in [(3,1.,self.dark),(9,.97,self.wood),(13,.9,self.a)]:
                B(a,y,-26,40*u,6,87*u,c,'wood' if y!=13 else 'silk')
            self.block(a,-26,40,86)
            self.E(a,18,-57,14,5,5,IVORY,12,5,'silk')
            for k in range(3):
                B(a,16.21,-37+k*14,36,.4,1,HONEY,'silk')
            for i in range(6):
                z=-62+13*i
                B(a+q*18,54,z,3,58,11,self.a,'silk')
                B(a,79,z,37,1,12,TEA,'silk')
            self.curtain(a,80,10,40,20,self.a)
            for p in (-18,18):self.post(a+p,0,10,1.85,82,self.dark)
            self.eaves(0,93,-d+18,120,21,8,self.a)

    def stool(self,x,z,r,c):
        self.block(x,z,2*r,2*r)
        for k in range(4):
            a=k*pi/2+.75
            self.post(x+r*.6*cos(a),0,z+r*.6*sin(a),1.53,10,self.wood)
        self.post(x,9,z,r,2.1,self.dark)
        self.post(x,11,z,r*.99,1,HONEY)
        self.E(x,12,z,r*.95,2.44,r*.95,c,12,4,'brocade')

    def finishing(self):
        B,L,E,d,w,j=self.B,self.L,self.E,self.d,self.w,self.j
        side=-1 if self.x>0 else 1
        # A stream glimpsed through the main arcade. Fine pale strokes on
        # three different planes read as glints of water, separated by piers.
        if self.kind in ('water','porch'):
            b=Brush(self.m,lambda a,v,e:(a,v,-d-36+e))
            b.wash([(-162,18),(162,18),(162,-31),(-162,-31)],'356d73',.01)
            for i in range(37):
                a=self.u(-151,130);v=self.u(-8,17)
                b.stroke([(a,v),(a+12,v+.42),(a+23,v)],self.u(.45,1.3),'87b3aa',.15)
            for t in (-1,1):
                x=t*(34+j%6*11)
                v=12 if t==-1 else 6
                b.wash([(x-19,v+4),(x+19,v+4),(x+13,v-1),(x-12,v-1)],INK,.26)
                b.stroke([(x-3,v),(x-3,v+23)],.98,TEA,.36,.6)
                b.wash([(x-5,v+6),(x-5,v+20),(x-16,v+8)],RED,.39)
                b.wash([(x-1,v+20),(x+14,v+6),(x-1,v+6)],IVORY,.36)
            if self.kind=='water':
                for k in range(26):
                    a=self.u(-136,136)
                    if abs(a)<37:continue
                    h=self.u(14,42)
                    b.stroke([(a,84),(a+1,67),(a+5,84-h)],1.2,GREEN,.67)
                    for p in range(round(h/4)):
                        b.leaf(a+p*.44,83-p*4,4 if p%2 else -4,-5,1.36,'527751','8c9f56',.78)
        if j in (4,9,23,27,44):
            # Dried bundles, courier tubes, rope and theatre gongs share a
            # gantry but remain readable as separate tools at street scale.
            x=-side*(w-33)
            for k in range(3):
                a=x-14+14*k
                v=-d+40
                L((a,86,v),(a,self.u(50,63),v),.92,HONEY,'wood')
                if j==9:
                    for n in range(6):
                        r=n*tau/6
                        L((a,66,v),(a+cos(r)*6,49,v+sin(r)*5),1.78,'8eac51','leaf')
                        E(a+cos(r)*6,49,v+sin(r)*5,2.4,4.5,2.1,GREEN if k!=2 else 'bb6839',7,3,'leaf')
                    self.post(a,63,v,2.7,2,RED,'silk')
                elif j in (4,23):self.scroll(a,44-k*2,v,21,IVORY)
                elif j==27:
                    for r in range(3):
                        self.hoop(a,49+4*k,v+r,8+.84*r,1.32,HONEY,n=21)
                else:
                    self.C((a,55,v),(a,55,v+2),6.6,HONEY,18,None,'gold')
                    E(a,55,v+2,4,4,2.5,GOLD,9,4,'gold')
            L((x-26,86,-d+40),(x+26,86,-d+40),3,self.wood,'wood')
            for k in [-20,20]:L((x+k,85,-d+40),(x+k,83,-d+4),3,self.wood,'wood')
        if j in (15,26):
            # Balance beam, chains and brass pans on a side stand.
            u=-side*(w-46);v=0
            self.block(u,v,56,12)
            self.post(u,0,v,8,4,HONEY)
            self.post(u,3,v,2.32,50,self.wood)
            L((u-28,44,v),(u+28,48,v),1.7,HONEY,'wood')
            E(u,46,v,3,3,3,GOLD)
            for t in [-1,1]:
                a=u+t*21
                self.post(a,23+t*2,v,7,.97,GOLD,'gold')
                for k in range(3):
                    q=k*tau/3
                    L((a,46+t*1.5,v),(a+7*cos(q),23+2*t,v+7*sin(q)),.47,HONEY,'gold')
                E(a,25+2*t,v,3.5,2.4,3,JADE if t<0 else TEA)
        if j in (2,35,39):
            for k in range(9):
                a=-89+k*22
                height=self.u(58,73)
                v=-d+19
                self.post(a,height,v,.34,89-height,HONEY,'gold',6)
                b=Brush(self.m,lambda p,q,e:(a+p,height+q,v+e))
                for t in range(5):
                    q=t*tau/5
                    def p(u,r):return (sin(u)*r,cos(u)*r)
                    b.wash([(0,0),p(q-.6,1.64),p(q,4.13),p(q+.6,1.64)],GOLD,.28,'glow')
        if j in (2,9,14,16,19,24,26,32,36,37,39):
            # Indoor footlights and paper lanterns, all clear of the stair.
            for t in (-1,1):
                u=t*(w-65);v=73
                self.post(u,0,v,6,4,self.dark)
                self.post(u,4,v,1.84,17,self.wood)
                self.post(u,19,v,6,2,GOLD,'gold',8)
                self.post(u,21,v,5.3,9,'ff9942','paper',8)
                self.post(u,30,v,7,4,self.a,'roof',8,1.9)
                self.block(u,v,12,11,4)
                for k in range(4):
                    self.post(u+5*cos(k*pi/2),20,v+5*sin(k*pi/2),.47,11,INK,n=5)
                self.m.light(u,25,v,'ffad54',45,.6)
        if j in (3,5,8,16,20,21,27,32,36,39):
            for t in (-1,1):
                a=-side*(w-5)
                v=-d+37 if t==-1 else -d+64
                h=44 if t==-1 else 37
                b=Brush(self.m,lambda u,q,e:(a+side*(1.8+e),h+q,v+u))
                b.wash([(-11,23),(11,23),(11,-24),(-11,-24)],IVORY)
                b.stroke([(-9,19),(-9,-20),(9,-20),(9,19)],.86,HONEY,.18,.86)
                for k in range(3):
                    flower(b,0,k*11-10,3.8,k+j)

    def dress(self):
        x,z,j=self.x,self.z,self.j
        B,L,E,w,d=self.B,self.L,self.E,self.w,self.d
        self.brackets()
        self.finishing()
        self.stairsign()
        side=-1 if self.x>0 else 1
        # Construction and occupation are independent; each room gets its own
        # silhouette from the entrance and its own choice of storage.
        stores={
            1:'bread',2:'books',3:'paper',4:'paper',5:'spools',6:'jars',8:'jars',9:'drawers',10:'spools',
            13:'books',14:'paper',15:'drawers',16:'cargo',18:'books',19:'spools',20:'spools',21:'spools',
            23:'drawers',24:'books',25:'jars',26:'cargo',27:'paper',29:'paper',32:'paper',34:'books',
            35:'books',36:'drawers',37:'pots',38:'bread',39:'paper',42:'pots',43:'books',44:'cargo'}
        stock=stores[j]
        if self.open:
            if self.kind=='star':
                self.rack(side*106,-d+24,56,24,'paper',1)
            elif self.kind=='porch':
                self.rack(side*83,-d+26,93,39,stock,2)
            else:
                self.rack(side*103,-d+27,61,24,stock,1)
        else:
            self.rack(side*(w-61),-d+24,(99 if self.kind=='gallery' else 78),
                      71 if self.kind in ('gallery','bay') else 57,stock,
                      4 if self.kind in ('gallery','bay') else 3)
        if self.kind in ('star','water'):
            x0=0 if self.kind=='star' else side*11
            b=Brush(self.m,lambda a,v,e:(x0+a,.12+e,1-v))
            for k in (54,57,65):b.arc(0,0,k,0,tau,1.02,HONEY)
            for n in range(32):
                a=n*tau/32
                b.stroke([(57*cos(a),57*sin(a)),(65*cos(a),65*sin(a))],1 if n%2 else 3,GOLD)
            if self.kind=='star':
                for i in range(12):
                    q=i*tau/12
                    b.dot(61*cos(q),61*sin(q),1.65,1.65,IVORY,.35)
        elif self.kind in ('moon','curtain','gallery') or j in (4,8,32,44):
            self.rug(4*side,26,121 if self.j%2 else 153,70)
        # Front corners are low so the avatar never disappears behind props.
        for s in (-1,1):
            a=s*(w-29)
            v=51 if s==side else 35
            if (s+j)%4==0:
                self.crate(a,0,v,36,22,23)
                self.crate(a+s*6,22,v,21,14,18)
                self.block(a,v,36,23)
            else:
                self.pot(a,0,v,11,'bloom' if self.palette in [0,1,5] else 'leaf')
                self.block(a,v,23,23)
                if self.open:self.pot(a-16*s,0,v+9,6)
        if j in (1,6,8,9,15,16,19,23,25,26,27,38,42):
            # Stacked stores, trays of fruit and sealed pots.
            v=side*(w-51)
            self.desk(v,-19,59,33,19)
            for k in (-1,0,1):
                a=v+k*17
                if j in (6,8,25,38):
                    self.vessel(a,19,-19,7,14,'673729',True)
                    self.post(a,32,-19,6,2,RED,'silk',9,3)
                elif j in (1,9,23,19):
                    self.post(a,19,-19,8,2,HONEY)
                    for n in range(10):
                        p=n*2.4;r=1.85*sqrt(n)
                        E(a+cos(p)*r,22.8,-19+sin(p)*r,1.74,2.1,1.9,
                          IVORY if j in (19,1) else self.pick([GREEN,'db7c32','6d924a']),6,3,'solid')
                elif j in (15,16,26):self.crate(a,19,-19,14,11,16)
                elif j==27:self.reel(a,19,-19,6.8,17,HONEY)
                else:self.vessel(a,19,-19,7,12,IVORY,True)
        elif j in (4,13,24,34,35):
            a=side*(w-52)
            self.desk(a,-20,56,29,22)
            self.books(a+10,22,-21,3,19)
            for n in range(4):self.scroll(a-19+n*5,22,-24,self.u(13,21),IVORY)
            self.vessel(a+17,22,-12,3.4,4,JADE)
        elif j in (5,10,20,21,32,36,39):
            v=side*(w-56)
            for s in (-1,1):B(v+30*s,26,-12,3,52,4,self.wood,'wood')
            B(v,52,-12,70,3,4,self.dark,'wood')
            for k in range(3):
                self.curtain(v+(k-1)*19,51,-11,18,self.u(26,44),
                             (['563755','e5a14b','41655b'] if self.palette==1 else [RED,'24747a',IVORY])[k])
            self.block(v,-12,62,9)
        else:
            a=side*(w-48)
            self.desk(a,-18,48,25,20)
            self.pot(a+10,20,-18,7,'bloom')
            self.vessel(a-11,20,-18,6,10,JADE,True)
        if self.kind in ('porch','water','star'):
            self.pot(-side*(w-39),0,-d+30,10,'bloom')
        self.m.light(x*.90,self.h+24,z+28,'ffcf80' if self.palette!=2 else '9ed0ff',82,.76)

def build(m,j):
    return Loft(m,j).make()

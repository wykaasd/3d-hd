"""Side rooms in the unused wings of the Qinghe ground floors.

All plans face -Z. Author the detail on the east and reflect complete faces
for west wings. Thus a spiral motif, support bracket or tube's winding also
reflects. No objects in the existing house are removed by this module.
"""
from math import pi, tau, sin, cos
from random import Random
from craft import Model, hexcol
from brushwork import Brush, sprig, lotus, ceramic, bell, swallow, crane, landscape

# Exterior treatment, outer wall coordinate, clear walk edge, south end inset.
# Some of the longer side rooms have a low chest or seat at the foot. The
# short ones simply terminate at the balustrade, level with the existing floor.
BAYS={
    0:('water',184,136,13),  2:('sky',182,138,29),
    3:('store',178,134,12),  7:('water',185,134,28),
   10:('stage',180,135,30), 11:('wash',184,135,12),
   12:('water',185,135,12), 14:('sky',179,137,28),
   15:('mine',186,134,31),  17:('kiln',185,132,14),
   21:('stage',180,135,12), 22:('wash',184,135,29),
   24:('stage',182,136,12), 28:('water',185,136,13),
   29:('sky',181,137,13),   30:('kiln',184,134,31),
   31:('water',185,135,13), 33:('studio',179,136,27),
   35:('sky',180,135,28),   36:('stage',182,136,12),
   39:('stage',180,135,27), 40:('kiln',185,135,27),
   41:('water',183,134,12), 42:('studio',180,137,16),
   45:('mine',185,132,27),
}
INK='252338';WARM='b46431';GOLD='e6a749';HONEY='b57a3d';MILK='ffe7b1'
CREAM='fff4d7';SAND='ce9663';POT='8b4634';RIM='96542e';STONE='67626a';SMOKE='584450'
GREEN='659139';TEAL='21515c';JADE='358a80';MINT='8fd9b7';BLUE='3b6499'
NAVY='27334e';FIRE='ff832f';RED='bb3829';PLUM='872d46';PINK='fe9080'
LEAVES=['458341','639643','38905a','84bd49','c2c949']
BRICK=['774336','8f4b39','6f443c','754341','9b5344','a65c41']
PAPER=['ffbd73','ffd494','f0bf87','f1b37c']


def tint(c,d):
    return tuple(min(255,max(0,round(k+d))) for k in (hexcol(c) if isinstance(c,str) else c))


class _Side(Model):
    """Route the craft primitives and the hand-painted details to one side."""
    def __init__(self,m,s):
        self.target=m
        self.sign=s
    def face(self,pts,color,mat='solid'):
        if self.sign<0:pts=[(-x,y,z) for x,y,z in reversed(pts)]
        self.target.face(pts,color,mat)
    def light(self,x,y,z,*args):
        self.target.light(x*self.sign,y,z,*args)
    def group(self,name):
        self.target.group(name)


def build(m,j,s,front,wood,dark,accent):
    assert s in (-1,1) and j in BAYS
    style,outer,edge,inset=BAYS[j]
    outer=min(184,outer)  # The turned stone plinth adds 3.21 at the corners.
    old=m.current
    a=_Side(m,s)
    lamp=a.light
    B,L,C,E,F,T,Q=a.box,a.beam,a.tube,a.ell,a.face,a.tri,a.quad
    rng=Random(48697+j*3277)
    pick,r,integer=rng.choice,rng.uniform,rng.randint
    stone=style in ('mine','kiln','store')
    water=style in ('water','wash')
    bright=[accent,JADE,BLUE,MILK,PLUM,RED,'c79460']
    stop=front-inset
    def board(x,y,z,w,h,d,c=wood):
        B(x,y,z,w,h,d,c,'wood')
    def tube(x,y,z,size,c,h=1,b=None,mat='wood',n=10):
        C((x,y,z),(x,y+h,z),size,c,n,b,mat)
    def dot(x,y,z,size,c,mat='solid'):
        E(x,y,z,size,size,size,c,7,3,mat)
    def rod(p,q,c=wood,w=1.16,mat='wood'):
        L(p,q,w,c,mat)
    def arc(x,y,z,rx,ry,c,w=1.6,lo=0,hi=tau,mat='gold',n=22):
        def pt(k):
            t=lo+(hi-lo)*k/n
            return x+rx*cos(t),y+ry*sin(t),z
        for k in range(n):L(pt(k),pt(k+1),w,c,mat)
    def diamond(x,y,z,h,c=GOLD):
        Q((x-h*.63,y,z),(x,y+h,z),(x+h*.63,y,z),(x,y-h,z),c,'brocade')
    def plank(x,y,z,w,d,material='wood',base=.1):
        # Low plinth, brass lip and feet. Top is exactly at the supplied y.
        for sign in (-1,1):
            for v in (-1,1):
                B(x+sign*(w/2-3),base+(y-base)*.47,z+v*(d/2-3),3.5,y-base-1,3.5,
                  dark if material=='wood' else STONE,material)
            B(x,y-4,z+sign*(d/2-3),w-1,4,3,dark,material)
        B(x,y-1.51,z,w,3,d,wood if material=='wood' else STONE,material)
        B(x,y-2,z,w+.27,.8,d+.3,HONEY,'gold')
        return y
    def jar(x,y,z,radius,c,full=False):
        for u,v,bot,top in [(0,.15,.62,.69),(.15,.78,.69,1),(.78,1.21,1,.87),(1.21,1.56,.87,.48),(1.56,1.81,.48,.49)]:
            tube(x,y+u*radius,z,radius*bot,c,(v-u)*radius,top*radius,'slate')
        h=y+radius*1.81
        tube(x,h,z,.61*radius,HONEY,.81,None,'gold')
        tube(x,h+.82,z,.47*radius,INK,.19,None,'slate')
        if full:tube(x,h+1,z,.66*radius,RED,1.7,.5*radius,'silk')
        return h+1
    def bowl(x,y,z,size,c,liquid):
        tube(x,y,z,.56*size,c,size*.62,size,'slate')
        tube(x,y+size*.62,z,size,CREAM,.8,None,'slate')
        tube(x,y+size*.62+.8,z,size*.83,liquid,.24,None,'slate')
    def planter(x,y,z,size=7,petal=CREAM):
        h=jar(x,y,z,size,JADE)
        for k in range(11):
            u,v=cos(2.4*k),sin(2.4*k)
            p=(x+u*size*r(.71,1.58),h+r(8,20),z+size*v*r(.8,1.54))
            rod((x,h,z),p,GREEN,.55,'grass')
            xx,yy,zz=p
            for q in (-1,1):
                T((xx,yy-4,zz),(xx+q*4,yy-2,zz+2),(xx+q*4.7,yy+1,zz+.67),pick(LEAVES),'leaf')
            if k%2:
                for t in range(5):
                    u,v=cos(t*tau/5),sin(t*tau/5)
                    E(xx+u*1.6,yy+v*1.6,zz,1.78,1.41,1.2,petal,5,2,'leaf')
                dot(xx,yy,zz+1,.92,GOLD)
    def basket(x,y,z,size,c,colors=None):
        tube(x,y,z,size*.81,c,size,size,n=12)
        for k in range(5):
            tube(x,y+.23*k*size,z,size*(.84+.044*k),dark if k==1 else HONEY,.87,n=12)
        tube(x,y+size,z,size*.88,dark,.26)
        if colors:
            for q in range(15):
                u=cos(q*2.4)*size*(q/20);v=sin(q*2.4)*size*(q/20)
                E(x+u,y+size+1.6,z+v,2.87,2.59,3.34,pick(colors),6,3,'silk')
        return y+size+.32
    def mat(x,y,z,w,d,c):
        B(x,y+.34,z,w,.62,d,c,'brocade')
        for sign in (-1,1):
            B(x+sign*(w/2-1.5),y+.69,z,1.52,.24,d,GOLD,'silk')
            B(x,y+.68,z+sign*(d/2-1.7),w,.22,1.67,HONEY,'silk')
        for t in range(5):
            for sign in (-1,1):
                u=x+sign*(w/2-3.1)
                v=z+(t-2)*(d-10)/5
                B(u,y+.74,v,1,.22,2.81,MILK,'silk')
    def silk(x,y,z,w,h,c,n=8):
        def p(q,u):
            return x+((q/n)-.5)*w*(.39+.63*(u*2-1)**2),y+u*h,z+1.8*sin(q*1.44+u*.68)
        for k in range(n):
            for q,t in enumerate((.11,.45,.52,.76,1)):
                lo=(0,.11,.45,.52,.76)[q]
                col=GOLD if q==2 else tint(c,13*sin(k*1.47))
                Q(p(k,lo),p(k+1,lo),p(k+1,t),p(k,t),col,'silk')
            rod(p(k,.11),p(k+1,.11),GOLD,1.27,'gold')
    def roll(x,y,z,w,c):
        for u,v,t,k in ((-.5,.5,2.87,c),(-.09,.09,3.34,GOLD),(-.57,-.5,1.5,HONEY),(.5,.57,1.5,HONEY)):
            C((x+u*w,y+2.91,z),(x+v*w,y+2.91,z),t,k,9,mat='silk')
    def tea(x,y,z):
        ceramic(a,(x+3,y+1.45,z-4),'tea',.74)
        for u in (-8,4,15):bowl(x+u,y,z+8,4.87,MINT,'814114')
    def lightbox(x,y,z,h,radius=5,c='ffaf48'):
        for k in (-1,1):
            tube(x,y+k*h*.5,z,radius*1.12,dark,1.78,n=8)
            tube(x,y+k*h*.44,z,radius*1.08,GOLD,.94,None,'gold',8)
        tube(x,y-h*.5+1,z,radius,c,h-.28,None,'glow',8)
        for k in range(6):
            u=cos(k*pi/3)*radius;v=sin(k*pi/3)*radius
            board(x+u,y,z+v,.72,h,.72)
        lamp(x-4,y,z+4,'ffaa53',84,1.21)
    def standard(x,z,h=39):
        tube(x,.1,z,6,dark,4.7,4.21,'wood')
        tube(x,4,z,1.56,HONEY,h-7)
        lightbox(x,h,z,13)
        tube(x,h+8,z,7.6,INK,3,2.41,'roof',8)
        dot(x,h+12,z,1.73,GOLD)
    def reel(x,y,z,c,high):
        tube(x,y,z,3,HONEY,high+4)
        tube(x,y+2,z,5.83,c,high,None,'silk')
        tube(x,y+high+2,z,6.23,wood,1.88)
        tube(x,y+2+high*.5,z,6,GOLD,1.57,None,'gold')
    def post(x,z,h=83,start=0):
        tube(x,start,z,5.21,STONE,6,4.71,'stone')
        tube(x,start+5,z,3.36,dark,h-start-5,None,'wood',8)
        for y in (start+7,h-12,h-4):
            tube(x,y,z,4.21,HONEY,2.43,None,'wood',8)
            tube(x,y+2.5,z,4.25,GOLD,.76,None,'gold',8)
    def sill(x,z,w,y):
        B(x,y,z,w,4,5,dark,'wood')
        B(x,y+1,z+2.69,w,.94,.92,GOLD,'gold')
    def railing(x,z,length,along,h=18,y=0):
        n=max(2,int(length/19))
        for k in range(n+1):
            t=length*(k/n-.5); u=x if along else x+t;v=z+t if along else z
            board(u,y+h*.5,v,2.84,h+2,2.84,dark)
            if k%2==0:dot(u,y+h+1.3,v,2,GOLD)
        for k,c in ((3,dark),(h-2,wood),(h,HONEY)):
            board(x,y+k,z,3.1 if along else length,1.57 if k==h else 3.7,length if along else 3.1,c)
    def chest(x,z,w,h,d,base=0):
        board(x,base+h/2,z,w,h,d,accent)
        for k in (-1,1):
            board(x,base+h*.5+(h*.5-1.5)*k,z,w+.6,2.56,d+.72,dark)
            B(x+k*w*.37,base+h*.5,z,2.6,h+.3,d+1.1,RIM,'gold')
        B(x,base+h*.66,z+d*.5+.88,6,7,1,GOLD,'gold')
        arc(x,base+h*.56,z+d*.5+1.67,2,2,dark,1,n=10)
    def books(x,y,z,n):
        for k in range(n):
            u=x+r(-.65,.65)
            B(u,y+3.1*k+1.1,z,17,2.23,11,MILK,'paper')
            B(u,y+3.1*k+2.57,z,17.51,.86,11.63,pick(bright),'brocade')
            B(u-4,y+3.1*k+3.13,z,3.4,.34,9,CREAM,'paper')
    def page(x,y,z):
        B(x,y+.17,z,19,.3,15,CREAM,'paper')
        for k in range(5):
            for u in range(3):B(x+3.1*(k-2),y+.42,z+(u-1)*3.64,1.5,.23,r(1.3,2.71),INK,'brocade')
        B(x+7,y+.45,z+5,3.1,.31,3.11,RED,'paper')
    def waterpot(x,y,z,s):
        h=basket(x,y,z,s,HONEY)
        tube(x,h,z,s*.88,'338a91',.32,None,'water',14)
        return h+.32
    def petals(x,y,z):
        for q in range(8):
            t=q*pi/4
            E(x+cos(t)*3.76,y+1,z+sin(t)*3.76,2.43,3.7,2.19,PINK if q%2 else MILK,7,3,'leaf')
        dot(x,y+3,z,2.44,GOLD)
    def bamboo(x,y,z,h):
        for n in range(4):
            u=x+r(-3,4);v=z+r(-7,7)
            top=h*r(.63,1.13)
            C((u,y,v),(u-5,y+top,v),1.8,'65763e',7,.88,'wood')
            for k in range(6):
                x1=u-5*(k+1)/7
                y1=y+top*(k+1)/7
                tube(x1,y1,v,1.83,'bdd067',.74,n=6)
                if k<2:continue
                for t in range(4):
                    d=r(-12,12)
                    T((x1,y1,v),(x1+r(-6,3),y1+3,v+d*.4),(x1+r(-7,4),y1+r(-5,8),v+d),
                      pick(LEAVES),'leaf')

    # A stepped footprint, not a second room-sized plate. Some bays jut
    # farther out at the north, the others at the gallery or the south end.
    a.group('bay_base')
    rear=outer-4 if j in (0,11,12,21,22,24,28,29,31,33,35,41) else outer
    toe=outer-9 if j in (2,3,10,14,15,17,21,24,30,35,36,40,45) else outer
    # Perpendicular returns are structural supports, not furniture.
    first=-41
    last=front-32
    spans=[(-104,first,rear),(first,last,outer),(last,front,toe)]
    for lo,hi,wall in spans:
        width=wall-163
        B(163+width*.5,-11.55,(lo+hi)/2,width+1,22.54,hi-lo,'403239','slate')
        count=max(2,round((hi-lo)/10))
        for k in range(count):
            mid=lo+(hi-lo)*(k+.5)/count
            B(163+width*.5,-.61,mid,width,1.55,(hi-lo)/count-.22,
              tint('685957' if stone else wood,r(-13,13)),'slate' if stone else 'wood')
        board(wall-1,-6,(lo+hi)*.5,5,12,hi-lo,dark)
        B(wall-1,-2,(lo+hi)*.5,5.67,1.54,hi-lo,RIM,'gold')
    board((toe+163)*.5,-3,front-2.2,toe-163,7,4,dark)
    B((toe+163)*.5,-1.31,front-2.2,toe-163,1,4.31,GOLD,'gold')
    board((rear+163)*.5,32,-102.5,rear-163,65,3,dark)
    # A clear, low strip marks the threshold in an open cutaway.
    border=accent if not stone else SMOKE
    B(108,.22,(-38+stop)*.5,3,.17,stop+38,wood if stone else dark,'wood')
    for x in (106.21,109.8):B(x,.31,(-38+stop)*.5,.72,.18,stop+38,GOLD,'gold')
    if water:
        for z in range(-35,int(stop)-4,14):
            B(129,.27,z+6,32,.31,13.53,
              tint('865334' if style=='water' else '704232',r(-8,8)),'wood')
            for x in (115,143):dot(x,.42,z+6,.67,HONEY)
    elif stone:
        for q in range(4):
            u=112+q*9
            for k in range(7):
                delta=(stop+38)/7
                B(u,.25,-38+delta*(k+.5),8.63,.32,delta-.5,
                  tint(STONE if style=='mine' else '935f48',r(-12,9)),'slate')
    elif style=='stage':
        mat(127,.15,(stop-35)/2,31,stop+35,accent)
    else:
        mat(128,.13,(stop-35)/2,31,stop+35,dark)
        # A near-side line of stars recedes into a dim observatory.
        for q in range(5):
            z=-25+(stop+12)*q/4
            xx=128+7*sin(q*1.69+j)
            tube(xx,.84,z,1.83,MILK,.32,None,'gold',6)
            if q:rod((lastx,.94,lastz),(xx,.94,z),RIM,.54,'gold')
            lastx,lastz=xx,z
    # A low return across the southern edge. Set it back from the existing
    # main room post at x=104, z=50/61 and from the open connecting lane.
    a.group('hide_bay_edge')
    h=10 if stone else 14 if water else 12
    width=toe-109
    railing(109+width/2,front-2.4,width,False,h)
    if front<101+j%4*5-8:
        # The original foyer protrudes in front of a short side bay.
        # A slender fascia covers the vertical transition on the step.
        board(106,-5.5,front-2,6,10,4,dark)
    if inset>20:
        if style=='stage':
            chest(130,front-11,32,14,13)
            roll(130,14.1,front-11,26,accent)
        elif stone:
            plank(129,12,front-11,35,14,'stone')
            for k in range(3):
                if j==15:
                    E(118+11*k,15,front-11,4,4,4,pick([JADE,TEAL,RIM]),6,3,'stone')
                else:
                    bowl(118+11*k,12,front-11,5,POT,accent)
        elif j==7:
            plank(128,12,front-12,33,15)
            mat(128,12,front-12,31,13,TEAL)
        else:
            plank(130,13,front-11,35,15)
            if j==14:roll(130,13,front-10,26,PLUM)
            elif j==22:basket(130,13,front-11,8,HONEY,[BLUE,CREAM])
            else:books(122,13,front-10,2)
    def lattice(x,z0,z1,h,c,style_index):
        length=z1-z0
        mid=(z1+z0)*.5
        B(x,12,mid,4,24,length,dark,'wood')
        B(x,24+(h-24)*.5,mid,2,h-24,length,c,'paper')
        B(x-2,11,mid,1.61,12,length,accent,'brocade')
        for y0 in (3,19,24,h-8,h):board(x-1,y0,mid,6,3,length+3,wood if y0==19 else dark)
        for n in range(5):
            v=z0+n*length/4
            board(x-2,(h+21)*.5,v,3,h-22,1.47,wood)
            if n==4:continue
            if style_index==0:
                board(x-2,42,mid,3,1.43,length,wood)
            elif style_index==1:
                for d in (-1,1):
                    rod((x-2.4,44+d*9,v),(x-2.4,44-d*9,v+length/4),dark,1.52)
            else:
                for dd in (-1,1):
                    rod((x-2.4,48,v),(x-2.4,48+dd*5,v+length/8),wood,1.41)
                    rod((x-2.4,48+dd*5,v+length/8),(x-2.4,48,v+length/4),wood,1.41)
        if style_index==2:board(x-2,36,mid,4,2.31,length,dark)
    def interior_bay():
        # Facing wall plus one or two returns: join the side room at its
        # narrowest cross section. Height always falls off towards the viewer.
        for k,(lo,hi,wall) in enumerate(spans):
            if k==0:lo+=3
            if k==2:hi-=2.5
            h=(83,72,41)[k]
            if k==2 and style in ('stage','studio'):
                railing(wall-2,(lo+hi)*.5,hi-lo,True,23)
            elif k==2:
                B(wall-2,h/2,(lo+hi)*.5,5,h,hi-lo,dark,'wood')
                board(wall-2,h,(lo+hi)*.5,7,4,hi-lo,accent)
            elif style in ('mine','kiln'):
                n=max(3,round((hi-lo)/16))
                for t in range(8 if k==0 else 6):
                    for q in range(n):
                        v=lo+(hi-lo)*(q+.5)/n
                        B(wall-2,5+10*t,v,6,9.61,(hi-lo)/n-.54,pick(BRICK) if style=='kiln' else tint(STONE,r(-22,12)),'stone')
                board(wall-2,80 if k==0 else 60,(lo+hi)*.5,8,4,hi-lo+6,dark)
                if k==1:
                    for y in (16,34):
                        board(wall-5,y,(lo+hi)*.5,4,4,hi-lo+4,dark)
                        board(wall-6,y,(lo+hi)*.5,4,1,hi-lo+4,HONEY)
            elif k==0 and style=='sky':
                B(wall-2,41,(lo+hi)*.5,4,82,hi-lo,NAVY,'brocade')
                for q in range(22):dot(wall-4,r(19,74),r(lo,hi),r(.62,1.44),MILK,'glow')
            elif k==0 and style=='stage':
                B(wall-2,42,(lo+hi)*.5,4,84,hi-lo,accent,'brocade')
                for q in range(7):
                    v=lo+(q+.5)*(hi-lo)/7
                    B(wall-5,41,v,3,78,8,tint(accent,(-1)**q*14),'silk')
                    B(wall-5.3,11+sin(q)*2,v,4,2,8,GOLD,'brocade')
            else:
                n=1 if hi-lo<=67 else 2
                for t in range(n):
                    u=lo+(hi-lo)*t/n
                    v=lo+(hi-lo)*(t+1)/n
                    lattice(wall-2,u,v,h,('f7b672' if style!='sky' else 'f7cf88'),(j+k+t)%3)
            h0=(83,69,40)[k]
            post(wall-2,lo+3 if k==0 else lo,h0)
            if k and wall!=spans[k-1][2]:
                start=spans[k-1][2]
                board((wall+start)*.5,h0*.5,lo,abs(wall-start),h0,4,wood)
                board((wall+start)*.5,h0,lo,abs(wall-start)+4,3.3,6,dark)
        post(toe-2,front-5.5,27)
    def veranda():
        # A stream occupies the recessed part of the footprint; the inner
        # balustrade encloses the walkable dock, with lilies on the outer side.
        for k,(lo,hi,wall) in enumerate(spans):
            u=148
            if k==0:lo+=3
            d=hi-lo
            if k==0:
                if style=='water':
                    railing(wall-2,(lo+hi)/2,d,True,29)
                    bamboo(wall-6,0,lo+21,57)
                else:lattice(wall-2,lo,hi,78,'ffc070',1)
                post(wall-2,lo+3,82)
                board(wall-2,80,(lo+hi)*.5,5,6,d,dark)
                continue
            B((u+wall)/2,1,(lo+hi)*.5,wall-u,1.8,d-.1,TEAL,'slate')
            Q((u,2,lo),(wall,2,lo),(wall,2,hi),(u,2,hi),'349895','water')
            board(wall,3,(lo+hi)*.5,4.31,6,d,dark)
            if k==1:railing(u,(lo+hi)*.5,d,True,19)
            else:board(u,3,(lo+hi)*.5,4.5,6,d,dark)
            if j in (0,7,31,41):
                for n in range(max(1,int(d/10))):
                    xx=r(u+9,wall-7);v=r(lo+5,hi-4)
                    tube(xx,2.75,v,r(4,6.8),pick(LEAVES),.62,None,'leaf',9)
                    if n%3==0:petals(xx,4,v)
            elif j!=28:
                for n in range(5):
                    xx=r(u+4,wall-4);v=r(lo+5,hi-4)
                    B(xx,2.49,v,1,.35,7,MINT,'slate')
        post(outer-2,first,71)
        post(outer-2,last,52)
        board(outer-2,52,(first+last)/2,4,4,last-first,wood)
        for v in (-32,last-15):
            bell(a,(outer-3,53,v),1.22,RED if j%2 else TEAL)
        if j in (7,31,41):
            bamboo(outer-4,2.3,last-13,67)
            board(outer-3,3,front-13,7,7,24,STONE)
    a.group('bay_wall')
    if water:veranda()
    else:interior_bay()
    # Main stage is separated from the central hall at the back only. The
    # opening between the cupboard and the south return always stays clear.
    a.group('bay_turn')
    x=138; z=-72
    platform=8 if style in ('stage','sky') else 4
    B(139,platform*.5,-72,65,platform,48,dark,'wood')
    B(139,platform-.63,-72,65,1.27,48,wood if not stone else STONE,'slate' if stone else 'wood')
    B(139,platform-2,-47.7,64,1.14,1.23,GOLD,'gold')
    if style in ('stage','sky'):
        post(110,-60,83)
        post(165,-60,83)
        sill(137.5,-60,64,83)
        for q in (1,-1):
            u=137.5+27.5*q
            rod((u,65,-60),(u-16*q,82,-60),wood,3.6)
            for t in range(3):
                board(u,74+t*2.89,-60,7+t*3.34,3,6,wood if t!=1 else RIM)
        if style=='stage':
            for d in (-1,1):silk(x+23*d,19,-60,10.76,56,accent)
            for q in range(9):
                u=112+6.4*q
                h=5+3.1*cos(q*.79)
                B(u,79-h*.5,-61,6.47,h,2.74,tint(accent,13*(-1)**q),'brocade')
                diamond(u,79-h+2,-59,1.27)
        else:
            for k in range(4):
                u=118+k*13
                diamond(u,77,-57,3.6)
                rod((u,81,-57),(u,75,-57),RIM,.73)
    elif stone:
        for q in (-1,1):
            B(x+q*28,27,-81,7,50,26,SMOKE,'slate')
            for h in range(6):
                B(x+q*28,4.5+8*h,-67,9,7.64,6,pick(BRICK) if style=='kiln' else tint(STONE,r(-19,19)),'stone')
        B(x,34,-90,54,58,4,INK,'slate')
        C((x,49,-90),(x,49,-88),27,INK,28,mat='slate')
        for k in range(13):
            lo=k*pi/13;hi=(k+1)*pi/13
            L((x+28*cos(lo),49+28*sin(lo),-79),(x+28*cos(hi),49+28*sin(hi),-79),29,
              pick(BRICK) if style=='kiln' else tint(STONE,r(-26,22)),8.7,'stone')
        arc(x,49,-64,23,23,HONEY,1.72,0,pi)
    elif water:
        post(164,-51,76)
        post(164,-91,76)
        board(164,75,-72,6,5,53,dark)
        board(164,70,-72,7,2,53,GOLD)
        for n in range(7):
            v=-94+7*n
            board(171,75,v,20,3,3.78,wood)
        if j%2==1:
            for v in (-58,-82):bell(a,(159,72,v),1.28,RED)
    else:
        for d in (-1,1):
            board(x+d*27,41,z-8,3.2,77,4,dark)
            board(x+d*27,4,z-8,7,7,13,wood)
        sill(x,z-8,64,78)
    # Supporting side-wall post and working light. The light never intrudes
    # into the connecting lane, even if the rear corner is heavily curtained.
    a.group('bay_lamp')
    if stone:
        lightbox(162,49,4,14,5)
        B(172,64,4,25,3.15,4,dark,'wood')
        rod((162,52,4),(162,64,4),GOLD,.78)
    elif water:
        board(156,2,last+15,13,4,13,dark)
        standard(156,last+15,29)
    else:
        B(166,64,-14,24,3.52,4,wood,'wood')
        rod((157,63,-14),(157,48,-14),RIM,.82)
        lightbox(157,46,-14,14,5.4,'ff9647' if j%3 else 'ffd794')
        tube(157,29,-14,1.72,RED,10,.82,'silk')
    lamp(x,46,-48,'ffbb68',67,.78)
    a.group('bay_work')
    if j==0:
        # A stand facing the opening, and a narrow warming tray in the gallery.
        y=plank(132,21,-68,46,31)
        tea(132,y,-68)
        tube(159,platform,-68,7,INK,14,8,'stone')
        tube(159,18,-68,7.4,HONEY,1.44,None,'gold')
        for t in range(8):
            dot(159+cos(t*.82)*4,20,-68+sin(t*.82)*4,2,pick([RED,FIRE,GOLD]),'glow')
        E(159,26,-68,7,6.41,6.51,STONE,9,5,'gold')
        arc(159,29,-68,6.53,7,INK,1.41,0,pi,'wood',12)
        C((155,26,-66),(150,32,-64),2,STONE,8,1,'gold')
        for q in (0,1):
            v=-21+37*q
            board(166,6,v,32,2,27,HONEY)
            h=basket(167,7,v,10,HONEY,LEAVES)
            rod((159,h,v-6),(176,h+2,v+4),wood,1.83)
        swallow(a,156,20,29,1,.88)
    elif j==2:
        # Brass equatorial ring, inclined alidade, star-chain and a sky screen.
        B(x,43,-88,49,69,2,NAVY,'brocade')
        for q in range(43):
            d=r(.43,1.23)
            E(x+r(-22,22),r(17,76),-86,d,d,.5,MILK,5,2,'glow')
        tube(x,8,-71,14,TEAL,5,12)
        tube(x,13,-71,7,RIM,12,3,'gold')
        arc(x,44,-70,20,21,GOLD,2.11)
        arc(x,44,-70,12,21,HONEY,1.41)
        for q in range(26):
            def point(k):
                v=k*tau/26
                return x+19*cos(v),44+6*cos(v)+sin(v)*3,-71+13*sin(v)
            rod(point(q),point(q+1),MINT,1.37,'gold')
            if q%6==0:dot(*point(q),1.91,GOLD,'gold')
        E(x,44,-70,6,6,6,'ffc441',11,7,'glow')
        rod((x-16,25,-70),(x+17,64,-70),GOLD,1.68,'gold')
        # Tripod and sighting tube.
        for q in range(3):
            rod((161+8*cos(q*2.1),0,26+8*sin(q*2.1)),(160,26,26),wood,2.1)
        C((160,21,34),(160,36,15),3.84,TEAL,11,5.76,'gold')
        C((160,36,15),(160,37,13),6.1,GOLD,12,mat='gold')
    elif j==3:
        # Armoury racks, a round guard shield and a folded cloak for the night.
        for t in range(5):
            u=117+t*10; v=57+6*(t%3)
            tube(u,5,-79,1.46,wood,v)
            tube(u,v-4,-79,2.28,RED,8,1.24,'silk')
            C((u,v+3,-79),(u,v+10,-79),2.7,STONE,6,0,'gold')
        for h in (10,42):board(x,h,-75,53,3.8,4,dark)
        C((133,23,-64),(133,23,-59),16,accent,19,mat='wood')
        arc(133,23,-58,15,15,GOLD,2.1)
        E(133,23,-58,5,5,2.48,RIM,11,5,'gold')
        for q in range(6):
            t=q*pi/3
            dot(133+11*cos(t),23+11*sin(t),-57,1.23,GOLD)
        chest(159,26,21,25,34)
        B(159,27,26,21,4,31,BLUE,'brocade')
        for k in range(2):roll(159,29,20+7*k,17,accent)
    elif j==7:
        # Lotus bed wraps the north end of the covered footway.
        B(x,8,z,56,8,37,STONE,'stone')
        B(x,12.41,z,52,.94,32,TEAL,'water')
        for d in (-1,1):
            B(x+d*27,14,z,3,6,36,tint(STONE,17),'stone')
            B(x,14,z+d*18,57,6,3,tint(STONE,17),'stone')
        for t in range(8):
            u=x+17*cos(2.43*t);v=z+11*sin(t*2.43)
            h=14+(3 if t%2 else 0)
            tube(u,h,v,5.69,pick(LEAVES),.68,None,'leaf')
            if t%2:
                rod((u,14,v),(u,26,v),GREEN,.86)
                petals(u,26,v)
        crane(a,(150,17,-87),-1,.97)
        E(164,2,17,9.87,7.83,14.7,STONE,8,4,'stone')
        planter(165,8,17,5.4,PINK)
    elif j==10:
        # Two tapered pennants and their hand-stitched contrasting hems.
        for d in (-1,1):
            u=x+12*d
            tube(u,8,-79,1.43,HONEY,59)
            dot(u,68,-79,2.32,GOLD)
            for q in range(6):
                def p(k,t):
                    return u+(k/6-.5)*19*(1-.92*t)+3*t,64-40*t,-76+sin(k+t)*1.87
                for t,b in ((0,.51),(.51,.61),(.61,1)):
                    Q(p(q,t),p(q+1,t),p(q+1,b),p(q,b),MILK if t==.51 else RED if d==1 else TEAL,'silk')
            diamond(u,55,-73,5,MILK)
            bell(a,(u+9,64,-76),.77,RED)
        board(x,65,-79,44,2.3,2.3,wood)
        plank(159,15,26,23,42)
        for k in range(3):reel(159,15,12+k*14,pick(bright),10+k*4)
        chest(x,-57,42,9,12,8)
    elif j==11:
        # Two dye vats and a wrung length fading from cream to indigo.
        for d in (-1,1):
            u=x+d*14
            h=waterpot(u,4,z,12)
            tube(u,h,z,10.5,JADE if d<0 else BLUE,.63,None,'silk')
            rod((u,10,z),(u+9*d,42,z-4),HONEY,2.32)
        board(x,68,-83,54,3,3,HONEY)
        for q in range(8):
            def p(k,t):
                return 123+3.5*k+3*sin(t*pi),69-40*t,-81+2*cos(k*1.4)+t*6
            for k,c in enumerate([CREAM,MINT,JADE,TEAL,BLUE,NAVY]):
                Q(p(q,k/6),p(q+1,k/6),p(q+1,(k+1)/6),p(q,(k+1)/6),c,'silk')
        for d in (-1,1):
            v=d*19
            B(164,6,v,25,3,10,dark,'wood')
            basket(165,8,v,8,HONEY,[MINT,BLUE,CREAM])
    elif j==12:
        plank(x,16,z,54,37)
        B(x,18,z,47,4,34,dark,'wood')
        for q in range(19):
            u=x+2.31*(q-9)
            board(u,20.41,z,2.11,1.44,29,wood if q%2 else HONEY)
        B(x,21.44,z,37,.5,23,MILK,'paper')
        for t in range(16):
            u=x+r(-16,16);v=z+r(-10,10)
            E(u,21.87,v,1.11,.44,1.38,pick([PINK,RED,GOLD]),6,2,'silk')
        for d in (-1,1):board(x+22*d,38,-83,2.39,43,2.46)
        board(x,56,-83,48,2.7,2.41,HONEY)
        for q in range(3):
            u=x+(q-1)*14
            B(u,44,-80,13,22,1,[CREAM,'ffdaca','e7bd7c'][q],'paper')
            board(u,54,-79,2,6,2,dark)
            for k in range(5):dot(u+r(-4,4),r(36,48),-79,.97,pick([RED,PINK,GOLD]))
        board(165,7,13,30,3,36,HONEY)
        for k in range(3):roll(164,8.5,7+k*7,22,MILK)
    elif j==14:
        # Graduated chime row with padded mallets on the lower stretcher.
        for s0 in (-1,1):
            board(x+s0*20,37,z,3.3,59,3.3,dark)
            board(x+s0*20,9,z,8,3,26,dark)
        for h in (27,61):
            board(x,h,z,52,4,6,RED)
            board(x,h+2,z,54,1.4,6.1,GOLD)
        for q in range(4):
            u=x+11.5*(q-1.5)
            bell(a,(u,60,z),1.99-q*.21,accent)
            bell(a,(u,26,z),.98-q*.09,RED)
        for d in (-1,1):
            rod((x+d*15,9,-54),(x+d*3,14,-64),HONEY,1.93)
            E(x+d*4,13,-62,3.1,3.39,4.57,RED,8,4,'brocade')
        for k in range(4):
            u=160;v=6+k*13
            h=58-k*4
            board(u,h,v,30,2.5,3.14)
            bell(a,(150,h,v),1.87,PLUM)
    elif j==15:
        # Ore trolley at the tunnel mouth. Exposed veins run down the wall.
        for d in (-1,1):
            board(x+d*16,5,-71,3,3,44,STONE)
            for q in (-1,1):
                v=z+q*12
                C((x+d*13,10,v),(x+d*19,10,v),5,INK,10,mat='gold')
        B(x,19,z,39,14,32,wood,'wood')
        for h in (14,25):board(x,h,z,42,2,34,dark)
        for k in range(25):
            u=x+r(-15,15);v=z+r(-11,11)
            E(u,r(26,31),v,4.8,r(3,6),5.1,pick([JADE,TEAL,STONE,HONEY]),6,3,'stone')
        for k in range(15):
            u=161+r(-6,5);v=-23+k*5.6
            h=r(11,29)
            E(u,h*.4,v,7,h*.69,8,pick([SMOKE,STONE,INK]),6,3,'cliff')
            C((u-2,h*.63,v),(u-5,h+5,v+3),4,pick([TEAL,JADE,'7aad7e']),5,.14,'gold')
        lamp(x,36,z+6,'7fdac5',44,.87)
    elif j==17:
        # Brick forge with a suspended crucible and a hammer rack by the wall.
        for h in range(3):
            for k in range(12):
                t=k*tau/12
                if abs(t-pi/2)<.47 and h<2:continue
                B(x+17*cos(t),7.8+h*7,z+16*sin(t),6,6.65,8.32,pick(BRICK),t,'stone')
        tube(x,25,z,20,INK,3.1,None,'slate',18)
        for k in range(12):
            E(x+r(-8,8),10,z+13+r(-3,2),2,r(3,8),3.5,pick([FIRE,RED,GOLD]),6,3,'glow')
        bowl(x,28,z,15,STONE,FIRE)
        arc(x,37,z,13,15,INK,2,0,pi,'gold')
        rod((x,53,z),(x,74,z),RIM,2)
        lamp(x,32,z+13,'ff7d24',82,1.37)
        plank(160,16,29,25,47,'stone')
        for k in range(3):
            v=15+13*k
            board(160,18,v,21,3,3,HONEY)
            B(154,20,v,5,7,11,STONE,'slate')
    elif j==21:
        # Dressing bay. Angled full-length mirror with a jade sash beside it.
        B(x,40,-85,34,58,5,dark,'wood')
        B(x,40,-82,30,54,1.4,GOLD,'gold')
        B(x,40,-81,28,52,1,MINT,'slate')
        for t in (0,7,18):
            Q((125,28+t,-80),(149,43+t,-80),(150,48+t,-80),(125,32+t,-80),CREAM,'slate')
        B(x,22,-78,21,5,5,JADE,'brocade')
        for d in (-1,1):diamond(x+8*d,22,-75,2.6)
        plank(x,13,-57,31,14)
        mat(x,13,-57,28,12,PLUM)
        board(164,51,16,4,4,55,HONEY)
        for k in range(4):
            v=1+11*k
            B(160,33,v,14,37-k*3,3,pick(bright),'silk')
            B(160,20+1.5*k,v,15,2.1,3.3,GOLD,'brocade')
    elif j==22:
        h=waterpot(x,4,z,17)
        for k in range(4):
            E(x+2*k,h+1,z+2*k,4,2.1,6.1,BLUE,7,3,'silk')
        for k in range(7):
            board(x,22+k*3,z-4-k*1.64,17,2.8,3,HONEY if k%2 else wood)
        rod((125,21,z),(117,43,z+4),wood,4.4)
        # Planks on two piers carry a wash line over the stream.
        for v in (-10,58):
            tube(164,2,v,2.27,HONEY,44)
            board(164,5,v,25,4,5,dark)
        rod((164,45,-10),(164,45,58),HONEY,1.69)
        for k in range(4):
            B(164,33,-1+15*k,2.11,26,12,[BLUE,CREAM,MINT,JADE][k],'silk')
            board(164,45,-1+k*15,4,6,1.88,HONEY)
    elif j==24:
        # A small music platform. Two lutes at rest behind the guest cushion.
        for d in (-1,1):
            u=x+11*d
            E(u,25,z,9.44,13,6.21,HONEY if d<0 else POT,11,7,'wood')
            board(u,46,z,5.4,37,4.6,dark)
            for k in range(9):board(u,39+k*2.6,z+2.51,6.1,1.14,1,HONEY)
            board(u,21,z+6,11,2.3,2,dark)
            for q in range(4):
                rod((u+q-1.5,21,z+7),(u+q-1.5,64,z+3),MILK,.38)
            for q in (-1,1):
                board(u+q*3,59+q*3,z,5,2,2,HONEY)
            board(u,11,z,12,4,9,dark)
        mat(x,8,-56,22,11,RED)
        plank(161,17,16,22,42)
        B(161,21,16,12,4,39,dark,'wood')
        for q in range(7):board(156+q*1.68,23.51,16,.65,.59,38,MILK)
        for v in (1,32):board(161,23,v,16,2,2,HONEY)
    elif j==28:
        # Slipway cradle, sprung keel, half-fitted ribs and a block and tackle.
        for k in (-1,1):
            board(x+k*15,9,z,5,9,23,dark)
            board(x,13,z+7*k,43,3,2.3,wood)
        for t in range(8):
            u=x+(t-3.5)*6; rise=4*((t-3.5)/3.5)**2
            for d in (-1,1):
                rod((u,12+rise,z),(u,22+rise,z+10*d),HONEY,2.41)
            rod((u,12+rise,z),(x+(.5+t-3.5)*6,12+rise,z),wood,2.4)
        for d in (-1,1):
            for k in range(6):
                def hull(t,h):
                    v=t/3-1
                    return x+27*v,13+h*9+8*v**4,z+d*(3+h*9)*(1-abs(v)**4)
                for q in range(2):
                    Q(hull(k,.5*q),hull(k+1,.5*q),hull(k+1,.5*q+.5),hull(k,.5*q+.5),HONEY if q else wood,'wood')
                rod(hull(k,1),hull(k+1,1),MILK,1.63)
        board(x+4,38,z,2,51,2,HONEY)
        for d in (-1,1):rod((x+4,62,z),(x+26*d,21,z),MILK,.74)
        T((x+4,60,z),(x-12,57,z),(x+4,52,z),RED,'silk')
        rod((165,51,29),(165,26,29),HONEY,1.44)
        arc(165,25,29,5,5,RIM,2.54)
        board(166,7,25,31,2,24,HONEY)
        for q in range(4):
            for k in range(14):
                def p(t):return 166+9*cos(t*tau/14),9+q*2.1,25+9*sin(t*tau/14)
                rod(p(k),p(k+1),HONEY if q%2 else RIM,2.3)
    elif j==29:
        # Prayer slips hang from the rafter, just clear of the stone incense bowl.
        plank(x,18,z,49,28)
        ceramic(a,(x,20,z),'incense',.86)
        for d in (-1,1):
            u=x+d*17
            tube(u,18,z,2.4,MILK,12)
            E(u,32,z,1.53,4.25,1.53,FIRE,7,3,'glow')
        for q in range(7):
            u=x+(q-3)*6
            h=62+8*sin(q*1.81)
            rod((u,76,-68),(u,h,-68),RED,.72)
            board(u,h-6,-68,4.7,12,1.3,MILK if q%2 else HONEY)
            for t in (1,3,5):board(u,h-t-1,-67,1.51,1,1,RED)
            bell(a,(u,h-12,-68),.65,RED)
        board(161,57,26,4,3,61,dark)
        for v in range(6,53,10):
            bell(a,(161,57,v),1.2+.24*sin(v),RED if v%3 else TEAL)
        for v in (2,51):tube(161,0,v,2.31,wood,59)
        planter(162,0,26,8,CREAM)
    elif j==30:
        # Treadle potter's wheel and a tiered rack for leather-hard ware.
        tube(x,4,z,16,STONE,6,15,'stone',16)
        tube(x,10,z,4,dark,14,None,'wood')
        for h in (12,22):
            tube(x,h,z,16,HONEY,3,None,'wood',18)
            tube(x,h+1,z,16.31,RIM,1.44,None,'gold',18)
        jar(x,25,z,10,'c8875c')
        for q in range(4):tube(x,34+q*1.41,z,10.1-q*.31,'d48856',.67,None,'slate',16)
        for v in (-11,43):board(161,26,v,4,52,4,dark)
        for h in (7,25,43):
            board(161,h,16,22,2,56,wood)
            for t in range(3):
                v=t*16
                jar(161,h+1,v,r(5.2,7.1),pick(['b27353','d49164','a05743']))
    elif j==31:
        # Hollow pivoting bamboo pipe, fed by a narrow channel at the wall.
        B(x,9,z,54,11,34,'626460','stone')
        B(x,15,z,49,1.37,29,TEAL,'water')
        for q in (-1,1):
            B(x+q*26,15,z,4,4,31,STONE,'stone')
            B(x,15,z+q*16,55,4,4,STONE,'stone')
            tube(x,15,z+q*6,1.9,'838b36',18)
            tube(x,29,z+q*6,2.37,HONEY,1.5)
        C((x,32,z-8),(x,32,z+8),1.81,wood,8,mat='wood')
        C((x-21,21,z),(x+16,40,z),3.4,'819533',9,mat='wood')
        for t in (1,2,3):
            C((x-23+t*10,20+t*5,z),(x-22+t*10,20.5+t*5,z),3.83,'c2ad4f',8)
        tube(x+21,16,z,3.2,'798935',39)
        C((x+21,54,z),(x+11,50,z),3.16,'859e42')
        tube(x+11,41,z,1.38,MINT,9,None,'falls')
        for k in range(7):
            E(166+r(-7,7),5,-22+9*k,7,r(5,13),8,pick([SMOKE,STONE,'546359']),7,4,'stone')
        bamboo(172,13,13,37)
    elif j==33:
        # Painter's cabinet: wide silk scroll, brush crock and colour wells.
        B(x,48,-79,48,49,2,JADE,'brocade')
        B(x,48,-77.79,43,44,.48,MILK,'paper')
        b=Brush(a,lambda u,v,t:(x+u,48+v,-77.5+t))
        landscape(b,20,20,False,seed=457)
        for h in (23,73):C((x-27,h,-79),(x+27,h,-79),1.46,HONEY,8,mat='wood')
        plank(x,16,-61,52,18)
        for q,c in enumerate([INK,JADE,PLUM]):
            bowl(x-17+12*q,16,-61,5,CREAM,c)
        v=jar(156,16,-62,5.5,TEAL)
        for k in range(5):
            u=151+k*2.5
            h=r(33,41)
            rod((156,v,-62),(u,h,-62),HONEY,1.3)
            C((u,h,-62),(u,h+4,-62),1.22,INK,6,.33,'silk')
        for q in (0,1):
            plank(158,17,10+37*q,22,32)
            for k in range(3):roll(158,17,2+8*k+37*q,18,MILK if q else TEAL)
    elif j==35:
        # Window bed with a little moon mobile above the blanket.
        board(x,13,z,47,9,32,wood)
        B(x,18,z,46,4,31,MILK,'silk')
        B(x+6,22,z,33,5,31,TEAL,'brocade')
        for k in range(6):
            u=x-6+k*5
            B(u,25,z,2,1,26,GOLD if k in (0,5) else JADE,'silk')
        E(x-16,22,z,5.41,4,12,CREAM,9,5,'silk')
        for k in range(6):
            u=x+7*(k-2.5)
            h=51+8*sin(k*2.4)
            rod((u,77,-71),(u,h,-71),HONEY,.71)
            if k==2:
                arc(u,h,-71,5.7,6.34,GOLD,3,pi*.32,pi*1.69,n=13)
            else:
                E(u,h,-71,2.5,2.5,2.5,MILK if k%2 else MINT,7,3,'glow')
                for d in (-1,1):T((u-1.8,h,-71),(u+1.8,h,-71),(u,h+d*5,-71),GOLD,'gold')
        plank(160,16,23,23,34)
        books(160,16,31,4)
        tube(160,16,14,5,TEAL,4)
        E(160,24,14,4.56,5.74,4.56,'ffd68f',9,4,'glow')
    elif j==36:
        # Stage makeup mirror, pearl fringe and a half-open costume trunk.
        E(x,45,z-8,17,19,2,RIM,14,6,'gold')
        C((x,45,z-8),(x,45,z-5),15,MINT,22,mat='slate')
        arc(x,45,z-4,16.47,17.41,GOLD,2.23)
        for d in (-1,1):
            for q in range(9):
                dot(x+18*d,40+q*2.61,z-3,1.22,CREAM)
            E(x+15*d,61,z-6,3.96,4.85,3.12,RED,9,5,'brocade')
        plank(x,20,-66,43,18)
        for k in (0,1,2):bowl(x-12+12*k,20,-66,5.42,CREAM,[RED,PINK,INK][k])
        chest(160,21,23,19,39)
        B(171,31,21,3.2,23,40,PLUM,'brocade')
        for q in range(4):roll(160,19,10+7*q,19,pick(bright))
    elif j==39:
        # Goldfish paper lantern with cane scale arcs, tail, mouth and whiskers.
        rod((x,76,z),(x,51,z),GOLD,1.52)
        E(x-4,43,z,14.33,12.54,9.5,'ff7937',15,8,'glow')
        for q in range(4):
            for d in (-1,1):
                arc(x-10+5*q,44+4*d+q%2,z+8,2.4,3.4,GOLD,1.12,pi,tau,n=7)
        for d in (-1,1):
            T((x+7,43,z),(x+21,43+13*d,z+2),(x+18,43,z+6),FIRE,'silk')
            rod((x+6,43,z),(x+21,43+13*d,z+2),GOLD,1.42)
        dot(x-12,46,z+8,3.8,MILK)
        dot(x-12,46,z+10,2.12,INK)
        arc(x-18,40,z+2,2.5,3.16,RED,1.72,n=11)
        T((x-8,54,z),(x+4,52,z),(x+1,62,z),RED,'silk')
        lamp(x,41,z+12,'ff7018',67,1.23)
        plank(161,14,26,24,51)
        for q in range(3):
            u=161;v=11+15*q
            tube(u,14,v,5.85,dark,3)
            E(u,25,v,6.13,9.12,5.64,[PLUM,RED,GOLD][q],9,5,'silk')
            tube(u,32,v,4,GOLD,2)
    elif j==40:
        # A staggered row of test tiles makes a blue-green fan at the arch.
        for q in range(3):
            y=59-q*13
            board(x,y,-72,48,2,3,wood)
            for t in range(7):
                u=x+6.65*(t-3)
                dot(u,y,-70,1.27,GOLD)
                c=tint([BLUE,JADE,TEAL][q],t*13-16)
                B(u,y-6,-71,5.6,8.7,1.34,c,'slate')
                B(u,y-5,-70,2,1.46,1,CREAM,'paper')
        plank(x,15,-61,48,19,'slate')
        for t in range(4):bowl(x+(t-1.5)*11,15,-61,5.43,CREAM,[INK,JADE,BLUE,MINT][t])
        for q in range(3):
            v=-15+23*q
            h=jar(161,0,v,10,[POT,TEAL,BLUE][q])
            rod((161,h,v),(166,27,v-3),HONEY,1.67)
    elif j==41:
        # The vase survived as a planter; thin copper staples bind its halves.
        plank(x,16,z,52,33)
        tube(x,16,z,7,MINT,7,12,'slate')
        tube(x,23,z,12,CREAM,9,13,'slate')
        tube(x,32,z,13,BLUE,1.64,None,'slate')
        tube(x,33.76,z,11,SMOKE)
        for k in range(5):
            u=x+sin(2*k)*2;v=z+9+k
            rod((u-2,21+k*2.6,v),(u+2,21+k*2.6,v),GOLD,1.21,'gold')
            dot(u+2,21+k*2.6,v,.76,GOLD)
        for t in range(9):
            u=x+r(-15,16); v=z+r(-8,7);h=r(44,60)
            rod((x,34,z),(u,h,v),GREEN,.74)
            for k in range(4):dot(u+2*cos(k*pi*.5),h+2*sin(k*pi*.5),v,1.82,MILK if t%2 else PINK,'leaf')
            dot(u,h,v+1,1.4,GOLD)
        for q in (-1,1):
            B(166,6,-2+q*19,28,3,21,HONEY,'wood')
            planter(166,8,-2+q*19,6,PINK if q>0 else CREAM)
    elif j==42:
        # Recessed display of blue and white porcelain on graduated plinths.
        for d in (-1,1):
            board(x+d*24,28,z+6,3,55,3,dark)
            board(x+d*24,2,z+6,7,4,24,wood)
        for d in (-1,0,1):
            height=31 if not d else 13
            u=x+d*16
            tube(u,4,z,9.63,dark,height-6,7)
            tube(u,height-2,z,9.5,HONEY,2,None,'gold')
            ceramic(a,(u,height+1.44,z),'kiln',.94 if not d else .66)
        for h in (8,29):
            board(160,h,17,22,2.6,64,wood)
            for k in range(4):
                v=-6+15*k
                if h>15:bowl(160,h+1,v,6.4,BLUE,CREAM)
                else:jar(160,h+1,v,6.67,MINT)
        for v in (-15,49):post(167,v,42)
    elif j==45:
        # Short section through the last stoke hole and its fired firebrick.
        B(x,12,-77,44,16,14,INK,'stone')
        for q in range(31):
            u=r(-19,19)
            v=r(-77,-70)
            h=19+r(11,38)-abs(u)*.67
            C((x+u,11,v),(x+u+4,h,v),4.21,pick([RED,FIRE,'ffb629']),6,.18,'glow')
            C((x+u,9,v+4),(x+u-2,h*.65,v+4),2.39,MILK,6,.16,'glow')
        for q in range(4):B(x+(q-1.5)*11,6,-55,10.34,9,14,pick(BRICK),'slate')
        lamp(x,29,z+14,'ff6c1f',122,2.63)
        for h in range(4):
            for k in range(4-h):
                u=159+(k-(3-h)*.5)*7.1
                C((u,4+6*h,-17),(u,4+6*h,33),3.64,pick(BRICK),8,mat='wood')
                C((u,4+6*h,33),(u,4+6*h,33.57),2.85,HONEY,8,mat='wood')
        board(159,24,19,17,3,3,RIM)
    m.group(old)
    return [min(s*94,s*edge),-36,max(s*94,s*edge),stop]

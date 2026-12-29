"""Build the original Qingxi pixel cast. Run with Python + Pillow, no design assets required.

Each cell's foot anchor is (24,48). A row is a character, down/left/right/up each
use four frames. The last four cells are a blink, a bow, a wave and holding out a hand.
Pass a directory as an argument to export review sheets outside the game.
"""
from pathlib import Path
from PIL import Image, ImageDraw, ImageColor
from functools import lru_cache
import sys

DEST = Path(__file__).resolve().parents[2] / "pixel"
DEST.mkdir(exist_ok=True)

@lru_cache(None)
def paint(c):
    return ImageColor.getrgb('#'+c)+(255,)

class Draw:
    def __init__(self, img, x=0, y=0, flip=False):
        self.img=img
        self.d=ImageDraw.Draw(img)
        self.x=x
        self.y=y
        self.sign=-1 if flip else 1

    def move(self,x=0,y=0,flip=False):
        return Draw(self.img, self.x+self.sign*x,self.y+y,(self.sign<0)^flip)
    def pos(self,x,y):
        return (round(self.x+x*self.sign),round(self.y+y))
    def dot(self,c,*xy):
        self.d.point([self.pos(x,y) for x,y in zip(xy[::2],xy[1::2])],paint(c))
    def line(self,c,*xy,w=1):
        self.d.line([self.pos(x,y) for x,y in zip(xy[::2],xy[1::2])],paint(c),width=w)
    def poly(self,c,*xy,rim=None):
        self.d.polygon([self.pos(x,y) for x,y in zip(xy[::2],xy[1::2])],fill=paint(c),outline=paint(rim) if rim else None)
    def box(self,c,x,y,r,b,rim=None):
        a,t=self.pos(x,y)
        u,v=self.pos(r,b)
        self.d.rectangle((min(a,u),min(t,v),max(a,u),max(t,v)),fill=paint(c),outline=paint(rim) if rim else None)
    def oval(self,c,x,y,r,b,rim=None):
        a,t=self.pos(x,y)
        u,v=self.pos(r,b)
        self.d.ellipse((min(a,u),min(t,v),max(a,u),max(t,v)),fill=paint(c),outline=paint(rim) if rim else None)
    def arc(self,c,x,y,r,b,a1,a2,w=1):
        a,t=self.pos(x,y)
        u,v=self.pos(r,b)
        if self.sign<0:
            a1,a2=180-a2,180-a1
        self.d.arc((min(a,u),min(t,v),max(a,u),max(t,v)),a1,a2,fill=paint(c),width=w)

# A shared deep plum outline keeps warm sprites legible both in sunlight and at dusk.
INK='241e33'
RED='e1463d'
BERRY='952d3f'
APR='ff9971'
TEA='7c463a'
WOOD='b16a3e'
HONEY='e59947'
GOLD='ffcf68'
LIGHT='fff2b7'
MINT='81eed6'
JADE='38b79c'
PETAL='fff3de'
PINK='ff978d'
TAN=('743a36','bb6551','dc8f60','f8b173','ffda96','fff0c9')
SKIN=('96434a','ce7160','ec9f77','ffc794','ffe1af','fff7d8')
MILK=('a44852','d47166','f4a588','ffd0a8','ffe6c1','fff8dc')
NIGHT=('241e33','30253d','40324d','594267','775978','af7981')
BROWN=('2d2030','442837','633844','824e51','a1665b','e19272')
WARM=('291f34','402639','5e3349','81475c','ac6266','dd9380')
BLUE=('1a2033','212a43','333a58','405578','5d7593','9aabae')
SILVER=('352937','534052','796071','a18787','c9b294','f5d8ac')
LAKE=('183054','193f64','1a627b','258999','3bb3b1','89e3cf')
PLUM=('492642','7e3147','ac404b','da5857','ff786a','ffb381')
PEACH=('712e44','a1474e','d26255','f68e63','ffb877','ffe7ab')
MALACHITE=('1c3745','205056','217468','399d73','6dc38e','b6e2a2')
SKY=('232445','283960','305382','4277aa','669dbf','a0d2d1')
INDIGO=('231d3c','2e2851','393c68','425b8b','5b80a4','95afb8')
IRIS=('352344','522d60','754781','95639d','c076aa','f4abc1')
WHEAT=('4f3030','713733','945139','b77843','d69e54','f9ce79')
IVORY=('2d344c','4d5968','71858d','9daca5','d0cbb4','fcf2cf')
PEONY=('56203a','883051','b54263','eb6177','ff8e93','ffc3aa')

# hair, silk, collar, face, belt, hair ribbon, detail
CAST=[
    (NIGHT,LAKE,IVORY,SKIN,BERRY,RED,GOLD),
    (NIGHT,LAKE,IVORY,SKIN,BERRY,RED,GOLD),
    (NIGHT,LAKE,IVORY,SKIN,BERRY,RED,GOLD),
    (WARM,PLUM,LAKE,MILK,'225062',JADE,GOLD),
    (BROWN,WHEAT,LAKE,TAN,'6c3733',RED,GOLD),
    (BROWN,WHEAT,MALACHITE,SKIN,TEA,RED,HONEY),
    (BLUE,SKY,IVORY,MILK,'243353','67c3de',MINT),
    (NIGHT,PEACH,IVORY,MILK,'963344',RED,GOLD),
    (BROWN,INDIGO,SKY,SKIN,TEA,GOLD,GOLD),
    (BROWN,IRIS,IVORY,SKIN,'6d3841',GOLD,GOLD),
    (BROWN,MALACHITE,WHEAT,TAN,TEA,JADE,GOLD),
    (SILVER,IRIS,PEACH,SKIN,'562a4b',PINK,HONEY),
    (BLUE,SKY,WHEAT,TAN,TEA,GOLD,HONEY),
    (NIGHT,MALACHITE,IVORY,MILK,'aa3549',PINK,GOLD),
    (BROWN,PLUM,WHEAT,TAN,TEA,GOLD,GOLD),
    (WARM,PEONY,PEACH,MILK,'963344',GOLD,GOLD),
    (NIGHT,MALACHITE,WHEAT,SKIN,BERRY,RED,GOLD)]
KIDS=(5,7,15,16)
WOMEN=(3,7,11,13,15)
HAT=(4,10)
BEARD=(4,8,12,14)

def flower(g,x,y,c=PETAL):
    g.dot(INK,x,y-2,x,y+2,x-2,y,x+2,y)
    g.box(BERRY,x-1,y-1,x+1,y+1)
    g.dot(c,x-1,y,x+1,y,x,y-1,x,y+1)
    g.dot(GOLD,x,y)

def knot(g,x,y):
    g.oval(INK,x-2,y-2,x+2,y+2)
    g.box(HONEY,x-1,y-1,x+1,y+1)
    g.dot(LIGHT,x-1,y-1,x,y-1)
    g.dot(JADE,x,y)

def bundle(g,x,y,h,broad=False):
    q=g.move(x,y)
    q.oval(h[2],-4,-3,4,4,h[0])
    q.oval(h[3],-3,-2,2,2)
    q.arc(h[4],-3,-2,2,3,193,305)
    q.dot(h[5],-2,-1)
    q.line(h[1],1,2,2,0,2,-1,1,-2)
    q.line(h[1],-1,2,-1,0,0,-1)

def straw(g,k,back=False):
    g.poly(WOOD,-15,14,-14,11,-6,6,-3,4,-2,3,3,3,5,5,14,11,15,14,11,16,-10,16,rim=INK)
    g.poly(HONEY,-14,13,-4,6,-1,4,2,4,6,7,13,13)
    g.poly('eeb356',-12,12,-2,5,2,5,3,11)
    g.poly(GOLD,-9,11,-1,5,2,5,-2,10)
    g.line(TEA,-1,4,2,4,3,5)
    for x in (-11,-7,-4,-1,3,6,11):
        g.line('c87e44',x//4,6,x,12)
        g.line('fdd270',x//4-1,6,x-1,12)
    g.line(TEA,-12,13,-8,12,7,12,13,13)
    g.line(LIGHT,-14,14,-7,13,6,13)
    g.line(GOLD,6,13,14,14)
    g.line(BERRY,-12,15,-6,14,5,14,12,15)
    if k==4:
        g.line(INK,-11,15,-13,20,-12,21)
        g.line(RED,-11,15,-12,19)
        g.dot(LIGHT,-11,14)

def bun(g,k,side,back,phase):
    h,cloth,col,skin,belt,rib,fine=CAST[k]
    if k in (7,15):
        for flip in (False,True):
            q=g.move(flip=flip)
            bundle(q,-8,12,h)
            q.line(INK,-12,10,-11,14,-12,18)
            q.line(rib,-11,10,-10,14,-11,17)
            flower(q,-9,9,GOLD if k==15 else PETAL)
            q.line(h[0],-9,14,-11,17,-11,21,-10,25,-11,27,w=4)
            q.line(h[3],-9,15,-11,18,-11,20,-10,23,-11,26,w=2)
            q.dot(h[4],-10,16,-11,19,-10,22,-10,25)
            q.line(RED,-12,24,-9,24)
            q.dot(GOLD,-11,24)
            if side:break
    elif k in (0,1,2,6,9):
        # The tied tail is deliberately visible beyond the head on a 48px map tile.
        q=g.move(-2 if side else (2 if back else -2),phase%2)
        if back:q=q.move(flip=True)
        q.poly(h[2],-1,7,-7,6,-10,8,-13,15,-15,16,-12,16,-13,20,-10,22,-12,24,-8,23,-5,13,-3,10,rim=h[0])
        q.poly(h[3],-2,7,-6,7,-10,10,-12,15,-10,13,-8,10)
        q.dot(h[4],-8,9,-11,13,-9,10,-10,11)
        q.line(h[1],-8,11,-10,15,-10,19,-9,21)
        bundle(q,-2,6,h)
        q.line(INK,-6,9,-4,6,2,6)
        q.line(rib,-6,8,-4,5,1,5)
        q.line(fine,-5,7,-3,6)
        q.line(BERRY if k!=6 else LAKE[1],-5,7,-9,9,-12,12,-15,12)
        q.line(rib,-5,6,-9,8,-12,11,-15,11)
        q.dot(PETAL,-4,6)
    elif k in (3,11,13):
        x=-3 if side or k==3 else 1
        bundle(g,x,7,h)
        g.line(INK,x-6,5,x+6,8)
        g.line(GOLD,x-7,4,x+5,7)
        g.dot(LIGHT,x-7,4)
        if k!=11:
            g.line(INK,x+1,8,x+5,3)
            g.line(rib,x,8,x+4,3)
            g.dot(LIGHT,x+4,3)
    elif k==8:
        g.poly(INDIGO[2],-6,10,-5,4,-3,2,4,2,6,10,rim=INK)
        g.box(INDIGO[3],-3,3,2,9)
        g.line(GOLD,-5,5,-5,9,-1,9,1,6,3,9,5,9)
        g.line(INDIGO[5],-2,3,2,3)
        g.line(GOLD,0,3,0,5)
    elif k in (5,12,16):
        x=-4 if side else -2
        g.poly(h[2],x-1,9,x-4,5,x-3,3,x+3,4,x+2,8,rim=INK)
        g.line(h[4],x-2,4,x+1,5)
        g.line(rib,x-2,7,x+2,7)
        if k==16:
            g.line(BERRY,x-2,6,x-7,8,x-10,7,w=2)
            g.line(RED,x-2,6,x-7,7,x-10,6)
            g.dot(GOLD,x-3,6)

# Cheek and jaw half-widths from eye level down. The last run is the
# underside of the chin. Use the same contour for the outline and its light.
ROUND=(8,8,8,8,8,8,7,6,4,2)
OVAL=(8,8,8,8,8,7,7,6,5,3)
LEAN=(8,8,8,8,7,7,6,5,4,2)
SQUARE=(9,9,9,9,9,9,8,8,7,5)
FULL=(9,9,9,9,9,9,9,8,7,5)

def complexion(q,k,side):
    f=CAST[k][3]
    shape=(ROUND if k in KIDS else FULL if k in (10,14)
           else SQUARE if k in BEARD else LEAN if k in (6,13) else OVAL)
    # Profile turns the jaw towards the mouth. Bring only the bridge of
    # an adult nose one pixel forward, leaving the cheek line continuous.
    for y in range(12,17+len(shape)):
        i=max(0,y-17)
        w=shape[i]
        l,r=-w,w
        if side:
            l+=max(0,i-5)
            r=min(8,w+max(0,i-5)//2)
            if y<15:r-=15-y
            if y>=22:r=min(r,8-(y-21)//2)
            if 17<=y<=19 and k in BEARD:r-=1
        elif y<=14:
            l+=15-y
            r-=15-y
        q.line(INK,l,y,r,y)
        if i==len(shape)-1:break
        q.line(f[2],l+1,y,r-1,y)
        q.line(f[3],l+2,y,r-2,y)
        if 15<y<25:q.line(f[4],l+2,y,r-2,y)

def features(q,k,side,blink):
    h,_,_,f,_,_,_=CAST[k]
    kid=k in KIDS
    mature=k in BEARD or k in (10,11)
    x=4 if side else 0
    # Each eye starts at the inner corner and runs towards the temple.
    # Leave a gap below the fringe for brows on the taller faces.
    for flip in ((False,) if side else (False,True)):
        e=q.move(1 if side else (-2 if flip else 2),18,flip)
        if k in (6,8,9):
            e.line(h[1],0,-1,3,-2,4,-2)
        elif kid:
            e.line(h[2],0,-2,2,-2)
        elif mature:
            e.line(h[2],0,-2,2,-2,4,-1)
            if k in BEARD:e.line(h[1],0,-1,2,-1)
        elif k in WOMEN:
            e.line(h[2],0,-2,2,-2,3,-1)
        else:
            e.line(h[2],0,-1,1,-2,3,-2)
        if blink:
            e.line(INK,0,2,2,2,3,1)
        elif mature:
            e.line(INK,0,1,3,1 if k in (4,8,12) else 0)
            if k!=11:
                e.line(INK,1,1,1,2)
                e.dot(h[3],2,2)
                e.dot(PETAL,0,2)
            e.line(f[2],3,3,4,2)
        else:
            tall=kid or k in (0,1,2,13)
            bottom=3 if tall else 2
            e.box(PETAL,0,1,3,bottom-1)
            e.box(INK,1,0,2,bottom)
            e.line(INK,0,int(k in (6,9,13)),1,0,3,0)
            if k in WOMEN and k!=7:e.dot(INK,4,-1)
            if kid or k in (0,1,2):e.dot(INK,3,1)
            e.line('317675' if k in (3,6,7) else h[3],1,bottom,2,bottom)
            e.dot('ffffff',1 if flip else 2,1)
            if kid or k in (0,1,2,3,13):
                e.line('f49478' if kid else f[2],2,bottom+1,4,bottom+1)
        if k==11:
            # Fine brass rims, clear bridge and a crinkle below each lens.
            e.arc(TEA,-1,-1,5,5,0,359)
            e.dot(LIGHT,0,0)
            e.dot(f[1],4,5)
    if k==11 and not side:q.line(TEA,-1,20,1,20)
    if not kid:
        q.dot(f[5],x,21)
        q.dot(f[1] if mature else f[2],x+1,22)
    if k==2:
        # Seal ink left on Ahe's nose after the trial.
        q.oval('cc3741',x-1,21,x+2,23)
        q.line('fc5442',x-1,22,x+1,22)
        q.dot('ffd4ac',x,21)
    y=24 if mature or k==2 else 23
    q.line(f[0],x-1,y,x,y)
    if k in (3,5,7,10,11,15):
        q.dot(f[1],x+1,y-1)
        if not side:q.dot(f[1],x-2,y-1)
        if kid:q.dot(f[1],x,24)
    if k==5:
        if side:q.dot(TEA,0,22,2,23)
        else:q.dot(TEA,-5,22,-4,23,4,23)
    if k==3:q.dot(TEA,0 if side else -5,23)

def whiskers(q,k,side):
    h,_,_,f,_,_,_=CAST[k]
    if k==14:
        # Turned-up ends leave the shopkeeper's smile visible.
        for flip in (False,True):
            d=q.move(4 if side else 0,0,flip)
            d.line(h[1],1,23,3,23,4,22)
            d.dot(h[3],3,22)
        q.line(h[1],-1,26,2,26)
        return
    if k==12:
        q.line(h[1],-5,23,-4,25,-2,26,3,26,5,24,w=2)
        q.dot(h[3],-3,25,-1,26,1,26)
        return
    if k==8:
        q.poly(h[1],-5,24,-2,25,3,25,5,24,3,28,1,31,-2,30,-3,28,rim=INK)
        q.line(h[3],-3,26,-1,29)
        q.line(h[1],-5,24,-2,23,2,23,4,24)
    else:
        q.poly(h[2],-7,21,-5,23,-3,23,-2,22,2,22,4,23,6,21,
               6,25,4,27,1,28,-2,28,-5,26,rim=INK)
        q.line(h[3],-5,24,-3,26,-1,26)
        q.line(h[1],0,26,2,26,3,25)
        q.line(f[1],-1,24,2,24)

def fringe(g,k,side):
    h,_,_,f,_,_,_=CAST[k]
    if side:
        g.poly(h[2],-10,15,-8,11,-2,11,5,13,2,15,0,15,-2,20,-4,19,
               -7,21,-8,25,-10,23,-9,21,-11,22,rim=h[0])
        g.oval(f[2],-6,18,-3,22,h[1])
        g.dot(f[4],-5,19,-4,20)
        g.line(h[3],-8,13,-6,16,-6,13,-4,15,-4,12)
        g.line(h[4],-7,11,-4,11,-1,13,0,15)
        if k in KIDS:
            g.poly(h[2],-4,12,1,9,6,11,10,14,11,16,7,15,5,17,4,14,1,17,-2,18,rim=h[0])
            g.line(h[4],-1,12,3,11,6,12,8,14)
        elif k in (0,1,2,6,9):
            g.poly(h[2],-3,12,0,9,7,11,10,14,11,16,7,15,4,13,1,17,-1,17,rim=h[0])
            g.line(h[4],1,10,5,11,8,14)
            g.line(h[3],3,12,-1,16,-1,19)
            g.dot(h[5],5,12,0,10)
        else:
            g.poly(h[2],-3,11,0,8,6,10,9,13,9,15,6,14,3,13,-1,16,-2,19,rim=h[0])
            g.line(h[4],-4,15,1,10,5,11,7,13)
            g.dot(h[5],-1,11,3,11)
        return
    if k in KIDS:
        # Crop the little boys' bangs above the brow. The twins' plaits
        # part around a short central lock.
        g.poly(h[2],-9,13,-5,10,1,9,8,12,9,17,7,20,6,15,4,16,3,14,
               0,16,-1,14,-4,16,-5,14,-7,17,-7,20,-9,17,rim=h[0])
        g.line(h[3],-7,13,-4,11,0,10,4,11,6,13,w=2)
        g.line(h[4],-7,12,-5,11,-3,11,-4,13,-1,11,1,11,3,13)
        g.dot(h[5],-5,12,-2,11,2,12)
        if k==5:
            g.line(h[0],-7,11,-10,9,-10,8,-6,10)
            g.line(h[2],2,11,3,6,5,5,3,9)
        elif k==15:
            g.line(h[1],-5,15,-3,15,-3,13,1,15,5,15)
    elif k in (0,1,2,6,9):
        g.poly(h[2],-9,13,-5,10,1,10,8,12,9,18,8,21,7,18,5,14,4,15,
               1,13,-2,16,-1,13,-6,15,-7,20,-9,18,rim=h[0])
        g.poly(h[3],-7,11,-6,10,0,8,4,9,8,13,5,12,6,14,2,11,1,13,-2,15,0,12,-5,14)
        g.line(h[4],-7,12,-3,10,-4,12,-1,10,2,10,4,12)
        g.dot(h[5],-6,12,-4,11,-2,10,2,11)
        g.line(h[2],0,9,3,9,7,12)
        if k==6:g.line(h[1],6,13,2,14,0,16,-1,17)
    else:
        g.poly(h[2],-9,13,-5,10,1,9,8,12,9,17,8,20,6,15,2,13,
               -1,14,-5,14,-7,16,-8,20,-9,17,rim=h[0])
        if k in WOMEN:
            g.poly(h[3],-8,14,-4,9,3,9,6,13,3,12,1,11,-2,13,-6,14)
            g.line(h[4],-7,13,-3,11,1,10,5,12)
            g.line(h[1],-6,15,-2,14,2,12,5,14)
            g.dot(h[5],-6,12,-3,12,4,12)
            if k==13:g.line(h[2],3,12,0,15,-4,16)
        else:
            g.line(h[3],-7,13,-4,10,-1,10,2,11,5,10,8,13)
            g.line(h[4],-6,13,-4,11,-1,11)
            g.dot(h[5],-4,12,-2,11)

def head(g,k,side,back,phase,blink,bow):
    h,c,col,f,belt,rib,fine=CAST[k]
    bun(g,k,side,back,phase)
    g.oval(h[1],-10,7,9,25,h[0])
    g.oval(h[2],-9,8,8,21)
    g.oval(h[3],-8,8,5,17)
    g.arc(h[4],-8,9,4,18,189,300)
    g.dot(h[5],-6,10,-7,12)
    if back:
        g.poly(h[1],-9,14,-6,18,-4,20,-6,14,-1,18,1,20,1,15,4,19,8,15,9,20,7,25,4,24,2,26,0,24,-4,26,-4,24,-8,25,rim=h[0])
        g.line(h[2],-1,24,0,19,1,16)
        g.line(h[3],-8,14,-6,17,-4,18)
        g.line(h[2],-6,12,-5,16)
        for i in (-5,-1,3,6):g.line(h[3],i,19,i-1,21,i,23)
        if k in (0,1,2,6,9):
            q=g.move(0,phase%2)
            q.poly(h[1],-4,9,-3,13,1,19,1,26,4,24,3,30,7,27,8,20,3,11,2,8,rim=h[0])
            q.poly(h[3],-3,10,0,10,5,20,5,24,3,21,1,17)
            q.line(h[4],-1,12,2,17)
            q.line(h[2],3,15,6,21,6,26)
            q.line(INK,-4,10,1,8,3,8)
            q.line(rib,-4,9,2,7)
            q.line(rib,-3,11,3,9)
            q.dot(fine,-3,9,-1,8,2,8)
            q.line(rib,-2,10,-5,14,-5,21,-7,24)
        if k in (3,11,13):
            bundle(g,-4,16,h)
            g.line(fine,-10,15,2,17)
            flower(g,-7,15, PETAL if k==3 else PINK)
    else:
        dx=2 if side else 0
        q=g.move(dx)
        complexion(q,k,side)
        features(q,k,side,blink)
        if k in BEARD:whiskers(g.move(4 if side else 0),k,side)
        for n in ([0] if side else [0,1]):
            a=g.move(flip=n==1)
            a.oval(f[3],-10,18,-7,22,h[0])
            a.line(f[1],-9,20,-8,21)
        fringe(g,k,side)
        if k in (3,13):
            flower(g,-8,12,PETAL if k==3 else PINK)
            g.line(fine,-10,13,-10,20)
            g.dot(JADE,-10,18,-9,22,-8,23)
            g.dot(GOLD,-9,21)
        if k==11:
            bundle(g,-8,14,h)
            g.line(fine,-12,12,-5,14)
            g.dot(LIGHT,-12,12,-10,13)
        if k in (7,15):
            for sign in ((-1,) if side else (-1,1)):
                flower(g,sign*9,10,GOLD if k==15 else PETAL)
        if k==7:
            g.dot(RED,8 if side else 0,17)
        if k==14:
            g.line(GOLD,-8,13,7,13)
            knot(g,4,13)
    if k in HAT:straw(g,k,back)
    if k==8:
        g.poly(INDIGO[2],-10,13,-8,8,-4,7,5,7,8,9,9,13,5,14,-7,14,rim=INK)
        g.line(INDIGO[4],-8,10,-4,8,3,8)
        g.line(GOLD,-9,12,8,12)
        g.line(INDIGO[3],-8,13,7,13)
        knot(g,5 if side else 0,12)
        if not side:g.dot(PETAL,-9,12)
    if k==6:
        g.line(LAKE[0],-8,14,7,13)
        g.line(MINT,-8,13,7,12)
        g.dot(LIGHT,2,12,3,12)
    if k==9:
        g.line(TEA,-8,12,5,12)
        g.line(GOLD,-8,11,5,11)
        g.dot(LIGHT,1,11,0,11)
    if k in (0,1,2):
        x=4 if back else -5
        g.line(INK,x-3,7,x+3,6,w=3)
        g.line(RED,x-3,7,x+3,6)
        g.dot(GOLD,x-2,7,x-1,6)

def pack(g,side,front=False):
    q=g.move(-9 if side else 0,0)
    r=4 if side else 10 if front else 7
    q.poly(TEA,-r,25,r,25,r-1,38,r-3,40,2-r,40,1-r,38,rim=INK)
    for y in range(27,38,2):
        w=r-1-(y-27)//7
        q.line('ce8044',-w,y,w-1,y)
        q.line('9f5435',1-w,y+1,w-1,y+1)
        for x in range(1-w+(y//2)%2,w-1,3):
            q.line('fbbc66',x,y,x+1,y)
            q.dot('c3733b',x,y+1)
    q.line(HONEY,-r+1,27,-r+2,38,r-2,38)
    q.line(GOLD,-r+2,28,-r+3,35)
    q.line(TEA,r-2,28,r-3,37)
    q.oval('673735',-r-1,24,r+1,27,INK)
    q.line(GOLD,-r,25,r,25)
    q.line(HONEY,-r+1,26,r-1,26)
    q.poly(LAKE[2],-r+1,25,-r+1,32,-r+4,33,-r+4,28,-r+2,25,rim=INK)
    q.line(LAKE[4],-r+2,26,-r+2,31)
    q.dot(PETAL,-r+2,30)

def costume(q,k,side,back):
    # Only members of the story cast wear these. Other map artists borrow
    # the silhouettes and add their own occupational tools afterwards.
    _,c,t,_,belt,_,fine=CAST[k]
    if k in (10,12):
        x=-5 if side or back else 4
        if not side:
            shoulder=5 if back else -5
            q.line(TEA,shoulder,26,x,34,w=3)
            q.line(HONEY,shoulder,26,x,34)
        q.box(TEA,x-3,33,x+3,39,INK)
        q.box(WOOD,x-2,34,x+2,36)
        q.line(HONEY,x-2,34,x+1,34)
        q.dot(LIGHT,x,36)
    if back:return
    if k==3:
        # A work apron tied with a turquoise sash.
        q.poly(t[1],-3,34,3,34,5,41,-5,41,rim=INK)
        q.line(t[3],-2,35,-3,40,3,40)
        q.line(t[4],-3,33,3,33)
        q.dot(MINT,-1,34,0,35)
    elif k==13:
        q.box(TEA,-3,34,1,39)
        q.box(PINK,-2,35,0,38)
        q.line(PETAL,-2,35,0,36)
        q.line(RED,-1,38,2,39,3,41)
    elif k==8:
        q.box(TEA,1,34,4,40)
        q.line(fine,2,35,2,39,3,39)
        q.dot(LIGHT,3,36)
    elif k==11:
        q.poly(t[1],-6,27,0,31,6,27,4,32,0,34,-5,31)
        q.line(t[4],-5,28,0,32,4,29)
        q.line(t[3],-2,32,-3,38,w=2)
        q.dot(LIGHT,-1,32,-2,39)
    elif k==7:
        flower(q,1,35,PETAL)
    elif k==15:
        q.line(belt,-2,35,2,39,w=2)
        q.line(fine,2,35,-2,39)
        q.dot(PETAL,0,37)
    elif k==5:
        q.box(c[2],-3,37,0,40)
        q.dot(c[5],-3,38,-1,40)

def robe(g,k,side,back,phase,pose,story=False):
    h,c,col,f,belt,rib,fine=CAST[k]
    kid=k in KIDS
    build=-1 if kid else 2 if k in (4,10,14) else 1 if k in (8,12) else 0
    w=max(5,(5 if side else 6)+build)
    fl=1 if k in WOMEN or k==8 else 0
    sh=2 if phase==3 else -2 if phase==1 else 0
    if k in (1,2) and not back: pack(g,side,True)
    for i in (1,-1):
        x=i*((5 if sh else 2) if side else (4 if build==2 else 3))
        y=((1 if i>0 else -1) if sh else 0) if side else (1 if sh*i>0 else -2 if sh*i<0 else 0)
        q=g.move(x,0)
        dark=side and i*sh>0
        if side and sh:
            q.poly(INDIGO[1 if dark else 2],-x-2,37,2-x,37,2,44+y,-2,44+y,rim=INK)
            q.line(INDIGO[3],-x,40,-1,43+y)
        else:
            q.box(INDIGO[2],-2,37,2,44+y,INK)
            q.line(INDIGO[4],-1,40,-1,42)
        q.line(IVORY[2 if dark else 4],-1,43+y,1,43+y)
        q.box(INK,-2,44+y,3 if side else 2,46+y)
        q.line(IVORY[1 if dark else 2],-1,45+y,2 if side else 1,45+y)
        if side:q.dot(PETAL if not dark else IVORY[3],2,45+y)
        elif sh and sh*i>0:q.line(IVORY[4],-1,46+y,1,46+y)
    offset=1 if pose==17 else 0
    end=41+fl
    q=g.move(0,offset)
    # Loose outer tunic, darker pleats, pale crossing collar.
    q.poly(c[1],-4,24,4,24,w,28,w-1,33,w+1,end,w-2,end+1,-3,end+1,-w-1,end,-w+1,34,-w,28,rim=INK)
    q.poly(c[3],-4,26,3,26,4,31,2,34,4,39,-1,40,-3,38,-w+1,40,-4,33,-w+1,29)
    q.poly(c[2],1,30,4,28,w-1,29,w-2,33,w,40,3,40,2,37,1,38)
    q.line(c[4],-w+2,29,-w+3,32,-w+1,39)
    q.line(c[4],-2,35,-1,39)
    q.line(c[2],1,36,2,39)
    q.line(c[5],-w,40,-2,41,2,41)
    q.line(GOLD,3,40,w-1,40)
    if not back and not kid:
        shift=2 if side else 0
        q.poly(col[2],shift-4,26,shift+3,25,shift,31,rim=c[0])
        q.line(col[5],shift-4,26,shift,30,shift+3,26)
        q.line(PETAL,shift+2,26,shift-3,32)
        q.line(fine,shift+3,27,shift,31)
        if k in (1,2):
            q.line(TEA,-5,26,-4,32,4,32,5,27)
            q.line(GOLD,-4,27,-3,31)
            if not side:q.line(HONEY,5,26,4,31)
    if kid:
        if not back:
            q.line(col[4],-3,30,0,33,3,30)
            q.line(col[5],3,30,-1,34)
        q.line(c[1],-4,35,4,35,w=3)
        q.line(belt,-4,35,4,35)
        q.dot(fine,-2,35,-1,35)
    else:
        q.box(INK,-w+1,32,w-1,35)
        q.line(belt,-w+2,33,w-2,33)
        q.line(TEA,-w+2,34,w-2,34)
        q.line(fine,-4,33,-1,33)
        q.dot(LIGHT,-3,34)
    if not back and not kid:
        x=3 if side else 1
        knot(q,x,33)
        q.line(RED,x,36,x-1,38,x-1,40)
        q.line(APR,x,37,x,39)
    if k==4:
        q.poly(TEA,-8,26,6,24,9,36,4,34,1,35,-4,36,-9,35,rim=INK)
        for i in range(-6,7,2):
            q.line(HONEY if i%4 else WOOD,i,26,i+i//3,34+(i%3==1))
            q.dot(GOLD,i,28)
    if k in (3,13) and not back:
        q.poly(col[1],-3,34,0,35,3,39,2,41,-3,39,-4,36)
        q.line(col[4],-3,35,-2,38,2,40)
        q.dot(PETAL,-1,37,0,38)
    if k==8 and not back:
        q.line(GOLD,-4,28,-3,29,1,30,4,28)
        q.dot(LIGHT,-3,28,3,28,0,29)
        q.line(HONEY,-4,36,-2,39,3,38)
    if k==6:
        q.line(PETAL,-5,28,-4,33,-6,39,w=2)
        q.line(MINT,-4,30,-2,35,-1,39)
        q.line(IVORY[4],-3,40,5,40)
    if k==14 and not back:
        q.box(HONEY,-3,35,4,40,TEA)
        q.dot(GOLD,-1,36,-1,37,0,38,2,38,3,37)
    if story:costume(q,k,side,back)
    if back and k in (1,2):pack(g,False)
    for sign in [-1,1]:
        if side and sign==1:continue
        x=(-1 if kid else -2) if side else -w
        wave=sign==1 and pose==18
        folded=pose==17 or (pose==19 and sign==1)
        dy=(sh*sign)//2 if not side else 0
        if kid:dy+=2
        a=q.move(0,dy,sign==1)
        cx=x+(-sh*2 if side else -1)
        if wave:
            a.poly(c[2],-5,27,-9,26,-10,22,-15,23,-13,30,-10,33,-5,32,rim=INK)
            a.line(c[4],-11,28,-13,24)
            a.line(c[5],-14,24,-10,23)
            a.oval(f[3],-15,18,-11,23,INK)
            a.dot(f[5],-14,20,-13,20)
        elif folded:
            a.poly(c[2],-6,27,-9,30,-8,36,-3,37,-1,33,rim=INK)
            a.line(c[4],-7,30,-6,34,-3,35)
            a.line(fine,-5,35,-3,32)
            a.oval(f[3],-4,32,1,36,INK)
            a.dot(f[5],-2,33,-1,33)
        else:
            a.oval(f[3],cx-2,34,cx+2,38,INK)
            a.dot(f[5],cx-1,36,cx,36)
            a.poly(c[2],x-1,27,x+2,26,x+3,30,cx+3,35,cx-2,36,x-3,30,rim=INK)
            a.line(c[3],x,28,cx,34,w=2)
            a.line(c[4],x-1,28,cx-1,32)
            a.line(c[5],cx-1,34,cx+2,33)
            a.line(fine,cx-1,35,cx+2,34)
            a.dot(PETAL,x-1,28)

def herbs(g,side,back,n,phase):
    if not n:return
    # Alternate the silhouettes by facing. In back view place flowers in front
    # of the lower strands of the tail so it does not hide the gathered stems.
    if side:spots=[(-17,18),(-17,12),(-16,24)]
    elif back:spots=[(-6,22),(7,21),(0,19)]
    else:spots=[(12,19),(-16,23),(15,24)]
    q=g.move(0,(phase==3)-(phase==1))
    for i,(x,y) in enumerate(spots[:n]):
        sx=(-11+i if side else (-5 if x<0 else 5))
        q.line(INK,sx,25,x,y,w=2)
        q.line('73ad58',sx,25,x,y)
        sign=-1 if x<0 else 1
        q.poly('398451',x,23,x+4*sign,y+1,x+2*sign,y+6,x,25,rim=INK)
        q.line('bad449',x+3*sign,y+2,x+sign,y+5)
    for x,y in spots[:n]:
        q.oval(TEA,x-3,y-3,x+3,y+3,INK)
        q.oval(PETAL,x-2,y-2,x+2,y+2)
        q.dot('ffffff',x,y-3,x-2,y-1,x+2,y-1,x+1,y+2,x-1,y+2)
        q.dot(HONEY,x,y,x,y+1,x-1,y)
        q.dot(GOLD,x,y-1,x+1,y)

def sprite(root,cell,k,story=False):
    flowers=k-15 if 16<=k<=18 else 0
    k=1 if flowers else 16 if k==19 else k
    side=cell//4 in (1,2)
    back=cell//4==3
    phase=cell%4 if cell<16 else 0
    child=k in KIDS
    bounce=1 if phase in (1,3) else 0
    d=root.move(23 if cell//4!=1 else 24,0,cell//4==1)
    body_y=0 if bounce else 1
    robe(d.move(0,body_y),k,side,back,phase,cell,story)
    lift=4 if child else (-1 if k in (4,8,12) else 0)
    if story:
        if k in (15,16):lift+=2
        if k==11:lift+=2
    if cell==17:lift+=5
    if not back:herbs(d.move(0,body_y),side,back,flowers,phase)
    lean=2 if story and k==11 else 1
    head(d.move(lean if side else 0,lift+body_y),k,side,back,phase,cell in (16,17),cell==17)
    if back:herbs(d.move(0,body_y),side,back,flowers,phase)

def render():
    target=Image.new('RGBA',(20*48,20*48))
    for y in range(20):
        for x in range(20):
            cell=Image.new('RGBA',(48,48))
            sprite(Draw(cell),x,y,story=True)
            target.alpha_composite(cell,(x*48,y*48))
    target.save(DEST/'cast.png',optimize=True)
    if len(sys.argv)>1:
        review=Image.new("RGBA",(48*8,48*20),'#99be87')
        for y in range(20):
            for i,x in enumerate((0,5,8,12,16,17,18,19)):
                sprite(Draw(review,i*48,y*48),x,y,story=True)
        review.resize((48*8*2,48*20*2),Image.Resampling.NEAREST).save(Path(sys.argv[1])/'cast_sheet.png')

        extras=Image.new('RGBA',(48*8,48*4),'#99be87')
        for y in range(4):
            for i,x in enumerate((0,4,8,12,5,7,9,11)):
                sprite(Draw(extras,i*48,y*48),x,16+y,story=True)
        extras.resize((48*8*4,48*4*4),Image.Resampling.NEAREST).save(Path(sys.argv[1])/'herbs.png')

if __name__=='__main__':
    render()

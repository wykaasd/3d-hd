"""Original Qinghe craftspeople. Rebuild both atlases with Python and Pillow.

Run this file directly. Each row follows the traveler sprites (down, left,
right, up, blink, bow, wave, offer) and the five moods in cast_portraits.
"""
import sys
from pathlib import Path
from contextlib import contextmanager

DEST = Path(__file__).resolve().parent
sys.dont_write_bytecode = True
sys.path.insert(0, str(DEST.parents[1] / 'tools' / 'pixelart'))
import cast as field
import cast_portraits as faces
from cast import (Draw, Image, INK, TEA, WOOD, HONEY, GOLD, MINT, JADE, PETAL,
                  LIGHT, APR, RED, BERRY, MILK, TAN, SKIN, LAKE, INDIGO, WHEAT,
                  IVORY, PEACH, IRIS, SKY, MALACHITE, PLUM, PEONY)

LEATHER = ('301e2e','482538','6a3636','8f5341','bc8055','efa658')
FROST = ('203341','345074','577c93','7fa8b5','b4d6cf','e5f3d3')
OLIVE = ('2c2733','3a3c36','58623a','818649','afb962','e4ec9c')
CORAL = ('5a273b','973b42','bc503e','e26846','f89158','ffd895')
STORM = ('1c192c','26203b','343752','425371','65948c','8ed1ae')
BRONZE = ('67303c','a14e43','c9774e','e0925e','fac28b','fff0be')
WHITE = ('362a40','594758','806f7c','918689','b8b4b0','dccec3','fff1ce','fffade')
BLACK = ('171833','212438','2a2b3e','3b3e50','585970','766c7e','c28e84','ffd2a1')
GINGER = ('311e30','462333','692f33','874038','ae5742','d77b4f','ffb455','fff1bb')
OAK = faces.HAIR[5]
EBONY = faces.HAIR[6]
WINE = faces.HAIR[3]
IRON = ('242031','342d38','463d47','59525e','8c7b80','b4a6a2','ebd3bb','fff0c9')

# Name, base silhouette, hair, main fabric, contrast fabric, skin, accessory.
PEOPLE = [
    ('染坊青娘',13,EBONY,LAKE,INDIGO,MILK,'bolt'),
    ('晒布阿婆',11,WHITE,IRIS,WHEAT,SKIN,'reel'),
    ('送布仔',5,OAK,CORAL,LAKE,TAN,'bolt'),
    ('书掌柜',8,WHITE,OLIVE,IVORY,SKIN,'book'),
    ('抄书女',3,BLACK,IVORY,MALACHITE,MILK,'brush'),
    ('讲书先生',6,OAK,INDIGO,PEACH,SKIN,'fan'),
    ('铁匠',12,BLACK,LEATHER,CORAL,BRONZE,'hammer'),
    ('学徒阿照',5,GINGER,STORM,WHEAT,TAN,'pliers'),
    ('铸钟师傅',14,IRON,WHEAT,LEATHER,BRONZE,'bell'),
    ('鱼贩',13,OAK,SKY,PEONY,TAN,'fish'),
    ('巡街人',8,BLACK,STORM,PLUM,TAN,'saber'),
    ('卖伞翁',4,WHITE,PLUM,IVORY,TAN,'umbrella'),
    ('洗衣娘',3,WINE,MALACHITE,IVORY,SKIN,'bat'),
    ('裁衣匠',11,BLACK,PEACH,IRIS,SKIN,'shears'),
    ('守园人',12,WHITE,OLIVE,LAKE,TAN,'sprig'),
    ('戏班班主',3,WINE,PEONY,INDIGO,MILK,'fan'),
    ('琵琶客',13,BLACK,IRIS,PEACH,MILK,'pipa'),
    ('糖画摊主',14,OAK,CORAL,WHEAT,SKIN,'candy'),
    ('船匠',12,IRON,INDIGO,LEATHER,TAN,'saw'),
    ('吊货工',10,BLACK,WHEAT,LAKE,BRONZE,'rope'),
    ('水手',9,EBONY,LAKE,IVORY,TAN,'hook'),
    ('拉坯师',13,GINGER,PEACH,MALACHITE,TAN,'jar'),
    ('守窑人',4,IRON,LEATHER,WHEAT,BRONZE,'poker'),
    ('瓷商',8,OAK,SKY,IVORY,SKIN,'vase'),
]


@contextmanager
def colors(k,h,c,trim,f):
    old = field.CAST[k]
    field.CAST[k] = (h[:6],c,trim,f,trim[1],trim[4],GOLD)
    try:
        yield
    finally:
        field.CAST[k] = old


class Tool:
    """A prop drawn on the wearer's left, at either field or portrait scale."""
    def __init__(self, q, large):
        self.d = q
        self.s = 3 if large else 1

    def pts(self,p):
        return [a*self.s for a in p]

    def stroke(self,col,*p,w=1):
        self.d.line(col,*self.pts(p),w=max(1,round((w-.3)*self.s)))

    def form(self,col,*p,rim=INK):
        self.d.poly(col,*self.pts(p),rim=rim)

    def round(self,col,x,y,r,b,rim=INK):
        self.d.oval(col,*self.pts((x,y,r,b)),rim)

    def dot(self,col,*p):
        self.d.dot(col,*self.pts(p))

    def handle(self,c,top=2,bottom=21):
        self.stroke(INK,-1,top,2,bottom,w=4)
        self.stroke(c[3],-1,top,2,bottom,w=2)
        self.stroke(c[5],-1,top,1,bottom-1)
        self.stroke(c[1],0,15,3,14)
        self.stroke(GOLD,0,16,3,15)

    def draw(self,item,c,t):
        l,p,o,b=self.stroke,self.form,self.round,self.dot
        if item in ('bolt','reel'):
            if item=='reel':
                self.handle(WHEAT)
                p(t[3],-5,10,-3,6,3,6,5,9,4,16,6,18,-4,18,-3,15)
                l(t[4],-3,10,4,9,-3,12,4,11,-3,14,4,13)
                l(PETAL,-3,11,3,10,-2,12)
                l(t[3],3,10,6,13,6,19,4,21)
            else:
                for x,y,C in ((2,1,t),(-2,5,c)):
                    p(C[2],x-3,y,x+3,y-1,x+5,16,x-1,18)
                    l(C[4],x-2,y+1,x,16,w=2)
                    l(PETAL,x-1,y+3,x+1,13)
                    o(C[4],x-3,y-2,x+3,y+1)
                    l(C[1],x-1,y,x+1,y)
                l(INK,-3,13,6,11,w=3)
                l(GOLD,-3,13,6,11)
                b(PETAL,1,13,2,12)
        elif item=='book':
            for y,cc in ((14,t),(10,LEATHER),(6,c)):
                p(cc[1],-5,y,4,y-2,6,y+2,-4,y+4)
                l(IVORY[4],-3,y+2,5,y)
                l(PETAL,-3,y+1,4,y-1)
                l(cc[4],-4,y,4,y-2)
            l(BERRY,-2,5,0,18,w=2)
            l(RED,-2,5,0,17)
            p(GOLD,2,7,4,7,5,15,4,14,3,15,rim=TEA)
        elif item=='brush':
            self.handle(LEATHER,7)
            p(IVORY[4],-4,0,-1,2,0,1,1,4,0,7,-3,7,-4,4)
            l(PETAL,-2,3,-2,5,-1,6)
            p(INK,-4,0,-1,2,0,1,1,3,-3,4)
            b(FROST[4],-2,2)
            l(GOLD,-3,7,0,7)
            l(RED,-3,8,0,8)
        elif item=='fan':
            p(t[3],-5,6,0,4,6,5,5,10,3,20,-1,19)
            p(c[4],-4,7,0,5,5,6,2,15,-1,15)
            for x in (-4,-2,0,3,5):
                l(t[1],x,7,2,18)
                l(t[5],x,7,1,16)
            l(INK,-5,7,0,5,5,6)
            l(GOLD,-5,6,0,4,6,5)
            o(RED,0,17,3,20)
            b(PETAL,1,18)
        elif item in ('hammer','bat','saw','poker'):
            self.handle(LEATHER)
            if item=='hammer':
                p(STORM[2],-6,3,3,0,5,1,6,6,-4,9)
                p(FROST[2],-6,3,-2,2,0,7,-4,9)
                l(FROST[5],-5,3,3,1,4,2)
                l(FROST[4],-3,7,-1,6)
                b(PETAL,-5,4,-4,4)
                l(LEATHER[3],-1,8,2,7)
            elif item=='bat':
                p(WHEAT[3],-5,3,-3,0,1,0,3,2,3,10,0,15,-3,12)
                l(WHEAT[5],-4,3,-1,1,1,1)
                for x in (-3,-1,1):
                    l(WHEAT[2],x,4,x+1,10)
                l(GOLD,-2,14,2,13)
            elif item=='saw':
                p(FROST[3],-6,1,-1,0,4,14,-2,16)
                l(PETAL,-5,2,-2,13)
                l(STORM[3],-2,2,2,12)
                for i in range(6):
                    x,y=i-1,i*2+1
                    p(FROST[4],x-1,y,x+1,y,x,y+2,rim=INK)
                l(HONEY,-2,15,3,14,w=2)
            else:
                p(STORM[2],-4,2,-3,0,-1,0,0,2,2,15,0,16)
                l(FROST[3],-3,2,-1,11)
                l(CORAL[4],-3,1,-2,6)
                l(GOLD,-3,1,-2,3)
                b(PETAL,-3,1)
        elif item in ('shears','pliers'):
            base = GOLD if item=='shears' else FROST[4]
            p(FROST[3],-5,1,-3,2,2,10,4,14,2,15,-1,10)
            p(FROST[2],3,0,4,1,-1,13,-3,14,-1,8)
            l(PETAL,-4,2,2,12)
            l(FROST[5],3,2,-1,10)
            if item=='pliers':
                l(INK,-5,1,-5,0,-3,-1)
                l(INK,3,0,2,-1,1,-1)
                for x in (-2,3):
                    l(INK,x,13,x,19,w=3)
                    l(CORAL[4],x,13,x,18)
            else:
                for x in (-2,3):
                    o(base,x-2,13,x+2,19)
                    o(c[2],x-1,15,x+1,17,TEA)
            o(base,-2,8,1,11)
            b(PETAL,-1,9)
        elif item=='bell':
            o(HONEY,-3,3,1,9)
            o(TEA,-2,4,0,8)
            o(HONEY,-1,15,3,19)
            p(WHEAT[3],-5,16,-4,13,-4,9,-2,7,1,7,3,9,4,13,6,16)
            l(GOLD,-4,10,-2,8,1,8)
            l(WHEAT[1],-3,11,3,11)
            l(GOLD,-4,14,4,14)
            l(LIGHT,-3,13,-3,12)
            b(PETAL,-2,9,0,12)
        elif item=='fish':
            l(TEA,-2,7,6,14,6,19,w=2)
            p(LAKE[3],-6,4,-2,6,2,3,1,8,4,12,4,16,2,19,-2,18,-4,13,-3,9)
            p(FROST[4],-2,9,2,13,3,16,1,18,-2,16,-3,13,rim=LAKE[2])
            l(PETAL,-2,13,-1,16,2,17)
            l(MINT,-5,5,-2,6,1,4)
            b(INK,1,15,1,16,2,15)
            b(GOLD,-2,12,1,14,-1,10)
            l(CORAL[4],-5,9,2,7)
        elif item=='saber':
            self.handle(STORM,2,23)
            l(GOLD,-3,1,0,0,w=2)
            for y in range(3,10,2):
                l(JADE,-2,y,0,y-1)
            l(INK,-5,11,5,9,w=4)
            l(GOLD,-5,11,5,9,w=2)
            l(LIGHT,-4,10,2,9)
            l(BERRY,-3,1,-5,5,-4,9,w=2)
            b(RED,-4,4,-4,6)
        elif item=='umbrella':
            self.handle(WHEAT,0,23)
            p(PLUM[2],-2,0,-6,14,-4,16,-2,15,0,17,3,15,5,16,6,14)
            for x in (-5,-2,1,4):
                l(PLUM[4],-2,3,x,14)
                l(BERRY,-2,3,x+1,14)
            l(GOLD,-4,10,3,9,w=2)
            l(PETAL,-3,11,3,10)
            l(GOLD,-3,1,-1,1)
        elif item=='sprig':
            l(TEA,1,21,-2,2,w=2)
            l(OLIVE[4],1,21,-2,2)
            for x,y in ((-2,5),(-2,11),(-1,16)):
                for a in (-1,1):
                    p(OLIVE[2],x,y,x+5*a,y-4,x+4*a,y,x,y+1)
                    l(OLIVE[5],x,y,x+4*a,y-3)
            for x,y in ((-3,2),(3,6),(-4,12)):
                o(PEONY[3],x-2,y-2,x+2,y+2)
                b(LIGHT,x,y,x+1,y-1)
        elif item=='pipa':
            self.handle(LEATHER,0,21)
            p(WHEAT[3],-1,7,2,7,4,12,6,14,7,18,5,22,0,23,-4,21,-5,17,-3,12)
            l(GOLD,-4,18,-3,14,-1,12,0,10)
            l(WHEAT[1],-3,20,5,19,w=2)
            for y in (1,3,5):
                l(TEA,-4,y,2,y-1,w=2)
                b(GOLD,-4,y,2,y-1)
            l(LIGHT,-2,0,0,19)
            l(GOLD,0,1,2,19)
            b(TEA,-2,17,-2,16,4,16,4,15)
        elif item=='candy':
            self.handle(WHEAT,10)
            l(INK,0,12,4,7,1,6,-3,10,-5,8,-4,4,-1,2,2,3,w=4)
            l(HONEY,0,12,4,7,1,6,-3,10,-5,8,-4,4,-1,2,2,3,w=2)
            l(GOLD,-5,7,-4,4,-1,2,1,3)
            p(HONEY,-1,0,2,1,4,0,3,2,6,3,5,5,1,4,-1,2,rim=TEA)
            l(LIGHT,0,1,2,2)
            b(INK,3,3)
            b(PETAL,-4,5,2,7,-2,9)
        elif item in ('rope','hook'):
            for i in range(3):
                o(TEA,-6+i,2+i,3+i,16+i)
                o(WHEAT[4],-5+i,3+i,2+i,15+i,WOOD)
                o(c[1],-4+i,4+i,1+i,14+i)
                b(GOLD,-4+i,5+i,-3+i,4+i)
            l(BERRY,-5,7,6,5,w=2)
            l(RED,-5,6,6,4)
            if item=='hook':
                l(INK,-1,7,0,16,3,18,6,16,6,12,w=4)
                l(FROST[3],-1,7,0,16,3,18,6,16,6,12,w=2)
                l(PETAL,1,16,3,17,5,16)
        else:
            glaze = FROST if item=='vase' else LEATHER
            top = 1 if item=='vase' else 6
            p(glaze[3],-3,top,2,top,2,8,5,10,6,15,3,19,-3,19,-6,15,-5,10,-3,8)
            o(glaze[4],-4,top-1,3,top+1)
            l(glaze[1],-2,top,1,top)
            l(glaze[4],-4,11,-2,9,1,9)
            l(glaze[5],-5,13,-4,11)
            l(glaze[2],-4,17,3,17)
            l(glaze[5],-3,18,2,18)
            if item=='vase':
                l(INDIGO[2],-5,14,-3,12,1,16,4,13)
                l(INDIGO[3],-2,7,1,7)
                b(PETAL,-1,3,-1,5,-3,10)
            else:
                l(CORAL[3],-5,12,5,12)
                l(WHEAT[4],-4,14,4,14)
                l(LEATHER[2],-4,15,4,15)


def headpiece(a,row,back):
    _,_,h,c,t,_,_ = PEOPLE[row]
    p,l,o,b = a.form,a.stroke,a.round,a.dot
    if row in (0,9,12,21):
        # Kerchiefs, tied at one temple.
        cloth = (INDIGO if row==0 else PLUM if row==9 else IVORY if row==12 else MALACHITE)
        x=-10
        p(cloth[2],x,10,-15,8,-16,3,-12,5,-9,8,-8,10)
        p(cloth[2],x,11,-15,12,-17,17,-14,16,-15,19,-10,16,-8,12)
        l(cloth[4],-15,5,-10,9)
        l(cloth[4],-10,12,-14,14,-15,16)
        if row in (9,12):
            p(cloth[2],-10,12,-9,7,-6,5,0,4,6,5,10,9,10,13,6,10,1,10,-6,11)
            p(cloth[3],-9,10,-6,6,-1,5,5,6,8,9,3,8,-3,9,rim=None)
            l(cloth[5],-7,8,-3,6,2,6)
        l(INK,-9,12,-3,10,5,9,9,11,w=3)
        l(cloth[4],-9,12,-3,10,5,9,9,11,w=2)
        for x in (-7,-3,1,5,8):
            b(cloth[5],x,10+(x<0)+(x<-5))
        o(cloth[4],-12,9,-8,13)
        b(PETAL,-11,10,-10,10)
    if row in (1,4,13,16):
        # Separate hair-pins for the copyist, seamstress, and player.
        for i in range(1+(row in (4,16))):
            x,y=-14+i*4,4-i
            l(INK,x,y,-4,11,w=2)
            l(GOLD if row!=4 else FROST[3],x,y,-4,11)
            o(t[3],x-1,y-1,x+2,y+2)
            b(PETAL,x,y)
        if row==13:
            o(IRIS[3],-16,7,-9,13)
            o(IRIS[4],-15,8,-10,11,BERRY)
            for x,y in ((-15,5),(-11,4),(-9,5)):
                l(FROST[5],x,y,-12,10)
                b(GOLD,x,y,x+1,y)
        if row==1:
            l(WHITE[5],-6,8,-3,6,3,6)
            l(WHITE[6],-4,9,-1,7)
        if row==4:
            p(FROST[4],-15,2,-12,3,-8,7,-10,7,-13,6)
            l(IVORY[5],-14,3,-10,6)
        if row==16:
            for x in (-13,-10):
                l(GOLD,x,9,x,19)
                for y in (12,15,18):
                    o(MINT,x-1,y-1,x+1,y+1,JADE)
                p(CORAL[4],x,19,x-1,23,x+1,22,x+1,20,rim=BERRY)
            o(PEACH[4],-15,6,-9,11,BERRY)
            o(RED,-13,7,-11,10,PLUM[3])
            b(LIGHT,-13,8,-11,7)
    if row in (2,6,7,18,20):
        trim = {2:LAKE,6:CORAL,7:WHEAT,18:STORM,20:IVORY}[row]
        # Knotted work bands over the brow.
        p(trim[2],-11,11,-15,6,-13,6,-9,8,-6,11,-10,13,-14,16,-13,12)
        l(trim[4],-13,7,-9,10,-13,14)
        p(trim[3],-10,10,-6,9,3,8,9,10,10,13,5,12,1,11,-4,12,-9,14)
        l(trim[5],-8,11,1,9,7,10)
        if row==20:
            l(LAKE[3],-9,12,-2,10,6,11)
        elif row==6:
            for x in (-7,-3,1,5,8):
                b(GOLD,x,10+(x<0)+(x<-5))
        elif row==7:
            p(trim[4],-5,8,-8,3,-2,5,1,9)
            l(PETAL,-6,5,-3,7)
        elif row==2:
            o(RED,-12,8,-8,12)
            b(LIGHT,-11,9,-10,9)
    if row in (3,10,23):
        cap = {3:LEATHER,10:STORM,23:LAKE}[row]
        if row==3:
            p(cap[2],-8,11,-10,5,-6,3,6,3,10,5,9,12)
            l(cap[4],-8,6,-5,4,4,4)
            l(GOLD,-5,5,-4,9)
            l(GOLD,6,5,5,9)
        elif row==10:
            p(PLUM[3],-7,9,-11,6,-15,7,-13,4,-16,4,-12,2,-7,3,-3,7)
            l(PLUM[5],-13,4,-8,4,-4,7)
            p(STORM[3],-10,11,-6,6,0,4,7,6,10,11)
            l(STORM[5],-7,8,-1,5,6,7)
        else:
            p(cap[2],-10,10,-8,5,-3,3,5,3,9,6,10,11)
            l(cap[4],-8,7,-4,4,3,4)
            o(GOLD,-2,2,2,5)
            b(PETAL,-1,3)
        p(cap[1],-11,11,-5,9,5,9,11,11,10,13,4,12,-4,12,-10,14)
        l(GOLD,-9,12,-4,10,4,10,9,11)
        if not back:
            o(PLUM[3] if row==10 else IVORY[4],-1,8,3,12,TEA)
            b(LIGHT,0,9,1,9)
    if row in (5,8,17):
        if row==5:
            p(INDIGO[1],-9,9,-7,3,-4,2,5,2,7,5,8,10)
            l(INDIGO[4],-7,6,-5,3,4,3)
            l(PEACH[4],-8,8,6,8)
            l(IVORY[5],-4,4,-4,7)
        elif row==8:
            o(LEATHER[2],-11,6,-6,13)
            o(HONEY,-10,7,-7,11,TEA)
            l(TEA,-10,10,-3,8,6,8,10,10,w=2)
            l(GOLD,-9,9,-3,7,6,7,9,9)
        else:
            p(CORAL[3],-9,9,-6,4,4,4,8,6,11,11)
            l(WHEAT[4],-9,8,-3,5,4,5,9,9)
            l(GOLD,-9,10,-3,8,7,9)
            b(LIGHT,-6,7,-5,7,3,8)
    if row==15:
        # Enamel crown, clustered silk blossoms, and strings of pearls.
        for x in range(-12,13,4):
            y=7+abs(x)//3
            p(CORAL[2],x-2,y+1,x-2,y-5,x,y-3,x+2,y-5,x+2,y+1)
            l(GOLD,x-1,y-3,x,y,x+1,y-3)
            o(PEONY[4],x-1,y-6,x+1,y-4,BERRY)
            b(PETAL,x,y-5)
        l(INK,-12,11,-5,8,3,7,12,11,w=3)
        l(GOLD,-12,11,-5,8,3,7,12,11)
        for x in (-12,12):
            l(GOLD,x,9,x,20)
            for y in (13,16,19):
                o(PETAL,x-1,y-1,x+1,y+1,PEONY[4])
            o(PLUM[4],x-3,6,x+3,11,BERRY)
            b(LIGHT,x,8,x+1,9)
        o(MINT,-2,5,2,9,TEA)
        b(PETAL,-1,6,0,6)
    if row==14:
        p(OLIVE[2],-8,9,-15,7,-15,4,-12,4,-9,6)
        p(OLIVE[3],-10,8,-10,3,-7,2,-7,5)
        l(OLIVE[5],-13,6,-7,10)
        l(GOLD,-7,9,1,8)
        o(PLUM[4],-11,7,-8,10)
        b(LIGHT,-10,8)
    if row in (11,19,22):
        x=-13
        y=13 if a.s==1 else 15
        col = {11:PLUM,19:LAKE,22:LEATHER}[row]
        # Colored chin ties and hems following the brim of each straw hat.
        l(col[1],x,y+1,x-1,y+6,x-3,y+9,w=3)
        l(col[4],x,y+1,x-1,y+6,x-3,y+9)
        if a.s==1:
            l(col[1],-14,15,-8,14,7,14,14,15,w=2)
            l(col[4],-13,14,-8,13,7,13,13,14)
        else:
            l(col[1],-20,18,-15,16,-5,15,7,15,19,16,w=2)
            l(col[4],-20,17,-15,15,-5,14,7,14,19,15)
        o(col[3],x-2,y-2,x+2,y+2)
        b(PETAL,x-1,y-1)


# Match the order in PEOPLE and river/streets.gd. A shared costume can
# belong to speakers of different ages, e.g. the apprentice and the delivery boy.
PROFILES = (
    faces.Face('oval','adult',62,16,8,2,1,81),            # 青娘
    faces.Face('soft','elder',64,13,5,-1,0,82,2),        # 苗阿婆
    faces.Face('round','child',66,15,11,-1,1,80,2),      # 冬瓜
    faces.Face('long','elder',62,15,5,-1,1,83,1,'long'),# 卢掌柜
    faces.Face('short','teen',63,16,10,1,0,80),          # 小砚
    faces.Face('long','mature',61,16,6,-1,2,83),         # 严先生
    faces.Face('square','mature',62,16,5,0,3,83,0,'trim'),
    faces.Face('oval','teen',63,16,9,1,2,80,2),          # 阿照
    faces.Face('broad','elder',62,14,5,0,1,82,1,'curl'),
    faces.Face('plump','mature',62,14,7,0,2,81,2),       # 桂婶
    faces.Face('square','mature',60,16,6,1,3,82,0,'crop'),
    faces.Face('slim','elder',62,15,5,-2,0,81,2,'trim'),
    faces.Face('soft','mature',62,16,7,-1,-1,81,2),
    faces.Face('oval','mature',63,15,7,1,2,81,1),        # 罗裁缝
    faces.Face('broad','elder',63,14,5,-2,0,81,2,'crop'),
    faces.Face('long','mature',61,17,7,3,2,82),          # 秦班主
    faces.Face('slim','adult',62,17,9,1,-1,80),
    faces.Face('round','mature',62,15,6,1,0,81,2,'curl'),
    faces.Face('square','mature',61,15,6,0,2,82,1,'crop'),
    faces.Face('broad','adult',62,14,7,1,3,82),          # 大顺
    faces.Face('oval','teen',63,16,9,-1,-1,81,0),        # 阿橹
    faces.Face('soft','adult',61,16,7,2,1,81,2),
    faces.Face('long','elder',61,14,6,1,3,83,1,'trim'),
    faces.Face('plump','mature',62,14,6,0,1,81,2,'curl'),
)
assert len(PEOPLE)==len(PROFILES)

class TownFace(faces.Artist):
    def crown(self):
        # A low cloth cap with no magistrate's crest underneath the headpiece.
        c=self.c
        self.P(c[1],18,48,(31,22,43,14,61,14),(93,13,101,31,111,44),
               (82,39),(58,40),(41,43),(24,51),edge=INK)
        self.P(c[2],25,44,(38,25,51,17,63,16),(80,17),(66,32),(49,38))
        self.L(c[3],33,34,(47,19,62,19,84,23),w=2)
        self.L(c[4],26,46,(51,34,77,33,106,42),w=3)
        self.L(c[5],29,44,(49,33,73,33,96,38))
        self.L(c[0],26,49,(52,37,78,37,106,44))
        for x,y in ((36,42),(41,40),(86,37),(91,38),(96,39)):
            self.d.dot(GOLD,x,y,x+1,y+1)


def accents(q,row,large,cell=0):
    _,k,h,c,t,skin,item = PEOPLE[row]
    back = cell//4 == 3
    side = cell//4 in (1,2)
    rise = 4 if k in field.KIDS else -1 if k in (4,8,12) else 0
    if cell==17:
        rise+=5
    origin=q.move(65,2 if k==8 else -1) if large else q.move(int(side),rise)
    headpiece(Tool(origin,large),row,back)
    if not large:
        if row in (6,7,8,18,21,22) and not back:
            # Leather apron with straps and brass rivets.
            q.line(LEATHER[2],-4,27,-3,32,3,32,4,27,w=2)
            q.poly(LEATHER[3],-3,30,3,30,4,40,-4,40,rim=INK)
            q.line(LEATHER[4],-2,31,-3,39,2,39)
            q.line(LEATHER[1],-2,35,3,35)
            q.dot(GOLD,-2,31,2,31,-2,36)
        dy = -1 if cell%4==3 and cell<16 else 0
        q.line(INK,-12,36,-6,33+dy,w=6)
        q.line(c[3],-12,36,-6,33+dy,w=4)
        q.line(c[5],-11,35,-7,33+dy)
        q.line(t[4],-11,35,-10,38)
    grip = 21 if item not in ('book','shears','reel','rope','bolt','fish','jar','vase','bell','pipa') else 19
    top = 56 if item in ('jar','vase','bell','pipa','book') else 61
    obj = Tool(q.move(grip,top) if large else q.move(-13,18),large)
    obj.draw(item,c,t)
    if not large:
        q.oval(skin[3],-14,34,-10,38,INK)
        q.dot(skin[5],-13,35,-12,35)
    else:
        q=q.move(grip-20,1 if item in ('shears','rope','fish','bolt') else 0)
        if row in (6,7,8,18,21,22):
            q.poly(LEATHER[2],42,99,48,95,69,120,101,122,112,101,118,106,104,130,62,130,rim=INK)
            q.line(LEATHER[4],44,99,65,124,102,125,114,105,w=2)
            q.oval(GOLD,60,116,65,121,TEA)
            q.oval(GOLD,101,116,106,121,TEA)
            q.dot(LIGHT,62,118,103,118)
        # Grip the handle at the thumb, with the cuff tucked behind it.
        q.poly(t[3],27,115,48,113,54,128,24,128,rim=INK)
        q.line(t[5],41,116,46,126,w=2)
        q.oval(skin[2],23,112,40,137,INK)
        for i in range(3):
            q.oval(skin[3],17+i*2,112+i*5,31+i*2,119+i*5,skin[0])
            q.line(skin[5],20+i*2,114+i*5,25+i*2,114+i*5)
        q.oval(skin[3],28,107,38,119,skin[0])
        q.line(skin[5],30,111,32,109,34,109)


def build():
    small = Image.new('RGBA',(960,48*len(PEOPLE)))
    large = Image.new('RGBA',(640,128*len(PEOPLE)))
    for row,(_,k,h,c,trim,f,item) in enumerate(PEOPLE):
        with colors(k,h,c,trim,f):
            for cell in range(20):
                img = Image.new('RGBA',(48,48))
                field.sprite(Draw(img),cell,k)
                body_y = int(cell >= 16 or cell % 4 in (0,2))
                q = Draw(img,24 if cell//4==1 else 23,body_y,cell//4==1)
                accents(q,row,False,cell)
                small.alpha_composite(img,(48*cell,48*row))
            for mood in range(5):
                img = Image.new('RGBA',(128,128))
                q = Draw(img,0,4 if k in field.KIDS else 0)
                actor = TownFace(q,k,mood,PROFILES[row])
                actor.h,actor.f,actor.c = h,f,c
                actor.render()
                accents(q,row,True)
                large.alpha_composite(img,(128*mood,128*row))
    small.save(DEST/'townspeople.png',optimize=True)
    large.save(DEST/'townfaces.png',optimize=True)


if __name__ == '__main__':
    build()

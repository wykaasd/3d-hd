"""Original Qingxi travelers, rendered with the project's pixel brushes.

Run with Python and Pillow. The portrait and map atlases have the same rows.
The host's cast and portrait sheets are never read or overwritten.
"""
from pathlib import Path
import sys

DEST = Path(__file__).resolve().parent
sys.dont_write_bytecode = True
sys.path.insert(0, str(DEST.parents[1] / "tools" / "pixelart"))
import cast as field
import cast_portraits as faces
from cast import Draw, Image, INK, TEA, WOOD, HONEY, GOLD, MINT, JADE, PETAL, LIGHT, APR, RED, BERRY

PINE = ("152236","1e3b47","24625e","268f7b","44bd95","95ebc3")
SEA = ("181e3c","233060","295285","337ca6","65bed0","bef5e4")
CLAY = ("431e32","75353a","9a4336","bf603b","e48149","ffba64")
CRIMSON = ("401c30","7e2334","a22c36","ca3b35","f16145","ff9d66")
SUNSET = ("73313e","a75145","d47458","f5a97a","ffd093","fff1b8")
LEATHER = ("311f2d","583038","7c4239","ae6246","d38951","ffaa5c")
JADE_HAIR = ("141b2c","1c233b","283450","364868","516a89","7c9ba6","bce0d2","fffac7")
TIDE_HAIR = ("151b32","1e243d","2a3655","384973","566896","778cba","a8cdd8","f4e9ce")
SALT_HAIR = ("291922","3a232d","4f2f35","653b3f","815355","a57264","d8a174","ffe2a1")
POST_HAIR = ("291527","442237","622e3d","8b4542","ac5a44","c97856","e99259","ffe897")
HAIR = (JADE_HAIR,TIDE_HAIR,SALT_HAIR,POST_HAIR)
COSTUME = ((PINE,field.IVORY,field.MILK,JADE,MINT,GOLD),
           (SEA,PINE,SUNSET,BERRY,SEA[5],GOLD),
           (CLAY,LEATHER,field.TAN,TEA,HONEY,GOLD),
           (CRIMSON,field.WHEAT,field.SKIN,TEA,RED,GOLD))
KIN = (13,3,12,9)


PROFILES = (
    faces.Face('oval','adult',61,17,8,3,3,81,0),          # 秦师姐
    faces.Face('broad','adult',62,16,7,1,1,82,2),         # 船娘
    faces.Face('square','mature',61,16,5,1,3,82,0,'crop'),# 领班
    faces.Face('short','teen',63,16,9,1,2,81,2),          # 驿卒
)

class Visitor(faces.Artist):
    def __init__(self, ink, row, mood):
        super().__init__(ink, KIN[row], mood, PROFILES[row])
        self.row = row
        self.h = HAIR[row]
        self.c,self.trim,self.f,self.b,self.r,self.fine = COSTUME[row]

    def drop(self,x,y,ocean=False):
        d = self.d
        cold,mid,rim = (SEA[2],SEA[4],MINT) if ocean else (PINE[1],JADE,MINT)
        d.poly(cold,x,y-9,x+5,y,x,y+8,x-5,y,rim=INK)
        d.poly(mid,x,y-7,x+3,y,x,y+6,x-3,y)
        d.line(rim,x-3,y,x,y-5,x,y+4,w=2)
        d.dot(PETAL,x-1,y-2,x-1,y-1,x,y)

    def hair_base(self):
        k = self.k
        h,d = self.h,self.d
        if self.row==0:
            # A tied, high tail and a matched sword hilt behind the left shoulder.
            self.P(h[1],48,12,(8,1,5,53,11,68),(18,92,2,109,3,117),
                   (11,113),(10,123),(23,112,32,104,28,80),
                   (40,98,45,99,43,110),(54,92),(60,23),edge=h[0])
            self.P(h[3],42,12,(7,19,24,50,13,67),(20,61),(15,80),
                   (36,65,22,43,43,24))
            self.L(h[4],31,17,(9,31,25,55,15,81))
            self.L(h[5],22,23,(13,32,17,44,15,51))
            self.L(h[3],20,74,(24,96,14,102,10,112))
            self.L(h[5],21,84,(19,94),(16,97))
            self.bun(46,14,17,12)
            self.L(PINE[2],31,20,(39,10),(61,10),w=6)
            self.L(MINT,31,19,(39,9),(61,9),w=3)
            self.L(PETAL,35,13,(43,8),(54,8))
            self.L(GOLD,23,3,(61,15),w=2)
            self.bead(24,4,4)
            self.L(INK,5,55,(33,123),w=11)
            self.L(PINE[1],5,55,(33,123),w=8)
            for i in range(6):
                x,y=4+3*i,58+i*7
                d.line(JADE,x-1,y+1,x+6,y-2,w=3)
                d.line(MINT,x,y,x+5,y-3)
            d.oval(GOLD,0,48,11,60,INK)
            d.oval(PINE[0],3,51,8,57,faces.BRONZE)
            d.line(INK,11,104,34,95,w=7)
            d.line(GOLD,11,103,34,94,w=4)
            d.line(LIGHT,11,102,32,94)
            self.bead(22,99,5)
        if self.row==1:
            self.bun(29,45,22,21)
            self.P(SEA[1],30,35,(9,19),(12,29),(1,36),(8,60),(6,74),(28,51),edge=INK)
            self.L(SEA[4],26,37,(7,35),(13,53),(10,62))
            self.L(SEA[3],17,32,(7,42),(12,54),w=2)
        if self.row==2:
            self.L(INK,114,40,(99,113),w=14)
            self.L(TEA,114,40,(99,113),w=11)
            self.L(HONEY,115,40,(101,107),w=3)
            self.L(LIGHT,116,40,(105,98))
            for i in range(4):
                d.line(TEA,109-i*3,47+14*i,118-i*3,49+14*i,w=2)
            d.oval(TEA,107,33,122,49,INK)
            d.oval(INK,111,36,119,45,GOLD)
            d.dot(HONEY,111,35,112,35)
            self.P('b96b36',34,38,(17,37,8,53,4,69),(14,62),(14,68),
                   (14,57,21,51,29,49),edge=INK)
            self.L(GOLD,22,43,(13,52),(6,66))
        if self.row==3:
            # A tall message tube with a red cloth stopper, binding and tally.
            self.P(TEA,4,57,(20,52),(39,112),(22,122),edge=INK)
            self.L(HONEY,8,58,(26,115),w=6)
            self.L(GOLD,11,54,(29,111),w=2)
            self.L(CRIMSON[2],4,58,(20,54),w=12)
            self.L(INK,3,62,(21,58),w=4)
            self.L(GOLD,3,61,(21,57),w=2)
            self.L(RED,4,55,(18,51),w=3)
            self.L(LIGHT,6,54,(12,52))
            for j in range(3):
                d.line(BERRY,9+j*4,72+j*12,23+j*4,68+j*12,w=3)
                d.line(GOLD,9+j*4,71+j*12,23+j*4,67+j*12)
        # The shared cap underneath supports all four new silhouettes.
        self.k = -1
        super().hair_base()
        self.k = k

    def hair_front(self):
        k,girl = self.k,self.girl
        self.girl=False
        self.k=-1
        super().hair_front()
        self.k,self.girl=k,girl
        [self.qin,self.pilot,self.foreman,self.courier][self.row]()

    def qin(self):
        h,d,P,L=self.h,self.d,self.P,self.L
        P(h[2],28,56,(27,16,60,15,78,17),(84,22),(69,38,56,44,43,49),
          (50,44),(43,57),(38,49),(31,63),edge=h[1])
        P(h[3],34,44,(43,23,58,18,76,19),(54,30),(60,30),(41,42),(44,37))
        L(h[5],33,44,(39,28,58,24,68,20),w=2)
        L(h[6],41,34,(48,30))
        L(h[4],46,43,(60,32),(71,26))
        L(h[5],46,37,(54,32))
        P(h[2],80,20,(90,21,105,32,106,55),(109,74),(104,87),
          (105,63,100,55,95,50),(94,52),(87,43),(87,48),edge=h[1])
        L(h[4],83,24,(100,29,100,51,104,58),w=2)
        L(h[5],86,27,(92,33))
        P(h[2],48,42,(35,68,57,85,43,108),(51,101),(47,115),
          (64,91,43,70,51,58),(58,47),(69,34),edge=h[0])
        L(h[4],49,46,(41,60,57,80,50,99),w=2)
        L(h[6],47,57,(48,70))
        L(h[5],50,77,(51,86))
        # Pairs of carved bamboo leaves set on gold wire.
        L(INK,14,20,(31,49),w=5)
        L(GOLD,14,19,(31,48),w=3)
        L(PETAL,14,20,(27,41))
        for x,y,u,v in [(29,42,9,34),(30,42,28,19),(34,35,37,15),(24,30,9,25)]:
            P(PINE[3],x,y,((x+u)//2+4,(y+v)//2-3),(u,v),
              ((x+u)//2-4,(y+v)//2+3),edge=PINE[0])
            L(MINT,x,y,(u,v))
            d.dot(PETAL,(x+u)//2,(y+v)//2)
        self.bead(32,42,6)
        L(GOLD,30,47,(26,65),(30,82))
        for y in (51,56,61,67):d.oval(LIGHT,26,y,28,y+2)
        self.drop(30,82)
        # Woven sash, wind seal and a narrow cinnabar mark.
        L('ffeec3',33,103,(49,115),(53,127),w=2)
        L(PINE[1],28,110,(34,110),(42,115),(47,124),w=2)
        self.bead(51,115,5)
        L(GOLD,52,121,(55,127))
        P(CRIMSON[4],81,46,(83,50),(81,55),(79,50))
        d.dot(LIGHT,80,50)
        for i in range(3):
            x=96+5*i
            L(PINE[5],x,123,(x+1,115),(x+6,110))
            d.dot(LIGHT,x+1,115,x+2,114,x+3,113)

    def pilot(self):
        d,h,P,L=self.d,self.h,self.P,self.L
        # Braided queue, a storm scarf and a carved coral button.
        for i in range(7):
            x,y=21+(i%2)*4,56+i*8
            self.bun(x,y,8-i//3,8-i//3)
            L(h[5],x-5,y-2,(x+2,y+4))
            L(h[1],x-3,y-2,(x+4,y+3))
        L(INK,15,105,(29,102),w=5)
        L(RED,15,105,(29,102),w=3)
        self.bead(27,104,3)
        P(SEA[1],12,47,(17,20,38,2,64,6),(85,4,97,13,101,28),(112,46),
          (92,33,51,22,18,57),edge=INK)
        P(SEA[2],18,42,(22,19,48,3,69,8),(82,8,92,13,96,24),
          (73,17,49,18,31,31))
        P(SEA[3],29,32,(33,18,47,11,61,10),(49,21),(54,19),(37,27))
        L(SEA[4],24,32,(41,10,55,11,69,9),w=2)
        L(SEA[3],75,9,(85,12),(94,21))
        L(GOLD,21,38,(48,20,77,16,101,31))
        L(INK,19,49,(42,25,83,21,107,40),w=10)
        L(SEA[4],19,48,(42,24,83,20,107,39),w=7)
        L(SEA[5],18,45,(42,21,83,17,107,36),w=2)
        for x,y in ((33,37),(43,33),(54,30),(66,29),(78,29),(90,31),(101,35)):
            d.poly(SEA[1],x-3,y,x,y-2,x+3,y,x,y+2)
            d.dot(GLOW,x,y)
        d.oval(BERRY,13,37,33,57,INK)
        d.oval(RED,15,38,31,53,faces.BRONZE)
        d.oval(APR,17,39,28,49)
        d.dot(PETAL,20,41,21,41,22,41,19,42,18,43)
        L(LIGHT,16,54,(12,65),(16,72),w=2)
        self.drop(15,73,True)
        L(h[2],92,38,(105,57,105,70,98,89),w=3)
        L(h[5],95,43,(101,57))
        d.dot(TEA,58,72,62,74,65,73,92,72,94,70,98,74)
        # Loop a heavy mooring line across the left shoulder.
        for x in [31,39,47]:
            L(INK,x,96,(x-12,98,x-20,116,x-13,129),w=8)
            L(TEA,x,96,(x-12,98,x-20,116,x-13,129),w=6)
            L(HONEY,x,96,(x-12,98,x-20,116,x-13,129),w=4)
            for i,(u,v) in enumerate([(-3,98),(-8,102),(-12,107),(-14,112),(-15,117),(-15,122),(-14,126)]):
                d.line(LIGHT,x+u-2,v,x+u+1,v+2)
                d.line(TEA,x+u-2,v+1,x+u+1,v+3)
        self.bead(50,113,4)
        L(SEA[5],92,118,(99,111),(104,114),(109,111),(116,118),w=2)

    def foreman(self):
        d,h,P,L=self.d,self.h,self.P,self.L
        P(h[2],20,45,(20,20,43,1,63,7),(95,6,108,25,105,44),(81,35),(35,48),edge=INK)
        for j in range(10):
            x=29+j*7
            y=22+abs(j-5)
            L(h[4],x-5,y,(x-1,14+j%3),(x+7,10+abs(j-4)))
            d.line(h[5],x-4,y-3,x-2,y-5)
            d.dot(h[6],x-1,y-5)
        P(TEA,12,40,(32,15,73,11,101,25),(108,42),(105,48),
          (86,32,48,33,23,53),(15,54),edge=INK)
        L(HONEY,17,43,(33,21,79,16,103,33),w=12)
        L(GOLD,16,40,(31,20,76,14,102,29),w=4)
        L(FACES_CREAM,20,36,(42,18,84,19,101,32))
        L(TEA,16,49,(33,31,72,21,104,38))
        for x,y in [(37,31),(50,26),(64,25),(78,25),(91,28)]:
            d.line(CRIMSON[2],x-2,y+1,x+1,y+4,x+3,y)
            d.line(PETAL,x-2,y+3,x+1,y+6,x+3,y+3)
        d.poly(WOOD,8,37,22,34,29,42,23,55,11,52,rim=INK)
        d.line(GOLD,12,39,22,36,25,41,18,50,w=3)
        d.line(LIGHT,12,39,20,37)
        L(h[1],43,57,(48,81),(66,96),w=5)
        L(h[4],42,56,(46,74),(57,84),w=2)
        for i in range(3):
            L('cab191',42+i*3,58,(46+i*2,69))
            L('b1866a',57+i*7,84+i*3,(64+i*7,92+i*3))
        d.line(self.f[1],93,73,95,76)
        L(LEATHER[0],19,111,(39,103),(65,125),w=9)
        L(LEATHER[3],19,111,(39,103),(65,125),w=6)
        L(LEATHER[5],19,110,(39,102),(65,124))
        d.poly(HONEY,32,107,49,103,53,122,37,126,rim=LEATHER[0])
        d.poly(GOLD,34,108,48,105,51,120,38,123,rim=TEA)
        for i in range(3):d.line(TEA,37+i*4,110-i,40+i*4,119-i)
        d.line(TEA,38,117,47,109)
        d.line(PETAL,35,109,37,117)

    def courier(self):
        d,h,P,L=self.d,self.h,self.P,self.L
        # A post cap with a goose feather, wing emblem and a folded letter.
        P(CRIMSON[0],13,42,(19,15),(30,8),(56,8),(91,4),(100,9),
          (104,28),(113,44),(87,36),(45,38),(26,49),(15,50),edge=INK)
        P(CRIMSON[2],15,39,(23,16),(31,10),(57,10),(89,6),(98,11),(104,34),(75,22),(39,28))
        P(CRIMSON[3],22,30,(26,15),(36,11),(79,9),(93,16),(52,17))
        L(CRIMSON[4],21,25,(30,10),(66,10),(88,7),w=2)
        L(GOLD,24,21,(35,12),(65,12),(90,8))
        L(BERRY,16,43,(40,11,90,15,109,39),w=14)
        L(INK,17,45,(39,16,86,18,110,42),w=11)
        L('33405c',17,44,(39,15,86,17,110,41),w=7)
        L(GOLD,15,40,(39,12,86,14,110,37),w=2)
        L(HONEY,17,47,(39,20,86,22,110,45))
        for i in range(5):
            x,y=34+i*10,30-(i*2 if i<3 else 4)
            d.dot(GOLD,x,y,x+1,y,x,y+1)
        d.oval(TEA,76,21,93,37,INK)
        d.oval(GOLD,77,22,92,36,TEA)
        d.oval(CRIMSON[2],79,24,90,34)
        d.poly(PETAL,78,26,84,28,91,25,89,29,86,30,84,33,82,30)
        P('d69e6d',24,39,(10,30,5,14,8,3),(14,9),(20,13),(22,23),(26,29),edge=INK)
        P('ffebae',22,36,(10,24),(9,7),(18,15),(18,22),(21,20))
        L(PETAL,11,11,(15,25),(21,31),w=2)
        L(TEA,11,12,(24,37),w=1)
        self.bead(24,38,5)
        d.dot(TEA,57,72,61,70,62,74,66,73,95,71,98,74)
        P(LEATHER[1],21,106,(33,102),(65,128),(43,128),edge=INK)
        L(HONEY,25,107,(48,128),w=5)
        L(GOLD,31,105,(55,127),w=2)
        P(GOLD,72,112,(108,103),(123,116),(89,128),edge=INK)
        P('fff0bf',74,113,(106,105),(120,116),(90,126))
        L(TEA,74,113,(101,117),(107,105))
        d.oval(BERRY,95,112,104,121,INK)
        d.oval(RED,96,113,103,119)
        d.dot(LIGHT,99,114,100,114)

    def polish(self):
        pass


GLOW=FACES_CREAM=faces.PEARL

def build_faces():
    atlas=Image.new('RGBA',(640,512))
    for row in range(4):
        for mood in range(5):
            img=Image.new('RGBA',(128,128))
            Visitor(Draw(img),row,mood).render()
            atlas.alpha_composite(img,(mood*128,row*128))
    atlas.save(DEST/'visitors.png',optimize=True)


def map_frame(g,row,cell,style):
    """Keep the base actor's foot anchor, gait and special poses intact."""
    side = cell//4 in (1,2)
    back = cell//4==3
    phase = cell%4 if cell<16 else 0
    lift = 1-phase%2
    root = g.move(24 if cell//4==1 else 23,lift,cell//4==1)
    head = root.move(1 if side else 0,5 if cell==17 else 0)
    h = HAIR[row]
    if row==0:
        # Long tail with two trailing ribbons. The sword belongs behind the robe.
        head.poly(h[2],-9,16,-12,12,-9,5,-5,3,-3,4,-4,18,-8,32,-10,29,-12,33,-13,30,-11,24,rim=h[0])
        head.line(h[4],-8,6,-11,14,-10,26,-12,30)
        head.line(MINT,-6,7,-12,10,-14,17,-14,22+phase%2)
        head.dot(PETAL,-12,11,-13,13)
        field.bundle(head,-4,5,h)
        root.line(INK,-16,18,-5,42,w=4)
        root.line(PINE[1],-16,18,-5,42,w=2)
        root.line(JADE,-16,18,-6,42)
        root.line(GOLD,-16,26,-9,23,w=2)
        root.dot(LIGHT,-16,26,-11,24)
        field.knot(root,-16,18)
    if row==1:
        head.poly(SEA[2],-10,8,-15,7,-13,14,-15,20,-10,18,-7,13,rim=INK)
        head.line(SEA[4],-13,8,-12,14,-13,17)
    if row==2:
        root.line(INK,-14,11,-8,41,w=4)
        root.line(HONEY,-14,11,-8,41,w=2)
        root.line(LIGHT,-13,12,-10,26)
        for j in range(3):
            root.line(TEA,-14+j,15+5*j,-12+j,15+5*j)
        root.oval(GOLD,-16,9,-11,14,INK)
        root.dot(TEA,-13,11,-13,12)
    if row==3:
        root.poly(TEA,-16,19,-11,17,-5,37,-10,39,rim=INK)
        root.line(HONEY,-14,20,-9,36,w=2)
        root.line(GOLD,-13,20,-8,36)
        for j in range(3):
            root.line(BERRY,-16+j*2,19+6*j,-12+j*2,18+6*j,w=2)
            root.line(GOLD,-16+j*2,20+6*j,-12+j*2,19+6*j)
    field.robe(root,style,side,back,phase,cell)
    field.head(head,style,side,back,phase,cell in (16,17),cell==17)
    if row==0:
        head.line(INK,-10,3,-4,8,w=3)
        head.line(GOLD,-10,3,-4,8)
        head.line(MINT,-9,6,-3,5,1,6)
        head.poly(PINE[2],-8,14,-14,10,-10,10,-12,5,-8,8,-6,5,-6,11,rim=INK)
        head.line(MINT,-10,8,-8,12,-13,10)
        head.line(JADE,-7,7,-8,12)
        field.knot(head,-8,13)
        head.line(GOLD,-9,16,-10,21)
        head.dot(MINT,-9,18,-10,20,-10,22)
        if back:
            head.line(h[0],-4,9,0,18,1,28,4,31,w=6)
            head.line(h[2],-4,9,0,18,1,28,4,31,w=4)
            head.line(h[4],-4,9,-1,18,0,26,2,30)
            head.line(JADE,-6,10,-1,8)
        else:
            head.dot(RED,6 if side else 0,16)
            root.line(MINT,-6,27,-1,31,3,32)
            root.dot(GOLD,-5,28)
    if row==1:
        head.poly(SEA[1],-11,14,-9,8,-5,5,4,5,9,9,10,14,4,12,-3,12,rim=INK)
        head.line(SEA[3],-10,11,-5,7,3,6,7,9)
        head.line(SEA[4],-9,10,-4,7,2,7)
        head.line(SEA[5],-9,13,-4,11,4,11,9,13,w=2)
        for k in [-5,-2,1,4,7]:head.dot(SEA[1],k,11+(abs(k)>4))
        for j in range(5):
            xx=-9+j%2
            yy=15+j*3
            head.oval(h[2],xx-2,yy-2,xx+2,yy+2,h[0])
            head.dot(h[5],xx-1,yy-1,xx,yy)
        head.line(RED,-11,29,-7,28)
        head.oval(BERRY,-12,10,-7,15,INK)
        head.oval(RED,-11,11,-8,14)
        head.dot(PETAL,-10,12)
        root.arc(TEA,-12,25,-3,38,120,390,3)
        root.arc(GOLD,-12,25,-3,38,110,390)
    if row==2:
        head.poly(HONEY,-11,12,-8,8,-4,7,5,7,9,9,10,13,5,12,-5,13,-10,15,rim=INK)
        head.line(GOLD,-10,12,-5,9,5,8,9,11)
        head.line(TEA,-9,13,-5,11,5,10,9,12)
        head.poly(WOOD,-9,11,-12,12,-14,18,-11,17,-12,21,-7,14,rim=INK)
        head.line(GOLD,-9,11,-12,14,-13,17)
        for k in [-6,-2,2,6]:head.dot(PETAL,k,10)
        if not back:
            root.line(TEA,-6,26,-2,27,1,32,w=2)
            root.box(GOLD,-6,27,-2,32,TEA)
            root.line(WOOD,-4,28,-4,31)
    if row==3:
        head.poly(CRIMSON[2],-11,13,-9,6,-6,4,4,4,8,5,10,12,9,14,1,11,-7,14,rim=INK)
        head.line(CRIMSON[4],-9,9,-5,6,5,5,8,8)
        head.line(INK,-10,13,-5,10,4,10,9,13,w=3)
        head.line(GOLD,-10,11,-5,8,4,8,9,11)
        head.poly('ffecbc',-9,11,-13,6,-13,1,-10,3,-8,6,-7,12,rim=INK)
        head.line(PETAL,-12,3,-9,8)
        field.knot(head,-9,12)
        field.knot(head,6 if side else 1,10)
        root.line(TEA,-6,27,5,34,w=3)
        root.line(GOLD,-6,27,5,34)
        root.box(TEA,0,32,7,38,INK)
        root.box(HONEY,1,33,6,37)
        root.line(PETAL,1,33,4,35,6,33)
        root.dot(RED,4,35,4,36)


def build_travelers():
    # Add transient brush palettes only while constructing these 80 cells.
    start = len(field.CAST)
    women,beard = field.WOMEN,field.BEARD
    field.CAST.extend([(HAIR[i][:6],)+COSTUME[i] for i in range(4)])
    field.WOMEN += (start,start+1)
    field.BEARD += (start+2,)
    try:
        atlas=Image.new("RGBA",(960,192))
        for row in range(4):
            for n in range(20):
                img=Image.new("RGBA",(48,48))
                map_frame(Draw(img),row,n,start+row)
                atlas.alpha_composite(img,(n*48,row*48))
        atlas.save(DEST/"travelers.png",optimize=True)
    finally:
        del field.CAST[start:]
        field.WOMEN,field.BEARD = women,beard

if __name__=="__main__":
    build_faces()
    build_travelers()

"""Pixel portraits accompanying cast.py. No textures or fonts are needed.

Rows 0 to 15 match the map characters. Rows 16–18 are young Ahe, Song and the herb gatherer.
Columns are neutral, happy, troubled, surprised and eyes closed. Draw at the target resolution to keep the line crisp.
"""
from cast import (Path, Image, Draw, DEST, sys, CAST, KIDS, WOMEN,
                  RED, BERRY, APR, GOLD, HONEY, LIGHT, MINT, PETAL, JADE, PINK, INK, TEA, WOOD)
from dataclasses import dataclass
from math import sin, cos, pi

PEARL='fffada'
CORAL='eb7069'
TOMATO='f73b33'
SAFFRON='ffac45'
IVORY='fff2cc'
BRASS='cd7845'
BRONZE='854032'
DARKRED='641f38'
BLOOD='b4233f'
INKLINE='21182a'
UMBER='633340'
EYE='24182a'
ROUGE='c95355'
RUST='9a3945'
DEEPJADE='195368'
GRAY='889698'
GRAIN='ffda96'
HAIR=[
    ('1d1a31','28203a','332a46','48365a','63476c','86607d','bc8694','ffc397'),
    ('1d1a31','28203a','332a46','48365a','63476c','86607d','bc8694','ffc397'),
    ('1d1a31','28203a','332a46','48365a','63476c','86607d','bc8694','ffc397'),
    ('2a1930','382036','4b293e','653349','804257','a65668','d58380','ffbf90'),
    ('251825','3b202c','542c32','6e3a37','8d483d','ad6049','db915c','ffce87'),
    ('271a28','3c2331','553137','6f3e3c','944d3c','b46046','de8052','ffce89'),
    ('18182e','1e2540','263456','33456c','435987','5b77a1','83a6bc','ddb8b2'),
    ('291b32','39223b','4f2e48','6a405a','88516c','a56179','db8993','ffc8ad'),
    ('231826','33202b','4a2b33','63323c','803f43','a65a53','d88664','ffc487'),
    ('301933','422439','633243','864348','a7594c','c26d54','e69366','ffca86'),
    ('2a1920','43272e','623538','7f423c','9b5240','c8754b','ecac75','ffe9ac'),
    ('423144','564057','695872','857892','aa9db0','cfc1bd','f2e3d6','fff2d2'),
    ('18182e','1e2540','263456','33456c','435987','5b77a1','83a6bc','ddb8b2'),
    ('201b33','30223e','392b46','473756','63476c','86607d','bc8694','ffc397'),
    ('231826','33202b','4a2b33','63323c','803f43','a65a53','d88664','ffc487'),
    ('401f35','53293f','6b3549','904353','ab5860','cd7769','e79580','ffc7a0')
]

def path(*legs):
    x,y=legs[0],legs[1]
    out=[x,y]
    for z in legs[2:]:
        if len(z)==2:
            x,y=z
            out.extend(z)
        else:
            x1,y1,x2,y2,x3,y3=z
            for i in range(1,18):
                v=i/17
                u=1.-v
                out.extend((x*u*u*u+3*x1*u*u*v+3*x2*v*v*u+x3*v*v*v,
                            y*u*u*u+3*y1*u*u*v+3*y2*v*v*u+y3*v*v*v))
            x,y=x3,y3
    return out

# Coordinates refer to the 128 px portrait, before the child's frame offset.
# The face belongs to the speaker, independently of costume / sprite row.
@dataclass(frozen=True)
class Face:
    jaw: str
    age: str
    eye_y: int
    width: int
    opening: int
    tilt: int         # rise of the outer canthus
    brow: int         # angle, from gentle to stern
    mouth: int        # lip line
    smile: int = 1
    beard: str = ''
    gaze: int = 0

AHE = Face('oval', 'teen', 63,17,10, 1, 2,81)
MOTHER = Face('soft', 'mature', 61,16,7, 0, 0,81, 2)
FATHER = Face('square', 'mature', 61,15,6,-1, 2,82, 2,'crop')
SHITOU = Face('round', 'child', 65,16,11, 1, 2,80, 2)
SHEN_AN = Face('slim', 'teen', 62,17,8, 3, 3,81, 1)
XIAOZHU = Face('oval', 'child', 65,17,11, 1,-1,80)
STEWARD = Face('long', 'mature', 61,17,5, 2, 4,83, 0,'long')
ONLOOKER = Face('short', 'teen', 63,16,8, 2, 3,80, 2,gaze=-2)
FARMER = Face('broad', 'mature', 62,14,6,-1, 1,82, 2)
GRANNY = Face('plump', 'elder', 64,14,5,-2,-1,81, 2)
PEDDLER = Face('long', 'adult', 60,14,7, 0, 1,83, 1,'trim')
SEAMSTRESS = Face('slim', 'adult', 61,16,8, 1, 0,81)
TANG = Face('plump', 'mature', 62,14,5, 1, 1,82, 2,'curl')
XIAOMAN = Face('round', 'child', 66,15,12,-1, 0,81, 2)
LITTLE_AHE = Face('short', 'child', 65,17,12, 1, 1,80)
SONG = Face('soft', 'elder', 63,15,5,-1,0,81,2)
HERBALIST = Face('long', 'mature', 61,15,6,1,2,83,1,'trim')
PROFILES = (AHE,AHE,AHE,MOTHER,FATHER,SHITOU,SHEN_AN,XIAOZHU,STEWARD,ONLOOKER,
            FARMER,GRANNY,PEDDLER,SEAMSTRESS,TANG,XIAOMAN,LITTLE_AHE,SONG,HERBALIST)

# Temple, cheek width, lower jaw on each side, chin centre and height.
# Each contour is continuous from temple to chin. The nested skin tones
# follow that same silhouette, leaving one rim under the jaw.
JAW = {
    'oval':   (100,101, 94,54, 76,96),
    'slim':   ( 98, 99, 91,55, 77,98),
    'short':  (101,103,100,46, 75,93),
    'round':  (102,105,104,43, 75,95),
    'soft':   (101,103, 99,47, 75,98),
    'broad':  (102,105,103,43, 72,99),
    'square': (103,105,105,42, 74,99),
    'plump':  (103,107,106,40, 73,98),
    'long':   (100,102,100,48, 75,101),
}

def blend(first,second,weight=.5):
    return ''.join('%02x'%round(a+(b-a)*weight)
                   for a,b in zip(bytes.fromhex(first),bytes.fromhex(second)))

class CoatBrush(Draw):
    """Vary shoulder span around a fixed collar, before rasterising."""
    def __init__(self,draw,scale):
        super().__init__(draw.img,draw.x,draw.y)
        self.scale=scale

    def pos(self,x,y):
        dx=x-65
        if abs(dx)>18:
            x+=(dx-18*(1 if dx>0 else -1))*(self.scale-1)
        return super().pos(x,y)

class Artist:
    def __init__(self,d,k,mood,profile=None):
        self.profile=profile or PROFILES[k]
        self.d=d
        self.young=k==16
        k={16:0,17:11,18:10}.get(k,k)
        self.k=k
        self.mood=mood
        self.h=HAIR[k]
        _,self.c,self.trim,self.f,self.b,self.r,self.fine=CAST[k]
        self.kid=self.profile.age=="child"
        self.girl=k in WOMEN
        self.mature=self.profile.age in ("mature","elder")
        self.elder=self.profile.age=="elder"
        self.joy=mood==1
        self.sad=mood==2
        self.startled=mood==3
        self.rest=mood==4
        self.hero=k in (0,1,2)
        self.scarlet=k==2
        if self.young:
            self.c=('22304e','266074','2b8988','33ab95','6aceaa','bfeaca')
            self.trim=('4f3030','713733','945139','cc8551','e3b164','ffd979')
        if self.profile is SONG:self.h=('322735','433443','5c4854','785e63','a38480','c9aa98','f0d7bc','fff4cd')
        if self.profile is HERBALIST:self.h=HAIR[4]
        if k==4:self.f=('5e3036','9e4a3c','bf6548','de8c58','f6b572','ffdb9d')
        if k in (6,8,11):self.f=('963b46','b75751','dd8165','f0ac83','ffd3a5','fff0bc')
        if k==6:self.f=('8c4153','bb666c','dc9784','efb398','ffdbb1','ffedcf')
        if k==10:self.f=('81393f','b15b48','ce7a53','eb9b66','fbb477','ffdd9a')
        if k==9:self.f=('7a3a43','bf5e4d','e78965','f5ac73','ffd597','ffedb7')
        if k==6:self.c=('242543','28365b','505d83','8494b0','afbfd1','e4e6da')
        if k==8:self.h=('181427','211a2b','362638','49303f','764b55','906662','b9897d','e3af9b')
        if k==9:self.h=('2f172e','471c38','6a2d42','883f47','a7594c','c26d54','e69366','ffca86')

    def P(self,c,*legs,edge=None):
        self.d.poly(c,*path(*legs),rim=edge)
    def L(self,c,*legs,w=1):
        self.d.line(c,*path(*legs),w=w)

    def bead(self,x,y,r=4):
        d=self.d
        d.oval(BRONZE,x-r-1,y-r-1,x+r+1,y+r+1,INK)
        d.oval(GOLD,x-r,y-r,x+r,y+r)
        d.oval(DEEPJADE,x-r+1,y-r+1,x+r-1,y+r-1)
        d.oval(JADE,x-r+2,y-r+2,x+r-1,y+r-2)
        d.dot(PEARL,x-r+2,y-r+2,x-r+3,y-r+2)
        d.dot(MINT,x+1,y+1,x+1,y+2)
        d.dot(LIGHT,x-r,y-1,x-r,y-2)

    def bloom(self,x,y,r=9):
        # Five swept pointed petals, red heart.
        d=self.d
        for a in range(5):
            ang=(a*.4-.5)*pi
            def pt(t,radius):
                return (x+cos(ang+t)*r*radius, y+sin(ang+t)*r*radius)
            d.poly('efa18b',x,y,*pt(-.58,.57),*pt(-.35,.97),*pt(0,.82),*pt(.35,1.01),*pt(.55,.6),rim=BRONZE)
            d.poly(IVORY,*pt(0,.25),*pt(-.4,.64),*pt(-.24,.83),*pt(.02,.73),*pt(.31,.88),*pt(.34,.53))
            d.line('fffbe2',*pt(-.28,.53),*pt(-.23,.81))
            d.dot(CORAL,*pt(.12,.32))
        d.oval(RED,x-2,y-2,x+2,y+2,BRONZE)
        d.dot(GOLD,x,y-1,x+1,y,x-1,y+1)

    def rope(self,x,y,brown=False):
        d=self.d
        self.L(INK,x,y,(x+13,y+10,x+17,y+28,x+18,y+44),w=6)
        self.L(TEA,x,y,(x+13,y+10,x+17,y+28,x+18,y+44),w=4)
        self.L(HONEY,x-1,y,(x+12,y+10,x+16,y+28,x+17,y+44),w=2)
        for i in range(8):
            v=i/8.
            px=x+36*v-18*v*v
            py=y+32*v+12*v*v
            d.line('a35a38',px-1,py+1,px+2,py-1)
            d.line(GOLD,px-1,py,px+1,py-1)

    def body(self):
        d,k,P,L=self.d,self.k,self.P,self.L
        c,t,f=self.c,self.trim,self.f
        # Neck and a narrow triangle of exposed skin below the jaw.
        P(f[2],52,76,(53,89,53,95,43,101),(60,119),(81,116),(84,92),(84,79),edge=INK)
        P(f[3],53,87,(63,100,76,98,81,93),(79,111),(70,113),(48,100))
        P(f[1],53,80,(82,89),(82,97),(67,102),(53,94))
        P(f[4],56,96,(72,107),(80,102),(77,112),(68,114))
        L(f[1],55,97,(65,102),(74,106))
        # rear shoulder
        P(c[1],78,94,(100,99),(112,104,119,113,125,129),(64,130),(65,113),edge=INK)
        P(c[2],96,101,(112,107,118,115,122,127),(104,128),(100,110))
        L(c[4],103,107,(114,111,116,120,119,126),w=2)
        P(c[3],83,91,(89,94),(95,103),(89,123),(79,129),(64,128),(68,113),edge=INK)
        P(t[3],84,93,(89,96),(92,101),(81,122),(74,126),(68,115))
        P(t[5],83,95,(87,99),(76,118),(72,114))
        P(c[0],89,103,(92,101),(90,110),(81,127),(76,127))
        L(self.fine,90,106,(84,120),(79,127))
        if k in (1,2):self.rope(99,101)
        # main robe
        P(c[2],46,91,(53,100),(80,119),(84,128),(8,128),(12,116,17,109,29,105),(40,99),edge=INK)
        P(c[3],40,99,(44,112),(58,127),(26,127),(24,117),(13,122),(19,111),(31,105))
        P(c[4],35,103,(21,109),(15,118),(25,112),(32,111),(29,118),(41,111))
        P(c[5],29,106,(20,111),(17,115),(23,111),(31,109))
        L(c[0],27,115,(32,118,35,124,35,128))
        P(c[1],33,115,(41,118),(45,125),(39,122))
        P(c[2],41,110,(56,121),(65,127),(53,126))
        P(t[1],48,88,(53,95),(79,115),(92,125),(92,129),(69,129),(51,114),(42,97),edge=INK)
        P(t[4],48,91,(59,104),(78,116),(88,128),(81,128),(55,109),(45,96))
        P(t[5],48,91,(54,98),(71,113),(55,103),(48,96))
        L(t[3],53,105,(72,119),(79,127))
        P(c[3],43,93,(48,103),(69,120),(75,127),(63,128),(49,116),(37,99),edge=c[0])
        P(c[4],41,96,(46,104),(65,122),(53,113),(46,108),(39,99))
        L(c[5],40,97,(44,105),(51,111))
        L(c[1],46,107,(65,127),w=2)
        L(self.fine,44,97,(51,108),(65,120),(72,127))
        L(LIGHT,52,108,(57,113))
        L(c[0],38,101,(45,116),(56,127))
        if k in (1,2):
            self.rope(35,103)
            L(TEA,46,120,(81,120),(92,118),(103,113),w=3)
            L(GOLD,46,119,(80,119),(91,117),(103,112))
        if k in (0,1,2,3,6,7,8,9):
            # filigree leaf motifs
            L(c[5],103,114,(103,108,98,107,98,112),(103,117,99,122,94,124))
            L(c[4],96,120,(101,118),(106,118,109,124,106,127))
            L(c[4],99,122,(102,120),(105,122))
            d.dot(self.fine,96,119,95,121,102,121,103,123)
        if k in (1,2):
            self.bead(67,119,5)
            L(BERRY,67,124,(68,128),w=2)
        if k==3 and self.profile is not MOTHER:
            P(t[0],18,112,(27,106),(28,128),(22,128),edge=INK)
            L(MINT,25,110,(26,128),w=2)
            self.bead(53,114,4)
            L(GOLD,53,119,(53,128))
        if k==7:
            self.bloom(52,113,7)
        if k==8:
            L(BRONZE,93,103,(104,107),(116,116),w=4)
            L(GOLD,93,102,(104,106),(116,115))
            for i in range(3):
                x=96+5*i
                y=106+3*i
                d.dot(LIGHT,x,y,x+1,y,x,y+1)
            self.bead(52,114,6)
        if k==6:
            L(INK,22,112,(33,108),(45,125),w=3)
            L(MINT,22,111,(33,107),(45,124))
            L(PETAL,37,109,(51,127),w=2)
        if k==4:
            for i in range(22):
                side=1 if i>=12 else -1
                x=42+(i-5)*2 if i<12 else 95+(i-14)*2
                y=92+i%5 if side<0 else 98+i%4
                P([TEA,WOOD,'97523a'][i%3],x,y,(x+side*15,121+i%10),(x+side*21,130),(x+side*22,117),(x+side*7,y+4),edge=BRONZE)
                L(HONEY,x,y,(x+side*17,118),(x+side*18,125))
                L(GOLD if i%2 else HONEY,x,y,(x+side*14,111))
            L(DARKRED,24,106,(65,119),(97,107),w=5)
            L(RED,24,105,(65,118),(97,106),w=2)
            self.bead(65,117,4)

    def trade(self):
        """Garments in the dialogue crop that also read on the walking sprite."""
        d,p,h,c,P,L=self.d,self.profile,self.h,self.c,self.P,self.L
        if p is MOTHER:
            # Dyed work apron with a mended edge. A blue knot, no gold chain.
            P('19405a',19,111,(27,106),(30,125),(98,125),(104,104),(110,107),
              (107,128),(21,128),edge=INK)
            L('288585',22,111,(25,126),(101,126),(106,106),w=3)
            L('95d5b3',24,109,(26,121))
            for x in (34,39,44,49,54):
                d.line('b3dbbb',x,126,x+2,126)
            L(c[0],48,113,(58,112),w=3)
            L('5aafaa',48,113,(58,112))
            d.oval('357276',50,110,54,115,INK)
            d.dot('c6e9bd',51,111,52,111)
        elif p is SEAMSTRESS:
            # A folded swatch and crossed pins secured to the shoulder.
            P('6c273f',18,114,(38,108),(45,128),(23,128),edge=INK)
            P('c64f52',20,115,(37,110),(39,118),(23,123))
            L('f8ab79',22,116,(36,112))
            L('dec9a1',23,106,(32,118))
            L('dec9a1',32,102,(27,119))
            d.oval(MINT,30,100,34,104,TEA)
            d.oval(GOLD,21,104,25,108,TEA)
        elif p in (PEDDLER,FARMER):
            # Leather load strap and buckle.
            L(INK,27,106,(37,127),w=11)
            L('774039',27,106,(37,127),w=9)
            L('cd8b50',25,107,(34,127))
            L('481e29',32,114,(39,126),w=2)
            P(GOLD,25,114,(34,110),(38,117),(29,121),edge=TEA)
            P(TEA,28,115,(33,113),(35,116),(30,119))
            L(GOLD,30,114,(32,116))
        elif p is TANG:
            # Ash on his cuffs and a linen towel over one shoulder.
            P('976251',16,113,(29,103),(39,100),(43,105),(42,128),(19,128),edge=INK)
            P('f4ca90',18,113,(30,104),(38,101),(40,106),(39,127),(21,127))
            L('fff0c4',20,114,(29,107),(36,104))
            L('cb9464',27,127,(26,114),(34,108))
            L('cf6852',33,105,(37,112),(36,127),w=2)
            d.dot(PETAL,47,117,48,117,53,122,48,120,97,115,98,116)
        elif p is GRANNY:
            P('7c4a78',18,114,(38,98),(56,120),(71,128),(47,128),(27,117),edge=c[0])
            L('cb898d',23,111,(37,103),(47,116),(60,127),w=2)
            for x in (35,39,43,47):
                L('f1ac8e',x,83+x,(x+2,83+x),(x+3,81+x))
            d.oval('ad704c',36,107,43,114,INK)
            d.dot(PETAL,38,109,39,109)

    def face(self):
        d,k,P,L=self.d,self.k,self.P,self.L
        f,p=self.f,self.profile
        temple,cheek,right,left,c,y=JAW[p.jaw]
        def contour(shade,inset,edge=None):
            # The light catches the far cheek, with a wider warm half-tone
            # along the near ear and the underside of the jaw.
            t=temple-inset
            r=cheek-inset
            b=y-inset*(1.6 if inset==2 else 1)
            l=left+inset*3
            P(shade,37+4*inset,48,(48,22,93,21,t,48),
              (r,56,r,62,r,68),(r,81,right-6-inset,b,c,b),
              (c-10,b,l,87-inset,43+4*inset,76-inset),
              (37+4*inset,65),edge=edge)

        contour(f[1],0,INKLINE)
        contour(f[2],1)
        contour(f[3],1.5)
        contour(f[4],2.25)
        # Warm reflected light along the ear, soft edge of the cheek.
        P(f[3],42,60,(55,53),(51,65),(49,75),(58,86),(48,79))
        P(f[2],42,66,(46,74),(52,81),(47,78))
        # Cast shadow at the temple, then a lit forehead and the cheek planes.
        P(f[2],40,46,(83,32),(temple-3,46),(temple-2,54),
          (91,50),(82,45),(76,51),(72,54),(63,51),(53,56),
          (49,69),(47,78),(42,70))
        P(f[3],51,52,(68,49),(81,43),(95,49),(97,54),(89,51),
          (82,50),(71,54),(60,53),(52,61))
        glow=blend(f[4],f[5],.65)
        P(glow,71,60,(76,55),(79,57),(77,62),(78,69),(75,65),(73,65))
        L(glow,69,72,(67,74),(63,75))
        if self.mature:
            L(f[3],52,63,(54,69),(57,71))
            L(f[3],56,79,(60,83),(62,84))
        warmth=blend(f[4],CORAL,.22 if self.mature else .42 if self.kid else .29)
        if not self.elder and (p.age in ('child','teen') or self.girl):
            P(warmth,50,72,(52,68,62,68,66,72),(63,75,56,76,51,74))
            P(warmth,90,71,(93,68,98,68,99,70),(98,74,92,74,90,71))
            d.line(glow,54,70,57,70)
            d.line(blend(warmth,f[4]),52,75,62,75)
            d.dot(glow,94,70,95,70)
        if self.kid or self.scarlet:
            for x in (53,56,59,62,92,95,98):
                d.line(blend(f[2],CORAL),x,72,x-1,74)
        if self.mature:
            # Sparse folds placed below the moving lids. Older faces also
            # have a softened nasolabial fold, a little volume at the chin.
            e=p.eye_y
            L(f[2],53,e+4,(57,e+7,63,e+7,66,e+6))
            L(glow,56,e+8,(60,e+8))
            L(f[2],93,e+5,(97,e+4))
            if p is MOTHER:
                d.dot(UMBER,53,73)
                L(f[2],66,78,(64,80),(64,82))
            if self.elder or p.jaw in ('broad','square','long'):
                L(f[2],68,75,(64,78,63,81,63,84))
                L(f[2],88,76,(91,78),(92,82))
                d.line(f[2],52,e+2,49,e+3)
                d.line(f[2],52,e+4,50,e+6)
                d.dot(f[2],98,e+1,99,e+1)
            if self.elder:
                L(f[2],68,88,(73,90),(80,90))
                L(f[2],54,78,(56,83),(60,86))
                L(f[2],58,49,(65,48),(75,49))
                d.dot(f[1],57,75,60,74,95,75)
        elif p is SEAMSTRESS:
            d.dot(UMBER,68,70)
        if p is SHITOU:
            d.dot(TEA,53,73,57,71,59,74,63,72,93,73,96,71,98,73)
        # Nose and philtrum follow face length. The red is a smudged seal
        # in the tower scene, leaving the silhouette of Ahe's nose intact.
        n=p.mouth-(6 if self.kid else 8)
        if self.mature or p.beard:
            L(f[3],80,p.eye_y-3,(79,p.eye_y+3),(83,n-3),w=2)
            L(glow,78,p.eye_y+2,(80,n-4))
            P(f[2],82,n-6,(85,n-2),(82,n),(77,n),(81,n-2))
            d.line(f[1],80,n,82,n-1)
            d.line(f[2],76,n-2,75,n-1)
        elif self.kid:
            d.dot(f[2],79,n,80,n,81,n-1)
        else:
            P(f[2],80,n-5,(83,n-2),(80,n),(78,n),(81,n-2))
            d.dot(f[1],81,n-1)
        d.line(f[5],79,n-3,80,n-3)
        d.line(glow,74,p.mouth+6,78,p.mouth+6)
        if self.scarlet:
            P('eb5140',74,70,(79,69),(82,67),(85,70),(86,73),(82,76),
              (77,75),(75,73))
            d.line('c22a30',77,74,81,74,84,72)
            d.line('ff9b69',76,71,79,70,82,70)
            d.dot(PEARL,79,70,80,70)
            d.dot(RED,72,71,73,73,86,70,87,72)
        # Ear
        P(f[2],47,67,(40,55,30,59,33,70),(36,80,42,82,47,78),edge=INKLINE)
        P(f[3],44,66,(39,59,33,61,35,69),(39,76),(44,77),(46,74))
        L(f[5],35,65,(37,62),(40,63))
        P(f[1],37,67,(39,65),(44,69),(42,73),(39,71),(42,70))
        d.dot(f[4],40,75,41,76)
        if self.girl and not self.kid:
            if self.mature:
                d.oval(TEA,39,77,44,82)
                d.oval(JADE if not self.elder else GOLD,40,78,43,81)
                d.dot(PEARL,41,78,40,79)
            else:
                self.bead(41,79,3)
                d.line(GOLD,41,83,41,86)
                d.poly(MINT,41,84,44,90,41,93,38,90,rim=INK)
                d.dot(PEARL,40,89,40,90)

    def eyes(self):
        d,h,f,p=self.d,self.h,self.f,self.profile
        if self.hero:iris=('38202e','713b38','b86840','ffb95f')
        elif self.k==6:iris=('142941','1b4962','318e98','90ffe1')
        elif self.k==7:iris=('392137','633049','b3565a','fda566')
        elif self.k in (3,13) and self.profile.jaw!='plump':iris=('232137','26424a','358176','86dbb4')
        elif self.k==15:iris=('43233d','693553','a54c69','ff8e8b')
        else:iris=('36202e','623034','995132','e99b55')
        for far in (False,True):
            # Work in screen pixels from the tear duct out. The far eye
            # foreshortens horizontally, the iris remains under both lids.
            sign=1 if far else -1
            x=84 if far else 71
            y=p.eye_y-int(far)
            w=round(p.width*(.76 if far else 1))
            opening=p.opening + (3 if self.startled else -2 if self.sad else -1 if self.joy else 0)
            closed=self.rest or (self.joy and (self.mature or self.kid or p is ONLOOKER))
            tilt=p.tilt-(2 if self.sad else 0)
            centre=round(w*.5)+sign*(1+p.gaze)-int(far)
            radius=min((w-2)//2,round(p.opening*.34+1.35))
            if self.startled:radius=max(radius-1,4)
            top,bottom=[],[]
            for i in range(w+1):
                u=i/w
                arch=(4*u*(1-u))**.68
                xx=x+sign*i
                base=y+1-u*tilt
                if closed:
                    yy=round(base+(-3 if self.joy else 2)*arch)
                    top.append((xx,yy))
                    continue
                a=round(base-arch*opening*.62)
                b=round(base+arch*opening*.38)
                top.append((xx,a))
                bottom.append((xx,b))
                for v in range(a,b+1):
                    # Upper lid shadow, deep pupil, coloured light at the foot.
                    r=((i-centre)/radius)**2 + ((v-y+.2+tilt*.5)/(radius+1))**2
                    col='d4b8af' if v-a<2 else 'fff7e0'
                    if r<=1:
                        if r<.33 or v<a+2:col=EYE
                        elif r>.78:col=iris[0]
                        elif v>=b-1:col=iris[3]
                        elif v>=y-tilt//2:col=iris[2]
                        else:col=iris[1]
                        if xx==x+sign*centre-1 and v==y-1-tilt//2:col=PEARL
                        if p.opening<8 and v==y+1-tilt//2 and i==centre+sign:col=iris[3]
                        if opening>=8:
                            if xx==x+sign*centre-2 and v in (y-1-tilt//2,y-2-tilt//2):
                                col='fffefd'
                            if xx==x+sign*centre+2 and v==y+1-tilt//2:col=LIGHT
                    d.dot(col,xx,v)
            def stroke(col,pts,dy=0):
                d.line(col,*[n for u,v in pts for n in (u,v+dy)])
            if not closed:
                stroke(f[2],bottom[2:-1],1)
                stroke(f[1],bottom[-4:])
                stroke(iris[0],bottom[w//2-2:w//2+2])
                stroke(f[2],top[3:-1],-3)
                if self.sad and p is XIAOZHU and not far:
                    d.line('85bfc9',55,69,54,73,55,77,w=2)
                    d.dot('fffdf0',55,71,55,75)
            else:
                stroke(f[2],top[2:-1],-2)
                stroke(f[3],top[4:-2],3)
            stroke(EYE,top)
            stroke(h[0],top[2:],-1)
            xx,yy=top[-1]
            d.line(EYE,xx,yy,xx+sign*2,yy-1)
            if self.girl and not self.elder:
                stroke(EYE,top[w//2:-2],-2)
                d.line(INKLINE,xx-sign*2,yy-1,xx+sign*2,yy-3)
            # Short tapered brows. The brow and eyelid move independently.
            inside=y-(10 if self.kid else 8 if self.girl else 7)
            outer=inside-p.brow
            if self.startled:inside-=4;outer-=2
            elif self.sad or (self.scarlet and not self.joy):inside-=4;outer+=2
            elif self.joy:inside-=1;outer-=1
            if self.rest:outer+=2
            peak=outer-2
            if p is MOTHER and not (self.startled or self.sad):
                inside-=1
                outer+=1
                peak-=1
            weight=3 if p.beard or p is FARMER else 1 if self.girl else 2
            brow=h[2] if self.elder else h[1]
            tail=x+sign*(w+2)
            ridge=x+sign*round(w*.68)
            d.line(f[2],x,inside+2,ridge,peak+2,tail,outer+2)
            d.poly(brow,x,inside,x+3*sign,inside-weight,ridge,peak-weight+1,
                   tail,outer,ridge,peak+1,x+2*sign,inside+1)
            d.line(h[3] if self.elder else h[0],x,inside,ridge,peak,tail,outer)
            if self.elder:d.line(h[5],x+sign*2,inside-1,ridge,peak-1)

    def expression(self):
        d,P,L=self.d,self.P,self.L
        p,f,h=self.profile,self.f,self.h
        if p.beard:
            if p.beard in ('trim','long'):
                P(h[1],44,72,(55,85),(64,90),(78,93),(90,90),(100,81),
                  (97,94),(88,102),(74,105),(58,99),(49,88),edge=h[0])
                P(h[2],53,86,(60,90),(75,96),(87,94),(80,103),(67,100),(57,92))
                for x in (55,61,66,71,74,79,84,90,94):
                    y=97-abs(x-76)*.52
                    L(h[3],x-2,y-3,(x,y+2))
                    d.dot(h[4],x,y)
            if p.beard=='crop':
                P(h[1],46,74,(53,85,58,89,69,93),(80,95),(92,91),(100,84),
                  (97,93,91,100,77,101),(58,102,48,92,46,74),edge=h[0])
                L(h[3],58,93,(64,98),(75,99))
                d.dot(h[2],60,89,63,90,71,91,72,92,77,92,80,93,87,91,91,88)
                d.line(h[2],73,87,80,87)
            if p.beard=='curl':
                P(h[1],77,77,(92,76,95,89,103,80),(99,93,90,80,77,80),edge=h[0])
                P(h[1],77,77,(63,75,60,88,52,80),(59,94,68,79,77,80),edge=h[0])
                L(h[4],57,84,(63,84),(70,79))
            else:
                P(h[2],64,81,(69,77),(76,76),(81,76),(89,79),(92,83),
                  (83,80),(77,79),(70,81),(62,83),edge=h[0])
                L(h[4],68,80,(74,77),(77,77))
                d.line(h[4],81,77,86,79)
        col=RUST if self.girl else UMBER
        y=p.mouth
        mid=77 if not self.kid else 76
        a=mid-(6 if self.kid else 9 if self.mature else 8)
        b=mid+(5 if self.kid else 7)
        if self.joy:
            depth=4 if self.mature else 6
            P('9b3440',a-1,y-1,(mid-3,y+1),(b+2,y-1),(b,y+3,mid+4,y+depth,mid,y+depth),
              (mid-5,y+depth,a,y+2,a-1,y-1),edge=UMBER)
            P(PETAL,a+2,y,(mid,y+1),(b,y),(b-2,y+2),(a+4,y+2))
            L(CORAL,mid-2,y+depth-1,(mid+2,y+depth-1))
        elif self.startled:
            r=3 if self.mature else 4
            d.oval(UMBER,mid-r,y-2,mid+r,y+r)
            d.oval(RUST,mid-r+1,y-1,mid+r-1,y+r-1)
            d.line(PETAL,mid-2,y-1,mid+2,y-1)
            d.line(CORAL,mid-1,y+r-1,mid+1,y+r-1)
        else:
            curve=-2 if self.sad or self.scarlet else 0 if self.rest else p.smile
            if self.girl and not self.kid:
                L(blend(f[3],ROUGE),a+2,y,(mid-2,y),(mid+3,y),(b-1,y))
                d.line(blend(f[3],CORAL),mid-3,y+1,mid+2,y+1)
            L(col,a,y-curve,(mid-6,y),(mid+2,y),(b,y-curve+int(p is ONLOOKER)))
            d.line(f[2],mid-2,y+3,mid+2,y+3)
            if self.mature and curve>0:
                d.line(f[2],a-1,y-curve,a-2,y-curve+2)
            if p is ONLOOKER:
                d.line(col,a-1,y-3,a+2,y-1)
        if self.startled and self.kid:
            d.poly('b8e5de',52,75,50,81,52,84,54,82,54,79,rim='7aacb2')
            d.dot(PETAL,52,79,52,80)

    def bun(self,x,y,rx,ry):
        d,h=self.d,self.h
        d.oval(h[1],x-rx,y-ry,x+rx,y+ry,h[0])
        d.oval(h[2],x-rx+2,y-ry+2,x+rx-3,y+ry-3)
        for i in range(4):
            d.arc(h[3],x-rx+2+i*2,y-ry+2+i,x+rx-2,y+ry-1,140,284,2)
        d.arc(h[4],x-rx+2,y-ry+2,x+rx-2,y+ry-2,184,264,2)
        d.arc(h[6],x-rx+2,y-ry+2,x+rx-2,y+ry-2,198,224)
        d.arc(h[1],x-rx+1,y-ry+5,x+rx-2,y+ry+5,200,300)
        d.arc(h[3],x-rx+5,y-ry,x+rx-3,y+ry-2,293,378,2)
        d.dot(h[7],x-rx+2,y-2,x-rx+3,y-4)
        d.arc(h[2],x-rx+2,y-ry+5,x+rx-5,y+ry-4,68,144,2)

    def ribbon(self,blue=False):
        d,h,P,L=self.d,self.h,self.P,self.L
        a,b,c,d,e=('123559','165779','2588a8','5cbbcc','bdffed') if blue else (DARKRED,BLOOD,RED,APR,GOLD)
        P(b,41,16,(18,9,13,27,2,18),(4,25),(1,27),(20,35,16,14,34,20),(40,26),edge=a)
        P(c,32,16,(22,15,15,28,6,25),(10,28),(20,26,20,18,32,16))
        L(d,6,24,(15,28,19,14,26,15))
        P(c,34,18,(24,24,15,40,11,45),(3,57,12,75,3,89),(9,85),(12,88),(17,75,8,58,18,46),(38,25),edge=a)
        L(d,31,23,(19,36,8,44,9,59),(10,74),(8,81))
        P(b,10,67,(13,74),(11,84),(9,82),(11,76))
        L(e,8,79,(9,71))
        L(e,10,44,(14,39))

    def hair_base(self):
        d,h,k,P,L=self.d,self.h,self.k,self.P,self.L
        if (self.hero and not self.young) or (k in (6,9) and not self.mature):
            P(h[1],48,14,(33,7,12,15,10,42),(9,50),(16,42),(5,57,6,85,22,94),(17,85),(23,101,34,105,38,118),(40,109),(41,99,26,91,33,76),(38,85),(46,73,29,38,52,23),edge=h[0])
            P(h[2],28,17,(13,22,20,39,11,56),(17,48),(10,74,16,82,26,89),(23,76),(28,98),(26,62,39,37,34,26))
            P(h[3],35,17,(22,18,20,37,16,43),(15,34),(18,25),(26,17))
            L(h[4],19,24,(16,30,18,38,13,42))
            L(h[4],17,52,(12,70,16,80,22,85))
            L(h[2],26,90,(34,96,38,100,39,109))
            L(h[5],14,57,(13,63),(14,67))
            self.ribbon(k==6)
            self.bun(42,16,16,13)
            L(INK,28,23,(38,13),(56,10),w=6)
            L(self.r,28,22,(38,12),(56,9),w=4)
            L(GOLD if k!=6 else MINT,29,20,(39,10),(54,8))
            self.bead(36,15,3)
        if k in (3,11) or (k==13 and self.mature):
            if self.profile is SONG:self.bun(35,24,20,18)
            else:self.bun(26,65,21,24)
            P(h[1],18,58,(15,30,48,7,74,14),(96,13,111,43,103,65),
              (101,82),(94,90),(52,92),(39,88),(29,83),edge=h[0])
            if self.profile is not SONG:
                L(h[2],16,74,(14,82,29,92,27,99))
                L(h[4],16,45,(12,56),(17,69))
                L(h[3],23,67,(17,85,38,88,43,91))
            return
        if k==13:
            self.bun(35,27,23,19)
            self.bun(25,48,17,20)
            P(h[2],17,54,(7,71,28,84,16,99),(27,91),(22,102),(40,90),(47,69),edge=h[0])
            L(h[4],20,64,(20,77,29,86,24,92))
        if k in (5,12) or self.young:
            self.bun(48,17,13,13)
            L(BERRY,39,23,(52,18),(60,20),w=6)
            L(RED,41,21,(52,17),(60,19),w=3)
        if k in (7,15):
            for x in (22,94):
                self.bun(x,33,16,17)
                L(BERRY,x-11,24,(x+3,30),(x+13,31),w=5)
                L(RED,x-11,23,(x+5,29),(x+13,30),w=3)
                L(GOLD,x-9,22,(x+1,26))
                for i in range(7):
                    a=x+3*(i%2)
                    b=50+8*i
                    self.bun(a,b,9-i//2,10-i//2)
                P(h[2],x,98,(x-5,112),(x-3,110),(x-4,116),(x+6,106),(x+4,96),edge=h[0])
                L(BERRY,x-6,96,(x+6,99),w=5)
                L(RED,x-6,95,(x+5,98),w=3)
                self.bloom(x+4,98,5)
        if k==8:
            P(h[1],35,27,(35,8),(43,3),(67,1),(82,5),(86,25),(77,32),edge=INK)
        P(h[1],24,71,(9,36,34,18,53,16),(79,7,108,28,106,55),(110,74),(104,70),(105,89),(97,79),(42,97),(40,88),(34,97),(33,90),(25,99),(29,77),edge=h[0])
        P(h[2],30,73,(14,40,30,28,50,21),(79,13,106,29,103,57),(93,48),(68,47),(55,70),(40,87),(39,76),(35,89))
        L(h[3],31,64,(28,72,35,82,30,93))
        L(h[4],24,70,(27,83,20,88,18,88))
        L(h[1],47,77,(36,89,45,103,36,108))
        if k in (4,8):L(h[5],33,68,(29,70,36,83,32,90))

    def updo(self):
        """Centre part swept back into a low coil, clear of the eyebrows."""
        d,h,P,L=self.d,self.h,self.P,self.L
        P(h[2],30,67,(15,51,25,19,54,13),(68,9,78,14,81,16),
          (99,19,111,36,103,62),(100,54),(93,46,86,44,80,33),
          (75,42,65,45,54,47),(47,49,50,63,46,73),
          (45,65),(39,58,34,59,30,67),edge=h[0])
        # The front twist crosses the part and returns behind the ear.
        P(h[3],26,50,(23,25,48,11,69,14),(79,15),(69,18,64,29,53,30),
          (57,24),(48,35,34,31,26,50))
        P(h[1],26,55,(45,45,59,43,78,27),(69,42,51,40,45,56),
          (43,63),(37,59),(32,61))
        P(h[3],34,53,(45,42,66,45,76,26),(71,42,53,42,44,49),(42,55))
        L(h[4],27,40,(33,27,49,21,65,16),w=2)
        L(h[4],31,41,(47,31,55,35,73,18))
        L(h[4],42,42,(53,36,63,38,77,21))
        L(h[3],31,57,(46,51,42,40,67,39))
        L(h[5],32,34,(40,25),(53,21))
        L(h[5],46,32,(54,29),(58,26))
        L(h[6],36,30,(39,28))
        L(h[6],43,27,(47,25))
        L(h[1],78,17,(84,25,93,36,99,39))
        P(h[3],81,17,(100,21,107,41,104,50),(100,39),(97,41),
          (91,31),(92,37),(85,29))
        L(h[4],85,20,(96,26,99,31,102,40),w=2)
        L(h[5],87,25,(92,29),(94,32))
        L(h[4],81,24,(86,38),(99,47))
        L(h[1],79,23,(80,39,55,46,50,48))
        L(h[1],54,47,(43,58,54,71,49,80))
        L(h[3],54,46,(45,56,53,69,50,75))
        L(h[3],80,32,(83,39),(98,49))
        if self.elder:
            L(h[5],29,53,(47,38,65,41,76,23),w=2)
            L(h[6],37,46,(49,40),(56,38))
            L(h[5],45,61,(44,47,54,47,60,43))
            L(h[6],86,32,(89,38),(99,44))
        if self.profile in (MOTHER,GRANNY):
            # Wooden pin with just one jade end. The flower echoes the
            # small light accent in her walking sprite.
            L(h[0],10,42,(40,58),w=5)
            L(TEA,10,42,(40,58),w=3)
            L(HONEY,12,42,(38,56))
            L(GOLD,16,46,(17,43))
            self.bead(11,42,3)
            if not self.elder:
                P('29645b',26,50,(27,41),(30,38),(31,45),(28,51),edge=h[0])
                L('82b999',28,46,(29,41))
                self.bloom(24,50,7)
            else:
                L(h[5],23,49,(29,51),(33,51))
        if self.k==11 and self.profile is not SONG:
            # Set the bridge on the nose and centre each lens on the eye.
            for x,y,r in ((62,65,12),(90,64,10)):
                d.arc(BRONZE,x-r,y-r,x+r,y+r,0,359,2)
                d.arc(HONEY,x-r,y-r,x+r,y+r,180,360)
                d.arc(LIGHT,x-r,y-r,x+r,y+r,90,160)
            d.line(TEA,74,64,77,62,80,64)
            d.line(TEA,50,63,38,62)
            d.dot(PETAL,54,60,55,59,56,58)

    def combed(self):
        """A swept hairline for working men, above the brow even under a hat."""
        h,P,L=self.h,self.P,self.L
        P(h[1],29,68,(16,43,28,17,60,14),(91,10,112,31,104,62),
          (99,49),(93,41),(83,39),(77,41),(64,39),(54,43),(46,56),
          (44,71),(41,63),(36,60),(33,61),edge=h[0])
        P(h[2],25,53,(24,25,45,15,64,16),(84,14,105,29,103,48),
          (91,35),(79,38),(72,36),(52,40),(46,50),(40,54),(34,58))
        P(h[3],26,50,(34,22,49,24,56,17),(54,27),(65,17),(60,26),
          (69,19),(64,30),(47,34),(51,28),(36,40),(38,34))
        L(h[4],28,46,(33,32,44,29,49,21))
        L(h[5],35,34,(40,30),(42,28))
        L(h[3],44,46,(50,38),(64,35))
        L(h[3],87,18,(88,28,96,29,99,39),w=2)
        L(h[4],78,19,(83,29),(89,32))
        L(h[3],40,60,(44,52),(47,50))
        if self.mature:
            L(h[4],43,63,(42,55),(49,47))
            L(h[5],40,59,(41,53),(46,49))
        if self.k in (4,10):self.hat()
        if self.k==8:self.crown()

    def little_fringe(self):
        # Child-length bangs with a visible forehead and round temples.
        h,P,L=self.h,self.P,self.L
        P(h[2],25,58,(17,32,47,10,73,16),(98,19,106,41,105,57),
          (99,48),(95,55),(89,49),(88,54),(83,52),(78,46),
          (77,54),(64,55),(65,49),(57,55),(55,52),(49,60),
          (48,73),(44,64),(41,61),(34,60),(30,67),edge=h[0])
        P(h[3],31,50,(34,30,45,19,71,18),(85,18,100,35,99,43),
          (92,38),(92,44),(84,36),(85,41),(76,32),(77,40),
          (68,37),(59,43),(59,38),(46,49),(48,44),(39,51))
        L(h[4],33,41,(39,28,49,25,64,20),w=2)
        L(h[4],54,47,(60,30,72,29,71,20))
        L(h[3],68,50,(68,43),(70,38))
        L(h[1],79,28,(80,39),(86,51))
        L(h[4],31,57,(38,55),(41,49))
        for x,y in ((39,36),(46,34),(51,32),(55,31),(64,32),(73,32),(86,32),(91,35)):
            L(h[4],x-2,y+2,(x+2,y-2),w=2)
            L(h[5],x,y,(x+1,y-1))
        if self.young:
            L(h[1],58,16,(74,5,82,18,87,8))
            L(h[4],58,17,(74,9,82,19,85,11))
        else:
            L(h[1],32,42,(40,38),(46,31),w=4)
            L('c74c36',32,42,(40,38),(46,31),w=2)
            self.bead(33,41,3)

    def hair_front(self):
        if self.kid and not self.girl:
            return self.little_fringe()
        if self.k in (3,11) or (self.k==13 and self.mature):
            return self.updo()
        if self.k in (4,8,10,12) or (self.k==6 and self.mature):
            return self.combed()
        d,h,k,P,L=self.d,self.h,self.k,self.P,self.L
        # Silhouette, then split the bangs into individually lit locks.
        P(h[2],29,74,(17,65,20,39,33,29),(50,8,85,10,97,33),(102,32),(111,42,107,49,112,55),(103,51),(104,56),(95,49),(92,48),(94,53),(83,47),(84,39),(73,54),(79,43),(65,51),(55,52),(52,58),(50,68),(44,62),(43,56),(39,64),(35,61),(30,64),edge=h[0])
        P(h[3],25,55,(20,31,44,15,64,16),(84,14,102,36,103,45),(94,36),(93,43),(82,33),(74,43),(78,31),(56,43),(45,46),(33,58))
        P(h[2],24,50,(29,26,51,20,69,17),(38,31),(31,47),(24,53))
        L(h[4],25,42,(32,22,54,17,69,17))
        L(h[1],26,64,(20,35,43,28,54,22))
        P(h[1],22,54,(27,62),(33,59),(31,67),(30,75),(34,87),(26,77),(25,69))
        L(h[4],24,56,(22,75,29,77,29,82))
        L(h[3],24,56,(27,64),(31,63))
        if self.girl:
            # Swept part, trailing locks and a flower comb.
            P(h[2],88,25,(70,18,69,41,48,48),(58,46),(47,55),(50,52),(48,66),(51,74),(47,71),(45,62),(41,59),(37,60),(33,56),(44,34),(76,17),edge=h[1])
            P(h[3],67,18,(38,19,26,43,29,60),(33,55),(34,46),(36,53),(44,39),(44,46),(56,35),(58,38),(72,22))
            P(h[4],34,38,(44,23,64,22,72,18),(60,28),(67,26),(48,34),(43,38),(44,34))
            L(h[5],35,41,(47,22,65,24,70,19))
            for x,y in ((32,39),(39,34),(43,31),(47,30),(53,28),(58,27)):
                L(h[5],x,y,(x+2,y-2),w=2)
                d.dot(h[6],x,y)
            P(h[3],76,22,(76,30,83,39,91,43),(84,33),(95,39),(100,45),(96,33),(85,22))
            L(h[4],80,22,(84,26,84,32,96,38),w=2)
            L(h[4],77,25,(76,37),(81,45))
            P(h[2],53,40,(74,37,75,29,76,24),(78,40),(67,50),(69,44),(55,50),(64,41))
            L(h[4],47,46,(54,41,67,43,73,32))
            L(h[3],46,51,(47,61),(52,68))
            if k in (7,15):
                P(h[3],45,45,(53,27,72,24,81,25),(92,26,101,37,100,49),(95,45),(93,49),(85,46),(83,49),(76,47),(72,51),(72,46),(58,50),(59,44),(49,53),edge=h[1])
                P(h[4],50,44,(54,31,71,26,78,27),(65,32),(68,33),(61,38),(53,39))
                L(h[2],74,34,(71,43),(72,47))
                L(h[2],84,36,(87,43),(86,46))
                L(h[4],77,26,(91,26,96,36,98,43),w=2)
                for x,y in ((60,35),(64,34),(67,33),(69,34),(77,33),(80,34),(87,34)):
                    d.dot(h[5],x-1,y+1,x,y,x+1,y-1)
                    d.dot(h[6],x,y)
                self.bloom(28,37,10)
                self.bloom(21,49,6)
                self.bloom(101,31,7)
                if k==7:
                    d.poly(RED,81,50,83,54,81,56,79,54)
                    d.dot(GOLD,81,54)
                else:
                    L(GOLD,43,47,(55,55),(78,48),(99,51))
                    self.bead(76,49,3)
                L(GOLD,25,47,(22,61))
                d.oval(GOLD,19,59,24,65,BRONZE)
                d.dot(PEARL,21,61)
            else:
                L(INK,13,18,(40,38),w=4)
                L(HONEY,13,17,(40,37),w=2)
                L(GOLD,14,16,(37,33))
                L(INK,23,11,(36,40),w=4)
                L(JADE,23,11,(36,39),w=2)
                self.bead(13,16,4)
                self.bead(23,11,3)
                self.bloom(34,36,10)
                self.bloom(23,39,7)
                for i in range(2):
                    x=19+i*5
                    L(BRONZE,x,44,(x-3,66-i*4))
                    for j in range(4):
                        d.dot(GOLD,x-j,47+j*4,x-j-1,48+j*4)
                    self.bead(x-3,68-i*4,3)
                    L(RED,x-3,72-i*4,(x-4,80-i*4),w=2)
                if k==13:
                    P(h[2],57,22,(38,36,36,57,38,81),(33,93,48,104,38,121),(49,117,44,98,43,88),(47,61),(42,47),(49,37),(59,28))
                    L(h[4],43,40,(36,56,44,74,41,88),(38,102,46,106,41,114))
                    self.bloom(44,72,6)
            return
        # Strong asymmetry for the young men's bangs.
        P(h[1],41,48,(52,40),(57,32),(53,43),(49,51),(50,62),(47,56),(44,77),(42,66),(43,56),(38,60),edge=h[0])
        P(h[3],39,51,(47,32,61,29,70,22),(60,37),(52,38),(46,56),(44,66),(43,55),(45,46))
        P(h[2],38,53,(43,43),(49,42),(45,49),(44,61),(42,52))
        L(h[4],43,47,(45,34,64,32,65,25))
        P(h[1],44,38,(67,30),(76,24),(83,30),(77,43),(66,53),(69,44),(56,53),(60,47),(50,52),(62,37))
        P(h[3],45,36,(57,21,76,17,81,24),(75,26,62,27,56,46),(50,49),(56,38))
        P(h[3],76,20,(96,28,86,45,70,53),(72,43),(63,48),(69,38),(60,45),(64,35))
        L(h[2],65,40,(70,29,84,28,70,48))
        L(h[5],74,38,(79,32),(78,29))
        L(h[4],32,46,(41,26,56,25,65,20),w=2)
        P(h[4],38,38,(47,19,71,22,78,18),(59,25),(64,25),(52,29),(44,35),(44,32))
        P(h[4],84,25,(93,24,96,35,102,39),(91,34),(94,40),(85,34))
        L(h[1],85,29,(90,42),(96,51))
        L(h[4],90,32,(93,42),(101,48))
        L(h[2],75,19,(97,16,101,34,108,35))
        L(h[3],74,19,(92,15,99,29,105,29))
        L(h[5],51,25,(66,19),(77,19))
        for x,y in ((30,39),(33,36),(36,35),(40,32),(44,30),(49,29),(52,29),(59,28),(64,29),(72,29),(87,29),(91,30)):
            d.line(h[5],x-1,y+2,x+2,y-1)
            d.line(h[5],x,y+2,x+3,y-1)
            d.dot(h[6],x,y+1,x+1,y)
        L(h[7],31,29,(34,26))
        if self.hero:
            L(h[1],57,19,(74,3,81,17,87,7))
            L(h[4],56,19,(71,7,81,18,86,11))
            L(RED,27,20,(22,29),(21,38),w=3)
            L(GOLD,25,21,(22,27))
        if k in (6,9) and self.profile in (SHEN_AN,ONLOOKER):
            L(h[0],32,43,(63,30,85,39,101,38),w=6)
            L(self.r,32,43,(63,30,85,39,101,38),w=3)
            L(PETAL,32,42,(63,29,85,38,101,37))
            self.bead(82,36,5)
            if k==6:
                self.bead(33,43,5)
                L(MINT,32,49,(31,76),(19,90),w=2)
                L(PETAL,32,49,(31,69))
                P(h[1],42,46,(46,41),(56,40),(48,51),(44,71),(43,65))
                L(h[4],44,57,(48,46),(52,42))

        if k==14:
            P(h[2],22,47,(29,8,96,6,106,43),(96,39),(56,41),(30,51),edge=h[0])
            P(h[4],28,44,(35,14,87,9,101,36),(85,31),(57,34))
            L(h[5],35,37,(51,23,63,21,75,20))
            L(INK,24,49,(63,31,96,36,108,47),w=10)
            L(BERRY,24,48,(63,30,96,35,108,46),w=8)
            L(GOLD,24,46,(63,28,96,33,108,44),w=2)
            self.bead(81,39,6)

    def hat(self):
        P,L,d=self.P,self.L,self.d
        P(TEA,2,54,(13,44),(111,38),(127,50),(115,54),(90,54),(55,52),(27,57),(7,58),edge=INKLINE)
        P('603337',16,53,(119,45),(123,50),(94,51),(46,50),(32,55))
        P(HONEY,1,51,(8,43),(51,10),(56,5),(68,4),(75,9),(119,40),(126,47),(127,50),(97,47),(43,47),(1,56),edge=INK)
        P('e7a14b',6,50,(53,12),(70,10),(93,44),(40,45))
        P('f4ba5c',11,47,(54,11),(67,12),(74,42),(34,44))
        P(GOLD,21,43,(53,13),(60,10),(45,42))
        for i in range(20):
            x=9+i*6
            v=47-6*(1-abs(x-76)/75.)**2
            u=53+i
            L(WOOD,u,10,(x,v))
            L(GOLD,u+1,11,(x+1,v))
            d.dot(LIGHT,(x+u)/2,(v+11)/2)
        L(TEA,47,15,(63,11),(78,13),w=3)
        L(RED,47,14,(63,10),(78,12),w=2)
        L(BRONZE,6,49,(33,38,91,38,121,45),w=3)
        L(GOLD,6,48,(33,37,91,37,121,44))
        L(BRONZE,3,53,(49,42,90,42,126,48),w=5)
        L(HONEY,3,53,(49,42,90,42,126,48),w=3)
        L(LIGHT,2,52,(38,42,80,42,108,45),w=2)
        for i in range(4):
            x=10+4*i
            d.line(TEA,x,51-i,x+1,54-i)
        L(INK,23,54,(38,72),(57,93),(69,102),(93,98),(105,78),(112,54),w=3)
        L('bf5a39',23,54,(38,72),(57,93),(69,102),(93,98),(105,78),(112,54))
        self.bead(70,102,4)
        L(BERRY,70,106,(69,114),w=3)
        L(RED,70,106,(70,114))

    def crown(self):
        P,L,d=self.P,self.L,self.d
        P('222644',34,27,(37,7),(45,2),(70,1),(82,5),(85,25),edge=INK)
        P('373b69',40,24,(42,6),(60,3),(69,9),(72,23))
        L(GOLD,41,25,(42,6),(47,4),(68,4),(74,7),(77,26),w=2)
        L('72789b',45,23,(46,7),(57,6))
        P('244669',13,49,(24,26,49,11,78,18),(97,21,110,37,112,48),(85,44),(55,45),(22,54),(16,54),edge=INK)
        P('243053',18,47,(39,19,67,13,85,21),(92,38),(73,43),(30,50))
        P('31436c',22,45,(35,24,61,18,73,20),(60,24),(37,37))
        L('435885',24,40,(43,21,65,19,78,20),w=2)
        L('627e94',40,28,(49,24),(59,22))
        L(INK,20,52,(49,36,82,35,110,46),w=9)
        L(GOLD,20,51,(49,35,82,34,110,45),w=5)
        L('cad5b3',20,49,(49,33,82,32,110,43))
        L(BRONZE,20,53,(49,37,82,36,110,47))
        P(INK,69,41,(78,28),(88,41),(84,47),(74,47))
        P(HONEY,71,41,(78,30),(86,41),(82,45),(75,45))
        self.bead(78,39,5)
        L(GOLD,87,31,(90,32),(100,41))
        for x,y in ((24,46),(34,41),(46,37),(57,35),(95,37)):
            d.line(PEARL,x,y,x+1,y+3)
            d.dot(TEA,x+2,y+3)
        L(BRONZE,26,53,(23,67),(27,79),(22,95),w=4)
        L(GOLD,26,53,(23,67),(27,79),(22,95))
        self.bead(23,86,3)
        L(BERRY,23,90,(20,101),w=4)

    def local_details(self):
        d,h,P,L=self.d,self.h,self.P,self.L
        if self.profile is SONG:
            # Xiaoman's grandmother wears the same plum blossom in her hair.
            L(INK,15,17,(45,39),w=5)
            L(BRONZE,15,17,(45,39),w=3)
            L(GOLD,15,16,(45,38))
            self.bloom(25,24,9)
            self.bloom(34,26,5)
            L(h[5],26,57,(42,39,69,45,77,24))
            L(h[6],34,50,(41,46),(49,44))
            L(h[5],44,56,(44,68),(49,76))
            P('583052',36,97,(46,98,55,114,95,121),(87,128),(57,128),
              (37,119),(28,104),edge=INK)
            P('924769',30,104,(36,99),(51,110,64,116,91,122),(80,126),(46,116))
            L('d38687',34,103,(54,118,72,119,87,124))
            for x,y in ((39,110),(46,114),(53,117),(60,120),(67,122)):
                L('f5be95',x,y,(x+2,y-1),(x+4,y+1))
            self.bloom(41,113,5)
        elif self.profile is HERBALIST:
            # The herb gatherer frees a fawn with a tine carved into a pin.
            L(TEA,37,45,(19,38),(16,27),w=5)
            L(TEA,19,38,(10,35),(6,30),w=5)
            L('ddb486',37,44,(19,37),(16,27),w=3)
            L('ddb486',19,37,(10,34),(6,30),w=3)
            L(IVORY,36,43,(20,36),(17,28))
            L(IVORY,18,36,(11,33),(6,29))
            L('bf9e81',41,58,(43,65),(46,70))
            L('cfb09c',45,56,(47,62))
            L('347260',28,109,(16,81),(13,68),w=3)
            for x,y,dx,dy in ((25,105,-21,-12),(22,98,2,-23),(18,88,-15,-14),
                              (17,85,4,-22),(15,80,-8,-19),(27,105,8,-16)):
                u,v=x+dx,y+dy
                P('46805d',x,y,(x+dx*.5-5,y+dy*.5+dx*.3),(u,v),
                  (x+dx*.5+4,y+dy*.5-dx*.3),edge='192c32')
                L('9cc368',x,y,(u,v))
            P(TEA,6,103,(32,96),(43,128),(13,128),edge=INK)
            for y in range(104,130,5):
                L(HONEY,8+(y-104)*.25,y,(31+(y-104)*.36,y-6),w=3)
            for x in (11,17,23,29):
                L(WOOD,x,103-(x-11)*.25,(x+7,128))
            L(GOLD,8,103,(32,97))
            L(INK,27,104,(40,128),w=7)
            L('a95d34',27,104,(40,128),w=5)
            L('dc9848',27,104,(40,128))

    def polish(self):
        """The faces share a colour family, each costume has its own stitching."""
        d,h,k,P,L=self.d,self.h,self.k,self.P,self.L
        if self.young:
            L(INK,33,27,(33,14),(50,11),w=5)
            L(RED,33,26,(33,14),(48,13),w=3)
            L(APR,32,24,(32,13),(45,12))
            L(BERRY,32,16,(18,28),(10,27),w=3)
            L(RED,32,16,(18,27),(10,26),w=2)
            self.bead(31,17,4)
            d.dot(self.f[0],58,75,62,73,54,74)
            L(self.c[4],17,122,(27,112),(35,113))
            self.bead(46,110,4)
        if self.hero and not self.young:
            # Tapered strand of loose hair, a loose red silk tie and a grain brooch.
            L(h[1],44,52,(36,61,46,68,43,77),(41,81,48,81,50,84))
            L(h[3],43,54,(39,59,45,66,43,73))
            P(h[2],15,50,(5,73,25,88,14,103),(20,100),(29,84,11,77,16,63),edge=h[0])
            L(h[4],14,61,(12,78,25,82,17,99))
            L(h[6],15,67,(16,72))
            P(BLOOD,30,16,(18,19,4,55,9,70),(9,77),(6,73),(6,80),(0,60,10,26,20,20),edge=DARKRED)
            L(RED,20,23,(12,31,5,53,6,69),w=2)
            L(APR,15,29,(8,42,5,57,6,63))
            L(GOLD,6,62,(8,69))
            d.line(h[5],76,26,75,27)
            L(BRONZE,106,123,(108,113),(111,109))
            L(GOLD,106,122,(108,113),(111,109))
            for i in range(3):
                x=106+i
                y=119-i*3
                L(HONEY,x,y,(x-3,y-1),w=2)
                L(LIGHT,x+1,y,(x+3,y-3))
            d.dot(self.f[1],51,73,54,75)
        if k in (4,8,14):
            # Distinct facial hair for the travellers and the officials.
            if self.profile.beard=='long':
                P(h[1],55,88,(68,94),(78,99),(97,88),(94,97),(86,104),(84,113),(78,110),(80,117),(68,107),(61,96),edge=h[0])
                P(h[2],65,94,(76,99),(88,94),(81,106),(80,111),(75,105),(70,105))
                L(h[4],66,93,(70,99),(73,105))
                L(h[3],83,95,(77,104),(80,115))
                L(h[5],56,87,(61,93),(68,96))
                L('bea99d',58,88,(63,94))
                L(h[5],92,91,(88,99),(84,104))
                L('c3b9aa',89,95,(87,99))
                L('bdaba9',51,53,(45,58),(44,67))
                L(h[5],50,52,(47,60),(45,68))
                # A thin line at each temple leaves space for the cap.
                L(self.f[1],77,54,(80,57))
                L(self.f[1],84,54,(83,57))
                L(self.c[3],32,117,(41,124),w=2)
                for i in range(3):
                    d.line(GOLD,27+i*3,121-i*2,30+i*3,124-i*2)
            elif k==4:
                L(h[5],57,89,(61,93),(67,95))
                L(h[4],66,95,(73,100))
                L(h[4],94,88,(90,94))
                d.dot(h[4],58,84,56,82,61,85,64,88,68,89,73,91,81,90,88,89,91,87,94,85)
                L(h[2],42,54,(45,65),(49,73),(55,81),w=3)
                L(h[4],43,55,(46,65),(48,70))
                L(h[6],44,56,(45,63))
                L(self.f[1],54,54,(50,58))
                L(self.f[1],54,55,(51,59))
            elif k==14:
                d.dot(h[0],58,73,57,74,58,74)
        if self.profile is SHEN_AN:
            # Loose, cool-toned bangs swept across the scholar's brow.
            P(h[2],47,30,(42,46,39,65,46,79),(43,70),(49,75),(46,55,57,35,78,23),(57,30),edge=h[0])
            P(h[3],47,40,(55,29),(69,25),(53,39),(48,53),(44,64))
            L(h[5],45,56,(49,36,70,24,74,22))
            L(h[4],41,47,(44,53),(42,65))
            L(h[6],43,43,(43,51))
            L(h[3],86,19,(97,22,99,53,109,64))
            L(h[5],88,21,(98,31,97,48,105,59))
            L(h[4],45,66,(55,77,32,87,40,105))
            L(MINT,30,52,(28,73),(14,97),w=2)
            L(PEARL,29,54,(26,73))
            L(h[3],42,100,(52,118),(67,128),w=4)
            L(MINT,41,100,(51,116),(66,128),w=2)
            L(PETAL,43,100,(53,115),(58,120))
        if self.profile is ONLOOKER:
            d.dot(BERRY,55,73,54,72)
            L(h[1],18,38,(13,49,18,61,28,66))
            L(h[4],19,38,(15,49,19,59,26,64))
            L(h[5],50,22,(57,17,63,14,64,8))
            L(GOLD,22,86,(20,91),(22,105))
            L(GOLD,23,88,(21,95),(24,101))

    def render(self):
        self.hair_base()
        ink=self.d
        scale=.66 if self.kid else 1.16 if self.profile.jaw in ('square','broad','plump') and not self.elder else .89 if self.girl else 1
        self.d=CoatBrush(ink,scale)
        self.body()
        self.trade()
        self.d=ink
        self.face()
        self.eyes()
        self.expression()
        self.hair_front()
        self.polish()
        self.local_details()

def render():
    out=Image.new('RGBA',(128*5,128*len(PROFILES)))
    for k in range(len(PROFILES)):
        for mood in range(5):
            plate=Image.new('RGBA',(128,128))
            # Children stand lower in the frame.
            Artist(Draw(plate,0,7 if k==16 else 4 if k in KIDS else 0),k,mood).render()
            out.alpha_composite(plate,(128*mood,128*k))
    out.save(DEST/'portraits.png',optimize=True)
    if len(sys.argv)>1:
        overview=Image.new('RGBA',(128*5,128*4),'#19323b')
        for i in range(out.height//128):
            overview.alpha_composite(out,(i%5*128,i//5*128),(0,i*128,128,i*128+128))
        overview.resize((1280,1024),Image.Resampling.NEAREST).save(Path(sys.argv[1])/'portrait_roll.png')
        for i in range((len(PROFILES)+4)//5):
            sheet=Image.new('RGBA',(640,640),'#23373c')
            sheet.alpha_composite(out,(0,0),(0,i*640,640,(i+1)*640))
            sheet.resize((1280,1280),Image.Resampling.NEAREST).save(Path(sys.argv[1])/('portraits_%d.png'%i))

if __name__=='__main__':
    render()

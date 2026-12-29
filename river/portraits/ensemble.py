"""Qingxi's walking cast. Run with Python + Pillow, no external artwork.

The diorama's 84 inhabitants are 14 actors/page, each in front, right
and rear views. Left uses the mirrored profile. Native grid 80 x 112,
sole at (40,106). Every leg, lock, sleeve and prop is drawn at final size.
Slots 0..1 rest/blink, 2..9 stride, 10..11 wave, 12..13 talk/offer,
14..17 work, 18..19 seated. The 2D map uses a separate short-body brush.
"""
import sys
sys.dont_write_bytecode = True
from pathlib import Path
from math import cos, sin
from dataclasses import dataclass
import townspeople as town
from cast import (Draw, Image, INDIGO, LAKE, SKY, IRIS, MALACHITE, WHEAT,
                  PLUM, PEONY, PEACH, IVORY)
from townspeople import LEATHER, FROST, CORAL, OLIVE, STORM

DEST = Path(__file__).resolve().parent
INK = '171529'
EDGE = '171522'
FOAM = 'fee6b7'
LIP = '913832'
GOLD = 'f3bc5a'
LIGHT = 'ffedb2'
RED = 'd03829'
BRASS = 'a86c48'
SAGE = '80bdab'
MINT = 'b1efc1'

def palette(s):
    return tuple(s.split())

# Shared deep outlines, ochre light from upper left and cool bounce below.
SKINS = tuple(map(palette,(
    '813f38 c17048 ed915f ffca8f ffe1aa fdf1cd',
    '793934 af573d e18451 f6ac73 ffcd91 ffe4b1',
    '763533 9e4835 c66a43 e48f59 f7b97e ffda91',
    '833947 c47156 ee916d ffc99b ffe1b7 fff3d6',
)))
LOCKS = tuple(map(palette,(
    '171522 251f30 342938 483543 6b4947 a86c48 f8bf71',
    '171522 1f1e31 292b42 383b55 485269 827271 f0c68b',
    '171522 301e2f 482939 643643 8b4b47 bd734a ffb76e',
    '171522 35212e 512e34 713f37 94503a cd8044 f9cb78',
    '171522 433846 655461 867273 ad9990 d1baa1 fff0c1',
    '171522 322936 493e45 685459 9b8275 c8a08c f4d2a1',
)))
PANTS = palette('171529 29243c 323045 464659 696579 837e89')
RICE = palette('242132 624341 9a6952 c59769 eaca91 ffe6b7')
RUST = palette('281728 592337 8d2d39 b94739 e57342 f8a655')
TEAL = palette('171529 152e45 215465 378084 80bdab cceab7')
PLAIN = palette('211921 443038 714940 996049 c98955 eebf7b')

@dataclass(frozen=True)
class Wardrobe:
    label:str
    tunic:tuple
    trim:tuple
    skin:int
    hair:int
    style:str
    accessory:str=''
    woman:bool=False
    beard:str=''
    child:int=0
    long:int=0
    build:int=0
    face:str='oval'

    @property
    def small(self):
        return self.face=='child'

    @property
    def width(self):
        return self.build-(3 if self.child>=10 else 1 if self.woman or self.face in ('youth','elder') else 0)

# Scene ids, including the distant childhood memory. Hair and costume carry
# identity even where a specific story gesture replaces the ordinary prop.
LEGACY = (
    Wardrobe('娘',PLUM,TEAL,3,2,'lowbun','spool',True,long=13,face='soft'),
    Wardrobe('爹',WHEAT,TEAL,1,0,'straw','',False,'short',build=2,face='square'),
    Wardrobe('石头',WHEAT,MALACHITE,1,3,'sprout','',False,child=12,build=1,face='child'),
    Wardrobe('陌生少年',SKY,IVORY,0,1,'tail','',False,long=4,face='youth'),
    Wardrobe('林小竹',PEACH,TEAL,3,2,'twins','chime',True,child=10,long=7,face='youth'),
    Wardrobe('卫执事',INDIGO,SKY,0,0,'official','book',False,'chin',long=12,face='stern'),
    Wardrobe('围观的少年',IRIS,WHEAT,0,2,'tail','',False,child=5,face='youth'),
    Wardrobe('田叔',MALACHITE,WHEAT,2,3,'straw','satchel',build=2,face='full'),
    Wardrobe('周婆婆',IRIS,PEACH,0,4,'lenses','',True,child=4,long=13,face='elder'),
    Wardrobe('货郎',SKY,WHEAT,2,1,'sprout','satchel',False,'chin',build=1,face='square'),
    Wardrobe('绣娘',MALACHITE,RICE,3,0,'pearl','spool',True,long=13),
    Wardrobe('唐掌柜',PLUM,WHEAT,1,3,'band','cake',False,'curl',build=2,face='full'),
    Wardrobe('小满',PEONY,PEACH,3,2,'twins','',True,child=16,long=6,face='child'),
    Wardrobe('小时候的阿禾',TEAL,RICE,0,0,'bun','',False,child=17,face='child'),
    Wardrobe('秦师姐',MALACHITE,IVORY,3,1,'warrior','sword',True,long=9,face='stern'),
    Wardrobe('船娘',SKY,TEAL,1,1,'braid','cord',True,long=6,face='soft'),
    Wardrobe('领班',LEATHER,CORAL,2,5,'wrap','staff',False,'chin',build=2,face='square'),
    Wardrobe('驿卒',RUST,WHEAT,0,3,'courier','letter',False,long=2),
)
STYLES = ('pearl','lenses','sprout','official','chignon','tail',
          'bun','sprout','band','braid','official','straw',
          'chignon','lenses','sprout','opera','pearl','band',
          'bun','straw','tail','chignon','straw','official')
HAIR = (1,4,3,4,0,3,0,3,5,3,0,4,2,0,4,2,0,3,5,0,1,3,5,0)
FACES = ('oval','elder','child','elder','youth','oval',
         'square','youth','full','soft','stern','elder',
         'soft','oval','elder','stern','oval','full',
         'square','square','youth','soft','elder','stern')

def townie(n):
    label,k,_,c,t,_,prop = town.PEOPLE[n]
    girl = k in (3,11,13)
    beard = 'curl' if n in (8,17,23) else 'chin' if k in (4,8,12) else ''
    kid = 15 if n==2 else 6 if n==7 else 3 if n in (1,14,22) else 0
    return Wardrobe(label,c,t,(3,0,1,0,3,0,2,1,2,1,1,1,0,0,1,3,3,0,1,2,1,1,2,0)[n],
                    HAIR[n],STYLES[n],prop,girl,beard,kid,
                    13 if n in (1,3,4,5,13,15,16,23) else 7 if girl else 0,
                    2 if n in (6,8,10,18,19,22) else 0,FACES[n])

# House slots 49..90 alternate women and men. Rows 73..80 are seniors.
GARMENTS = (MALACHITE,SKY,PEACH,INDIGO,IRIS,OLIVE,RUST,TEAL,PLUM,
            WHEAT,PEONY,LEATHER,LAKE,STORM,FROST,CORAL,RICE)
def house(n):
    woman=n%2==0
    i=n//2
    elder=12<=i<16
    style = ('lenses' if woman and i%2 else 'chignon' if woman else 'sprout' if i%2 else 'band') if elder else (
        ('pearl','chignon','braid','tail','braid','pearl','lenses')[i%7] if woman else
        ('bun','tail','wrap','sprout','band','bun','tail')[i%7])
    beard='' if woman else ('chin' if i%2 else 'curl') if elder or i in (4,5,6,9,18) else ''
    cloth=GARMENTS[(3*i+(0 if woman else 5))%17]
    trim=GARMENTS[(i*7+(2 if woman else 1))%17]
    if trim==cloth:trim=RICE
    faces=('oval','youth','soft','stern','soft') if woman else ('square','oval','youth','stern','full')
    return Wardrobe('房主'+str(49+n),cloth,trim,(0,1,3,2,3,0,1,0)[n%8],
                    4+i%2 if elder else (i+n%2)%4,style,'',woman,beard,
                    3 if elder else 0,(9+i%3*2 if woman else [0,5,9,0][i%4]),i%3-1,
                    'elder' if elder else faces[i%len(faces)])

IDS = (*range(3,16),19,*range(21,91))
CAST = dict(zip(IDS,(*LEGACY,*(townie(i) for i in range(24)),*(house(i) for i in range(42)))))
assert len(CAST)==84 and CAST[90].label=='房主90'

def flower(q,x,y,c):
    for dx,dy in ((-3,0),(3,0),(0,-3),(0,3)):
        q.oval(c[4],x+dx-2,y+dy-2,x+dx+2,y+dy+2,c[1])
        q.dot(c[5],x+dx-1,y+dy-1)
    q.oval(GOLD,x-2,y-2,x+2,y+2,BRASS)
    q.dot(LIGHT,x-1,y-1,x,y-1)

def bun(d,x,y,h,t):
    d.oval(h[2],x-7,y-6,x+7,y+6,EDGE)
    d.oval(h[3],x-5,y-5,x+4,y+3)
    d.arc(h[4],x-6,y-5,x+5,y+2,172,304,2)
    d.line(h[5],x-5,y-2,x-3,y-4,x,y-5)
    d.line(h[2],x-4,y+2,x-1,y-1,x+3,y-3)
    d.dot(h[6],x-4,y-3,x-2,y-4)
    d.line(EDGE,x-6,y+3,x+6,y+3,w=4)
    d.line(t[3],x-6,y+3,x+6,y+3,w=2)
    d.dot(t[5],x-4,y+3,x-3,y+3)

def tresses(q,w,side,back,sway):
    h,t=LOCKS[w.hair],w.trim
    x=-6 if side else -3
    if w.style=='lowbun' or (w.style=='lenses' and w.face=='elder'):
        if not back:bun(q,-16 if side else -13,28,h,t)
    elif w.style=='twins':
        for a in [-1,1]:
            d=q.move(flip=a==1)
            if w.small:
                bun(d,-12,11,h,t)
                d.line(EDGE,-15,12,-20,15,-21+sway,24,w=4)
                d.line(RED,-15,12,-20,15,-21+sway,24,w=2)
                d.dot(GOLD,-21+sway,23,-20+sway,23)
            else:
                bun(d,-13,15,h,t)
                d.line(EDGE,-17,16,-21,23,-19,33,-21+sway,40,w=5)
                d.line(h[3],-17,16,-21,23,-19,33,-21+sway,40,w=3)
                d.line(h[5],-19,21,-21,24,-20,27)
                d.line(t[4],-22+sway,38,-19+sway,38,w=2)
            if side:break
    elif w.style in ('tail','warrior'):
        q.poly(h[1],x,8,-15,6,-21,11,-24,26,-21,35,-25+sway,47,
               -18+sway,44,-16+sway,48,-13,35,-17,26,-15,19,x,17,rim=EDGE)
        q.poly(h[3],x,10,-15,9,-19,13,-22,28,-17,18,-13,15)
        q.line(h[4],-19,14,-21,18,-22,24)
        q.line(h[2],-21,31,-18,36,-20+sway,41)
        q.line(EDGE,x,9,-16,7,-24,14,-26,18,w=4)
        q.line(t[4],x,9,-16,7,-24,14,-26,18,w=2)
        q.line(t[5],-13,7,-16,7,-19,9)
        bun(q,x-2,7,h,t)
    elif w.style in ('pearl','chignon','lenses','opera','braid'):
        bun(q,x-4,10,h,t)
        if w.style=='opera':bun(q,6,11,h,t)
        q.line(EDGE,x-14,4,x+4,11,w=3)
        q.line(GOLD,x-14,4,x+4,11)
        q.oval(t[4],x-17,1,x-12,7,EDGE)
        q.dot(LIGHT,x-15,3,x-14,3)
        if w.style=='braid':
            for j in range(7):
                dx=-16+2*(j%2)+int(sway*j/6)
                q.oval(h[2],dx-4,24+4*j,dx+3,31+4*j,EDGE)
                q.line(h[4],dx-3,27+4*j,dx,29+4*j)
            q.line(t[4],-19+sway,53,-12+sway,52,w=2)
    elif w.style not in ('official','courier','straw','band','wrap'):
        bun(q,x,7,h,t)
        if w.small and w.style=='bun':
            q.line(EDGE,x-5,8,x-12,8,x-17,14,x-17+sway,18,w=4)
            q.line(RED,x-5,8,x-12,8,x-17,14,x-17+sway,18,w=2)
            q.line(LIGHT,x-10,8,x-12,8)
        elif w.style=='sprout':
            q.line(RED,x-6,10,x-12,8,x-15,10,w=2)
            q.dot(GOLD,x-6,10)
        else:
            q.line(EDGE,x-4,8,x-9,10,x-18,12,w=3)
            q.line(t[3],x-4,8,x-9,10,x-18,12)
            q.dot(GOLD,x-6,9,x-7,9)

def eye(q,w,closed,near):
    # -x points towards the temple. Highlights stay on the lit side as
    # the eye is mirrored, including in profile and under spectacles.
    f=SKINS[w.skin]
    kind=w.face
    young=kind in ('child','youth')
    brow=LOCKS[w.hair][3 if kind=='elder' else 1]
    if kind in ('stern','square'):
        q.line(brow,-4,-4,-2,-4,2,-3,3,-2)
        if not w.woman:q.line(brow,-3,-3,1,-2)
    elif kind in ('soft','elder','full'):
        q.line(brow,-3,-2,-1,-4,1,-4,3,-3)
        if kind=='full':q.line(brow,-2,-2,0,-3,2,-3)
    else:
        q.line(brow,-3,-3,-1,-4,2,-4,3,-3)
    if closed:
        q.line('482235',-3,1,-2,2,1,2,3,1)
    else:
        bottom=5 if w.small else 4 if young or kind=='oval' else 2 if kind=='full' else 3
        # Curved upper lid, tapered outer corner and a warm iris. Keep
        # the pupil dark even when the whole sprite is viewed at 1:1.
        q.poly('fff7dd',-3,1,-1,0,1,0,3,1,2,bottom-1,1,bottom,-1,bottom,-3,2)
        q.box(EDGE,-1,0,1,bottom-1)
        if young:q.line(EDGE,-2,1,-2,bottom-1)
        iris='26736a' if w.style in ('lowbun','warrior') else '945037' if w.hair in (2,3) else '704149'
        q.line(iris,-1,bottom,1,bottom)
        if bottom>=4:q.dot('f5a14d',0,bottom,1,bottom)
        lift=-1 if kind=='stern' else 1 if kind in ('soft','elder','full') else 0
        q.line(EDGE,-3,lift,-1,0,1,0,3,1)
        if w.woman:q.line(EDGE,-4,lift-1,-2,lift,-1,0)
        if young:q.line(EDGE,-2,0,-1,-1,1,-1,2,0)
        if bottom>=3:q.dot('fffdeb',-1 if near else 1,1)
        if w.small:q.dot('fffdeb',0,1)
    if kind=='elder':
        q.line(f[1],-1,4,1,4,2,3)
        q.dot(f[1],-4,2,-5,3,-4,4)
    elif kind in ('soft','square','full'):
        q.line(f[2],-3,3,-2,4,0,4)
    elif young:
        q.line('ef986f' if w.skin in (0,3) else 'd36e49',-3,6,-1,6)

# Right half of the contour from temple to chin. Each step follows the
# face inward. A continuous shadow follows the same path as the outline.
JAW = {
    'child': ((14,30),(13,34),(11,36),(8,38),(5,39)),
    'youth': ((13,30),(12,34),(10,36),(6,39),(3,40)),
    'oval':  ((12,30),(11,34),(9,37),(6,39),(3,40)),
    'soft':  ((13,30),(12,34),(10,37),(7,39),(4,40)),
    'square':((14,30),(14,34),(12,38),(9,40),(6,41)),
    'full':  ((14,30),(14,33),(13,36),(10,39),(6,40)),
    'stern': ((12,30),(11,34),(9,38),(6,40),(4,41)),
    'elder': ((13,30),(12,34),(11,37),(7,40),(4,41)),
}

def features(q,w,closed,open_mouth,side):
    f=SKINS[w.skin]
    wide=w.face in ('full','square')
    jaw=JAW[w.face]
    bottom=jaw[-1][1]
    y=28 if w.small or w.face=='youth' else 27
    mouth=bottom-4
    if side:
        depth=16 if wide else 15
        nose=depth+(0 if w.small else 2)
        # Bring the profile forward at the nose only. The corner of
        # the jaw meets the neck behind the ear instead of a second point.
        q.poly(f[1],-2,21,10,17,depth,22,depth,29,nose,32,depth,33,
               depth-1,bottom-2,depth-4,bottom,6,bottom,0,bottom-3,-3,33,rim=EDGE)
        q.poly(f[3],-2,23,10,18,depth-1,23,depth-1,30,nose-1,32,depth-1,33,
               depth-2,bottom-2,depth-4,bottom-1,6,bottom-1,0,bottom-4)
        q.poly(f[4],2,25,depth-2,23,depth-2,31,depth-3,bottom-3,6,bottom-2,2,34)
        q.oval(f[3],-6,26,0,32,EDGE)
        q.line(f[1],-4,30,-4,28,-2,28,-1,30)
        q.dot(f[5],-4,27,-3,27)
        eye(q.move(depth-6,y),w,closed,True)
        q.line(f[1],depth-1,33,nose-1,32)
        q.line(LIP,depth-5,mouth-1,depth-4,mouth,depth-2,mouth)
        if open_mouth:q.line('712537',depth-4,mouth+1,depth-2,mouth+1)
        return
    width=jaw[0][0]
    for sign in (-1,1):
        d=q.move(sign*width,0,sign==-1)
        d.oval(f[3],-1,26,3,32,EDGE)
        d.line(f[1],0,28,1,28,1,30)
        d.dot(f[5],1,27)
    for inset,col in enumerate((f[1],f[3],f[4])):
        edge=[(width-inset,23+inset)]+[(x-inset,j-inset) for x,j in jaw]
        line=edge+[(-x,j) for x,j in reversed(edge)]
        q.poly(col,-8,16+inset,8,16+inset,*[v for p in line for v in p],rim=EDGE if inset==0 else None)
    q.poly(f[3],-11,22,11,21,10,26,6,24,2,25,-3,24,-7,26,-11,26)
    if not w.small:
        q.line(f[5],0,31,0,32)
        q.dot(f[2],1,32,0,33)
        if wide or w.face=='elder':q.line(f[1],0,33,2,33)
    if open_mouth:
        q.oval('722738',-2,mouth-1,2,mouth+1)
        q.line('eb7f5f',-1,mouth+1,1,mouth+1)
    elif w.face=='stern':
        q.line(LIP,-2,mouth,2,mouth)
    else:
        span=3 if wide or w.face in ('soft','elder') else 2
        q.line(LIP,-span,mouth-1,1-span,mouth,span-1,mouth,span,mouth-1)
        if w.woman:q.dot(f[2],0,mouth+1,1,mouth+1)
    for sign in (-1,1):
        eye(q.move(sign*(7 if wide or w.small else 6),y,sign==1),w,closed,sign==-1)
        if w.face=='elder':q.line(f[2],sign*5,34,sign*6,36,sign*6,37)
        if w.style=='lowbun':q.dot(f[3],sign*7,33,sign*8,33,sign*9,33)

def straw(q):
    q.poly('8b5135',-29,20,-27,17,-6,3,-4,1,4,1,9,6,27,17,30,21,
           25,23,13,23,-4,22,-26,24,rim=EDGE)
    q.poly('d38843',-27,19,-4,3,4,3,26,19,0,17)
    q.poly('e9a655',-23,17,-4,4,2,3,14,16)
    for x in range(-23,24,3):
        q.line('b46a3b',int(x*.18),5,x,17)
        q.line('f5bd65',int(x*.18)-1,5,x-1,17)
    q.line('ffe387',-28,20,-12,17,3,17,14,18,28,20)
    q.line(EDGE,-29,21,-11,19,11,19,28,21)
    q.line('efaa58',-25,22,-10,20,10,20,26,22)
    q.line('7d342f',-7,6,-3,4,3,4,7,6)

def head(q,n,side,back,closed,open_mouth,sway):
    w=CAST[n]
    f,h,t=SKINS[w.skin],LOCKS[w.hair],w.trim
    style=w.style
    q.oval(h[1],-17,9,16,38,EDGE)
    q.oval(h[2],-16,10,15,34)
    q.oval(h[3],-15,11,10,27)
    q.arc(h[4],-16,11,12,36,193,288,2)
    q.line(h[5],-15,21,-12,16,-9,14,-5,12)
    q.dot(h[6],-13,17,-12,17,-9,14,-8,14)
    pinned=style=='lowbun' or w.face=='elder'
    if pinned:
        q.oval(h[1],-16,16,14,37)
        q.arc(h[3],-16,13,14,36,100,172)
    else:
        end=4 if side else 16
        q.poly(h[1],-16,21,-17,29,-19,32,-16,32,-17,36,-14,35,-15,38,
               -11,37,-8,39,-5,37,-1,39,3,37,end-2,38,end,34,end-1,24,rim=EDGE)
    if back:
        q.oval(h[2],-15,13,14,32)
        q.line(h[3],-13,20,-12,29,-8,34,-6,30,-3,35,1,37,3,33,8,35)
        q.line(h[4],-7,13,-3,16,1,17)
        q.line(h[3],-12,28,-10,23,-5,19,4,16,9,18)
        if style in ('tail','warrior','bun','sprout'):
            dx=sway-2
            q.line(EDGE,-6,11,-11,19,-9,31,-12+dx,42,w=4)
            q.line(RED if n==19 else t[3],-6,11,-11,19,-9,31,-12+dx,42,w=2)
            q.line(t[5],-7,13,-10,17)
            q.dot(GOLD,-12+dx,41,-11+dx,41)
        elif style=='lowbun' or (style=='lenses' and w.face=='elder'):
            bun(q,-4,29,h,t)
        elif style in ('chignon','lenses','pearl','braid'):
            bun(q,-5,24,h,t)
            flower(q,-10,21,t)
    else:
        features(q,w,closed,open_mouth,side)
        if side:
            if pinned:
                q.poly(h[2],-14,23,-8,15,4,12,13,17,16,23,10,22,6,20,3,25,1,31,
                       -1,27,-5,25,-7,29,-12,28,rim=EDGE)
                q.line(h[4],-15,26,-8,23,-3,19,4,17)
            else:
                q.poly(h[2],-14,20,-6,15,6,13,14,18,17,24,13,22,12,19,11,23,8,20,
                       6,24,5,22,2,30,0,32,-1,26,-5,25,-7,29,-11,27,rim=EDGE)
            q.line(h[3],-12,22,-5,17,3,15,10,17,14,20)
            q.line(h[4],-9,23,-6,19,0,17,6,17)
            q.line(h[4],1,24,3,20,7,18)
            q.dot(h[5],3,21,4,20,5,19)
            q.line(h[2],-15,23,-14,32,-11,35)
        else:
            # Different parts and hairlines frame the eyes between hats.
            part=n%4
            if pinned or w.face in ('full','square'):
                q.poly(h[2],-15,26,-13,19,-7,14,1,13,9,15,14,22,14,29,12,26,
                       10,22,6,21,3,18,0,20,-7,22,-11,25,-13,31,rim=EDGE)
                q.line(h[3],-13,24,-8,19,2,15,8,17,12,22)
                q.line(h[4],-12,23,-7,18,-2,16)
                q.line(h[4],-7,21,-3,19,1,18)
                q.dot(h[5],-11,21,-10,20,-7,18,-6,18)
                if w.face=='elder':
                    q.line(h[5],-13,25,-11,21,-5,18)
                    q.line(h[5],8,19,12,23,13,27)
            elif style in ('braid','twins') or (w.woman and part==3):
                q.poly(h[2],-14,27,-14,21,-8,15,1,14,8,15,14,21,13,30,10,24,
                       7,24,5,20,5,24,-2,24,-1,21,-5,24,-10,24,-12,30,rim=EDGE)
                q.line(h[3],-13,22,-9,18,-3,15,5,15,10,17,13,21)
                q.line(h[4],-11,22,-9,19,-7,18)
                q.line(h[4],-5,21,-3,18,0,17)
                q.line(h[3],3,17,3,21)
                q.dot(h[5],-10,20,-9,19,-5,20,-4,19)
            elif w.woman or part==1:
                q.poly(h[2],-14,27,-13,19,-7,15,2,14,10,16,14,22,13,32,11,27,
                       11,23,8,22,5,19,1,23,-5,25,-3,21,-9,24,-11,30,-13,32,rim=EDGE)
                q.line(h[3],-12,24,-8,19,-3,17,2,16,7,18,12,22)
                q.line(h[4],-10,22,-5,19,1,17)
                q.line(h[4],-3,23,0,20,4,18)
                q.dot(h[5],-9,21,-8,21,-6,19)
            else:
                q.poly(h[2],-15,21,-9,16,-3,15,7,15,13,19,14,26,12,32,10,24,7,21,
                       6,24,4,22,2,20,0,24,-5,25,-3,22,-6,24,-8,21,-12,26,-12,31,-15,27,rim=EDGE)
                q.line(h[3],-13,24,-10,20,-4,17,3,16,9,18,12,21)
                q.line(h[4],-12,22,-8,19,-2,17)
                q.line(h[4],-5,22,0,19,5,19)
                q.dot(h[5],-11,21,-10,21,-7,19)
            if n in (5,27,32):q.dot(f[1],-10,34,-8,35,7,35,10,34)
            if n in (7,40):q.oval(RED,-1,23,1,25)
            if n==5:
                q.poly(h[2],-7,20,-2,18,3,19,0,23,1,26,-3,23,-5,24,rim=EDGE)
                q.line(h[4],-6,21,-3,19,1,19)
            if n==19:
                q.line(h[2],0,11,4,7,8,8,10,6,w=2)
                q.line(h[4],0,10,4,6,8,7)
                q.dot(f[2],-9,34,-6,35)
        if w.beard:
            b=q.move(8 if side else 0)
            if w.beard=='short':
                if side:
                    b.line(h[2],2,35,6,35,7,36)
                    b.line(h[2],-6,36,-1,39,5,39,6,38)
                    b.dot(h[3],-4,36,-1,37,1,38,4,38)
                else:
                    b.line(h[2],-6,36,-4,35,-1,35)
                    b.line(h[2],1,35,4,35,6,36)
                    b.line(h[2],-9,38,-6,40,6,40,9,38)
                    b.line(h[3],-3,39,3,39)
                    for s in (-1,1):b.dot(h[3],s*5,38,s*8,37,s*10,36,s*11,34)
            elif w.beard=='chin' and n==8:
                b.poly(h[1],-10,34,-6,38,0,40,6,38,9,34,7,41,4,44,2,49,
                       0,47,-3,48,-7,43,-9,39,rim=EDGE)
                b.line(h[3],-7,39,-4,43,-2,46)
                b.line(h[4],-7,38,-4,41)
                b.line(h[4],5,39,3,42)
                b.line(h[2],-7,36,-3,34,0,35,3,34,7,36,w=2)
            elif w.beard=='chin':
                b.poly(h[2],-9,33,-5,35,-2,34,1,35,4,34,6,35,8,33,7,39,4,41,3,44,
                       1,42,-2,45,-4,42,-6,42,-9,38,rim=EDGE)
                b.line(h[4],-7,36,-3,39,-2,42)
                b.line(h[3],4,39,2,42)
                b.line(f[2],0,37,4,37)
            else:
                b.poly(h[2],-10,35,-7,36,-4,34,-1,34,2,35,5,34,9,36,10,35,8,38,
                       6,38,2,36,-1,36,-6,38,-9,38,rim=EDGE)
                b.line(h[4],-7,36,-4,35,-2,35)
        if style=='lenses':
            for x in ([10] if side else [-6,6]):
                q.arc(INK,x-5,24,x+5,34,0,360,2)
                q.arc('ce9054',x-5,24,x+5,34,0,360)
                q.dot(LIGHT,x-4,26,x-3,25)
            q.line(BRASS,0 if side else -1,28,5 if side else 1,28)
        if style in ('twins','pearl','chignon','braid','warrior') and not 25<=n<49:
            flower(q,-15,15,t)
            if style=='twins' and not side:flower(q,15,15,t)
            q.line(GOLD,-18,17,-18,25)
            q.dot(MINT,-18,23,-18,26,-17,26)
    if style=='lowbun':
        # The small flower is tucked beside the jade pin, below the part.
        a=q.move(-3 if side else 0,3 if side else 0)
        a.line(EDGE,-18,15,-7,21,w=3)
        a.line(SAGE,-18,15,-7,21)
        a.oval('26736a',-20,13,-16,17,EDGE)
        a.dot(MINT,-19,14,-18,14)
        a.oval(BRASS,-18,16,-11,23,EDGE)
        for dx,dy in ((-2,0),(2,0),(0,-2),(0,2)):
            a.oval('fff2d3',-15+dx,19+dy,-14+dx,20+dy)
        a.dot(GOLD,-15,19,-14,19)
        if not back:
            for x in ([-4] if side else [-14,14]):
                q.line(GOLD,x,31,x,34)
                q.oval('258879',x-1,33,x+1,36,EDGE)
                q.dot(MINT,x,34)
    if style=='straw':
        straw(q)
        q.line(INK,-22,20,-24,28,-25,34,w=4)
        q.line(t[3],-22,20,-24,28,-25,34,w=2)
        q.oval(GOLD,-25,24,-21,28,INK)
        q.dot(LIGHT,-24,25,-23,25)
        q.line(t[5],-25,30,-26,34)
    elif 25<=n<49:
        brush=town.Tool(q.move(0,-1),False)
        brush.s=2
        town.headpiece(brush,n-25,back)
    elif style in ('official','courier'):
        c=INDIGO if style=='official' else RUST
        q.poly(c[2],-12,17,-11,6,-6,1,6,1,11,6,13,18,rim=EDGE)
        q.line(c[4],-10,9,-7,4,5,4,8,7,w=2)
        q.line(GOLD,-10,6,-8,4,3,4)
        q.poly(c[1],-18,20,-14,14,-6,11,7,11,14,14,18,20,6,18,-6,18,rim=INK)
        q.line(GOLD,-17,18,-8,15,6,15,16,18)
        x=9 if side else 1
        q.oval(GOLD,x-4,11,x+4,19,EDGE)
        q.oval('218b7f',x-2,13,x+2,17,BRASS)
        q.dot(LIGHT,x-1,13,x,13)
        if style=='courier':
            q.poly('fff0c9',-13,14,-21,8,-21,1,-15,5,-11,12,rim=INK)
            q.line(GOLD,-20,4,-13,11)
    elif style in ('band','wrap','braid'):
        c=SKY if style=='braid' else t
        q.poly(c[2],-17,16,-9,10,8,10,16,15,17,19,6,16,-6,16,-17,19,rim=EDGE)
        q.line(c[4],-14,15,-7,12,7,12,14,15,w=2)
        q.line(GOLD,-16,17,-7,14,7,14,15,17)
        q.poly(c[3],-15,15,-23,12,-21,19,-24,26,-14,19,rim=EDGE)
        q.line(c[5],-21,15,-17,17,-21,22)
    elif style=='warrior':
        q.line(EDGE,-15,16,-12,11,-6,9,10,11,w=4)
        q.line(MINT,-15,15,-12,11,-6,9,10,11,w=2)
        q.line(GOLD,-18,3,-1,10)

# Foot travel in profile, heel lift, and axial motion of the pelvis. The
# planted heel stays pinned through contact. The raised toe crosses at 1/8.
SWING = (-9,-5,0,6,10,5,0,-6)
LIFT = (0,0,0,0,0,5,9,6)
BOB = (0,-1,-2,-1,0,-1,-2,-1)

def leg(q,side,back,index,heel,root,w,sitting):
    dark=(side and index==-1) or (not side and heel<96)
    b=PANTS[2 if dark else 3]
    h=PANTS[3 if dark else 4]
    x,y=root
    if sitting:
        hip=(index*5 if not side else -6,74)
        knee=(11 if side else index*9,78)
    else:
        hip=(index*6 if not side else 0,68)
        knee=(x//2+((98-heel)//2 if side else 0),y+10)
    x0,y0=hip
    x1,y1=knee
    if w.child>=10:
        y2=heel-9
        q.line(INK,x0,y0,x1,y1,x,y2,w=10)
        q.line(b,x0,y0,x1,y1,x,y2,w=8)
        q.box(b,x-5,y2-5,x+5,y2,INK)
        q.line(h,x-3,y2-4,x+1,y2-3,x+3,y2-4)
        q.line(PANTS[1],x-4,y2-2,x+4,y2-2)
        q.box('785b52' if dark else 'b88b64',x-4,y2,x+4,heel-4,INK)
        q.line('ead1a5',x-3,y2+1,x+3,y2+3)
        toe=x+(8 if side else 4)
        q.poly('372539',x-4,heel-5,x+3,heel-5,toe,heel-3,toe,heel,x-4,heel,rim=INK)
        q.line('bc8d61',x-3,heel-1,toe-1,heel-1)
        if not back:q.dot(LIGHT,toe-3,heel-3,toe-2,heel-3)
        return
    y2=heel-12
    q.line(INK,x0,y0,x1,y1,x,y2,w=13)
    q.line(b,x0,y0,x1,y1,x,y2,w=11)
    q.box(b,x-6,y2-6,x+6,y2+1,INK)
    q.line(h,x-4,y2-5,x-2,y2-4,x+2,y2-5)
    q.line(PANTS[1],x-4,y2-3,x+4,y2-3)
    q.dot(PANTS[5],x-3,y2-5,x+1,y2-5)
    w1=x+1 if side else x
    q.box('785b52' if dark else 'ac8261',w1-5,y2+1,w1+5,heel-5,INK)
    q.line('b3997e' if dark else 'f2d4a1',w1-4,y2+2,w1+1,y2+5,w1+3,y2+6,w=2)
    q.line('725345',w1+2,y2+2,w1+1,y2+5)
    q.dot('f5d18c',w1+1,y2+2)
    toex=w1+(10 if side else 5)
    q.poly('362338',w1-4,heel-6,w1+3,heel-6,toex,heel-3,toex,heel,w1-4,heel,rim=INK)
    q.line('865354',w1-2,heel-5,w1+2,heel-4,toex-2,heel-3)
    q.line('9e795c' if dark else 'e2ab71',w1-3,heel-1,toex-1,heel-1)
    if not back:q.dot(LIGHT,toex-3,heel-3,toex-2,heel-3)

def short_coat(q,n,side,back,sway,sitting):
    # Fit the children's robes between their lowered neck and the fixed
    # ground plane. Reserve room below the sash for knees and ankles.
    w=CAST[n]
    c,t=w.tunic,w.trim
    b=(11 if side else 13)+w.width
    r=b+(4 if w.woman else 2)
    waist=56 if w.child<15 else 54
    hem=waist+8+(w.long if not sitting else 0)
    x=4 if side else 0
    q.poly(c[1],-b,40,-5,37,5,37,b,40,b-1,waist,r+sway,hem,2,hem+2,-r+sway,hem,-b+1,waist,rim=INK)
    q.poly(c[2],1-b,41,-1,39,b-2,41,b-4,waist,r+sway-3,hem-2,-r+sway+2,hem-1,3-b,waist)
    q.line(c[3],2-b,42,3-b,waist,-r+sway+2,hem-2,w=2)
    q.line(c[4],2-r+sway,hem-2,0,hem,r+sway-2,hem-2)
    q.line(c[1],0,waist+2,-1,hem-2)
    if not back:
        q.line(INK,x-6,40,x+2,49,w=5)
        q.line(t[3],x-6,40,x+2,49,w=3)
        q.line(INK,x+6,40,x-6,waist,w=6)
        q.line(FOAM,x+6,40,x-6,waist,w=4)
        q.line(t[3],x+7,42,x-3,waist)
    else:
        q.line(c[4],-5,40,0,42,5,40)
    belt=t if n!=19 else RUST
    q.box(belt[1],1-b,waist-1,b-1,waist+3,INK)
    q.line(belt[4],2-b,waist,b-2,waist)
    if w.woman or n==19:
        q.line(belt[3],x+2,waist+3,x+4,hem-1,w=3)
        q.line(belt[4],x+1,waist+3,x+2,hem-3)
    if not back:
        q.oval(GOLD,x-3,waist-2,x+3,waist+4,BRASS)
        q.oval(TEAL[3],x-2,waist-1,x+2,waist+3)
        q.dot(MINT,x-1,waist,x,waist)
        if n==7:
            q.oval(GOLD,x-7,waist-8,x-1,waist-2,BRASS)
            q.line(INK,x-6,waist-4,x-2,waist-4)
            q.dot(LIGHT,x-5,waist-7,x-4,waist-7)
        elif n==5:
            q.box(LEATHER[2],-b-2,waist,-b+6,waist+7,INK)
            q.line(LEATHER[4],-b-1,waist+1,-b+2,waist+3,-b+5,waist+1)
            q.dot(GOLD,-b+2,waist+3)

def coat(q,n,side,back,sway,sitting):
    w=CAST[n]
    if w.child>=10:
        return short_coat(q,n,side,back,sway,sitting)
    c,t=w.tunic,w.trim
    k=w.width
    b=(10 if side else 13)+k
    girl=w.woman
    end=72+min(3,w.long) if sitting else 74+w.long-w.child//5
    flare=2 if side else (5 if girl else 1)
    r=b+flare
    s=2 if side else 0
    # Tunic and pleated skirt, rose-gold piping at the lower edge.
    q.poly(c[1],-b,38,0,37,b,38,b+1,45,b-2,60,r+sway,end-1,4+s,end+1,-2,end-2,
           -4,end+1,-r+sway,end-1,-b+2,60,-b-1,44,rim=INK)
    q.poly(c[2],-b,40,-1,39,b-3,40,b-3,48,b-5,62,r+sway-3,end-3,4,end-2,
           1,end-4,-3,end-1,-r+sway+2,end-3,-b+3,60)
    q.poly(c[3],-b,41,-b+3,40,-b+4,56,-b+2,64,-b+5,68,-r+sway+3,end-3,-r+sway+1,end-3,-b+1,60)
    q.line(c[4],-b+1,42,-b+2,51,-b+2,54)
    q.line(c[3],b-5,46,b-8,54,b-11,57)
    q.line(c[1],-3,66,-3,end-4,0,end-3,0,68)
    q.line(c[4],-r+2+sway,end-3,-4,end-1,-2,end-2)
    q.line(c[3],1,end-2,4,end-1,r-2+sway,end-3)
    if girl or w.long>=8:
        q.poly(t[2],-b+5,64,-2,65,6,end-3,0,end-1,-b+3,end-4,rim=c[1])
        q.line(t[4],-b+6,67,-b+5,end-6,0,end-3)
        q.line(c[3],7,67,r-4,end-5)
        for i in range(2):
            x,y=-4+i*3,end-9+i*2
            q.dot(t[5],x,y,x+1,y-1,x+1,y+1,x+2,y)
    if w.long<8:
        q.line(INK,s-2,66,s-2,end-4,s-3,end)
        q.line(c[4],s+1,67,s+1,end-5)
    if not back:
        # Short light lapel over the right chest and the long crossing collar.
        t0=5 if side else 0
        q.poly('bb7655',t0-6,38,t0+5,38,t0+3,45,t0-1,49,t0-6,45,rim=INK)
        q.line(w.skin==3 and 'ffe1b7' or FOAM,t0-6,41,t0-1,48,w=4)
        q.poly(INK,t0+3,38,t0+8,39,t0+6,45,t0-7,61,t0-13,60)
        q.poly(FOAM,t0+4,39,t0+7,40,t0+5,45,t0-7,59,t0-11,59)
        q.line(LIGHT,t0+6,41,t0+2,47,t0-8,58)
        q.line(t[3],t0+7,44,t0+3,50,t0-5,59)
        q.line(c[3],t0+8,44,t0+5,50,t0,56)
        if n in (31,32,33,43,46,47,14):
            # Apron with two studs, folded pocket and ties.
            a=q.move(4 if side else 0)
            col=LEATHER if n!=14 else WHEAT
            a.line(col[1],-8,40,-6,52,4,52,8,40,w=3)
            a.line(col[4],-8,42,-6,50)
            a.poly(col[2],-8,49,6,49,9,72,0,75,-11,73,rim=INK)
            a.line(col[3],-6,51,5,51,7,70,-8,72,w=2)
            a.line(col[4],-7,52,-9,70)
            a.box(col[3],-5,64,4,70,col[1])
            a.line(col[4],-4,65,2,65)
            a.dot(GOLD,-6,51,4,51,-4,66,2,66)
        if n in (21,24,35):
            q.line(INK,-b+1,41,b-1,60,w=5)
            q.line('773a34',-b+1,41,b-1,60,w=3)
            q.line('df9f5c',-b+1,40,b-1,59)
    else:
        q.line(FOAM,-6,41,6,41,w=2)
        q.line(c[3],-5,44,-4,53,-6,59,w=2)
        q.line(c[1],3,45,6,53,6,57,w=2)
        if w.woman:
            q.line(t[3],-4,65,-2,70,-6,77,w=3)
            q.line(t[4],1,65,5,72,3,79,w=2)
    leather=('522d2f','683823','be7040','ffe1aa')
    q.box(t[1] if girl else leather[1],-b+1,59,b-1,66,INK)
    q.line(t[4] if girl else leather[2],-b+2,60,b-2,60)
    if not back:
        x=b-3 if side else 0
        q.box(GOLD,x-4,60,x+3,64,BRASS)
        q.box(INK,x-3,61,x+2,63)
        q.line(GOLD,x,62,x+3,62)
        q.line(LIGHT,x-2,60,x+1,60)
        if not girl and n not in (31,32,33,43,46,47,14):
            a=q.move(-b+3)
            a.poly(leather[1],-6,62,4,62,5,70,2,73,-4,72,-6,69,rim=INK)
            a.line(leather[2],-5,64,0,66,4,64)
            a.line(leather[2],-5,65,-5,69)
            a.dot(GOLD,-1,66,0,66,-1,67,0,67)
        elif girl:
            q.line(t[3],x+1,65,x+4,69,x+3,75,w=3)
            q.line(t[4],x,65,x+3,69,x+2,76)
            q.oval(GOLD,x,68,x+4,72,INK)
            q.dot(MINT,x+2,70)

def cargo(q,n,side,back):
    if n in (10,12):
        d=q.move(-13 if side else 2,0)
        width=7 if side else 13
        d.poly('824733',-width-1,40,width+1,40,width-1,64,0,67,-width+1,64,rim=INK)
        for j in range(6):
            y=43+j*4
            d.line('b56737',-width+1,y,width-1,y,w=3)
            for x in range(2-width+j%2,width-2,4):
                d.line('da9649',x,y-1,x+1,y)
        d.line(GOLD,-width,41,width,41)
        if n==10:
            for i in range(-6,7,3):
                d.line(OLIVE[1],i//2,40,i,33-abs(i)%3,w=3)
                d.line(MALACHITE[4],i//2,40,i,34-abs(i)%3)
        else:
            d.box(TEAL[2],-width-2,33,width+2,41,EDGE)
            d.line(TEAL[4],-width,35,width,35)
            d.line(GOLD,-width+4,34,-width+4,40)
    if n in (21,24):
        d=q.move(-14 if side else -18,0)
        d.line(INK,-7,31,9,73,w=8)
        d.line(TEAL[2] if n==21 else LEATHER[3],-7,31,9,73,w=5)
        d.line(TEAL[4] if n==21 else LEATHER[4],-8,31,8,73)
        for i in range(4):
            d.line(GOLD,-10+2*i,34+5*i,-4+2*i,32+5*i)
        if n==21:
            d.line(EDGE,-9,47,5,41,w=5)
            d.line(GOLD,-9,47,5,41,w=3)
            d.line(LIGHT,-9,46,5,40)
            d.oval(GOLD,-10,26,-4,32,INK)
            d.dot(MINT,-8,28,-7,28)
        else:
            d.line(INK,-12,32,-2,28,w=9)
            d.line(RED,-12,32,-2,28,w=6)
            d.line(GOLD,-12,35,-1,31,w=2)
            d.line('fff0be',-8,49,-1,46,w=3)

class Grip(town.Tool):
    """Recalculate every prop vertex in the forearm's local frame."""
    def __init__(self,q,angle,scale=1.6):
        super().__init__(q,False)
        self.s=scale
        self.u,self.v=cos(angle),sin(angle)
    def pts(self,p):
        r=[]
        for x,y in zip(p[::2],p[1::2]):
            x-=.8
            y-=16
            r.extend((self.s*(x*self.u-y*self.v),self.s*(y*self.u+x*self.v)))
        return r
    def round(self,col,x,y,r,b,rim=INK):
        u,v=self.pts(((x+r)/2,(y+b)/2))
        a,d=(r-x)*self.s/2,(b-y)*self.s/2
        self.d.oval(col,u-a,v-d,u+a,v+d,rim)

def tool(q,n,a):
    name=CAST[n].accessory
    if 25<=n<49:
        Grip(q,a,1.6 if name not in ('pipa','umbrella') else 1.76).draw(name,CAST[n].tunic,CAST[n].trim)
    elif name=='spool':
        q.poly(TEAL[2],-4,-4,-7,-12,-4,-14,6,-12,11,-5,8,2,0,2,rim=EDGE)
        q.line(TEAL[4],-6,-10,5,-9,8,-2,w=2)
        q.line(LIGHT,-3,-13,-1,-3)
        q.line(IVORY[4],-2,-14,1,-4,7,-3)
        q.dot(GOLD,2,-7,3,-7)
    elif name=='cake':
        q.oval('cf8749',-7,-11,9,1,INK)
        q.oval(GOLD,-5,-10,7,-1,BRASS)
        q.line(LIGHT,-3,-8,1,-9,4,-8)
        q.dot('aa5332',-2,-5,2,-6,4,-4)
    elif name in ('cord','book'):
        Grip(q,a).draw('rope' if name=='cord' else name,TEAL,RUST)
    elif name=='staff':
        p=Grip(q,a,1.9)
        p.stroke(INK,0,-6,1,31,w=4)
        p.stroke(LEATHER[3],0,-6,1,31,w=3)
        p.stroke(GOLD,-1,-5,0,29)
        p.round(BRASS,-3,-9,3,-3)
        p.round(LIGHT,-2,-8,2,-4)

def hand(d,w,dark,pointing=False):
    s=SKINS[w.skin]
    if w.child>=10:
        d.oval(s[2],-3,-3,3,3,INK)
        d.line(s[3],-2,-1,2,-1,w=2)
        d.dot(s[4],-1,-2,0,-2)
        if pointing:d.line(s[3],2,-1,5,-1,w=2)
        return
    d.poly(s[2],-4,-3,2,-4,4,-2,4,3,2,4,-3,4,-4,2,rim=INK)
    d.line(s[3],-3,-1,3,-1,w=3)
    d.line(s[4],-2,-2,1,-2)
    d.line(s[1],-3,2,1,2)
    if dark:d.line(s[1],-2,1,3,1)
    if pointing:
        d.box(s[3],2,-3,7,0,EDGE)
        d.line(s[4],2,-2,6,-2)

def sleeve(q,n,side,back,sign,phase,slot,far=False):
    w=CAST[n]
    c,t,f=w.tunic,w.trim,SKINS[w.skin]
    left=sign<0
    small=w.child>=10
    shoulder=0 if side else sign*(12+w.width)
    h=shoulder
    x=h+sign*2
    y=57 if small else 64
    gesture=slot in (10,11) and not left
    speak=slot in (12,13) and not left
    work=14<=slot<18
    sit=slot>=18
    has_prop=left and w.accessory not in ('','sword','letter','satchel','chime')
    a=0.
    if 2<=slot<10:
        if side:
            x=round(phase*sign*1.21)
            y-=abs(x)//3
        else:
            x+=sign*abs(phase)//7
            y+=round(phase*sign*.40)
    if has_prop:
        x=(-7 if side else -19-w.width)+phase//4
        y-=4
        a=-.18 if side else -.08
    if gesture:
        x=(23 if side else 28)-3*(slot%2)-(4 if small else 0)
        y=31+4*(slot%2)
    elif speak:
        x=18+slot%2*3
        y=55-slot%2*6
    elif work:
        j=slot-14
        a=(-.25,-.14,.27,.14)[j]
        if has_prop:
            x=(6,13,16,10)[j] if side else (-18,-22,-16,-16)[j]
            y=(54,43,57,60)[j]
        else:
            x=(14,16,18,14)[j] if side else sign*(8,6,5,7)[j]
            y=(56,53,57,59)[j]+int(left)
    elif sit:
        x=11 if side else sign*7
        y=58+slot%2
        if has_prop:
            x=1 if side else -18
            y=59
    if not side and back:
        if has_prop:x=-19
        if speak:x=sign*18
    if sit and has_prop and w.accessory=='staff':
        # The staff is braced on the ground through the seated blink.
        y-=1+int(side)+slot%2-int(back)
    if side and left and not has_prop and slot in (10,11,12,13):
        x,y=-3,57 if small else 64
    ex=round(h*.45+x*.55)
    ey=round((43+y)*.5)+(6 if y<55 else 0)
    if gesture:ex,ey=x-4,46 if small else 49
    if has_prop and side and work:ex-=6
    dark=far or (not left and not side)
    mid=c[1 if dark else 2]
    hi=c[2 if dark else 3]
    d=q.move(0,-1 if back else 0)
    # A sloped shoulder rolls into the sleeve. A worker's rolled cuff
    # exposes the forearm. A long robe continues down to the wrist.
    size=4 if small else 5 if w.woman or w.face in ('elder','youth') else 6
    long=w.woman or small or w.long>=4 or w.face=='elder'
    sy=44 if long else 43
    d.line(INK,ex,ey,x,y,w=size*2)
    d.line(f[1] if dark else f[2],ex,ey,x,y,w=size*2-2)
    d.line(INK,h,sy,ex,ey,w=size*2+1)
    d.oval(mid,h-size,sy-size,h+size,sy+size,INK)
    d.line(mid,h,sy,ex,ey,w=size*2-1)
    d.oval(mid,ex-size,ey-size,ex+size,ey+size,INK)
    d.line(mid,h,sy,ex,ey,w=size*2-2)
    d.line(hi,h-size+2,sy,h-size+2,sy+2,ex-size+2,ey,w=2)
    d.line(c[4],h-size+2,sy-2,h-2,sy-size+2,h,sy-size+2)
    cx,cy=ex,ey
    dx,dy=x-ex,y-ey
    if (long or gesture) and abs(dx)+abs(dy)>4:
        cover=.58 if long else .38
        cx,cy=round(ex+cover*dx),round(ey+cover*dy)
        d.line(INK,ex,ey,cx,cy,w=size*2+2)
        d.line(mid,ex,ey,cx,cy,w=size*2)
        d.line(hi,ex-size+2,ey,cx-size+2,cy)
    # Orient the wrapped cuff across the forearm.
    if abs(dx)>abs(dy):
        cuff=(cx,cy-size,cx,cy+size)
    else:
        cuff=(cx-size,cy,cx+size,cy)
    d.line(INK,*cuff,w=5)
    d.line(t[3] if long else FOAM,*cuff,w=3)
    d.line(FOAM if long else t[4],*cuff)
    if gesture:
        # Open palm above the wrist in both waving frames.
        palm=d.move(x,y)
        for i in range(3):
            fx=-2+2*i
            fy=-6-i%2
            palm.line(INK,fx,-1,fx,fy,w=3)
            palm.line(f[3],fx,-1,fx,fy+1)
        palm.line(INK,-2,1,-5,-2,w=3)
        palm.line(f[3],-2,1,-5,-2)
    if has_prop:tool(d.move(x,y),n,a)
    hand(d.move(x,y),w,dark,(speak and side and not has_prop))

def cell(n,facing,slot):
    w=CAST[n]
    img=Image.new('RGBA',(80,112))
    side=facing==1
    back=facing==2
    walk=2<=slot<10
    sit=slot>=18
    work=14<=slot<18
    k=slot-2 if walk else 0
    phase=SWING[k] if walk else 0
    bounce=BOB[k] if walk else 1 if slot in (1,13,19) else 0
    if work:bounce=(0,-2,2,1)[slot-14]
    y0=min(17,w.child+12) if sit else w.child
    floor=Draw(img,40,8)
    body=floor.move(0,y0+bounce)
    lean=([2,0,4,3][slot-14] if side else (1,-1,-1,1)[slot-14]) if work else 0
    if side and w.face=='elder':lean+=2
    neck=body.move(lean,2 if work and slot>15 else 0)
    if not back:cargo(body,n,side,back)
    tresses(neck,w,side,back,phase//5)
    if side:sleeve(body,n,side,back,1,phase,slot,True)
    if sit:
        # Low stool under the pelvis. Use the same foot-plane as the walk.
        floor.box('694235',-12,80,9,97,INK)
        floor.box('87573b',-16,78,13,82,INK)
        floor.line('d9a459',-14,79,11,79)
    for sign in ((1,-1) if phase>0 else (-1,1)):
        index=(k+(4 if sign<0 else 0))%8
        x=(phase*sign if walk else (-3 if sign<0 else 3)) if side else 6*sign
        heel=98-(min(LIFT[index],max(4,10-w.child//3)) if walk else 0)
        if sit:
            x=sign*9 if not side else 9+sign*4
            heel=97 if sign==1 else 98
        leg(floor,side,back,sign,heel,(x,67+y0//2+bounce),w,sit)
    coat(body,n,side,back,phase//5,sit)
    if back:cargo(body,n,side,back)
    if not side:sleeve(body,n,side,back,1,phase,slot)
    sleeve(body,n,side,back,-1,phase,slot)
    head(neck,n,side,back,slot in (1,19),slot==13,phase//5)
    return img


def housefolk2d():
    # The overworld uses its own short 48 px protagonists. Reuse those
    # very same native brushes, with the interior wardrobe, at map scale.
    out=Image.new('RGBA',(20*48,42*48))
    for n in range(49,91):
        w=CAST[n]
        k=(11 if w.style=='lenses' else 3 if w.style in ('pearl','chignon') else 13) if w.woman else (
            12 if w.beard=='chin' else 14 if w.beard else 6 if w.style in ('bun','tail') else 9)
        skin=town.SKIN if w.skin in (0,3) else town.TAN
        with town.colors(k,LOCKS[w.hair],w.tunic,w.trim,skin):
            for i in range(20):
                img=Image.new('RGBA',(48,48))
                town.field.sprite(Draw(img),i,k)
                dx=int(i//4==1)
                y=int(i>=16 or i%4 in (0,2))+5*int(i==17)
                q=Draw(img,23+dx,y,dx==1)
                t=w.trim
                if w.style in ('wrap','band'):
                    q.line(INK,-9,10,-5,8,2,7,8,10,w=4)
                    q.line(t[3],-9,10,-5,8,2,7,8,10,w=2)
                    q.line(t[5],-7,9,-5,8,1,7)
                    q.line(INK,-8,10,-13,9,-14,14,w=3)
                    q.line(t[4],-8,10,-13,9,-14,14)
                elif w.woman and w.style in ('pearl','chignon','braid'):
                    q.oval(t[3],-11,6,-6,11,INK)
                    q.dot(LIGHT,-9,7,-8,8,-9,9)
                    q.line(GOLD,-10,11,-10,14)
                    q.dot(MINT,-10,15)
                out.alpha_composite(img,(48*i,48*(n-49)))
    return out

def publish(img,name):
    from io import BytesIO
    buf=BytesIO()
    img.save(buf,'PNG',compress_level=7)
    (DEST/name).write_bytes(buf.getvalue())

def build():
    for page in range(6):
        atlas=Image.new('RGBA',(30*80,28*112))
        for row,n in enumerate(IDS[14*page:14*page+14]):
            for facing in range(3):
                for slot in range(20):
                    frame=cell(n,facing,slot)
                    l,t,r,b=frame.getbbox()
                    assert 0<l<r<80 and 0<t<b<112,(n,facing,slot,l,t,r,b)
                    assert b==107,(n,facing,slot,b)
                    index=row*60+facing*20+slot
                    atlas.alpha_composite(frame,(index%30*80,index//30*112))
        publish(atlas,f'folk_{page}.png')
    publish(housefolk2d(),'housefolk.png')

if __name__=='__main__':
    build()

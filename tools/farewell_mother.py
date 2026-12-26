"""Pixel drawings for the first farewell. Rebuild with Python + Pillow.

Tiles are read across each row. Feet stay on y=70 throughout, including
the sit/stand transition. Extra space on the right is for the reach.
"""
from pathlib import Path
from math import hypot
from PIL import Image, ImageDraw

ART = Path(__file__).resolve().parents[1] / 'farewell' / 'art'

INK = '#241B2B'
HAIR, WAVE, GLOSS = '#33273A', '#564055', '#906067'
SHADE, TAN, SKIN, SUN = '#A35245', '#E78C5F', '#FFBA7E', '#FFE0A6'
WINE, ROSE, PETAL, DAWN = '#5D314B', '#9B4658', '#CB6B63', '#E79275'
TEA, GOLD, STRAW, IVORY = '#6D3742', '#DB974F', '#F7C577', '#FFDEA4'
BONE, LINEN, WHEAT, SAND = '#FFF0C4', '#EDBA7C', '#C28968', '#8D574F'
PINE, MOSS, LEAF, JADE = '#253946', '#2E575D', '#50908A', '#A9DCC1'
NAVY, DEEP, BLUE, SKY = '#172D57', '#244B8D', '#3178C1', '#72C1EF'
BARK, WOOD, OAK, RIM = '#4C2930', '#824337', '#B96134', '#DD9145'


class Pixels:
    """Everything is plotted directly on the native grid with hard edges."""
    def __init__(self, w, h):
        self.image = Image.new('RGBA', (w, h))
        self.pen = ImageDraw.Draw(self.image)
        self.origin()

    def origin(self, x=0, y=0):
        self.x, self.y = x, y

    def points(self, xy):
        return [(round(x + self.x), round(y + self.y))
                for x, y in zip(xy[::2], xy[1::2])]

    def fill(self, color, *xy, edge=None):
        self.pen.polygon(self.points(xy), fill=color, outline=edge)

    def line(self, color, *xy):
        self.pen.line(self.points(xy), fill=color)

    def dot(self, color, x, y):
        self.pen.point((round(x + self.x), round(y + self.y)), fill=color)

    def box(self, color, x, y, w=1, h=1):
        self.pen.rectangle(self.points((x, y, x+w-1, y+h-1)), fill=color)


def hairpin(p):
    # A small gardenia tucked through a low knot. The pin turns down
    # to the left and the three jade beads hang independently.
    p.fill(HAIR, 28,13, 28,9, 31,6, 36,6, 39,9, 39,15, 36,18,
           31,18, 28,15, edge=INK)
    p.line(WAVE, 29,11, 31,8, 34,7, 36,8)
    p.line(GLOSS, 30,11, 31,9, 33,8)
    p.line(INK, 29,13, 34,15, 36,14)
    p.line(INK, 28,16, 39,9, 40,10)
    p.line(GOLD, 29,15, 39,9)
    p.line(STRAW, 29,15, 32,13)
    p.line(MOSS, 32,13, 31,17, 28,19)
    p.line(JADE, 32,13, 31,17, 30,17)
    p.line(LEAF, 33,13, 32,18, 34,20)
    p.line(LEAF, 35,10, 35,7)
    p.line(JADE, 35,10, 36,8)
    p.box(GOLD, 31,10, 5,3)
    p.box(IVORY, 32,9, 3,5)
    p.box(BONE, 31,11, 5,1)
    p.box(BONE, 32,9, 2,2)
    p.dot(OAK, 33,11)
    p.dot(GOLD, 34,12)


def portrait(p, x, y, look_down, blink, speaking):
    p.origin(x, y)
    # Low gathered hair with a swept part. Face is turned to screen right.
    p.fill(HAIR, 33,20, 33,13, 35,9, 40,5, 47,4, 52,5, 57,9,
           59,13, 59,20, 56,26, 51,30, 42,31, 37,28, 34,25, edge=INK)
    p.line(WAVE, 34,15, 36,11, 40,8, 45,6, 49,6)
    p.line(GLOSS, 37,11, 41,8, 45,7)
    p.line(WAVE, 48,7, 53,8, 56,11)
    p.line(WAVE, 34,18, 38,13, 47,10)
    p.line(GLOSS, 39,13, 42,12)
    p.line(INK, 34,22, 38,25, 40,25)
    hairpin(p)
    p.fill(TAN, 41,20, 49,14, 55,13, 58,16, 58,22, 59,24,
           58,25, 57,28, 53,31, 48,31, 44,29, 41,25, edge=INK)
    p.fill(SKIN, 43,21, 51,16, 55,15, 57,17, 57,22, 58,24,
           56,27, 53,30, 48,30, 45,27, 43,24)
    p.fill(SUN, 45,21, 51,17, 56,17, 56,19, 55,24, 56,26,
           52,29, 49,29, 47,26)
    p.line(HAIR, 38,20, 45,17, 51,12, 55,12)
    p.line(INK, 39,21, 46,18, 52,13, 54,12, 58,16)
    p.line(WAVE, 37,18, 44,15, 50,10)
    p.line(GLOSS, 40,17, 43,16)
    p.line(INK, 42,19, 43,24, 44,25)
    p.line(HAIR, 45,19, 44,22)
    p.fill(TAN, 42,23, 40,21, 38,22, 38,24, 40,26, 42,26, edge=INK)
    p.line(SKIN, 39,23, 40,22, 41,23)
    p.dot(SUN, 40,25)
    p.line(GOLD, 40,26, 40,28)
    p.dot(BONE, 40,27)
    p.dot(MOSS, 40,29)

    dy = int(look_down)
    p.line(TEA, 46,20+dy, 48,19+dy, 50,19+dy)
    p.line(TEA, 53,19+dy, 55,19+dy, 56,20+dy)
    for a, width in [(47,3), (54,2)]:
        if blink:
            p.line(INK, a-1,22+dy, a,23+dy, a+width-1,23+dy)
        else:
            p.line(INK, a-1,21+dy, a,22+dy, a+width-1,22+dy)
            p.box(INK, a,22+dy, width,3)
            p.dot(BONE, a,22+dy)
            p.dot(SHADE, a+width-1,24+dy)
    p.line(TAN, 45,25+dy, 47,26+dy, 48,26+dy)
    p.dot(TAN, 56,26+dy)
    p.dot(TAN, 52,25+dy)
    p.line(SHADE, 50,27+dy, 51,28+dy, 53,28+dy, 54,27+dy)
    if speaking:
        p.box(TEA, 51,27+dy, 3,2)
        p.dot(PETAL, 52,28+dy)
    p.origin()


def slipper(p, x, y):
    p.origin(x,y)
    p.fill(HAIR, -4,-6, 2,-6, 3,-4, 7,-3, 8,-1, 7,0,
           -4,0, edge=INK)
    p.line(WHEAT, -3,-1, 6,-1, 7,-2)
    p.line(WAVE, 1,-4, 2,-3, 5,-3)
    p.dot(PETAL, 3,-3)
    p.dot(STRAW, 4,-3)
    p.origin()


def skirt(p, x, y, sit):
    """Bend knees and turn the apron onto the lap as she settles."""
    deep = round(8*sit)
    left = 37+x
    right = 57+x
    waist = 43+y
    knee = 53+round(sit*4)
    slipper(p, 55+deep,68)
    slipper(p, 43+deep,69)
    p.fill(PINE, left+3,waist-2, right-2,waist-2,
           59+deep,knee, 61+deep,64, 53+deep,65, 46+deep,64,
           35+deep,65, left-1,knee, edge=INK)
    p.fill(MOSS, left+4,waist, 53+x,waist, 51+deep,61,
           38+deep,63, left+1,knee)
    p.fill(LEAF, left+6,waist, 44+deep,60, 40+deep,61)
    p.line(LEAF, right,waist+2, 58+deep,knee, 59+deep,61)
    p.line(PINE, left+8,waist+1, 43+deep,61)
    p.line(MOSS, 54+deep,knee+1, 56+deep,62)
    p.line(LEAF, 37+deep,63, 45+deep,62, 50+deep,63, 58+deep,62)
    p.line(GOLD, 38+deep,62, 40+deep,62)
    end = 60+round(2*sit)
    p.fill(WHEAT, left+7,waist-1, right-1,waist-1, 59+deep,knee,
           58+deep,end-1, 52+deep,end+1, 42+deep,end, 43+deep,knee,
           edge=TEA)
    p.fill(LINEN, left+8,waist+1, right-3,waist+1, 57+deep,knee,
           56+deep,end-2, 51+deep,end, 45+deep,end-1, 46+deep,knee)
    p.line(IVORY, left+10,waist+1, 49+deep,knee, 48+deep,end-4)
    p.line(WHEAT, right-5,waist, 54+deep,knee, 55+deep,end-3)
    p.line(SAND, 44+deep,end-2, 52+deep,end-1, 57+deep,end-3)
    p.line(BONE, 45+deep,end-3, 51+deep,end-2)
    # Tiny stitched plum sprig on the apron corner.
    p.line(MOSS, 55+deep,end-4, 52+deep,end-6, 51+deep,end-6)
    p.dot(ROSE, 51+deep,end-7)
    p.dot(ROSE, 52+deep,end-7)
    p.dot(MOSS, 54+deep,end-6)


def jacket(p, x, y):
    p.origin(x,y)
    p.fill(WINE, 36,35, 40,31, 46,29, 53,29, 57,34, 57,43, 60,49,
           53,48, 49,46, 44,48, 36,49, 38,43, edge=INK)
    p.fill(ROSE, 38,36, 43,31, 52,30, 56,35, 55,43, 57,47,
           50,45, 47,45, 40,47)
    p.fill(PETAL, 38,35, 43,32, 48,33, 45,38, 39,37)
    p.line(PETAL, 54,38, 54,40, 56,42)
    p.fill(TAN, 44,28, 53,29, 52,35, 49,37, 44,33, edge=TEA)
    p.fill(LINEN, 53,31, 55,33, 48,41, 45,39, edge=TEA)
    p.line(BONE, 53,32, 48,38)
    p.fill(IVORY, 44,30, 50,35, 52,37, 46,43, 43,43, 49,37,
           41,32, edge=TEA)
    p.line(BONE, 43,31, 50,37, 45,42)
    p.line(PINE, 41,33, 47,38, 43,42)
    p.line(LEAF, 41,34, 46,38)
    p.line(GOLD, 54,36, 55,36)
    p.dot(BONE, 54,36)
    p.fill(PINE, 37,41, 45,42, 57,41, 57,45, 47,46, 37,45, edge=INK)
    p.line(LEAF, 38,42, 47,43, 56,42)
    p.line(JADE, 48,43, 52,43)
    p.line(MOSS, 46,44, 56,43)
    p.line(GOLD, 40,43, 43,43, 43,45, 40,45)
    p.line(LEAF, 41,45, 39,50, 38,52)
    p.line(JADE, 42,45, 40,51)
    p.dot(STRAW, 39,52)
    p.origin()

def arm(p, sx, sy, ex, ey, hx, hy, far=False, pinch=False):
    """One flared sleeve between shoulder, elbow, wrist and palm."""
    mid, light = (WINE,ROSE) if far else (ROSE,PETAL)
    # Rotate cuff so the ivory edge stays perpendicular to the arm.
    dx, dy = hx-ex, hy-ey
    length = max(hypot(dx,dy), .01)
    vx, vy = dx/length, dy/length

    def at(back, across):
        return hx-back*vx-across*vy, hy-back*vy+across*vx

    lift = abs(ey-sy) < 5
    p.fill(mid, sx-3,sy-1, sx,sy-3, sx+4,sy-3, ex+4,ey-4, ex+4,ey+5,
           ex-2,ey+6, ex-5,ey+3, edge=INK)
    if lift:
        p.line(light, sx-2,sy-1, sx,sy-2, sx+4,sy-2, ex-4,ey-3)
        p.line(DAWN, sx+1,sy-2, sx+3,sy-2)
        p.line(light, sx,sy+2, sx+3,sy+1, sx+6,sy+1)
        p.line(WINE,sx+1,sy+4,ex-6,ey+3)
        p.line(INK,sx-3,sy-1,sx-3,sy+2,sx,sy+5,ex-1,ey+6)
        p.line(WINE,sx-2,sy+1,sx,sy+4,ex-1,ey+5)
    else:
        p.line(light, sx-2,sy-1, sx,sy-2, sx+3,sy)
        p.line(WINE, sx-3,sy+2, ex-4,ey+3, ex-1,ey+5)
    p.fill(mid, ex-3,ey-2, ex+1,ey-4, *at(5,-4), *at(4,5), ex+1,ey+6,
           ex-3,ey+4)
    p.line(INK, ex-4,ey+3, ex-2,ey+6, ex+1,ey+6, *at(4,5), *at(5,-4),
           ex+1,ey-4)
    p.line(light, ex-2,ey-2, ex+1,ey-3, *at(7,-3))
    p.line(WINE, ex-3,ey+3, ex,ey+5, *at(6,4))
    p.line(WINE, ex-3,ey+1, ex,ey, ex+2,ey-1)
    p.line(light, ex-2,ey+2, ex+1,ey+1)
    if not far:
        p.line(DAWN, *at(9,-2), *at(7,-2))
    p.fill(TAN, *at(5,-2), *at(1,-2), hx+1,hy-2,
           hx+3,hy-1, hx+3,hy+1, hx+1,hy+2, *at(5,2), edge=INK)
    p.line(SKIN, *at(3,0), hx+2,hy)
    p.line(SUN, hx-1,hy-1, hx+1,hy-1)
    p.dot(SHADE, hx+2,hy+1)
    if pinch:
        p.line(INK, hx,hy-2, hx+3,hy-3, hx+4,hy-2)
        p.line(SUN, hx,hy-1, hx+3,hy-2)
        p.dot(TAN, hx+3,hy+1)
    p.fill(TEA, *at(8,-4), *at(3,-4), *at(3,4), *at(8,5), edge=INK)
    p.line(GOLD, *at(7,-3), *at(7,4))
    p.fill(WHEAT, *at(5,-3), *at(4,-3), *at(4,3), *at(5,4))
    p.line(IVORY, *at(5,-3), *at(5,2))
    p.line(BONE, *at(4,-3), *at(4,-1))


def blue_fold(p, x, y):
    p.origin(x,y)
    p.fill(DEEP, 1,4, 10,1, 14,3, 13,7, 14,10, 13,14, 8,12,
           5,14, 4,10, 2,10, edge=NAVY)
    p.fill(BLUE, 2,4, 10,2, 13,3, 8,5, 9,11, 5,12, 5,8, 3,9)
    p.line(SKY, 3,4, 10,2, 12,3)
    p.line(NAVY, 5,8, 6,6, 11,4, 9,6, 10,10)
    p.line(SKY, 6,7, 7,11)
    p.line(BLUE, 10,6, 11,10, 13,12)
    for x0,y0 in ((4,5),(6,5),(8,4),(10,3),(6,10),(12,11)):
        p.dot(BONE,x0,y0)
    p.origin()


# Body offsets, head dips, and hand-guided poses. Arm co-ordinates are
# absolute in the 96x72 tile to keep fingertips steady against the strap.
POSES = [
    # torso x/y, head dx/dy, far hand, near elbow, near hand
    # Seated: raise a needle, pull thread tight, lower onto the fold.
    (-3,12, 2,2, 59,51, 42,56, 54,51),
    (-3,12, 2,2, 59,51, 42,56, 55,51),
    (-3,12, 2,2, 59,51, 42,55, 54,49),
    (-3,12, 2,1, 59,51, 41,54, 51,47),
    (-3,12, 2,1, 59,51, 40,54, 48,46),
    (-3,12, 2,1, 59,51, 38,53, 46,45),
    (-3,12, 2,1, 59,51, 40,54, 49,46),
    (-3,12, 2,2, 59,51, 42,55, 53,48),
    # Gather the fold and rock forward off the stool.
    (-3,12, 2,2, 59,51, 42,56, 54,51),
    (-2,12, 3,1, 59,50, 42,56, 54,52),
    ( 0,11, 4,1, 60,48, 43,56, 55,52),
    ( 2, 9, 4,1, 61,46, 44,54, 55,51),
    ( 2, 5, 3,0, 61,43, 43,50, 54,48),
    ( 1, 2, 2,0, 60,41, 42,47, 53,46),
    ( 0, 0, 1,0, 59,40, 41,46, 52,44),
    ( 0, 0, 0,0, 58,40, 40,46, 51,44),
]
for dy in (0,0,0,0,-1,-1,-1,0):
    POSES.append((0,dy,0,0, 58,40+dy, 40,46+dy, 51,44+dy))
POSES.extend([
    # Reach past the fold, catch the shoulder pad and press the loose end.
    (0,0,0,0, 58,40, 40,46, 51,44),
    (0,0,1,0, 58,40, 44,45, 55,41),
    (1,0,1,0, 58,41, 48,44, 60,38),
    (1,0,2,0, 59,42, 52,42, 66,34),
    (2,0,2,0, 60,43, 56,39, 71,30),
    (3,0,2,0, 61,43, 59,35, 76,27),
    (3,0,2,1, 61,43, 59,34, 78,26),
    (3,0,2,1, 61,43, 59,36, 77,28),
    # Bring the indigo scrap across. Tuck it under the rim.
    (3,0,2,1, 61,43, 59,36, 77,28),
    (2,0,2,1, 62,42, 54,40, 69,35),
    (2,0,1,1, 63,40, 50,45, 61,40),
    (2,0,1,1, 62,40, 51,44, 63,38),
    (2,0,2,0, 59,43, 54,40, 69,33),
    (3,0,2,0, 59,44, 57,38, 74,31),
    (3,0,2,1, 58,45, 60,37, 78,32),
    (3,0,2,1, 58,45, 60,38, 78,34),
    # Withdraw, a small nod, then rest hands at the waist.
    (3,0,2,1, 58,45, 60,38, 77,34),
    (2,0,2,1, 57,45, 56,40, 72,36),
    (1,0,1,1, 57,45, 50,43, 65,38),
    (0,0,1,2, 56,45, 45,46, 59,42),
    (0,1,1,2, 56,44, 42,47, 54,44),
    (0,0,1,1, 56,44, 40,46, 52,44),
    (0,0,0,0, 56,44, 40,46, 51,44),
    (0,0,0,0, 56,44, 40,46, 51,44),
])


def pose(i, linen=False):
    p = Pixels(96,72)
    x,y,dx,dy,bx,by,ex,ey,hx,hy = POSES[i]
    sit = min(1,max(0, (y-1)/11))
    skirt(p,x,y,sit)
    if i<36 and not (linen and 14<=i<24):
        arm(p,54+x,35+y, 57+x,43+y, bx,by, far=True)
    else:
        arm(p,54+x,35+y, 60+x,46+y, 53+x,44+y, far=True)
    jacket(p,x,y)
    portrait(p,x+dx,y+dy, i<11 or 30<=i<35 or 42<=i<=45,
             i in (1,10,19,34,43,44), i in (13,14,26,31,32,41))
    if linen and i<14:
        # After the last scrap has gone into the pack she picks up
        # a piece of unbleached homespun instead of another blue knot.
        p.origin(bx-5,by-3)
        p.fill(WHEAT, 0,2, 7,0, 10,3, 9,10, 3,9, 1,8, edge=TEA)
        p.fill(IVORY, 1,3, 6,1, 9,3, 6,4, 7,8, 3,7)
        p.line(BONE, 1,3, 6,1, 8,3)
        p.line(SAND, 2,4, 6,3)
        p.dot(SAND, 4,7)
        p.dot(SAND, 6,7)
        p.origin()
    elif linen and i<24:
        # The linen patch is hidden in her apron as she bends down.
        if i in (14,15):
            p.line(TEA, 53,46+y, 56,45+y, 58,46+y)
            p.line(BONE, 54,46+y, 56,46+y)
    elif i<35:
        blue_fold(p,bx-6,by-5)
    elif i<39:
        blue_fold(p,hx-3,hy-6)
    if i<8:
        # A bright thread between her hands swings in an arc on slack.
        p.line(IVORY, hx+2,hy-2, hx+5,hy+1, 57,49, 58,51)
        p.line(BONE, hx+1,hy-2, hx+4,hy-4)
    arm(p,40+x,35+y,ex,ey,hx,hy,pinch=i<8 or 28<=i<=32)
    return p.image


def stool():
    p = Pixels(32,24)
    p.line(BARK, 6,13, 26,13, 26,15, 6,15, 6,13)
    p.line(OAK, 6,14, 26,14)
    for x in [5,23]:
        p.fill(WOOD,x,7, x+4,7, x+4,21, x,21, edge=INK)
        p.line(OAK,x+1,10,x+1,20)
        p.line(BARK,x+2,13,x+2,17)
        p.box(INK,x,22,5)
    p.fill(WOOD,1,4, 6,1, 26,1, 30,3, 30,8, 27,9, 4,9, 1,8,edge=INK)
    p.fill(OAK,2,4, 7,2, 25,2, 29,4, 27,5, 4,5)
    p.line(RIM,2,4, 5,6, 26,6, 29,4)
    p.line(STRAW,5,6, 10,6)
    p.line(WOOD,8,4, 18,3, 22,4)
    p.line(RIM,12,5, 19,4)
    p.line(BARK,10,8, 25,8)
    p.dot(GOLD,6,7)
    p.dot(GOLD,24,7)
    return p.image


def basket():
    p = Pixels(40,32)
    p.fill(BARK,1,15, 6,12, 30,11, 38,14, 38,19,
           33,27, 28,29, 10,29, 5,26, 1,19,edge=INK)
    # Handle woven over a split cane.
    for color,inset in [(INK,0),(OAK,1),(RIM,2)]:
        p.line(color, 4+inset,16, 6+inset,9, 11+inset,4+inset,
               17,2+inset, 23,2+inset, 29-inset,4+inset,
               34-inset,9, 36-inset,17)
    p.line(STRAW, 12,5, 18,3, 22,3)
    for x0 in (12,16,21,25):
        p.line(WOOD, x0,3, x0+1,5)
    p.fill(LEAF,5,16, 8,12, 12,10, 20,11, 27,17, 15,20, edge=INK)
    p.line(JADE,7,15, 12,11, 16,12)
    for x,y,c,d in [(10,9,PETAL,WINE),(19,7,IVORY,SAND),(27,11,LEAF,PINE)]:
        p.box(INK,x,y,7,9)
        p.box(RIM,x+1,y,5,1)
        p.box(d,x+1,y+1,5,7)
        p.box(c,x+2,y+1,3,6)
        p.line(d,x+2,y+5,x+4,y+4)
        p.line(IVORY,x+2,y+2,x+4,y+1)
    p.line(PINE,25,14,31,5)
    p.line(BONE,26,14,32,5)
    p.dot(ROSE,32,6)
    p.line(IVORY,34,9, 30,14)
    p.fill(WOOD,2,17, 9,19, 28,19, 37,16, 34,23, 30,27, 14,28, 6,25,
           edge=BARK)
    for row in range(3):
        y=19+3*row
        for x in range(5+row*2,35-row*2,4):
            top=y+(0 if 10<=x<=27 else -1)
            p.box(OAK,x,top,3,2)
            p.box(RIM if x<27 else OAK,x,top,2,1)
            p.dot(GOLD if x<20 else RIM,x+1,top+1)
    for edge,dy in ((INK,0),(OAK,1),(RIM,2),(BARK,3)):
        p.line(edge,1,15+dy,5,17+dy,15,18+dy,27,18+dy,34,17+dy,38,15+dy)
    p.line(IVORY,4,18,12,19)
    p.line(GOLD,9,26,15,27,25,27)
    # A roll of madder-red cloth, distinct from the blue scrap in her hands.
    p.fill(WINE,21,18, 25,13, 30,13, 33,17, 31,20,
           32,26, 24,25, 23,20, edge=INK)
    p.fill(ROSE,22,18, 26,14, 30,14, 30,16, 27,18, 27,24, 24,24)
    p.line(PETAL,23,17, 26,15, 30,15)
    p.line(PETAL,28,18, 30,17, 29,19, 30,24)
    p.line(GOLD,24,23, 27,23)
    p.dot(IVORY,26,22)
    p.dot(GOLD,30,23)
    p.line(PETAL,13,16,13,20,10,23,8,23,7,21,10,21)
    return p.image


def main():
    ART.mkdir(parents=True, exist_ok=True)
    atlas = Image.new('RGBA',(96*8,72*6))
    assert len(POSES) == 48
    for linen,name in [(False, 'mother.png'), (True, 'mother_linen.png')]:
        for i in range(len(POSES)):
            sprite = pose(i, linen)
            bounds = sprite.getbbox()
            assert 0 < bounds[0] and 0 < bounds[1] and bounds[2] < 96 and bounds[3]==70
            atlas.paste(sprite, (96*(i%8),72*(i//8)))
        atlas.save(ART/name)
    folded = Pixels(16,16)
    blue_fold(folded,0,0)
    folded.image.save(ART/'blue_fold.png')
    stool().save(ART/'stool.png')
    basket().save(ART/'sewing_basket.png')


if __name__ == '__main__':
    main()

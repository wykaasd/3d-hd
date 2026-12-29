"""Qingxi keepsakes. A 12-column sheet of transparent 40px game icons."""
from cast import (Path, Image, Draw, DEST, sys, RED, BERRY, APR, GOLD,
                  HONEY, LIGHT, MINT, PETAL, JADE, PINK, INK, TEA, WOOD)
from math import pi, cos, sin

HUSK='6e3835'
BARK='4c2933'
TERRA='a95234'
WARM='f8b45d'
WAX='ffe095'
CREAM='fff5c1'
PAPER='fff1da'
GLINT='fffcf0'
SHADE='a78070'
CLAY='a74e48'
BRASS='d88641'
BRONZE='854032'
JELLY='451e37'
VERM='f44634'
ROSE='ff9474'
WATER='19536b'
DEEP='18334a'
MOSS='267758'
PALE='bde6d1'
LEAF='529641'
LIME='a8cd51'
PEACOCK='297183'
ORCHID='f2c782'

def basket(d):
    for s in (-1,1):
        q=d if s==1 else d.move(39,0,True)
        q.oval(WOOD,2,10,17,32,INK)
        q.oval(GOLD,4,11,15,31)
        q.oval(TEA,5,12,14,30)
        q.d.ellipse((*(q.pos(6,14) if s==1 else q.pos(12,14)),*(q.pos(12,28) if s==1 else q.pos(6,28))),fill=(0,0,0,0))
        q.line(LIGHT,5,13,3,18,3,22)
    d.poly(TEA,5,11,34,10,32,27,30,34,24,36,14,36,9,34,6,21,rim=INK)
    d.poly(BRASS,7,14,32,12,30,30,23,34,13,33,9,31)
    for j in range(5):
        y=16+j*3
        l=7+j//2
        r=32-j//2
        for x in range(l,r):
            v=y+int(2-2*((x-19)/12)**2)
            k=(x-2*j)%5
            d.dot([TEA,BRASS,WAX,WARM,BRASS][k],x,v)
            d.dot([BRASS,HONEY,GOLD,HONEY,WOOD][k],x,v+1)
            d.dot([TERRA,TEA,TERRA,WOOD,TERRA][k],x,v+2)
    d.line(TEA,9,12,12,32,15,33,25,33,28,31,30,13,w=2)
    d.line(WARM,11,14,13,32,16,33,22,33)
    d.line(GOLD,13,18,14,30)
    d.line(WOOD,26,15,25,31,w=2)
    d.line(HONEY,26,16,25,30)
    d.oval(BRASS,4,5,35,16,INK)
    d.oval(WAX,5,5,34,14)
    d.oval(BARK,6,7,33,13,INK)
    d.oval(TEA,10,9,31,12)
    d.line(LIGHT,8,9,13,7,23,6)
    d.line(GOLD,5,13,10,15,22,16,29,15)
    for x,y in ((8,13),(13,14),(19,15),(26,14),(31,13)):
        d.line(TEA,x,y,x,y+2)
        d.line(WAX,x-1,y,x-1,y+1)
    d.poly(WATER,18,9,24,10,27,12,28,22,24,25,19,23,20,16,16,12,rim=INK)
    d.poly('258ca0',18,11,24,11,26,14,25,23,20,22,21,16)
    d.line(MINT,20,11,24,14,24,19)
    d.line(PALE,20,20,24,21,26,20)
    d.line(WAX,20,21,24,22,26,21)

def blossom(g):
    g.oval(BRASS,-4,-3,4,4,INK)
    for i in range(5):
        a=-pi*.5+i*pi*.4
        def p(t,r):return (cos(t+a)*r,sin(t+a)*r)
        g.poly('f0d8a3',0,0,*p(-.68,5),*p(-.47,7),*p(-.16,9),*p(.37,8),*p(.69,5),rim=HUSK)
        g.poly(GLINT,*p(-.08,2),*p(-.54,5),*p(-.24,8),*p(.23,7),*p(.44,5))
        g.line('f8d582',*p(0,2),*p(.1,5))
    g.oval(WARM,-3,-3,3,3,'ab5630')
    g.oval('fcbc28',-2,-2,2,2)
    g.dot(CREAM,-1,-1,0,-2,1,0,-2,1)
    g.dot(TEA,0,1,2,0)
    g.line(WAX,-4,-1,-5,-1)
    g.line(WAX,3,-3,3,-4)
    g.dot(BRASS,-5,-1,3,-4)

def orchid(g):
    g.line(INK,17,36,22,27,20,18,18,12,w=3)
    g.line(LIME,17,36,22,27,20,18,18,12)
    g.poly(MOSS,19,32,12,30,9,25,4,20,3,17,8,18,15,22,18,27,rim=INK)
    g.poly(LEAF,17,29,12,27,7,20,13,22)
    g.line(LIME,5,18,12,23,17,29)
    g.line('eff690',5,18,8,19)
    g.poly(MOSS,19,32,14,36,7,35,5,36,8,32,14,31,rim=INK)
    g.line(LIME,8,34,14,32,18,32)
    g.poly(MOSS,20,29,25,18,27,11,34,6,31,18,28,22,rim=INK)
    g.poly(LEAF,24,24,28,12,33,7,29,16)
    g.line(LIME,24,23,30,11)
    g.poly(MOSS,20,31,27,25,35,24,33,27,28,31,25,32,rim=INK)
    g.line(LIME,22,30,28,27,33,25)
    g.line(LEAF,25,30,28,29,31,27)
    blossom(g.move(16,12))
    g.line(INK,25,23,30,19,w=2)
    g.oval(ORCHID,28,14,35,21,INK)
    g.oval(GLINT,29,15,34,19)
    g.dot(GOLD,30,16,30,17,29,18)
    g.line(MOSS,28,19,31,20,34,18)

def tassel(g,x,y):
    g.line(JELLY,x,y,x+1,y+3,x-1,y+7,w=3)
    g.line(VERM,x,y,x+1,y+3,x-1,y+7)
    g.poly(BERRY,x-2,y+5,x-4,y+10,x+1,y+11,x+1,y+6,rim=INK)
    g.line(VERM,x-1,y+6,x-2,y+10)
    g.line(APR,x-2,y+7,x-3,y+9)
    g.line(WAX,x-2,y+5,x,y+5)
    g.dot(LIGHT,x,y+2)

def jade(d):
    tassel(d,16,26)
    tassel(d,21,24)
    d.line(BERRY,16,24,16,29,20,33,25,31,23,28,18,32,12,30,13,27,18,31,w=2)
    d.line(APR,17,29,21,32,24,31)
    d.line(VERM,18,31,13,29,14,27)
    # The break in the gold rim and the red cord appear on every depiction of the jade.
    d.arc(INK,5,2,34,30,-24,296,9)
    d.arc(BRASS,6,3,33,29,-24,296,7)
    d.arc(GOLD,6,3,33,28,-24,296,6)
    d.arc(DEEP,7,4,32,28,-24,296,5)
    d.arc('117165',7,4,32,27,-24,296,4)
    d.arc('1bb99a',7,4,32,27,-22,293,2)
    d.arc('77edc4',7,4,32,27,137,271,1)
    d.arc(CREAM,6,3,33,29,161,264)
    d.arc(MINT,9,6,30,25,-10,47)
    d.arc(WAX,12,9,27,23,-12,298)
    d.line(INK,26,3,24,8,23,9)
    d.line(GOLD,25,3,23,8)
    d.line(INK,27,13,33,10)
    d.line(WAX,27,14,33,11)
    d.line(LIGHT,27,9,31,5)
    d.poly(JADE,20,9,24,15,19,22,15,17,rim=INK)
    d.poly(MINT,20,11,21,16,17,18,17,15)
    d.line(GLINT,20,12,18,15)
    d.dot(GLINT,32,5,29,2,35,7,18,19,20,16)
    for x,y in ((13,7),(10,20),(29,21)):
        d.oval(HONEY,x-2,y-2,x+2,y+2,INK)
        d.line(GOLD,x,y-1,x,y+1)
        d.dot(LIGHT,x-1,y)

def bell(d,x,y):
    d.oval(HONEY,x-6,y-6,x+6,y+6,INK)
    d.oval(GOLD,x-5,y-5,x+4,y+4)
    d.oval(WAX,x-4,y-5,x+1,y)
    d.line(CREAM,x-4,y-2,x-2,y-4,x,y-4)
    d.line(BRASS,x-5,y+1,x-1,y+4,x+4,y+3)
    d.line(HUSK,x-5,y-1,x,y+2,x+5,y)
    d.oval(TEA,x-1,y,x+1,y+2)
    d.line(HUSK,x,y+1,x-1,y+5)
    d.dot(LIGHT,x+4,y-2,x-3,y+2)

def ticket(d,child):
    tassel(d,11,27)
    d.poly(TEA,8,25,23,3,31,6,33,12,17,34,7,29,rim=INK)
    d.poly(HONEY,9,25,24,4,31,7,32,10,17,32,9,28,rim=BRONZE)
    d.poly('ffd48a',11,24,24,5,30,8,30,10,16,30,10,27)
    d.line(CREAM,10,25,24,5,29,7)
    d.line(BRASS,16,28,28,12)
    d.line(WAX,16,28,10,25)
    d.line(TEA,17,24,20,22,19,19,23,19)
    d.line(TEA,18,18,21,15,25,15,22,18)
    d.line(TEA,21,14,24,11,26,13)
    d.dot(BARK,23,16,19,22,16,20)
    d.oval(TEA,23,7,27,11,HUSK)
    d.line(BERRY,25,9,30,4,35,8,32,17,w=3)
    d.line(VERM,25,8,30,3,35,7,32,17)
    d.line(APR,28,5,32,4)
    if child:
        d.line(JELLY,34,14,31,19,w=3)
        d.line(VERM,34,14,31,19)
        bell(d,29,23)
    else:
        d.poly(RED,11,23,14,19,20,23,17,27,rim=BERRY)
        d.line(PETAL,15,21,15,24,17,23)
        d.line(GOLD,13,23,17,21,17,25)
        tassel(d,33,15)

def scarf(d):
    d.poly('abbcc0',3,19,15,7,35,11,34,22,37,31,28,35,13,31,4,33,6,23,rim=INK)
    d.poly(PALE,4,19,15,8,34,12,33,22,36,30,26,32,12,28,6,31,8,22)
    d.poly('fff0d2',6,19,15,8,32,12,30,18,33,28,25,30,13,27,7,29,9,23)
    d.poly('fffbed',6,19,16,9,28,12,24,23,31,26,26,28,18,25,12,25,10,27)
    d.line('8cabb6',4,20,14,23,24,26,28,25)
    d.line(PEACOCK,5,18,14,21,25,24,30,23)
    d.line(PEACOCK,7,29,14,28,27,32,35,30)
    d.line(PEACOCK,6,17,15,9,32,12)
    d.line('f4cf98',15,10,29,13)
    d.line(GLINT,12,22,23,25)
    d.line(MOSS,25,23,26,19,29,17)
    d.line(MOSS,26,20,22,18)
    d.line(LEAF,22,20,24,21)
    d.line(RED,19,15,23,18,w=2)
    d.line(BERRY,22,14,20,18)
    d.line(ROSE,19,17,23,15)
    d.dot(GOLD,21,16)
    d.dot(RED,27,14,28,15,27,16,26,15,23,13)

def notice(d):
    d.poly('a27558',7,6,34,6,34,29,31,34,6,34,8,29,rim=INK)
    d.poly(WAX,8,7,32,7,32,28,30,32,7,32,9,29)
    d.poly(PAPER,9,8,30,8,30,21,28,28,9,30)
    d.line(GLINT,10,26,10,10,28,10)
    for y in (7,32):
        d.box(WOOD,3,y-2,36,y+2,INK)
        d.box(GOLD,5,y-1,34,y)
        d.line(CREAM,7,y-1,18,y-1)
        for x in (6,33):d.line(TEA,x,y-2,x,y+2)
    for x,n in ((14,5),(18,7),(22,6),(26,4)):
        for y in range(12,12+n*2,2):
            d.line(TEA,x,y,x+(x+y)%3,y)
            d.dot(HUSK,x+((y//2)%2),y+1)
    d.box(VERM,23,22,28,27,BERRY)
    d.line(WAX,24,23,27,23,27,25,25,25,25,24)
    d.dot(WAX,24,26,27,26)
    d.line(RED,11,10,11,29)

def porridge(d):
    for x,y in ((14,9),(20,11),(25,8)):
        d.line('f6c594',x,y+3,x+1,y,x-1,y-2,x,y-5)
        d.line('fff8d3',x+1,y+3,x+2,y,x,y-2,x+1,y-5)
    d.oval(TEA,5,26,34,36,INK)
    d.oval(HONEY,6,26,33,34)
    d.oval(WOOD,9,26,31,33)
    d.oval(INK,12,27,27,33)
    d.oval(PALE,12,26,27,32,WATER)
    d.oval(WATER,4,12,35,31,INK)
    d.oval(PEACOCK,5,12,34,29)
    d.oval(PALE,6,12,32,28)
    d.line(GLINT,7,22,9,25,14,27)
    for x,y in ((9,23),(14,25),(19,26),(24,25),(29,23)):
        d.line(PEACOCK,x-2,y-2,x,y,x+1,y-2)
        d.dot(WATER,x,y+1)
    d.oval(PAPER,3,12,36,22,INK)
    d.oval('afbdbd',5,13,34,21,WATER)
    d.oval(WAX,6,14,33,20)
    d.oval(PAPER,7,15,32,20)
    for x,y in ((9,17),(15,19),(22,17),(25,17),(27,18),(19,18),(12,17),(16,16)):
        d.line('f7c78d',x,y,x+1,y)
        d.dot(GLINT,x,y-1)
    d.dot(MOSS,22,16,19,17,20,18,24,17,15,16)
    d.dot(LEAF,23,17,16,18,17,17,20,16)

def wicker(d):
    d.oval(WOOD,1,8,38,33,INK)
    d.oval(BRASS,2,7,37,31,INK)
    d.oval(GOLD,3,8,36,30)
    d.oval(HONEY,4,9,35,29,TEA)
    d.oval(TEA,6,10,33,27)
    for y in range(-9,9):
        for x in range(-14,14):
            if x*x/14**2+y*y/9**2<.93:
                d.dot([HONEY,WOOD,BRASS,GOLD][((x+(y%2)*2)%4)],20+x,19+y)
    for i in range(23):
        a=2*pi*i/23
        x,y=19+16*cos(a),19+10*sin(a)
        d.line(WOOD,x,y,x+2*cos(a),y+2*sin(a))
        d.dot(WAX,x+1,y)
    for x,y in ((12,19),(21,14),(27,21)):
        d.poly(MOSS,x-4,y+5,x+5,y-2,x+4,y+2,x,y+3,rim=INK)
        d.line(LIME,x-4,y+5,x,y+2)
        d.line(TEA,x-3,y-2,x+3,y+2,w=4)
        d.line(ORCHID,x,y-4,x,y+4,w=4)
        d.line(PAPER,x-3,y-2,x+3,y+2,w=3)
        d.line(GLINT,x-2,y+3,x+2,y-3,w=3)
        d.line(WARM,x,y-1,x,y+2,w=3)
        d.dot(GOLD,x,y,x-1,y)
        d.dot(CREAM,x-1,y-1)

def thread(d):
    d.line(JELLY,10,25,11,30,17,35,30,36,34,32,31,27,20,27,15,24,w=3)
    d.line(VERM,10,25,11,30,17,35,30,36,34,32,31,27,20,27,15,24,w=2)
    d.line(ROSE,19,34,31,35)
    d.oval(BRASS,6,23,29,32,INK)
    d.oval(GOLD,7,24,28,30)
    d.oval(WOOD,9,24,27,29)
    d.box(JELLY,9,10,26,26,INK)
    d.oval(BERRY,9,23,26,29,INK)
    d.box(BERRY,10,11,25,25)
    for i in range(7):
        y=12+i*2
        d.line(VERM,10,y,15,y+2,21,y+2,25,y)
        d.line('f75b4a',12,y+1,18,y+2)
        d.dot(APR,15,y+2)
    d.line(JELLY,9,23,15,20,25,13,w=2)
    d.line(VERM,10,23,16,20,25,14)
    d.oval(HONEY,6,5,29,15,INK)
    d.oval(GOLD,6,4,29,13,INK)
    d.oval(WAX,7,5,27,12)
    d.line(CREAM,10,7,16,5,22,5)
    d.oval(BRASS,13,6,22,11,TEA)
    d.oval(INK,14,7,21,10)
    d.line(WATER,19,23,29,7,w=3)
    d.oval(PALE,28,3,33,9,WATER)
    d.dot(WATER,30,6)
    d.line(GLINT,20,22,30,8)
    d.line(VERM,31,6,34,10,35,15)
    d.dot(GLINT,33,3,35,6,31,1)

def parcel(d):
    d.oval(DEEP,3,14,36,35,INK)
    d.oval('226479',4,13,35,33)
    d.poly('2b8a88',5,23,10,16,17,13,26,15,32,19,28,24,25,28,18,32,10,31,6,28)
    d.poly('3ca99a',5,22,10,17,17,14,13,17,14,20,9,20,7,25)
    d.line(PALE,7,19,11,16,16,14)
    d.line(DEEP,23,16,28,19,32,25,w=2)
    d.line('2ab1a1',25,19,29,22)
    d.line(WATER,24,20,27,27,24,32)
    d.line(INK,11,25,14,19,19,15,19,30,21,34)
    d.line(BRASS,10,25,13,19,18,15,18,30,20,33)
    d.line(GOLD,13,22,17,18,17,26)
    d.poly('2c918b',16,16,8,12,4,6,10,6,16,9,20,11,26,6,32,7,28,12,22,15,rim=INK)
    d.line(MINT,7,7,15,11,18,15)
    d.line(PALE,23,10,27,7,30,7)
    d.oval(VERM,15,10,24,17,INK)
    d.line(APR,17,13,20,11,22,12)
    d.line(BERRY,17,16,20,14,23,13)
    tassel(d,22,15)
    d.dot(GOLD,9,25,11,27,9,29,7,27)
    d.dot(MINT,9,27,31,23,12,29,31,28)

def pebble(d):
    d.poly('414159',4,22,9,16,16,13,28,12,33,15,36,20,34,24,26,27,13,29,7,27,rim=INK)
    d.poly('68667c',5,22,11,16,17,14,27,13,32,15,35,19,30,24,28,24,20,26,15,25,8,26)
    d.poly('92969d',5,22,11,16,17,14,27,13,33,17,32,20,22,24,15,24,9,25)
    d.poly('bfc4c0',7,21,12,16,18,14,26,13,31,16,28,19,15,22)
    d.line('818b91',14,15,15,21,21,24,24,27,w=3)
    d.line(LIGHT,14,15,16,21,23,26,w=2)
    d.line(GLINT,9,20,12,17,21,14,24,14)
    d.dot(PALE,10,21,22,16,25,20)
    d.dot('7d8395',11,23,25,16,17,25)
    d.line('545463',13,27,19,27)

def render():
    target=Image.new('RGBA',(40*12,40))
    for n,build in enumerate((basket,orchid,jade,lambda d:ticket(d,True),scarf,notice,
                              porridge,wicker,thread,lambda d:ticket(d,False),parcel,pebble)):
        build(Draw(target,n*40))
    target.save(DEST/'items.png',optimize=True)
    if len(sys.argv)>1:
        swatches=Image.new('RGBA',(240,80),'#1b3441')
        swatches.alpha_composite(target,(0,0),(0,0,240,40))
        swatches.alpha_composite(target,(0,40),(240,0,480,40))
        swatches.resize((1440,480),Image.Resampling.NEAREST).save(Path(sys.argv[1])/'items.png')

if __name__=='__main__':
    render()

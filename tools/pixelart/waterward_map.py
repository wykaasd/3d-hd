"""Rebuild Qinghe, its water ward, and both editions' common collision field."""
import math
import random
from PIL import Image, ImageDraw
from pathlib import Path
import numpy as np
import valley as v

dest=Path(__file__).resolve().parents[2]/'pixel'
W=1280
H=1056
rng=random.Random(82117)
ri=rng.randint
r=v.rect
l=v.line
e=v.e
p=v.poly
dot=v.dot
sand='d8bf96'
green='3c806e'

def steps(x,y,w,n,transverse=False):
    for j in range(n):
        a=j*6
        if transverse:
            for d,c in enumerate(['7d7065','c0aa85','e5d1ac','d1b892','af9b83','8f7b62']):
                l(x+a+d,y,x+a+d,y+w,c)
        else:
            for d,c in enumerate(['9e8c76','cebd98','cbad83','f8e4bd','a1937e','867660']):
                l(x,y+a+d,x+w,y+a+d,c)

def wharf(x,y,w,d):
    x0=x-w//2
    y0=y-d//2
    r(x0,y0+1,x0+w,y0+d+9,'345456')
    r(x0,y0,x0+w,y0+d,'472b2c')
    for k in range(0,w-2,7):
        r(x0+k+1,y0+1,x0+k+6,y0+d-1,rng.choice(['96543b','ab6a46','805044','995a41']))
        l(x0+k+1,y0+1,x0+k+1,y0+d-2,'d59056')
        for h in [y0+4,y0+d-5]:dot(x0+k+3,h,'392c2f')
    for a in [x0+5,x0+w-5]:
        for b in [y0+5,y0+d-6]:
            r(a-4,b-11,a+4,b+1,'5a3733')
            e(a,b-11,5,3,'ebbb7b')
            e(a,b-12,3,2,'8b5037')
            l(a-4,b-6,a+4,b-6,'f7c767')

def span(x,width,wood,at):
    y0=676
    r(x-width-4,680,x+width+5,914,'19465a')
    for y in range(676,909,6):
        r(x-width,y,x+width,y+5,'5f3d30' if wood else '827d76')
        r(x-width+1,y+1,x+width-1,y+5,rng.choice(['b77550','a16743','995f3b']) if wood else rng.choice(['b3ac9a','beb5a3','c2bcaf']))
        l(x-width+1,y+1,x+width-1,y+1,'dfaa68' if wood else 'e7ddbd')
        if not wood:
            for a in [x-13,x+13]:l(a,y+1,a,y+6,'807c6e')
    for d in [-1,1]:
        a=x+width*d
        for k in range(2):
            l(a,676-8*k,a,904-8*k,'3f3443',4)
            l(a-1,676-8*k,a-1,904-8*k,'d9844a' if wood else 'f8e6c3',2)
        for j in range(11):
            y=676+j*23
            r(a-2,y-18,a+2,y,'6f4334' if wood else '7a7576')
            r(a-3,y-18,a+3,y-16,'ebc374')
            if j%5==0:v.stone_lamp(a,y)
    if at:
        for k in range(3):
            y=689+k*79
            for d in [-1,1]:
                a=x+width*d
                r(a-3,y-49,a+3,y+18,'82302f')
            v.garland(x-width,y-39,x+width,y-39,3,7)

def skiff(x,y,w,clr):
    e(x,y+4,w//2,15,'21515a')
    p([(x-w//2,y-11),(x-29,y-10),(x+27,y-10),(x+w//2,y-18),(x+31,y+8),(x-27,y+9)],'412f38')
    l(x-27,y+6,x+28,y+6,'d19053',3)
    r(x-22,y-14,x+24,y+2,'966043')
    e(x,y-10,19,15,'4a393b')
    r(x-15,y-28,x+17,y,clr)
    for a in [-13,-11,14,16]:l(x+a,y-28,x+a,y-1,'d5954e')
    r(x+26,y-43,x+28,y-7,'3b3035')
    e(x+27,y-36,5,7,'ff8322')
    l(x+24,y-39,x+28,y-36,'ffe76e',2)
    l(x-16,y-6,x-43,y+18,'d29852',2)

def layout():
    v.town()
    old=Image.open(dest/'town_walk.png').copy()
    v.W,v.H=W,H
    image=Image.new('RGB',(W,H),'#547c59')
    image.paste(v.im.crop((0,0,W,575)),(0,0))
    v.im=image
    v.d=ImageDraw.Draw(image,'RGBA')
    v.walk=Image.new('L',(W,H),0)
    v.terrain=ImageDraw.Draw(v.walk)
    for x in (320,742):steps(x,343,118,12,True)
    for y in (120,220):steps(865,y,128,12)
    v.paving(-8,567,1301,109,1)
    v.paving(-8,908,1300,129)
    r(0,674,W,905,'297782')
    # Reflected roof tiles, trees and gold window streaks.
    for i in range(7300):
        x=ri(0,W)
        y=ri(676,910)
        col=rng.choice(['24616a','277783','30828a','479892','5c9e9d'])
        l(x,y,x+ri(1,17),y,col,ri(1,3))
    for x in [21,83,372,430,795,876,930,1220,1104]:
        for i in range(40):
            xx=x+ri(-15,13)
            y=ri(686,755)
            l(xx,y,xx+ri(5,15),y,rng.choice(['ac955a','7f9161','3f696d','f2be5c']))
    for y,c in [(675,'584e4c'),(680,'aaa48e'),(684,'67646c'),(904,'36485b'),(908,'aeaa96'),(913,'635343')]:l(0,y,W,y,c,4)
    for j in range(125):
        x,y=ri(0,W),ri(698,895)
        if j%3==0:v.lily(x,y,j%2)
        else:
            r(x-3,y-2,x+3,y+2,'6e4439')
            r(x-2,y-4,x+2,y,'ff8b31')
            dot(x,y-3,'ffffa3')
    v.pool(568,579,90)
    for x,w,c in [(67,142,'blue'),(393,138,'gray'),(831,133,'jade'),(1289,118,'rust')]:v.house(x,620,w,c,False,True)
    for a,b in [(0,175),(272,359),(507,632),(743,854),(1004,1096),(1210,1279)]:
        v.fence(a,b,673)
    for x,z,w,d in [(432,703,136,73),(928,715,127,99),(515,883,119,65),(980,893,94,61)]:wharf(x,z,w,d)
    for x,z,w,c in [(93,846,87,'61635f'),(439,782,101,'23576b'),(831,818,116,'ca6c35'),(1042,754,77,'38556c')]:
        if x!=439:skiff(x,z,w,c)
    for x,w,wood,at in [(224,36,True,False),(688,43,False,False),(1150,38,True,True)]:span(x,w,wood,at)
    for x,y in [(406,699),(891,738),(957,700),(471,892),(1005,903)]:v.chest(x,y)
    for x,y,c in [(151,652,'gold'),(316,666,'mint'),(616,670,'pink'),(738,656,'mint'),(941,631,'red'),(116,952,'gold'),(281,963,'pink'),(618,955,'mint'),(1041,993,'gold'),(1244,930,'pink')]:
        v.tree(x,y,ri(25,37),c)
    for x in [345,561,860,1072]:v.parasol(x,1022,'red' if x<700 else 'mint')
    for x in range(35,1320,110):v.bush(x,1041,ri(22,37),'mint')
    for x in [51,390,746,968,1232]:v.stone_lamp(x,930)
    mask=Image.new('L',(W,H),0)
    mask.paste(old,(0,0))
    d=ImageDraw.Draw(mask)
    for rect in [(197,443,247,669),(672,468,691,650),(677,556,718,659),
                 (39,642,1230,664),(1027,605,1050,654),(1132,598,1168,665),
                 (204,653,244,966),(660,638,716,990),(1127,656,1173,986),
                 (34,929,1242,988),(384,651,483,725),(880,652,974,750),(475,869,554,952),(951,871,1006,960)]:
        d.rectangle(rect,255)
    for x,z,rx,rz in [(393,695,14,12),(405,717,14,10),(886,737,17,14),(948,691,16,11),(473,887,14,12),(1003,905,14,12),
                     (189,930,8,6),(274,920,8,6),(901,682,8,6),(1091,633,8,6),(616,933,8,6),(399,668,8,6),(915,926,8,6),(1121,932,8,6),(933,633,8,6),
                     (162,653,13,8),(286,972,14,12),(631,977,11,9),(1092,948,13,10),(82,934,14,10),(810,980,14,10),(1228,939,12,13),
                     (944,954,7,7),(379,953,7,7),(846,941,7,7),(567,992,7,7),(1254,975,7,7)]:
        d.ellipse((x-rx,z-rz,x+rx,z+rz),0)
    v.walk=mask
    v.terrain=d
    v.finish('town',[(32,409),(620,352),(524,401),(568,365),(420,483),(928,49),(236,357),(809,435),(1000,357),(678,391),(639,438),(492,445),(83,409),(928,98),(224,789),(688,795),(1150,780),(432,711),(928,735),(515,883),(980,893),(1160,600)])
    print('Qinghe walk mask',np.asarray(old).sum()//255,'->',np.asarray(Image.open(dest/'town_walk.png')).sum()//255)

if __name__=='__main__':layout()

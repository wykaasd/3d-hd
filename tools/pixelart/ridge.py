"""Original pixel maps for Qingxi. Run with Python 3, numpy and Pillow.
Coordinates are in 1x world pixels. Hero feet, not full actor extents, sample the mask.
All geometry, clusters, shadows and textures are generated without external assets.
"""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parents[2]/'river'/'ruins'))
import passages
from math import sin, cos, sqrt, exp, pi, tau
from random import Random
from functools import lru_cache
from PIL import Image, ImageDraw, ImageFilter
import numpy as np

ROOT = Path(__file__).resolve().parents[2]
DEST = ROOT / "pixel"
W,H = 1312,944
rng = Random(1307)
ri, choose, rf = rng.randint, rng.choice, rng.random
random = np.random.default_rng(1461)

@lru_cache(None)
def color(c):
    return tuple(bytes.fromhex(c))

def rgb(c):
    return color(c) if isinstance(c,str) else c

def ramp(a,b,t):
    x,y=rgb(a),rgb(b)
    t=max(0,min(1,t))
    return tuple(int(i*(1-t)+j*t) for i,j in zip(x,y))

def start(w,h,c):
    global canvas,g,W,H
    W,H=w,h
    canvas=Image.new("RGB",(W,H),rgb(c))
    g=ImageDraw.Draw(canvas, "RGBA")

def pts(p):
    return [(round(x),round(y)) for x,y in p]

def line(p,c,w=1):
    g.line(pts(p),fill=rgb(c),width=round(w),joint="curve")

def dash(x,y,w,c):
    g.line((round(x),round(y),round(x+w),round(y)),rgb(c))

def dot(x,y,c):
    g.point((round(x),round(y)),rgb(c))

def rect(x,y,w,h,c):
    g.rectangle((round(x),round(y),round(x+w-1),round(y+h-1)),rgb(c))

def oval(x,y,r,h,c):
    g.ellipse((round(x-r),round(y-h),round(x+r),round(y+h)),rgb(c))

def poly(p,c):
    g.polygon(pts(p),fill=rgb(c))

def glow(x,y,r,h,c,strength=.5):
    rings=28
    for i in range(rings,0,-1):
        t=i/rings
        oval(x,y,r*t,h*t,(*rgb(c),round(255*strength*2*(1-t)/rings)))

def noise(s,t=None):
    if t is None:t=s
    vals=random.integers(0,256,size=(int(H/t)+2,int(W/s)+2),dtype=np.uint8)
    return np.array(Image.fromarray(vals).resize((W,H),Image.Resampling.BICUBIC),dtype=float)/255.-.5

def draw_palette(arr,pal):
    global canvas,g
    idx=np.floor(arr*len(pal)).astype(int).clip(0,len(pal)-1)
    data=np.array([rgb(c) for c in pal],dtype=np.uint8)[idx]
    canvas=Image.fromarray(data)
    g=ImageDraw.Draw(canvas,"RGBA")

def shade(x,y,w,h,power=78):
    oval(x+2,y+1,w,h,(15,45,57,power//2))
    oval(x+1,y,w*.8,h*.74,(13,38,53,power//2))
    oval(x,y,w*.55,h*.51,(13,28,41,power//2))

def star(x,y,s=3,tint="fff6b5"):
    dash(x-s,y,2*s,tint)
    line([(x,y-s-1),(x,y+s+1)],tint)
    oval(x,y,1,1,"ffffef")

# The lower escarpment, water boundary and foot paths.
A=[(900,970),(900,884),(877,840),(833,813),(786,805),(713,775),
   (664,744),(634,693),(606,672),(552,654),(517,649),(475,645)]
B=[(326,645),(275,641),(233,609),(216,577),(224,531),(243,477),
   (238,443),(222,408),(242,376),(308,374)]
C=[(874,840),(954,827),(988,802),(1005,749),(1050,715),(1114,689),
   (1153,648),(1155,606),(1130,552),(1113,468),(1088,462)]
D=[(223,406),(194,382),(145,383)]
PATHS=[A,B,C,D]
BEACH=[(289,221),(364,220),(399,255),(542,241),(589,212),(704,205),
       (852,248),(890,210),(1139,210),(1148,339),(1089,359),(1073,397),
       (1034,423),(1000,488),(1031,540),(1037,573),(998,593),(974,639),
       (933,663),(904,722),(812,726),(781,694),(724,683),(697,640),
       (644,586),(577,587),(519,563),(495,589),(483,641),(465,689),
       (480,743),(452,789),(375,788),(343,755),(319,685),(319,629),
       (331,570),(310,529),(314,483),(338,449),(301,409),(299,366),
       (288,316),(308,277)]
ISLANDS=[[(721,398),(741,366),(790,350),(812,329),(856,327),(890,357),
          (916,354),(928,379),(897,409),(886,438),(854,450),(828,432),
          (788,435),(761,416)],
         [(557,489),(593,462),(630,477),(621,495),(594,512),(572,501)],
         [(721,599),(753,586),(767,591),(768,611),(749,627),(726,621)]]
TREES={
    "pine": "183d44 1e4b48 235a4e 317253 4c8b51 70a34d 9fbd5a c8d769 e6e985",
    "cool": "18364b 194251 215457 28695c 35805c 54985e 77b668 a3cd72 d4e684",
    "moss": "223f42 284e40 395e3e 50783e 76903c 97ad42 b9c944 d7db53 f2ea82",
    "gold": "573340 713f36 965129 be6a27 db902c f6b631 ffd541 ffe67a fff4a0",
    "flame":"4d2b3c 6e303a 923634 b84428 d85e29 ed7b28 fe9b32 ffb949 ffe170",
    "pink": "563445 773345 9f4753 c55a62 de7677 f69589 ffb79c ffd1ae ffe4c6",
    "reed": "234952 335c54 488354 699c56 94b557 b4d463 d4dd65 ddea86 f8f1a1",
    "jade":"184458 1b585c 207165 30866e 4aa473 6dbd76 92d37b b9e589 dbeeac"}
TREES={k:[color(c) for c in v.split()] for k,v in TREES.items()}
ROCKS=[
    "233441 30444f 42595c 577074 748582 94a18d b3b395 e3d09a",
    "203543 2a434a 375860 4c7077 698783 89a18e b3bda0 dde0a2",
    "273543 3b474c 4d565a 686e69 858873 a6a381 c9bc8d e7d69e"]
ROCKS=[[color(c) for c in l.split()] for l in ROCKS]

def shrub(x,y,s,pal,bright=0):
    """Irregular clusters, lit upper left, tiny stepped leaf clusters."""
    c=TREES[pal]
    m=round(s*.51)
    oval(x,y,s,m,c[max(0,bright)])
    for i in range(max(3,int(s*.76))):
        u=rf()*tau
        oval(x+cos(u)*s*.86, y+sin(u)*m*.78, s*.31,s*.185,c[max(0,1+bright)])
    for i in range(max(4,round(s*.79))):
        dx,dy=(rf()-.5)*1.73,(rf()-.5)*.93
        v=max(1,min(6,round(3.1-dx-dy*4)+bright+ri(-1,1)))
        qx,qy=x+dx*s,y+dy*s
        w=ri(2,max(2,round(.45*s)))
        oval(qx,qy,w,w*.57,c[v])
        dash(qx-w*.68,qy-w*.57,w*.8,c[v+1])
        dash(qx-w*.5,qy-w*.68,w*.45,c[v+1])
        if v>=4:
            dash(qx-w*.68-1,qy-w*.57-2,2,c[v+2])
            dot(qx-w*.39,qy-w*.57-3,c[v+2])
    for _ in range(max(3,int(s*2.3))):
        u=rf()*tau
        rho=rf()**.55
        dx,dy=cos(u)*rho*s,sin(u)*rho*m
        v=max(0,min(8,round(3.4-dx/s-2.7*dy/m)+bright+ri(-2,2)))
        qx,qy=x+dx,y+dy
        dash(qx,qy,ri(1,3),c[v])
        if rf()<.51:dash(qx+1,qy-1,1,c[v])

def tuft(x,y,s=1,pal="reed",dark=False):
    p=TREES[pal]
    dash(x-5*s,y,9*s,p[2] if dark else p[4])
    for i in range(ri(4,8)):
        dx=ri(-6,6)*s
        foot=(x+dx*.61,y)
        h=ri(4,11)*s
        k=ri(1,4) if dark else ri(3,6)
        line([foot,(x+dx,y-h*.8),(x+dx*1.6,y-h)],p[k],2 if s>.7 else 1)
        line([(x+dx,y-h*.55),(x+dx*1.6,y-h)],p[k+2])

def blossom(x,y,s=1):
    k=ri(0,2)
    a,b=[("fb9764","ffe7b7"),("ed7b80","ffd2bb"),("fadc69","fff7bc")][k]
    for _ in range(ri(3,8)):
        dx=x+ri(-9,9)*s
        btm=y+ri(-3,4)
        dy=btm-ri(4,11)*s
        line([(dx+2,btm),(dx,dy)],"568553")
        dash(dx-1,dy+2,3,"ab6144")
        dash(dx-2,dy,4,a)
        dash(dx-1,dy+1,2,a)
        dot(dx,dy-1,b)
        dot(dx,dy+1,b)

def trunk(x,y,h,r):
    v=ri(-6,5)
    spine=[(x,y),(x-3,y-h*.26),(x+v,y-h*.61),(x+v*.2,y-h)]
    for size,c,dx in [(2.4,"22363e",1),(1.93,"573d34",0),(1.27,"79543c",-1),(.58,"b5834a",-r*.5)]:
        line([(a+dx,b) for a,b in spine],c,max(1,round(size*r)))
    for side in (-1,1):
        l=[(x+side*.15*r,y-8),(x+side*r,y-3),(x+side*r*2.8,y+2)]
        line(l,"374042",4)
        line(l,"92613c",2)
        l=[(x,y-h*.21),(x+side*h*.19,y-h*.4),(x+side*h*.48,y-h*.46),(x+side*h*.6,y-h*.69)]
        line(l,"273b3e",r)
        line([(a,b-1) for a,b in l],"865236",max(2,r*.53))
    for _ in range(4):line([(x+ri(-4,4),y-ri(3,15)),(x+ri(-2,4),y-2)],"473135")

def tree(x,y,s=1,pal="pine",pine=False):
    w=ri(36,47)*s
    h=ri(64,90)*s
    shade(x+16*s,y+3,w*1.23,17*s,78)
    trunk(x,y,h,6*s)
    leaves=[]
    for j in range(5):
        level=j/4.
        width=w*(1.-.72*level) if pine else w*(1.-.6*level**2)
        line_y=y-h*.47-h*.72*level
        for i in range(ri(4,6)):
            dx=((i%4)/3*2-1)*width*.77
            if i==4:dx=0
            dy=line_y+ri(-9,8)*s+abs(dx)*(.35 if pine else .07)
            sz=max(5,ri(12,21)*s*(.93-level*.16))
            leaves.append((x+dx,dy,sz,j//2-1))
    for a,b,r,i in leaves:
        oval(a,b,r*1.18,r*.72,TREES[pal][max(0,i)])
    for a,b,r,i in leaves:shrub(a,b,r,pal,i)
    for _ in range(int(24*s)):
        qx=x+ri(-55,57)*s
        qy=y-ri(0,72)*s
        dash(qx,qy,ri(1,3),choose(TREES[pal][4:]))

def rock(x,y,w,h,pal=0,moss=True):
    c=ROCKS[pal]
    def at(a,b):return (x+w*a,y+h*b)
    shape=[(-1.,-.18),(-.79,-.67),(-.4,-.9),(.14,-1),(.74,-.85),(.98,-.43),(.9,-.06),(.5,.06),(-.51,.06)]
    a,b,d,e,f,i,j,k,l=[at(u+rf()*.05,v) for u,v in shape]
    m,n,o,p,q=at(-.39,-.48),at(.05,-.46),at(.48,-.6),at(.42,-.13),at(-.29,-.14)
    shade(x+1,y,w*1.19,h*.21,70)
    poly([a,b,d,e,f,i,j,k,l],c[0])
    poly([a,b,d,m,q,l],c[3])
    poly([b,d,e,f,o,n,m],c[5])
    poly([b,d,e,n,m],c[6])
    poly([m,n,o,p,q],c[4])
    poly([o,f,i,j,p],c[2])
    poly([m,q,l,a],c[2])
    poly([q,p,k,l],c[1])
    poly([n,o,p,at(-.06,-.3)],c[3])
    line([a,b,d,e],c[7])
    line([m,n,o],c[5])
    for _ in range(int(w*.72)):
        u=rf()*1.6-.8
        v=rf()*.62-.79
        dash(*at(u,v),ri(1,3),c[ri(3,5) if v<-.5 else ri(1,3)])
    if moss and w>=10:
        shrub(x-w*.38,y-h*.8,max(4,w*.39),"moss")
        if w>=18:tuft(x+w*.51,y-.63*h,.81,"pine")

def cliff(x,y,w,h,top=True):
    p=ROCKS[choose([0,1])]
    a,b,c=(x-w,y-h),(x+ri(-7,6),y-h-8),(x+w,y-h+3)
    poly([a,b,c,(x+w*.91,y-11),(x+w*.3,y),(x-w*.94,y-4)],p[0])
    for i in range(9):
        off=x-w+i*w*.214
        width=w*rf()*.23+w*.21
        top_y=y-h+ri(-16,14)
        bottom=y-ri(4,31)
        mid=(top_y+bottom)/2.
        kink=ri(-6,3)
        row=[(off,top_y),(off+width,top_y-3),(off+width+kink,mid),(off+width-4,bottom-5),
             (off+.28*width,bottom),(off+kink,mid+4)]
        k=ri(0,2) if i>3 else ri(1,3)
        poly(row,p[k])
        line(row[4:]+[row[0]],p[max(0,k-1)],ri(1,3))
        line([(off+2,top_y),(off+2+kink,mid-4),(off+3,bottom-8)],p[k+1],ri(1,3))
        for j in range(ri(2,7)):
            z=ri(round(top_y),round(bottom))
            start=ri(-2,4)+off
            line([(start,z),(start+ri(-4,3),z+ri(4,21))],p[ri(0,3)],ri(1,3))
        if i%2==0:
            rock(off+1,bottom+6,width*1.1,ri(24,43),1,False)
    rock(x-w*.36,y-14,w*.66,h*.46,1)
    if top:
        rock(x,y-h+12,w,30,1)
        for _ in range(ri(4,9)):
            px=x+ri(round(-w),round(w))
            py=y-h+ri(-7,3)
            shrub(px,py,ri(7,16),choose(["pine","moss","cool"]))
            for i in range(ri(1,4)):
                u=px+ri(-10,10)
                l=ri(13,64)
                line([(u,py),(u+3,py+l*.4),(u,py+l)],"305548")
                for _ in range(l//4):
                    v=ri(8,l)
                    dash(u+2*sin(v*.12)+ri(-2,2),py+v,ri(1,4),TREES["moss"][ri(2,6)])

from scipy.ndimage import distance_transform_edt, gaussian_filter

def shape_mask(paths,fill=True):
    layer=Image.new("1",(W,H))
    d=ImageDraw.Draw(layer)
    for p in paths:
        if fill:d.polygon(p,1)
        else:d.line(p,1,1)
    return np.array(layer)

def tint_map(mask,palette,index):
    global canvas,g
    idx=np.floor(index*len(palette)).astype(int).clip(0,len(palette)-1)
    data=np.array([rgb(c) for c in palette],dtype=np.uint8)[idx]
    canvas.paste(Image.fromarray(data),mask=Image.fromarray(mask))
    g=ImageDraw.Draw(canvas,"RGBA")

def underpaint():
    global lake,dist,wet,road,walk,grass,bank
    y,x=np.mgrid[:H,:W]
    rough=noise(7,4)+.52*noise(3,2)+.34*noise(1)
    grass=.5+.45*noise(57,32)+.24*noise(137,94)+.19*noise(16,9)+.075*rough
    draw_palette(grass,"4d7d5a 598a58 729e59 89ad5a 9cb95c aac261 bdd164 cdd973 dce783".split())
    lake=shape_mask([BEACH])&~shape_mask(ISLANDS)
    shore=distance_transform_edt(lake)-distance_transform_edt(~lake)
    shore+=noise(25,12)*10.+rough*4
    wet=shore>0
    bank=distance_transform_edt(~wet)
    road=distance_transform_edt(~shape_mask(PATHS,False))
    erosion=road+rough*4.+noise(11,7)*8.+noise(43,33)*9.
    marks=.58+.28*noise(51,37)+.25*noise(17,13)+.14*noise(6,4)+rough*.047
    tint_map(erosion<28.5, "9d974f b9a966 ccad6e daba7a e6bd7e eec88a f2cf92 f7d99d f7d99d".split(),marks-np.clip((erosion-20.)*.049,0,.33))
    ripple=noise(24,5)*.17+noise(9,1.6)*.14+.036*rough
    depth=1.-np.exp(-np.maximum(shore,0)/38)
    dist=distance_transform_edt(wet)
    v=.49+.54*depth+.16*noise(77,46)+ripple
    v+=.26*np.exp(-((shore-13)/3.)**2)
    v+=.26*np.exp(-((shore-18)/5.)**2)
    v-=.16*np.exp(-((shore-3)/1.8)**2)
    v-=.34*np.exp(-((shore-25)/12.)**2)
    wcol="bfd5a0 a7caa1 9fbd93 768c68 577760 365657 375655 8fd5ac 74cba7 4abcab 36aca9 2ea1a6 249aa1 218c99 207e94".split()
    tint_map(wet,wcol,v*.83)
    tint_map(wet & (shore<10),["b1b081","998966","786558","68534a","344745","2c4b48","406253"],shore*.095+rough*.19)
    tint_map((shore>9)&(shore<12),["87ddb3","a7eab9","bceac0","d2efb1"],rough+.52)
    # Broad depth bands in open water, shallow mint glints next to the bank.
    tint_map(shore>13,"a0ddb1 7bd8ad 5bccb2 4bc0b0 41b8b2 32afb0 269fab 218fa0 1c8199 1a748f".split(),
             depth*1.04-.30+noise(63,31)*.27+ripple*.54)
    shade_mask=(~wet)&(shore>-4)
    tint_map(shade_mask,["41815c","569359","81a65b","b6c96d"],.48+.4*rough)
    for _ in range(17400):
        px,py=ri(0,W-1),ri(0,H-1)
        d=erosion[py,px]
        if wet[py,px]:
            if shore[py,px]<13:continue
            dash(px,py,ri(1,9),choose([(222,255,217,50),(234,255,226,75),(11,70,100,39)]))
            if rf() < .15:dash(px+ri(2,7),py+2,ri(2,13),(211,255,227,92))
        elif d<29:
            dash(px,py,ri(1,4),choose(["d9ad76","ffdc91","c89b66","f8d999"]))
            if rf()<.16:dash(px,py+1,ri(1,3),"cdad75")
        else:
            k=ri(2,6)
            dash(px,py,ri(2,7),TREES["reed"][k])
            if rf()<.28:dash(px+3,py-1,ri(1,3),TREES["reed"][k+1])
    for _ in range(1450):
        px,py=ri(5,W-5),ri(5,H-5)
        if not wet[py,px] and road[py,px]>28:
            tuft(px,py,ri(4,9)/10,choose(["reed","moss","pine"]))
            if rf()<.16:blossom(px,py)
    # Edge-shadowed, less regularly spaced stepped flagstones along the hike.
    for path in PATHS:
        for (x0,y0),(x1,y1) in zip(path,path[1:]):
            amount=round(sqrt((x1-x0)**2+(y1-y0)**2)/13)
            for j in range(amount):
                t=j/max(1,amount)
                u=x0+(x1-x0)*t+ri(-9,8)
                v=y0+(y1-y0)*t+ri(-8,7)
                if rf()<.21:continue
                flagstone(u,v,ri(7,15),ri(3,6))
    walk=((road<32)&(~wet)&(bank>4))
    walk|=shape_mask([[(237,464),(289,466),(289,507),(230,520)],
                      [(781,774),(836,772),(847,814),(781,821)],
                      [(939,806),(980,805),(993,849),(936,849)],
                      [(212,339),(260,345),(267,382),(203,388)]])
    walk|=(road<35)&(bank>20)&(y>597)&(x>505)&(x<818)

def flagstone(x,y,w,h):
    p=[(x-w,y-h*.35),(x-w*.5,y-h),(x+w*.56,y-h),(x+w,y-h*.17),
       (x+w*.78,y+h*.48),(x-w*.26,y+h),(x-w*.94,y+h*.49)]
    poly([(i,j+2) for i,j in p],"b68e63")
    poly([(i,j+1) for i,j in p],"a1865e")
    poly(p,choose(["d1ba88","d9bd90","e6c99c","d9c597"]))
    line(p[:4],"fce0a1")
    dash(x-w*.75,y-1,w*.78,"eccf96")
    if rf()<.4:line([(x+w-1,y),(x+w*.3,y+1),(x+w*.28,y-1)],"bf9f70")

def lotus(x,y,s=1):
    for _ in range(ri(6,11)):
        u=x+ri(-23,23)*s
        v=y+ri(-13,13)*s
        r=ri(3,8)*s
        oval(u,v+1,r,.5*r,"1d625e")
        oval(u,v,r,r*.47,choose(["408e58","639b55","7dad50","5aa265"]))
        dash(u-r*.72,v-r*.4,r,"bcd759")
        line([(u,v),(u+r,v+1)],"277f65")
    for _ in range(2):
        u=x+ri(-12,9)*s;v=y+ri(-8,10)*s
        line([(u,v),(u-1,v+5)],"458958")
        for i in [3,-3,1,-1,0]:
            line([(u,v),(u+i,v-5+abs(i)*.78)],"b74156",3)
            line([(u,v-1),(u+i,v-6+abs(i)*.78)],"ff95a0",2)
            dot(u+i,v-6+abs(i)*.78,"ffddc3")
        dash(u-2,v-1,4,"ffdf78")

def water_details():
    for x,y,q in [(372,470,1),(407,493,.8),(385,571,1.2),(412,592,.72),(665,365,.87),
                  (739,479,.72),(877,541,.83),(934,567,1),(900,621,.94),(873,654,.81),
                  (694,511,1),(472,539,.72),(956,445,.6),(626,395,.7),(419,707,.82)]:
        lotus(x,y,q)
    for _ in range(47):
        x=ri(285,1090); y=ri(328,732)
        if dist[y,x]<18:continue
        star(x,y,ri(1,3),"8ae8d8")
    for x,y in [(756,512),(775,527),(797,510),(448,447),(461,430),(407,712),(520,488)]:
        s=choose([1,-1])
        poly([(x-8*s,y-4),(x-1*s,y-2),(x+7*s,y-2),(x+11*s,y+2),
              (x+2*s,y+4),(x-2*s,y+2),(x-9*s,y+4),(x-6*s,y)],(14,58,83,87))
        oval(x+2*s,y-2,6,2,(244,171,72,189))
        line([(x+3*s,y-4),(x+7*s,y-3)],(255,237,198,170),2)
        line([(x-2*s,y-2),(x-7*s,y-3),(x-9*s,y-6)],(232,125,55,196),2)
        dash(x-3,y-3,3,(254,225,165,171))

def fall():
    # Dark canyon behind brighter split cataracts.
    poly([(380,97),(598,97),(603,241),(551,298),(409,298),(371,171)],"1e5262")
    for j in range(41):
        x=ri(392,595)
        u=ri(6,14)
        h=ri(154,275)
        k=choose(["214250","263e4c","275369","2e616a","34727a"])
        poly([(x,88),(x+u,88),(x+u-3,h),(x+6,h+24),(x-2,h+17)],k)
    for x,s in [(413,7),(448,25),(482,8),(524,33),(572,7)]:
        for ri2 in range(5):
            w=s*(.93-.136*ri2)
            p=choose(["2887a2","37989e","4799ae"]) if not ri2 else ["","58babc","78dbd1","a7ece3","dcfff2"][ri2]
            poly([(x-w,69+ri2),(x+w*.83,69+ri2),(x+w,176),(x+1.3*w,246),
                  (x+w*1.5,300),(x-w*1.5,300),(x-w*1.1,197)],p)
        for _ in range(int(s*2.1)):
            v=ri(75,276)
            dx=ri(-s,s)
            x1=x+dx*(1+v*v*.000004)
            h=ri(7,79)
            k=choose(["b5f6ea","eefff7","96dee4","78cbd6"])
            line([(x1,v),(x1+dx*.045,min(301,v+h))],k,ri(1,2))
            dash(x1,v-4,1,k)
        for _ in range(int(s*1.2)):
            v=ri(136,276)
            q=x+choose([-1,1])*ri(s,round(s*1.45))
            line([(q,v),(q+ri(-2,2),v+ri(2,12))],"8edfd6")
    for x,w in [(491,135),(540,56),(420,48)]:
        for i in range(4):
            r=round(w*rf()*.68+w*.5)
            u=ri(-14,18)
            g.arc([x-r,283+u,x+r,342+u],8,174,fill=color(choose(["77e3d8","c1f6df","4fc9c9"])),width=1)
    for j in range(118):
        x,y=ri(397,578),ri(281,312)
        r=ri(3,18)
        oval(x,y,r,r*rf()*.59+2,choose(["93dfdf","86dcd9","c3f5e5","d8fce8","6ccfd2"]))
    glow(490,297,172,56,"bffef8",.67)
    for _ in range(266):
        x,y=ri(392,605),ri(260,336)
        dot(x,y,"ecfff1")
        if rf()<.27:dash(x,y,ri(3,14),"b9f8e6")
    # Mossy headwater plateau and lip.
    for y in range(91):
        w=81-53*sin(y/70*pi*.9)+10*sin(y/11)
        dash(496-w,y,w*2,ramp("388f97","8adbd0",y/91.))
        u=choose(["8ddacc","c9efdb"])
        for _ in range(2):dash(488+ri(-int(w)+6,int(w)),y,ri(3,21),u)
    for i in range(24):
        x=ri(412,572)
        dash(x,ri(85,91),ri(3,16),choose(["84e2d1","e2f8ea","78d8d9"]))
    for x,s in [(419,14),(475,10),(490,7),(558,12)]:
        rock(x,94,s,s*.72,1,False)
        dash(x-s-1,94,s*2+3,"deffe2")

def highlands():
    for y in range(0,264):
        dash(-1,y,W+1,ramp("6d9383","335c62",y/360))
    # Massive spurs beyond the lake.
    for row,start_x,end_x in [(0,0,1312),(1,0,1312),(2,0,1312)]:
        for x in range(start_x,end_x,53):
            if abs(x-491)<95:continue
            y=82+row*87+ri(-19,28)+24*cos(x*.019)
            cliff(x,y,ri(39,74),ri(80,168))
    for x in range(0,W,44):
        if abs(x-491)>67:
            tree(x,ri(53,107),ri(7,12)/10.,choose(["pine","cool","moss","cool"]),True)
    fall()
    for x in [339,368,609,626,783,855,980,1047,1110]:
        y=ri(242,300)
        cliff(x,y,ri(35,63),ri(112,194))
        tree(x+8,y-ri(109,166),ri(6,12)/10.,choose(["cool","pine","gold","moss"]),True)
    for x in [306,342,389,598,651,682,705,743,835,911,955,977,1038,1112]:
        y=ri(283,304)
        rock(x,y,ri(25,58),ri(28,63),1)
        dash(x-23,y+6,54,"8fe7dc")
        if rf()<.77:shrub(x,y-24,ri(8,23),choose(["pine","moss"]))
    for x in [118,232,310,676,719,844,970,1017,1132,1211]:
        tree(x,ri(176,269),ri(9,14)/10.,choose(["gold","pine","cool","moss","flame"]),True)
    # Stepped island with a solitary pine.
    cliff(838,431,66,94)
    rock(769,407,47,44)
    rock(888,419,35,33)
    tree(826,339,1.06,"pine",True)
    tree(795,371,.69,"gold",True)
    tuft(875,422,1.1)
    for x,y,s in [(595,491,30),(753,612,27),(724,633,13),(557,476,9),(611,517,12),(701,329,16)]:
        rock(x,y,s,s*.76,1)
        dash(x-s,y+4,s*2,"84dac9")
        if s>18:tuft(x-4,y-s*.66,.9)


def lantern(x,y,s=1):
    r,h=8*s,10*s
    line([(x,y-16*s),(x,y+21*s)],"5a3032",2)
    glow(x,y,r*2.2,h*1.4,"ffab43",.34)
    oval(x,y,r,h,"542639")
    oval(x,y,r-1,h-1,"ad323a")
    oval(x-.88*s,y-1,r*.77,h*.82,"f0522c")
    oval(x-2*s,y-1,r*.42,h*.76,"ff9e40")
    line([(x-3*s,y-6*s),(x-4*s,y+2*s)],"ffd261")
    for t in [-1,1]:
        rect(x-5*s,y+t*h-1,11*s,3,"442739")
        rect(x-3*s,y+t*h-1,7*s,1,"d88535")
    rect(x-s,y+12*s,3*s,3*s,"ffcd59")
    for i in [-1,0,1]:line([(x,y+15*s),(x+i*2*s,y+(22-i)*s)],"e04b32" if i else "ff9134")

def stone_lamp(x,y):
    shade(x+2,y,18,6)
    for yy,w,h,a in [(1,12,5,0),(-4,10,2,2),(-6,7,4,1),(-8,5,14,1),
                     (-21,8,4,1),(-23,12,3,0),(-25,10,2,1),(-38,14,3,0),(-42,10,4,1),
                     (-46,6,3,0),(-51,4,5,1)]:
        c=ROCKS[0]
        rect(x-w,y+yy-h,2*w+1,h+1,c[a])
        rect(x-w+1,y+yy-h,1.4*w,h,c[a+2])
        rect(x-w+3,y+yy-h,1.12*w,h,c[a+3])
        dash(x-w+1,y+yy-h,2*w-4,c[a+5])
        dot(x-w+1,y+yy-h+1,c[min(7,a+6)])
    rect(x-7,y-39,15,12,"382e36")
    rect(x-5,y-39,8,12,"f49734")
    rect(x+4,y-39,2,12,"ffbb50")
    rect(x-4,y-37,6,9,"ffec92")
    for j in [-3,2]:line([(x+j,y-38),(x+j,y-28)],"ab5434")
    glow(x,y-32,22,16,"ffd352",.43)

def dock():
    global walk
    l,r=278,544
    for x in range(l+9,r+1,39):
        line([(x+15,399),(x+15,427)],(31,73,75,95),9)
        line([(x,387),(x,418)],"242b37",9)
        line([(x-2,387),(x-2,418)],"7c5036",3)
        line([(x-2,410),(x-25,401)],"283440",5)
        dash(x-12,419,31,"72ccbc")
        dash(x-3,422,16,"47bfb6")
    rect(l+16,396,r-l+3,17,(15,49,62,125))
    rect(l,342,r-l+1,65,"252735")
    rect(l,398,r-l,5,"6b3f30")
    dash(l,400,r-l,"a66940")
    for x in range(l,r,10):
        y=342+ri(0,2)
        h=53+ri(-2,1)
        c=choose(["a35e37","b87544","bd7b46","a26237","aa693e"])
        rect(x,y,9,h,c)
        rect(x,y+h,9,3,"59322b")
        dash(x,y+h-1,9,"d88e59")
        line([(x,y),(x,y+h-1)],"dfa25e")
        for _ in range(6):
            y0=ri(y+3,y+45)
            u=x+ri(2,8)
            line([(u,y0),(u,y0+ri(2,9))],ramp(c,choose(["f5bd73","583136"]),.28))
        for yy in [y+6,y+h-7]:rect(x+4,yy,2,2,"5a3a32")
    for y in (346,399):
        for x in range(l+5,r-5,38):
            if y==399 and x>454:continue
            line([(x,y-7),(x+19,y-4),(x+38,y-7)],"3e2a31",3)
            line([(x,y-8),(x+19,y-5),(x+38,y-8)],"e5b060")
            line([(x,y-14),(x+19,y-11),(x+38,y-14)],"3e2a31",3)
            line([(x,y-15),(x+19,y-12),(x+38,y-15)],"ffca78")
        for x in range(l+5,r+1,38):
            if y==399 and 474<x<522:continue
            rect(x-4,y-18,8,18,"382834")
            rect(x-3,y-18,4,17,"85412e")
            rect(x-3,y-18,1,17,"d99550")
            rect(x-5,y-22,10,5,"4d3130")
            rect(x-4,y-22,8,3,"a46d45")
            dash(x-4,y-22,7,"f6c376")
            for h in [-12,-10,-4]:dash(x-4,y+h,7,"dfb069")
    for x in (293,539):
        y=345
        rect(x-4,y-62,8,62,"332837")
        rect(x-3,y-62,3,60,"995032")
        dash(x-6,y-64,12,"f0bb56")
        rect(x-6,y-60,24,4,"482934")
        dash(x-6,y-61,24,"e5a252")
        line([(x,y-43),(x+11,y-56)],"503336",3)
        lantern(x+14,y-40)
    rect(306,347,237,6,(23,38,40,62))
    walk[350:395,l-4:r-2]=True

def bridge():
    global walk
    l,r=299,501
    def floor(x):
        t=2*(x-l)/(r-l)-1
        return 644-10*(1-t*t)
    def arch(x):
        t=(x-400.)/73.
        return 704-39*sqrt(max(0,1.-t*t))
    for x in range(l,r+1):
        y=floor(x)
        h=arch(x)
        line([(x,y+17),(x,h)],"343643")
        if x%4!=0:
            line([(x,y+22),(x,h+7)],(11,56,69,132))
        for j in range(round(y+25),int(h)):
            if j%9 and (x+8*(j//9%2))%17:
                dot(x,j,choose(["40575e","53636a","4e6267","5d7072"]))
        line([(x,h-5),(x,h-1)],"222c3b")
    for j in range(21):
        def arc(t,d):
            u=pi*(t/21.)
            return (400+(73+d)*cos(u),704-(39+d)*sin(u))
        poly([arc(j,4),arc(j,15),arc(j+1,15),arc(j+1,4)],choose(["697577","83907f","81867a"]))
        line([arc(j,4),arc(j,15),arc(j+1,15)],"c8bd90")
        line([arc(j+1,4),arc(j+1,15)],"40535b")
    for x in range(300,502,2):
        y=floor(x)
        line([(x,y-32),(x,y+30)],"40545b",3)
    def slab(x,y,w,h,c):
        def s(i,j):return(i,floor(i)+j)
        q=[s(x,y),s(x+w,y),s(x+w,y+h),s(x,y+h)]
        poly(q,c)
        line(q[:2],"e8dca8")
        line(q[1:3],"7d8175")
        line(q[2:],"606c69")
    for j in range(5):
        x=l
        while x<r-4:
            w=min(r-x,ri(17,29))
            slab(x,-29+11*j,w,11,choose(["b4af92","afa88c","c6b697","c8c29e","b4b599"]))
            for i in range(ri(3,8)):
                u=x+ri(0,w)
                dash(u,floor(u)-29+11*j+ri(1,8),ri(1,5),choose(["d8cca0","a8a48b","ccbf9d"]))
            x+=w
    for y in [-27,29]:
        for x in range(l,r,25):
            slab(x,y-12,25,9,"5b7471")
            slab(x,y-13,25,3,"a1a785")
            slab(x,y-4,25,4,"8b907a")
            for k in (7,18):
                u=x+k;v=floor(u)+y-7
                poly([(u-3,v),(u,v-2),(u+3,v),(u,v+2)],"304852")
                dot(u,v,"edc45b")
        for x in range(l,r+1,25):
            v=floor(x)+y
            rect(x-4,v-17,9,20,"304450")
            rect(x-3,v-17,5,19,"919483")
            rect(x-2,v-17,2,17,"bfc7a0")
            rect(x-5,v-21,11,5,"486267")
            rect(x-4,v-20,8,3,"c5b98d")
            dash(x-4,v-21,7,"f5df9e")
            oval(x,v-24,3,4,"52646b")
            oval(x-1,v-25,2,2,"c6b58b")
        for x in (l-4,r+5):stone_lamp(x,round(floor(x)+y))
    for x in range(l-6,r+7):
        y=round(floor(x))
        walk[y-23:y+22,x]=True

def roof(x,y,w,h,mult=1.):
    """Upturned green-tile lower eave with gold ridge finial."""
    def at(f,u):
        return (x+w*f*(.125+.875*u), y-h+h*u-h*(.19+.14*u)*abs(f)**4)
    for i in range(-round(w/3),round(w/3)):
        f=i/round(w/3)
        k=(i+1)/round(w/3)
        a,b,c,d=[at(v,u) for v,u in [(f,0),(k,0),(k,1),(f,1)]]
        poly([a,b,c,d],"29616b" if i<0 else "173b4f")
        line([a,d],"5a9991" if i<0 else "397178",1)
        line([(d[0],d[1]-6),d],"162f41",2)
        if not i%3:line([(d[0],d[1]-12),d],"70a495" if i<0 else "498085")
    edge=[at(i/32.,1.) for i in range(-32,33)]
    for j,th,c in [(6,7,"142839"),(5,3,"882e2e"),(3,2,"d68b40"),(0,4,"163041"),(-1,2,"668775")]:
        line([(a,b+j) for a,b in edge],c,th)
    for side in (-1,1):
        p=[at(side,t/10.) for t in range(11)]
        line(p,"183442",6)
        line([(u,v-2) for u,v in p],"d68e3e",3)
        line([(u,v-3) for u,v in p],"ffe68f")
        a,b=p[-1]
        line([(a,b),(a+5*side,b-5),(a+8*side,b-16)],"233240",4)
        line([(a,b-2),(a+5*side,b-6),(a+8*side,b-16)],"ebad4c",2)
        oval(a+7*side,b-14,2,2,"ffd068")
    yy=y-h-h*.16
    for j,w,c in [(0,10,"284b4e"),(-3,8,"e09a3f"),(-5,5,"7f3d29"),(-9,3,"d88f32")]:
        rect(x-w,yy+j,w*2+1,4,c)
    oval(x,yy-13,4,5,"ffd36b")
    line([(x,yy-19),(x,yy-14)],"efae45",2)

def pavilion(x,y):
    shade(x,y,95,30)
    for j in range(3):
        rect(x-56-j*7,y-13+j*6,113+j*14,7,"3b4f5a")
        rect(x-55-j*7,y-13+j*6,111+j*14,4,"859693")
        dash(x-55-j*7,y-13+j*6,111+j*14,"bcc3a6")
    rect(x-52,y-50,105,38,"ba8656")
    for j in range(8):dash(x-52,y-48+j*5,105,"885039")
    rect(x-49,y-65,99,22,"40262e")
    for u in range(x-48,x+48,9):
        rect(u,y-61,3,19,"a43e32")
        dash(u,y-61,2,"de9742")
    for yy in (-65,-61,-45):rect(x-52,y+yy,105,3,"c7542c")
    rect(x-49,y-93,99,22,"712732")
    for u in [x-45,x-28,x+28,x+45]:
        rect(u-5,y-96,11,78,"3e2731")
        rect(u-4,y-96,8,78,"812731")
        rect(u-3,y-96,4,78,"bc432d")
        rect(u-2,y-96,1,78,"ec7736")
        for dy in (-65,-29,-24):
            rect(u-5,y+dy,11,3,"814835")
            dash(u-5,y+dy,9,"ffd262")
        rect(u-7,y-20,15,6,"445863")
        rect(u-6,y-21,12,4,"8e9983")
    for side in [-1,1]:
        lantern(x+side*56,y-61)
        line([(x+side*45,y-56),(x+side*23,y-81)],"db6730",3)
    roof(x,y-82,71,37)
    for i in range(5):flagstone(x+ri(-15,15),y+9+ri(1,9),9,3)

def marker(x,y):
    # Father's three knife cuts, one for each visit.
    shade(x+3,y,26,6,111)
    poly([(x-14,y),(x-17,y-44),(x-9,y-53),(x+8,y-53),(x+16,y-42),
          (x+13,y),(x-3,y+2)],"1e3443")
    poly([(x-13,y-3),(x-15,y-43),(x-9,y-52),(x+7,y-52),(x+11,y-39),
          (x+7,y-3)],"77847a")
    poly([(x+8,y-3),(x+10,y-43),(x+8,y-51),(x+15,y-42),(x+12,y-3)],"365059")
    poly([(x-13,y-5),(x-15,y-43),(x-10,y-51),(x+7,y-51),(x+8,y-42)],"a7b295")
    line([(x-14,y-37),(x-14,y-44),(x-9,y-51),(x+6,y-51)],"efe3a5",2)
    for j in range(3):
        v=y-19-j*8
        line([(x-9,v-1),(x+4,v-4)],"42524f",2)
        line([(x-8,v),(x+3,v-3)],"e9dd9b")
    rect(x-18,y-7,36,7,"344854")
    rect(x-17,y-6,27,5,"718782")
    dash(x-17,y-7,31,"c9d291")
    for i in range(2):
        v=y-42+i*3
        line([(x-16,v),(x+6,v+2),(x+14,v-1)],"923229",2)
        dash(x-13,v,11,"ff8c42")
    poly([(x+5,y-39),(x+16,y-38),(x+19,y-36),(x+30,y-35),(x+23,y-32),
          (x+8,y-36),(x+12,y-28),(x+13,y-20),(x+6,y-26)],"be3b23")
    line([(x+7,y-39),(x+11,y-36),(x+12,y-23)],"fa6927")
    line([(x+7,y-37),(x+17,y-35),(x+24,y-34)],"f88028")
    tuft(x-16,y,.87,"moss")
    tuft(x+13,y,.63,"pine")
    blossom(x-18,y+2,.67)

def cart(x,y):
    shade(x,y,41,9,111)
    for yy in [-15,-4]:line([(x+22,y-17),(x+49,y+yy)],"573337",3)
    rect(x-29,y-24,58,17,"512e2c")
    rect(x-26,y-22,53,12,"a36037")
    for j in range(3):dash(x-26,y-22+j*5,52,"e69149")
    for xx in [x-22,x-6,x+11]:
        oval(xx,y-28,9,10,"6b3927")
        oval(xx,y-29,8,9,"d59a51")
        for j in range(5):dash(xx-7,y-32+j*2,14,"936239")
        oval(xx,y-37,8,3,"efbb62")
        oval(xx,y-37,7,2,"834030")
        tuft(xx,y-36,.74,"pine")
    rect(x-29,y-24,58,4,"eea74d")
    for xx in [x-19,x+16]:
        oval(xx,y-8,11,11,"322937")
        oval(xx,y-8,9,9,"af6b35")
        oval(xx,y-8,7,7,"493435")
        for i in range(7):
            a=i*tau/7.
            line([(xx,y-8),(xx+8*sin(a),y-8+8*cos(a))],"a96337",2)
        oval(xx,y-8,3,3,"e7a955")


def rope(x,y,w=108):
    for side in [-1,1]:
        u=x+side*w*.5
        rect(u-3,y-63,7,65,"493039")
        rect(u-2,y-63,4,61,"9b4e2d")
        rect(u-2,y-63,2,59,"db8b41")
        for j in range(2):rect(u-5,y-56+j*4,11,2,"efbe63")
        rect(u-3,y-48,7,19,"bd312c")
        rect(u-4,y-3,9,6,"564335")
        oval(u,y-64,5,3,"d59743")
        shade(u,y+4,8,3,98)
    path=[]
    for i in range(19):
        u=x+(i/18.-.5)*w
        v=y-55+16*sin(pi*i/18)
        path.append((u,v))
        if i%2:
            h=ri(11,19)
            poly([(u-4,v),(u+4,v),(u+6,v+h),(u+1,v+h-3),(u-1,v+h)],"b5392d")
            line([(u-3,v),(u,v+h-1)],"ed5731")
            dash(u-2,v+3,4,"ffc65f")
            dash(u-1,v+8,3,"ffc65f")
    line(path,"683d2e",3)
    line([(x,y-1) for x,y in path],"eec468")

def waypoint(x,y):
    shade(x+5,y,21,6,122)
    rect(x-9,y-59,19,54,"243645")
    rect(x-8,y-58,13,53,"618383")
    rect(x+5,y-58,4,53,"405763")
    for h in [-7,-55,-60]:
        rect(x-14,y+h-3,29,6,"26354a")
        rect(x-13,y+h-3,19,5,"859999")
        rect(x+6,y+h-3,7,4,"566c71")
        dash(x-12,y+h-3,20,"c6cfb1")
    rect(x-12,y-5,25,6,"536761")
    for j in range(3):
        v=y-18-j*13
        poly([(x-2,v-6),(x+3,v),(x-2,v+6),(x-7,v)],"506562")
        line([(x-2,v-5),(x+2,v),(x-2,v+4),(x-5,v),(x-2,v-5)],"ffe584")
        dash(x-2,v,1,"cadf93")
    rect(x-9,y-53,19,4,"922f22")
    poly([(x+5,y-49),(x+15,y-51),(x+24,y-41),(x+33,y-37),(x+23,y-36),
          (x+11,y-46),(x+6,y-47)],"de4832")
    tuft(x+10,y,1,"pine")
    tuft(x-12,y+1,.8,"moss")

def forest():
    # Backdrop layers at the bases of the cliffs.
    for x,y in [(-8,358),(62,325),(173,282),(269,291),(1146,308),(1200,367),(1269,384)]:
        cliff(x,y,62,88)
        shrub(x+5,y-17,25,"pine")
    for x,y in [(426,68),(431,37),(453,12),(543,47),(553,24),(577,67)]:
        shrub(x,y,18,"cool")
        if rf()<.32:shrub(x+6,y+9,8,"moss")
    for x,y in [(26,525),(58,561),(64,648),(8,782),(695,931),(615,885),
                (494,926),(255,872),(173,909),(264,966),(1251,773),(1281,678),
                (1213,917),(1065,933),(1141,891),(1280,508)]:
        cliff(x,y,ri(40,76),ri(61,139))
    for x,y in [(106,313),(298,434),(253,293),(275,293),(331,453),
                (151,475),(130,521),(277,543),(316,731),(243,728),(256,688),
                (542,599),(562,602),(617,608),(500,856),(674,666),(497,738),(562,773),
                (677,697),(774,733),(897,762),(997,735),(1034,611),(1089,708),
                (1184,393),(1227,503),(1189,554),(1165,765),(813,915),(972,886),(1018,901)]:
        r=ri(12,29)
        rock(x,y,r,ri(13,38),1)
        tuft(x-r,y+2,.8,"moss")
    # Shoreline accents and cut grass alongside clear walkways.
    for _ in range(1290):
        x,y=ri(0,W-1),ri(260,H-1)
        if not wet[y,x] and 28<road[y,x]<59 and bank[y,x]>9:
            tuft(x,y,rf()*.81+.38,choose(["pine","reed","moss"]))
            if rf()<.24:blossom(x,y)
    for x,y in [(147,350),(206,318),(159,442),(318,451),(281,534),(116,535),
                (142,631),(287,693),(518,591),(613,603),(736,720),(867,743),
                (1052,582),(1099,373),(1172,429),(1186,459),(1212,567),
                (1007,867),(1054,786),(710,889),(578,765),(452,826)]:
        for _ in range(6):
            u=x+ri(-28,20);v=y+ri(0,17)
            if road[v,u]>36 and bank[v,u]>5:
                shrub(u,v,ri(8,17),choose(["pine","moss","cool"]))
                if rf()<.4:blossom(u,v)
    clearings=[(818,788),(542,641),(275,488)]
    trees=[]
    for x in range(-6,W+48,44):
        for y in range(268,H+112,51):
            a,b=x+ri(-24,24),y+ri(-17,17)
            v,u=min(H-1,b),max(0,min(W-1,a))
            if bank[v,u]<14 or road[v,u]<75:continue
            if 283<a<1154 and b<337:continue
            if any(0<=b-y0<130 and abs(a-x0)<73 for x0,y0 in clearings):continue
            if any(0<=b-y0<136 and abs(a-x0)<70 for p in PATHS for x0,y0 in p):continue
            if 90<a<255 and b<466 or 1047<a<1200 and b<535:continue
            if 286<a<519 and b<780:continue
            if 700<a<1015 and b<877:continue
            if 425<a<677 and 470<b<626:continue
            if rf()<.07:continue
            s=ri(82,139)/100.
            pal=choose(["pine","cool","moss","cool","pine","jade","gold","cool"])
            if 199<a<320 and 528<b<785:pal=choose(["flame","gold","moss"])
            if 524<a<755 and b>800:pal=choose(["pine","cool","moss"])
            trees.append((a,b,s,pal))
    # Distinctive silhouettes identify each stretch of the trail.
    trees.extend([(118,314,1.06,"gold"),(182,288,.88,"flame"),(239,316,.78,"pine"),
        (291,314,.87,"cool"),(121,435,1.08,"cool"),(161,510,.89,"gold"),(129,598,1.19,"flame"),
        (287,577,.59,"gold"),(194,708,.83,"gold"),(146,644,1.11,"pine"),
        (607,612,.82,"flame"),(639,618,.64,"gold"),(644,652,.72,"moss"),
        (737,725,.84,"pine"),(772,745,.63,"gold"),(939,751,1.16,"gold"),
        (982,725,.8,"flame"),(1052,585,.81,"pine"),(1033,411,.77,"gold"),
        (1188,410,1.18,"flame"),(1257,459,.97,"pine"),(1125,357,.78,"pine"),
        (1219,627,1.13,"gold"),(1197,505,.84,"moss"),(1076,860,1.15,"pine"),
        (995,956,1.26,"flame"),(810,957,1.2,"pine"),(553,808,1.17,"flame"),
        (390,871,.93,"cool")])
    for x,y,s,pal in sorted(trees,key=lambda q:q[1]):
        tree(x,y,s,pal,pal=="pine" or rf()<.3)
    # Shrines on the lower path. The side trail is kept clear through the fork.
    rope(740,878,109)
    stone_lamp(841,878)
    stone_lamp(937,880)
    waypoint(770,757)
    waypoint(193,572)
    stone_lamp(1005,760)
    rope(1239,762,94)
    rope(83,460,72)
    marker(962,797)
    for x,y in [(790,873),(740,903),(600,763),(933,909),(962,927),(1007,836),
                (1128,744),(182,485),(136,365),(251,563),(522,581),(698,669)]:
        shrub(x,y,ri(9,17),"moss")
        blossom(x+7,y+5)
    cart(160,343)
    pavilion(1115,443)
    bridge()
    dock()
    # Keep prayer boards and lanterns from becoming standable.
    for x,y,w,h in [(962,794,22,10),(1005,760,11,8),(770,757,12,7),(193,572,11,7),(937,880,10,9),
                    (841,878,10,9),(164,338,33,8),(294,620,10,7),(505,620,11,7),(294,673,11,9),(505,673,11,9)]:
        walk[y-h:y+h,x-w:x+w]=False
    walk[:450,1043:1192]=False
    walk[866:915,839:855]=False

def light_forest():
    # Dappled shadows stay fixed as the camera moves.
    for x,y in [(472,294),(792,430),(231,635),(868,823),(1070,510),(874,659)]:
        for j in range(6):
            dx=ri(-140,140)
            width=ri(8,43)
            p=(255,235,133,ri(5,14))
            poly([(x+dx-137,y-257),(x+dx-137+width,y-257),
                  (x+dx+68+2*width,y+73),(x+dx+68,y+73)],p)
        glow(x-23,y-38,128,117,"ffcc70",.13)
    for _ in range(1200):
        x,y=ri(0,W-1),ri(0,H-1)
        if road[y,x]>63 or wet[y,x]:continue
        if (x<280 and y<500) or (x>750 and y>600):continue
        c=choose(["e3713c","efa233","fabb42","db7a32","ae5f38"])
        dash(x,y,ri(1,3),c)
        dash(x+1,y-1,1,"ffe47a")

def upland_route():
    global walk
    new=passages.walkway_grid(W,H)
    walk |= new
    # AStar samples every sixth pixel whereas movement traverses every pixel.
    # Close narrow notches between adjacent cells along old/new joins.
    for z,x in zip(*np.nonzero(new[::6,::6])):
        x,z=x*6,z*6
        for dx,dz in [(6,0),(0,6),(-6,0),(0,-6)]:
            if not walk[z+dz,x+dx]:continue
            if not new[z+dz,x+dx]:
                walk[z+min(0,dz)-2:z+max(0,dz)+3,x+min(0,dx)-2:x+max(0,dx)+3]=True
    # Fill only the interiors of cells whose four corners were already
    # accepted. This preserves the path graph and covers diagonal corner cuts.
    for z,x in zip(*np.nonzero(walk[::6,::6])):
        x,z=x*6,z*6
        if z+6>=H or x+6>=W:continue
        across=walk[z,x+6]
        down=walk[z+6,x]
        if across:walk[z,x:x+7]=True
        if down:walk[z:z+7,x]=True
        if across and down and walk[z+6,x+6]:walk[z:z+7,x:x+7]=True
    # This handmade layer overlays the original landscape after the vegetation.
    def wharf(x,z,w,d,wood=True):
        a,b=x-w,x+w
        shade(x,z+18,w*1.14,d+11,119)
        for u in range(a,b,26):
            rect(u-1,z+d,7,19,'2d353b')
            rect(u+1,z+d,2,19,'965030')
            line([(u,z+d+13),(u+17,z+d+2)],'613626',3)
        for dy,color in [(6,'232e3e'),(4,'81372a'),(0,'63372a')]:
            rect(a,z-d+dy,w*2+1,d*2+1,color)
        for j in range(-d,d+1,6):
            c=choose(('9b5835','b97846','996445','c08b52')) if wood else choose(('9ba087','9c9787','8e968a'))
            rect(a+2,z+j,w*2-3,5,c)
            dash(a+2,z+j,w*2-3,'e9bc78' if wood else 'cad1b8')
            for i in range(3):dash(ri(a+3,b-15),z+j+3,ri(4,13),ramp(c,'2b323e',.3))
    def track(key):
        pts,width=passages.paths[key]
        r=width*.5+7
        for j,(a,b) in enumerate(zip(pts,pts[1:])):
            def p(t,s):return passages.sample(pts,j,t,s)
            length=sqrt(sum((h-l)**2 for h,l in zip(a,b)))
            n=max(2,round(length/8))
            for side in (-1,1):
                for i in range(n):
                    x,z=p(i/n,r*side)
                    if i%4==0 and key!='west':
                        line([(x,z),(x,z+24)],'233840',4)
                        line([(x+1,z),(x+1,z+24)],'773d31',2)
                        dash(x-3,z+25,9,'9ed9be')
            for i in range(n):
                t,q=i/n,(i+1)/n
                corners=[p(t,-r),p(t,r),p(q,r),p(q,-r)]
                poly([(x,z+5) for x,z in corners],'412a29')
                poly(corners,choose(['a5633f','b5734a','c28751','b26841'] if key!='west' else ['78897e','979b81','9b9e8e']))
                line(corners[:2],'70452f' if key!='west' else '53665f')
                line([p(t+.15/n,-r),p(t+.15/n,r)],'e5bc71' if key!='west' else 'bac8a6')
                for side in (-1,1):
                    line([p(t,side*(r-3)),p(q,side*(r-3))],'664236',2)
                    x,z=p(t+.4/n,side*(r-4))
                    dot(x,z,'42302a')
            for side in (-1,1):
                count=max(1,round(length/31))
                p0=None
                for i in range(count+1):
                    x,z=p(i/count,r*side)
                    if p0:
                        X,Z=p0
                        line([(X,Z-12),((X+x)*.5,(Z+z)*.5-9),(x,z-12)],'53372a',3)
                        line([(X,Z-13),((X+x)*.5,(Z+z)*.5-10),(x,z-13)],'ffcd7a')
                    p0=x,z
                    rect(x-2,z-15,5,16,'452630')
                    rect(x-1,z-15,2,15,'ba5632')
                    rect(x-3,z-17,7,3,'633133')
                    dash(x-3,z-17,6,'ebae5f')
    # Eastern observatory and the high cloister.
    track('high')
    cliff(956,208,121,95)
    cliff(1058,208,120,131)
    wharf(1002,236,93,37)
    pavilion(1002,219)
    roof(1002,108,47,29)
    for i in [-1,1]:
        lantern(1002+i*76,196)
        stone_lamp(1002+i*82,249)
        tree(1002+i*102,219,.75,'gold' if i==1 else 'pine',True)
    pavilion(837,416)
    track('lake')
    wharf(837,440,57,23,False)
    stone_lamp(773,422)
    stone_lamp(893,423)
    # Western hollow and ancient oak.
    track('west')
    cliff(156,212,85,112)
    wharf(156,222,64,28,False)
    tree(99,204,1.21,'gold')
    oval(157,164,42,35,'465154')
    oval(157,166,33,31,'203033')
    rect(124,175,67,22,'192e35')
    for i in [-1,1]:
        rect(156+i*34-4,150,8,53,'8a3528')
        rect(156+i*34-5,150,3,52,'f98235')
        lantern(156+i*24,166)
    roof(157,141,51,26)
    marker(156,192)
    rect(126,197,59,4,'70877d')
    dash(126,197,58,'c1c694')
    # Southern lantern terrace, a fisherman's boat, and votive lights on the lake.
    track('south')
    wharf(798,605,61,33)
    for i in [-1,1]:
        stone_lamp(798+i*52,580)
        lantern(798+i*53,611)
    for i in range(54):
        x=ri(672,928);y=ri(480,657)
        if not wet[y,x] or walk[y-15:y+16,x-15:x+16].any():continue
        dash(x-5,y+3,14,'b9cc8c')
        poly([(x-5,y-3),(x+6,y-3),(x+4,y+1),(x-3,y+1)],'ce6c2f')
        rect(x-2,y-6,4,4,'ffe981')
        glow(x,y-4,10,8,'fff887',.36)
    poly([(858,609),(927,609),(919,621),(867,621)],'703930')
    rect(865,611,56,4,'ca8552')
    for i in range(6):
        oval(876+i*5,607,6,9,'71392f')
        oval(875+i*5,606,5,8,'e9ad5a')
    lantern(912,603)

def validate():
    from scipy.ndimage import label
    checkpoints=[(900,932),(900,888),(816,788),(542,641),(275,488),
        (478,374),(224,355),(962,825),(1090,468),(305,645),(489,645),(536,374)]
    checkpoints.extend([(366,376),(323,376)]+[(x,z) for x,z,_,_ in passages.courts.values()])
    checkpoints.extend([(900,881),(900,922),(449,374)])
    for size in [1,2,4,6,8,10]:
        marks,n=label(walk[::size,::size])
        refs=[marks[round(y/size),round(x/size)] for x,y in checkpoints]
        assert refs[0] and len(set(refs))==1, (size,refs)
    labels,n=label(walk)
    walk[:,:]=labels==labels[888,900]
    print("ridge connected",len(checkpoints),"landmarks, walkable pixels",walk.sum())

def world():
    start(1312,944,"b4cc64")
    underpaint()
    water_details()
    highlands()
    forest()
    light_forest()
    upland_route()
    validate()
    canvas.save(DEST/"ridge.png")
    Image.fromarray(walk.astype("uint8")*255).save(DEST/"ridge_walk.png")

if __name__=="__main__":
    world()

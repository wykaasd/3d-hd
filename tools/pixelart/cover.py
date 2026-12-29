"""Original pixel landscape. Layered mist over a flooded valley at first light."""
import room as a
from room import canvas, rect,pt,e,ln,poly,D,r,pick,cos,sin,pi
from math import exp
from random import Random
canvas(640,360)
def rgb(s):
    return tuple(bytes.fromhex(s)) if type(s)==str else tuple(s[:3])
def fade(q,p,w):
    return tuple(round(i+(j-i)*max(0,min(1,w))) for i,j in zip(rgb(q),rgb(p)))
def grad(y):
    stop=[(0,"407897"),(37,"6badb8"),(84,"acd3c2"),(141,"ffe6ab"),(174,"ffcb83"),(218,"ffe5ac"),(239,"abd3bd")]
    for (y0,k),(y1,p) in zip(stop,stop[1:]):
        if y<=y1:return fade(k,p,(y-y0)/(y1-y0))
def band(key,x,y,w,h,k):
    for j in range(h):
        u=int(6*sin(j*.8))
        rect(x-w+j*4+u,y+j,2*w-j*7,1,k)
    for i in range(12):rect(r(x-w-26,x+w),y+r(-2,h+2),r(6,47),1,k)
for y in range(237):
    for x in range(640):
        rad=((x-400)**2+(y-88)**2)**.5
        col=fade(grad((y//3)*3),'ffedb1',min(.78,exp(-rad*rad/10400)))
        if rad<40:col='fff4c1'
        if rad<38:col='fffcda'
        pt(x,y,col)
for i in range(34):
    x=r(0,640);y=r(12,143)
    if (x-400)**2+(y-88)**2<2200:continue
    k=fade(grad(y),'ffecc3',r(2,7)*.10)
    band(0,x,y,r(22,58),r(2,7),k)
    for j in range(6):
        w=r(10,26);h=r(3,11)
        e(x+r(-27,27),y-1,w,h,k)
for x,y in [(377,103),(456,65),(350,115)]:
    band(0,x,y,r(26,47),2,'ffeabc')
def edges(n):
    seg=[r(-60,60) for j in range(700)]
    return lambda x:seg[x//n]*(1-x%n/n)+seg[1+x//n]*(x%n/n)
def peak(x,y,width,h,t):
    return h*exp(-abs((x-y)/width)**t)
for j,(low,col,hi,peaks) in enumerate([
 (183,'99aea5','ffdc9c',[(85,90,100),(267,55,82),(324,23,105),(457,25,110),(555,55,148)]),
 (202,'648e98','f7c788',[(50,67,129),(109,48,87),(303,48,76),(368,19,61),(421,32,84),(491,31,106),(605,55,150)]),
 (222,'386e7f','efb581',[(4,102,138),(198,59,45),(251,30,53),(355,33,70),(498,65,97),(550,20,117),(586,49,129)]),
 (235,'174f62','7ab0a0',[(13,88,87),(244,46,46),(448,41,79),(534,24,101),(633,65,176)])]):
    n1,n2,n3,n4=edges(9),edges(23),edges(3),edges(2)
    heights=[]
    for x in range(640):
        slope=max(peak(x,m,w,h,1.63) for m,w,h in peaks)
        v=low-slope+n1(x)*.137+n2(x)*.18+n3(x)*.048+n4(x)*.046
        heights.append(round(v))
    for x,v in enumerate(heights):
        dx=heights[max(x-6,0)]-v
        k=fade(col,hi,min(.54,max(0.,(dx*.016+.077)*(.3+abs(x-400)/325))) if x>388 else max(0.,-dx*.02))
        for y in range(v,237):
            f=min(1,((y-v)/(low-v+24))**2.5)
            haze=fade(k,['ffe3a5','f3d597','b4d0af','9fc8b1'][j],f*.82)
            pt(x,y,haze)
        if j>=2 and r(0,6)==0:
            sz=r(2,3*j)
            ln(x,v+1,x,v-sz,col)
            for yy in range(sz):
                ww=(sz-yy)//3
                rect(x-ww,v-yy,ww*2+1,1,col)
    for i in range(30):
        x=r(0,638);y=r(low-19,low)
        if 0<y<237:
            k=fade(a.a.getpixel((x,y)),'ffefce',.25)
            rect(x,y,r(6,37),1,k)
for y in range(236,360):
    z=(y-235)/125
    for x in range(640):
        tone=a.a.getpixel((min(639,max(0,x+r(-3,3))),min(234,468-y+r(-4,4))))
        col=fade(tone,fade('a5cab1','0c4856',z),.52+z*.25)
        if abs(x-402)<r(5,25)+int(45*z) and r(1,10)>5:col=fade(col,'ffe4a0',.55)
        pt(x,y,col)
    for i in range(8):
        u=r(0,639)
        rect(u,y,r(3,24),1,fade(a.a.getpixel((u,y)),pick(['ffe5ab','194550','9fd3c1']),.34))
for i in range(39):
    x=394+r(-30,32);y=r(237,330)
    rect(x,y,r(7,25),1,pick(['fff3bb','ffcf73','f6c372']))
def pine(x,y,h,k):
    ln(x,y,x+1,y-h,k,2)
    for i in range(10):
        yy=y-h+i*h//12;u=round(h*(.09+i*.027))
        e(x+r(-2,2),yy,u,max(1,u//3),k)
        if u>3:ln(x-u,yy,x+u-1,yy-1,'467368')
def crag(x,y,w,h):
    for xx in range(x-w,x+w):
        q=(xx-x)/w
        f=int(h*(1-abs(q)**3))
        color=pick(['163445','153241','204151','193949','2e5359'])
        yy=y-f+r(-5,5)
        rect(xx,yy,1,y+9-yy,color)
        rect(xx,yy,1,r(4,12),pick(['376153','39594d','456148','1f474a']))
        for i in range(4):
            z=r(0,max(0,y-yy-2));pt(xx,yy+z,pick(['29454d','27464e','314e4f']))
for x,y,w,h in [(513,266,61,84),(551,263,60,91),(463,261,49,64),(418,249,25,21),(370,244,23,13)]:
    crag(x,y,w,h)
for i in range(28):
    x=r(451,590)
    pine(x,r(171,212),r(14,51),'1e4550')
def tower(x,y,floors):
    for j in range(floors):
        w=30-2*j
        col='20333d'
        rect(x-w//2,y-14,w,16,'553238')
        rect(x-w//2,y-13,2,14,'b45939')
        for i in range(4):
            u=x+int((i-2)*w/4)
            rect(u+2,y-10,w//4-2,8,'e38442')
            rect(u+3,y-10,w//4-4,5,'ffcb7a')
            rect(u,y-12,1,14,'392331')
        rect(x-w//2-4,y-1,w+9,4,col)
        rect(x-w//2-4,y-2,w+8,1,'c47c4d')
        for k in range(-w-3,w+4):
            t=abs(k)/(w+3)
            v=int(y-10-14*(1-t)**2-6*t**8)
            v2=int(y-9-7*t**6)
            ln(x+k,v,x+k,v2,'315561' if k%4 else '5a7770')
            rect(x+k,v2,1,3,col)
            pt(x+k,v,'d89958' if k<0 else '62807b')
        for s in [-1,1]:
            u=x+s*w
            ln(u,y-13,u+4*s,y-18,col,2)
            ln(u,y-13,u,y-5,'553338')
            e(u,y-4,2,3,'e4572e');pt(u-1,y-5,'ffce57')
        y-=19
    ln(x,y,x,y-19,'20333d',2)
    for j in range(3):e(x,y-7-4*j,3-j,1,'c38650')
tower(500,182,6)
tower(446,222,2)
tower(567,198,3)
# Stepping stone causeway with a warm light path and two flying eaves.
for i in range(32):
    y=182+int(83*i/31)
    x=int(501+21*sin(i*.23))
    u=9+int(i*.34)
    rect(x-u,y,u*2,3,'152b38');rect(x-u+1,y,2*u-3,1,'b37645')
    if i%3==0:
        for h in (-1,1):
            ln(x+u*h,y,x+u*h,y-9,'172d37',2)
            e(x+u*h,y-9,2,3,'ffae50')
# Near shore framed by a gnarled flowering tree.
for i in range(240):
    x=r(264,654)
    y=int(345-.29*(x-267)+16*cos(x*.042))
    e(x,y+r(-4,13),r(8,31),r(4,11),pick(['152639','152839','182937','1f3842','2a4441']))
    rect(x,y+10,12,79,'152937')
rect(446,330,194,32,'152937')
for i in range(680):
    x=r(256,642); y=int(344-.29*(x-267)+16*cos(x*.042))+r(-3,23)
    k=pick(['4d693b','af9137','987539','385d45','899044','dc9841'])
    ln(x,y,x+r(-5,4),y-r(2,10),k)
    if r(0,4)==1:e(x,y-7,1,1,pick(['ffd982','ffb650','e57243']))
def limb(points,w):
    for p,q in zip(points,points[1:]):
        ln(*p,*q,'172335',w)
        ln(p[0]-w//4,p[1],q[0]-w//4,q[1],'4b3340',max(1,w//3))
        ln(p[0]-w//3,p[1],q[0]-w//3,q[1],'8d493e',max(1,w//10))
        w=max(1,int(w*.78))
limb([(670,310),(620,247),(593,200),(609,139),(601,100),(553,81),(545,65)],46)
limb([(615,152),(579,119),(562,92),(495,73),(472,47),(425,38)],21)
limb([(587,127),(545,137),(499,105),(467,109)],10)
limb([(601,165),(635,112),(624,64),(589,41),(566,12)],22)
limb([(601,83),(535,51),(503,10)],15)
for x,y,w,h in [(610,76,64,43),(512,52,60,29),(441,21,75,25),(487,92,33,14),(549,117,35,15),(585,8,64,37),(626,146,33,30),(652,191,37,24)]:
    for j in range(135):
        xx=x+r(-w,w);yy=y+r(-h,h)
        if ((xx-x)/w)**2+((yy-y)/h)**2>1:continue
        e(xx,yy,r(5,17),r(3,11),pick(['832f3c','5b2d36','432839','a23738','772d3d']))
    for i in range(w*h):
        u=r(-w,w);v=r(-h,h)
        if (u/w)**2+(v/h)**2>1.08:continue
        t=int(3.2+sin(u*.21)*.9-1.4*v/h+r(-2,1)-.8*u/w)
        px=x+u;py=y+v
        rect(px,py,r(1,4),r(1,3),['5e2a3c','792e3d','aa383c','d14936','ed6939','ff924c','ffb54c','ffd26f'][min(7,max(0,t))])
for x,y in [(547,99),(564,110),(617,167)]:
    ln(x,y,x,y+30,'502235')
    rect(x-3,y+26,7,17,'562938')
    e(x,y+34,6,7,'cb352a');e(x,y+34,4,6,'f76d29');e(x,y+34,2,5,'ffce55')
    ln(x,y+42,x,y+50,'de3632')
for j in range(4):
    u=291+j*13; v=91-int(7*sin(j*1.07))
    ln(u-5,v-2,u,v+1,'455058');ln(u,v+1,u+3,v-2,'455058')
a.a.save(D/'firstlight.png')

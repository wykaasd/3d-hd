"""The far side of the jade. Original 640x360 pixel backdrop, no external assets."""
import ridge as art
from ridge import (pi, sin, cos, exp, sqrt, tau, ri, rf, choose, np,
                   color, rgb, line, rect, oval, poly, dash, dot, star, ramp, glow, shade, DEST)

W,H=640,360
art.start(W,H,"12213a")
g=art.g
ink="0d182b"
edge="26384c"
deep="11253b"
slate="284758"
moss="486568"
brass="905039"
amber="da8838"
gold="ffbc58"
light="ffe298"
mint="5df9df"
aqua="1bb9b6"
white="edfff3"

def sky():
    grad=[(0,"112348"),(59,"2b4978"),(113,"7b7798"),(159,"dc988f"),(199,"ffc583"),(271,"d97c71"),(360,"394159")]
    for (a,c),(b,d) in zip(grad,grad[1:]):
        for y in range(a,b):
            dash(0,y,W,ramp(c,d,(y-a)/(b-a)))
    for i in range(230):
        x=ri(0,639);y=ri(0,138)
        dot(x,y,choose(["fff7cd","80a4c8","adcde2","c2ffff"]))
        if rf()<.038:star(x,y,1,"d0e9fc")
    for i in range(35):
        x=ri(-7,640);y=ri(26,137)
        w=ri(17,121)
        for j in range(3):
            dash(x+ri(-15,15),y+ri(-4,6),w*rf(),(255,180,177,24))
    # Oversize pearl moon and its warm aureole.
    glow(520,67,129,125,"ffb963",.76)
    glow(520,67,64,64,"ffe59d",.79)
    oval(520,67,36,36,"ffe89e")
    oval(520,67,35,35,"fff8cf")
    for i in range(70):
        x=ri(-32,32)
        y=ri(-32,32)
        if x*x+y*y<860:
            dash(x+520,y+67,ri(1,4),choose(["fff0bd","ffebbd","fffeea"]))
    oval(529,60,21,21,(255,252,221,116))
    for j in range(9):
        dash(485+ri(-9,52),91+ri(-10,11),ri(22,86),(255,215,173,154))

def ridge_row(heights,shade1,shade2,trees=False):
    heights=[(-2,heights[0][1])]+heights+[(641,heights[-1][1])]
    ys=np.interp(np.arange(W),[p[0] for p in heights],[p[1] for p in heights])
    ys+=np.interp(np.arange(W),np.arange(0,W,6),art.random.integers(-5,5,len(np.arange(0,W,6))))
    for x in range(W):
        y=round(ys[x])+ri(-2,2)
        k="ffca94" if x>420 else "e59885"
        c=ramp(shade1,k,.19*max(0.,1.-abs(510-x)/100))
        shade=ri(-2,4)
        if ys[min(639,x+3)]-ys[x]>2:shade+=2
        cool=ramp(c,shade2,max(0,shade*.055))
        dash(x,y,0,c)
        line([(x,y+1),(x,360)],cool)
        if trees and rf()<.28:
            q=y-ri(2,9)
            poly([(x-2,y+4),(x,q),(x+1,y+4)],cool)
    # Horizontal atmospheric bands.
    ymin=round(min(ys))
    for y in range(ymin+45,360):
        dash(0,y,W,(*color(shade2),min(135,int((y-ymin-45)*1.4))))

def vapour(y,c,alpha,n=22):
    for _ in range(n):
        a,b=ri(0,648),y+ri(-18,21)
        r=ri(8,41)
        for i in range(ri(2,6)):
            oval(a+ri(-r,r),b,r*.76,ri(1,7),(*color(c),int(alpha*.42)))
        for i in range(ri(1,6)):
            dash(a-r+ri(-r,r),b+ri(-6,6),ri(22,119),(*color(c),alpha))

def pagoda(x,y,s):
    f=0
    for w in (21,17,14,11,8):
        py=y-(12*f+8)*s
        rect(x-w*s*.55,py,w*s*1.1,10*s,"373652")
        for j in range(-2,3):
            rect(x+j*w*s*.18,py+3*s,1,s*4,choose(["9c7561","e29461","ffde92"]))
        poly([(x-w*s,py-3*s),(x-w*s*.68,py-2*s),(x-w*s*.25,py-6*s),(x,py-9*s),
              (x+w*s*.25,py-6*s),(x+w*s*.68,py-2*s),(x+w*s,py-3*s),
              (x+w*s*.71,py+2*s),(x-w*s*.71,py+2*s)],"293855")
        dash(x-w*s*.75,py+2*s,w*s*1.5,"9b6763")
        f+=1
    line([(x,py-7*s),(x,py-15*s)],"1f314d")
    dot(x,py-15*s,"ffd584")

def abyss():
    ridge_row([(26,141),(56,91),(86,153),(118,118),(137,129),(178,85),(223,154),
               (394,146),(442,102),(500,149),(571,123),(601,157),(635,103)],
              "706d92","fac497",True)
    vapour(176,"ffe2ab",80)
    ridge_row([(13,161),(45,205),(92,163),(119,154),(131,123),(150,108),(163,131),
               (177,174),(250,181),(395,160),(413,118),(446,123),(456,141),(497,178),
               (551,147),(572,125),(616,161),(640,139)],"434e72","f2b69b",True)
    vapour(198,"ffc49a",96)
    pagoda(89,161,.81)
    pagoda(54,191,.51)
    pagoda(122,189,.4)
    pagoda(563,194,.46)
    ridge_row([(5,187),(28,223),(52,188),(77,169),(83,159),(97,159),(106,181),
               (125,185),(160,261),(267,213),(431,239),(464,161),(475,153),(502,222),
               (521,230),(561,188),(578,202),(618,116),(636,128)],
              "283753","efaf93",True)
    for p in [(79,167,116),(117,198,152),(581,190,633)]:
        a,b,c=p
        path=[(a+(c-a)*i/20,b+5*sin(pi*i/20.)+i*.8) for i in range(21)]
        line(path,"27324b",1)
    vapour(221,"ffd197",64,35)
    vapour(244,"fce1bc",48,33)
    ridge_row([(2,161),(17,143),(33,168),(43,240),(64,259),(74,278),(91,285),(103,261),
               (168,312),(392,281),(470,310),(506,235),(527,300),(560,273),(587,256),
               (616,206),(640,158)],"152e49","916988",True)
    # Cloud sea flows past the last crags.
    for j,c in enumerate(["fcb691","fbd19a","c29390","827b9a","5d6a89"]):
        y=260+j*16
        vapour(y,c,111,37)
        for i in range(8):dash(0,y+i,W,(*color(c),min(82,11*i)))
    for x,y in [(115,55),(101,49),(126,50),(137,57),(550,100),(567,94),(579,104)]:
        line([(x-5,y-2),(x-2,y-2),(x,y),(x+3,y-3),(x+5,y-3)],"272942")
    for x,y in [(73,175),(96,170),(111,189),(570,200)]:
        glow(x,y,15,9,"ff9966",.23)
    # Shallow snaking bands help the eye read the lower valleys as clouds.
    for x,y,w in [(54,211,82),(461,171,89),(323,238,149),(554,239,91),
                  (73,259,95),(522,282,139),(229,182,86),(410,265,103)]:
        for j in range(8):
            k=ri(1,7)
            u=x+ri(-w//2,w//2)
            b=y+ri(-7,8)
            for i in range(3):
                oval(u+i*k,b,3*k-i*k,k,(255,207,155,44))
            dash(u-21,b+k,ri(38,74),(255,229,178,126))

def platform():
    # Torn basalt at the cliff edge.
    for x in range(171,490,22):
        left=x-24;right=x+25
        y=226+ri(-9,12)
        poly([(left,y),(right,y),(right-11,293),(x,368),(left+14,318)],"102336")
        for i in range(5):
            px=x+ri(-24,12); width=ri(6,16)
            h=y+ri(41,89)
            p=[(px,y),(px+width,y),(px+width+2,y+26),(px+width,h),(px+4,h+12),(px-4,y+35)]
            poly(p,choose(["162535","1b263a","27394b","233043"]))
            line(p[:3],"364a58")
            line(p[3:5],"0e172b")
    # Stepped octagonal terrace.
    for j in range(4):
        y=242-j*9
        w=180-j*9
        p=[(320-w,y),(320-w+26,202-j*4),(320+w-25,202-j*4),
           (320+w,y),(320+w-21,y+14),(320-w+24,y+14)]
        poly([(x,v+7) for x,v in p],ink)
        poly(p,"324051")
        line(p[3:]+[p[0]],"60717a",2)
        line([(a,b+3) for a,b in p[3:]+[p[0]]],"152839")
    p=[(155,234),(186,190),(454,190),(485,234),(450,250),(190,250)]
    poly(p,"162c3d")
    # Canted floor pattern with foreshortened light strips.
    rows=[191,197,204,211,219,228,238,249]
    for j in range(len(rows)-1):
        y=rows[j]
        for i in range(-5,5):
            def to_screen(i,row):
                dy=row-193
                return round(320+i*(23+dy*.066)),row
            q=[to_screen(i,y),to_screen(i+1,y),to_screen(i+1,rows[j+1]-1),to_screen(i,rows[j+1]-1)]
            a=choose(["284052","23364d","273b50","2d4152"])
            if abs(i)<2:a="395464"
            poly(q,a)
            line(q[:2],"4c5d69")
            line(q[1:3],"0f2234")
    for i in range(9):
        y=250+10*i+i*i*.5
        w=68+6*i
        rect(320-w,y,w*2,11+i,ink)
        rect(320-w,y,w*2,4+i*.66,slate)
        dash(320-w,y,w*2,"778080")
        for s in (-1,1):
            x=320+s*w
            rect(x-9,y-4,19,14+i,deep)
            rect(x-9,y-4,11,12+i,edge)
            rect(x-9,y-4,18,6,"495d67")
            dash(x-9,y-4,17,"b69972")
        for _ in range(8):dash(ri(320-w,320+w),y+2,ri(1,7),"3a4e5e")
    for w,c in [(65,"8c7152"),(60,"dbab5d"),(56,"655f53"),(31,"817559")]:
        g.ellipse((320-w,226-w*.25,320+w,226+w*.25),outline=color(c))
    for j in range(12):
        a=j*tau/12
        x,y=320+59*sin(a),226+15*cos(a)
        poly([(x-4,y),(x,y-2),(x+4,y),(x,y+2)],"e7b764")

def foot(x,y,w):
    rect(x-w,y-7,w*2,8,ink)
    rect(x-w+1,y-6,w*2-3,6,"38475a")
    rect(x-w+3,y-5,w,4,"5f685c")
    dash(x-w,y-8,2*w,"b89966")
    dash(x-w,y-2,2*w,brass)

def censer(x,y,s=1):
    shade(x,y,18*s,6*s,120)
    def box(d,r,h,c):
        rect(x-r*s,y+d*s,2*r*s+1,h*s,c)
    for row in [(-5,13,6,ink),(-6,11,3,slate),(-7,12,2,amber),(-24,7,17,edge),
                (-26,11,4,ink),(-27,12,2,gold),(-30,10,4,brass),(-49,9,20,ink),
                (-48,7,17,"dd532d"),(-46,5,15,"ffab3d"),(-43,3,12,"ffe67f"),
                (-51,14,4,deep),(-53,11,3,slate),(-55,7,3,brass),(-58,5,3,gold)]:
        box(*row)
    for t in [-1,1]:
        line([(x+t*4*s,y-47*s),(x+t*4*s,y-31*s)],"853828",2)
        line([(x+t*4*s,y-23*s),(x+t*4*s,y-8*s)],"b8814b",1)
    oval(x,y-60*s,3*s,3*s,"f8ba55")
    glow(x,y-37*s,28*s,26*s,"ff862f",.7)
    glow(x,y-38*s,15*s,15*s,"ffdb69",.85)
    star(x,y-39*s,3,"ffda5e")

def diamond(x,y,w,h,a,b,c):
    poly([(x-w,y),(x,y-h),(x+w,y),(x,y+h)],a)
    poly([(x-w*.65,y),(x,y-h*.73),(x+w*.65,y),(x,y+h*.73)],b)
    poly([(x-w*.65,y),(x,y-h*.73),(x,y+h*.54)],c)

def crest(x,y,s,q=1.):
    """Curled flying eave cap."""
    for i,c in [(5,ink),(3,brass),(1,gold)]:
        path=[(x,y+i),(x+11*s,y-1+i),(x+20*s,y-6*q+i),
              (x+30*s,y-16*q+i),(x+35*s,y-26*q+i),(x+39*s,y-38*q+i)]
        line(path,c,6 if i==5 else 3)
    diamond(x+s*39,y-38*q,3,7,gold,amber,light)

def streamer(x,y,s,j):
    pts=[]
    for i in range(112):
        dx=i*s
        u=x+dx
        v=y+17*sin(i*.063-j*.4)+i*.19+j*10
        w=9*(1-i/137)+2
        pts.append((u,v))
        line([(u,v),(u,v+w)],"471c35")
        line([(u,v+1),(u,v+w-1)],choose(["a52e39","bf3c38","ad3235"]))
        dot(u,v+1,"fc8a3f")
        if i%7<3:dot(u,v+w-1,"f2b34d")
    line([(a,b+4) for a,b in pts[:58]],"df4730")

def gate_post(x,y,w,h,s):
    foot(x,y,w+8)
    foot(x,y-7,w+4)
    rect(x-w,y-h,w*2,h-14,ink)
    rect(x-w+2,y-h,w*2-6,h-14,slate)
    rect(x-w+6,y-h,w*2-13,h-14,deep)
    dash(x-w,y-19,2*w,amber)
    for i in [-w+3,w-5,-w+6]:
        line([(x+i,y-h),(x+i,y-17)],gold if i<0 else brass)
    n=5 if h>95 else 3
    for j in range(n):
        v=y-h+13+j*(h-39)/(n-1)
        diamond(x-1,v,w*.43,10,brass,gold,light)
        diamond(x-1,v,w*.25,6,ink,"208b88",aqua)
    for j in range(3):
        foot(x,y-h+4-j*6,w+1+j*4)
    diamond(x,y-h-32,w*.84,21,brass,light,amber)
    diamond(x,y-h-32,w*.63,17,ink,aqua,mint)
    star(x-2,y-h-39,3,mint)
    if h>100:
        crest(x+s*w,y-h+13,s)
        crest(x+s*w,y-h+22,s)
        line([(x,y-h-48),(x,y-h-59)],gold,2)

def seal():
    x,y=320,124
    def rim(r,c,width=1):
        g.ellipse((x-r,y-r,x+r,y+r),outline=color(c),width=width)
    for r,c,w in [(77,"495961",2),(75,amber,2),(73,gold,1),(71,edge,5),(67,brass,3),
                  (65,ink,11),(64,gold,1),(55,brass,2),(53,amber,1),(48,"48d7cf",2),
                  (43,"10505f",5),(41,"297371",2),(37,"4ea595",1),(28,"2d8689",2),
                  (23,"176677",2)]:
        rim(r,c,w)
    for j in range(64):
        t=j*tau/64.
        x1,y1=x+59*cos(t),y+59*sin(t)
        if j%8==0:
            diamond(x1,y1,5,8,brass,light,gold)
            diamond(x1,y1,3,5,"0d3349",aqua,mint)
        else:
            w=2 if j%2==0 else 1
            line([(x1-w*cos(t),y1-w*sin(t)),(x1+w*cos(t),y1+w*sin(t))],gold if j%2==0 else brass)
    for i in range(8):
        t=i*tau/8.
        q=[]
        for a,b in [(26,0),(41,5),(53,0),(41,-5)]:
            q.append((x+a*cos(t)+b*sin(t),y+a*sin(t)-b*cos(t)))
        line(q+[q[0]],"e6a54a")
        star(x+41*cos(t),y+41*sin(t),2,"73ebd7")
    for i in range(3):
        t=i*tau/3.+pi*.5
        a,b=x+69*cos(t),y+69*sin(t)
        oval(a,b,5,5,gold)
        oval(a,b,3,3,"19626e")
        oval(a,b,1,1,mint)
        glow(a,b,10,10,"2affd3",.45)
    glow(x,y,56,59,"22d9c6",.58)
    glow(x,y,36,37,"5dfce0",.66)
    for r in [17,24,27]:rim(r,"70ffe8")
    diamond(x,y,11,24,"074751",mint,"fffdcf")
    diamond(x,y,6,18,"96ffef","40bbb6","d1ffdc")
    star(x-3,y-6,4,"ffffff")

def gateway():
    for s in [-1,1]:
        for j in range(2):streamer(320+s*136,108,s,j)
        gate_post(320+s*126,210,12,78,s)
    # Vault across the lintel.
    oval(320,117,100,93,ink)
    oval(320,117,98,91,"394c59")
    oval(320,117,91,83,"755441")
    oval(320,117,88,79,ink)
    for j in range(36):
        t=j*pi/36.
        u,v=320+95*cos(t),117-89*sin(t)
        line([(u,v),(u-9*cos(t),v+9*sin(t))],amber,2 if j%3==0 else 1)
    for s in [-1,1]:
        for j in range(8):
            x=320+s*(j*10+5)
            rect(x-5,48,10,155,ink)
            rect(x-4,50,9,149,choose(["143041","163349","193845","1c3547"]))
            line([(x-3,50),(x-3,198)],"284555")
        for y in [58,84,157,180,197]:
            rect(320 if s>0 else 242,y,78,5,"17222f")
            rect(320 if s>0 else 242,y,77,2,"865334")
            for j in range(12):dot(320+s*(5+j*6),y+1,"dd9c43")
        line([(320+s*2,46),(320+s*2,199)],gold)
        line([(320+s*1,46),(320+s*1,199)],"73ffe8")
        gate_post(320+s*83,210,15,142,s)
    rect(220,36,201,14,ink)
    rect(223,35,195,10,slate)
    dash(222,34,197,gold)
    dash(223,43,196,amber)
    for s in [-1,1]:
        for i in range(10):diamond(320+s*(i*9+7),39,3,3,amber,light,light)
        crest(320+s*86,39,s,.68)
        # Fine bells tied to the flying eaves.
        for j in range(3):
            x=320+s*(109+6*j)
            y=44-6*j
            line([(x,y-5),(x,y+10)],amber)
            diamond(x,y+11,2,4,gold,brass,light)
            line([(x,y+14),(x+s,y+18)],"da4827")
    diamond(320,34,26,14,brass,light,gold)
    diamond(320,34,19,11,ink,"2d8088",aqua)
    diamond(320,34,5,9,"ffe183",white,mint)
    seal()
    for s in [-1,1]:
        # A gold stitch along the inner face of each threshold.
        for j in range(24):
            t=j/24.
            u=320+s*(59+12*sin(t*pi))
            dash(u,173+round(t*23),1,"d9893a")
        # A raised sill and three worn steps.
        for j in range(3):
            y=200+j*4
            a=62+j*4
            rect(320-a,y,2*a+1,4,ink)
            rect(320-a,y,2*a,2,slate)
            dash(320-a,y,2*a,"9b9a75")
            for k in range(-4,6):dot(320+k*13,y,"4c6562")
    glow(320,194,49,29,"25c3a4",.26)
    glow(320,216,36,12,"4afdc1",.21)

def summit():
    sky()
    abyss()
    platform()
    gateway()
    for s in [-1,1]:
        censer(320+s*110,241,.99)
        censer(320+s*67,297,.87)
        for i in range(42):
            x,y=320+s*ri(38,143),ri(169,280)
            dot(x,y,choose(["ce864a","e3a04e","ffca67"]))
        for i in range(32):
            dx=ri(8,54)
            y=ri(90,211)
            if rf()<.15:star(320+s*dx,y,1,mint)
            else:dot(320+s*dx,y,mint)
    for i in range(86):
        dash(ri(220,418),ri(214,243),ri(1,3),(164,251,208,54))
    for y in range(260,360):
        dash(0,y,W,(7,21,38,round((y-260)*1.63)))
    art.canvas.save(DEST/"summit.png")

if __name__=="__main__":
    summit()

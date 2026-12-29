"""Original 640 x 360 pixel art for Ahe's family home and the journey inventory."""
from pathlib import Path
from random import Random
from math import sin,cos, pi
from PIL import Image,ImageDraw
D=Path(__file__).resolve().parents[2]/'pixel'
rng=Random(139)
r=rng.randint
pick=rng.choice
def canvas(w,h):
    global a,b
    a=Image.new('RGBA',(w,h))
    b=ImageDraw.Draw(a)
def c(k):
    if type(k)==str:return '#'+k
    return k
def rect(x,y,w,h,k):
    if w<=0 or h<=0:return
    b.rectangle((x,y,x+w-1,y+h-1),fill=c(k))
def ln(x,y,u,v,k,n=1):b.line((x,y,u,v),fill=c(k),width=n)
def poly(pts,k):b.polygon(pts,fill=c(k))
def e(x,y,rx,ry,k):b.ellipse((x-rx,y-ry,x+rx,y+ry),fill=c(k))
def pt(x,y,k):b.point((x,y),fill=c(k))
ink='301d28';o='45242a';s='643332';dark='804035';wood='ae5e3b';light='e89a51';g='ffcf75';white='fff5c8'
def board(x,y,w,h,k=wood,style=0):
    rect(x,y,w,h,o)
    rect(x+1,y+1,w-2,h-2,k)
    rect(x+2,y+1,w-4,1,light if style==0 else 'c8774b')
    rect(x+1,y+h-3,w-2,2,dark)
    for j in range(w*h//39):
        xx,yy=r(x+2,x+w-3),r(y+2,y+h-3)
        rect(xx,yy,min(x+w-1-xx,r(1,12)),1,pick([dark,'c47440',k]))
def post(x,y,w,h):
    rect(x,y,w,h,ink)
    rect(x+2,y+1,w-4,h-1,dark)
    rect(x+3,y+1,2,h-1,'c57a43')
    rect(x+w-5,y+1,4,h-1,s)
    for i in range(h//4):
        xx,yy=r(x+3,x+w-3),r(y,y+h-1)
        rect(xx,yy,1,min(r(3,15),h+y-yy),pick([s,'aa5034',dark]))
    for yy in [y+6,y+h-16]:
        rect(x+1,yy,w-2,8,'352332')
        rect(x+2,yy+1,w-4,2,'675056')
        rect(x+3,yy+1,2,3,'c88948')
        pt(x+w-5,yy+3,g)
def jar(x,y,t=0,f=1):
    p=[['38455b','568b8a','94c1ad','f0eabc'],['692d2a','ac5436','de8345','ffca6c'],['563034','914a32','cb7138','ffd367'],['1b394c','255663','428f8a','84cbac']][t]
    w=int(7*f)
    h=int(w*1.24)
    for i in range(h*2):
        v=i/h-1.
        d=max(int(w*(1-v*v*.65)),int(.65*w))
        if i>h*1.75:d-=1
        yy=y-2*h+i
        rect(x-d,yy,d*2+1,1,ink)
        rect(x-d+1,yy,d*2-1,1,p[0])
        rect(x-d+2,yy,int(1.36*d),1,p[1])
        if i<h*1.47:rect(x-d+2,yy,max(2,d//2),1,p[2])
    e(x,y-h*2,w-1,3,ink); e(x,y-h*2-1,w-2,2,p[2]);e(x,y-h*2-1,w-3,1,p[0])
    rect(x-w//2,y-int(1.42*h),2,3,p[3]);rect(x-w//2+2,y-int(1.45*h),2,1,p[3])
    rect(x-w+1,y-h,2*w-2,1,p[2])
def pot(x,y,f=1):
    e(x,y+1,15*f,4*f,'713a2c')
    jar(x,y,3,f*1.6)
    for j in range(19):
        xx=x+r(-21,21)*f;yy=y-26*f-r(3,30)*f
        ln(x,y-26*f,xx,yy,'30493c')
        for i in range(4):
            q=xx+r(-5,5);t=yy+r(-4,5)
            e(q,t,r(2,5),2,pick(['274837','386039','55843d','779c3f']))
            rect(q-2,t-2,3,1,pick(['92b543','bcce57','62873b']))
        if j%3==0:
            e(xx,yy,3,2,'b6433d');rect(xx-1,yy-2,3,3,'ff9667'); pt(xx,yy-1,white)
def window(x,y,w,h):
    rect(x-7,y-7,w+14,h+17,s)
    rect(x-5,y-5,w+10,h+13,'5d3026')
    rect(x,y,w,h,'fff4ac')
    for i in range(240):
        xx=r(x+4,x+w-5);yy=r(y+12,y+h-2)
        if yy>y+28-9*cos(xx/12.):
            e(xx,yy,r(2,6),r(1,4),pick(['d4df81','aad56a','87b668','b1ce64','fff5a1','e4e579']))
    for xx in range(x,x+w,13):
        rect(xx,y,3,h,'ab5834');rect(xx+2,y,1,h,'ffd373')
        for yy in [y+6,y+h-19]:
            rect(xx,yy,13,2,dark);rect(xx,yy+10,13,2,dark);rect(xx+7,yy,2,10,dark)
    for xx in [x-3,x+w-1,x+w//2-2]:
        rect(xx,y-2,5,h+5,s);rect(xx+1,y,1,h,light)
    for yy in (y-5,y+h):
        board(x-8,yy,w+17,8)
def bed():
    x,y=60,122
    rect(x-4,y+3,144,105,'63332c')
    for i in [x,x+122]:post(i,y-12,12,111)
    rect(x+6,y,117,87,'833829')
    rect(x+7,y+1,115,75,'da8b52')
    board(x-3,y+68,140,20)
    for j in range(7):
        rect(x+j*18+4,y+73,15,10,s)
        rect(x+j*18+6,y+74,12,7,dark)
        pt(x+j*18+9,y+76,g)
    rect(x+10,y+3,112,69,'673733')
    rect(x+11,y+3,110,63,'ffe4a1')
    rect(x+13,y+6,105,58,'efc980')
    for i in range(14):
        rect(x+15+i*7,y+7,1,55,'e9b576')
    for j in range(2):
        u=x+20+j*49
        rect(u,y+5,43,17,'b26444');rect(u+1,y+4,40,15,'d28a61')
        rect(u+3,y+2,36,15,white);rect(u+5,y+3,32,2,'fffbcc')
        rect(u+6,y+10,28,3,'efcb91')
        rect(u+4,y+1,2,17,'f1ba64')
    for j in range(58):
        off=int(2*sin(j/13))
        rect(x+12+off,y+19+j,108,1,(['183549','234763','295878','297784','48a4a3','316f83'][j%6]) if j in [0,1,3,4,50,51,53,54] else '235d70' if j<49 else '153249')
    for i in range(14):
        xx=x+16+i*7
        rect(xx,y+25,2,r(30,45),pick(['286d7c','296372','1f5265']))
        rect(xx,y+69,1,7,'418388')
    for j in range(3):
        for i in range(7):
            xx=x+22+14*i+6*(j%2);yy=y+31+j*13
            poly([(xx,yy-4),(xx+5,yy),(xx,yy+4),(xx-5,yy)],'318e92')
            poly([(xx,yy-2),(xx+2,yy),(xx,yy+2),(xx-2,yy)],'6cb0a2')
            pt(xx,yy,'ffd582')
    for j in [y+21,y+61,y+64]:rect(x+12,j,107,1,'ebbd75')
    board(x+5,y-6,125,7)
def bowl(x,y):
    e(x,y+5,12,6,'6f382c');e(x,y+2,11,7,ink);e(x,y+2,10,6,'275375');e(x-1,y+1,9,5,'6397a3')
    e(x,y-1,11,5,'d0ded3');e(x,y-1,8,4,'b97342');e(x,y-1,7,3,white)
    for i in range(16):pt(x+r(-6,6),y+r(-3,0),pick(['fae99b','dcaf6a','fffce2']))
    rect(x-6,y+4,3,2,white)
def table(x,y):
    e(x,y+18,62,21,'72382d')
    for i in [x-44,x+33]:post(i,y-4,11,38)
    rect(x-50,y-17,100,44,ink);rect(x-48,y+10,96,14,s)
    for j in range(4):
        board(x-53,y-29+j*11,106,12,'c46e3b')
    board(x-55,y+14,110,8)
    e(x+4,y,39,13,o);e(x+4,y-1,38,12,'974b30');e(x+4,y-2,34,9,'703027')
    bowl(x-11,y-3)
    e(x+17,y,10,5,'f9db95');e(x+17,y,8,3,'675c34')
    for i in range(20):pt(x+r(10,23),y+r(-2,1),pick(['ee903d','c95229','acc04b','78a33d']))
    for i in range(2):ln(x+32+i*3,y+7,x+39+i*3,y-18,'ffd269')
    jar(x+14,y-11,0,1)
def dresser(x,y):
    for xx in [x,x+115]:post(xx,y-3,10,88)
    rect(x+5,y,114,76,ink)
    for j in range(4):
        for i in range(5):
            u=x+7+22*i; v=y+3+17*j
            board(u,v,21,16,pick(['88402c','984e2e','a85330']),1)
            rect(u+1,v+2,19,2,'713128')
            rect(u+7,v+3,8,4,'eabd73')
            rect(u+10,v+3,3,3,'8b462c')
            e(u+10,v+10,3,2,'46242a')
            rect(u+8,v+8,5,1,'ffc45d');pt(u+12,v+9,'e9aa4c')
    board(x-3,y-6,132,9)
    board(x,y+71,125,9,'90422d')
    for i in range(5):jar(x+14+i*21,y-5,i%4,1+(i%3)*.23)
def rug(x,y,w,h):
    rect(x,y,w,h,'532934')
    for f,k in [(2,'a43d36'),(5,'e69855'),(7,'6e302a'),(9,'df8b46'),(10,'9a4233'),(14,'b45137')]:
        rect(x+f,y+f,w-f*2,h-f*2,k)
    for i in range(x+17,x+w-15,11):
        for j in range(y+17,y+h-14,7):
            u=i+j%2*4
            ln(u-3,j,u,j+2,'cb683a');ln(u+1,j+1,u+3,j,'cb683a')
    for u in [x-4,x+w]:
        for j in range(y+2,y+h,3):rect(u,j,4,1,light)
def lamp(x,y):
    if y<130:rect(x-1,0,2,y-8,ink)
    rect(x-6,y-18,13,37,o)
    e(x,y,13,15,'6d2429');e(x,y-1,12,14,'cd362b');e(x,y,9,13,'ef5225');e(x,y,6,12,'ff9232');e(x,y,3,10,'ffd354')
    for j in [y-9,y-4,y,y+5,y+10]:
        rect(x-10,j,21,1,'b64b26')
    for j in [y-15,y+14]:
        rect(x-6,j,13,3,ink);rect(x-4,j+1,9,1,g)
    rect(x,y+16,1,5,light)
    for i in range(-2,3): rect(x+i,y+21,1,r(11,15),pick(['e7332a','ff7d2e','942428']))
def fern(x,y):
    ln(x,0,x,y,'45272a')
    for i in range(43):
        dx=r(-15,15)
        v=y-r(2,26)
        ln(x,y-32,x+dx,v,'465031')
        e(x+dx,v,2,5,pick(['4e642d','87923b','bca74c','b07e34','6a6929']))
    rect(x-4,y-30,9,5,'a02921')
    rect(x-4,y-28,9,1,'f47d33')

def room():
    canvas(640,360)
    rect(0,0,640,360,'251a26')
    for y in range(110,320,14):
        x=r(-97,0)
        while x<640:
            w=r(78,126)
            k=pick(['ad603e','b96b41','b36740','b26641','a85a38','b16038','b4663a'])
            rect(x,y,w,14,'66352c');rect(x+1,y+1,w-1,12,k)
            rect(x+1,y+1,w-1,1,'df8750');rect(x+1,y+12,w-1,1,'8e452d')
            for i in range(18):
                xx=r(x+2,x+w-4);yy=r(y+2,y+11)
                rect(xx,yy,min(r(1,26),x+w-xx-1),1,pick([k,k,'c77846','a55435','99482d']))
            for xx in [x+3,x+w-3]:
                for yy in (y+3,y+10):pt(xx,yy,'69372b')
            x+=w
    for y in range(122):
        rect(0,y,640,1,['a56b4a','ca8b58','e6ad6b','d79a5e','ca8651','b3754b'][min(5,y//21)])
    for i in range(1350):
        rect(r(0,640),r(0,118),r(1,4),1,pick(['c8844c','b57345','e2af65']))
    for i in range(5):
        board(0,i*12+72,640,12,'8f482d',1)
    board(0,81,640,9)
    for x in [0,22,177,311,448,599,621]:post(x,0,18,133)
    window(65,31,90,49);window(350,30,77,51)
    for i,x in enumerate([212,249,285]):
        rect(x-12,22,25,61,'78412f');rect(x-11,21,23,60,'f4cf87')
        rect(x-13,18,27,4,'63342c');rect(x-13,79,27,4,'63342c')
        ln(x-4,68,x+3,35,'627146')
        for j in range(7):
            u=x+r(-6,6)
            v=r(37,64)
            ln(x,v,u,v-4,'76713b');e(u,v-4,3,2,pick(['5d7749','8d8d49','967436']))
        e(x+3,32,4,4,['bc4435','87605b','d58833'][i]);pt(x+1,31,white)
        rect(x+6,69,3,5,'b14a28')
    board(0,9,640,13,s)
    board(0,0,640,11,dark)
    for x in [13,180,314,452,605]:
        for j in range(3):board(x-17+6*j,16+7*j,46-12*j,8)
    rug(233,147,189,98)
    bed();table(340,145)
    dresser(466,54)
    for x in [232,268]:jar(x,125,1,1.56 if x==232 else 1.16)
    for j in range(5):
        yy=130-j*4
        rect(388+j%2*3,yy,30,4,pick(['215361','5b453b','8a3035']))
        rect(390+j%2*3,yy+1,27,2,'f0bb78')
        rect(409+j%2*3,yy,2,4,'f6db94')
    for x in (476,518,559):fern(x,48+r(-5,4))
    for x in (31,174,321,453,608):
        lamp(x,61 if x!=321 else 36)
    # Iron stove, kettle and stacked firewood.
    rect(472,179,133,86,'65382d')
    for j in range(5):
        for i in range(5):
            x=469+i*27;y=171+17*j
            rect(x,y,27,17,'4a3030');rect(x+1,y+1,25,15,pick(['635254','705353','6d5149','805b4b']))
            rect(x+2,y+1,23,2,'a87b59')
    for u,v,k in [(469,160,'442930'),(471,159,'9b785b'),(474,157,'b9966a')]:
        rect(u,v,136-(u-469)*2,42,k)
    for i in range(120):rect(r(475,594),r(160,192),r(1,4),1,pick(['d4ac76','a8774d']))
    for w,h,k in [(29,15,ink),(26,12,'47343a'),(23,10,'21192b')]:e(518,178,w,h,k)
    e(518,172,21,13,'242332');e(515,168,18,10,'414154');e(513,163,17,6,'211d29')
    e(517,161,17,5,'636065');e(517,160,14,4,'777473');rect(511,154,12,6,ink)
    for x in [560,580]:jar(x,174+r(-6,5),r(0,3),1.18)
    e(518,231,23,21,o);rect(495,233,47,15,o);e(518,231,19,17,ink);rect(499,230,39,14,ink)
    for i in range(12):
        x=r(503,531)
        e(x,242,5,2,'ac3923')
        poly([(x-5,240),(x+1,r(219,236)),(x+5,241)],pick(['ff7c2b','f9b137','eb5121']))
    for i in range(3):
        for j in range(3-i):
            x=558+i*7+j*14;y=249-i*10
            ln(x,y,x+18,y-20,o,11);ln(x,y,x+19,y-21,dark,8)
            e(x,y,6,5,o);e(x,y-1,5,4,'d5874b');e(x,y-1,3,2,'9d502f')
    for x in [7,617]:
        for t in range(0,181,60):post(x,119+t,19,64)
    for x,y in [(58,161),(586,302),(197,304),(606,161)]:pot(x,y,1)
    for x,y in [(68,289),(102,287),(144,301)]:
        jar(x,y,r(0,3),2.46)
        e(x,y-45,16,5,'ad5433');e(x-1,y-46,14,3,'d8894c');rect(x-6,y-50,12,4,'855432')
    for j in range(6):
        x=259+j*22
        board(x,309,22,51,'975033',1)
    for x,w in [(0,267),(384,256)]:
        for j in range(5):board(x,304+j*11,w,11,'6c3433',1)
        for j in range(0,w,14):
            rect(x+j,320,8,40,'402437');rect(x+j,320,1,40,'6a3941')
        board(x,308,w,9,wood)
        for j in range(3):pot(x+r(12,w-12),353,r(1,2))
    for x in [252,384]:post(x,276,14,73);lamp(x+7,290)
    # Warm dappled pools of morning light, quantized for the pixel grid.
    for x in range(640):
        for y in range(360):
            rgb=a.getpixel((x,y))
            shade=max(0,abs(x-320)/320-.55)*.73+max(0,y-267)*.0036
            if y<60:shade+=.31*(1-y/60)
            if y>113:shade+=.29*max(0,1-abs(y-118)/32)
            shade=int(20*shade)/20
            sunlight=0
            for start in [65,350]:
                v=x-start-.47*(y-60)
                if y>50 and 0<=v<=85:
                    sunlight+=.11+.12*(v%13>4)+.11*(y>115 and (y+x*.015)%36<29)
                    sunlight*=max(0,1-max(0,y-147)/169)
            glow=max(0,1-((x-516)**2+(y-237)**2)**.5/89)**2
            vals=[max(0,min(255,round(rgb[i]*(1-shade*.67)+shade*[3,8,26][i]+sunlight*[136,115,49][i]+glow*[116,47,1][i]))) for i in range(3)]
            a.putpixel((x,y),(*vals,255))
    a.save(D/'home.png')
    canvas(640,360)
    rect(0,0,640,360,'000000')
    rect(41,141,559,162,'ffffff');rect(277,300,95,54,'ffffff')
    for h in [(32,132,174,97),(278,130,125,55),(452,141,155,124),(27,246,186,62),(546,276,57,33),(414,134,66,16)]:
        rect(*h,'000000')
    a.save(D/'home_walk.png')
if __name__=='__main__':room()

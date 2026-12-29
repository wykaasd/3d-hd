"""Qinghe brush & paper district, the Indigo yards and the foundry.
Dimensions are in the same native x/z as the original three bridges.
This module only emits geometry. Paths use the plan at the bottom.
"""
from pathlib import Path
from math import sin,cos,pi,tau,sqrt
from random import Random
from functools import lru_cache
import numpy as np
from PIL import ImageFont
import orchard

@lru_cache(None)
def strokes(char):
    # Convert ink to horizontal inlaid runs once, offline. Chinese signs work
    # in the portable edition without external fonts or runtime text sprites.
    fonts=['C:/Windows/Fonts/simkai.ttf','C:/Windows/Fonts/msyhbd.ttc',
           '/usr/share/fonts/opentype/noto/NotoSerifCJK-Regular.ttc']
    f=ImageFont.truetype(next(fn for fn in fonts if Path(fn).exists()),36)
    g=f.getmask(char,mode="L")
    a=np.array(g,dtype='u1').reshape(g.size[::-1])
    marks=[]
    for row,pixels in enumerate(a):
        ends=np.where(np.diff(np.r_[False,pixels>77,False]))[0]
        for x0,x1 in ends.reshape(-1,2):
            marks.append(((x0-a.shape[1]/2)/36,(x1-a.shape[1]/2)/36,(a.shape[0]/2-row)/36))
    return marks

def ink(model,char,x,y,z,h,color):
    for l,r,top in strokes(char):
        a,b=x+l*h,x+r*h
        u=y+top*h
        v=u-h*.029
        model.quad((a,u,z),(b,u,z),(b,v,z),(a,v,z),color,'gold')

def ink_sign(model,x,y,z,width,height,text,color='ffcf72',back='174747'):
    for dz,extra,col,mat in [(0,4,'46252a','wood'),(1.6,1.8,'dfaa54','gold'),(2.7,0,back,'wood')]:
        model.box(x,y,z+dz,width+extra,height+extra,2.1,col,mat)
    size=min(height*.96,(width-6)/len(text))
    for i,c in enumerate(text):
        ink(model,c,x+(i-(len(text)-1)/2)*size,y,z+3.92,size,color)
    for d in (-1,1):
        for j in (-1,1):
            model.box(x+d*(width/2-.9),y+j*(height/2-.92),z+4,1.64,1.67,.35,color,'gold')

rng=Random(411288)
U=rng.uniform
pick=rng.choice
INK='422832'
OAK='815035'
LAC='9d382b'
BRASS='ce9645'
JADE='23736b'
PARCH='f0d7a6'
INDIGO='254669'
RIM='e4b660'

def slab(a,y,b,c,d,col,mat='stone'):
    B((a+c)*.5,y-1.,(b+d)*.5,c-a,2,d-b,col,mat)

def raised_tree(x,y,z,h,r,key):
    G('hide_yardtree_%d_%d'%(x,z))
    t.tree(x,z,h,r,key,False)
    if y:w.shift_group(m.current,y)
    for a in range(4):
        px=x+U(-r*.6,r*.6)
        pz=z+U(-r*.43,r*.43)
        t.cluster(px,y+5,pz,r*U(.19,.37),'mint',False)
        orchard.floor_rosette(m,px,y+.41,pz,7,rng,'fern',7)

def ivy(x,y,z,span,length):
    for j in range(9):
        a=x+span*(j-4)/8
        prev=(a,y,z)
        n=max(3,round(U(.25,1.)*length/3.))
        for i in range(n):
            p=(a+4*sin(j+.38*i)+.13*i,y-3*i,z+1.6*sin(.5*i)+1.8)
            if i:L(prev,p,.5,'4c6336','grass')
            prev=p
            for d in (-1,1):
                t.blade(*p,d*U(1.2,4),U(.1,1.7),-U(2,4.2),U(1.25,2.2),pick(['476e42','72963e','979f39','739758','a5b84f']),'grass')

def trims(x,z,wid,h,cloth,base=0.):
    # Individually painted bays. Flaking plinth, repeated wooden lattice,
    # a blue-green lintel and raised copper nails are separate surfaces.
    B(x,base+4,z,wid,8,7,'746a66','slate')
    B(x,base+11,z+1,wid,6,4,'623736','wood')
    B(x,base+h-4,z+1,wid+5,9,6,cloth,'brocade')
    B(x,base+h-9,z+1,wid+3,1.4,6,BRASS,'gold')
    count=max(2,int(wid/40))
    for i in range(count):
        u=x+wid*((i+.5)/count-.5)
        t.lattice(u,base+(h+4)/2,z+2,wid/count-6,h-26,i%3,False)
        t.panel(u,base+8,z+3.62,wid/count-4,3,cloth,'brocade')
    for i in range(count+1):
        a=x+wid*(i/count-.5)
        t.column(a,base,z+4,h,2.42,INK)
        t.dougong(a,base+h,z+6,10)
        if i in [0,count]:t.lamp(a,base+h-19,z+13,5.23,'ed5421',False)

def billow(x,y,z,width,h,color,offset=0):
    # Dip dyed strip. A woven edge, two resist stripes and an irregular hem.
    def at(u,v,extra=0.):
        s=sin(u*6.28+offset+.87*v)
        return (x+u*width,y-v*h+.84*s*v,z+.7*sin(8*u+v)+s*3.1*v+1.9*v*v+extra)
    for i in range(6):
        a,b=i/6-.5,(i+1)/6-.5
        for j,k in zip((0,.12,.32,.61,.83,.854,.91,.944),(.12,.32,.61,.83,.854,.91,.944,1)):
            tone='e9c698' if j in [.83,.91] else t.tint(color,8*cos(a*6)+11*k)
            Q(at(a,j),at(b,j),at(b,k),at(a,k),tone,'silk')
    for d in (-1,1):L(at(.49*d,0,.2),at(.49*d,1,.2),.58,PARCH,'silk')
    for j in range(6):
        p=at((j-2.5)/6,1)
        L(p,(p[0]-.6,p[1]-U(1.7,4),p[2]+.19),.57,'c28d50','silk')

def gable(x,y,z,wid,d,h,roof,wall='dfd8bd'):
    # White gable walls rise in three steps from each side of the ridge.
    B(x,y+h/2,z-d/2,wid,h,d,wall,'plaster')
    B(x,y+5,z-d/2,wid+1,10,d+1,'827570','slate')
    for side in [-1,1]:
        u=x+side*wid*.5
        for i in range(5):
            high=h+14+11*(2-abs(i-2))
            b=z-(i+.5)*d/5
            B(u,y+high*.5,b,6,high,d/5+.46,wall,'plaster')
            B(u,y+high+1,b,8,3,d/5+3,'3d4751','roof')
            B(u,y+high-2,b,7,1.63,d/5+2,'9a7952','wood')
            B(u,y+high+4,b,3,3,d/5+1,'476573','roof')
        B(u,y+h-6,z+4,6,18,4,'596770','slate')
    for side in [-1,1]:
        mid=z-d/2
        n=int(wid/6)
        def tile(u,v,j=0):
            return x+(u/n-.5)*wid,y+h+27*(1-v)**1.4+j,mid+side*v*(d/2+8)
        for i in range(n):
            for j in range(5):
                a,b=j/5,(j+1)/5
                Q(tile(i,a),tile(i+1,a),tile(i+1,b),tile(i,b),t.tint(roof,U(-12,12)),'roof')
                L(tile(i,a,.5),tile(i,b,.5),1.4,t.tint(roof,39),'roof')
            B(x+((i+.5)/n-.5)*wid,y+h-1,mid+side*(d/2+7),wid/n,3.3,4,'31404c','roof')
        B(x,y+h-3,mid+side*(d/2+5),wid,2,5,BRASS,'wood')
    B(x,y+h+28,z-d/2,wid+6,4.6,5.4,'536068','roof')

def smithy(x,z):
    """Low forge with a firebrick lining, slag pot and horned anvil."""
    rng=Random(413)
    u=x-73
    v=z-85
    for i in range(15):
        for j in range(8):
            B(x-93+j*25+(i%2)*11,.65,z-5-8.7*i,24.1,.82,8.45,
              t.tint('73605b',rng.uniform(-24,16)),0,'slate')
    B(u,13,v,49,26,43,'372a30','slate')
    for j in range(6):
        for i in range(5):
            for a in range(2):
                c=t.tint('864337',rng.uniform(-28,20))
                if a==0:B(u-20+10*i,2+4.6*j,v+21,9.4,4.3,4,c,'slate')
                else:B(u+24,2+4.6*j,v-18+9*i,4,4.4,8.5,c,'slate')
    for a in [-1,1]:
        B(u+21*a,29,v,6,5,45,'bc794c','stone')
        B(u,29,v+21*a,45,5,6,'ac6a4c','stone')
    B(u,26,v,34,3,33,'b22b19','glow')
    for i in range(86):
        a,b=rng.uniform(-16,16),rng.uniform(-16,16)
        peak=max(0,15-abs(a)-abs(b))
        c=rng.choice(['fec344','ffa420','ff7425','fb481d'] if peak or rng.random()>.52 else ['372528','533033'])
        E(u+a,28,v+b,2.9,2.8+rng.random()*peak,2.8,c,6,3,'glow' if c.startswith('f') else 'slate')
    L((u+1,35,v),(u+24,33,v+10),2.6,'ffd062','glow')
    for d in [-1,1]:
        C((u+18,34,v+9+d*1.7),(u+38,35,v+16-d*3),.91,'2c2831',6,None,'gold')
    m.light(u+8,48,v+1,'ff6726',104,1.46)
    v=z-29
    C((u,0,v),(u,16,v),16,'834332',12,14,'wood')
    for i in [4,13]:C((u,i,v),(u,i+2,v),16,'393039',12,None,'gold')
    for y,wid,h in [(17,20,3),(22,12,8),(28,22,6),(31,23,1.3)]:
        B(u,y,v,wid,h,12,'9797a0' if y==31 else '444052','gold')
    C((u+9,29,v),(u+24,30,v),4.1,'828391',8,.45,'gold')
    B(u-3,34,v,7,5,11,'4a4856','gold')
    L((u-3,34,v),(u+9,34,v+13),2.2,'ae6b48','wood')
    for j in range(5):
        L((x-96+3*j,1,z-52),(x-94+4*j,47+j*2,z-63),2,'595764','gold')
    G('hide_lid2')
    for k in range(14):
        B(u,64+6*k,z-94,22,5.9,22,t.tint('754a47',rng.uniform(-16,12)),'slate')
    for h,r in [(126,25),(143,27),(149,25)]:
        B(u,h,z-94,r,5,r,'413a3c','slate')
    B(u,152,z-94,17,.63,17,'221f2b','solid')
    G('hide_room_body2')

def studio(x,z,index):
    # Walk-in rooms. The roof and street fascia withdraw on approach.
    name=['双鱼染坊','停云书局','东炉铁铺'][index]
    shade=[INDIGO,JADE,LAC][index]
    roof=['dusk','reed','rust'][index]
    G('hide_room_body'+str(index))
    B(x,36,z-133,210,74,6,'d6b991','plaster')
    for side in (-1,1):
        B(x+side*103,35,z-65,5,72,133,'c6a780','plaster')
        B(x+side*98,8,z-65,5,16,132,OAK,'wood')
        for j in range(6):
            B(x+side*99,37,z-10-23*j,6,74,4,INK,'wood')
    for i in range(16):
        B(x+(i-7.5)*12.5,.19,z-65,12.08,.8,130,t.tint('a36b4c',U(-13,15)),'wood')
    if index==2:smithy(x,z)
    else:B(x,.77,z-61,85,.19,71,shade,'silk')
    for j in (-1,1):
        if index==2 and j<0:continue
        if index!=2:
            B(x,.926,z-61+j*32,83,.15,2.4,'e8b65c','gold')
            B(x+j*39,.937,z-61,2.3,.17,63,'e8b65c','gold')
        B(x+j*70,15,z-60,39,30,85,OAK,'wood')
        B(x+j*70,31,z-60,43,2,89,INK,'wood')
        for k in range(4):
            a=x+j*69
            b=z-29-19*k
            if index==0:
                for q in range(4):C((a-14,35+q*4,b),(a+14,35+q*4,b),2.6,pick(['3e65a5','d8ac67','4c918d','e96b53']),7,None,'silk')
            elif index==1:
                for q in range(4):
                    B(a+U(-3,3),34+q*2.7,b,17,2.4,11,pick(['325175','c78348','e1dac2']),'wood')
                    B(a-2,35.31+q*2.7,b,7,.28,10,'e5c58e','plaster')
            else:
                B(a,34,b,19,1.75,3,'858894',.23,'gold')
                B(a+11,34,b+2.6,8,2.3,3.4,'713732','wood')
    trims(x,z-128,194,71,shade)
    for a in (-73,73):
        t.lamp(x+a,58,z-84,7.6,'ff872f',True)
        L((x+a,69,z-130),(x+a,70,z-84),2.8,INK,'wood')
    B(x,11,z-110,79,22,22,'683b33','wood')
    B(x,23,z-110,84,3,28,'ab7448','wood')
    t.vase(x-28,25,z-106,6,JADE)
    B(x+15,25,z-110,20,.63,13,PARCH,'plaster')
    for side in (-1,1):
        if index==2 and side<0:continue
        for j in range(3):
            a=x+side*80
            b=z-24-j*33
            if index==1:
                B(x+side*89,50,b,17,38,32,'3a2d31','wood')
                for k in [0,1]:
                    for n in range(6):
                        h=U(8,15)
                        X=x+side*80
                        Z=b-12.5+5*n
                        B(X,34+17*k+h/2,Z,11,h,4.7,pick(['285167','694437','ae5a35','bb8a57','405147']),'wood')
                        B(X-side*5.6,39+17*k,Z,1,6,1.89,'f4cf91','plaster')
                    B(a,33+17*k,b,15,1.6,32,'c47744','wood')
            if index==0:
                B(x+side*90,61,b,2.2,2.2,33,'513032','wood')
                for k in range(5):
                    c=pick(['eba354','3e8b87','9e3646','a05b82','234f88'])
                    C((a,40+6*k,b-11),(a,40+6*k,b+11),3.6,c,7,None,'silk')
                    C((a,40+6*k,b+11),(a,40+6*k,b+13),1.8,PARCH,6,None,'wood')
            if index==2:
                B(a,53,b,4,3,32,'7a5439','wood')
                for k in [-8,8]:
                    B(a-side*4,48,b+k,2,31,3,'bb8e48','wood')
                    B(a-side*4,61,b+k,7,7,13,'697886','gold')
                    B(a-side*4,61,b+k+6,7.5,8,3,'bec0b1','gold')
    landscape(x,50,z-116,31,42,14+index)
    m.light(x,61,z-73,'ffb66a',143,1.12)
    G('hide_lid'+str(index))
    for j in [-1,1]:
        u=x+73*j
        B(u,35,z-1,58,71,4,'dbc9a1','plaster')
        trims(u,z,59,72,shade)
        t.column(x+j*42,0,z+6,72,3.4,INK)
        t.lamp(x+j*42,50,z+12,6.7,'ef541d',True)
    B(x,66,z+3,216,12,9,shade,'brocade')
    t.sign_ink(x,65,z+14,90,20,name,back=shade)
    if index==1:
        h=t.hall(x,z-13,76,185,107,51,'dusk','',1,True)
        t.roof(x,h,z-68,214,139,42,'smoke',1)
        B(x,85,z-64,210,3,125,'6c3431','wood')
        for i in range(15):B(x+(i-7)*14,92,z-3,2,14,2,'ab5340','wood')
        B(x,98,z-3,203,2,3,'fac676','wood')
    t.roof(x,74,z-65,234,166,34 if index!=1 else 21,roof,1)
    if index==0:
        for j in [-1,1]:billow(x+j*79,65,z+14,19,42,INDIGO)
    if index==2:
        for j in [-1,1]:ivy(x+j*83,71,z+10,26,28)

def dye_yard():
    G('hide_laundry')
    # A pair of dye vats and a rocking timber dipping rack.
    for i in range(4):
        x,z=1426+(i%2)*54,492+(i//2)*58
        for a,b,r,c in [(0,25,20,'7d4632'),(4,6,20.4,INK),(19,22,20.5,'433239'),(25,26,20.8,'d39b59')]:
            C((x,a,z),(x,b,z),r,c,17,None,'wood')
        t.circle(x,26.3,z,18.6,0,[INDIGO,'a94856','3e8276','79659a'][i],18,'silk')
        L((x-17,24,z),(x+23,53,z+8),2.18,'cea975','wood')
    for row,(x,z,n,h) in enumerate([(1445,274,5,75),(1681,486,6,57),(1745,272,4,65),(2386,570,4,53)]):
        G('hide_dyeRack'+str(row))
        for side in (-1,1):
            u=x+side*n*12
            C((u,0,z),(u,h+5,z),2.2,OAK,7,None,'wood')
            L((u,26,z),(u,0,z+11),2,OAK,'wood')
            B(u,3,z,9,6,9,'676c6f','stone')
        B(x,h,z,n*24+12,2.6,2.6,'c29858','wood')
        for j in range(n):
            color=pick(['27627b','8b3f49','d6923c','25675e','c66a43','46477d'])
            billow(x+(j-(n-1)/2)*24,h,z,22,h-U(8,24),color,j+1.7)
    for j in range(4):
        x=1756+j*24
        t.vase(x,0,519,U(8,12),pick([INDIGO,'a84a3c',JADE]))
    G('hide_laundry_pole')
    for side in [-1,1]:t.column(1582+side*74,0,332,75,2.5,INDIGO)
    t.cord((1508,74,332),(1656,74,332),6,10,5)
    for i in range(3):
        u=1385+i*166
        G('hide_indigoWall'+str(i))
        if i==1:continue
        gable(u+42,0,195,113,106,60,'375a6b')
        trims(u+42,195,108,57,'264c6e')
        ivy(u+5,56,209,43,48)

def gallery():
    # Open red reading hall on a stone forecourt. Paper scrolls dry in the sun.
    G('hide_openLecture')
    x,z=2094,503
    B(x,2,z,220,5,99,'81766c','slate')
    B(x,5,z,225,3,104,'d1bc91','stone')
    for i in range(6):
        u=x+38*(i-2.5)
        for s in (-1,1):
            t.column(u,6,z+41*s,67,3.33,LAC)
            t.dougong(u,70,z+41*s,16)
        if i<5:
            B(u+19,37,z-42,35,60,4,'d5caaa','plaster')
            # Narrow black-ink mountain painting between the posts.
            landscape(u+19,40,z-39,32,53,2+i)
            B(u+19,13,z+8,30,12,13,INK,'wood')
            B(u+19,20,z+8,33,2,15,'ba8057','wood')
            B(u+20,21.4,z+8,17,.68,9,PARCH,'plaster')
            t.vase(u+9,21,z+8,2,INK)
    B(x,70,z+42,207,7,5,'255150','brocade')
    t.roof(x,76,z,248,137,36,'reed',1)
    t.sign_ink(x,65,z+48,63,18,'讲堂')
    for s in [-1,1]:t.lamp(x+s*80,52,z+53,6,'ff9a4e',True)
    # A towering open bell cage and layers of raised ceramic caps.
    x,z=2233,150
    for j in range(3):
        r=61-j*9
        y=7+j*53
        B(x,y-4,z,r*2,8,r*2,'71655a' if not j else OAK,'slate' if not j else 'wood')
        for a in [-1,1]:
            for b in [-1,1]:
                t.column(x+a*r*.73,y,z+b*r*.73,47,3.4,'85312b')
                t.lamp(x+a*r*.73,33+y,z+b*r*.73+5,4,'db4b2a')
        if j==1:
            C((x,y+8,z),(x,y+38,z),20,'998451',15,12,'gold')
            C((x,y+6,z),(x,y+11,z),23,'cfa352',15,None,'gold')
        t.roof(x,y+48,z,r*2+38,r*2+32,46 if j==2 else 19,'king',1)
    C((x,204,z),(x,234,z),4,'e8b853',8,.1,'gold')
    for u in (1835,2209):
        G('hide_bookwall'+str(u))
        for i in range(5):
            b=255+i*31
            B(u,6,b,13,12,31,'868581','slate')
            B(u,21,b,8,31,31,'e3d6bf','plaster')
            B(u,38,b,12,3,31,'485165','roof')
            if i%2:t.lamp(u,42,b,4,'fc9060')
        ivy(u,31,412,11,20)

def landscape(x,y,z,width,h,seed):
    r=Random(seed)
    for i in [-1,1]:B(x,y+i*h*.5,z,width+4,2,2.2,INK,'wood')
    B(x,y,z,width,h,.55,'f7e7bd','plaster')
    t.panel(x+width*.29,y+h*.26,z+.41,3,4,'b73122','wood')
    for j,color in enumerate(['98aaa0','567c78','345556']):
        last=0
        foot=y-h*.484
        for k in range(22):
            a=x+width*(k/22-.5)
            b=a+width/22
            u=foot+h*(.52-.155*j+.093*sin(.41*k+j*12)+r.random()*.076)
            if not k:last=u
            q=z+.452+j*.19
            Q((a,foot,q),(b,foot,q),(b,u,q),(a,last,q),color,'wood')
            last=u
    for k in range(7):
        a=x+width*r.uniform(-.46,.46)
        top=y+r.uniform(-.29,-.12)*h
        for j in range(3):
            u=width*.04*(j+1)
            b=top-j*.043*h
            m.tri((a-u,b,z+1.1),(a+u,b,z+1.1),(a,b+h*.09,z+1.1),'253c39','wood')

def furnaces():
    # Open copper foundry. Different roof pitches, flue pots, suspended casting
    # bells and an orange firebox. Irregular courses support a beaten hood.
    x,z=2591,471
    G('hide_copperHall')
    for a,s in [(-175,1),(-5,1),(132,.72)]:
        X=x+a
        for j in range(11):
            r=(45-j*1.6)*s
            count=14
            for i in range(count):
                phi=tau*(i+.5*(j%2))/count
                if 0<phi<pi and j<4 and abs(cos(phi))<.41:continue
                B(X+r*cos(phi),5.5+j*9,z+r*sin(phi),8,8.62,r*tau/count*.98,t.tint('875749',U(-16,19)),-phi,'slate')
        for y,r,d in [(99,33,7),(106,19,34),(140,21,5)]:
            C((X,y,z),(X,y+d,z),r*s,'654540',15,None,'slate')
            C((X,y+d,z),(X,y+d+2,z),(r+1)*s,'353545',15,None,'gold')
        B(X,15,z+36*s,r*1.3,29,6,'e03a19','glow')
        for k in range(8):
            E(X+U(-11,11),4,z+42*s,U(2,6),U(4,16),5,pick(['fe8520','ffca44','ca3218']),6,3,'glow')
        m.light(X,23,z+56,'ff711e',95,.91)
    for x in [2297,2510,2672]:
        for a in (-1,1):
            B(x+a*30,33,305,5,66,6,INK,'wood')
            L((x+a*29,49,305),(x+a*15,64,305),4,OAK,'wood')
        B(x,65,305,78,7,7,OAK,'wood')
        C((x,41,305),(x,65,305),1.4,INK,6,None,'gold')
        for y,r,h in [(9,21,5),(14,18,26),(40,14,3),(43,5,7),(19,19,2),(34,16,2)]:
            C((x,y,305),(x,y+h,305),r,'ba8038' if h<9 else '688476',14,r*.78 if h>12 else r,'gold')
        for j in range(3):
            for i in range(6):
                angle=pi*i/5
                E(x+(17-j)*cos(angle),24+j*3.5,305+(17-j)*sin(angle),1.24,1.24,1.24,RIM,5,2,'gold')
    x=2738
    G('hide_forgeWall')
    for z in range(67,670,24):
        B(x+59,54,z,65,110,24,'575b69','slate')
        B(x+59,113,z,77,8,23,'828183','stone')
        if z%48==19:B(x+29,124,z,10,17,22,'575961','slate')
    G('hide_eastentry')
    for d in [-1,1]:
        t.column(2484+78*d,0,583,86,5,'853632')
        t.dougong(2484+78*d,83,583,23)
        t.lamp(2484+60*d,62,588,8,'ff7e26',True)
    B(2484,78,583,185,12,14,'344452','brocade')
    t.roof(2484,90,583,226,56,31,'rust',1)
    t.sign_ink(2484,77,595,71,21,'铸钟巷')

def east_river():
    G('land_oldRiver')
    w.rubble(1368,3100,675,-26,-.3)
    for a,b in [(1301,1468),(1551,1917),(2023,2489),(2572,3000)]:
        w.railing((a,0,674),(b,0,674),True,32)
    for a,b in [(1330,1468),(1551,1917),(2023,2489),(2572,3000)]:
        w.railing((a,0,916),(b,0,916),False,37)
    for x,rise,width,timber in [(1510,9,36,True),(1970,29,49,False),(2530,12,38,True)]:
        w.moon_bridge(x,rise,width,timber)
        for j in (-1,1):
            a=x+(width-2)*j
            if x==1510:
                for b in (705,864):
                    B(a,40,b,4,74,4,'613a32','wood')
                    billow(a,75,b,22,39,'1d5772',j)
            if x==2530:
                for z in [679,907]:
                    B(a,27,z,5,55,5,INK,'wood')
                    t.lamp(a,44,z+6,6.4,'ff9420',True)
                for b in range(2):
                    t.cord((a,55+b*3,679+b*114),(a,58-b*3,793+b*114),6,12,3.1)
    for x,z,clr,rig in [(1675,760,INDIGO,True),(1810,836,'aa5635',False),(2248,776,'6a7e64',True),(2675,827,'994733',False)]:
        w.skiff(x,z,122,clr,rig)
    for x,z in [(1375,831),(1600,846),(1881,732),(2080,853),(2386,776),(2654,736)]:
        G('hide_float'+str(x))
        for j in range(23):
            u=x+U(-52,52)
            v=z+U(-32,32)
            t.circle(u,-19.4+U(0,.52),v,U(2,9),0,pick(['468366','5a9c67','38685f']),8,'leaf')
            if j%5==0:
                for k in range(7):t.blade(u,-19.,v,5*cos(k*.9),5*sin(k*.9),6,2.2,'ffcaa5','leaf')
                E(u,-15,v,2.4,3.8,2.4,'ffac4b',6,3,'glow')
    for x in [1375,1640,1890,2101,2266,2390,2650]:
        for z in [663,928]:
            G('hide_Quay%d_%d'%(x,z))
            t.standing_lamp(x,z,44,True)
            t.vase(x+17,0,z,7,JADE)
            if z>900:t.chest(x+35,0,z+1,17,.04)
    # A riverside tea veranda framed by a creeper on only one end.
    G('hide_veranda')
    x,z=1800,546
    for j in range(5):
        for s in [-1,1]:
            t.column(x+33*(j-2),0,z+32*s,57,2.47,OAK)
        if j<4:t.lamp(x+33*(j-1.5),45,z+32,4.7,'d6431e')
    t.roof(x,58,z,171,92,36,'dusk',1)
    for a in [-33,33]:
        B(x+a,15,z,32,3,21,'894734','wood')
        B(x+a,7,z,16,14,13,'67312b','wood')
        t.vase(x+a,17,z,3,JADE)
    ivy(x-48,54,z+45,44,44)

def build(town,water):
    global t,m,w,G,Q,B,C,L,E
    t,w=town,water
    m=t.m
    G,Q,B,C,L,E=m.group,m.quad,m.box,m.tube,m.beam,m.ell
    G('land_EastPaving')
    slab(1368,-.36,-510,3210,675,'617453')
    w.paved(1368,221,1794,597,.01,'a8aba1',16,32)
    w.paved(1794,188,2224,596,.16,'bbab8f',17,32)
    w.paved(2224,217,2783,596,.16,'a38d7c',15,33)
    w.paved(1348,597,2842,674,.24,'aea188',14,28)
    w.paved(1368,917,3030,1020,.15,'b6a385',15,29)
    for x in (1582,2028,2510):
        w.paved(x-97,104,x+97,222,.43,'ac9276',15,32)
    slab(1318,-.21,552,1368,667,'7c8660')
    for a,b in [(1368,1822),(1848,2190),(2230,2764)]:
        for z in [355,426]:
            B((a+b)/2,.45,z,b-a,1,5,'99816e','stone')
            B((a+b)/2,1.03,z,b-a,.25,1,'dac29c','stone')
    for i,x in enumerate([1582,2028,2510]):studio(x,220,i)
    dye_yard()
    gallery()
    furnaces()
    east_river()
    # Further skyline and framing trees. Keep their trunks off public paths.
    for i,x in enumerate([1440,1640,1840,2055,2230,2430,2640,2870]):
        G('hide_outer'+str(i))
        B(x,41,-57,217,85,51,'6e7074','slate')
        B(x,86,-57,219,4,58,'aa9e86','stone')
        for k in range(7):B(x-94+32*k,97,-33,16,24,9,'77726b','stone')
        if i%2==0:t.roof(x,131,-56,142,94,47,'dusk',0)
        for j in range(2):
            raised_tree(x+U(-65,65),0,36+U(-35,35),U(123,173),U(55,78),pick(['cedar','mint','apricot']))
    for x,z,kind in [(1366,252,'mint'),(1368,514,'apricot'),(1708,218,'blossom'),(1780,453,'maple'),
        (1869,167,'mint'),(2198,204,'apricot'),(2344,203,'cedar'),(2692,201,'maple'),(2668,577,'apricot'),
        (1596,571,'willow'),(1914,559,'blossom'),(2241,495,'mint'),(1403,923,'apricot'),(1812,925,'mint'),
        (2179,929,'blossom'),(2707,925,'willow')]:
        raised_tree(x,0,z,U(82,113),U(36,57),kind)
    for x,z,key in [(1865,516,'smoke'),(2349,144,'dusk'),(2666,178,'rust')]:
        G('hide_backgroundShop'+str(x))
        if x==1865:continue
        gable(x,0,z,98,93,55,'794b43' if key=='rust' else '385056')
        trims(x,z,94,55,INK)
    G('hide_oldquarterDressing')
    for x,z,label,back in [(103,211,'春水茶房','285c51'),(275,223,'唐家饼店','832e21'),(1103,224,'绣庄','763e53'),(1262,211,'老白酒','3c4d6c')]:
        # Side pennants and hand-inked fascia outside the original shop body.
        t.sign_ink(x,51,z+16,73,17,label,back=back)
        if x==275:
            for j in [-1,1]:
                C((x+j*43,4,z+18),(x+j*43,23,z+18),10,'c68c48',12,None,'wood')
                for k in range(6):E(x+j*43+cos(k*1.05)*6,24,z+18+sin(k*1.05)*6,3.4,1.6,3.1,'f8d585',7,3,'solid')
        if x==1103:
            for j in [-1,1]:billow(x+j*42,53,z+18,16,40,'b3535a',j)
        if x==103:ivy(x+55,57,z+21,28,43)
        if x==1262:
            for j in range(3):t.vase(x-38+j*17,0,z+18,8,'8d5437')
    for x,z in [(1530,918),(2430,915),(1953,637),(2720,250),(1369,389),(1910,324)]:
        G('hide_specks'+str(x))
        t.drift(x,z,48,'apricot')
    ornaments()
    import east_paint,sys
    east_paint.build(sys.modules[__name__])
    print('East and old town ready',sum(len(b.faces)//3 for b in m.parts.values()),flush=True)

def ornaments():
    # Each street has a specific trade, a lighting rhythm and a ground pattern.
    # Leave intermittent bald stretches so frost and fallen petals read as groups.
    G('hide_quarter_details')
    for a,b,z in [(1368,1504,297),(1750,1818,331),(2230,2450,251),(2628,2750,258),
                  (1809,1914,574),(2290,2370,551),(2088,2184,427)]:
        for x in (a,b):
            B(x,33,z,3.4,67,3.4,'583734','wood')
            B(x,5,z,7,10,7,'92816f','stone')
            C((x,65,z),(x,73,z),2.7,BRASS,7,.2,'gold')
        t.cord((a,65,z),(b,65,z),max(3,int((b-a)/24)),10,4.4)
    for x,z in [(1396,576),(1641,458),(1701,448),(1953,249),(2183,238),(2350,468),(2744,402),
                (1536,607),(2154,637),(2280,437),(1935,610),(2332,334),(2720,598)]:
        t.flowerpot(x,z,U(5.4,9.1),pick(['4a847d','b6543a','c38a57','436986']))
    # Overlapping fallen leaves just above the paving, relief at the storm drains.
    for x,z in [(1425,329),(1601,547),(1543,301),(1711,236),(1794,448),(1822,576),(2025,377),
                (2190,243),(1888,577),(2201,539),(2053,633),(2632,565),(2697,248),(2429,632),
                (1340,967),(1821,947),(2206,954),(2672,946),(1660,964),(1765,650),(2094,395)]:
        for j in range(70):
            a,b=rng.gauss(x,22),rng.gauss(z,11)
            yaw=U(0,6.28)
            h=U(.46,.63)
            if abs(b-355)<3.5 or abs(b-426)<3.5:continue
            u,v=cos(yaw),sin(yaw)
            r=U(.65,2.6)
            c=pick(['b88039','e09a47','b55e3a','ae482e','868535','a7a844','bc8558'])
            Q((a-u*r,h,b-v*r),(a-v*r*.46,h+.3,b+u*r*.46),(a+u*r,h,b+v*r),
              (a+v*r*.43,h+.01,b-u*r*.43),c,'grass')
    for z,a,b in [(281,1843,2199),(599,1370,2722),(958,1550,2458)]:
        for x in range(a,b,157):
            B(x,.63,z,17,.27,9,'574d49','stone')
            for j in range(6):B(x+j*2.86-7,.92,z,1.25,.52,8.4,'85807c','gold')
    # Debossed bronze characters over an inlaid compass in front of the bookshop.
    for r,v,col in [(50,3,'827a61'),(46,1.3,'f6d589'),(39,2,'836f50'),(29,1.5,'c59352'),(26,2,'846c55')]:
        t.band(2028,.74,348,r,v,col,52,'stone')
    for i in range(8):
        a=tau*i/8
        x=2028+cos(a)*33
        z=348+sin(a)*33
        B(x,.88,z,4,.35,4,'c3833d',a+pi/4,'gold')
        t.circle(x,1.2,z,1.08,0,'ffe29f',6,'gold')
    for i in range(4):
        a=pi*i*.5
        t.circle(2028+cos(a)*11,1.2,348+sin(a)*11,8,0,'827157',9,'stone')
        t.circle(2028+cos(a)*11,1.3,348+sin(a)*11,6,0,'bf9359',9,'gold')
    # Distinct colours, wheels and ingot racks beside the smelting pots.
    G('hide_castings')
    for x,z in [(2360,480),(2521,482),(2687,496)]:
        B(x,8,z,34,16,27,'663f32','wood')
        B(x,16,z,38,3,32,'b67a45','wood')
        for j in range(9):
            B(x+10*(j%3-1),19+4*(j//3),z,8,3.7,14,'bf8150' if j%3 else '756c62','gold')
        t.vase(x,0,z+22,7,INK)
    # Courtyard planting runs beside walls. Keep cross-streets visible.
    for x,z,side in [(1400,245,1),(1859,282,1),(2182,275,-1),(1735,583,1),(1916,516,1),
                     (2267,559,1),(2724,175,1),(1851,343,1),(2189,377,1),(2725,440,1)]:
        G('hide_gardenEast%d_%d'%(x,z))
        for i in range(14):
            a=x+U(-9,9)
            b=z+U(-21,21)
            orchard.floor_rosette(m,a,.39,b,U(4,10),rng,'fern',11)
        for i in range(4):
            t.cluster(x+side*U(0,18),6,z+U(-15,15),U(8,14),'mint',0)
        t.bamboo(x, z,U(54,86),4)

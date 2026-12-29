"""Braced decks, walkable approaches and rails laid out on the measured floors."""
from pavilions import *

def line(g,a,b,sag=.08,r=.014,mat='Woven',col=FLAX,n=8):
    p=a
    for k in range(1,n+1):
        t=k/n
        q=a.lerp(b,t)-Y*(sag*4.*t*(1.-t))
        g.rod(p,q,r,mat,col,5,cap=False)
        p=q

def pole(g,root,h=.76,r=.07,spice=False):
    g.rod(root-Y*.094,root+Y*h,r,'Teak',WALNUT if not spice else WINE,8,r*.943,turn=pi/8)
    for a in [h-.168,h-.129]:
        g.rod(root+Y*a,root+Y*(a+.032),r*1.156,'Woven',FLAX if not spice else GOLD,8,turn=pi/8)
    g.rod(root+Y*h,root+Y*(h+.044),r*1.119,'Bronze',BRASS,8,r*.76,turn=pi/8)
    if spice:finial(g,root+Y*(h+.03),r*6.5)

def guard(g,a,b,kind=0,div=0,h=.76):
    # 0 hemp, 1 lacquer and mortise, 2 foot-height guide
    span=(b-a).length
    count=div or max(1,round(span/(1.26 if kind==1 else 1.58)))
    if kind==2:h=.414
    for k in range(count+1):
        p=a.lerp(b,k/count)
        pole(g,p,h,.064 if kind!=2 else .049,kind==1)
        if not k:continue
        q=a.lerp(b,(k-1)/count)
        if kind!=1:
            line(g,q+Y*(h-.123),p+Y*(h-.123),min(.116,span/count*.063),.023)
            if kind==0:line(g,q+Y*.356,p+Y*.356,.083,.017,'Woven','c79b64')
            continue
        for offset,width,color in [(.157,.088,JADE),(h-.184,.096,WINE),(h-.137,.037,TEA)]:
            g.beam(p+Y*offset,q+Y*offset,width,width*1.16,'Lacquer',color)
        prev=q
        for j in range(1,4):
            point=q.lerp(p,j/3)
            low,high=Y*.188,Y*(h-.199)
            if j==2:
                g.beam(prev+low,point+high,.046,.032,'Lacquer',OAK)
                g.beam(point+low,prev+high,.046,.032,'Lacquer',OAK)
                for center in [prev,point]:
                    g.beam(center+low,center+high,.043,.046,'Lacquer',GOLD)
            else:
                g.beam(prev+high,point+low,.046,.037,'Lacquer',CINNABAR)
            prev=point

def frame(f,axis='x'):
    along=f.get('axis',axis)
    length,span=f['X']-f['x'],f['Z']-f['z']
    u,v=X,Z
    if along=='z':
        u,v=Z,X
        length,span=span,length
    o=P(f['x'],f['y'],f['z'])
    delta=u*length+Y*(f.get('end',f['y'])-f['y'])
    def place(t,q=0.):return o+delta*t+v*(span*(.5+q))
    return place,delta,length,span,u,v

def floorboard(g,f,axis='x',wide=.269,rich=False,abut=False,pile_foot=-.166):
    at,delta,length,span,u,v=frame(f,axis)
    axis=delta.normalized()
    sky=(Y-axis*Y.dot(axis)).normalized()
    orient=(axis,sky,v)
    steps=f.get('type')=='stairs'
    n=round(length/(.307 if steps else wide))
    # A dark continuous sleeper under the reveal at each joint. The surface
    # follows the actual control plane, including the east approach.
    g.plank(at(.5)-Y*.105,(delta.length,.096,span-.041),'Teak',DEEP,orient,axis)
    for i in range(n):
        center=at((i+.5)/n)
        pitch=.095 if not steps else .155
        w=length/n if steps else delta.length/n
        rise=Y if steps else sky
        axes=(u,Y,v) if steps else orient
        d=span-g.rng.uniform(.003,.023)
        shade=g.rng.choice([OAK,'be8053','b7724f','9e6041','b57245'] if rich else ['966542','8d5236','966346','90603c','a76748'])
        g.plank(center-rise*pitch*.5,(w-.004,pitch,d),'Teak',shade,axes,v,.12)
        for sign in [-1,1]:
            pos=center+sign*v*(span*.5-.209)
            g.rod(pos-rise*.008,pos+rise*.006,.017,'Bronze',DEEP,6)
            if i%4==2:
                g.rod(pos+v*.068-rise*.008,pos+v*.068+rise*.006,.014,'Bronze',BRASS,6)
        if steps or (abs(delta.y)>.384 and i%2==1):
            g.plank(center-u*(w*.5-.029)+rise*.007,(.049,.023,d*.899),'Teak','cc9056',axes,v)
    for t in [-.456,.456]:
        g.beam(at(0,t)-Y*.199,at(1,t)-Y*.199,.204,.135,'Teak',WALNUT)
        g.beam(at(0,t)-Y*.089,at(1,t)-Y*.089,.049,.169,'Lacquer',JADE if rich else OAK)
    num=max(1,round(length/1.56))
    for k in range(num+1):
        t=.038+.924*k/num
        mid=at(t)
        g.beam(mid-Y*.253-v*span*.51,mid-Y*.253+v*span*.51,.178,.146,'Teak',CEDAR)
        for s in [-1,1]:
            p=at(t,.385*s)
            if p.y<.14: continue
            footing=P(p.x,pile_foot,p.z)
            g.rod(footing,p-Y*.151,.122,'Teak',DEEP,8,.099)
            g.rod(footing,footing+Y*.346,.172,'Fieldstone',GRANITE,8,.146)
            if p.y>.806:
                for sign in [-1,1]:
                    if (k==0 and sign==-1)or(k==num and sign==1):continue
                    g.beam(p-Y*.674,p+axis*.476*sign-Y*.221,.083,.101,'Teak',OAK)
            for h in [.351,.382]:
                g.rod(p-Y*h,p-Y*(h+.026),.132,'Woven','b08a56',8)
    if abut:
        for s in [-1,1]:
            g.plank(at(.5,.471*s)+Y*.031,(delta.length,.068,.089),'Teak',WALNUT,orient)

def footpath(g,f,stone=False):
    at,delta,length,span,u,v=frame(f,'x' if f['X']-f['x']>f['Z']-f['z'] else 'z')
    forward=delta.normalized()
    sky=(Y-forward*Y.dot(forward)).normalized()
    axes=(forward,sky,v)
    g.plank(at(.5)-sky*.178,(delta.length,.356,span),'Earth' if not stone else 'Ashlar',
        'b69a72' if not stone else '929183',axes,v,.28)
    # Reinforce the banks in broken lengths. Keep their dark exposed roots
    # outside the measured road surface.
    for sign in (-1,1):
        count=max(3,round(length/.519))
        for i in range(count):
            t=(i+.5)/count
            k=at(t,.49*sign)
            if k.y<.061:continue
            g.plank(k-sky*.107,(length/count+.014,g.rng.uniform(.142,.218),g.rng.uniform(.133,.271)),
                'Fieldstone',g.rng.choice(['726650','95865e','87835c','84886e']),axes,forward,.19)
    if abs(delta.y)>.002:return
    slabs=round(length/.438)
    for i in range(slabs):
        q=at((i+.5)/slabs,g.rng.uniform(-.21,.19))
        if stone or i%4!=3:
            g.stone(q-Y*.018,g.rng.uniform(.369,.613),.058,g.rng.uniform(.256,.471),
                'Slab',g.rng.choice(['b8ab91','9e9a87','d3bc95','c4ad90']),.21,g.rng.uniform(-.47,.57))
        for _ in range(3):
            pos=at(g.rng.random(),g.rng.uniform(-.43,.43))
            g.stone(pos,.081,.013,.054,'Shale',g.rng.choice(['81704c','b69c77','ccad85']),.22,g.rng.random()*pi)

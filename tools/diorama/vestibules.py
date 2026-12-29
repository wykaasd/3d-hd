"""South vestibules for houses with a back court and an upper storey.
A recessed vestibule is the last walkable bay before the street."""
from math import pi, sin, cos, tau
from random import Random

# Depth of the vestibule, handing, outside width, entry treatment.
PORCHES={
  1:(27,-1,92,'flour'),4:(32,1,105,'post'),5:(21,-1,115,'silk'),
  6:(32,1,84,'wine'),8:(25,-1,121,'pool'),9:(33,1,109,'leaf'),
  13:(31,1,124,'school'),16:(26,1,94,'post'),18:(26,-1,89,'pool'),
  19:(28,1,105,'leaf'),20:(33,-1,88,'silk'),23:(20,-1,110,'leaf'),
  25:(36,-1,94,'wine'),26:(32,1,91,'post'),27:(29,-1,121,'rope'),
  32:(23,-1,119,'silk'),34:(36,-1,93,'school'),37:(30,1,128,'pool'),
  38:(27,-1,88,'flour'),43:(34,1,110,'wine'),44:(32,-1,100,'silk'),
}
GOLD='d29954'
def build(m,j,x,front,dark,wood,accent):
    B,L,C,E=m.box,m.beam,m.tube,m.ell
    deep,s,width,kind=PORCHES[j]
    rng=Random(j*13)
    x0=x+s*(width-70)*.5
    far=front+deep
    tile=kind in ('flour','post','school')
    m.group('hide_entrance')
    # A plank or a dressed-stone landing, and a small step at the outer end.
    B(x0,-12,front+deep*.5,width,22,deep,'584749' if tile else dark,'stone')
    n=6 if tile else 11
    for k in range(n):
        u=x0+width*((k+.5)/n-.5)
        c=rng.choice(['756d68','7f736d','74696c']) if tile else rng.choice([wood,'794435','764736','97583d'])
        B(u,-.75,front+deep*.5,width/n-.32,1.7,deep,c,'slate' if tile else 'wood')
        B(u,-11,far,width/n-.45,18,5,c,'stone' if tile else 'wood')
    for z in (front+1,far-2):
        B(x0,.52,z,width+1,1,3,dark,'wood')
        B(x0,1.1,z,width+1,.25,.5,GOLD,'gold')
    if kind in ('silk','school','post','wine'):
        B(x,.36,front+deep*.5,51,.83,deep,accent if kind!='post' else '8a3732','brocade')
        for sign in (-1,1):
            B(x+sign*23,.8,front+deep*.5,1,.23,deep,GOLD,'gold')
            for k in range(6):
                v=front+deep*(k+.5)/6
                L((x+sign*19,.9,v-2),(x+sign*21,.9,v),.84,GOLD,'silk')
                L((x+sign*21,.9,v),(x+sign*19,.9,v+2),.84,GOLD,'silk')
    for sign in (-1,1):
        q=x0+sign*(width/2-2)
        B(q,6,front+deep*.5,4,12,deep,dark,'wood')
        B(q,14,front+deep*.5,4,3,deep,wood,'wood')
        B(q,15.8,front+deep*.5,4,.56,deep,GOLD,'gold')
        for z in (front+4,far-2):
            B(q,10,z,6,21,6,wood,'wood')
            B(q,20,z,8,2,8,dark,'wood')
            E(q,22,z,3,3,3,GOLD,8,3,'gold')
        B(x+35*sign,8,far,6,16,6,dark,'wood')
        # A low lamp with a vented hood. Avoid the direct sightline at the sill.
        if sign!=s or width<95:
            col='ec6723' if kind in ('wine','silk') else 'ffbf59'
            C((q,20,far-2),(q,24,far-2),8,dark,6,6,'wood')
            C((q,24,far-2),(q,34,far-2),5,col,8,None,'glow')
            for k in range(6):
                a=k*tau/6
                B(q+5*cos(a),29,far-2+5*sin(a),1,11,1,dark,'wood')
            C((q,34,far-2),(q,39,far-2),9,'35414b',6,2,'roof')
            E(q,39,far-2,2.4,2.3,2.4,GOLD,8,4,'gold')
            m.light(q,29,far-6,'ffa54b',60,.81)
    q=x+s*((width-70)/2+34)
    z=front+deep*.5
    w=max(10,width-78)
    B(q,5,z,w,9,deep-3,dark,'wood')
    for sign in (-1,1):B(q,11,z+sign*(deep*.5-1),w,4,2,wood,'wood')
    if kind in ('pool','leaf'):
        B(q,10,z,w-1,1.5,deep-4,'315f5a','water' if kind=='pool' else 'stone')
        for k in range(13):
            a=k*2.4
            p=q+w*.35*cos(a); t=z+(deep-8)*.38*sin(a)
            h=rng.uniform(14,23)
            if kind=='pool':
                C((p,11,t),(p,12,t),4.2,'689747',9,None,'leaf')
            else:
                L((p,9,t),(p+cos(a),h+5,t),.8,'749155','wood')
                E(p,h,t,4,1.45,2.2,'728547',6,4,'leaf')
            if k%4==1:
                L((p,10,t),(p,h,t),.74,'697b39','wood')
                for f in range(5):E(p+cos(f*1.25)*2.5,h,t+sin(f*1.25)*2.5,1.9,2.6,1.9,'f0a18c',6,3,'silk')
    elif kind in ('wine','flour'):
        for k in range(2):
            p=q+s*(k-.5)*10
            t=z+(k-.5)*9
            E(p,16,t,6,7,6,'baa16c' if kind=='flour' else '543331',10,5,'slate')
            C((p,21,t),(p,24,t),3,wood,10,3.6,'wood')
            C((p,24,t),(p,25,t),5,'ede1ac' if kind=='flour' else 'c42e1e',8,None,'silk')
    elif kind=='rope':
        for k in range(3):
            for n in range(20):
                def at(t):return q+12*cos(t*pi/10),11+2.45*k,z+8*sin(t*pi/10)
                L(at(n),at(n+1),2.6,'b48546','wood')
    else:
        for k in range(5):
            c=rng.choice(['b83226',accent,'d19247','60857c','ffeca6'])
            if kind=='silk':
                u=q+(k-2)*w*.17
                C((u,10,z),(u,rng.uniform(22,37),z),w*.085,c,8,None,'silk')
            else:
                B(q+sin(k)*2,11+k*2.35,z,w*.72,2,15,c if k%2 else 'd9b687','silk')
                B(q+3,11+k*2.35,z,1,2.36,15.2,GOLD,'gold')
    return [x-27,94,x+27,100+deep]

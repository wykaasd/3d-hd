"""Day-to-day objects for north_rooms, sized to the side bays.

Coordinates here are local to each room. Only the walls' side rails, existing
tables or urn mouths, and the ends of both side aisles receive new geometry.
"""
from math import cos,sin,tau,pi
from random import Random
from brushwork import bell

OAK,INK,HONEY,RIM='80422f','302433','c38143','bd7539'
WHITE,GOLD,WHEAT,GRAY='fee7ba','e9ae53','ffdd80','7a7775'
TEAL,MINT,JADE,GREEN='19505a','89c9b6','328980','63922d'
PLUM,RED,PINK,CLAY='7d2b48','bd3a2b','f17e86','a35c40'
FIRE,BLUE,INDIGO='ff7833','2e5488','27344d'


def extras(m,j):
    """The room index starts at zero, as in north_rooms.SPECS."""
    if not 0<=j<19:raise ValueError(j)
    rng=Random(1901+j*17)
    r,pick=rng.uniform,rng.choice
    B,C,L,E,T,Q=m.box,m.tube,m.beam,m.ell,m.tri,m.quad
    def disk(x,y,z,s,c,mat='wood',d=.9,top=None,n=12):
        C((x,y,z),(x,y+d,z),s,c,n,top,mat)
    def pea(x,y,z,c,s=1.6):
        E(x,y,z,s,s,s,c,7,3,'solid')
    def stroke(a,b,c,s=1):
        L(a,b,s,c,'wood')
    def circle(x,y,z,s,c,w=1.42,mat='gold',squash=1):
        def pt(i):
            a=tau*i/21
            return (x+cos(a)*s,y+s*sin(a)*squash,z)
        for k in range(21):L(pt(k),pt(k+1),w,c,mat)
    def platform(x,z,h,w=32,d=24):
        for side in (-1,1):
            B(x+side*(w/2-4),h/2,z,4,h,d-4,OAK,'wood')
            B(x+side*(w/2-4),2,z,5,3,d-2,HONEY,'wood')
        B(x,h-2,z,w,4,d,INK,'wood')
        B(x,h-2,z,w+.4,.8,d+.4,GOLD,'gold')
        B(x,h-.6,z,w-.3,1.2,d-.4,HONEY,'wood')
    def plate(x,y,z,c=TEAL,s=7):
        disk(x,y,z,s*.55,c,'slate',2.6,s)
        disk(x,y+2.6,z,s,WHITE,'slate',.74)
        disk(x,y+3.34,z,s*.87,c,'slate',.18)
        return y+3.6
    def bin(x,z,y,s,h,c=HONEY):
        disk(x,y,z,s*.85,c,'wood',h,s)
        for i in range(10):
            a=i*tau/10
            stroke((x+cos(a)*s*.85,y+.45,z+sin(a)*s*.85),
                   (x+cos(a)*s,y+h,z+sin(a)*s),RIM,1.2)
        for k in (.09,.38,.87,.98):
            disk(x,y+h*k,z,s*(.89+k*.15),OAK if k<.98 else GOLD)
        disk(x,y+h+.5,z,s*.91,INK)
        return y+h+1.4
    def fill(x,y,z,radius,color,style='solid'):
        for k in range(26):
            a=k*2.4; d=radius*(k/26)**.5*.82
            E(x+d*cos(a),y+3-3*d/radius,z+d*sin(a),2.36,r(1.24,3.46),2.81,pick(color),6,3,style)
    def flower(x,y,z,s=1,c=PINK):
        for k in range(7):
            a=tau*k/7
            u,v=cos(a)*s,sin(a)*s
            E(x+3*u,y+2*s,z+3*v,2*s,3.9*s,1.94*s,c,6,3,'leaf')
            T((x,y,z),(x+6*u,y+5*s,z+6*v),(x+5*u-2*v,y+2*s,z+5*v+2*u),WHITE,'leaf')
        pea(x,y+4*s,z,WHEAT,2*s)
    def vase_stems(x,z,mode):
        # Each side vase has a 4.8-radius throat, 44 units above the floor.
        for k in range(6):
            u=cos(2.4*k);v=sin(2.4*k)
            h=r(55,74)
            a=(x+u*2,43,z+v*2)
            b=(x+u*12,h,z+v*11)
            stroke(a,b,OAK,.82)
            if mode=='brush':
                C(b,(b[0]+u*2,b[1]+7,b[2]+v*2),1.82,INK,7,0,'silk')
                C((b[0]-.5*u,h-1,b[2]-.5*v),b,1.68,GOLD)
            elif mode=='cattail':
                C(b,(b[0]+u*2,b[1]+7,b[2]+v*2),1.6,HONEY,7,1,'leaf')
                T(a,(b[0]-4*v,h+2,b[2]+4*u),(b[0]+1,h-6,b[2]+1),GREEN,'leaf')
            else:
                for side in (-1,1):
                    T((x+u*5,49,z+v*5),(b[0]-u*2,h-2,b[2]-v*2),
                      (b[0]+v*side*5,h-5,b[2]-u*side*5),pick([GREEN,JADE]),'leaf')
                if k%2==0:flower(*b,.71,mode)
    def hook(sign,z,h,d=27):
        # Copper hook suspended from a short wooden bracket off the side wall.
        x=sign*151
        B(x,h-6,z,2.76,18,5,OAK,'wood')
        B(x-sign*d*.5,h,z,d+3,3.24,4.3,HONEY,'wood')
        L((x,h-14,z),(x-sign*d*.63,h,z),2.29,INK,'wood')
        B(x-sign*d,h,z,3.4,4.4,5.4,GOLD,'gold')
        return x-sign*d
    def prep(x,y,z,sheet=WHITE):
        B(x,y+.31,z,22,.61,14,sheet,'paper')
        for k in range(5):
            for q in range(3):B(x-7+k*3.2,y+.72,z-4+q*3.2,r(.72,2.1),.29,1.84,INDIGO,'brocade')
        B(x+8,y+.8,z+3,2.4,.42,3,RED,'paper')
    def flag(sign,z,h,c):
        x=hook(sign,z,h,33)
        for i in range(6):
            def p(k,t):
                return x+sign*k*5-sign*2*t,h-t*(32-abs(3-k)*3),z+sin(k*1.46+t)*1.48+2
            for u,v in ((0,.25),(.25,.70),(.7,.78),(.78,1)):
                Q(p(i,u),p(i+1,u),p(i+1,v),p(i,v),GOLD if u==.7 else c,'silk')
        u=x+sign*14
        Q((u-6,h-13,z+4),(u,h-20,z+4),(u+6,h-13,z+4),(u,h-6,z+4),WHEAT,'silk')
        pea(u,h-13,z+5,c,2.74)
    def griddle(x,y,z,size,c):
        disk(x,y,z,size*.8,INK,'stone',4,size)
        disk(x,y+4,z,size*1.02,WHEAT,'gold',1.12)
        disk(x,y+5.12,z,size*.89,c,'solid',.8)
    def paper_roll(x,y,z,w,c):
        for a,b,s,k in [(-.5,.5,2.9,c),(-.11,.11,3.32,RED),(-.57,-.5,1.47,HONEY),(.5,.57,1.47,HONEY)]:
            C((x+w*a,y+3,z),(x+w*b,y+3,z),s,k,9,mat='silk')
    def knot(x,y,z,c):
        for v in (1,-1):
            for u in (1,-1):
                L((x+v*5,y,z),(x,y+u*6,z),2.12,c,'silk')
            C((x+v*2,y-5,z),(x+v*2,y-14,z),1.1,c,7,2.23,'silk')
        pea(x,y,z,GOLD,2.34)
    def blackboard(sign,z,h,c):
        u=sign*131
        platform(u,z,11)
        for a in (-1,1):B(u+16*a,h*.5,z,2.7,h,3,OAK,'wood')
        B(u,h*.5+6,z,30,h-14,2.6,c,'brocade')
        for a in (12,h-1):B(u,a,z,37,3,4,HONEY,'wood')
        return u
    # Every branch follows the use and time-of-day lines of this shop.
    if j==0:
        # Tea passes, drying leaves, and three shelf trays of different grades.
        for sign in (-1,1):
            x=sign*131
            for q in range(3):
                u=x+(q-1)*9
                B(u,22.34,-21,7,.54,13,WHITE,'paper')
                for h in (-2,1):B(u,22.72,-21+h,3,.28,1.3,INK,'paper')
                B(u,22.78,-17,3,.32,3,RED,'paper')
            tray=plate(x,22,20,TEAL,8)
            fill(x,tray,20,7,[WHEAT,GOLD,WHITE])
        blackboard(-1,75,47,TEAL)
        for h in (13,27,41):
            B(-131,h,79,32,2,15,OAK,'wood')
            for x in (-139,-123):
                disk(x,h+1,79,6,HONEY,'wood',3,7)
                fill(x,h+4,79,6,[GREEN,'adb855','467039'],'leaf')
        h=bin(131,75,0,15,17)
        fill(131,h,75,13,[GREEN,'adb855','447039'],'leaf')
    elif j==1:
        # Sesame baskets, paddle and proofing bowls resting on the six jar rims.
        for sign in (-1,1):
            x=sign*131
            for k in range(3):
                z=-14+k*39
                disk(x,34,z,14.3,HONEY,'wood',2.5,15)
                if sign==-1:
                    for q in range(3):
                        u=x+7*cos(q*tau/3);v=z+7*sin(q*tau/3)
                        E(u,38,v,5.8,2.87,5.8,[WHITE,WHEAT,'df8a2b'][k],9,4)
                        for a in range(6):E(u+2.74*cos(a),40.32,v+2*sin(a),.54,.41,1,WHITE,5,2)
                else:
                    h=bin(x,z,36.5,12,9)
                    fill(x,h,z,11,[[WHEAT,WHITE],[INK,'473438'],[CLAY,RED]][k])
        x=hook(1,7,73)
        stroke((x,74,7),(x,29,7),HONEY,2)
        E(x,24,7,8.4,11,1.8,HONEY,9,5,'wood')
        flag(-1,44,72,RED)
    elif j==2:
        # Seven pin lights linked in a dipper on a standing star atlas.
        vase_stems(131,56,'brush')
        x=blackboard(-1,72,54,INDIGO)
        circle(x,33,74,13,GOLD,1)
        last=None
        for a,b in [(-8,6),(-5,1),(1,2),(1,7),(-8,6),(-11,3),(-12,-2),(-9,-8)]:
            pos=(x+a,33+b,75)
            if last:stroke(last,pos,JADE,1.37)
            last=pos
            E(*pos,1.67,1.67,1.26,WHEAT,6,3,'glow')
        for sign in (-1,1):
            x=hook(sign,10,77)
            bell(m,(x,77,10),1.57,TEAL)
            stroke((x,53,10),(x,37,10),GOLD,.7)
            knot(x,36,10,RED)
    elif j==3:
        # Switching watches and the two dippers mentioned by the sentry.
        vase_stems(131,56,'cattail')
        platform(-131,73,9)
        h=bin(-131,73,9,12,16)
        disk(-131,h,73,10,'64bebc','slate')
        for sign in (-1,1):
            u=-131+sign*5
            stroke((u,h,73),(u+5*sign,h+25,73),OAK,2.1)
            E(u+1,h+3,73,4.3,3.5,4.6,HONEY,10,4,'wood')
            pea(u+5*sign,h+25,73,BLUE if sign<0 else RED)
        for sign in (-1,1):
            x=hook(sign,12,74)
            for k in range(3):
                u=x+sign*7*k
                stroke((u,74,12),(u,60,12),RED)
                C((u,60,12),(u,38+4*k,12),2.86,HONEY,10,mat='wood')
                disk(u,56,12,3.13,RED,'silk',2)
    elif j==4:
        vase_stems(131,56,'brush')
        platform(-131,73,18,33,29)
        prep(-131,18,75)
        for k in range(3):paper_roll(-131,18+k*5.7,63,26,WHITE if k<2 else BLUE)
        x=hook(-1,9,78,36)
        B(-132,56,9,29,39,1.3,WHITE,'paper')
        for k in range(5):
            a=-136+5*sin(k*2);b=-136+5*sin((k+1)*2)
            stroke((a,73-k*6,10),(b,67-k*6,10),BLUE,1.67)
            pea(a+4,73-k*6,10,RED)
        B(-132,36,9,33,3,3,OAK,'wood')
    elif j==5:
        # Braid samples in both vases. A real hoop and hanging silk skeins.
        for sign in (-1,1):
            vase_stems(sign*131,56,PINK if sign==-1 else WHITE)
            x=hook(sign,18,76,32)
            if sign<0:
                for k,c in enumerate([RED,GOLD,JADE,PINK]):
                    u=x-k*8
                    circle(u,56,18,3.74,c,2.22,'silk',4.96)
                    B(u,43,18,9,3,3,GOLD,'gold')
            else:
                disk(131,57,18,1,OAK,'wood',18)
                circle(131,43,18,14,GOLD,2.67)
                C((131,43,17),(131,43,18),13,WHITE,18,mat='silk')
                stroke((120,38,20),(137,51,20),OAK,1.46)
                for q in range(3):flower(124+5*q,40+3*q,21,.56,RED)

    elif j==6:
        for sign in (-1,1):
            for k in range(3):
                x=131*sign;z=-14+39*k
                disk(x,34,z,12,RED,'silk',1.4,10)
                disk(x,35,z,7,CLAY,'stone',2,6)
                for a in range(9):
                    p=a*tau/9;b=(a+1)*tau/9
                    T((x+12*cos(p),34,z+12*sin(p)),(x+12*cos(b),34,z+12*sin(b)),
                      (x+15*cos((p+b)/2),26,z+15*sin((p+b)/2)),RED,'silk')
                B(x,22,z+15.73,10,12,.52,WHITE,'paper')
                B(x,23,z+16.1,2,7,.3,INK,'paper')
                B(x,19,z+16.4,4,2,.3,RED,'paper')
                if sign<0 and k==1:
                    h=bin(x,z,37,11,7)
                    fill(x,h,z,10,[GREEN,'97a947','b6be47'])
        flag(1,5,71,PLUM)
    elif j==7:
        for sign in (-1,1):
            x=sign*131
            h=bin(x,74,0,16,14,TEAL)
            disk(x,h,74,14,'619f99','slate')
            for k in range(6):
                u=x+9*cos(2.4*k);v=74+9*sin(2.4*k)
                d=h+4+k*2
                stroke((x,h,74),(u,d,v),GREEN,1.42)
                if k>2:flower(u,d,v,.7+sign*.12,PINK if sign<0 else WHITE)
                else:
                    disk(u,d,v,6,GREEN,'leaf')
                    pea(u,d+1,v,MINT,1.2)
            plate(x,22,20,JADE)
            flower(x,26,20,.73,PINK)
            disk(x,22,-21,8,GREEN,'leaf')
            for q in range(4):pea(x+4*cos(q),23,-21+4*sin(q),MINT,1.43)
    elif j==8:
        # Four meals, salt-cured fish on a drying rod, and the missing fifth stool.
        for sign in (-1,1):
            x=sign*131
            for z in (-21,21):
                h=plate(x,22,z,TEAL,8)
                E(x,h,z,6.68,2.7,6.68,WHITE,10,5)
                for q in (0,1):B(x-12+q*2.43,23,z,1.44,1.4,15.8,OAK,'wood')
            u=hook(sign,20,75,33)
            for k in range(3):
                v=u+sign*10*k
                stroke((v,74,20),(v,65-k*2,20),RIM,.73)
                E(v,57-k*2,20,3.87,9,2.63,'65959e',10,5,'slate')
                T((v-5,71-k*2,20),(v+5,71-k*2,20),(v,62-k*2,20),MINT,'silk')
                pea(v+1,52-k*2,22,INK,1)
        disk(-131,0,74,8,OAK,'wood',13,10)
        disk(-131,13,74,10,RED,'silk',1)
        h=bin(131,74,0,14,13)
        fill(131,h,74,11,[WHITE,GOLD,GREEN])
    elif j==9:
        vase_stems(131,56,'cattail')
        platform(-131,74,16)
        h=bin(-131,74,16,13,5)
        fill(-131,h,74,12,[FIRE,'dd843c','ffb44a'])
        # Orange peel, mugwort and herbs suspended upside down by their stems.
        for sign in (-1,1):
            x=hook(sign,10,77,34)
            for k in range(3):
                u=x+sign*(k*10+2)
                stroke((u,76,10),(u,65,10),RIM,.94)
                for q in range(9):
                    v=u+cos(q*2.4)*4;z=10+sin(q*2.4)*4
                    h=r(36,52)
                    stroke((u,65,10),(v,h,z),OAK,.6)
                    if k!=1:
                        T((u,59,10),(v+3,h+7,z),(v,h,z-1),pick([GREEN,JADE,'9ba34b']),'leaf')
                    else:
                        E(v,h,z,2.39,3.2,2.97,pick([WHEAT,'e87728',GOLD]),6,3)
                B(u,62,10,5,3,4,RED,'silk')
    elif j==10:
        for sign in (-1,1):
            flag(sign,20,74,RED if sign<0 else TEAL)
            vase_stems(sign*131,56,'cattail')
            for q in (-1,1):bell(m,(sign*131+11*q,55,20),1.22,RED)
            for k in range(2):paper_roll(sign*131,16+k*5.5,42,24,BLUE if k else RED)
    elif j==11:
        for sign in (-1,1):
            x=hook(sign,5,79)
            # Wrung-out fabric on two rods down the sides of the dye court.
            hook(sign,46,79)
            stroke((x,79,5),(x,79,46),HONEY,2.73)
            for k in range(3):
                z=6+13*k
                for t in range(6):
                    def p(q,h):return x+sin(q)*1.6-h,80-h*(34+3*k),z+q*2+.6*h
                    for a,b,c in ((0,.2,MINT),(.2,.52,JADE),(.52,.84,BLUE),(.84,1,INDIGO)):
                        Q(p(t,a),p(t,b),p(t+1,b),p(t+1,a),c,'silk')
                B(x,80,z+6,3.6,5,2,OAK,'wood')
            for q in (-14,64):
                disk(131*sign,34,q,8,BLUE,'slate')
                for k in range(3):pea(131*sign+4*cos(2*k),35,q+4*sin(2*k),MINT,1.2)
    elif j==12:
        for sign in (-1,1):
            vase_stems(sign*131,56,PINK if sign<0 else WHEAT)
            u=hook(sign,20,73,33)
            for k in range(2):
                x=u+sign*(6+k*15)
                h=47+k*4
                B(x,h+13,20,13,26,1,WHITE if k else 'f8c5a2','paper')
                B(x,h+25,20,3,6,3,HONEY,'wood')
                for q in range(6):pea(x+r(-5,5),h+r(2,21),21,pick([GOLD,RED,PINK]),r(.58,1.3))
            for d in range(3):
                B(131*sign,16.5+d,42,24,1,7,WHITE if d else HONEY,'paper')
    elif j==13:
        # A copybook on each end of each child's desk; the vermilion circles
        # match the teacher's examination prompt.
        for sign in (-1,1):
            x=sign*131
            for d in (-19,19):
                B(x,22.5,d,20,1,13,WHITE,'paper')
                for k in range(3):
                    a=x+(k-1)*6
                    for side in (-1,1):
                        stroke((a,23.2,d-3),(a+2.25*side,23.2,d+3),INK,1.12)
                if d==19:
                    def p(q):return x+5*cos(q*tau/14),23.8,d+4.54*sin(q*tau/14)
                    for k in range(14):stroke(p(k),p(k+1),RED,.77)
                B(x+14,23.36,d,1.43,1.48,16,OAK,.16,'wood')
            if sign==-1:
                u=blackboard(sign,74,46,TEAL)
                for q in range(3):
                    v=u+(q-1)*9
                    for side in (-1,1):
                        stroke((v,36,76),(v+4*side,24,76),WHITE,1.41)
            else:
                platform(x,72,15)
                paper_roll(x,15,66,26,WHITE)
                paper_roll(x,15,75,26,JADE)
                paper_roll(x,20,71,26,INDIGO)
    elif j==14:
        # Descending row of test chimes and two padded mallets.
        vase_stems(131,56,WHITE)
        platform(-131,73,9)
        for k in (-1,1):
            B(-131+15*k,31,73,2.66,51,2.66,RED,'wood')
            pea(-131+15*k,58,73,GOLD,2.53)
        B(-131,54,73,37,4,4,INK,'wood')
        for k in range(3):bell(m,(-142+11*k,52,73),1.85-k*.28,RED)
        for sign in (-1,1):
            u=hook(sign,10,75)
            stroke((u,75,10),(u,39,10),HONEY,2.5)
            E(u,38,10,5.6,8,5.6,RED,10,6,'brocade')
            disk(u,37,10,5.88,GOLD,'gold',2.32)
    elif j==15:
        for sign in (-1,1):
            x=131*sign
            for k in range(3):
                z=-14+k*39
                h=bin(x,z,34,13,4)
                fill(x,h,z,11,([JADE,TEAL,'508e75'],[GRAY,'655560','9f9684'],[OAK,RIM,HONEY])[k],'stone')
        u=hook(1,4,77,32)
        for k in range(2):
            x=u+k*18
            stroke((x,77,4),(x,43,4),HONEY,2.33)
            L((x-7,52,4),(x+7,54,4),4.2,GRAY,'slate')
            C((x+7,54,4),(x+10,51,4),2.81,GRAY,7,0,'slate')
        flag(-1,44,72,TEAL)
    elif j==16:
        for sign in (-1,1):
            x=131*sign
            for k in range(3):
                z=-14+k*39
                disk(x,34,z,12,HONEY,'wood',3,14)
                disk(x,37,z,10,CLAY,'stone',9-k*2,7)
                disk(x,46-k*2,z,7.3,GOLD,'gold',1.7)
                for q in range(4):
                    a=q*pi/2
                    E(x+8*cos(a),40,z+8*sin(a),1.7,2.4,1.7,TEAL,6,3,'slate')
            u=hook(sign,3,80)
            bell(m,(u,80,3),2.12,INDIGO)
    elif j==17:
        for sign in (-1,1):
            x=131*sign
            for k in range(3):
                z=-14+k*39
                if k==2:
                    disk(x,34,z,14,INK,'stone',4)
                    if sign==-1:
                        # Taro in the workmen's pot.
                        griddle(x,38,z,13,'632f22')
                        fill(x,44,z,11,[CLAY,PLUM,'864334'])
                        circle(x,45,z,11,GRAY,2.2)
                    else:
                        for q in range(3):
                            B(x,40+q*5,z,19,4.7,10,'c77038',.35*q,'gold')
                            B(x,42.4+q*5,z,10,.34,2,GOLD,.35*q,'gold')
                else:
                    fill(x,34,z,10,[INK,'503940','2e2932'],'stone')
            u=hook(sign,6,77)
            for q in (0,1):
                a=u+q*15*sign
                if q==0:
                    stroke((a,75,6),(a,33,6),OAK,3.7)
                    B(a,50,6,13,6,8,GRAY,'slate')
                else:
                    for f in (-1,1):
                        L((a-3*f,75,6),(a+4*f,38,6),1.78,GRAY,'gold')
                        L((a+4*f,38,6),(a+1.4*f,34,6),2.16,GRAY,'gold')
                    pea(a,57,6,GOLD,2.4)
    elif j==18:
        # Composed corner problems, lidded Go bowls, tall game-score tablets.
        for sign in (-1,1):
            x=sign*131
            for z in (-21,21):
                h=plate(x,22,z,INK)
                fill(x,h,z,6,[WHITE if z<0 else INK])
            platform(x,74,14)
            B(x,15,74,25,2,21,HONEY,'wood')
            for k in range(7):
                B(x+3*k-9,16.2,74,.36,.24,18,INK)
                B(x,16.2,65+3*k,18,.24,.36,INK)
            for q in range(14):
                u,v=(q*2+j)%7,(q*4+q//2+sign*4)%7
                E(x+3*u-9,17,65+3*v,1.32,.82,1.32,WHITE if q%2 else INK,6,3)
            u=hook(sign,15,72,25)
            stroke((u,72,15),(u,62,15),GOLD)
            B(u,52,15,11,25,2,WHITE,'paper')
            for k in range(4):
                B(u,45+4.46*k,16.21,5,2,1,RED if k==0 else INK,'paper')

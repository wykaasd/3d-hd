"""The river valley beyond Qinghe and Qingxi. All dimensions in map units.

The three ridges are folded meshes with irregular spurs. Roofs, pine trees
and boats sit in the gaps between them, never attached to the camera.
The numbered land groups receive their own atmospheric perspective.
"""
from math import sin,cos,pi,tau,exp
from random import Random

import orchard
from craft import hexcol


def tint(c, f):
    return tuple(min(255,round(t*f)) for t in hexcol(c))


class Valley:
    def __init__(self, model, village):
        self.m = model
        self.village = village
        self.width = 1280 if village else 2816
        r = Random(612070 if village else 408225)
        self.u, self.pick = r.uniform, r.choice

    def layer(self, n):
        self.m.group('land_dales_'+str(n))

    def pine(self, x,y,z,h,c,rich=False):
        m,u = self.m,self.u
        lean = u(-.18,.15)*h
        # A leaning trunk, an empty side below the crown and overlapping
        # horizontal sprays. Back ridges need only the outermost silhouette.
        m.quad((x-h*.026,y,z),(x+h*.026,y,z),(x+lean,y+h,z),(x+lean-h*.02,y+h,z),'39393b')
        for j in range(4 if rich else 3):
            t = .38+.185*j
            a,b = x+lean*t,y+h*t
            r = (.31-.20*t)*h
            s = 1 if j%2 else -1
            p = (a+s*r*u(.69,1.32),b-r*.28,z)
            q = (a-s*r*u(.40,.94),b-r*.33,z)
            apex = (a+lean*.08,b+r*(1.48 if j==3 else 1.04),z)
            tip = (a+s*r*.17,b-r*.51,z+r*.72)
            m.tri(p,apex,tip,tint(c,.84+.081*j))
            m.tri(q,apex,tip,tint(c,.67+.086*j))
            if rich:
                m.tri(p,(a+s*r*.82,b+r*.26,z+.5),tip,tint(c,1.12+.067*j))
                a1 = (a-s*r*.70,b+r*.30,z)
                m.tri(q,a1,tip,tint(c,1.06))
                m.tri(q,tip,(a,b-r*.68,z),tint(c,.49))

    def skyline(self):
        m,u = self.m,self.u
        self.layer(0)
        m.quad((-3250,-850,-1990),(self.width+3100,-850,-1990),
               (self.width+3100,1450,-1990),(-3250,1450,-1990),'839aad')
        # Low saddles to the north of the tower reveal sky and cloud,
        # while the overlapping outer spurs close the two ends of the view.
        for level,z0,height,base,spread,step,tone in (
                (1,-1360,289,72,490,26,'45688a'),
                (2,-840,226,43,350,20,'305778'),
                (3,-514,158,27,254,16,'285759')):
            self.layer(level)
            peaks=[]
            a=-1870
            while a<self.width+1800:
                span=spread*u(.50,1.17)
                peaks.append((a,u(.61,1.27),span*u(.33,.62),u(.85,2.26)))
                a+=span
            if level==1:
                peaks.extend([(-128,1.13,193,1.57),(318,.66,123,1.58),(1036,1.06,145,1.83)])
            if self.village:
                peaks.extend([(213,1.34,99,2.2),(1169,1.16,110,1.82)])
            prev=None
            for i,x in enumerate(range(-1690,self.width+1690,step)):
                profile=max(h*exp(-abs((x-a)/w)**k) for a,h,w,k in peaks if abs(x-a)<1550)
                echo=(sin(x*.017)+sin(.029*x+level)+sin(.067*x)*.5)*.062
                H=base+height*(profile+echo+u(-.055,.055))
                offset=sin(x*.014+level)*48+sin(x*.048)*14+u(-14,14)
                z=z0+offset
                lean=sin(x*.0091+level)*height*.18
                row=[]
                for j,(f,d) in enumerate(((1,0),(.85,.125),(.59,.32),(.35,.41),(.12,.78),(0,.95))):
                    row.append((x+lean*(1-f)+u(-step*.2,step*.2),
                                H*f+u(-.039,.036)*height if j!=5 else -145,
                                z+d*height*(1.35-.29*sin(.023*x+level)) + u(-8,8)))
                if prev:
                    for j in range(1,len(row)):
                        a,b,c,d=prev[j-1],row[j-1],row[j],prev[j]
                        value=u(.87,1.08)*(1.16-.054*j)
                        m.tri(a,b,c,tint(tone,value))
                        m.tri(a,c,d,tint(tone,value*u(.87,1.09)))
                        # Thin slivers of exposed rock where strata break.
                        if level>1 and j<4 and u(0,1)>.73:
                            m.tri((a[0],a[1]+.5,a[2]+.8),
                                  (a[0]+step*u(.14,.73),a[1]-2,a[2]+1),
                                  (d[0],d[1],d[2]+2),tint('748a88',u(.77,1.12)))
                if level>1 and u(0,1)<.64:
                    # Small groups in protected saddles, isolated crooked
                    # crowns on exposed spurs. The stem is embedded in rock.
                    hh=u(11,43)
                    self.pine(row[0][0],row[0][1]-6,row[0][2],hh,'245056')
                    if i%5 in (0,1):
                        self.pine(row[0][0]+6,row[0][1]-7,row[0][2],hh*.66,'305854')
                        self.pine(row[0][0]-6,row[0][1]-9,row[0][2],hh*.79,'1d4644')
                prev=row

    def knoll(self,x,y,z,rx,h,rz,c):
        # Broken ledges under the cliff temples. The front faces carry darker
        # vertical stains; the upper shoulder is a separate mossy shelf.
        m,u=self.m,self.u
        n=19
        folds=[u(.77,1.12) for _ in range(n)]
        lean=u(-.21,.23)
        before=None
        for k,(f,scale) in enumerate(((0,1.13),(.23,.83),(.67,.68),(.76,.71),(.94,.54),(1,.38))):
            ring=[]
            for j in range(n):
                a=j*tau/n+.13*f
                r=scale*folds[j]*u(.91,1.07)
                ring.append((x+rx*(cos(a)*r+lean*(1-f)),
                             y+h*(f+u(-.038,.031)*(k!=5)),
                             z+rz*sin(a)*r))
            if before:
                for j,p in enumerate(ring):
                    shade=.72+.066*k+.17*folds[j]+u(-.11,.08)
                    m.quad(before[j-1],before[j],p,ring[j-1],tint(c if k!=5 else '588060',shade))
                    if k in (3,5) and j%2 and u(0,1)>.34:
                        self.pine(p[0],p[1]-6,p[2],u(19,58),'225047',True)
            before=ring
        m.face(ring,'65855e')
        # Fine evergreens spill across the horizontal brows. Local seeds
        # leave the next hill and silhouette unchanged.
        detail=Random(round(x*259+z*373))
        r=detail.uniform
        for j in range(5):
            a=r(0,tau)
            px=x+cos(a)*rx*.32
            pz=z+sin(a)*rz*.32
            rad=r(15,29)
            self.pine(px,y+h-11,pz,rad*r(1.15,2.32),'234638',True)
            if z>-305:
                m.ell(px,y+h-6,pz,rad*1.23,rad*.74,rad,'365f4b',7,3)
                m.ell(px+rad*.31,y+h+2,pz-rad*.35,rad*.76,rad*.56,rad*.82,'508057',6,3)

    def roof(self,x,y,z,w,d,h,tone):
        # Swept corners, ridge caps, overhanging eaves and gold hip rolls
        # catch even the narrow glints left by the distant focus blur.
        m=self.m
        for s in (-1,1):
            def p(a,t,drop=0):
                return (x+w*.5*a*(.61+.39*t),y-drop+h*((1-t)**1.7+.32*abs(a)**5*(t+.21)),z+d*.5*s*t)
            for left,right in ((-1,-.78),(-.78,0),(0,.78),(.78,1)):
                for near,far,shade in ((0,.61,1.),(.61,1.,1.17)):
                    m.quad(p(left,near),p(right,near),p(right,far),p(left,far),tint(tone,shade))
                m.quad(p(left,1),p(left,1,3),p(right,1,3),p(right,1),'43383a')
                m.quad(p(left,1),p(left,1,1.1),p(right,1,1.1),p(right,1),'cf9661')
            for a in (-1,1):
                m.tri(p(a,0),p(a,.61),(x+a*w*.5,y,z),tone)
                m.tri(p(a,.61),p(a,1),(x+a*w*.5,y,z),tone)
                m.tri(p(a,1),p(a,.86),(x+a*w*.56,y+h*.77,z+s*d*.55),'ae8151')
        m.box(x,y+h+.8,z,w*.75,2.1,3.,'a98b5d')

    def hall(self,x,y,z,w,h,stages=1):
        m=self.m
        roof=self.pick(['294c5d','3f625f','505064','684844'])
        tone=self.pick(['b37651','ddaf74','e0bb8c','a8654b'])
        tower=stages>1
        for j in range(stages):
            span=w*(1-.077*j)
            width=span*(.54 if tower else .71)
            d=span*(.47 if tower else .39)
            m.box(x,y+h*.50,z,width,h,d,'9f5038' if tower else tone)
            m.box(x,y+h*.86,z,width*1.16,h*.27,d*1.21,'532e31')
            # A thin edge of bright stone at each sill holds the silhouette
            # together as the milling streets disappear behind the trees.
            m.box(x,y+h*.09,z,width*1.04,h*.11,d*1.04,'593333')
            m.box(x,y+h*.14,z,width*1.04,1.75,d*1.08,'c78a56')
            m.box(x,y+h*.79,z,width*1.18,1.97,d*1.24,'e4a863')
            for s in (-1,1):
                for k in range(3 if tower else 4):
                    a=x+(k/(2. if tower else 3.)-.5)*width*.71
                    b=z+s*(d*.5+.4)
                    m.quad((a-width*.066,y+.16*h,b),(a+width*.066,y+.16*h,b),
                           (a+width*.066,y+.68*h,b),(a-width*.066,y+.68*h,b),
                           self.pick(['fdb34c','824031','52343a','ffcb6a']))
                    m.quad((a-1,y+.12*h,b+s),(a+1,y+.12*h,b+s),(a+1,y+.72*h,b+s),(a-1,y+.72*h,b+s),'562d30')
                    q=a-width*.11
                    m.quad((q-1.6,y+.12*h,b+s),(q+1.6,y+.12*h,b+s),(q+1.6,y+.72*h,b+s),(q-1.6,y+.72*h,b+s),'632a28')
            rise=span*(.215 if tower else .182)
            self.roof(x,y+h,z,span,span*.66,rise,roof)
            y+=h+rise*.41
            if tower:h*=.89
        if tower:
            m.tube((x,y,z),(x,y+span*.67,z),span*.08,'cc934b',6,.48)
            for i in range(3):
                m.ell(x,y+span*(.22+i*.118),z,span*.072,2.7,span*.072,'e5c381',6,2)

    def settlement(self):
        u=self.u
        self.layer(3)
        # A staggered pair of watch towers flank the valley instead of
        # competing with the full-size lacquer pagoda on the playable street.
        for x,h,k in ([(239,146,4),(969,122,2)] if self.village else
                       [(105,91,4),(1146,76,3),(1770,57,2),(2326,118,4),(2830,57,2)]):
            self.knoll(x,-12,-347,162,h+12,129,'435f61')
            self.hall(x,h,-347,78,22,k)
        if not self.village:
            self.layer(4)
            for j,z in enumerate((-274,-137)):
                for x in range(-470,3250,143):
                    a=x+u(-15,13)
                    if abs(a-928)<142 or j==0 and min(abs(a-q) for q in (105,1146,1770,2326,2830))<132:continue
                    self.hall(a,-4,z+u(-26,24),u(105,147),u(39,71) if j else u(64,101))
        # Break up the rooftops using darker masses of conifers, grading into
        # individual branches at the downriver edge.
        self.layer(4)
        for x in range(-670,self.width+640,23):
            if not self.village and abs(x-928)<112:continue
            self.pine(x+u(-12,12),-6,u(-243,-112),u(61,131),self.pick(['324f4b','315b4a','24514a']),True)

    def sail(self,x,z,s,red):
        m=self.m
        def p(a,b,c=0):return (x+s*a,-20+s*b,z+s*c)
        # Sheer rises to the bow. Strakes echo the curve over the water.
        bounds=[(-67,27,3),(-48,18,11),(-14,14,16),(31,16,14),(60,21,8),(75,33,2)]
        for d in (-1,1):
            for (a,b,c),(e,f,g) in zip(bounds,bounds[1:]):
                for h,r,t in [(0,1,'a65431'),(3,.99,'f6ba64'),(5,.98,'573134')]:
                    m.quad(p(a,b-h,c*d*r),p(e,f-h,g*d*r),
                           p(e*.81,-1,g*d*.7),p(a*.81,-1,c*d*.7),t,'wood')
                m.quad(p(a,b,c*d),p(e,f,g*d),p(e,f,0),p(a,b,0),'985631','wood')
        m.box(*p(-29,23),33*s,15*s,22*s,'d3a669','wood')
        m.box(*p(-29,32),41*s,4*s,30*s,'294957','wood')
        m.beam(p(1,14),p(1,118),2.6*s,'533638','wood')
        for d in (-1,1):
            m.beam(p(1,108),p(57*d,21,d*7),.74*s,'886242','wood')
        def silk(t,k):
            return p(-8-8*t+(28+35*t)*k,105-78*t+(1-k)*(6-3*t),4+11*sin(k*pi)+3*sin(t*7))
        for j in range(7):
            for k in range(4):
                a,b=j/7,(j+1)/7
                c,d=k*.25,(k+1)*.25
                m.quad(silk(a,c),silk(a,d),silk(b,d),silk(b,c),
                       ('b54228' if j%3 else 'cc5e33') if red else ('dbbb7a' if j%3 else 'ffe1a1'),'solid')
                m.beam(silk(a,c),silk(a,d),1.14*s,'663831','wood')
        m.tri(p(1,117),p(-35,121,4),p(1,107),'c83623','solid')
        # Paint a crane passing the full moon on the bent cloth. Keep every
        # stroke on the triangles of the sail, including the turning seams.
        def at(u,v):
            a=.51+u*.018
            b=.44+v*.012
            i=min(3,int(a*4))
            j=min(6,int(b*7))
            da=a*4-i
            db=b*7-j
            A=silk(j/7,i/4)
            B=silk(j/7,(i+1)/4)
            C=silk((j+1)/7,(i+1)/4)
            D=silk((j+1)/7,i/4)
            return tuple(A[k]*(1-max(da,db))+B[k]*max(da-db,0)+C[k]*min(da,db)+D[k]*max(db-da,0)
                         +(s*.65 if k==2 else 0) for k in range(3))
        def stroke(a,b,w,c):
            m.quad(at(a[0],a[1]-w),at(b[0],b[1]-w*.4),
                   at(b[0],b[1]+w*.4),at(a[0],a[1]+w),c,'solid')
        gold='ffca6a' if red else 'cc4f28'
        feather='fff2b9' if red else '185566'
        for j in range(24):
            a,b=j*tau/24,(j+1)*tau/24
            for r,w in ((16,1.2),(13,2.2)):
                m.quad(at(r*cos(a),r*sin(a)),at(r*cos(b),r*sin(b)),
                       at((r-w)*cos(b),(r-w)*sin(b)),at((r-w)*cos(a),(r-w)*sin(a)),gold,'gold')
        stroke((-8,4),(10,1),1.75,feather)
        stroke((10,1),(18,-4),.84,feather)
        stroke((18,-4),(24,-3),1.35,feather)
        stroke((-8,4),(-24,9),.57,feather)
        for j in range(6):
            m.tri(at(-9+j*2,4),at(-14+j*2,-4-j*1.18),at(4,3),feather,'solid')
            m.tri(at(j-1,3),at(-1+j*2,11+j*.3),at(8,1),feather,'solid')
        # A split oar, fish-eye ward, stern windows, silk lantern and bow rails.
        for side in (-1,1):
            for a in range(-41,-16,7):
                m.box(*p(a,23,11.4*side),5*s,9*s,.74*s,'532428','wood')
                m.box(*p(a,23,12*side),3.8*s,7.8*s,.7*s,'f9b967','paper')
                m.box(*p(a,23,12.4*side),.84*s,9*s,.5*s,'522c26','wood')
            for r,c,k in ((3.6,'e6be6b',9),(2.1,'383036',9.3)):
                m.ell(*p(51,15,side*k),r*s,r*s,1.1*s,c,9,3,'solid')
            for a,b in zip(bounds,bounds[1:]):
                m.beam(p(a[0],a[1]+.5,side*a[2]),p(b[0],b[1]+.5,side*b[2]),1.3*s,'872922','wood')
                m.beam(p(a[0],a[1]+1,side*a[2]),p(b[0],b[1]+1,side*b[2]),.72*s,'ffca70','gold')
        m.beam(p(-48,16,1),p(-86,-1,15),1.6*s,'642d24','wood')
        m.beam(p(-76,5,11),p(-86,-1,15),3.7*s,'a96832','wood')
        m.beam(p(-52,17),p(-52,54),1.9*s,'782e22','wood')
        m.beam(p(-64,51),p(-48,53),1.8*s,'e5b56a','gold')
        m.ell(*p(-60,45),4.5*s,6*s,4.5*s,'fa5834',8,4,'paper')
        for y in (39,45,51):
            r=4.67 if y==45 else 2.5
            m.tube(p(-60,y-.5),p(-60,y+.5),r*s,'d38938',8,mat='gold')
        for k in range(5):
            m.beam(p(-60,39),p(-60+k-2,32,k*.5),s*.54,'b12f20','wood')
        for i in range(7):
            m.beam(p(-50+i*7,34,-15),p(-50+i*7,34,15),.86*s,'9a9472','roof')
        for side in (-1,1):
            for i in range(10):
                a=-64+i*13
                r=18-abs(a)*.11+2.5*sin(i*.92)
                m.tri(p(a,.37,side*r),p(a+15,.37,side*(r+1.4)),p(a+4,.37,side*(r+1.9)),'98cec5','solid')

    def grove(self,x,y,z,h,slim=False):
        m,u=self.m,self.u
        c=self.pick(['jade','pine','mint','jade','tea','gold'])
        drift=u(-.18,.14)*h
        root=(x,y-10,z)
        fork=(x+drift,y+h*.52,z)
        tip=(x+drift*.7,y+h*.88,z)
        m.tube(root,fork,h*.062,'4f3931',6,h*.035,'wood')
        m.tube(fork,tip,h*.036,'5e4235',5,1,'wood')
        r=h*(.23 if slim else .31)
        for j,p in enumerate((tip,(tip[0]+r*.77,y+h*.60,z+5),(tip[0]-r*.66,y+h*.67,z-6))):
            if j:m.tube(fork,p,h*.027,'643e2c',5,1,'wood')
            orchard.crown(m,*p,r,r*.75,r*.88,c,1 if j else 2)

    def banks(self):
        m,u=self.m,self.u
        self.layer(4)
        for side in (-1,1):
            x0=(-400 if side<0 else self.width+380) if self.village else (-563 if side<0 else self.width+591)
            zz=960 if self.village else 2470
            for z in range(-176,zz,177):
                if not self.village and 420<z<1170:continue
                self.knoll(x0+u(-32,32),-18,z,u(165,239),u(94,235),u(135,224),'4a6561')
        if self.village:
            for x in range(-300,1590,151):
                if abs(x-589)<126:continue
                self.knoll(x,-22,u(-248,-156),146,u(89,174),114,'445e5e')
            # The old western cliff used to come right up to the gate. Its
            # replacement recedes into the side valley with a shrine halfway up.
            self.knoll(-191,-30,211,138,102,146,'476256')
            self.hall(-191,72,211,98,39,2)
            self.hall(-197,7,502,132,65)
            self.hall(1493,9,329,109,51)
            self.hall(1541,5,494,122,67)
            for x,z in ((-158,271),(-135,327),(-193,438),(-230,393),(1472,296),(1468,398),(1542,446)):
                self.pine(x,-3,z,u(112,171),'2b5248',True)
            m.group('land_stream_woods')
            for x,z in ((-45,216),(-12,233),(-48,302),(23,342),(16,391),(-36,424),(-49,497),(1321,281),(1353,319),(1335,382),(1350,435)):
                y=21.6*min(1,max(0,(356-z)/80))
                self.grove(x,y,z,u(68,125),False)
            for x in (-62,1375):
                for j in range(11):
                    self.grove(x+u(-29,31),0,125+j*46,u(72,135),False)
            for x in (1316,1349,1368,-31,-72):
                for j in range(7):
                    orchard.crown(m,x+u(-9,9),12,302+32*j,22,17,26,self.pick(['jade','mint','tea']),1)
            return
        for z in range(130,593,148):
            self.hall(3131,-4,z,169,u(47,88))
        self.hall(-352,-3,592,148,63)
        m.group('land_river_blossoms')
        for x,z in ((-90,561),(-42,637),(-233,548),(-163,421),(-246,346),
                    (2832,221),(2840,312),(2893,352),(2833,439),(2846,553),(3050,622),(2814,650),
                    (-44,971),(2854,955),(2929,989)):
            self.grove(x,0,z,u(72,117),False)
        for x in [-449,-329,3065,3166]:
            for k in range(5):
                self.grove(x+u(-22,32),-5,491+k*38,u(71,122),False)
        for x in [-378,-199,2861,2950,3038]:
            self.grove(x,-6,967+u(-13,12),u(49,89))
        # Close the banks behind the lashed piles and allow the river to turn
        # out of sight without exposing the last of the paved slabs.
        for side in (-1,1):
            edge=-486 if side<0 else 3068
            for k in range(9):
                x=edge+37*side*k
                m.box(x,-12.7,611,37.4,24.8,122,'506151','stone')
                for zz in (670,915):
                    m.ell(x,-11,zz,32,27,32,'586357',7,3,'stone')
                    orchard.crown(m,x,13,zz,31,20,32,'jade' if k%3 else 'mint',1)
            m.box(edge+255*side,-28,792,134,9,237,'185f67','solid')
            for j in range(8):
                x=edge+160*side+u(-26,26)
                z=698+28*j
                m.ell(x,14,z,79,u(68,111),78,'57675b',9,4,'stone')
                orchard.crown(m,x,93,z,58,44,65,'jade',1)
        # Lantern quay seen between the two ends of the retaining wall.
        for x in range(2821,3100,39):
            m.box(x,3,661,5,22,6,'543733','wood')
            m.box(x,14,661,7,3,8,'dcaf61','gold')
            m.box(x+20,10,661,40,2.5,2.6,'8b4634','wood')
        for x,z in ((-122,661),(2927,660),(-34,928),(2879,923)):
            m.box(x,25,z,4,51,4,'523830','wood')
            m.box(x,49,z,22,4,4,'6a4534','wood')
            for a in (-1,1):
                m.ell(x+a*8,39,z,5.6,8.4,5.3,'fc852d',7,4,'paper')
        m.group('land_river_fleet')
        self.sail(-121,762,1.08,True)
        self.sail(-315,834,.90,False)
        self.sail(2891,775,1.22,False)
        self.sail(3045,839,.8,True)

    def build(self):
        self.skyline()
        self.settlement()
        self.banks()


def build(town):
    m=town.m
    valley=Valley(m,False)
    valley.build()
    # Architecture near either last quay is still only a few houses from
    # the protagonist. Use the same carved eaves and roof meshes as the shops.
    state=town.rng.getstate()
    town.rng.seed(67131)
    try:
        for x,z,w,d,h,key,detail in ((-151,633,145,79,47,'smoke',1),
                                     (2943,276,133,81,73,'dusk',0),
                                     (2935,502,132,90,55,'reed',0),
                                     (2948,634,143,81,53,'rust',1)):
            town.shop('land_FerryHouse'+str(x),x,z,w,d,h,key,'',detail)
            for s in (-1,1):
                town.lamp(x+s*w*.38,h-6,z,5.4,'b74328',False)
        m.group('land_river_blossoms')
        for x,z in ((-213,642),(-97,644),(-17,647),(2841,598),(2840,636),(3035,620),(2836,954),(-59,970),(2909,982)):
            for i in range(3):
                orchard.crown(m,x+17*i,5+i*3,z-3*i,17,10+i*3,19,'tea' if i==1 else 'jade',1)
                town.spray(x+17*i+6,z+12,11,13)
        for x,z in ((-56,628),(-225,611),(2845,371),(2841,573),(2865,169),(3032,582)):
            town.rock(x,z,23,22)
            town.bamboo(x+15,z,74,5)
    finally:
        town.rng.setstate(state)


def hamlet(village):
    # Retain the source generator's RNG stream and all near-field vegetation.
    # Replace only the old block cliffs beyond the walkable streets.
    for key in list(village.m.parts):
        if key[0]=='mountains':
            del village.m.parts[key]
    Valley(village.m,True).build()

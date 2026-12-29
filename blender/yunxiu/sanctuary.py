"""Architecture for the Luoxia catalogue. The origin of each prototype
is the existing Godot placement, including the 18 cm lift of Xixin Pavilion.
"""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from paifang import *
from scree import block,BLUES
from reedbank import rushes
from levels import Data

GREEN='345660'; MILK='edd496'; PUMICE='afa89f'; OLD='938983'
DOVE='bdb8af'; GREY='7d7c85'; TILE='38435a'
def radial(g,base,n,outer,eave,top,spire,flare,hue,wood,fine=0,rotate=0.):
    # Every panel runs continuously from a common tier to the flared eave.
    # A dark return and copper drip sit between each pair of cap tiles.
    steps=6 if fine else 3
    div=14 if fine else 4
    border=.098 if fine else .057
    for k in range(n):
        left=ring(rotate+k*tau/n)
        right=ring(rotate+(k+1)*tau/n)
        side=(right-left).normalized()
        outward=(left+right).normalized()
        def at(u,t):
            pitch=(1.-t)**1.816
            y=eave+top*pitch+flare*abs(2*u-1)**3.718*t**2.62
            return base+left.lerp(right,u)*(spire+t*(outer-spire))+Y*y
        for i in range(div):
            u0=i/div;u1=(i+1)/div
            tile=vary(hue,g.rng.uniform(.901,1.151))
            for j in range(steps):
                t=j/steps;b=(j+1)/steps
                row=[at(u0,t),at(u1,t),at(u1,b),at(u0,b)]
                g.face(row,'Tile',tile,Y+outward*.25,side)
                if fine:g.face([p-Y*.102 for p in row],'Teak',WALNUT,-Y,side)
                if not i:
                    g.beam(row[0],row[-1],border,border*1.162,'Shale',INK)
                    if fine:g.beam(row[0]+Y*.054,row[-1]+Y*.054,.027,.072,'Bronze',GOLD)
                if fine and t>.14:
                    g.rod(row[0]+Y*.008,row[-1]+Y*.008,.026,'Shale',vary(tile,1.461),6,cap=False)
                if j+1==steps:
                    p,q=row[-1],row[2]
                    g.beam(p-Y*border*.438,q-Y*border*.438,border*1.278,border,'Lacquer',wood)
                    if fine or outer>.74:g.beam(p+outward*.021,q+outward*.021,border*.395,border*1.064,'Bronze',BRASS)
                    if fine:
                        a=p-Y*.134
                        g.rod(a,a+outward*.076,.056,'Tile',hue,7,.046)
                        g.beam(a,a-outward*.664-Y*.034,.071,.067,'Teak',OAK)
                        if i%2==1:g.rod(a+outward*.072,a+outward*.085,.022,'Bronze',GOLD,6)
        if fine:
            end=at(0.,1.)
            high=end+left*.218+Y*.162
            g.beam(end,high,.092,.106,'Tile',INK)
            g.rod(high,high+left*.094+Y*.157,.064,'Bronze',GOLD,6,.011)
            bell(g,end-Y*.169,1.123,GOLD if k%2 else CINNABAR)
            g.beam(at(0.,1.)-Y*.244,at(.5,1.)-Y*.19,.129,.117,'Lacquer',VERDIGRIS)
            g.beam(at(.5,1.)-Y*.19,at(1.,1.)-Y*.244,.129,.117,'Lacquer',VERDIGRIS)

def xixin():
    g=Part('MaplePavilion',P(0,0,0),folder='01 · 洗心亭')
    for y,h,r,mat,tone in [(-.31,.359,2.267,'Ashlar',GREY),(.047,.066,2.239,'Fieldstone',PUMICE),
              (.112,.064,2.146,'Slab',DOVE),(.172,.008,1.944,'Slab','999292')]:
        g.rod(Y*y,Y*(y+h),r,mat,tone,6)
    for j in range(6):
        a=ring(j*tau/6.)
        b=ring((j+1)*tau/6.)
        p=a*1.87+Y*.18;q=b*1.87+Y*.18
        post(g,p,2.961,.123,WINE)
        bracket(g,p+Y*2.858,1.01,WINE)
        for dy,h,t in [(2.713,.164,JADE),(2.824,.061,BRASS),(2.966,.211,CINNABAR)]:
            g.beam(p+Y*dy,q+Y*dy,h,.164,'Lacquer' if t!=BRASS else 'Bronze',t)
        for r in [p,q]:
            c=r.lerp(p if r==q else q,.236)
            g.beam(r+Y*2.262,c+Y*2.642,.107,.081,'Teak',TEA)
            g.beam(r+Y*2.376,c+Y*2.642,.047,.041,'Bronze',GOLD)
        if j%3!=1:
            guard(g,p.lerp(q,.071),q.lerp(p,.071),1,2,.852)
            g.beam(p*.882+Y*.37,q*.882+Y*.37,.123,.254,'Teak',CEDAR)
        else:
            for s in [-1,1]:
                h=p.lerp(q,.143 if s<0 else .857)
                g.beam(h+Y*2.894,h*1.399+Y*2.838,.067,.087,'Lacquer',WINE)
                g.beam(h+Y*2.691,h*1.224+Y*2.832,.056,.049,'Bronze',BRASS)
                hanging(g,h*1.352+Y*2.839,.489,1.016,'ff9847')
        # Five-petal lotus inlay under the roof. Keep the floor mark flush.
        t=a.lerp(b,.5).normalized()
        s=Y.cross(t)
        g.face([Y*.182+t*.12,Y*.182+t*.407+s*.164,Y*.182+t*.867,Y*.182+t*.407-s*.164],
               'Bronze',BRASS,Y)
        g.beam(a*1.352+Y*.18,b*1.352+Y*.18,.007,.061,'Bronze',BRASS)
    g=Part("MapleCanopy",P(0,0,0),folder="01 · 洗心亭")
    g.rod(Y*3.129,Y*3.241,2.186,'Teak',DEEP,6)
    radial(g,O,6,2.908,3.313,1.793,.092,.47,'3a4a61',WINE,1)
    g.lathe(Y*5.017,[(0,.246),(.193,.217),(.296,.131),(.401,.182),(.566,.071),(.618,.112),(.923,.011)],
            'Bronze',[INK,BRASS,GOLD,BRASS,GOLD,BRASS],10)
    hanging(g,Y*3.126,.735,1.614,'ffc368',True)

def walls(g,y,w,d,h,level):
    for sx in [-1,1]:
        for sz in [-1,1]:
            p=P(w*sx,y,d*sz)
            post(g,p,h,.133,WINE)
            bracket(g,p+Y*(h-.126),1.24,CINNABAR)
        # Side screens and deep timber reveals.
        for n in range(3):
            c=P(sx*w,y+h*.468,(n-1)*(2*d/3))
            g.plank(c,(.128,h*.902,2*d/3-.097),'Lacquer','702d26')
            g.plank(c+X*sx*.075,(.057,h*.586,2*d/3-.209),'Window',MILK)
            for k in range(-3,4):
                g.plank(c+X*sx*.132+Z*(k*d*.074),(.052,h*.614,.037),'Lacquer',WALNUT)
            for k in [-1,1]:
                g.plank(c+X*sx*.131+Y*(k*h*.294),(.066,.089,2*d/3-.056),'Teak',CEDAR)
    for side in [-1,1]:
        for i in range(5):
            c=P((i-2)*w*.4,y,d*side)
            if (i!=2 or level) and side==1:
                g.plank(c+Y*h*.483-Z*.098,(w*.4-.011,h,.092),'Lacquer',WINE)
                window(g,c+Y*h*.547,w*.4-.268,h*.538,(i+level)%3,WALNUT,MILK)
                g.plank(c+Y*.379+Z*.023,(w*.4-.208,.493,.1),'Lacquer','8c352f')
                g.plank(c+Y*.387+Z*.069,(w*.4-.321,.366,.041),'Lacquer','692e27')
                coin(g,c+Y*.409+Z*.097,.106,GOLD,1)
            elif side==1:
                for a in [-1,1]:
                    panel=c+P(a*w*.101,h*.451,.02)
                    g.plank(panel,(w*.198,h*.908,.157),'Teak','82312b')
                    g.plank(panel+Z*.087,(w*.179,h*.673,.041),'Lacquer','aa4233')
                    coin(g,panel+P(-a*.139,-.133,.127),.116,BRASS,2)
                    for j in range(2):
                        for k in range(5):
                            disk(g,panel+P((j-.5)*.441,.386*k-.756,.123),.026,GOLD,n=6)
            else:
                g.plank(c+Y*h*.501,(w*.398,h,.131),'Lacquer','733028')
                g.plank(c+Y*h*.51-Z*.082,(w*.346,h*.531,.071),'Window',MILK)
                for k in range(-3,4):
                    g.plank(c+Y*h*.51-Z*.14+X*k*.046*w,(.043,h*.562,.062),'Lacquer',DEEP)
            if i!=4:
                p=c+X*w*.2
                post(g,p,h,.082,WINE)
                bracket(g,p+Y*(h-.139),.834,CINNABAR)
        for k in [-1,1]:
            g.plank(P(0,y+h-.154+k*.069,side*d),(w*2+.18,.124,.234),'Lacquer',JADE if k<0 else DEEP)
            g.plank(P(0,y+h-.141,side*(d+.126)),(w*2,.032,.047),'Bronze',GOLD)
    g.plank(P(0,y+h,0),(w*2+.251,.102,d*2+.27),'Teak',DEEP)

def lodge():
    g=Part('MistLodge',P(13,0,0),folder='02 · 栖云楼')
    for y,w,h,d,tone in [(-.04,7.94,.4,5.02,GREY),(.22,7.78,.12,4.9,OLD),(.32,8.01,.1,5.17,DOVE),
                      (4.31,6.84,.24,4.71,WINE),(4.455,6.89,.06,4.73,BRASS)]:
        g.plank(Y*y,(w,h,d),'Slab' if y<1 else 'Lacquer',tone)
    for i in range(3):
        g.plank(P(0,.05+i*.121,3.002-.266*i),(2.35-.12*i,.13,.42),'Slab',[OLD,PUMICE,DOVE][i])
    walls(g,.37,3.45,2.,3.12,0)
    walls(g,4.485,2.65,1.59,2.455,1)
    for side in [-1,1]:
        guard(g,P(3.336*side,4.482,-2.277),P(3.336*side,4.482,2.277),1,6,.86)
        guard(g,P(-3.333,4.482,2.277*side),P(3.333,4.482,2.277*side),1,9,.86)
        for sign in [-1,1]:
            hanging(g,P(4.321*side,3.763,sign*3.023),.692,1.687,'ff6934')
            bell(g,P(3.989*side,7.458,sign*2.861),1.442,GOLD)
            hanging(g,P(2.949*sign,3.289,2.817*side),.771,1.126,'ffba67',True)
        g.rod(P(side*.81,3.289,2.064),P(side*.81,3.21,2.36),.041,'Bronze',BRASS,6)
        # An openwork balcony bracket and the raised end of the top ridge.
        p=P(side*2.16,9.338,0)
        g.rod(p,p+P(side*.23,.304,0),.144,'Shale',TILE,8,.089)
        g.rod(p+P(side*.23,.301,0),p+P(side*.261,.56,0),.097,'Bronze',BRASS,8,.067)
        g.rod(p+P(side*.26,.551,0),p+P(side*.117,.67,0),.076,'Bronze',GOLD,7,.011)
        bloom_box(g,P(side*2.35,4.571,1.912),1.33,'e46d34',18)
    roof(g,O,9.14,6.27,3.529,.764,TILE,WINE,.517,.835,.207,2)
    roof(g,O,8.134,5.978,7.073,2.161,'31445a',WINE,.697,1.82,.177,2)
    finial(g,Y*9.297,2.617)
    plaque(g,P(0,2.95,2.291),2.468,.692,'263343',BRASS)
    for s in [-1,1]:
        hanging(g,P(1.565*s,3.42,2.421),.589,1.028,'ff6930')

def temple():
    g=Part('TempleWall',P(-7,0,0),folder='03 · 寺墙')
    # One six-metre length repeats on the stepped site. Each end interlocks
    # with the footing of the next and only the exposed edge has a cap.
    for y,h,w,d,mat,tint in [(-.024,.693,6.,.653,'Ashlar',GREY),(.391,.147,6.,.689,'Slab',PUMICE),
            (.531,.129,5.99,.517,'Shale',INK),(1.572,2.066,5.999,.359,'Chalk','b95341'),
            (2.559,.135,6.,.492,'Lacquer',DEEP),(2.669,.064,6.,.571,'Teak',CEDAR)]:
        g.plank(Y*y,(w,h,d),mat,tint)
    for face in [1,-1]:
        out=Z*face
        for u in (-2.817,2.817):
            g.plank(P(u,1.571,.147*face),(.167,2.141,.251),'Lacquer',WINE)
            for h in [.579,2.281,2.476]:
                g.plank(P(u,h,.168*face),(.226,.125,.287),'Teak',WALNUT)
        for x in [-1.732,0,1.732]:
            p=P(x,1.532,.197*face)
            disk(g,p,.599 if x==0 else .369,SLATE,'Shale',20)
            disk(g,p+out*.018,.553 if x==0 else .326,'e1c9a5','Chalk',20)
            coin(g,p+out*.046,.413 if x==0 else .25,WINE if x==0 else JADE,2)
        g.plank(P(0,2.482,.303*face),(6.,.034,.041),'Bronze',GOLD)
        for j in range(16):
            p=P((j+.5)*.375-3.,2.625,.14*face)
            g.beam(p,p+out*.32+Y*.053,.065,.069,'Teak',WALNUT)
    roof(g,O,6.,.891,2.775,.164,TILE,DEEP,.036,.0,.185,2,finial=False)

def lantern_stone():
    g=Part('StoneLamp',P(-11.,0,0),folder='04 · 石灯')
    g.lathe(O,[(-.21,.313),(.079,.314),(.158,.264),(.207,.25),(.266,.146),
        (.669,.112),(.742,.185),(.824,.303),(.884,.304),(.929,.251)],
        'Slab',[GREY,PUMICE,DOVE,PUMICE,OLD,GREY,OLD,DOVE,GREY],6)
    g.rod(Y*.901,Y*1.234,.197,'SilkLamp','ffcc70',6,.189)
    for i in range(6):
        v=ring(i*tau/6)*.221
        g.rod(v+Y*.914,v+Y*1.242,.036,'Shale',OLD,6)
        for h in [.964,1.161]:
            g.rod(v+Y*h,v+Y*(h+.032),.046,'Bronze',BRASS,6)
    for h in [.931,1.213]:
        g.rod(Y*h,Y*(h+.027),.241,'Shale',INK,6)
    g.lathe(O,[(1.23,.247),(1.278,.388),(1.314,.394),(1.363,.249),(1.465,.133),(1.514,.103),(1.585,.032)],
            'Shale',[GREY,DOVE,OLD,GREY,PUMICE,DOVE],6)

def stele():
    g=Part('Tablet',P(-13,0,0),folder='05 · 落霞岭碑')
    g.stone(O-Y*.037,1.379,.462,.836,'Fieldstone',GREY,.046)
    g.stone(Y*.206,1.265,.166,.792,'Slab',PUMICE,.084)
    g.plank(Y*1.133,(.88,1.915,.61),'Slab','ccb99b')
    for s in [-1,1]:
        g.plank(P(.402*s,1.158,.247),(.085,1.76,.158),'Shale',OLD)
        g.plank(P(.304*s,1.183,.312),(.019,1.483,.018),'Bronze',BRASS)
        g.plank(P(0,1.181+s*.761,.312),(.613,.024,.021),'Bronze',BRASS)
        for k in [-1,1]:disk(g,P(s*.31,1.185+k*.764,.318),.047,BRASS,n=4)
        rushes(g,P(.483*s,.25,.177),.379,.447)
    g.stone(Y*2.081,1.141,.141,.785,'Fieldstone',OLD,.052)
    g.rod(Y*2.144,Y*2.29,.501,'Shale','aba090',8,.256)
    for i in range(9):
        t=i*tau/9.
        g.stone(P(cos(t)*.583,.067,sin(t)*.341),.237,.322,.184,'Moss','8f925f',.248,t)
def pagoda():
    g=Part('StonePagoda',P(-16,0,0),folder='06 · 五层石塔')
    for a,b,r,m,t in [(-.379,.147,1.083,'Ashlar',GREY),(.147,.222,1.062,'Slab',DOVE),(.222,.414,.948,'Shale',OLD),
            (.414,.5,.996,'Slab',PUMICE),(.5,.726,.804,'Fieldstone',GREY),(.726,.785,.836,'Slab',PUMICE)]:
        g.rod(Y*a,Y*b,r,m,t,8,turn=pi/8)
    height=.785
    for j in range(5):
        f=1.-.106*j
        h=f*(1.198 if j==0 else .717)
        g.rod(Y*height,Y*(height+h),.631*f,'Slab',PUMICE,8,.617*f,turn=pi/8)
        for delta,r,tint in [(0,.706,GREY),(.093,.686,DOVE),(h/f-.072,.677,GREY),(h/f,.771,OLD)]:
            y=height+f*delta
            g.rod(Y*y,Y*(y+.076*f),r*f,'Slab',tint,8,turn=pi/8)
        for k in range(8):
            u,_,v=basis(k*pi/4)
            c=Y*(height+h*.509)+v*(.596*f)
            g.plank(c,(.239*f,h*.601,.046),'Lacquer','343442',(u,Y,v))
            g.rod(c+v*.017-Y*h*.271,c+v*.017+Y*h*.164,.037*f,'Bronze',GOLD,6,.019*f)
            if j==0:
                g.plank(c+v*.036,(.133,.213,.063),'SilkLamp','ffaa44',(u,Y,v))
                for side in [-1,1]:
                    a=c+u*side*.179*f
                    g.rod(a-Y*h*.354,a+Y*h*.318,.036,'Slab',OLD,6,.031)
            if k%2==0 and j%2==0:bell(g,(v+u*.412)*f*.886+Y*(height+h+.183*f),.528*f,WINE)
        radial(g,Y*height,8,1.057*f,h+.163*f,.247*f,.311*f,.081*f,'697285',GREY,rotate=pi/8)
        height+=h+.449*f
    g.lathe(Y*height,[(0,.337),(.124,.265),(.212,.178),(.319,.261),(.422,.156),(.539,.191),(.618,.081),(.714,.119),(.93,.019)],
            'Bronze',[GREY,PUMICE,OLD,DOVE,BRASS,GOLD,BRASS,GOLD],8)

def pine():
    """Wind-pruned horizontal fans on a twisted trunk. Individual clusters have
    short supporting twigs with overlapping sprays of pixel needles."""
    g=Part("OldPine",P(-22,0,0),folder='07 · 老松')
    r=g.rng.uniform
    def branch(a,b,r0,r1):
        g.rod(a,b,r0,'Teak','57352b',8,r1,turn=.14)
        direct=(b-a).normalized()
        tangent=safe(direct.cross(Z),X)
        lift=direct.cross(tangent)
        for n in range(5 if r0>.12 else 2):
            t=n*tau/5
            v=tangent*cos(t)+lift*sin(t)
            g.rod(a.lerp(b,.06)+v*r0*.84,a.lerp(b,.892)+v*r1*.96,r0*.173,'Teak',
                  '765041' if n%2==0 else '392931',5,r1*.211)
    def needles(o,size):
        def spray(p,arm,width,angle,bright):
            along=Y.cross(arm)
            slope=(arm*sin(angle)+Y*cos(angle)).normalized()
            a=along*width
            b=slope*width*.5
            v=g.rng.choice([.0,.5])
            u=g.rng.choice([.0,1.])
            uv=[(u,v),(1.-u,v),(1.-u,v+.5),(u,v+.5)]
            g.face([p-a-b,p+a-b,p+a+b,p-a+b],'Needles',
                   vary('e4f4d4',bright),Y,uv=uv)
        # Lower sprays bend out over the branches. The top is more horizontal,
        # with a second set breaking the silhouette at almost vertical angles.
        start=r(.0,.7)
        for j in range(9):
            v=ring(start+tau*j/9.)
            a=o+v*r(.418,.656)*size+Y*r(-.054,.104)*size
            g.rod(o-Y*.116*size,a,.038*size,'Teak',DEEP,5,.013*size)
            spray(a+Y*.086*size,v,r(.438,.598)*size,r(.44,.889),r(.86,1.12))
            spray(a-Y*.023*size,v,r(.34,.59)*size,r(1.17,1.571),r(.56,.914))
        for j in range(6):
            v=ring(start+tau*j/6.+.764)
            a=o+v*r(.14,.379)*size+Y*r(.187,.24)*size
            spray(a,v,r(.51,.716)*size,r(.07,1.06),r(.89,1.43))
        spray(o+Y*.371*size,ring(start+1.23),.565*size,1.37,1.439)
    spine=[P(0,-.306,0),P(-.148,.582,.077),P(.058,1.51,.07),P(.488,2.232,-.133),
           P(.611,2.891,-.259),P(.039,3.576,-.384),P(-.608,4.088,-.319),P(-.923,4.887,-.187),
           P(-.724,5.336,-.07),P(-.08,5.911,.016),P(.336,6.132,-.089)]
    for j in range(len(spine)-1):
        a,b=spine[j],spine[j+1]
        s=.348-.026*j
        branch(a,b,s,s-.024)
    for i in range(9):
        v=ring(tau*i/9)
        a=spine[1].lerp(spine[0],.418)
        b=a+v*r(.354,.66)-Y*.16
        branch(a,b,.164,.147)
        branch(b,b+v*r(.322,.71)-Y*.29,.154,.056)
    stems=[(3,(3.212,2.956,-.842),.937),(3,(2.56,3.16,1.123),.89),
           (4,(-1.953,3.315,1.232),.74),(4,(-1.392,3.714,-1.674),.729),
           (5,(1.626,4.302,-2.021),1.022),(6,(-3.019,4.714,-.859),.892),
           (6,(-2.16,4.849,.759),.732),(7,(-1.844,5.537,-.123),.91),
           (7,(.713,5.425,1.345),.788),(8,(1.352,5.556,-.58),.96),
           (9,(-.577,6.028,.291),.936),(10,(.511,6.178,-.286),1.166)]
    for j,(index,tip,s) in enumerate(stems):
        a=spine[index]
        end=P(*tip)
        normal=safe((end-a).cross(Y),X)
        p=a.lerp(end,.393)-Y*.211+normal*.128
        q=a.lerp(end,.816)-Y*.31-normal*.14
        branch(a,p,.127,.095)
        branch(p,q,.096,.066)
        branch(q,end,.067,.033)
        needles(end,s)
        b=q+normal*.44+Y*.139
        branch(p,b,.056,.027)
        needles(b,s*.576)

def main():
    reset('--gray' in sys.argv)
    xixin()
    lodge()
    temple()
    lantern_stone()
    stele()
    pagoda()
    pine()
    # Check bounds of each original site. Leaf tips and eave corners can
    # vary slightly. Movement uses the unmodified posts and reservation discs.
    for item in PARTS:
        if item.name=='MapleCanopy':continue
        bounds=Data['assets'][item.name]
        xyz=item.xyz+next(a.xyz for a in PARTS if a.name=='MapleCanopy')if item.name=='MaplePavilion' else item.xyz
        box=[round(k([v[i]for v in xyz]),3)for k in [min,max]for i in range(3)]
        expected=[bounds[0],-bounds[5],bounds[1],bounds[3],-bounds[2],bounds[4]]
        assert all(abs(a-b)<.148 for a,b in zip(expected,box)),(item.name,expected,box)
        print("prototype",item.name,box)
    publish('yunxiu_sanctuary',P(1.,2.,0),32.4,.429,.336)
if __name__=='__main__':main()

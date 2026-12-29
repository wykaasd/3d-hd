"""Exposed rock strata between the playable mountainside and its skyline.
Build along the original contour, with pine roots pinned to each actual ledge.
No part changes the sampled ground, the roads or the collision fields.
"""
from scree import *
from levels import sample,margin

COLORS=['747d86','6d747e','7b8187','646f7b','737f86','828486','64767c']
CAP=['8f9899','94989d','788a8f','93958a','859699','889295']
GROWTH=[]
def smooth(a,b,x):
    f=between(x,a,b)
    return f*f*(3.-2.*f)

def plant(g,spot,height,kind=0):
    # Record Godot metres, height, width ratio, silhouette and sway seed.
    GROWTH.append([round(v,3) for v in [*spot,height,g.rng.uniform(.72,1.14),kind,g.rng.random()]])

def pineland(g,foot,w,d,height,amount=1,knots=1,cover=.42,foliage=.81):
    r=g.rng.uniform
    top=block(g,foot,w,d,height,g.rng.choice(COLORS),g.rng.choice(CAP),g.rng.choice([6,7]),
              splinters=knots,lean=.173,moss=cover)
    if g.rng.random()>foliage:return top
    count=g.rng.randint(1,amount)
    density=r(.71,1.21)
    angle=r(0,tau)
    for i in range(count):
        radius=r(.053,.246) if count>1 else r(.0,.164)
        root=top+P(w*radius*cos(angle),-.25-height*.033,d*radius*sin(angle))
        angle+=tau/count+r(-.27,.276)
        tall=(3.+min(5.,w*.66))*r(.7,1.31)*density
        plant(g,root,tall,1 if r(0,1)<.186 else 0)
    return top

def shoulder():
    for side in [-1,1]:
        for section in range(5):
            tag=('West' if side<0 else 'East')+str(section+1)
            g=Part('Shelf_'+tag,folder='05 · 叠嶂')
            r=g.rng.uniform
            for i in range(6):
                z=-78.01-26.*section-4.372*i+r(-1.38,1.38)
                # The old medicine house and its furnace face west. Their
                # revolving camera and the eaves own this gap in the high rim.
                forge=1.-smooth(13.,28.,abs(z+151.6)) if side<0 else 0.
                lodge=1.-smooth(10.,25.,abs(z+187.2)) if side<0 else 0.
                crossing=1.-smooth(13.,25.,abs(z+164.)) if side>0 else 0.
                gap=max(forge,lodge,crossing)
                notch=sin(z*.173+side*.311)*3.42+sin(z*.067-side)*2.13
                x=(106.88-forge*13.26-lodge*8.97 if side<0 else 241.54+crossing*5.41)+notch
                y=sample(min(238.,max(110.,x)),z)
                lift=smooth(69.,196.,-z)
                h=.74+.19*sin(z*.13+side*1.315)+.211*cos(z*.341)
                # The wide apron under each shoulder overlaps both the ledge and
                # the setback. It covers the underside even from a reverse orbit.
                w=r(10.,14.8);d=r(9.,14.)
                pre=y-r(1.22,4.19)
                if gap>.084:pre-=2.*gap
                pineland(g,P(x,-3.29,z),w*1.452,d*1.223,pre+3.29,3,0,.62,.66)
                # Middle buttresses echo, but don't repeat, the taller stone.
                heel=P(x+side*r(5.34,9.66),y-r(7.3,11.),z+r(-1.8,1.8))
                rise=(5.+lift*9.4)*h*r(.634,1.134)*(1.-.947*gap)
                pineland(g,heel,w,d,y-heel.y+rise,3,1,.517,.84)
                toe=P(x+side*r(-1.744,2.021),y-r(5.34,8.44),z+r(-1.39,1.772))
                pineland(g,toe,w*.682,d*.79,y-toe.y+rise*r(.092,.76),3,0,.627,.859)
                # Irregular outliers inside the forest break the rectangular
                # planting boundary. Omit those that would break a route.
                t=1.+.331*sin(z*.16)
                for j in range(3):
                    xx=x-side*r(3.,10.8)*t
                    zz=z+r(-2.02,2.063)
                    w1=r(3.24,8.51)
                    if max(gap,lodge)>.04 or margin(xx,zz)<max(w1*.862,8.74):continue
                    ground=sample(xx,zz)
                    if ground<4.:continue
                    foot=P(xx,ground-3.81,zz)
                    cap=r(.77,6.53)*(1.-.151*j)
                    pineland(g,foot,w1,w1*r(.668,1.321),3.81+cap,2,0,.526,.79)
                for j in range(5):
                    xx=x-side*r(-.61,10.6);zz=z+r(-2.45,2.46)
                    if gap>.21 or margin(xx,zz)<7.3:continue
                    y1=sample(xx,zz)
                    if y1<3.:continue
                    plant(g,P(xx,y1-.719,zz),r(5.46,10.1),0 if j%4 else 1)

def back_wall():
    for section in range(5):
        g=Part('Shelf_North'+str(section+1),folder='05 · 叠嶂')
        r=g.rng.uniform
        for i in range(6):
            x=97.+section*31.+5.21*i+r(-1.51,1.51)
            z=-210.+2.434*sin(x*.183)+1.6*cos(x*.281)
            setback=max(1.-smooth(14.,31.,abs(x-136.3)),.843*(1.-smooth(17.,28.,abs(x-172.))))
            z-=setback*13.3
            y=sample(x,-204.)
            if y<13.:continue
            w=r(7.77,12.39)
            y+=r(-2.8,1.99)-setback*4.82
            h=r(7.4,16.57)+1.827*cos(x*.32)
            pineland(g,P(x,y-14.,z-4.925),w*1.32,w*1.34,14.+h,4,1,.562,.814)
            if margin(x,z)<4.8:continue
            pineland(g,P(x,y-10.,z),w,w*.87,10.+h*r(.186,.712),3,1,.664,.83)
            for j in range(3):
                xx=x+r(-2.3,2.3);zz=z+r(1.75,5.1)
                if margin(xx,zz)<4.8:continue
                plant(g,P(xx,sample(xx,zz)-.53,zz),r(5.69,10.73),0 if j else 1)

def further():
    # Lower tiers on the steep flanks, tussocks below the high summit and
    # broken pine stands where vertical rock meets the valley fog.
    for section in range(6):
        g=Part('Shelf_Cloud'+str(section+1),folder='06 · 松涛')
        r=g.rng.uniform
        direction=-1 if section<3 else 1
        for i in range(8):
            x=(82. if direction<0 else 263.)+r(-7.3,7.4)
            z=-78.-(section%3)*45.1-i*5.877+r(-2.8,2.8)
            y=sample(109. if direction<0 else 239.,z)
            if y<3.:y=9.6
            aim=y+13.43+9.36*sin(z*.156)+4.82*cos(z*.376)
            g0=r(6.2,13.34)
            pineland(g,P(x,-2.,z),g0*1.155,g0*1.25,aim,3,1,.31,.854)
            pineland(g,P(x-5.29*direction,-2.,z+2.11),g0*.748,g0,aim*.831,3,1,.53,.743)
            # A larger slope with table-like breaks behind the last spines.
            x+=direction*r(18.,37.)
            h=(21.+42.*smooth(78.,151.,-z))*(.87+.232*sin(z*.181)+r(-.12,.17))
            pineland(g,P(x,5.,z),r(22.,35.),r(18.,26.),h,4,1,.09,.399)
    # Low gullies between the walled town and the groves, framing the canal exits.
    for direction in [-1,1]:
        for section in range(4):
            tag=('West' if direction<0 else 'East')+str(section+1)
            g=Part('Shelf_Glen'+tag,folder='07 · 城郊')
            r=g.rng.uniform
            for i in range(8):
                z=-72.+section*43.23+5.4*i+r(-1.12,1.12)
                if direction<0 and -36.<z<42.:continue
                gap=(1.-smooth(8.,17.,abs(z-43.))) if direction>0 else 0.
                if gap>.041:continue
                x=(77. if direction<0 else 277.)+4.41*sin(z*.091)+r(-2.26,2.24)
                base=7.*smooth(32.,49.,-z)
                w=r(5.3,10.21)
                h=r(3.21,8.91)*(.8+.34*sin(z*.273))
                pineland(g,P(x,base-2.55,z),w,w*r(.821,1.331),h+2.55,3,0,.58,.981)
                pineland(g,P(x+direction*7.1,base-1.5,z+1.92),w*1.618,w*1.523,h*1.55+4.2,4,1,.37,.946)
                if abs(z)<19. or (direction<0 and abs(z)<48.):continue
                # A far rock forest interrupts the half-kilometre ground plane.
                x+=direction*r(24.,48.)
                h=r(19.,36.)+6.69*cos(z*.156)
                pineland(g,P(x,1.,z),r(21.,27.),r(14.,24.),h,4,1,.207,.618)

def model():
    GROWTH.clear()
    shoulder()
    back_wall()
    further()
    broken_pass()
    from outskirts import outskirts
    outskirts()
    target=Build/'中性模型' if '--gray' in sys.argv else Root/'yunxiu'
    target.mkdir(exist_ok=True,parents=True)
    (target/'shelves.json').write_bytes(json.dumps(GROWTH,separators=(',',':')).encode('utf8'))
    print('Pine anchors',len(GROWTH))

def broken_pass():
    """Stepped strata within the old broken bridge cut. The back wall sits
    between the sharp lip of the upper school (44 m) and the deck (28.5 m).
    Keep both snapped ends and the view through the dial free of overhangs."""
    from hiking import creeper
    from reedbank import rushes
    def bench(g,foot,w,d,cap,direction,trees=False,cascade=False):
        rr=g.rng.uniform
        crown=block(g,foot,w,d,cap-foot.y,g.rng.choice(COLORS),g.rng.choice(CAP),
                    n=g.rng.choice((6,7,8)),splinters=1 if cap<31. else 2,
                    moss=rr(.38,.81),lean=.128)
        if trees:
            plant(g,crown-Y*.224,rr(2.07,4.729),1 if rr(0,1)<.18 else 0)
        if cascade:
            lip=crown+direction*(.333*(d if direction.x==0 else w))
            creeper(g,lip-Y*.071,rr(.78,1.588),direction)
        elif rr(0,1)<.69:
            rushes(g,crown-Y*.098,rr(.54,.921),rr(.81,1.264))
        return crown
    g=Part("Break_North",folder='07 · 断桥崖壁')
    rr=g.rng.uniform
    for j,(x,top) in enumerate([(201.61,38.2),(203.41,41.1),(205.88,38.86),(207.529,42.18),
                               (210.28,39.9),(212.38,38.43),(214.123,41.79),(216.3,36.42)]):
        w=rr(3.17,4.22)
        foot=P(x,21.86,-177.18+rr(-.212,.29))
        if 208.5<x<211.5:
            # The far deck directly under the wall is set into a narrow recess.
            foot.z=-177.75
        bench(g,foot,w,2.481,top,Z,j in [2,5,7],j%3!=2)
        if abs(x-210.)<2.3:continue
        heel=foot+P(rr(-.31,.31),-1.,1.237)
        bench(g,heel,w*.771,2.68,rr(29.82,35.71),Z,j%2,j%2==0)
        for k in range(2):
            bench(g,heel+P(rr(-.83,.92),-.366,rr(.88,2.32)),rr(1.218,2.651),
                  rr(1.49,2.77),rr(23.19,28.21),Z,k==1)
    for side in [-1,1]:
        g=Part('Break_'+('Left' if side<0 else 'Right'),folder='07 · 断桥崖壁')
        rr=g.rng.uniform
        for j in range(6):
            z=-174.69+j*1.776+rr(-.31,.31)
            x=(201.883 if side<0 else 219.601)+rr(-.48,.49)
            if side<0 and z>-169.:continue
            w=rr(2.727,3.57)
            top=sample(x+side*2.06,z)+rr(-2.53,1.33)
            normal=-X*side
            p=P(x,20.605,z)
            bench(g,p,w,rr(2.73,4.17),top,normal,j%2==1,j%3!=2)
            p+=normal*1.576+Z*.317
            bench(g,p,w*.69,rr(1.939,2.845),rr(26.3,min(32.71,top-.84)),normal,j%2==0,j%3==2)
            for i in range(2):
                q=p+normal*rr(.81,2.046)+Z*rr(-.826,.839)
                bench(g,q,rr(1.74,2.218),rr(1.21,2.591),rr(22.54,25.84),normal,i==1)
    # Roots on the lip. Leave the existing path and viewing radius open.
    g=Part('Break_Lip',folder='07 · 断桥崖壁')
    rr=g.rng.uniform
    for x,z,w,h in [(196.163,-165.822,1.54,.466),(195.443,-165.529,.977,.395),
                    (196.923,-166.169,1.32,.541),(195.979,-166.915,1.446,1.18),
                    (197.364,-166.35,.731,.492),(197.654,-165.727,.72,.672),
                    (196.371,-165.226,.661,.289),(197.724,-166.048,.73,.19)]:
        top=block(g,P(x,sample(x,z)-.81,z),w,w*rr(.721,1.181),h+.81,
                  g.rng.choice(SHALE),n=7,moss=.669)
        if abs(x-196.25)>.41:rushes(g,top-Y*.098,.56,rr(.74,1.37))

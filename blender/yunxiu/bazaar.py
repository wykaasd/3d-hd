"""Market tools and foodstuffs. Fixed stalls occupy the 20 old street anchors."""
from towncraft import *

def table(g,p,w,d,h=.786,shade=OAK):
    for s in [-1,1]:
        for t in [-1,1]:
            q=p+P(s*(w*.5-.091),0,t*(d*.5-.088))
            g.plank(q+Y*h*.467,(.082,h*.956,.082),'Teak',WALNUT)
        g.plank(p+P(0,h-.127,s*(d*.5-.112)),(w-.092,.121,.093),'Teak',CEDAR)
        g.plank(p+P(s*(w*.5-.098),h*.405,0),(.052,.048,d-.152),'Teak',WALNUT)
    k=max(2,round(d/.239))
    for j in range(k):
        g.plank(p+P(0,h-.034,d*((j+.5)/k-.5)),(w,.068,d/k-.004),'Teak',vary(shade,g.rng.uniform(.827,1.099)))
def tea_service(g,p):
    jar(g,p,.131,.14,'2b7372')
    g.rod(p+Y*.131,p+Y*.17,.106,'Porcelain',LIME,8,.041)
    g.rod(p+Y*.181,p+Y*.202,.029,'Bronze',GOLD,8,.027)
    g.rod(p+P(.096,.052,0),p+P(.217,.171,0),.039,'Porcelain',JADE,7,.022)
    for k in range(6):
        a=(k-3)*pi/6
        def q(t):return p+P(-.105-.085*cos(t),.085+.063*sin(t),0)
        g.rod(q(a),q(a+pi/6),.013,'Bronze',BRASS,5,cap=False)
    for j in range(4):
        q=p+ring(j*tau/4+.664)*.359
        g.rod(q,q+Y*.081,.051,'Porcelain','ecdcb1',8,.077)
        g.rod(q+Y*.08,q+Y*.083,.062,'Porcelain','a25d24',8)

def fruit(g,p,scale,hue='d35a2d',herb=False):
    basket(g,p,.329*scale,.183*scale,FLAX)
    for j in range(13):
        t=(j+.41)*2.39996
        d=sqrt(j/13)*scale
        q=p+ring(t)*d*.229+Y*scale*(.351-.106*d)
        if herb:
            g.rod(q+Z*.073,q-Z*.134+Y*.051,.048*scale,'Silk',vary(hue,g.rng.uniform(.764,1.263)),6,.034*scale)
            for s in [-1,1]:
                g.face([q+Z*.091,q+Y*.114+X*s*.098,q+Y*.036+Z*.116],'Silk','7fb653',Y)
        else:
            pigment=vary(hue,g.rng.uniform(.713,1.209))
            g.rod(q-Y*scale*.082,q+Y*.037*scale,.061*scale,'Silk',pigment,7,.094*scale)
            g.rod(q+Y*.034*scale,q+Y*.093*scale,.094*scale,'Silk',vary(pigment,1.271),7,.042*scale)
            if not j%2:g.rod(q+Y*.079,q+Y*.143+X*.043,.024,'Silk','729344',5,.011)

def fish(g,p,s=.77):
    # Crossed fins and pale bellies on split-bamboo trays.
    for j in range(3):
        q=p+Z*s*(j-1)*.19
        g.rod(q-X*s*.236,q+X*s*.136,s*.019,'Porcelain','457485',8,s*.085)
        g.rod(q+X*s*.136,q+X*s*.244,s*.086,'Porcelain','a9caca',8,s*.013)
        for t in [-1,1]:
            g.face([q-X*s*.164,q-X*.347*s+Z*s*.082*t,q-X*.238*s],'Silk',JADE,Y)
        disk(g,q+s*(X*.176+Y*.078),.018*s,DEEP,'Teak',6,Y)

def dumplings(g,p,levels=2):
    h=0
    for j in range(levels):
        q=p+Y*h
        g.rod(q,q+Y*.189,.371,'Woven','b87a3c',14,.381)
        for d in [.016,.156]:
            g.rod(q+Y*d,q+Y*(d+.036),.392,'Woven',FLAX,14)
        h+=.194
    g.rod(p+Y*h,p+Y*(h+.009),.353,'Reed',LIME,14)
    for i in range(7):
        q=p+Y*h+ring(i*tau/6)*(.216 if i<6 else 0)
        g.rod(q,q+Y*.064,.092,'Chalk','ffddac',7,.096)
        g.rod(q+Y*.063,q+Y*.149,.096,'Chalk','fff2cd',7,.04)
        for s in [-1,1]:g.beam(q+P(.071*s,.081,.029),q+P(.029*s,.148,0),.012,.018,'Chalk','dcc488')

def crate(g,p,w,d,h,bound=False):
    g.plank(p+Y*h*.5,(w,h,d),'Teak',OAK)
    for sign in [-1,1]:
        for t in [-1,1]:
            g.plank(p+P(sign*w*.45,h*.5,t*d*.502),(.086,h+.024,.087),'Teak',CEDAR)
            g.plank(p+P(0,h*(.5+t*.431),sign*d*.51),(w+.043,.089,.093),'Teak',WALNUT)
        if bound:
            g.plank(p+P(sign*w*.252,h*.501,0),(.067,h+.039,d+.119),'Woven',FLAX)
        else:
            g.beam(p+P(-w*.408,.096,sign*d*.557),p+P(w*.408,h-.096,sign*d*.557),.059,.089,'Teak','c7844e')
def canopy(g,w,front,back,y,hue,hem,style=0):
    # Five wooden ribs carry a sagging cloth in a shallow cantilever.
    for side in [-1,1]:
        q=P(side*(w*.5-.281),0,back+.153)
        g.plank(q+Y*y*.5,(.104,y,.106),'Teak',WALNUT)
        g.beam(q+Y*(y-.712),q+Y*(y-.169)+Z*.819,.062,.072,'Teak',OAK)
        g.beam(q+Y*(y-.086)-Z*.207,q+Y*(y-.483)+Z*(front-back-.099),.078,.092,'Teak',WALNUT)
        finial(g,q+Y*(y-.036),.632)
    g.plank(P(0,y-.056,back),(w+.098,.092,.073),'Teak',WALNUT)
    g.plank(P(0,y-.496,front),(w+.12,.075,.086),'Teak',CEDAR)
    n=9
    for i in range(n):
        x=w*((i+.5)/n-.5)
        def q(u,v):
            return P(x+(u-.5)*w/n,y-.451*v-.071*sin(pi*v)-.027*sin(pi*u),back+(front-back)*v)
        col=hue
        if style==1 and i%3==1:col=LIME
        if style==2 and i in [0,1,7,8]:col=hem
        col=vary(col,g.rng.uniform(.925,1.104))
        for j in range(4):
            for k in range(2):
                a,b=k/2,(k+1)/2
                t,r=j/4,(j+1)/4
                g.face([q(a,t),q(b,t),q(b,r),q(a,r)],'Silk',col,Y)
        if i in [0,2,4,6,8]:
            g.beam(q(0,0)-Y*.056,q(0,1)-Y*.089,.031,.039,'Teak',WALNUT)
        a,b,c=q(0,1),q(1,1),q(.5,1)
        g.face([a,b,b-Y*.135,c-Y*.18,a-Y*.135],'Silk',col,Z)
        g.face([a-Y*.147,c-Y*.19,b-Y*.147,b-Y*.113,c-Y*.156,a-Y*.113],'Lozenge',hem,Z)
        if style==0 and i%2:disk(g,c+Z*.023-Y*.081,.041,hem)
    hanging(g,P(-w*.373,y-.57,front-.024),.268,.744,'ff943f',style==2)

def stall(g,kind,i):
    schemes={'Tea':('275e5d',BRASS,1),'Produce':('b34630',GOLD,2),'Cloth':('443c70','eac690',1),'Lantern':('d39642',WINE,0),
        'Kites':('367786','f4c07d',2),'Bamboo':('658157','f3d49a',0),'Paper':('324c65','d6a56b',2),'Cakes':('bf672a','fed885',1),
        'Iron':('536472','c08455',0),'Spices':('98473e','dfaa71',1),'Fish':('296f80','fffabb',1)}
    hue,hem,style=schemes[kind]
    tall=.87 if i%2 else .789
    table(g,P(0,0,.164),3.227,1.035,tall)
    if kind not in ['Paper','Bamboo','Iron']:
        g.plank(P(0,.395,.231),(3.094,.702,.804),'Teak',CEDAR)
        for j in range(9):
            g.plank(P((j-4)*.326,.396,.647),(.299,.57,.047),'Teak',vary(OAK,g.rng.uniform(.77,1.126)))
        g.plank(P(0,.116,.671),(3.116,.116,.091),'Teak',WALNUT)
        cloth(g,P(0,tall-.096,.708),2.916,.237,.042,hue,hem,5,kind=='Tea')
    else:
        for s in [-1,1]:crate(g,P(s*1.06,.0,.184),.592,.729,.48,s<0)
    if kind not in ['Bamboo','Iron','Fish']:
        canopy(g,3.438,.827,-.807,2.763,hue,hem,style)
    else:
        # Open split-bamboo roof makes the tools visible from the street.
        for s in [-1,1]:
            post(g,P(s*1.443,.0,-.538),2.19,.072,WALNUT)
        g.plank(P(0,2.147,-.579),(3.389,.076,.113),'Teak',WALNUT)
        roof(g,P(0,0,-.021),3.45,1.75,2.098,.373,'938258' if kind!='Iron' else SLATE,JADE,.181,.083,.273,0,kind!='Iron',False)
        cloth(g,P(-.796,1.994,.734),1.409,.225,.032,hue,hem,4)
    if kind in ['Tea','Produce','Spices']:
        for j in [-1,0,1]:
            q=P(j*.878,tall,.183)
            if kind=='Tea':
                if j:jar(g,q,.277,.479,'38766c' if j<0 else 'ac5737')
                else:tea_service(g,q)
            else:
                colors=['c83e32','f2983f','94b343'] if kind=='Produce' else ['cd6541','97a131','bc3947']
                fruit(g,q,1.134,colors[j+1],kind=='Spices')
    elif kind=='Lantern':
        for j in range(5):
            q=P((j-2)*.538,2.266,-.286)
            hanging(g,q,.627-.234*cos(j*1.78),1.047,'f97634' if j%2 else 'ffd475',j==2)
            lantern(g,P((j-2)*.482,tall+.21,.307),.796,'e55435' if j%3==1 else 'ff9b4d',j%3==2,False)
    elif kind=='Fish':
        for j in [-1,0,1]:
            q=P(j*.929,tall,.128)
            g.plank(q+Y*.073,(.821,.123,.712),'Woven',FLAX)
            fish(g,q+Y*.176,1.034)
            for k in [-1,1]:
                line(g,q+Y*1.24+X*.161*k-Z*.498,q+Y*.829+X*.161*k-Z*.516,.06,.009,'Woven',FLAX,5)
                g.rod(q+Y*.579+X*.161*k-Z*.519,q+Y*.852+X*.161*k-Z*.503,.071,'Porcelain',JADE,7,.031)
    elif kind=='Kites':
        for j in [-1,0,1]:
            c=P(j*.799,1.569-.149*j,-.077)
            a=[c+Y*.45,c+X*.367,c-Y*.354,c-X*.367]
            for k in range(4):
                g.face([c,a[k-1],a[k]],'Silk',[WINE,BRASS,JADE,LIME][(k+j)%4],Z)
            g.beam(a[0],a[2],.027,.023,'Teak',OAK)
            g.beam(a[1],a[3],.027,.023,'Teak',OAK)
            g.beam(a[2],c+P(.112,-.674,.094),.042,.016,'Silk',CINNABAR)
            basket(g,P(j*.839,tall,.231),.207,.269)
    elif kind in ['Cloth','Paper']:
        for j in [-1,0,1]:
            q=P(.862*j,tall,.351)
            stacks(g,q,5+j,kind=='Paper')
            if kind=='Paper':paper_scrolls(g,q-Z*.401,6)
            else:cloth(g,P(.861*j,2.224,-.265),.839,.826-.143*j,.072,[CINNABAR,CREAM,JADE][j+1],GOLD,2)
    elif kind=='Bamboo':
        for i in range(3):basket(g,P((i-1)*.758,tall,.334),.303,.181+.105*i,'d49a59')
        for i in range(9):
            q=P(-1.224+.289*i,tall,-.26)
            g.rod(q,q+Y*g.rng.uniform(.537,1.342),.047,'Reed',g.rng.choice([FLAX,'7e974c','7b794b']),7,.026)
    elif kind=='Iron':
        for j in range(4):
            p=P(.685*(j-1.5),tall,.113)
            g.plank(p+Y*.123,(.578,.198,.432),'Teak',DEEP)
            g.beam(p-X*.222+Y*.297,p+X*.239+Y*.297,.104,.116,'Bronze',GRANITE)
            g.rod(p-X*.309+Y*.298,p-X*.138+Y*.298,.038,'Teak',WALNUT,7)
    elif kind=='Cakes':
        for j in [-1,0,1]:dumplings(g,P(j*.96,tall,.112),j+2)

def props(g,kind):
    if kind=='Teahouse':
        table(g,O,1.563,1.239,.834)
        tea_service(g,Y*.834)
        for s in [-1,1]:table(g,Z*.847*s,.737,.4,.415)
    if kind=='Wine':
        for j in range(5):
            p=P(-.704+(j%3)*.682+(j//3)*.312,0,-.312+(j//3)*.68)
            r=g.rng.uniform(.262,.319)
            h=g.rng.uniform(.743,1.078)
            jar(g,p,r,h,g.rng.choice(['925337','6e4030','734337']))
            g.rod(p+Y*h,p+Y*(h+.096),r*.761,'Silk','b73327',8,r*.638)
            g.rod(p+Y*(h+.026),p+Y*(h+.066),r*.788,'Woven',GOLD,8,r*.697)
            plaque(g,p+Y*.571+Z*r,.166,.239,WINE,GOLD,False)
    if kind=='Steamer':
        table(g,O,2.128,.932,.857)
        for i in [-1,1]:dumplings(g,P(i*.537,.857,0),4 if i==1 else 3)
    if kind=='Remedies':
        table(g,O,2.856,1.023,.818)
        for j in range(4):
            p=X*.681*(j-1.5)+Y*.825
            fruit(g,p,.923,['708044','d7a74e','b74938','80a743'][j],j!=1)
            g.plank(p+P(0,.012,.439),(.261,.025,.124),'Paper','f7d6a1')
        for j in range(6):
            jar(g,P((j-2.5)*.381,.038,0),.167,.408 if j%2 else .526,JADE if j%3 else '9a5538')
    if kind=='Cargo':
        for k in [-1,1]:crate(g,P(.432*k,0,.061),.801,.979,.692,k<0)
        crate(g,P(-.284,.726,.018),.865,.718,.576,True)
        jar(g,P(.566,.734,0),.215,.489,'416873')
        for i in [-1,1]:basket(g,P(.457*i,.012,.898),.282,.413,FLAX)
    if kind=='Handcart':
        table(g,P(0,.449,-.083),1.343,1.902,.268)
        for s in [-1,1]:
            q=P(s*.723,.451,0)
            for i in range(12):
                def p(k):return q+(Y*cos(k*tau/12)+Z*sin(k*tau/12))*.419
                g.beam(q,p(i),.048,.046,'Teak',OAK,X)
                g.beam(p(i),p(i+1),.096,.072,'Teak',WALNUT,X)
            g.rod(q-X*.124,q+X*.117,.093,'Bronze',BRASS,8)
            g.beam(P(s*.484,.517,-1.042),P(s*.466,.737,1.64),.093,.11,'Teak',CEDAR)
            crate(g,P(.0,.716,s*.417),1.119,.747,.691,s>0)
        g.rod(P(-.756,.452,0),P(.756,.452,0),.078,'Teak',WALNUT,7)
    if kind.startswith('Awning'):
        # Material-only overhang above the threshold, no extra legs on the
        # game path. The two braces end behind the original collision edge.
        i=int(kind[-1])
        c=[CINNABAR,JADE,'be8742','695080'][i]
        for s in [-1,1]:
            g.beam(P(s*1.139,1.997,-.216),P(s*1.139,2.354,.438),.073,.081,'Teak',WALNUT)
        for j in range(9):
            x=(j-4)*.272
            g.beam(P(x,2.462,-.138),P(x,2.201,.839),.048,.274,'Silk',c)
        cloth(g,P(0,2.199,.828),2.459,.203,.029,c,FLAX,5)

def umbrella(g,h=3.134,r=1.586):
    g.rod(O,Y*(h+.137),.06,'Teak',WALNUT,9,.052)
    g.rod(O,Y*.196,.213,'Fieldstone',SLATE,9,.178)
    for j in range(24):
        v=ring(j*pi/12);u=ring((j+1)*pi/12)
        def pt(axis,k):return axis*r*k+Y*(h-.314*k-.19*k*k)
        tone=['a93c34','c44e38','bd4f3c','ca573d'][j%4]
        for a,b,color in [(0,.262,WINE),(.262,.31,GOLD),(.31,.811,tone),(.811,.846,FLAX),(.846,.967,tone),(.967,1.,WINE)]:
            if a:g.face([pt(u,a),pt(v,a),pt(v,b),pt(u,b)],'Silk',color,Y)
            else:g.face([pt(v,0),pt(v,b),pt(u,b)],'Silk',color,Y)
        g.rod(pt(v,0)-Y*.013,pt(v,1.028)-Y*.019,.017,'Teak','cc8a51',5,cap=False)
        g.rod(pt(v,.417)-Y*.046,Y*(h-.763),.011,'Teak',OAK,5,cap=False)
    finial(g,Y*(h+.043),.784)

def streetlamp(g):
    # The two light cores overlap the actual omni light at every lamp scale.
    g.stone(Y*.061,.524,.171,.583,'Fieldstone',GRANITE,.114)
    g.lathe(O,[(.14,.164),(.291,.155),(.39,.134),(.413,.161),(.512,.142),(.583,.109)],'Slab',[MORTAR,GRANITE,SLATE],8)
    g.rod(Y*.438,Y*2.671,.105,'Lacquer',CEDAR,8,.077)
    for y in [.569,.76,1.943,2.399]:
        g.rod(Y*y,Y*(y+.047),.117,'Bronze',BRASS,8)
    g.lathe(O,[(2.334,.139),(2.483,.169),(2.608,.349),(2.649,.326)],'Lacquer',[VERDIGRIS,JADE,DEEP],8)
    g.rod(Y*2.619,Y*3.224,.244,'SilkLamp','ffba70',8,.251,turn=pi/8)
    for j in range(8):
        a=ring((j+.5)*pi/4)*.242
        g.rod(a+Y*2.602,a+Y*3.264,.018,'Lacquer',WINE,5)
    for k in [2.664,3.183]:
        g.rod(Y*k,Y*(k+.037),.266,'Lacquer',JADE,8,turn=pi/8)
    for j in range(4):
        a,b=ring((j+.5)*pi*.5),ring((j+1.5)*pi*.5)
        base=Y*3.292
        g.face([base+a*.542,base+b*.542,base+Y*.194],'Tile',SLATE,Y)
        g.beam(base+a*.545,base+b*.545,.06,.059,'Teak',WALNUT)
        g.beam(base+a*.559,base+Y*.21,.043,.037,'Bronze',BRASS)
        g.beam(base+a*.543,base+a*.59+Y*.063,.036,.037,'Tile',JADE)
    finial(g,Y*3.471,.922)
def procession(g):
    for s in [-1,1]:
        o=X*4.6*s
        post(g,o,4.643,.096,WALNUT,SLATE)
        finial(g,o+Y*4.608,1.22)
        hanging(g,o+Y*4.23+Z*.151,.512,1.166,'f15c27')
    a=X*-4.6+Y*4.246;b=X*4.6+Y*4.246
    line(g,a,b,.95,.021,'Woven',DEEP,32)
    line(g,a+Y*.267,b+Y*.267,.683,.014,'Woven',FLAX,18)
    for i in range(11):
        t=(i+1)/12
        p=a.lerp(b,t)-Y*(4*t*(1-t)*.95)
        hanging(g,p,.314,.914,'ff6a33' if i%2==0 else 'ffbd65',i%2==1)
        q=p+Y*.185
        g.face([q-X*.121,q+X*.121,q-Y*.201],'Silk',JADE if i%3 else BRASS,Z)

def banner(g):
    post(g,O,3.994,.085,CEDAR,GRANITE)
    finial(g,Y*3.996,1.142)
    g.plank(P(.516,3.751,0),(1.448,.093,.078),'Teak',WALNUT)
    g.rod(P(1.212,3.746,0),P(1.337,3.742,0),.076,'Bronze',BRASS,7,.053)
    cloth(g,P(.651,3.662,0),.752,1.95,.097,WINE,BRASS,1)
    coin(g,P(.65,3.159,.066),.238,CREAM,2)
    for i in range(3):
        c=P(.47+i*.18,1.638,.098)
        g.beam(c,c+P(-.051,-.28,0),.059,.023,'Silk',BRASS,Z)
def wall(g):
    g.plank(Y*.884,(3.,1.938,.371),'Chalk','dfcfb1')
    g.plank(Y*.149,(3.061,.447,.429),'Ashlar','857569')
    for sign in [-1,1]:
        g.plank(P(sign*1.421,.908,0),(.158,1.937,.433),'Teak',CEDAR)
        g.plank(P(0,1.812,sign*.19),(3.031,.112,.107),'Lacquer',JADE)
        for j in range(14):
            p=P((j-6.5)*.218,2.006,0)
            q=p+Z*sign*.312-Y*.13
            g.beam(p,q,.086,.219,'Tile',SLATE)
            g.rod(p-Y*.006,q+Y*.043,.043,'Tile',GRANITE,6)
    g.plank(Y*2.054,(3.112,.098,.137),'Tile',INK)
def garden(g):
    # Smaller flowers leave the signboard and the first step in view.
    for j in range(8):
        q=P(g.rng.uniform(-.796,.796),0,g.rng.uniform(-.195,.219))
        g.stone(q,.432,.247,.354,'Fieldstone','6b764d',.167,j*.276)
        for i in range(8):
            p=q+ring(i*2.276)*.127
            top=q+ring(i*2.276)*.284+Y*g.rng.uniform(.164,.613)
            # A crease down the middle gives each leaf two proper UV islands.
            # A constant world-Z edge collapsed when a leaf pointed east.
            shade=g.rng.choice(['658d47','376656','83a253'])
            edge=Y.cross(top-p).normalized()*.062
            mid=p.lerp(top,.489)-Y*.027
            g.face([p,mid+edge,top],'Silk',shade,Y,top-p)
            g.face([p,mid-edge,top],'Silk',vary(shade,.791),Y,top-p)
            if i%3==1:g.rod(top-Y*.069,top,.043,'Silk',CREAM if j%2 else CINNABAR,5,.084)

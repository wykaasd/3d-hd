"""The north bank. Anchors are the clear approach beside each door."""
from math import sin,cos,pi,tau
from random import Random
from brushwork import Brush, screen, crane, bell, landscape, sprig, lotus, clouds
SPECS = [
('西市','春水茶房',78,251,'inn','陶二姐','茶','烘一笼新茶','烘笼里的茶叶卷起了边，梗上还带着余温。','刚烘好的茶，先尝一口。嫌浓我再给你添水。','这壶留给打更的。你坐，我再烧一壶。','茶梗一折就断。二姐点点头，把茶叶倒出来晾凉。'),
('西市','唐家饼店',239,260,'kitchen','唐叔','饼','翻一炉芝麻饼','锅边几张饼已鼓了起来，芝麻还朝上。','锅边那块小的，抹了双份的糖。别叫你婶瞧见。','炉火还没灭。想吃热的？帮我翻个面。','饼翻过来，底下已经焦黄。唐叔拿铲子盛了出来。'),
('塔前街','问仙塔',518,290,'shrine','温道长','星','转动浑仪','铜环边一排小刻痕，每隔七个便点一粒朱砂。','轻轻拨外头那圈。盯着红点，别转过头了。','塔尖上风大，今晚在底下看星星就成。','三点朱砂排成一线。手一松，铜环稳稳停住了。'),
('塔前街','清河西哨',766,226,'hall','庞哨长','关','校准刻漏','水瓢柄上用刀刻着“喝水那只在左边”。','这刻漏慢了些。帮我看看水够不够。','夜里凉。你先进来，门口风大。','水添到刻线，浮箭升了上来。梆子也正好响了。'),
('塔前街','北门东楼',990,214,'study','柳书吏','图','拼接驿路图','图的东角补过三次，破口全在同一条河上。','河边那段驿路你熟吗？帮我对一对这两张图。','别踩地上的纸。给明早进山的人描的，墨还没干。','两张图对齐了。原本断开的细红线连上了山脚的渡口。'),
('塔前街','锦云绣庄',1139,276,'workshop','秋云','绣','补一朵梅花','绷架上的梅枝还差个花苞，丝线藏在线轴底下。','红丝缠在线轴底下了。轻点抽，别扯断了。','你站灯那头去，正好替我挡挡风。','枝头多了一颗红花苞。秋云替你把线头藏到了背面。'),
('塔前街','老白酒坊',1242,334,'shop','白掌柜','曲','压酒曲','甑边铺了块麻布，底下的麦粉还松着。','这缸是醋。做酒曲用的麦粉在麻布底下。','酒曲要压实，搬起来才不会散。你试试。','掀起麻布，曲坯上留了个掌印。白掌柜伸手来比大小。'),
('河街','水阁茶寮',65,654,'garden','荇娘','荷','分一盏荷露','盏上搭着半片荷叶，叶脉间聚着水珠。','坐窗边吧。船来没来，往下一瞧就知道。','今晚卖完这壶我就回对岸。你也等船？','露珠沿着叶尖落进盏里。荇娘添了些热茶，递给你。'),
('河街','船家酒肆',395,655,'inn','黄四','船','摆渡船饭','一张矮桌，四副碗筷，凳子却有五张。','别往那张凳子上坐，船老大拿它搁伤脚呢。','船老大脚伤了。碗往这头摆，他好够着。','湿布一垫，碗筷稳当多了。黄四把饭菜也端上桌。'),
('河街','百草香铺',826,655,'shop','荀婆婆','香','研一炉合香','石碗里放着一把干橘皮，旁边堆着柏叶。','香粉不怕你闻。可别冲着碟子打喷嚏。','睡不着？把这包搁枕边，别点着。','石杵打了几个转，橘皮和柏叶的气味慢慢透了出来。'),
('河街','缆桥绣铺',1291,651,'workshop','巧姐','帆','缝一面船旗','旗角绣着窄窄的一条白边，边上挂了两枚小铃。','船一离岸，旗上的花样就看不清了。添道白边吧。','明早船就到，我得赶在天亮前把旗缝好。','你把边角压实，巧姐穿上绳扣，挂到窗前试了试风。'),
('双鱼坊','青靛小院',1422,248,'garden','杜婶','靛','搅开靛泥','木棒上有道蓝印，正好齐着缸里的水面。','你瞧这两块布，哪块蓝些？右边那块多染了一遍。','这缸得守一宿。你帮我看一会儿，我去添碗饭。','水面翻出一层铜色的光。杜婶捞了一块布，挂上了竹竿。'),
('双鱼坊','晒花纸坊',1750,246,'workshop','戴九','纸','抄一张花笺','竹帘底下还夹着几片碎花瓣。','慢慢抬，水漏干了再翻过来。','花瓣就剩这一撮了。挑三瓣好看的放上去。','湿纸贴上白墙，三瓣桂花浮在纸角。'),
('书院街','清河讲堂',2064,571,'study','姚夫子','读','给蒙童批字','纸上写了一排“人”，最后一个还没干透。','坐窗边那个总往河上看。今儿他爹的船回来。','孩子都走了。你来帮我收收桌上的纸。','你圈了一个。夫子把纸举起来，指着那一撇夸了两句。'),
('书院街','观潮钟阁',2251,253,'shrine','哑叔','钟','撞响铜钟','槌柄上常握的那段，摸着又光又滑。','（老人拿手背当钟，伸出一根指头，轻轻碰了碰。）','（老人指了指楼下睡着的孩子，把木槌递给你。）','你按住槌尾，只让它轻轻碰了一下。老人笑着点头。'),
('铸钟巷','矿石行',2347,248,'shop','石六','矿','挑一块铜矿','一只浅筛，几粒带绿斑的矿石压在筛沿。','拣带绿斑的那几块。光看石头发亮可挑不准。','这时候看颜色不准。拿在手里掂掂。','你挑了最沉的一块。石六凿开一角，露出细密的铜星。'),
('铸钟巷','范模作坊',2664,253,'workshop','范小满','模','拓一圈钟纹','两半泥模扣在一起，接缝处对着两尾游鱼。','先把纸贴在鱼尾上，顺着鱼鳞一点点按。','等泥干要好久。你饿不饿？后头有粥。','鱼鳞一片片从纸背鼓出来，最细的那片也没破。'),
('铸钟巷','三炉铜场',2486,560,'kiln','武师傅','炉','拉一趟风箱','风箱木柄让人握得发亮，底下垫着一张旧蒲席。','我把炉门打开，你再拉风箱。','别闹大动静。守后半夜那两个刚睡着。','炉火一旺，头顶那根房梁也照红了。'),
('书院街','水榭棋社',1795,600,'hall','陶先生','棋','替白棋落子','棋盘当中挤满了黑子，角上还空着几处。','白棋快没地方走了。你看，角上还能落子吗？','还没散呢。对面那位下着下着睡着了。','你在角上落下一子。对座的人凑过来，仔细数了数气。')]
HOSTS=[49,74,76,64,56,51,78,53,66,73,55,75,52,80,72,60,57,70,68]
ROOMS=[dict(id='north_%02d'%(i+1),area=a,name=n,door=[x,z],theme=k,host=h,emblem=badge,use=u,desc=d,day=day,night=night,result=r,actor=HOSTS[i]) for i,(a,n,x,z,k,h,badge,u,d,day,night,r) in enumerate(SPECS)]

def build(m,room_id):
    j=int(room_id[-2:])-1
    rng=Random(4119+j)
    B,L,C,E,Q=m.box,m.beam,m.tube,m.ell,m.quad
    oak='854936';ink='352636';gold='e9b55e';milk='f3dec0';jade='3c8078';red='a33624'
    def pole(x,z,y,h,r,col,cap=None,mat='wood'):
        C((x,y,z),(x,y+h,z),r,col,12,cap,mat)
    def vase(x,z,y,s,c):
        for a,b,r,R in [(0,2,6,6),(2,9,6,9),(9,14,9,7),(14,18,7,4),(18,22,4,4),(22,23,5,5)]:
            pole(x,z,y+a*s,(b-a)*s,r*s,c if a not in [0,22] else gold,R*s,'gold' if a in [0,22] else 'solid')
        pole(x,z,22.98*s+y,.15,3.9*s,ink)
    def table(x,z,w,d,h):
        B(x,h-3,z,w,4,d,ink,'wood')
        B(x,h,z,w+2,2,d+2,'a8663d','wood')
        B(x,h-5,z+d/2,w,4,2,'854822','brocade')
        for a in (-1,1):
            for b in (-1,1):
                u=x+(w/2-4)*a;v=z+(d/2-4)*b
                B(u,h/2-2,v,4,h-4,4,oak,'wood')
                B(u,3,v,5,3,5,gold,'gold')
    def book(x,z,y,c):
        B(x,y+1,z,18,2,12,milk,'paper')
        B(x,y+2.46,z,19,.9,13,c,'silk')
        B(x-5,y+3,z,4,.25,9,milk,'plaster')
        for i in range(3):B(x-9,y+3,z-4+i*4,3,.28,.7,milk,'silk')
    def urn(x,z,y,s,col):
        for h,t,r,R,c in [(0,10,9,15,col),(10,13,15,14,col),(23,6,14,9,col),(29,2,9,10,gold),(31,1,9,9,ink)]:
            pole(x,z,y+h*s,t*s,r*s,c,R*s,'solid')
        for a in range(10):
            L((x+9*s*cos(a*.628),y+29*s,z+9*s*sin(a*.628)),(x+14*s*cos(a*.628),y+23*s,z+14*s*sin(a*.628)),1.25*s,gold,'gold')
    def tea(x,z,y):
        E(x,y+7,z,10,7,9,jade,12,5,'solid')
        C((x-8,y+7,z),(x-17,y+13,z),4,jade,9,1.7,'solid')
        pole(x,z,y+13,2,5,gold)
        pole(x,z,y+15,2,2,ink)
        for i in range(9):
            def pt(k):return x+8*cos(k*pi/9),y+14+9*sin(k*pi/9),z
            L(pt(i),pt(i+1),1.22,oak,'wood')
        for d in [-1,1]:
            pole(x+d*17,z+7,y,5,3.2,milk,5,'solid')
            pole(x+d*17,z+7,y+5,.16,4,'81432e')
    def loom(x,z,y,col):
        for d in [-1,1]:
            B(x+25*d,y+20,z,4,41,4,oak,'wood')
            B(x+25*d,y+1,z,6,3,25,ink,'wood')
            L((x+d*25,y,z+10),(x+d*25,y+19,z),2,oak,'wood')
        for h in [6,38]:C((x-29,y+h,z),(x+29,y+h,z),3,'70402e',10,None,'wood')
        B(x,y+22,z,43,30,1.3,col,'silk')
        b=Brush(m,lambda u,v,e:(x+u,y+22+v,z+.74+e),.43)
        sprig(b,'tea' if j==10 else 'blossom')
    def wheel(x,y,z,r,k,tilt,col):
        def point(a):
            return x+r*cos(a),y+r*sin(a)*cos(tilt),z+r*sin(a)*sin(tilt)
        for i in range(40):
            a=i*tau/40
            L(point(a),point(a+tau/40),k,col,'gold')
            if i%5==0:E(*point(a),k*.93,k*.93,k*.93,'ffcf6f',6,4,'glow')
    def oven(x,z):
        for k in range(6):
            for i in range(15):
                a=tau*(i+.5*(k%2))/15
                if abs(a-pi/2)<.51 and k in (1,2,3):continue
                B(x+23*cos(a),3+6*k,z+23*sin(a),6,5.78,9.5,rng.choice(['7a4836','984932','9e5d42']),-a,'slate')
        pole(x,z,36,3,26,'3f3340',26,'gold')
        for i in range(10):
            a=i*1.7
            E(x+sin(a)*8,10,z+16+cos(a)*4,3,4+i*.88,4,'ff832e' if i%2 else 'ffcf4a',7,4,'glow')
        m.light(x,19,z+32,'ff9326',86,1.8)
    # The plan changes with the work that is done here.
    for side in (-1,1):
        u=side*131
        if (j+side)%4==0 or j in [2,5,9,12,13,15]:
            B(u,31,-68,45,62,23,ink,'wood')
            for k in range(3):
                h=k*18+7
                B(u,h,-54,47,2,18,oak,'wood')
                for a in range(3):
                    x=u+(a-1)*14
                    c=rng.choice([jade,red,'d78145','3d516c','6c4166'])
                    if j in [4,12,13,18]:
                        for l in range(rng.randint(1,4)):book(x,-58,h+1+l*3,c)
                    elif j in [5,10,11]:
                        for l in range(3):C((x-5,h+4+4*l,-56),(x+5,h+4+4*l,-56),2,c,8,None,'silk')
                    elif j in [9,15]:
                        B(x,h+8,-56,13,13,12,oak,'wood')
                        B(x,h+8,-49.5,8,6,1,'e8ab70','gold')
                        pole(x,-48,h+7,3,1.4,ink)
                    else:vase(x,-55,h+1,.55,c)
        else:
            table(u,-73,40,39,24)
            for k in [-1,1]:urn(u+9*k,-70,25,.65,red if k==1 else jade)
        if j in [0,7,8,13,18]:
            table(u,0,38,61,21)
            if j==13:
                for k in range(4):book(u,0,22+k*3,rng.choice([jade,red,ink]))
            else:tea(u,0,22)
            for a in [-1,1]:pole(u,44*a,0,13,8,oak,10)
        elif j in [1,6,11,15,16,17]:
            for a in range(3):
                l=-14+a*39
                urn(u,l,0,1.06,('783c2a','8b5c41','3c5556')[a])
                if j in [6,11]:
                    pole(u,l,32,2,12,red if j==6 else jade,10,'silk')
        elif side==1 or j in [5,10,12]:
            loom(u,-9,0,('8d3540','295c72','23786a','c67335')[j%4])
            table(u,56,37,35,15)
            vase(u,56,16,1.23,'4c8789')
        else:
            pole(u,31,0,17,18,ink,14)
            pole(u,31,17,3,15,gold)
            crane(m,(u,21,31),-side,.92)
    table(-43,-79,89,38,24)
    for a in range(3):book(-68,-74,25+a*3,('7d2f2a','2f4762',jade)[a])
    vase(-16,-80,25,1.05,jade)
    for i in range(7):L((-16,43,-80),(-16+sin(i*3)*8,53+i*1.66,-81+cos(i)),.93,oak,'wood')
    x,z=59,-77
    if j not in [1,2,3,6,11,14,17]:table(x,z,79,37,23)
    if j==0:
        pole(x,z,24,10,19,oak,21)
        pole(x,z,34,1,19,'537331')
        for i in range(30):
            a=i*2.4
            E(x+cos(a)*(i*.52),36,z+sin(a)*i*.52,1.6,.9,2.7,'9fab40' if i%3 else '467347',6,3,'leaf')
    elif j in [1,17]:
        oven(x,z)
        if j==1:
            for a in range(7):
                u=x+16*sin(tau*a/7);v=z+16*cos(tau*a/7)
                E(u,41,v,6,2,6,'e89c31',10,5,'solid')
                for k in range(6):E(u+sin(k)*3,43,v+cos(k)*3,.52,.32,.84,'ffeac1',5,2)
        else:
            E(x,43,z,22,10,21,'535663',10,5,'gold')
            pole(x,z,49,1,19,'f69829',18,'glow')
            for k in range(6):B(23,3+k*6,-79,19,5,8,'8e6841','gold')
    elif j==2:
        pole(x,z,0,10,26,'2b4755',21)
        pole(x,z,10,19,7,gold,3,'gold')
        for k in range(4):
            m.group('turn%d'%k)
            wheel(x,43,z,26-k*2,1.65,k*.63,gold)
        m.group('interior')
        E(x,43,z,6,6,6,'ffb03b',12,7,'glow')
        m.light(x,49,z+12,'ffb026',94,1.75)
    elif j==3:
        for k in range(3):
            u=39+19*k
            pole(u,z,0,24+k*18,5,'557074',4,'gold')
            pole(u,z,23+k*18,15,11,'886734',14,'gold')
            pole(u,z,38+k*18,1,13,'6dcecc',12,'glow')
            if k:C((u-14,39+k*18,z),(u-15,21+k*18,z),.8,'59a4c6',6,None,'glow')
    elif j in (4,13):
        for i in range(3):
            B(x+(i-1)*19,24.4,z,18,.5,27,milk,'plaster')
            for k in range(8):B(x+(i-1)*19,24.8,z-10+2.8*k,rng.uniform(5,14),.12,.66,ink,'wood')
        L((x-20,26,z+7),(x+14,26,z-3),1.18,oak,'wood')
        B(x+28,27,z+6,6,6,6,red,'slate')
    elif j in (5,10,12):
        loom(x,z,25,('a1263b' if j==5 else '426172' if j==10 else 'e6d8b2'))
        for i in range(8):pole(x-27+i*7,z+11,24,5,2.7,rng.choice([red,jade,gold,ink]),2.7,'silk')
    elif j==6:
        urn(x,z,0,1.79,'693a2a')
        for h in (16,27,35):pole(x,z,h,2,27,'57332d',27,'wood')
        pole(x,z,55,3,18,red,17,'silk')
    elif j in (7,8):
        tea(x,z,24)
        for d in [-1,1]:
            u=x+d*28
            pole(u,z,24,5,7,milk,11,'solid')
            if j==7:
                pole(u,z,29,1,11,'619448',9,'leaf')
                for i in range(7):E(u+4*cos(i*.897),31,z+4*sin(i*.897),2,3,2,'fb9eb0',7,3,'silk')
            else:E(u,29,z,9,3,8,'fff3cb',9,4)
    elif j in (9,15):
        pole(x,z,24,8,15,'78716d',19,'stone')
        pole(x,z,32,2,16,ink)
        for i in range(23):
            a=2.4*i
            E(x+11*cos(a),34+i%3,z+10*sin(a),4,2.6,3,rng.choice([gold,'be5631','315647'] if j==9 else ['275b52',jade,'4db084']),6,3,'stone')
        if j==9:
            m.group('pestle')
            C((x-4,30,z),(x+18,56,z),5,oak,10,3,'wood')
            m.group('interior')
        else:
            for i in range(3):B(x+28,27+i*6,z,14,5.9,8,'ab6944','gold')
    elif j==11:
        urn(x,z,0,1.64,ink)
        pole(x,z,52,1,14,'213a85',12,'silk')
        m.group('paddle')
        L((x,50,z),(x+23,77,z),3,oak,'wood')
        m.group('interior')
    elif j==14:
        for d in [-1,1]:B(x+25*d,35,z,5,70,5,red,'wood')
        B(x,69,z,62,6,6,ink,'wood')
        m.group('chime')
        bell(m,(x,90,z),5.8,red)
        C((x,17,z),(x,55,z),18,'48847c',14,11,'gold')
        for y,r in [(17,20),(24,18),(47,14)]:pole(x,z,y,2,r,gold,None,'gold')
        m.group('interior')
    elif j==16:
        for d in [-1,1]:
            pole(x+d*17,z,24,22,15,'985b42',11,'slate')
            for h in [26,37]:pole(x+d*17,z,h,2,14,gold,None,'gold')
    elif j==18:
        B(x,25,z,39,2,33,'c98345','wood')
        for i in range(9):
            B(x-16+i*4,26.2,z,.45,.19,28,ink)
            B(x,26.3,z-14+3.5*i,32,.21,.4,ink)
        for i in range(31):pole(x-16+(i*5%9)*4,z-14+(i*7//9%9)*3.5,26.55,.87,1.4,milk if i%2 else ink,None,'solid')
        for d in [-1,1]:pole(x+29*d,z,24,5,7,ink,8)

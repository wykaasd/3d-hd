"""South bank shops, homes and workshops. A room is authored in floor coordinates.

Objects south of z=-56 stay outside |x|=104. There are no player colliders
inside these models. IDs 1..25 follow southcity.HOUSES, then the stage and
the working kiln. A door means a safe position outside, not the door mesh.
"""
from math import pi, tau, sin, cos, hypot
from random import Random
from craft import hexcol

# Stable serial, ward, threshold, room, proprietor, common treatment, then
# the examination, action, response and two time-of-day greetings.
_SPECS = [
    (1,'浣花里',(79,1167),'桑叶人家','春婶','home',
     '纺车旁搁着半篮蚕茧，一根细丝粘在轮缘。','接上断丝',
     '两截丝头沾了水，指尖一捻，连成了一根。木轮又转了起来。',
     '袖子上粘了根丝。先别扯，我替你解开。','我只纺完手里这一团。你瞧，篮底又滚出一团来。'),
    (2,'浣花里',(337,1154),'织春坊','沈七','workshop',
     '青白两色经线分开一道细缝，木梭停在右手边。','送过一梭',
     '你踩下踏板，原先在底下的经线升了上来。',
     '拿梭子的时候，拇指别堵住出线口。','隔壁都睡了。你轻轻送过来，我接住就成。'),
    (3,'浣花里',(514,1183),'云衣成衣铺','满枝','shop',
     '桃红短褂的对襟上，少扣了一粒白玉扣。','系好衣扣',
     '两片衣襟合上了。原来左右各绣了半只燕子。',
     '那件桃红短褂明早要送走，替我看看扣子齐不齐。','那件红的留在灯下吧。明早人家来接亲。'),
    (4,'浣花里',(137,1364),'水巷浆洗房','季嫂','workshop',
     '蓝布浸在木盆里，一角还露在水面上。','翻洗蓝布',
     '蓝布翻过一面，褶里藏的一片花瓣漂到了盆沿。',
     '干净的搁竹竿上。哎，那条蓝的还得再过遍水。','水凉，别把袖子浸湿了。捏着露出来的布角就行。'),
    (5,'浣花里',(541,1367),'木樨香铺','桂生','shop',
     '一枝小铜匙横在香篆模上，粉面缺了半道弯。','填好香篆',
     '细粉沿着弯槽铺满。揭开铜模，案上留下一朵小小的桂花。',
     '你先闻这盒，回头再告诉我，像不像巷子里的老桂树。','铺里今夜不点香。隔壁蒸了桂花糕，已经够香啦。'),
    (6,'听潮坊',(826,1183),'锦弦琴铺','余师傅','workshop',
     '琴案上七根弦一字排开，最外一根松了。','拧紧弦轸',
     '弦绷紧了。你轻拨了一下，琴声比刚才清亮多了。',
     '试琴先把袖口挽了，上回有人把穗子绞了进去。','隔壁在对戏。你等他们歇口气，再听这根弦。'),
    (7,'听潮坊',(1413,1173),'石榴酒肆','阿栾','shop',
     '小坛盖了红布，边上糊着一道泥封。','揭开泥封',
     '泥封松了一道缝，坛口透出一股果香。',
     '这坛留给戏班的。他们来之前，得先验一验。','戏快散了。先把泥封松一松，等人来取。'),
    (8,'百舸坞',(1662,1207),'通海行栈','冯账房','dock',
     '货签上写着茶、纸、瓷三行，末尾留了块方框。','盖验货印',
     '印泥落进方框，纸背透出一枚小小的船锚。',
     '看见哪只箱子底下沾了白泥，喊我一声。','十二箱货，十一张签……咦，我袖口上还粘着一张！'),
    (9,'百舸坞',(1858,1138),'百结绳铺','方叔','workshop',
     '绳结板上几枚木钉围成方框，绳尾散在左下角。','收紧绳结',
     '顺着旧折痕一穿一带，四瓣绳花齐齐收拢。',
     '这根拿去拴篷布还成，拴船得换粗的。','脚边那一大盘是明早送船上的。跨过去，别踩。'),
    (10,'百舸坞',(2157,1239),'百舸船房','江小五','dock',
     '缩制的双桅木船架在台上，前桅的帆卷着一半。','试升前帆',
     '扯动细索，橘帆顺桅杆升起。船首的铜铃轻轻碰了两下。',
     '你站远点瞧，这前桅是不是还歪着？','码头上看不清帆索，来瞧瞧这条小船。'),
    (11,'青瓷坡',(2490,1104),'听风祠','守铃婆婆','shrine',
     '一排风铃下系着纸签。中间那枚缠住了旁边的铃舌。','理顺铃签',
     '纸签分开，风穿过三只小铃，最小的那只响在最后。',
     '河风一来，祠里的铃就响。今儿像是少了一声。','你听，中间那只是不是没响？'),
    (12,'青瓷坡',(2592,1104),'山泥坯坊','陶小六','workshop',
     '转盘上立着一团湿泥，旁边的竹刀还粘着泥屑。','扶正泥坯',
     '手掌沾水，跟着转盘慢慢往上提。坯口终于不晃了。',
     '往里坐点，别让转盘甩你一身泥。','我刚把这批坯盖好。留在转盘上的那团，你拿去试。'),
    (13,'浣花里',(84,1713),'听泉小筑','竹翁','garden',
     '竹筒悬在石盆上，进水的细槽里卡着一片叶子。','疏通竹槽',
     '水重新注满竹筒。筒尾一沉，在石头上敲出一声脆响。',
     '筒子敲三回，我这一壶茶正好。','石盆边坐一会儿吧，等这筒水满了再走。'),
    (14,'浣花里',(342,1706),'燕尾纸鸢铺','阿巧','workshop',
     '燕子风筝左长右短，尾梢的丝带没绑齐。','配平燕尾',
     '你把风筝提起来。这回两边的尾穗一样长了。',
     '先别扔！这一只连尾巴还没绑好呢。','灯底下看得清。你瞧瞧，两条尾巴差多少？'),
    (15,'浣花里',(513,1744),'花笺画舍','梅先生','study',
     '画绷上的老枝浓淡分明，笔洗旁留着一点朱砂。','点一朵梅',
     '笔尖连落五点。枯枝转弯处多了一朵红梅。',
     '外头那树花，早上来画和晌午来画是两种颜色。','月光把梅枝照在窗纸上了。正好，照着描一枝。'),
    (16,'浣花里',(143,1946),'浣花书院','闻夫子','study',
     '雕版上排着反写的小字，右下角刻了一尾鱼。','拓印书页',
     '揭起纸角，版上那尾鱼印在了书页左下方。',
     '手上有墨不要紧。洗干净再翻那本新书就行。','明早开课，一人发一张。你先替我试试墨色。'),
    (17,'浣花里',(628,1948),'星窗人家','阿望','home',
     '铜环一圈套着一圈，最里面悬着颗小木星。','转动星环',
     '外圈慢下来时，小木星正对着窗棂上的一道刻痕。',
     '天黑了才能看星星，我爹就削了颗木头的给我玩。','别急着走，等会儿从这道窗缝里能见着真的。'),
    (18,'听潮坊',(835,1720),'梨园衣箱房','金姨','stage',
     '凤冠两边插着长翎，右侧的珠串绕进了羽毛。','梳开冠翎',
     '指尖顺着翎毛捋到底，两串小珠子齐齐垂了下来。',
     '这顶冠子不重，难的是跑起来还得让珠子不乱。','等他们把戏衣都送回来，我才好挨件点数。'),
    (19,'听潮坊',(808,1968),'雨生茶馆','雨生','kitchen',
     '茶盘里的三只杯子温着，细嘴壶朝向最远的一只。','分茶入盏',
     '壶嘴巡过三只杯子。最后两滴落下，三杯茶刚好一样深。',
     '你先坐，我给你留了个靠窗的位置。','夜场散了，剩下的炭火还够煮一壶。'),
    (20,'听潮坊',(1434,1828),'酬客楼','包师傅','kitchen',
     '竹笼叠了三层，最上一屉露出几个雪白的褶子。','揭开笼盖',
     '笼里十二个包子挨在一起。靠边那只捏成了小兔。',
     '刚出锅的别急着咬，里头有汤。','楼下收摊的都来这儿吃宵夜。今天给他们捏点花样。'),
    (21,'听潮坊',(1437,2014),'灯彩作坊','小棠','workshop',
     '鲤鱼灯张着嘴，两片金鳞还搁在脚架上。','贴好金鳞',
     '鳞片贴上了鱼背。把灯一转，整条鱼像甩了下尾巴。',
     '把鱼鳞贴牢些。上了桥，风可比屋里大。','你从灯后面看，鱼肚子里的竹骨是不是也像真的？'),
    (22,'青瓷坡',(2718,1387),'青窑釉房','碧娥','workshop',
     '试釉片按深浅挂成三行，青绿里缺了一小块。','比对釉色',
     '把试片换到窗前，青绿里透出一丝灰，正合第三行的空位。',
     '看釉色得换个地方瞧。先到窗前，再到灯下。','灯下瞧着偏黄，挪到窗前再比比。'),
    (23,'青瓷坡',(2713,1777),'补瓷小院','刘锔匠','home',
     '一只白盏裂成两半，案边摆着几枚细铜钉。','对合裂盏',
     '两半茶盏合好了。你比过铜钉，长度正好够跨过裂缝。',
     '碎片别急着扔，能凑齐一只，我就有法子。','夜里我只对缝，不敲钉。老人家在隔壁睡呢。'),
    (24,'青瓷坡',(2514,1858),'听瓷行','林小盏','shop',
     '青花大瓶旁边摆了三只小杯，底足厚薄各不相同。','轻叩瓷杯',
     '竹签逐只点过杯沿。最后一声最轻，尾音却留得最久。',
     '轻轻敲敲杯沿。带裂纹的杯子，声音发闷。','夜里静，听得更清楚。试试这三只杯子。'),
    (25,'青瓷坡',(2715,2034),'窑下客舍','栀娘','inn',
     '架子床上铺着碎花被，枕边的布袋露出几瓣干花。','掖好香枕',
     '布袋收进枕套，指尖沾了一点晒过太阳的栀子香。',
     '赶路辛苦吧？被子刚收进来，还有点暖。','窗户给你留条缝。夜里从河上吹来的风最凉快。'),
    (26,'听潮坊',(1150,1295),'听潮台后台','赵鼓师','stage',
     '红漆鼓架边斜放着两根细鼓槌，鼓面上有圈旧印。','试敲堂鼓',
     '鼓声从帘子底下钻出去。台口的铜锣也跟着颤了一下。',
     '台前唱得再快，我这手上都不能慌。','今晚那出戏散了。趁台上没人，你也敲两下？'),
    (27,'青瓷坡',(2530,1524),'龙窑火房','柴伯','kiln',
     '砖拱边靠着一具木风箱，拉杆停在半路。','推一把风箱',
     '木杆送到底，窑眼里的一线炭红慢慢亮成橘黄。',
     '想看火色，站在这条砖缝外头就好。','等火光变匀了，我再添下一捆松柴。'),
]
ROOMS=[dict(id=f'south_{i:02d}',area=a,door=list(p),name=n,host=o,theme=k,
            desc=d,use=u,result=r,day=g,night=l)
       for i,a,p,n,o,k,d,u,r,g,l in _SPECS]


# Joinery, lacquer, silk, porcelain and bronze. Deliberately avoid assigning
# the brass material to the entire room; real metal is reserved for fittings.
INK,DARK,WALNUT,OAK,HONEY='2c2330','48232a','72362a','a55632','d98745'
RIM,GOLD,CORN,RICE='b7763b','e6ac49','ffdc86','ffe8ba'
TEAL,JADE,BLUE,INDIGO='16504b','32847a','305487','253451'
RED,PLUM,PINK,FIRE='b8332a','822d49','ec8881','f3602c'
CLAY,POT,GREEN,CREAM='b06145','a6dcd3','6a8a3a','f1e4c0'
METAL='707472'
PALETTE=[TEAL,INDIGO,RED,BLUE,PLUM,INDIGO,RED,JADE,WALNUT,TEAL,RED,
         CLAY,JADE,FIRE,BLUE,INDIGO,BLUE,PLUM,TEAL,RED,FIRE,POT,INDIGO,TEAL,JADE,RED,WALNUT]


def shade(c,k):
    return tuple(max(0,min(255,round(v+k))) for v in (hexcol(c) if isinstance(c,str) else c))


def build(m, room_id):
    """Emit directly into the caller's current group. No file or global state."""
    if isinstance(room_id,dict):room_id=room_id['id']
    i=int(str(room_id).split('_')[-1])
    if not 1<=i<=len(ROOMS):raise ValueError(room_id)
    rng=Random(8731+2419*i)
    pick,r=rng.choice,rng.uniform
    B,E,L,C,F,T,Q=m.box,m.ell,m.beam,m.tube,m.face,m.tri,m.quad
    paint=PALETTE[i-1]
    wood=pick([DARK,WALNUT,'784331','784434'])
    silk=[paint,JADE,PLUM,RED,BLUE,'e2b57d','9a604e']
    def post(x,y,z,h,a,c,b=None,k='wood',n=10):
        C((x,y,z),(x,y+h,z),a,c,n,b,k)
    def disk(x,y,z,s,c,k='solid',n=14,depth=None):
        d=s if depth is None else depth
        F([(x+cos(a*tau/n)*s,y,z+sin(a*tau/n)*d) for a in range(n)],c,k)
    def rect(x,y,z,w,h,c,k='wood'):
        Q((x-w*.5,y-h*.5,z),(x+w*.5,y-h*.5,z),(x+w*.5,y+h*.5,z),(x-w*.5,y+h*.5,z),c,k)
    def arc(x,y,z,size,s,c,k='gold',rx=1,start=0,end=tau,n=22):
        # Thin rings in the front plane, thick rings in the round.
        def p(a):return x+size*rx*cos(a),y+size*sin(a),z
        for j in range(n):
            L(p(start+(end-start)*j/n),p(start+(end-start)*(j+1)/n),s,c,k)
    def diamond(x,y,z,w,h,c,k='gold'):
        Q((x-w,y,z),(x,y+h,z),(x+w,y,z),(x,y-h,z),c,k)
    def bench(x=61,z=-79,width=78,depth=33,h=24,c=None):
        c=c or wood
        for side in [-1,1]:
            a=x+side*(width*.5-5)
            for u in [-1,1]:
                v=z+u*(depth*.5-4.3)
                B(a,h*.48,v,3.64,h*.96,3.65,c,'wood')
                B(a,1.6,v,4.7,2.7,4.7,HONEY,'wood')
                B(a,h-5,v,4.5,1.35,4.5,RIM,'gold')
            B(a,6,z,2.6,2.55,depth-7,c,'wood')
            B(x,h-5.7,z+side*(depth/2-4),width-7,6,2.7,c,'wood')
        B(x,h-1.7,z,width,3.4,depth,shade(c,13),'wood')
        B(x,h-2.5,z,width+.4,.79,depth+.42,HONEY,'wood')
        B(x,h-.42,z,width+.22,.86,depth+.14,shade(OAK,9),'wood')
        return h
    def vase(x,y,z,s,c=POT,shape=0,fine=False):
        profile=(
           ((0,.53),(.19,.57),(.44,.8),(.92,1),(1.32,.83),(1.7,.37),(2.12,.37),(2.26,.54)),
           ((0,.69),(.28,.83),(.91,1),(1.28,.78),(1.36,.66),(1.47,.73)),
           ((0,.44),(.14,.54),(.42,.84),(.91,1),(1,.99)),
           ((0,.74),(.3,.83),(1.33,.88),(1.45,1),(1.59,.87)),
           ((0,.44),(.26,.56),(.53,.82),(1.06,.81),(1.27,.54),(1.75,.31),(1.88,.39))
        )[shape]
        n=18 if fine else 9
        ink=BLUE if c in [POT,CREAM] else RIM
        for j,((lo,a),(hi,b)) in enumerate(zip(profile,profile[1:])):
            paint_c=ink if j==len(profile)-2 else shade(c,-23) if j==0 else c
            if not fine:
                # Use uncapped rings for small vessels, saving just under half
                # the cost of a closed frustum at every latitude.
                def p(k,h,d):return x+d*s*cos(k*tau/n),y+h*s,z+d*s*sin(k*tau/n)
                for k in range(n):Q(p(k,lo,a),p(k+1,lo,a),p(k+1,hi,b),p(k,hi,b),paint_c,'slate')
            else:
                post(x,y+lo*s,z,(hi-lo)*s,a*s,paint_c,b*s,'slate',n)
                if j%2:post(x,y+lo*s-.03,z,.65,a*s+.12,ink,k='slate',n=n)
        h,b=profile[-1]
        level=y+h*s
        disk(x,level+.14,z,s*b*.83,INK if shape!=2 else shade(c,-30),'slate',n)
        if fine and shape==0:
            for j in range(12):
                a=j*pi/6
                def p(k,v,d):
                    return x+cos(a+k)*s*d,y+s*v,z+sin(a+k)*s*d
                Q(p(-.22,.9,1.022),p(0,1.28,.881),p(.22,.9,1.022),p(0,.57,.891),ink,'slate')
                T(p(-.11,.86,1.034),p(.11,.86,1.034),p(0,1.11,.971),CREAM,'slate')
        return level
    def flowers(x,y,z,s=6,c=JADE):
        h=vase(x,y,z,s,c,1)
        for j in range(13):
            a=j*2.4; u,v=cos(a),sin(a)
            end=(x+u*s*r(.8,1.72),h+s*r(.9,2.46),z+v*s*1.21)
            L((x,h,z),end,.59,'667d3b','grass')
            xx,yy,zz=end
            for b in [-1,1]:
                T((xx,yy-4,zz),(xx+b*5.9,yy-2.7,zz+1),(xx+b*1.9,yy-.72,zz+2),
                  pick([GREEN,'b7bd53','448244']),'leaf')
            if j%2==0:
                for b in range(4):
                    E(xx+1.47*cos(b*pi/2),yy+1.47*sin(b*pi/2),zz,1.65,1.72,1.35,
                      (PINK,CREAM,'f09845')[j%3],5,2,'leaf')
                E(xx,yy,zz+1.1,.95,1.22,.87,GOLD,5,2)
    def folios(x,y,z,w=18,n=4):
        for j in range(n):
            xx=x+r(-1,1); zz=z+r(-1,1)
            for h,c,d in ((.25,BLUE,.5),(1.45,CREAM,2),(2.72,pick([TEAL,INDIGO,PLUM]),.55)):
                B(xx,y+h,zz,w,d,w*.68,c,'brocade' if d<1 else 'paper')
            rect(xx-w*.34,y+1.45,zz+w*.34+.1,1.3,3.1,GOLD,'gold')
            y+=3.12
        B(x-w*.2,y,z,w*.18,.23,w*.51,RICE,'paper')
    def roll(x,y,z,size,c,along=False):
        # Turned wooden rollers, woven cloth and a tied silk band.
        v=(0,0,1) if along else (1,0,0)
        def p(s):return x+v[0]*s,y,z+v[2]*s
        C(p(-size/2),p(size/2),3.1,c,9,mat='brocade')
        C(p(-1.2),p(1.2),3.48,GOLD,9,mat='silk')
        for sign in [-1,1]:
            C(p(sign*size/2),p(sign*(size/2+1.1)),1.87,RICE,7,mat='silk')
    def cabinet(x,z,w,d,h,contents='pot',levels=3,c=None):
        c=c or wood
        B(x,h*.5+1,z-d/2+1,w,h,2.1,shade(c,-16),'wood')
        for side in [-1,1]:
            B(x+side*(w/2-1.5),h/2,z,3,h,d,c,'wood')
            B(x+side*(w/2-1.5),h*.5,z+d/2,1.3,h,.91,HONEY,'wood')
        rise=(h-6)/levels
        for j in range(levels+1):
            y=5+j*rise
            B(x,y-1,z,w+2,2,d,c,'wood')
            B(x,y-.6,z+d/2+.5,w+2.1,1.34,1.44,HONEY,'wood')
            if j==levels:break
            if contents=='fabric':
                for k in range(2):
                    for q in range(2):
                        roll(x+(k-.5)*(w*.44),y+3.4+q*6.35,z+q*2,w*.40,pick(silk))
            elif contents=='books':
                for k in range(3):
                    folios(x+(k-1)*w*.29,y,z,w*.24,rng.randint(2,4))
            elif contents=='drawers':
                for k in range(4):
                    xx=x+(k-1.5)*(w-5)*.25
                    B(xx,y+rise*.48,z,(w-5)*.25-.77,rise-2,d-2,shade(OAK,r(-11,8)),'wood')
                    rect(xx,y+rise*.58,z+d*.5,7.5,3.9,RICE,'paper')
                    rect(xx,y+rise*.58,z+d*.5+.15,5,.7,DARK,'wood')
                    E(xx,y+rise*.30,z+d*.5,1.1,1.2,1.38,GOLD,6,2,'gold')
            elif contents=='shards':
                for k in range(6):
                    xx=x+(k-2.5)*w*.144
                    B(xx,y+rise*.55,z+2,w*.111,rise*.6,2,shade((TEAL,BLUE,JADE)[j%3],k*17),'slate')
                    B(xx,y+rise*.88,z+2,.66,rise*.24,.66,GOLD,'gold')
                    rect(xx,y+rise*.68,z+3.25,1.4,1.4,RICE,'slate')
            else:
                n=max(2,round(w/15))
                for k in range(n):
                    xx=x+((k+.5)/n-.5)*(w-7)
                    c1=pick([POT,POT,CREAM,JADE,BLUE] if contents=='pot' else [CLAY,WALNUT,'80513e'])
                    vase(xx,y,z,min((w-7)/n*.43,rise*.39)*r(.82,1.02),c1,(j+k+i)%3)
    def basket(x,y,z,s=10,contents='rice'):
        post(x,y,z,s*.99,s*.77,'b77a3e',s,n=12)
        for j in range(5):post(x,y+s*(.02+.22*j),z,.85,s*(.78+.055*j),RIM if j%2 else WALNUT,n=12)
        disk(x,y+s,z,s*.94,'633327','wood')
        for j in range(11):
            a=j*2.39
            c=pick({'rice':[RICE,CREAM,'e5d7ab'],'saffron':[GOLD,HONEY,FIRE],
                    'silk':silk,'tea':[GREEN,'4d732f','adc057']}[contents])
            E(x+cos(a)*r(.16,.69)*s,y+s*r(.98,1.24),z+sin(a)*r(.16,.69)*s,
              s*.27,s*.23,s*.28,c,7,3,'silk' if contents=='silk' else 'solid')
    def trunk(x,z,w=44,d=29,base=0,c=None):
        c=c or paint
        B(x,base+10,z,w,19,d,c,'wood')
        B(x,base+20,z,w+1,3,d+1,shade(c,21),'wood')
        for dy in [2,16,22]:
            B(x,base+dy,z,w+1.6,1.82,d+1.6,wood,'wood')
        for a in (-1,1):
            B(x+a*w*.35,base+12,z,2.81,21,d+2.4,RIM,'gold')
            for b in (-1,1):
                B(x+a*w*.35,base+5,z+b*d*.4,6,2,6,wood,'wood')
        rect(x,base+15,z+d*.5+1.37,8,9,GOLD,'gold')
        arc(x,base+13,z+d*.5+2.2,2.52,.98,DARK,'wood',n=10)
        rect(x,base+16,z+d*.5+2.5,5,1.81,RIM,'gold')
    def lamp(x,y,z,h=34):
        post(x,y,z,3,7,wood,4)
        post(x,y+2,z,h-8,1.52,RIM,k='gold')
        for dh in [-1,1]:
            post(x,y+h+dh*7.8,z,1.55,6.3,wood,k='wood')
            post(x,y+h+dh*6.6,z,.8,6.67,GOLD,k='gold')
        post(x,y+h-6.8,z,14,5.7,'ffac47',k='glow',n=8)
        for j in range(6):
            a=j*pi/3;post(x+5.64*cos(a),y+h-7,z+5.64*sin(a),15,.52,DARK,k='wood',n=4)
        E(x,y+h+10,z,1.42,2.61,1.42,GOLD,6,3,'gold')
        m.light(x,y+h,z+5,'ff9d49',66,.7)
    def screen(x,z,c):
        for j in range(4):
            zz=z+j*16
            B(x,31,zz,3,56,15,c,'brocade')
            for dy in (5,13,54,59):B(x,dy,zz,4.5,2,16,WALNUT,'wood')
            for d in (-1,1):B(x,31,zz+7.5*d,4,62,1.45,wood,'wood')
            for d in (-1,1):
                L((x+2.1*d,20,zz-5),(x+2.1*d,44,zz+5),1.39,'daaa66','gold')
                E(x+2.3*d,42,zz+3,1.9,3.3,4.5,PINK,7,3,'silk')
    def seat(x,z,c=RED):
        for side in (-1,1):
            B(x+side*6,5.6,z,3,11.2,11,wood,'wood')
        B(x,12,z,18,2.5,15,OAK,'wood')
        B(x,14,z,16,2,13,c,'brocade')
        B(x,14.1,z,1.7,2.2,13.1,GOLD,'silk')
    def paper(x,y,z,w,d,pattern=False):
        B(x,y+.28,z,w,.54,d,CREAM,'paper')
        for j in range(5):
            a=x+(2-j)*w*.15
            for k in range(4):
                b=z+(1.5-k)*d*.18
                B(a,y+.64,b,1.78,.19,r(.9,2.12),INK if not pattern else BLUE,'brocade')
        B(x-w*.35,y+.65,z+d*.27,3.4,.21,3.5,RED,'brocade')
    def ledge(x,z,h,w,d,c):
        # Turn one of the side spaces into a window seat or shallow credenza.
        bench(x,z,w,d,h)
        B(x,h+.94,z,w-4,1.86,d-5,c,'brocade')
        for sign in (-1,1):B(x,h+1,z+sign*(d/2-5),w-3,2,1.43,GOLD,'silk')
        return h+1.9
    def charcoal(x,y,z,s=11):
        post(x,y,z,3,s*.78,DARK,s*.9,'stone')
        post(x,y+3,z,8,s*.91,CLAY,s,'slate')
        for k in range(3):
            post(x,y+3+4*k,z,1,s*(.95+.05*k),METAL,k='slate')
        disk(x,y+12.1,z,s*.87,INK,'slate')
        for k in range(13):
            a=k*2.4
            E(x+cos(a)*s*.56,y+12,z+sin(a)*s*.54,2.4,r(1,3),2.5,pick([FIRE,'ffb641','e93b25']),6,2,'glow')
        m.light(x,y+18,z+6,'ff7231',56,.7)
        return y+13
    def fan(x,y,z,size,c):
        for j in range(12):
            def p(k,s):
                a=(k-6)*.177
                return x+sin(a)*size*s,y+cos(a)*size*s,z+.67*(k%2)
            Q(p(j,.3),p(j,1),p(j+1,1),p(j+1,.3),shade(c,16 if j%2 else -8),'brocade')
            L((x,y,z),p(j,1),.72,GOLD,'gold')
            L(p(j,1),p(j+1,1),1.36,wood,'wood')
        E(x,y,z+1,1.27,1.3,1.3,GOLD,6,3,'gold')
    def hanging(x,z,w,cloth,pattern=False):
        for side in (-1,1):
            a=x+side*w*.48
            B(a,31,z,3.2,62,3.2,wood,'wood')
            B(a,2,z,7,4,19,WALNUT,'wood')
            B(a,61,z,4.8,2,4.8,GOLD,'gold')
        B(x,57,z,w+8,3.5,3.5,OAK,'wood')
        count=len(cloth)
        for j,c in enumerate(cloth):
            a=x+(j+.5-count/2)*w*.79/count; wide=w*.72/count
            h=r(29,47)
            def p(k,v):
                return a+(k/6-.5)*wide+1.55*v,59-v*h+.52*cos(k*1.1),z+2.81+sin(k*1.62)+3*v*v
            for u,v in ((0,.3),(.3,.69),(.69,.84),(.84,.90),(.90,1)):
                for q in range(6):
                    Q(p(q,u),p(q,v),p(q+1,v),p(q+1,u),GOLD if u==.84 else shade(c,sin(q*1.6)*17),'silk')
            if pattern:
                for k in range(3):diamond(a,51-k*7,z+6,2,2.4,RICE)
    def brazier_wall(x,z,w,h,c):
        B(x,h/2,z,w,h,16,shade(c,-12),'slate')
        for j in range(round(h/6)):
            n=round(w/11)
            for k in range(n):
                xx=x+((k+.5)/n-.5)*w
                B(xx,j*6+3,z+9,w/n-.52,5.5,2.5,shade(c,r(-14,14)),'stone')

    def trestle(x,z,w,h):
        for a in (-1,1):
            u=x+a*w*.5
            B(u,h/2,z,3,h,3,wood,'wood')
            B(u,2,z,6,4,22,OAK,'wood')
            B(u,h-2,z,5,3,5,RIM,'gold')
            L((u,20,z),(u,3,z+9),2.6,OAK,'wood')
        B(x,h-5,z,w+13,4,4,OAK,'wood')
        B(x,h-4,z,w+13,.75,4.5,GOLD,'gold')
    def pin(x,y,z,s=1.9,c=GOLD):
        E(x,y,z,s,s,s,c,7,3,'gold')
    def drum(x,y,z,s,h,c):
        post(x,y,z,h,s*.85,c,s,'wood',16)
        for j in range(16):
            a=j*pi/8
            L((x+s*.85*cos(a),y,z+s*.85*sin(a)),(x+s*cos(a),y+h,z+s*sin(a)),1.27,shade(c,-21),'wood')
        for v in (.15,.80,.96):
            post(x,y+h*v,z,1.24,s*(.88+.15*v),RIM if v>.9 else DARK,k='gold',n=16)
    def blade(a,b,c=HONEY):
        L(a,b,1.33,c,'wood')
    def flat(x,y,z,w,h,c):
        B(x,y,z,w,h,1.7,c,'wood')
    if i==1:
        hanging(-62,-81,74,[CREAM,'b9d8c2',TEAL])
        B(53,3,-76,69,6,18,wood,'wood')
        for z in (-85,-67):
            for a in (-1,1):L((46,32,z),(46+14*a,4,z),3.1,OAK,'wood')
            m.group('reel')
            arc(46,32,z,24,2.65,OAK,'wood',n=28)
            arc(46,32,z+.7,22,1.2,GOLD,n=28)
            for j in range(12):
                a=j*pi/6
                blade((46,32,z),(46+24*cos(a),32+24*sin(a),z))
            m.group('interior')
        m.group('reel')
        C((46,32,-90),(46,32,-61),4,RIM)
        L((46,32,-61),(46,41,-61),2.2,DARK)
        pin(46,41,-60)
        m.group('interior')
        post(82,6,-77,33,1.8,OAK)
        post(82,16,-77,16,6,RICE,4,'silk')
        for q in range(2):L((46,9+46*q,-76),(82,21+6*q,-77),.67,RICE,'silk')
        basket(99,0,-73,10)
    elif i==2:
        cabinet(-62,-81,78,23,65,'fabric')
        trestle(61,-91,66,69)
        for x in (28,94):
            B(x,15,-65,4,30,4,OAK,'wood')
            L((x,27,-65),(x,57,-91),3.3,HONEY,'wood')
            B(x,7,-79,3,3,30,WALNUT,'wood')
        for y,z in ((60,-91),(23,-64),(38,-78)):
            C((24,y,z),(98,y,z),2.46,RIM,10,mat='wood')
        for j in range(28):
            x=34+j*2
            L((x,61,-90),(x,24,-63),1.93,[RICE,TEAL,POT,JADE,RICE,RICE,BLUE][j%7],.55,'silk')
        for j in range(7):
            L((33,28+1.5*j,-64-j),(89,28+1.5*j,-64-j),1.12,TEAL if j%2 else CORN,'silk')
        m.group('shuttle')
        for s in (-1,1):C((72,40,-69),(72+13*s,40,-69),3,RED,7,.35,'wood')
        B(72,41,-66,11,2,1,CREAM,'silk')
        m.group('interior')
    elif i==3:
        hanging(-61,-82,84,[BLUE,'ffa476',PLUM,JADE],True)
        post(60,0,-80,4,17,wood,14)
        post(60,4,-80,65,2,GOLD)
        E(60,65,-80,5,6,5,RIM)
        for s in (-1,1):
            def robe(u,v,z=-71):return 60+u*s,v,z
            pts=[robe(*p) for p in ((0,63),(9,61),(32,49),(27,29),(13,39),(20,12),(0,12))]
            for j in range(len(pts)-1):T((60+s*7,46,-68),pts[j],pts[j+1],shade('e85055',-7*j),'silk')
            for j in (2,4,5):L(pts[j],pts[j+1],2,GOLD,'gold')
            L(robe(0,50,-67),robe(9,61),3.25,RICE,'silk')
            L(robe(0,40,-67),robe(13,40,-69),5,PLUM,'brocade')
            T(robe(0,26,-67),robe(12,33,-69),robe(6,24,-69),RICE,'silk')
        for j in range(4):pin(60,49-j*4,-66,1.54,POT)
    elif i==4:
        hanging(-58,-84,87,[BLUE,CREAM,JADE,RICE])
        drum(58,0,-78,19,22,OAK)
        disk(58,22.3,-78,17,'409799','slate',20)
        for j in range(5):E(52+j*2,23,-71-j*2,3,3.3,5,shade(BLUE,7*j),7,3,'silk')
        E(67,23,-70,2,.6,1.72,PINK,6,3)
        for j in range(9):
            L((52,24+j*3,-80-j*2),(69,24+j*3,-80-j*2),3.6,HONEY if j%2 else OAK,'wood')
        L((63,24,-73),(82,53,-72),4.1,WALNUT,'wood')
        basket(91,0,-71,12,'silk')
    elif i==5:
        cabinet(-61,-82,77,25,64,'drawers',4)
        bench()
        post(56,24,-79,5,13,DARK,15)
        post(56,29,-79,2,15,GOLD,k='gold',n=22)
        disk(56,31.24,-79,13.5,CREAM)
        for j in range(6):
            a=j*pi/3
            for u in (-1,1):
                L((56,32,-79),(56+9*cos(a+u*.27),32,-79+9*sin(a+u*.27)),1.6,HONEY,'gold')
                L((56+11*cos(a),32,-79+11*sin(a)),(56+9*cos(a+u*.27),32,-79+9*sin(a+u*.27)),1.6,HONEY,'gold')
        E(63,33,-71,3,1,2,RIM,7,3,'gold')
        L((63,33,-71),(81,26,-67),1.3,GOLD,'gold')
        flowers(86,24,-83,6)
        vase(33,24,-82,6,RED,4)
    elif i==6:
        trestle(-58,-83,67,74)
        for x,c in [(-75,'b15525'),(-42,WALNUT)]:
            E(x,24,-78,13,18,6,c,12,7,'wood')
            B(x,52,-78,5,37,4,wood,'wood')
            for j in range(11):B(x,38+j*2.6,-75,6.4,1,1,HONEY,'wood')
            B(x,19,-71,10,3,2,DARK,'wood')
            for q in (-2,-.66,.66,2):L((x+q,19,-70),(x+q,68,-74),.44,RICE)
        bench(width=87)
        for x in (34,84):B(x,26,-78,5,4,17,RED,'wood')
        B(61,31,-78,73,6,15,DARK,'wood')
        for x in (29,90):B(x,34,-78,3,3.7,16,RIM,'gold')
        for j in range(7):
            z=-84+2*j
            L((28,36,z),(94,36,z),.49,RICE,'silk')
            pin(95,34,z,.91,GOLD)
            if j<6:pin(38+j*7,34,-70,.67,CREAM)
    elif i==7:
        cabinet(-59,-82,76,22,67,'jar')
        bench(h=16)
        for x,s in ((40,9),(60,11),(83,10)):
            h=vase(x,16,-79,s,WALNUT,1)
            post(x,h,-79,2,s*.87,RED,s*.67,'silk')
            post(x,h+2,-79,2,s*.47,CLAY,.36*s,'stone')
            diamond(x,16+s*.78,-79+s,4,5,RED,'paper')
            diamond(x,16+s*.78,-78.7+s,1.8,2,GOLD)
        for j in range(3):pin(60+j*2,h+4,-79,1.5,GREEN)
    elif i==8:
        cabinet(-60,-81,78,23,75,'books')
        bench()
        paper(61,24,-79,26,20)
        B(84,26,-73,12,4,12,wood,'wood')
        B(84,28,-73,9,1,9,RED)
        B(69,27,-72,8,5,8,PLUM,'wood')
        post(69,29,-72,5,3,RIM,2,k='gold')
        pin(69,36,-72,3)
        folios(36,24,-78,17)
        roll(66,27.5,-92,29,CREAM)
    elif i==9:
        trestle(-61,-84,68,61)
        for j in range(4):
            for k in range(3):
                arc(-85+j*16,37,-77+k*2,19,1.84,shade(HONEY,-10*k-8*j),'wood',.35,n=14)
        bench(h=13)
        flat(59,41,-86,54,57,TEAL)
        for u in (-1,1):
            for v in (-1,1):
                pin(59+17*u,41+17*v,-83)
                for j in range(14):
                    def p(k):
                        a=tau*k/14
                        return 59+u*(10+10*cos(a)+5*sin(a)),41+v*(10+10*cos(a)-5*sin(a)),-80+.83*sin(2*a)
                    L(p(j),p(j+1),2.93,'ef4b29','silk')
            L((59,41,-79),(59+6*u,23,-79),2.1,GOLD,'silk')
            post(59+6*u,14,-79,10,2.5,RED,1,'silk')
        pin(59,41,-77,3.5)
    elif i==10:
        trestle(-60,-84,65,58)
        for j in range(4):
            x=-87+15*j
            L((x,6,-74),(x+10,65,-79),2.3,HONEY,'wood')
            L((x,6,-74),(x+3,22,-75),7,shade(OAK,j*12),2,'wood')
        bench(h=15,width=89)
        for x in (44,73):B(x,19,-78,6,8,20,DARK,'wood')
        for j in range(5):
            B(60,23+j*2,-78,56+6*j,2.3,11+2*j,HONEY if j==4 else shade(WALNUT,10*j),'wood')
        for x,h,w,c in ((49,52,27,FIRE),(78,33,20,GOLD)):
            post(x,31,-78,h,1.45,WALNUT)
            for j in range(5):
                def sail(k,side):return x+side*w*(.51-.028*k)-k,35+k*(h-8)/5+side*k*.94,-74-2*cos(.8*k)
                Q(sail(j,-1),sail(j,1),sail(j+1,1),sail(j+1,-1),shade(c,10*j),'silk')
                L(sail(j,-1),sail(j,1),1.05,RIM,'wood')
            L((x,31+h,-78),(25 if x<60 else 97,31,-78),.7,DARK)
            T((x,31+h,-78),(x-14,29+h,-78),(x,26+h,-78),RED,'silk')
        pin(99,29,-78,2)

    elif i==11:
        bench(-60,-81,82,34,19,RED)
        for x in (-88,-33):lamp(x,19,-83,26)
        vase(-60,19,-82,9,METAL,1)
        for x in (-62,-60,-58):
            post(x,31,-82,15,.56,RED)
            pin(x,46,-82,.8,FIRE)
        trestle(60,-80,70,82)
        for x,y,s,c in ((37,60,7,RIM),(60,54,11,POT),(84,57,9,'c68032')):
            post(x,y,-80,77-y,.81,DARK)
            E(x,y,-80,s,s*.91,s,c,12,6,'slate' if c==POT else 'gold')
            post(x,y-7,-80,7,s*1.12,c,s,'slate')
            post(x,y-8,-80,2,s*1.16,GOLD,k='gold')
            post(x,y-14,-80,7,.8,WALNUT)
            pin(x,y-12,-80,2.5)
            L((x,y-14,-80),(x+5,y-35,-76),6,CREAM,1,'paper')
            for k in range(4):rect(x+k*.84+1.43,y-19-3.3*k,-77+k*.7,1.6,2.1,RED,'paper')
    elif i==12:
        cabinet(-62,-82,72,24,66,'jar')
        post(59,0,-79,5,19,DARK,17)
        post(59,5,-79,16,5,OAK,5)
        m.group('pot')
        for v in (6,20):post(59,v,-79,4,17,OAK,k='wood',n=18)
        for v in (17,13,9,6):
            post(59,25-v*.055,-79,.35,v,CLAY if v%2 else RIM,k='stone',n=22)
        vase(59,25,-79,12,'c6815c',4,True)
        for j in range(4):post(59,32+j*1.37,-79,.47,9.89,'d79062',k='stone',n=16)
        m.group('interior')
        bench(92,-77,22,26,17)
        B(92,20,-82,14,6,9,CLAY,'stone')
        B(92,18,-71,17,1,3.2,CORN,.13,'wood')
        basket(28,0,-79,11,'rice')
    elif i==13:
        hanging(-62,-92,79,['639552','b99356','6b8640'])
        for x in (-91,-73,-47,-31):
            flowers(x,0,-69,r(6,9),pick([POT,TEAL]))
        B(61,5,-78,81,10,35,'42616a','stone')
        B(61,10,-78,78,1,32,'358b92','slate')
        for j in range(2):
            for k in range(8):
                E(26+k*10,11,-92+j*28,6.3,r(3,7),4.24,shade(METAL,r(-23,35)),8,4,'stone')
            for k in range(2):E(24+j*74,10,-82+k*9,5,6,6,METAL,8,4,'stone')
        for q in (-1,1):
            post(63,10,-79+6*q,25,2.42,GREEN)
            for y in (18,31):post(63,y,-79+6*q,1.27,2.9,CORN)
        C((63,30,-87),(63,30,-70),1.56,OAK)
        C((39,18,-79),(81,40,-79),3.4,'a0993b',10,mat='wood')
        for x in (45,59,74):
            C((x,18+(x-39)*.521,-79),(x+1,18+(x-38)*.521,-79),3.86,GOLD,9)
        post(90,11,-79,43,3,GREEN)
        C((90,51,-79),(78,48,-79),2.71,GREEN)
        post(78,40,-79,8,1,'a1eff1',k='slate')
        for q in range(3):
            disk(36+q*5,10.7,-75+3*q,3.2,GREEN,'leaf')
    elif i==14:
        hanging(-60,-83,67,[RED,TEAL,GOLD],True)
        trestle(59,-87,72,84)
        for side in (-1,1):
            def p(x,y):return 59+x*side,y,-78+.15*x
            outline=[(0,71),(9,60),(34,74),(27,52),(11,48),(8,41),(21,25),(0,35)]
            root=(59,53,-84)
            for j in range(7):
                a,b=p(*outline[j]),p(*outline[j+1])
                T(root,a,b,[INK,JADE,INDIGO,GOLD,RICE,RED,BLUE][j],'paper')
                L(a,b,1.16,RIM,'wood')
            diamond(59+19*side,57,-76,3.7,4.4,RED,'paper')
            pin(59+5*side,61,-77,1.53,RICE)
            L(p(21,25),p(24,14+side*3),2.44,FIRE,'silk')
            L(p(24,14+side*3),p(20,7+side*4),2.37,GOLD,'silk')
        L((59,28,-78),(59,81,-78),1.2,HONEY)
    elif i==15:
        cabinet(-61,-83,70,23,63,'books')
        bench(h=16)
        flat(59,45,-88,57,61,DARK)
        rect(59,45,-87,52,56,JADE,'brocade')
        rect(59,45,-86.6,47,51,CREAM,'paper')
        for path in [[(37,23),(49,37),(68,44),(78,59)],[(48,35),(43,47),(48,61)],[(61,42),(60,53),(66,61)],[(67,43),(81,42)]]:
            for j,((x,y),(u,v)) in enumerate(zip(path,path[1:])):
                L((x,y,-86),(u,v,-86),3-j*.72,DARK,'wood')
            for x,y in path[1:]:
                for j in range(5):
                    pin(x+2*cos(j*tau/5),y+2*sin(j*tau/5),-84,1.74,pick([RED,PLUM,PINK]))
                pin(x,y,-83,1,GOLD)
        rect(77,26,-86,4,5,RED,'paper')
        for x,c in ((42,RED),(56,INK),(70,TEAL)):
            vase(x,16,-69,5,CREAM,2)
            disk(x,21.4,-69,4,c)
        for j in range(5):L((89,16,-73),(91+j*2,34+r(1,8),-73),1.61,WALNUT)
        vase(89,16,-73,6,POT,3)
    elif i==16:
        cabinet(-60,-82,78,26,72,'books')
        bench(h=24)
        B(55,27,-80,35,5,24,DARK,'wood')
        for j in range(7):
            for k in range(4):
                B(43+j*4,30,-87+k*4.5,2.5,2,r(1.37,3.5),shade(INK,r(5,23)),'wood')
        roll(61,34,-84,38,CREAM)
        paper(87,24,-80,16,20)
        post(29,24,-75,5,5,INK)
        L((26,30,-75),(45,33,-64),2,RIM,'wood')
        folios(18,0,-78,22,5)
    elif i==17:
        bench(-58,-80,79,35,19)
        folios(-83,19,-79)
        paper(-58,19,-79,22,19,True)
        lamp(-34,19,-80,31)
        bench(h=15)
        flat(60,49,-97,66,72,INDIGO)
        for j in range(32):diamond(r(30,89),r(20,83),-95,r(.4,1.2),r(.8,2.2),CORN)
        post(60,15,-76,9,11,RIM,5,k='gold')
        arc(60,52,-77,28,2.48,GOLD,n=32)
        m.group('stars')
        arc(60,52,-76,27,1.44,RIM,rx=.52,n=32)
        for j in range(28):
            def p(k):
                a=k*tau/28
                return 60+26*cos(a),52+11*cos(a)+4*sin(a),-76+10*sin(a)
            L(p(j),p(j+1),1.59,JADE,'gold')
            if j%7==0:pin(*p(j),2.7,CORN)
        m.group('interior')
        post(60,23,-77,58,.72,GOLD,k='gold')
        E(60,52,-76,9,9,9,'ed952c',14,8,'gold')
        for j in range(8):pin(60+28*cos(j*pi/4),52+28*sin(j*pi/4),-77,2.3,GOLD)
    elif i==18:
        hanging(-62,-81,82,[RED,PLUM,TEAL],True)
        bench()
        post(60,24,-79,21,4,RIM)
        E(60,48,-79,13,14,9,RED,12,7,'brocade')
        for k in range(9):
            a=(k-4)*.32
            x=60+17*sin(a);y=49+18*cos(a)
            L((60,50,-79),(x,y,-78),2.7,GOLD,'gold')
            pin(x,y,-77,3,JADE if k%2 else PINK)
            pin(x,y,-75,1.66,CREAM)
            pin(60+3*k-12,46,-70,1.7,GOLD)
        for side in (-1,1):
            for k in range(10):
                def p(j):return 60+side*(11+j*2.57),58+j*5-j*j*.23,-76
                L(p(k),p(k+1),3.4,TEAL if k%2 else JADE,'silk')
                L(p(k),p(k+1),.75,GOLD,'gold')
            for v in range(2):
                for j in range(6+v):pin(60+side*(13+3*v),46-2.8*j,-71,1.32,CREAM if j%3 else RED)
        fan(87,24,-77,14,FIRE)
    elif i==19:
        cabinet(-64,-83,74,23,65,'pot')
        bench()
        B(68,26,-77,49,3,28,wood,'wood')
        for x in (53,68,83):
            vase(x,28,-70,5,CREAM,2)
            disk(x,33.4,-70,3.93,'b26c24')
        h=charcoal(33,24,-82,9)
        vase(33,h,-82,8,METAL,1)
        arc(33,h+10,-82,8,1.4,DARK,'wood',start=0,end=pi,n=12)
        E(68,34,-86,8.59,7,8,CLAY,12,6,'slate')
        post(68,40,-86,2,6,RIM,4)
        pin(68,44,-86,1.8,RIM)
        arc(75,35,-86,5,1.9,CLAY,'slate')
        C((62,33,-86),(52,40,-82),3.17,CLAY,8,1.52,'slate')
    elif i==20:
        brazier_wall(-62,-84,75,25,'827268')
        charcoal(-78,25,-83,10)
        basket(-44,25,-84,11)
        bench(h=16)
        for j in range(3):
            post(57,16+j*9,-79,9,16,shade(HONEY,10*j),k='wood',n=18)
            for v in (1,8):post(57,16+j*9+v,-79,1.3,16.5,RIM,k='wood',n=18)
        disk(57,43.4,-79,15,wood)
        for j in range(12):
            a=j*tau/9+pi*.5;d=11 if j<9 else 4.1
            if j>=9:a=j*tau/3
            x,z=57+d*cos(a),-79+d*sin(a)
            E(x,45,z,3.68,3.4,3.66,CREAM,9,5)
            if j:
                pin(x,48,z,1.33,RICE)
            else:
                for side in (-1,1):
                    E(x+1.6*side,49,z,1.25,3.7,1,RICE,7,3)
                    pin(x+1.22*side,46,z+3.3,.57,RED)
        C((84,32,-84),(84,32,-82),16,HONEY,16,mat='wood')
        arc(84,32,-82,14,1.3,WALNUT,'wood')
        B(84,32,-79,10,3,4,OAK,'wood')

    elif i==21:
        hanging(-63,-79,73,[GOLD,RED,POT,CREAM])
        # Bamboo ribs run around the lantern. The paper gets darker at its tail.
        post(59,0,-78,4,17,WALNUT,13)
        post(59,4,-78,31,2.7,HONEY)
        E(54,43,-78,27,18,13,'ff7333',20,10,'glow')
        for j in range(6):
            x=44+5*j
            for v in range(3):
                y=34+7*v+2*(j%2)
                z=-78+13*max(.03,1-((x-54)/27)**2-((y-43)/18)**2)**.5
                arc(x,y,z,3.67,1.31,GOLD if (j+v)%3 else RED,'gold',.7,pi,2*pi,7)
        for q in (-1,1):
            fin=(77,43,-78+q*1)
            T(fin,(100,45+q*19,-78),(94,44,-78),FIRE,'silk')
            for y in (0,8,16):L(fin,(94+y*.36,44+q*y,-78),1.22,GOLD,'gold')
        T((44,58,-78),(67,57,-78),(66,73,-78),RED,'silk')
        T((51,39,-65),(67,27,-64),(72,38,-66),RED,'silk')
        E(37,47,-68,6,6,3,RICE,10,5)
        E(37,47,-65,3.5,3.5,2,INK,9,4)
        pin(36,48,-63,1.3,RICE)
        E(29,41,-78,4,5,7,RED,10,4)
        for j in range(2):
            L((28,39,-76),(19,32,-75+j*4),1.2,RIM,'gold')
            L((19,32,-75+j*4),(21,28,-75+j*4),1.15,GOLD,'gold')
            pin(66+4*j,5,-72,2.5,CORN)
        m.light(54,48,-65,'ff8431',78,.89)
    elif i==22:
        cabinet(-60,-82,73,24,68,'shards')
        bench(h=17)
        flat(60,48,-93,72,60,DARK)
        for j in range(3):
            y=69-j*16
            B(60,y+4,-90,69,2,3,RIM,'wood')
            for k in range(8):
                x=32+k*8
                pin(x,y+4,-88,1,RICE)
                if j==2 and k==4:continue
                L((x,y+4,-88),(x,y,-86),.7,GOLD,'gold')
                c=shade([BLUE,'418e87',TEAL][j],k*17-15)
                B(x,y-4,-86,6.82,10,2,c,'slate')
                rect(x,y-1,-84.8,4.17,1,shade(c,34),'slate')
        for x,c in ((37,BLUE),(55,JADE),(73,POT)):
            vase(x,17,-71,7,CREAM,2)
            disk(x,24.4,-71,6,c)
        B(88,18,-70,7,2,10,'52918c',-.13,'slate')
    elif i==23:
        cabinet(-61,-81,72,24,65,'drawers')
        bench()
        B(55,25,-79,42,2,31,TEAL,'brocade')
        for side in (-1,1):
            x=55+side*2.1
            def p(k,r,y):
                a=k*pi/12
                return x+side*r*sin(a),y,-79+r*cos(a)
            for k in range(12):
                for d,y,b,h,c in ((2,26,6,27,POT),(6,27,11,32,CREAM),(11,32,14,40,CREAM),(14,40,14,41,BLUE),(14,41,13,41,POT),(13,41,10,33,CREAM),(10,33,5,29,POT),(5,29,.01,29,CREAM)):
                    Q(p(k,d,y),p(k+1,d,y),p(k+1,b,h),p(k,b,h),c,'slate')
            for y,z in ((39,-66),(34,-68),(31,-69.5)):
                L((x,y,z),(x+side*5,y,z+.2),1.12,RIM,'gold')
                pin(x+side*5,y,z,.81,RIM)
        for k in range(4):
            L((79+k*3,25,-70),(80+k*3,25,-75),1.31,GOLD,'gold')
        L((75,26,-78),(91,26,-90),2.1,HONEY,'wood')
        B(90,27,-89,5,5,12,METAL,.76,'slate')
        vase(27,24,-81,5,JADE,3)
    elif i==24:
        cabinet(-61,-82,75,25,71,'pot')
        bench(h=16)
        vase(40,16,-81,15,CREAM,0,True)
        B(78,19,-76,37,6,21,TEAL,'wood')
        B(78,22,-76,39,1,22,GOLD,'gold')
        for k in range(3):
            x=66+k*12
            post(x,23,-77,k+1,3.3,BLUE)
            vase(x,24+k,-77,5.67,CREAM,2,True)
        L((65,17,-62),(85,17,-62),1.4,HONEY,'wood')
    elif i==25:
        bench(-57,-82,76,29,20)
        flowers(-82,20,-81,6,CREAM)
        lamp(-37,20,-81,27)
        folios(-58,20,-81,16,2)
        bench(width=91,depth=39,h=12,c=OAK)
        B(61,15,-79,87,6,35,CREAM,'silk')
        B(72,20,-78,61,6,36,TEAL,'brocade')
        for j in range(6):
            B(47+10*j,22,-78,10,2.5,32,shade(JADE,j%2*8),'brocade')
            for k in range(3):
                x=47+j*10;z=-88+k*10
                for q in range(4):pin(x+1.63*cos(q*pi/2),24,z+1.67*sin(q*pi/2),1.22,PINK if (j+k)%2 else RICE)
                pin(x,24,z,1,GOLD)
        for s in (-1,1):
            x=61+43*s
            for z in (-97,-61):
                post(x,12,z,54,1.6,WALNUT)
                pin(x,66,z,2.8)
            for j in range(7):
                B(x-2*s+sin(2*j),42,-94+j*4.91,2.5,44,5.5,shade('ee9762',11*cos(2*j)),'silk')
            B(61,64,-79+17*s,90,5,3,OAK,'wood')
            B(61,60,-79+17*s,89,4,2.9,GOLD,'brocade')
        E(32,20,-78,8,5,14,RICE,13,6,'silk')
        for z in (-68,-88):B(32,22,z,14,3,2,PLUM,'brocade')
        pin(37,22,-67,2.5,'ffca78')
    elif i==26:
        trestle(-59,-82,64,78)
        for x in (-73,-45):L((x,74,-82),(x,54,-82),1.7,RED,'silk')
        C((-59,37,-86),(-59,37,-81),23,'d58c36',24,mat='gold')
        arc(-59,37,-79,22,2.9,GOLD,n=26)
        arc(-59,37,-79,13,1.83,RIM)
        E(-59,37,-80,8,8,4.8,CORN,15,6,'gold')
        bench(55,-79,58,32,19,RED)
        drum(55,19,-79,17,25,RED)
        post(55,44,-79,2.4,17.61,RIM,k='gold',n=24)
        disk(55,46.6,-79,16.4,RICE,n=22)
        disk(55,46.9,-79,6,'d7925e')
        for k in range(17):
            a=k*tau/17
            pin(55+17.25*cos(a),42,-79+17.25*sin(a),1.1,CORN)
        for q in (0,1):
            L((82+q*4,1,-75),(68+9*q,46,-77),2.61,HONEY,'wood')
            pin(68+q*9,46,-77,3,RED)
    elif i==27:
        brazier_wall(-68,-87,68,49,'644035')
        brazier_wall(-68,-87,45,68,'784b39')
        B(-68,64,-85,50,5,23,DARK,'slate')
        for x in [-78,-67,-56]:
            post(x,67,-85,13,4,CLAY,k='stone')
            post(x,80,-85,3,5.6,DARK,k='stone')
        B(-68,14,-75,40,28,2,INK,'stone')
        C((-68,26,-76),(-68,26,-73),20,INK,20,mat='stone')
        for k in range(13):
            a,b=pi*k/13,pi*(k+1)/13
            L((-68+24*cos(a),25+24*sin(a),-72),(-68+24*cos(b),25+24*sin(b),-72),9,shade(CLAY,r(-25,18)),10,'stone')
        for s in (-1,1):
            for j in range(3):B(-68+s*24,4+j*8,-72,9,7.56,11,CLAY,'stone')
        for j in range(17):
            x=-68+r(-16,16)
            h=r(9,31)-abs(x+68)*.36
            C((x,2,-71),(x+r(-6,6),h,-70),4,pick([RED,FIRE,'ff9b1f']),7,0,'glow')
            C((x,2,-67),(x+1,h*.53,-66),2.5,CORN,6,0,'glow')
        m.light(-68,16,-58,'ff7a36',123,1.9)
        C((-42,10,-79),(28,23,-79),5,METAL,9,mat='slate')
        bench(49,-79,61,33,12)
        B(48,26,-79,51,28,26,OAK,'wood')
        for j in range(8):
            B(26+j*6,26,-79,3,29,27,DARK if j%7 else RIM,'wood')
        for q in (-1,1):B(48,26+13*q,-79,53,2,27,HONEY,'wood')
        m.group('pump')
        C((73,25,-79),(99,25,-79),2.7,RIM)
        B(99,25,-79,4,4,27,DARK,'wood')
        for s in (-1,1):pin(99,25,-79+s*13,2.9,HONEY)
        m.group('interior')

    # Side walls and centre gap. Each column has its own layout to distinguish
    # working space, stored stock and public seating. The low end of the room
    # stays open to the camera. A split screen never crosses the walking area.
    layouts = [
      ('fabric curtain field','box spool rest','silk'),
      ('fabric spool silk','drawers couch box','light'),
      ('box curtain silk','fabric fitting rest','rose'),
      ('jar laundry wash','box spool field','wash'),
      ('pot herbs field','drawers office tea','light'),
      ('books office box','box curtain rest','rose'),
      ('jar cask tea','pot table cask','red'),
      ('box cargo box','books office rest','light'),
      ('jar cargo rope','box coil box','rope'),
      ('books office rope','box coil cargo','light'),
      ('pot curtain rose','drawers curtain field','offering'),
      ('jar clay wash','jar cargo clay','clay'),
      ('pot garden field','books table rose','field'),
      ('fabric fitting spool','box office field','rose'),
      ('books office tea','drawers garden field','roll'),
      ('books office roll','books office rest','light'),
      ('books couch field','box curtain rest','light'),
      ('fabric curtain silk','box fitting rest','silk'),
      ('jar herbs tea','pot table tea','leaves'),
      ('pot stove wash','jar table dish','dish'),
      ('fabric spool field','drawers fitting silk','light'),
      ('pot clay glaze','jar herbs glaze','glaze'),
      ('pot office field','drawers clay wash','dish'),
      ('pot gallery glaze','pot gallery field','light'),
      ('box curtain rest','pot table tea','rose'),
      ('fabric stage box','box stage silk','light'),
      ('jar fuel logs','shards clay wash','logs')
    ]
    def cask(x,z,s=14):
        drum(x,0,z,s,26,OAK)
        for h in (4,18,26):post(x,h,z,1.5,s*(.89+h*.005),METAL,k='slate')
        disk(x,27.7,z,s*.91,HONEY,'wood')
        B(x,28,z,s*1.54,1.76,2.33,WALNUT,'wood')
    def coil(x,y,z,n=4):
        for j in range(n):
            def p(k):
                a=k*tau/15
                return x+12*cos(a),y+1.4+j*2.5+k*.14,z+12*sin(a)
            for t in range(15):L(p(t),p(t+1),2.54,HONEY if j%2 else RIM,'wood')
    def logs(x,z):
        for k in range(3):
            for j in range(4-k):
                a=x+(j-(3-k)/2)*7.6; y=4+k*6.3
                C((a,y,z-15),(a,y,z+14),3.94,shade(WALNUT,r(-9,17)),8,mat='wood')
                C((a,y,z+14),(a,y,z+14.3),3,HONEY,8)
        B(x,21,z,20,2.6,4.5,RIM,'wood')
    def drink(x,y,z):
        vase(x-6,y,z-2,6,JADE,4)
        for q in (-1,1):
            vase(x+6,y,z+q*5,4.3,CREAM,2)
            disk(x+6,y+4.56,z+5*q,3.35,'9f522c')
    def low(x,z,mode,side=0):
        if mode=='rose':flowers(x,0,z,8,POT)
        elif mode=='light':lamp(x,0,z,48)
        elif mode=='offering':
            post(x,0,z,15,11,WALNUT,9)
            flowers(x,15,z,6,RED)
        elif mode=='silk':basket(x,0,z,12,'silk')
        elif mode=='leaves':basket(x,0,z,14,'tea')
        elif mode=='field':basket(x,0,z,12,'saffron')
        elif mode=='tea':drink(x,ledge(x,z,13,36,31,paint),z)
        elif mode=='roll':
            h=bench(x,z,32,25,12)
            for q in (-1,1):roll(x,h+3,z+q*4,26,CREAM)
            roll(x,h+8,z,26,JADE)
        elif mode=='cask':cask(x,z)
        elif mode=='rope':coil(x,0,z,6)
        elif mode=='box':trunk(x,z,39,28)
        elif mode=='rest':
            seat(x-8,z-4,paint)
            seat(x+10,z+7,JADE)
        elif mode=='logs':logs(x,z)
        elif mode=='wash':
            drum(x,0,z,13,15,HONEY)
            disk(x,15.2,z,11,'407981','slate')
            L((x-11,17,z-4),(x+11,17,z-4),1.28,DARK)
        elif mode=='cargo':trunk(x,z,40,27,c=OAK)
        elif mode=='spool':
            for k in range(3):
                u=x+(k-1)*11
                post(u,0,z,21,2,HONEY)
                post(u,2,z,16,5,pick(silk),k='silk')
        elif mode=='red':
            h=vase(x,0,z,12,WALNUT,1)
            post(x,h,z,2,10,RED,8,'silk')
        elif mode=='clay':vase(x,0,z,13,CLAY,1)
        elif mode=='glaze':vase(x,0,z,10,POT,4)
        elif mode=='dish':
            for k in range(4):vase(x,k*2,z,10,CREAM,2)
        else:raise ValueError(mode)
    left,right,centre=layouts[i-1]
    low(-4,-78,centre)
    for side,layout in ((-1,left),(1,right)):
        back,mid,front=layout.split()
        x=side*131
        if back=='box':
            trunk(x,-76,40,31,c=wood)
            trunk(x,-74,33,26,23,paint)
            roll(x,49,-76,23,pick(silk))
        else:
            cabinet(x,-77,41,23,rng.randint(52,66),back,3)
        if mid in ('curtain','fitting','stage'):
            screen(147*side,-26,RED if mid=='stage' else paint)
            if mid=='fitting':
                seat(120*side,16,paint)
                post(122*side,0,-15,7,10,WALNUT,6)
                post(122*side,7,-15,32,2.6,RIM)
                arc(122*side,47,-15,10,3.2,GOLD)
                C((122*side,47,-16),(122*side,47,-14),10,POT,14,mat='slate')
            elif mid=='stage':
                lamp(118*side,0,-15,47)
                seat(118*side,21,RED)
            else:
                seat(121*side,-15,paint)
                flowers(121*side,0,22,6,POT)
        elif mid=='couch':
            h=ledge(x,1,13,39,69,paint)
            E(x,h+2,-20,14,5,7,RICE,10,5,'silk')
            B(x,h+1,14,35,3,28,pick(silk),'brocade')
            for q in (-1,1):B(x,h+3,14+q*11,35,.8,1.48,GOLD,'gold')
        elif mid=='table':
            seat(x,-28,paint)
            seat(x,32,paint)
            drink(x,ledge(x,2,19,42,35,JADE),2)
        elif mid in ('spool','office','herbs','clay','gallery'):
            h=bench(x,-10,40,52,21)
            if mid=='spool':
                for j in range(4):roll(x,24,-29+j*8,32,pick(silk))
                basket(x,h,6,8,'silk')
            elif mid=='office':
                paper(x,h,-2,23,21,True)
                folios(x+side*6,h,-24,17)
                vase(x-side*10,h,-23,4.5,POT,3)
            elif mid=='herbs':
                for j,c in enumerate(('tea','saffron','rice','tea')):
                    basket(x+9*(1 if j%2 else -1),h,-23+22*(j//2),8.7,c)
            elif mid=='gallery':
                vase(x,h,-21,11,POT,4,True)
                for q in (-1,1):vase(x+q*9,h,3,6.8,CREAM,1)
            else:
                for j in range(2):
                    for k in range(2):
                        vase(x-9+j*18,h,-22+k*23,8,CLAY,k+1)
            seat(x,34,paint)
        elif mid=='garden':
            for j in range(3):
                xx=x+side*(j-1)*6
                flowers(xx,0,-28+27*j,8,TEAL)
        elif mid in ('cargo','fuel','coil'):
            if mid=='cargo':
                trunk(x,-19,41,31,c=wood)
                trunk(x,-18,35,27,23,OAK)
                cask(x,22)
            elif mid=='fuel':
                for j in (-18,19):logs(x,j)
            else:
                cask(x,-21)
                coil(x,0,20,7)
        elif mid=='cask':
            cask(x,-18)
            cask(x,22,12)
        elif mid=='laundry':
            low(x,-17,'wash')
            low(x,23,'silk')
        elif mid=='stove':
            h=charcoal(x,0,-12,16)
            vase(x,h,-12,13,METAL,2)
            basket(x,0,21,13,'saffron')
        else:raise ValueError(mid)
        low(x,77,front,side)

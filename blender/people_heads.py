"""Head shapes, hair ornaments and embroidered or woven headwear in cm."""
from math import sin,cos,tau
import tangmen as t
import people_hair
from tangmen import HAIR, SILK, ENAMEL, BRASS, SKIN, SIDE

def flower(s,x,y,z,r,color):
    for i in range(5):
        a=tau*i/5
        t.g.orb((x+r*sin(a),y,z+r*cos(a)),(r*.78,r*.52,r*1.23),color,SILK,10,6,-a)
    t.g.orb((x,y-r*.62,z),(r*.63,r*.54,r*.63),t.GILT,BRASS,12,7)
    t.g.tube([(x,y,z),(x+s*7,y+2,z+6.7)],.39,t.gold,BRASS)
    t.g.orb((x+s*7,y+2,z+6.7),(1.,1.,1.36),t.jade,ENAMEL,10,7)
    t.g.tube([(x,y,z-1),(x+s*2,y,z-r*3.9)],.16,t.gold,BRASS,6)
    t.g.orb((x+s*2,y,z-r*4.25),(.81,.8,1.69),t.jade,ENAMEL,10,6)

def bun(x,y,z,r):
    t.g.orb((x,y,z),(r,r*.92,r*.91),t.hair,HAIR,24,13)
    for k in range(-2,3):
        t.locks([(x+r*(.95*sin(a)+k*.145),y-r*.89*cos(a),z+r*(k*.28+.27*sin(a))) for a in (-2,-1,0,1,2)],
                [.2,r*.17,r*.148,r*.17,.2],.83,(0,0,1),k%2==0)

def hairdo(name,row,child,female,old):
    style=row['hair']
    k=row['idx']
    sign=1 if k%2==0 else -1
    if style=='monk':
        t.part('戒痕 · Tonsure')
        for x in [-5,0,5]:
            for y in [-6,-1]:
                t.g.orb((x,y,173.7-x*x*.04-.02*(y-1)**2),(.71,.69,.51),'A1694C',SKIN,8,6)
        return
    if name in people_hair.CUTS:
        people_hair.portrait(name,row)
    else:
        # Retain the close-fitting crown under the existing hats.
        t.who=int(not old and k%5==1 and not female)
        t.hairstyle()
    t.part('发饰 · Headdress')
    # Draw the hair into the hat instead of leaving full swept locks
    # underneath. Preserve the sideburns and the fringe below the brim.
    if style in ('cap','guard','master','doctor','opera','wrap','straw'):
        for obj in t.groups['head']:
            if not obj['part'].endswith(('Crown','Fringe')): continue
            for v in obj.data.vertices:
                z=v.co.z/t.scale
                taper=t.clamp((z-153.)/9.)
                v.co.x*=1.-.18*taper
                v.co.y*=1.-.18*taper
                v.co.z-=.022*taper
    g=t.g
    if style in ['pin','magnolia','low','bun','sprout','scholar','flowing']:
        x=sign*4.8 if style=='low' else 0
        z={'low':145,'scholar':179,'sprout':178,'pin':175,'magnolia':171,'bun':177,'flowing':171}[style]
        y=23 if style=='low' else (15 if style in ('magnolia','flowing') else 8)
        r=8 if style in ('scholar','sprout') else 11.25
        x,y,z,r={
            '娘':(-3,16,170,10.2),'杏娘':(3,12,174,10.6),'卖花婆':(-5,19,159,11.3),
            '小砚':(-3,8,177,6.6),'小药童':(0,9,179,8.8),'小柿子':(5,7,176,7.4),
            '柳书生':(-1,12,177,8),'道姑云容':(0,8,181,9.2),'许老板':(-3,9,175,10.4),
            '茶娘芸姐':(4,10,178,9.5),'楚棠':(-2,9,177,12.3),'桂婶':(-5,14,173,10),
            '吴七':(3,13,174,9.5),'周婆婆':(-4,22,150,10.1),'严婆婆':(0,21,146,12),
            '顾二娘':(8,20,147,11.3),'薛嫂':(-9,19,151,9.5)
        }.get(name,(x,y,z,r))
        bun(x,y,z,r)
        if style not in ['low','magnolia']:
            g.lathe([(z-6,r*.87,r*.91,x,y),(z-5,r*1.04,r*.98,x,y),(z-2,r*.996,r*.921,x,y)],t.accent,SILK,24)
            g.lathe([(z-4.7,r*1.06,r*.99,x,y),(z-4.1,r*1.06,r*.99,x,y)],t.gold,BRASS,24)
        if style in ('scholar','bun','pin','magnolia'):
            g.tube([(-17,y,z-4),(18,y,z+4)],.62,t.gold,BRASS,10)
            g.orb((18,y,z+4),(2,1.5,1.5),t.jade,ENAMEL)
    if style in ('twins','braid'):
        for s,_ in SIDE:
            if style=='twins':
                space,h,r,drop={
                    '桃儿':(18.1,169,8.7,17),'小满':(17,171,7.6,23),
                    '林小竹':(20.1,162,7.8,20),'陶桃':(14.8,174,8.6,14),
                    '阿豆':(19.9,164,9.6,12),'纸鸢儿':(19.3,168,7.2,27),
                    '鹿儿':(16.3,170,8.5,22)
                }[name]
                x=s*space
                bun(x,3,h,r)
                for j in range(2):
                    g.tube([(x,-5,h-1),(s*(space+5+j),-4,h-7),(s*(space+6+3*j),-2,h-drop+j*4)],
                           [1.3,1.66,.44],t.accent,SILK,7,3,flat=.4)
                if name in ('小满','纸鸢儿','鹿儿'):
                    for bow in (-1,1):
                        g.tube([(x,-5,h),(x+s*5,-6,h+bow*3.5),(x+s*6,-5,h+bow*1.5),(x,-6,h)],
                               [1.1,1.7,1.4,.52],t.accent,SILK,7,3,flat=.51)
                    g.orb((x,-6.9,h),(1.3,.93,1.3),t.jade,ENAMEL,10,6)
                else:
                    flower(s,x+s*1.2,-5.5,h-1,1.97,t.accent)
            else:
                count={'阿梨':6,'小荞':5,'阿雀':8,'江小渔':6,'船娘春水':8,'渔娘阿碧':8}.get(name,7)
                single={'渔娘阿碧':1,'船娘春水':-1,'江采莲':1}.get(name,0)
                if single and s!=single: continue
                for j in range(count):
                    x=s*(19.3+2.4*sin(j*.47)+(1.5 if single else .52*child*j))
                    z=146-(5.9 if single else 5.21)*j
                    y=5.-j*(2.2 if single else 1.1)
                    g.orb((x,y,z),(4.7-.24*j,4.7-.23*j,6.1),t.hair,HAIR,14,9,s*(-1)**j*.47)
                t.locks([(x,y,z),(x+s*1.7,y-1,z-7),(x+s*4,y,z-11)],[2.3,2.45,.01])
                g.orb((x,y,z-3),(3.23,3.25,1.73),t.accent,SILK,14,7)
    if style in ('tail','flowing'):
        # Keep the tip above the bamboo basket even when the head turns.
        end,drift,wind={
            '阿禾':(128,12,0),'御剑人':(91,-15,16),'苏师姐':(98,11,1),
            '绣娘玉檀':(93,-7,0),'机弩弟子':(108,7,4),'陌生少年':(101,-10,5),
            '余生':(124,-9,0),'墨生':(113,6,0),'阿钰':(107,-11,2),
        }.get(name,(109,12,0))
        for i in range(-2,3):
            x=i*4
            t.locks([(x*.34,11,173),(x*.56,22,178),(x,28,166),
                     (x*.85+.17*drift,30+.4*wind,145),(x*.66+.5*drift,32+.8*wind,end+9),
                     (x*.52+drift,31+wind,end+2*abs(i))],
                    [2,4.8,5,4.71,2.5,.07],.87,(0,1,.2))
        g.tube([(0,13,173),(0,17,175),(0,19,175)],[8.4,8.9,8.3],t.accent,SILK,22)
        for s,_ in SIDE:
            g.tube([(0,18,176),(9*s,20,172),(16*s,23,151),(19*s,24,134+5*s)],
                   [2.6,2.67,1.94,.45],t.accent,SILK,8,4,(0,1,0),.22)
        if name=='阿禾':
            t.locks([(-6,-11,173),(-6,-19,166),(-1,-22,158),(-2,-21,151.7)],[1.2,3.6,2.26,.1],.61)
            t.locks([(-8,-5,175),(-3,-7,179),(4,-5,180.1),(9,-5,176.9)],[1.33,2.52,1.33,.05],.79)
    if style in ('pin','low','magnolia','braid','flowing') and female:
        if name=='娘': sign=-1
        flower(sign,sign*20.8,-10.7,165,3.2 if style=='magnolia' else 2.3,t.accent)
        if style=='magnolia': flower(sign,sign*25.1,-9,161,1.53,t.ivory)
    if female and not child:
        for s,_ in SIDE:
            g.tube([(s*20,-2.3,139),(s*20.5,-3.2,134)],.22,t.gold,BRASS,6)
            g.orb((s*20.5,-3.4,133.8),(1.06,.89,1.4),t.jade,ENAMEL,10,6)
    if style=='straw':
        # Woven bamboo ribs, dark inside rim, and a binding ring on top.
        g.lathe([(159,37,36,0,0),(160.7,37.5,36.5,0,0),(173,21,20.5,0,0),(183,4,4,0,0),
                 (184,1,1,0,0)],'CF9650',SILK,48)
        g.lathe([(158.7,37,36,0,0),(160.4,37.75,36.75,0,0)],'754128',SILK,48)
        for i in range(18):
            a=i*tau/18
            g.tube([(r*sin(a),-r*.98*cos(a),z) for r,z in [(4,183.2),(21.2,173.2),(37.4,160.6)]],.41,'9F642F',SILK,5)
        for z,r in [(181,8),(165,32.2),(167,29.6)]:
            g.tube([(r*sin(a*tau/40),-r*.98*cos(a*tau/40),z) for a in range(40)],.36,'ECC579',SILK,5,closed=True)
    if style in ('cap','guard','master','doctor','opera','wrap'):
        h={'master':194,'guard':187,'doctor':185,'opera':190,'cap':181,'wrap':180}[style]
        shade=t.main if style=='wrap' else t.navy
        g.lathe([(155,24.8,25.1,0,0),(161,25.36,25.51,0,0),(171,22.5,22.9,0,1),
                 (h-2,17,17,0,3),(h,14,14,0,3)],shade,SILK,36,ex=2.25)
        for z,w,c in [(156,1,t.gold),(158,4,t.under),(162,.82,t.trim)]:
            g.lathe([(z,25.8,25.98,0,0),(z+w,25.85,25.97,0,0)],c,SILK,36,ex=2.24)
        t.diamond(0,-26.16,160,3.15,4.1,t.gold,t.jade)
        if style=='doctor':
            # Twin leaves growing above the jade clasp.
            for s,_ in SIDE:
                g.tube([(0,-25.2,162),(s*2.5,-24.32,166),(s*5,-22.7,169),(s*6,-22,170)],
                       [.22,1.57,.9,.06],t.jade,ENAMEL,9,3,(0,-1,0),.56)
        if style in ('cap','master','guard'):
            for s,_ in SIDE:
                g.tube([(s*8,-25.19,162),(s*9.3,-22.76,169),(s*10,-21,171),
                        (s*9,-14.81,h-.5)],[.40,.45,.39,.10],t.trim,SILK,7)
            if style=='master':
                g.tube([(0,-25.8,163),(0,-23.28,171),(0,-14.7,192)],1.05,t.under,SILK,8)
        if style=='guard':
            g.lathe([(156.2,32,30,0,0),(157.7,31.5,29.5,0,0),(159,25,25,0,0)],t.navy,SILK,36)
            g.orb((0,2,h),(4,4,4),t.accent,SILK)
        if style=='opera':
            for i in range(-3,4):
                g.orb((i*5,-20+i*i*.47,181-i*i*.64),(3.65,3.6,3.65),t.accent if i%2 else t.gold,SILK,12,8)
        if style=='wrap':
            for s,_ in SIDE:
                g.tube([(-20,8,159),(-24,10,154),(-26,12+s*5,136+s*6)],[2,3.2,.62],t.under,SILK,8,3,flat=.37)

def head(name,row):
    k=row['idx']
    child=row['height']<1.4 or name=='小药童'
    old=row['body'] in ('granny','elder')
    female=row['body'] in ('aunt','girl','granny')
    t.hair=(['625A5F','807479','AAA4A1'] if old else ['251D29','32222A','3E2B2A','1B1C2A','422827'])[k%(3 if old else 5)]
    t.hair_hi='DCCDC2' if old else ['644351','855043','614052'][k%3]
    from people_faces import Face
    Face(name,row).sculpt()
    hairdo(name,row,child,female,old)
    t.part(None)

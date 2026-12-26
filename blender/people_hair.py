"""Portrait hair contours. Dimensions in cm before child/face scaling."""
from math import cos, sin, tau
import tangmen as t

# Cut, horizontal parting, lowest temple tip. Tie these to names so that a
# roster insertion never changes the way an existing character wears hair.
CUTS = {
    '阿禾':('wind',-6,138), '娘':('roll',5,137), '御剑人':('veil',-2,120),
    '周婆婆':('roll',-2,142), '桃儿':('arc',0,145), '石头':('tuft',5,145),
    '柳伯':('clear',0,143), '桂婶':('sweep',-7,141), '沈婶':('roll',3,139),
    '阿梨':('split',-4,137), '陌生少年':('wind',7,132),
    '茶娘芸姐':('split',2,134), '船娘春水':('wind',-8,140), '小满':('split',3,141),
    '货郎高福':('wind',5,144), '杏娘':('arc',-3,135), '阿雀':('tuft',-5,143),
    '绣娘玉檀':('veil',4,126), '小砚':('split',-6,146), '桂姨':('sweep',6,141),
    '苏师姐':('sweep',-5,123), '林小竹':('tuft',-3,141), '余生':('arc',6,147),
    '严婆婆':('clear',0,140), '陶桃':('roll',1,140), '楚棠':('clear',2,131),
    '卖伞人':('sweep',7,134), '许老板':('sweep',-6,142), '青衫客':('veil',0,134),
    '陆兰':('split',6,139), '小柿子':('arc',1,143), '顾二娘':('roll',-6,139),
    '阿豆':('wind',7,144), '小药童':('clear',-1,146), '江采莲':('arc',3,138),
    '谭师傅':('roll',5,147), '墨生':('split',-1,135), '阿钰':('wind',6,133),
    '柳书生':('split',-5,141), '小荞':('sweep',5,143), '道姑云容':('roll',0,130),
    '纸鸢儿':('sweep',-6,147), '余茶娘':('roll',-4,132), '染坊何娘':('split',2,140),
    '江小渔':('wind',3,141), '渔娘阿碧':('clear',-2,137), '卖花婆':('roll',-5,141),
    '吴七':('tuft',4,146), '薛嫂':('clear',5,143), '温砚':('sweep',6,138),
    '柳三叔':('clear',-3,145), '鹿儿':('arc',-5,139), '锻造弟子':('clear',2,145),
    '机弩弟子':('split',-6,129),
    '执枪弟子·二':('sweep',-7,143), '执枪弟子·三':('wind',4,136),
    '执枪弟子·六':('roll',-2,135), '执枪弟子·八':('veil',5,125),
    '机弩弟子·二':('arc',-4,141), '机弩弟子·三':('wind',-7,145),
    '机弩弟子·四':('clear',-3,141), '机弩弟子·五':('sweep',3,144),
    '机弩弟子·六':('roll',6,135), '机弩弟子·八':('split',4,136),
}

def crown(cut,part):
    # Lift the hairline at the part, round the temples, and carry the combed
    # sections behind the ears. The middle of the cap is inside the front locks.
    t.part('发冠 · Crown')
    edge0={'arc':1.28,'tuft':1.25,'wind':1.22,'roll':1.06,'clear':.93,
           'split':1.14,'sweep':1.12,'veil':1.03}[cut]
    rows=[]
    for i in range(18):
        ring=[]
        for j in range(56):
            a=tau*j/56
            front=max(cos(a),0)
            alpha=1.74-.61*cos(a)+(edge0-1.13)*front**2
            alpha+=front**3*(.045*sin(5*a-part*.19)-.039*cos(7*a-part*.29))
            v=alpha*(1-i/17)+.017
            r=sin(v)*(1+.008*cos(12*a-1.5*v))
            ring.append((t.head_w*22.8*t.spow(sin(a),.81)*r,
                         1.56-(22.1+.65*cos(a))*t.spow(cos(a),.81)*r,
                         151.35+26.24*cos(v)))
        rows.append(ring)
    t.g.grid(rows,t.hair,t.HAIR)
    for s,_ in t.SIDE:
        for k in range(7):
            a=s*(1.15+k*.31)
            path=[]
            for i in range(6):
                b=a+(.03*part-s*.12)*(1-i/5)
                v=.22+(1.63-.46*cos(a))*i/5
                path.append((t.head_w*22.52*t.spow(sin(b),.83)*sin(v),
                             1.94-22.82*t.spow(cos(b),.835)*sin(v),151.56+26.45*cos(v)))
            t.locks(path,[1.35,3.71,4.27,3.84,2.95,.05],.54,(sin(a),-cos(a),.18),k%2==1)

def bangs(cut,part):
    # Rounded children's fringe or short, separated wisps, with a break above
    # one brow. Only the outermost points fall below eyebrow height.
    n=5 if cut=='arc' else 4
    for i in range(-n,n+1):
        u=i/n
        x=19.6*u
        y=-21.1+10.2*abs(u)**3
        taper=abs(u)**5
        edge=154.9-6.8*taper
        if cut=='arc':
            edge+=1.53*cos(3*u+part*.29)+.52*sin(i*3.71)
        else:
            edge+=2.25*cos(i*2.19+part*.23)+.75
        end=x+.91*sin(i*1.7)+part*.24*(1-taper)
        t.locks([(part+x*.38,-6,176-3*abs(u)),(x*.72+part*.44,-14+3.6*abs(u),172-2*abs(u)),
                 (x+part*.22,y+.1,165.8-2.3*abs(u)),(x,y-.41,edge+3.65),(end,y-.05,edge)],
                [1.6,3.7,3.98,2.62 if cut=='arc' else 1.96,.09],.66,shine=i%2==0)
    if cut=='tuft':
        for i in (-1,1):
            t.locks([(i*5,-7,172),(i*4,-9,177.5),(i*6+part,-8,179.7),(i*6+part*1.6,-6,178)],
                    [1.75,2.4,1.04,.04],.7)

def sweep(cut,part):
    # Three overlapping sections on each side. The low section describes the
    # visible part, from a high comb-back to a deep windswept diagonal.
    for s,_ in t.SIDE:
        p=part*s
        drop={'roll':1.4,'clear':-2.1,'sweep':3.1,'split':5.8,'wind':6.2,'veil':4.1}[cut]
        drop-=.34*p
        lift=1.55 if cut=='roll' else 0.
        def comb(path,widths,depth=.7,shine=True):
            t.locks([(s*x,y,z) for x,y,z in path],widths,depth,shine=shine)
        comb([(p*.58,-3,174),(10+p*.4,-8.2,173.1+lift),(17.1,-11,167.6+lift),
              (21,-8.2,158.5),(21.2,-5.4,147)], [2.31,5.1,5.16,3.15,.09])
        comb([(p,-7,174.7),(6.2+p*.76,-14.2,171.9+lift-.37*drop),
              (13+p*.37,-17.4,166.5-.77*drop),(18,-13,158.6-.68*drop),(20.1,-7,145)],
             [2.23,4.73,4.82,3.53,.06],.85)
        if cut=='clear':
            comb([(p,-10,173.4),(7+p*.62,-17.2,168.4),(13,-16.1,162.8),(17.7,-12.7,157.5)],
                 [1,2.35,1.8,.04])
        elif cut=='roll':
            comb([(p,-10,172),(6+p*.71,-18.46,168.6-drop*.6),(11+p*.43,-19.4,163.3-drop*.48),
                  (16.2,-16.3,160.5-drop*.37),(20.7,-10.8,163.3)],
                 [1.83,3.5,3.19,2.35,.06],.75)
        elif cut in ('veil','split'):
            comb([(p,-11,171.6),(5+p*.69,-18.9,168-.78*drop),
                  (10+p*.48,-20.03,162-.68*drop),(15.4,-17.2,156.9-drop*.39),
                  (17.8,-14,149.7)], [1.36,3.9,3.36,2.53,.055],.72)
        else:
            low=4.3 if cut=='wind' and p<=0 else 0.
            comb([(p,-12.4,171.1),(4.1+p*.66,-19.7,167.2-drop*.64),
                  (9.8+p*.28,-20.4,161.2-drop*.52),(15.3,-17.2,156.1-low)],
                 [1.44,3.88,3.17,.065],.76)
            if p<=0:
                comb([(p,-11,171.2),(p*.57,-19.6,165.7),(1.1,-22,160.1),
                      (5.5,-21.6,158.4-low)], [1.2,3.35,2.21,.07],.62)

def portrait(name,row):
    cut,part,tip=CUTS[name]
    crown(cut,part)
    t.part('额发 · Fringe')
    if cut in ('arc','tuft'):
        bangs(cut,part)
    else:
        sweep(cut,part)
    for s,_ in t.SIDE:
        z=tip+(.21*part*s)
        width=3.63 if cut in ('veil','split','roll') else 2.83
        end=18.4 if tip>132 else 21.8
        t.locks([(s*17.8,-9.6,163),(s*20.1,-10.9,154),
                 (s*19.7,-9.94,(z+153)*.5),(s*end,-10.5,z)],
                [2.3,width,1.94,.06],.73)
        if tip<139:
            t.locks([(s*17.5,-12.3,161),(s*18.7,-14.2,153.4),(s*18.1,-13.1,145),
                     (s*(end-1.6),-11.85,z+2)],[1.1,2.26,1.31,.04],.59)
        if row['hair']=='flowing':
            # Wide collar-length waves on the rider, narrower tresses on the
            # villagers. Keep the front tips outside the cheeks and the brows.
            wind=6.1 if name=='御剑人' else (3.3 if name=='陌生少年' else 1.4)
            for i in range(4):
                a=i*.42
                x=s*(21*cos(a)+1.9)
                y=3+16*sin(a)
                low=z+2-i*2.19
                t.locks([(x*.65,y*.48,168),(x,y,151),(x*.99,y+.8,138),
                         (x*1.11,y+3,low+4),(x*1.15+s*wind,y+wind,low)],
                        [2.74,6.66,5.38,3.57,.06],.81,(s*.82,.53 if i else -.43,.07),i%2==0)

"""Fitted quay walls using the same surveyed knots as the Qinghe water mesh.
Rails, stairs, strata and shore stones retain their original plan coordinates.
"""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from scree import *
from reedbank import rushes

D=json.loads((Here/'town/waterfront.json').read_text(encoding='utf8'))
Names=['CanalN','Creek','QuayS','Fork','CanalS']
Stone=['92928a','8d8980','9c9585','a69989','978e7c','948c7d','a49a89','837e77']
Dark=['67645e','756e66','6f6961','787568','81796d','7c7068']
Wood=['784632','744230','723c2c','81452c','8a5231','844331']
Light='c89659'
Posts=set()

def cut(g,p,q,normal):
    rng=g.rng
    cap=rng.choice(Stone)
    direction=(q-p).normalized()
    off=normal*.009
    w=rng.uniform(.261,.292)
    # Three courses with individual cap stones and recessed joints.
    for dy,h,d,mat,col in [(.148,.257,.432,'Ashlar',rng.choice(Dark)),(.412,.276,.371,'Fieldstone',rng.choice(Dark)),(.71,.327,.381,'Shale','666159')]:
        a=p-Y*dy+off
        b=q-Y*dy+off
        g.beam(a-direction*.019,b+direction*.019,h,d,mat,col)
    g.beam(p-Y*.011+direction*.003,q-Y*.011-direction*.003,.103,.465,'Slab',cap)
    g.beam(p-Y*.084,q-Y*.084,.058,.483,'Ashlar',vary(cap,.694))
    if min(p.y,q.y)>.364:
        low=min(p.y,q.y)+.37
        g.beam(p-Y*(low*.5+.819),q-Y*(low*.5+.819),low+.14,.361,'Fieldstone','736b67')
    # A recessed lip, mineral stain or small tuft, in the splash zone.
    if rng.random()<.274:
        v=normal*.212
        a=p.lerp(q,rng.uniform(.02,.52))+v-Y*.427
        b=p.lerp(q,rng.uniform(.561,.953))+v-Y*.429
        g.beam(a,b,.079,.057,'Moss',rng.choice(MOSSY))

def pillar(g,p,stone):
    code=tuple(round(x,3)for x in p)
    if code in Posts:return
    Posts.add(code)
    m='Slab' if stone else 'Teak'
    tone=g.rng.choice(Stone if stone else Wood)
    cap='b8ad95' if stone else '7d4b34'
    g.plank(p+Y*.097,(.298,.208,.296),'Fieldstone','6f6d69',fade=.211)
    g.plank(p+Y*.224,(.248,.067,.247),'Slab','9d917c')
    g.plank(p+Y*.618,(.172,.891,.176),m,tone,fade=.17)
    for y in (.281,.91):
        g.plank(p+Y*y,(.193,.045,.195),m if stone else 'Bronze','948679' if stone else '534735')
    g.plank(p+Y*.983,(.226,.071,.226),m,cap)
    if stone:
        g.plank(p+Y*1.046,(.256,.068,.256),'Slab',vary(cap,1.14))
        g.rod(p+Y*1.075,p+Y*1.122,.164,'Ashlar','958e80',4,.093,turn=pi/4)
        g.rod(p+Y*1.116,p+Y*1.21,.085,'Ashlar','beb39e',7,.043)
    else:
        g.plank(p+Y*1.044,(.217,.04,.219),'Bronze','c48e45')
        g.rod(p+Y*1.058,p+Y*1.137,.142,'Teak','946037',4,.039,turn=pi/4)

def rail(g,p,q,stone,normal):
    m='Ashlar' if stone else 'Teak'
    tint=g.rng.choice(Stone if stone else Wood)
    cap='b5aa97' if stone else '9d5a32'
    pillar(g,p,stone)
    pillar(g,q,stone)
    u=q-p
    a=u.normalized()
    if u.length<.46:return
    for h,w,d,col in [(.292,.091,.117,tint),(.79,.073,.096,tint),(.874,.108,.155,cap)]:
        g.beam(p+Y*h,q+Y*h,w,d,m,col)
    if stone:
        # Carved openwork panels between the original piers.
        g.beam(p+Y*.394,q+Y*.394,.069,.071,'Slab',tint)
        for s in (-1,1):
            pivot=p.lerp(q,.5+s*.235)
            g.beam(pivot+Y*.397,pivot+Y*.809,.102,.102,'Ashlar',tint)
            half=pivot+a*s*.145
            g.beam(half+Y*.39,half+Y*.605,.066,.077,'Ashlar',tint)
            g.beam(half+Y*.592,pivot+Y*.592,.064,.064,'Slab',tint)
        pivot=p.lerp(q,.5)
        for side in [-1,1]:
            e=pivot+a*(side*min(.19,.203*u.length))+Y*.588
            for h in [.392,.758]:g.beam(pivot+Y*h,e,.056,.078,m,cap)
    else:
        for t in (.18,.5,.82):
            d=p+u*t
            g.beam(d+Y*.312,d+Y*.776,.075,.079,'Teak',tint)
            g.plank(d+Y*.732,(.107,.087,.107),'Teak','b97638')
        for step in (.34,.66):
            mid=p+u*step
            for side in (-1,1):
                end=mid+a*side*min(.196,u.length*.081)+Y*.545
                for h in [.348,.766]:g.beam(end,mid+Y*h,.054,.067,'Teak',cap)
        for p0 in [p,q]:
            a=p0+normal*.075+Y*.869
            g.rod(a,a+normal*.023,.036,'Bronze','dfad51',7,.023)

def waterside(g,p,r,h,out,index):
    # Each main stone keeps the crown height used for the water contact.
    rng=g.rng
    rand=rng.uniform
    base=p-Y*r*.632
    size=r*rand(1.61,2.091)
    top=block(g,base,size,r*rand(1.29,1.804),r*.632+h,rng.choice(BLUES),n=rng.randint(5,7),
              splinters=int(r>.893),lean=.158,moss=.491,wet=True)
    if p.y>.46:return
    # Alternate exposed caps with small outlying fragments. Confine chips
    # and roots to the shore to leave the passenger and ferry lanes intact.
    tangent=out.cross(Y)
    for i in range(rng.randint(1,4)):
        scale=r*rand(.289,.614)
        center=p+out*rand(.23,.59)*r+tangent*(i%2*2-1)*r*rand(.41,1.013)
        center.y=-.617-r*.183
        block(g,center,scale*1.53,scale*1.32,.258+r*.183+scale*rand(.319,.823),
              rng.choice(BANK),n=5,moss=.096,wet=True)
    if r>.576 and index%3==1:
        point=p+out*.107+tangent*.483*r
        point.y=-.519
        rushes(g,point,rand(.621,1.126),rand(.852,1.26))
        if r>.91:rushes(g,point+out*.181+tangent*.191,rand(.428,.72),.712)

def district(items,tag,extent,label):
    batches={}
    for index,row in enumerate(items):
        p=P(*row[0])
        ident=(floor(p.x/extent),floor(p.z/extent))
        if ident not in batches:
            batches[ident]=Part('Banks_'+tag+str(len(batches)+1),folder=label)
        g=batches[ident]
        if tag=='Pier':rail(g,p,P(*row[1]),row[2],P(*row[4]))
        if tag=='Rubble':waterside(g,p,row[1],row[2],P(*row[3]),index)
        if tag=='Stone':
            radius,h=row[1:3]
            # Keep the east gate visible on a full orbit. The flanking
            # outcrops stay at their surveyed roots below the camera arc.
            if p.x>251. and abs(p.z-3.)<36.:
                h=min(h,3.43+.038*abs(p.z-3.))
            color=g.rng.choice(SHALE)
            block(g,p-Y*(radius*.694),radius*1.93,radius*1.619,radius*.694+h,color,
                  n=7,splinters=1 if radius>2.42 else 0,lean=.189,moss=.476)
            for i in range(2):
                phi=index*1.82+pi*i
                size=radius*g.rng.uniform(.791,1.212)
                q=p+ring(phi)*radius*.824-Y*radius*.478
                block(g,q,size,size*.876,radius*.478+h*g.rng.uniform(.324,.766),g.rng.choice(BLUES),n=6,moss=.47)

def stairs():
    g=Part('Banks_Steps',folder='05 · 北街石阶')
    for base,side,dir,width,s in D['steps']:
        a,b,c=map(lambda x:P(*x),(base,side,dir))
        axes=(b,Y,c)
        tint=g.rng.choice(Stone)
        g.plank(a-Y*.087,(width*.5-.012,.28,.359),'Slab',tint,axes,fade=.19)
        g.plank(a+b*width*.25*s,(.22,.36,.38),'Fieldstone',g.rng.choice(Dark),axes,fade=.19)
        g.plank(a-c*.177+Y*.018,(width*.5-.014,.05,.031),'Ashlar',vary(tint,.893),axes)

def main():
    reset('--gray' in sys.argv)
    Posts.clear()
    for index,(shore,normal) in enumerate(D['banks']):
        samples=[P(*v) for v in shore]
        for i,(p,q) in enumerate(zip(samples,samples[1:])):
            if i%65==0:
                g=Part('Banks_'+Names[index]+str(1+i//65),folder='01 · 河堤')
            cut(g,p,q,P(*normal))
    district(D['rail'],'Pier',46.,'02 · 水榭栏干')
    district(D['shore'],'Rubble',46.,'03 · 浅滩')
    district(D['outcrops'],'Stone',52.,'04 · 河湾')
    stairs()
    publish('yunxiu_embankment',P(182.,1.68,46.),48.4,.767,.24)
if __name__=='__main__':main()

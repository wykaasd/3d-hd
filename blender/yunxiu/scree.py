"""Fractured ledges, with UV runs in metres and ledge-specific material breaks."""
from timber import *
from shore import boulder

BLUES=['6d737a','606774','787a81','697278','73767b','676a73','686d7b']
SHALE=['747b7d','939093','83868d','7d838a','909291','8a8c8b','868d97']
BANK=['817d72','7c756d','8b8577','9b8c77','887d79']
MOSSY=['657653','818d56','8f924d','587052','728458']

def block(g,base,w,d,h,tone=None,cap=None,n=7,splinters=0,lean=.089,moss=.341,wet=False):
    # The cut and the iron-stained shelf immediately under it share an outline.
    # Neighbouring pieces have independent facets and breaks, including on top.
    rand=g.rng.uniform
    tone=tone if tone else g.rng.choice(BLUES)
    cap=cap or vary(tone,1.219)
    tilt=ring(rand(0,tau))*(lean*min(h,w,d))
    vs=[]
    turn=rand(.03,.41)
    for j in range(n):
        angle=tau*(j+rand(-.16,.16))/n+turn
        v=P(cos(angle)*w*.5,0,sin(angle)*d*.5)
        vs.append(v*rand(.931,1.079)+Y*rand(-.048,.039)*h)
    profile=[(-.129,1.039),(.226,1.052)]
    for j in range(splinters):
        f=(j+1)/(splinters+1)
        t=f*.666+.19
        profile.extend([(t-.036,rand(.88,.94)),(t+.02,rand(.789,.91)),(t+.036,rand(.877,.932))])
    profile.extend([(.874,.871),(.952,.804),(1.,.691)])
    rows=[[base+v*r*rand(.907,1.075)+Y*h*t+tilt*t for v in vs] for t,r in profile]
    capstone=rows[-1];under=rows[-2]
    w1=[rand(.806,1.151) for _ in range(n)]
    shift=rand(-.62,.986)
    for j in range(len(rows)-1):
        middle=j not in [0,1,len(rows)-2]
        score=1. if not middle else (.621 if (j+1)%3==0 else .862)
        lift=(.683+.332*profile[j+1][0])*score
        for i in range(n):
            a,b,c,d0=rows[j][i-1],rows[j][i],rows[j+1][i],rows[j+1][i-1]
            facing=vs[i-1]+vs[i]
            along=safe(vs[i]-vs[i-1],X)
            hue=vary(tone,lift*w1[i])
            material='Fieldstone' if j%3==1 else 'Shale'
            if wet and j==0:hue=vary('385657',rand(.924,1.186))
            split=rand(.873,1.193)
            g.face([a,b,c],material,hue,facing,along,shift=(shift,.0))
            g.face([a,c,d0],material,vary(hue,split),facing,along,shift=(shift,.0))
    mid=sum(capstone,O.copy())/n
    mossy=g.rng.random()<moss
    hue=g.rng.choice(MOSSY) if mossy else cap
    for i in range(n):
        g.face([capstone[i-1],capstone[i],mid],'Moss' if mossy else 'Slab',vary(hue,rand(.946,1.058)),Y,X)
        if mossy and g.rng.random()<.67:
            a,b=capstone[i-1],capstone[i]
            p,q=under[i-1],under[i]
            low=p.lerp(a,rand(.271,.893))+(p-mid).normalized()*.039
            low1=q.lerp(b,rand(.16,.659))+(q-mid).normalized()*.039
            g.face([a+Y*.019,b+Y*.019,low1,low],'Moss',hue,Y,X)
    return mid

def karst(g,base,w,d,height,tone,lean=.16,crag=.11):
    """Asymmetric stone spine. Low skirt → break of slope → separate shoulders.
    A change of pitch and the direction of cleavage carries between layers."""
    r=g.rng.uniform; n=g.rng.randrange(7,10)
    az=r(0,tau);major=ring(az)
    axis=major*r(-lean,lean)*min(w,d)
    skew=ring(az+pi*.5)*r(-.25,.25)*min(w,d)
    v=[];color=[]
    for j in range(n):
        ang=tau*(j+r(-.165,.165))/n
        v.append(P(cos(ang)*w*.5,0,sin(ang)*d*.5)*r(.841,1.104))
        color.append(vary(tone,r(.785,1.192)))
    slope=r(.26,.62); tip=r(.019,.243)
    # Broad, stratified summits on the outer divide, broken needles nearby.
    if height>16.:
        radius=.5+.31*sin(base.z*.536+base.x*.119)
        tip=.19+radius*.413
        slope=max(slope,.782*tip+.259)
    lip=r(.57,.91)
    speed=r(.82,1.29)
    profile=[(-.184,1.235),(.14,1.161),(.381,.897),(.574,.731),
             (.727,lip*.85),(.792,lip*.94),(.925,slope),(1.,tip)]
    profile=[(t**speed if t>0 else t,q) for t,q in profile]
    wob=[r(-crag,crag)for _ in v]
    rows=[]
    for j,(t,q) in enumerate(profile):
        root=base+axis*t+skew*(t*t-.4*t)+Y*t*height
        rows.append([root+arm*q*r(.846,1.107)+Y*height*(wob[i]+r(-.012,.012))*min(1.,.35+q)
                     for i,arm in enumerate(v)])
    # Use a long UV run in the far distance so strata stay coherent at scale.
    shift=r(-1.,1.)
    for j in range(len(rows)-1):
        lift=(.59+.437*profile[j+1][0])*(.733 if j==4 else .963)
        kind='Fieldstone' if j in [0,1,3,6]else 'Shale'
        for i in range(n):
            a,b,c,d1=rows[j][i-1],rows[j][i],rows[j+1][i],rows[j+1][i-1]
            face=v[i-1]+v[i];grain=safe(v[i]-v[i-1],X)
            pigment=vary(color[i],lift)
            g.face([a,b,c],kind,pigment,face,grain,shift=(shift,.0))
            g.face([a,c,d1],kind,vary(pigment,r(.745,1.076)),face,grain,shift=(shift,.0))
    mid=sum(rows[-1],O.copy())/n
    top=mid+Y*r(.022,.066)*height
    for i in range(n):
        g.face([rows[-1][i-1],rows[-1][i],top],'Slab',vary(color[i],r(.821,1.37)),Y,X)
    return top

def spire(g,point,w,d,h,cold=True,below=0):
    r=g.rng.uniform
    tone=g.rng.choice(BLUES if cold else SHALE)
    foot=point-Y*below
    s=h+below
    peak=karst(g,foot,w*1.12,d*1.136,s,tone,lean=.341)
    count=g.rng.randrange(2,5);angle=r(0,tau)
    for i in range(count):
        t=angle+i*tau/count+r(-.24,.24)
        q=foot+P(w*cos(t)*r(.298,.466),0,d*sin(t)*r(.26,.441))
        e=r(.289,.869)
        hue=g.rng.choice(BLUES if cold else SHALE)
        if e<.49:
            block(g,q,w*.719,d*.625,s*e,hue,n=6,splinters=0,lean=.19,moss=.155)
        else:
            karst(g,q,w*r(.429,.736),d*r(.41,.731),s*e,hue,lean=.396,crag=.081)
    return peak

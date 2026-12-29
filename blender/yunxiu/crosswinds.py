"""The Sun-Wheel: braced timber mill and tensioned, curved reed sails."""
from timber import *

def trestles(g,hub):
    center=P(hub.x,0,-9.252)
    for sign in [-1,1]:
        o=center+Z*.427*sign
        for side in [-1,1]:
            block=o+X*1.009*side
            crown=o+P(.21*side,3.672,0.)
            g.stone(block+Y*.149,.523,.392,.485,'Ashlar',GRANITE,.034)
            g.stone(block+Y*.353,.478,.118,.451,'Slab',MORTAR,.049)
            g.beam(block+Y*.343,crown,.194,.201,'Teak',WALNUT)
            for t in [.182,.759,.827]:
                p=block.lerp(crown,t)
                g.plank(p,(.27,.071,.237),'Bronze',BRASS)
        for h,w in [(.682,2.016),(1.422,1.722),(2.62,1.316),(3.156,1.27),(3.682,1.12)]:
            g.plank(o+Y*h,(w,.191,.217),'Lacquer',JADE if h>2 else CEDAR)
        for s in [-1,1]:
            g.beam(o+P(s*.783,.729,.014*s),o+P(-s*.393,2.611,.036*s),.107,.084,'Teak',OAK)
        for q in [-.364,.364]:bracket(g,o+P(q,3.848,.061*sign),.62,JADE)
    for s in [-1,1]:
        for x,h in [(.94,.432),(.597,1.879),(.344,3.483)]:
            g.plank(center+P(s*x,h,0.),(.137,.124,1.13),'Teak',CEDAR)
    roof(g,center,2.699,1.613,3.994,.671,'39445a',JADE,.337,.157,.163,1)
    g.rod(center+Y*3.47-Z*.811,hub+Z*.01,.193,'Teak',WALNUT,12)
    for q in [.43,.59,.838]:
        g.rod(center+Y*3.47+Z*q,center+Y*3.47+Z*(q+.111),.268,'Bronze',BRASS,12)
    g.rod(center+Y*.382,center+Y*3.257,.198,'Teak',CEDAR,10,.139)
    g.rod(center+Y*.12,center+Y*.456,.636,'Ashlar',GRANITE,14,.523)
    # Pulverising gear behind the belt.
    g.rod(center+Y*2.637,center+Y*2.72,.687,'Teak',OAK,24)
    for j in range(18):
        angle=j*tau/18
        g.plank(center+ring(angle)*.571+Y*2.806,(.116,.212,.112),'Teak',WALNUT,basis(angle))
    for i in range(3):
        g.rod(center+Y*(.479+i*.118),center+Y*(.57+i*.118),.496-.014*i,'Fieldstone',['8d846b','a29b83','858176'][i],16)
    # Tall streamers align with the prevailing wind towards the ferry.
    for side in [-1,1]:
        mast=center+P(side*.673,3.52,-.371)
        g.rod(mast,mast+Y*1.741,.035,'Teak',WALNUT,8,.017)
        finial(g,mast+Y*1.72,.621)
        for row in range(2):
            a=mast+Y*(1.589-row*.19)
            for i in range(13):
                def pennant(t):
                    return a+P(t*(1.39-row*.342),-.113*sin(pi*t)+.135*sin(7.42*t+side)*t-.053*t,-.103*sin(9.52*t))
                p,q=pennant(i/13),pennant((i+1)/13)
                h=Y*(.172 if not row else .081)
                g.face([p,q,q-h*(1.-(i+1)/18),p-h*(1.-i/18)],'Silk',CINNABAR if not row else GOLD,Z)

def wind_sails(hub):
    g=Part('Harvest_Sails',hub,folder='02 · 听风台')
    for z1,z2,r,q,hue,mat in [(-.208,.109,.423,.339,WINE,'Lacquer'),(.098,.169,.346,.309,BRASS,'Bronze'),
            (.141,.203,.274,.182,VERDIGRIS,'Lacquer'),(.194,.249,.141,.087,GOLD,'Bronze')]:
        g.rod(Z*z1,Z*z2,r,mat,hue,16,q)
    for j in range(8):
        angle=j*tau/8+.096
        tangent=P(-sin(angle),cos(angle),0.)
        outward=P(cos(angle),sin(angle),0.)
        g.rod(outward*.225+Z*.157,outward*.225+Z*.219,.031,'Bronze',GOLD,7,.019)
        def b(t,f):
            width=.114+.362*t
            return outward*(.641+1.812*t)+tangent*(f*width+.059*sin(pi*t))+Z*(.072*f+.132*(1.-f*f)*(.3+.7*t)-.062)
        g.beam(outward*.289,b(1,1),.051,.062,'Teak',WALNUT,Z)
        g.beam(outward*.289,b(1,-1),.051,.061,'Teak',CEDAR,Z)
        g.rod(outward*.316,outward*.885,.064,'Teak',OAK,8,.041)
        # Seven stitched lengths and one coloured stripe over the
        # tips. Geometry bows forward between the bamboo battens.
        stops=[0.,.125,.28,.433,.582,.729,.791,.835,.884,.962,1.]
        tones=[JADE,'e5bf80','f3d59a','ffe3a8','f5d495','e3b574',WINE,GOLD,JADE,VERDIGRIS]
        for k,(t0,t1) in enumerate(zip(stops,stops[1:])):
            for u in range(6):
                s=u/3-1
                r=(u+1)/3-1
                col=tones[k] if u not in [0,5] else vary(tones[k],.78)
                g.face([b(t0,s),b(t0,r),b(t1,r),b(t1,s)],'Woven' if k in [3,4] else 'Silk',col,Z,tangent)
            if k in [0,2,4,7]:
                for a in [-1,0]:
                    g.rod(b(t0,a),b(t0,a+1),.018,'Teak',GOLD if k==7 else OAK,6)
        g.beam(b(1,-1.076),b(1,1.076),.042,.063,'Teak',DEEP,Z)
        for s in [-1,1]:
            g.rod(b(.914,s*1.007),b(1.018,s*1.007),.029,'Woven',BRASS,6)
            line(g,b(.161,s)+Z*.01,b(.887,s)+Z*.01,0.,.012,'Woven',FLAX,6)
        # Eight small gilt sunbursts echo the central axle.
        for k in range(8):
            rad=pi*k/4
            wing=outward*cos(rad)+tangent*sin(rad)
            center=b(.511,0)+Z*.025
            g.face([center-wing*.022,center+tangent*.024+outward*.017,center+wing*.124,
                    center-tangent*.024-outward*.017],'Silk','a24328',Z)
        g.rod(b(.511,0)+Z*.031,b(.511,0)+Z*.036,.059,'Silk','8e3524',8)

def watchtower(world):
    floors=world['floors']
    at=world['camera']['targets'][0]['at']
    # The reference target is on the front rim. The original pivot
    # lies 0.35 m behind it (see blender/trails.py).
    hub=P(at[0],at[2],at[1]-.35)
    g=Part('Harvest_Capstan',folder='02 · 听风台')
    trestles(g,hub)
    wind_sails(hub)
    g=Part('Harvest_Windstairs',folder='02 · 听风台')
    for i in (4,5,6):floorboard(g,floors[i],wide=.285,rich=True)
    g=Part('Harvest_Windrails',folder='02 · 听风台')
    for z in [-7.106,-5.21]:
        for a,b,h,t in [(28.678,32.406,.198,1.55),(37.69,42.178,1.55,.193)]:
            guard(g,P(a,h,z),P(b,t,z),1 if z< -6 else 2)
    guard(g,P(32.54,1.55,-7.76),P(37.559,1.55,-7.76),1,4,.81)
    for a,b in [(32.584,33.655),(36.495,37.508)]:
        guard(g,P(a,1.55,-4.803),P(b,1.55,-4.803),2)
    for x,s in [(32.55,1),(37.55,-1)]:
        p=P(x,1.55,-7.7)
        post(g,p,2.22,.094,WALNUT,GRANITE)
        g.plank(p+Y*2.131+Z*.127,(.096,.093,.837),'Teak',CEDAR)
        g.beam(p+Y*1.793,p+Y*2.12+Z*.318,.061,.048,'Lacquer',JADE)
        hanging(g,p+Y*2.11+Z*.39,.37,.964,'ffc662',True)
        finial(g,p+Y*2.21,.94)
        # A small bronze chime and paper tail.
        end=p+Y*2.194-Z*.18+X*s*.107
        g.rod(end,end-Y*.467,.009,'Bronze',WALNUT,5)
        g.lathe(end-Y*.584,[(0,.081),(.044,.069),(.093,.057),(.119,.027)],'Bronze',BRASS,8)
        g.plank(end-Y*.76,(.067,.33,.016),'Silk',CINNABAR if s>0 else JADE)
    basket(g,P(37.27,1.55,-7.193),.237,.41,'c49a68',True)
    jar(g,P(32.754,1.55,-7.516),.149,.327,JADE)

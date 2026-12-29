"""Smaller ornaments shared by public buildings. All sections are editable mesh."""
from timber import *
from belvedere import cap
from neighbours import balustrade,door,awning

def disk(g,c,r,hue,mat='Bronze',n=12,axis=Z):
    g.rod(c-axis*.013,c+axis*.014,r,mat,hue,n)

def coin(g,c,r,hue=GOLD,style=0):
    # Pierced roundels, rosette or miniature plum blossom.
    for i in range(12):
        p,q=tau*i/12,tau*(i+1)/12
        g.beam(c+r*(X*cos(p)+Y*sin(p)),c+r*(X*cos(q)+Y*sin(q)),r*.118,.034,'Bronze',hue,Z)
    for i in range(4+style):
        a=(i+.14*style)*tau/(4+style)
        e=X*cos(a)+Y*sin(a)
        g.rod(c+e*r*.241,c+e*r*.668,r*.086,'Bronze',hue,5,r*.143)
    disk(g,c,r*.179,hue)

def plaque(g,c,w,h,wood=DEEP,trim=BRASS,signs=True,side=1):
    g.plank(c,(w,h,.114),'Teak',wood)
    g.plank(c+Z*.064*side,(w-.125,h-.102,.032),'Lacquer',vary(wood,.783))
    for d in [-1,1]:
        g.plank(c+Y*d*(h*.5-.036)+Z*.057*side,(w+.046,.057,.087),'Bronze',trim)
        g.plank(c+X*d*(w*.5-.032)+Z*.057*side,(.066,h,.087),'Bronze',trim)
        for t in [-1,1]:
            g.plank(c+P(d*(w*.5-.082),t*(h*.5-.083),.096*side),(.12,.112,.032),'Lacquer',wood)
            disk(g,c+P(d*(w*.5-.084),t*(h*.5-.081),.114*side),.024,trim,n=6)
        if signs:
            g.beam(c+X*d*(w*.5+.106),c+X*d*(w*.5-.009),.176,.153,'Teak',CEDAR)
            g.plank(c+X*d*(w*.5+.131),(.111,.281,.179),'Bronze',BRASS)
def cloth(g,o,w,h,d,color,edging=GOLD,n=5,emblem=False):
    # Looped linen shades hang below the canopies. The scalloped lower edge
    # drops between cords, exposing the entrance at its exact x coordinate.
    for i in range(n):
        c=o+X*w*((i+.5)/n-.5)
        wide=w/n-.008
        tone=vary(color,.931+.163*g.rng.random())
        def q(u,v):return c+P((u-.5)*wide,-h*v-(.115*sin(u*pi)+.042)*v,d*v+.048*cos(tau*u+.32)+.038*sin(v*pi))
        for j in range(6):
            a,b=j/6,(j+1)/6
            for t,v,col in [(0,.849,tone),(.849,.912,edging),(.912,1.,tone)]:
                g.face([q(a,t),q(b,t),q(b,v),q(a,v)],'Silk',col,Z)
        if emblem and i%2==0:coin(g,c-Y*h*.46+Z*(d*.48+.06),min(h*.246,wide*.177),CREAM,i%3)
        for s in [-1,1]:
            g.plank(c+P(s*wide*.38,.027,0),(.059,.15,.07),'Woven',edging)
    g.plank(o+Y*.088,(w+.113,.057,.086),'Teak',WALNUT)

def bloom_box(g,p,w=1.,hue='d86144',thick=12):
    g.plank(p-Y*.063,(w,.194,.226),'Teak',CEDAR)
    for s in [-1,1]:
        g.plank(p+X*w*.42*s-Y*.123,(.067,.286,.279),'Lacquer',DEEP)
        g.plank(p+Y*.037+Z*s*.105,(w+.06,.041,.039),'Lacquer',GOLD)
    for i in range(thick):
        q=p+P(g.rng.uniform(-.46,.46)*w,.037,g.rng.uniform(-.092,.087))
        u=ring(g.rng.random()*tau)
        tip=q+u*.132+Y*g.rng.uniform(.12,.337)
        g.face([q-u*.033,q-Y*.011+X*.082,tip,q-X*.094+Y*.126],'Silk',
            g.rng.choice(['476846','79a44c','739a52','90ae54']),Z)
        if i%2==1:g.rod(tip-Y*.041,tip+Y*.044,.067,'Silk',hue if i%5 else 'f8d17a',5,.037)

def trough(g,p,w=.821):
    g.plank(p+Y*.228,(w,.412,.442),'Ashlar',GRANITE)
    g.plank(p+Y*.438,(w+.152,.06,.502),'Fieldstone',MORTAR)
    g.plank(p+Y*.473,(w-.026,.017,.383),'Porcelain',JADE)
    for i in range(9):
        q=p+P(w*g.rng.uniform(-.437,.479),.46,g.rng.uniform(-.077,.117))
        tip=q+ring(i)*.117+Y*g.rng.uniform(.114,.368)
        g.face([q-X*.031,tip,q+X*.057,q+Y*.143],'Silk','92ac5b',Z)

def screen(g,c,w,h,style,tone=CEDAR,glass=CREAM):
    window(g,c,w,h,style,tone,glass)
    if style==2:
        r=min(w,h)*.428
        for s in [-1,1]:
            for t in [-1,1]:
                q=c+P(s*w*.404,t*h*.381,0)
                g.beam(q-X*s*.132,q,.031,.049,'Lacquer',BRASS)
                g.beam(q-Y*t*.112,q,.031,.049,'Lacquer',BRASS)
    elif style==1:
        for t in [-1,1]:
            g.plank(c+X*t*(w*.5+.143)+Z*.072,(.183,h+.112,.061),'Lacquer',tone,basis(-t*.41))
    elif style==0:
        disk(g,c+Z*.047,.047,GOLD)

def register(g,o,w,h,d,tone,metal=False):
    # Solid waist-high cupboard with banks of drawers.
    g.plank(o+Y*h*.5,(w,h,d),'Lacquer',DEEP)
    cols=max(2,round(w/.304));rows=max(2,round(h/.206))
    for i in range(cols):
        for j in range(rows):
            c=o+P(w*((i+.5)/cols-.5),h*(j+.5)/rows,d*.5)
            g.plank(c,(w/cols-.021,h/rows-.012,.043),'Teak',vary(tone,g.rng.uniform(.796,1.23)))
            if metal or (i+j)%2:disk(g,c+Z*.038,.024,GOLD,n=6)
    g.plank(o+Y*h,(w+.09,.076,d+.092),'Teak',OAK)

def paper_scrolls(g,c,n):
    for j in range(n):
        rise=g.rng.uniform(.149,.319)
        q=c+P((j-(n-1)/2)*.118,0,g.rng.uniform(-.066,.052))
        g.rod(q,q+Y*rise,.056,'Paper',LIME,7)
        g.rod(q+Y*(rise*.371),q+Y*(rise*.561),.06,'Silk',CINNABAR if j%3==1 else JADE,7)
        g.rod(q+Y*rise,q+Y*(rise+.011),.027,'Cut',WALNUT,7)

def stacks(g,p,n=5,paper=False):
    for j in range(n):
        ang=.051*sin(j*2.61)
        axes=basis(ang)
        q=p+P(.024*cos(3*j),j*.076+.035,.016*sin(3*j))
        tone=g.rng.choice([JADE,SLATE,'a34b4a','98654f','566493','d69443'])
        g.plank(q,(.454,.074,.326),'Paper' if paper else 'Silk',tone,axes)
        g.plank(q+P(-sin(ang)*.161,0,cos(ang)*.161),(.395,.046,.019),'Paper' if paper else 'Silk',LIME if paper else BRASS,axes)

def corner_brace(g,p,side=1,hue=JADE,scale=1.):
    g.beam(p+Y*.19*scale,p+X*.49*side*scale+Y*.606*scale,.126*scale,.117*scale,'Teak',CEDAR)
    g.beam(p+Y*.346*scale,p+X*.39*side*scale+Y*.687*scale,.083*scale,.142*scale,'Lacquer',hue)
    g.plank(p+P(side*.173,.612,.016)*scale,(.603*scale,.121*scale,.197*scale),'Lacquer',hue)
    disk(g,p+P(.04*side,.593,.101)*scale,.046*scale,GOLD)

"""When the foreground eaves are lifted, each shop has its own furnished bay.
These models are only drawn during the camera cutaway. No extra walkable rooms.
"""
from towncraft import *

def table(g,o,w,h,d,tone=OAK):
    for i in [-1,1]:
        for j in [-1,1]:
            g.plank(o+P(i*(w*.5-.097),h*.5,j*(d*.5-.081)),(.079,h,.079),'Teak',WALNUT)
        g.plank(o+P(0,h-.162,i*(d*.5-.082)),(w-.061,.114,.058),'Teak',CEDAR)
    g.plank(o+Y*(h-.047),(w,.094,d),'Teak',tone,fade=.14)
    g.plank(o+Y*(h-.101),(w+.014,.03,d+.014),'Lacquer',WALNUT)
    return o+Y*h

def seat(g,c,accent):
    g.rod(c,c+Y*.347,.207,'Teak',WALNUT,8,.219)
    g.rod(c+Y*.316,c+Y*.386,.271,'Teak',OAK,8,.246)
    g.rod(c+Y*.386,c+Y*.429,.197,'Silk',accent,8,.19)

def rug(g,p,w,d,accent):
    g.plank(p+Y*.009,(w,.018,d),'Woven',accent)
    g.plank(p+Y*.018,(w-.081,.013,d-.081),'Woven',FLAX)
    g.plank(p+Y*.029,(w-.203,.012,d-.209),'Silk',vary(accent,.941))
    for s in [-1,1]:
        for t in [-1,1]:
            a=p+P(s*(w*.5-.194),.038,t*(d*.5-.193))
            g.plank(a,(.168,.009,.168),'Woven',BRASS,basis(pi/4))
            g.plank(a+Y*.008,(.077,.01,.077),'Woven',accent)

def tray(g,p):
    g.rod(p,p+Y*.042,.312,'Lacquer',DEEP,10,.339)
    jar(g,p+P(.088,.041,-.061),.117,.181,'598d8b')
    for x,z in [(-.193,-.047),(-.08,.158),(.141,.149)]:
        a=p+P(x,.043,z)
        g.rod(a,a+Y*.076,.051,'Porcelain','ddd5be',8,.079)
        g.rod(a+Y*.077,a+Y*.081,.064,'Lacquer','9a663a',8)

def counters(key,w,origin,job,accent):
    g=Part('Inside_'+key,origin,folder='05 · 临街内堂')
    # The shell has a 27.75 cm raised sill. Fit individual boards above it.
    for i in range(17):
        plank=P(0,.397,-2.68+i*.301)
        g.plank(plank,(w-.116,.026,.295),'Teak',vary('b77847',g.rng.uniform(.773,1.183)),fade=.086)
    floor=.411
    # Interior-facing skirting and edges remain when the roof is out of shot.
    for side in [-1,1]:
        g.plank(P(0,.654,-.241+side*2.563),(w,.058,.162),'Teak',OAK)
        g.plank(P(side*(w*.5-.043),.654,-.241),(.163,.058,5.212),'Teak',OAK)
    storage=job in ['basket','metal','cargo','pots','fish']
    scholar=job in ['books','scrolls','medicine','fabric','jewels','merchants']
    h=P(0,floor,-1.97)
    span=min(3.88,w*.554)
    if storage:
        for j in range(4):
            q=h+X*((j-1.5)*.906)
            g.plank(q+Y*.309,(.824,.626,.771),'Teak',vary(CEDAR,1.14))
            for s in [-1,1]:
                g.plank(q+P(s*.292,.31,0),(.081,.669,.821),'Woven',FLAX)
    else:
        register(g,h,span,.652,.727,accent,scholar)
        for j in range(3):
            pos=h+P((j-1)*span*.345,.697,0)
            if scholar and j%2==0:stacks(g,pos,3+j,job!='fabric')
            elif j==0:paper_scrolls(g,pos,4)
            else:
                g.plank(pos+Y*.043,(.454,.073,.326),'Paper',CREAM,basis(.034*j))
                jar(g,pos+P(0,.082,0),.157,.279 if j==1 else .34,JADE)
    origin=P(0,floor,.526)
    if not storage:rug(g,origin,min(3.583,w*.714),2.44,accent)
    span=.901 if storage else .623
    if not storage:origin+=Y*.036
    if scholar or storage:
        board=table(g,origin,2.156,span,.893)
        seat(g,origin-Z*.842,accent)
        if scholar:
            paper_scrolls(g,board+X*.643,4)
            stacks(g,board-X*.658,3,job!='fabric')
            g.plank(board+Y*.019,(.604,.031,.494),'Paper',LIME,basis(.11))
        else:
            for j in range(3):
                jar(g,board+X*((j-1)*.623),.174,.246,[JADE,'c29570',GRANITE][j])
    else:
        board=table(g,origin,1.628,span,1.078)
        tray(g,board)
        for s in [-1,1]:
            seat(g,origin+Z*.878*s,accent)
            seat(g,origin+X*1.193*s,accent)
    if w>5.59:
        for side in [-1,1]:
            p=P(side*(w*.5-.589),floor,-.73)
            jar(g,p,.329,.687,'6a948d' if side==1 else 'b87656')
            basket(g,p+Z*.861,.316,.43,FLAX,True)

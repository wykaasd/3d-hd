from pathlib import Path
exec(compile(Path(__file__).with_name("shop_parts.py").read_text(encoding="utf-8"),"shop_parts.py","exec"))
shell("Inn")
for left in [-4.25,-1.49,1.49,4.25]:
    window(left,3.998,-3.848,2.47,1.64)
box(-1.81,3.26,-3.08,8.64,.214,2.14,cedar)
for high in [3.18,3.38,4.04]:
    box(-1.81,high,-2.036,8.68,.104,.164,brass if high==3.38 else walnut)
for index in range(26):
    left=-6.015+index*.344
    box(left,3.714,-2.029,.051,.65,.057,lace)
    if index%5==0:
        post(left,3.37,-2.03,.774,.068,bronze)
        post(left,4.14,-2.03,.101,.097,brass)
for left in [-5.85,-1.8,2.37]:
    column(left,-2.26,3.28)
    for side in [-1,1]:
        rope(left,2.461,-2.24,(left+.68*side,3.172,-2.24),cedar,.089)
swags(-5.84,-1.8,3.32,-1.89,sea)
swags(-1.8,2.38,3.32,-1.89,sea)
for index in range(3):
    across=-5.82+index*4.11
    lantern(across+.18,2.61,-1.765,.764)
for left in [-4.1,-.63,1.47]:
    for level in [.11,.994,1.864,2.73]:
        box(left,level,-3.667,2.09,.102,.75,cedar)
        if level<2.7:
            for slot in range(-1,2):
                jar(left+slot*.647,level+.051,-3.623,random.uniform(.756,.91))
frame(-.13,3.56,-1.732,3.156,1.016,teal)
for left in [-1.92,1.683]:
    lantern(left,3.628,-1.61,.68)
section="InnStairs"
for step in range(13):
    high=(step+1)*.255
    depth=-.04-.30*step
    box(4.49,high/2,depth,2.107,high,.301,lace)
    box(4.49,high+.003,depth,2.22,.049,.337,bronze)
    box(4.49,high+.034,depth,1.128,.025,.305,wine)
    for side in [-1,1]:
        box(4.49+.475*side,high+.052,depth,.028,.013,.30,gold)
        if step%2==0: post(4.49+side*1.063,high,depth,.757,.06,walnut)
for across in [3.427,5.553]:
    rope(across,.953,.045,(across,4.095,-3.68),walnut,.088)
    column(across,.11,1.06)
    post(across,1.06,.11,.139,.133,brass)
section="InnFloor"
runner(.26,.594,2.69,6.11,wine)
box(-2.305,.53,-1.53,5.073,1.061,1.033,walnut)
for index in range(5):
    frame(-4.264+.98*index,.537,-1.009,.928,.754,green if index%2 else lace)
for high,tint in [(1.035,bronze),(1.139,lace),(1.207,brass)]:
    box(-2.305,high,-1.509,5.287,.079,1.218,tint)
books(-1.02,1.254,-1.3,3)
for left in [-4.42,-3.96,-3.56]: pot(left,1.25,-1.47,.601,random.choice(ceramics))
box(-2.04,1.256,-1.33,.966,.039,.64,ivory)
for index in range(11): box(-2.417+.076*index,1.28,-1.33,.019,.013,.484,ink)
for left in [-5.25,2.66]:
    jar(left,.015,-1.62,1.49)
    jar(left+.279,.015,-.81,1.)
for left,depth in [(-3.72,1.71),(3.88,2.47)]: dinner(left,depth)
plant(-5.37,-.12,1.)
box(-2.82,.23,-2.692,2.59,.46,1.21,lace)
for index in range(5):
    box(-2.82,.464,-3.18+.236*index,2.59,.02,.231,cedar)
for left in [-4.264,-3.284,-2.304,-1.324,-.344]:
    for side in [-1,1]:
        box(left+side*.081,.537,-.863,.048,.177,.026,brass)
for left in [-4.16,-1.379,1.284]:
    for level in [.89,1.75,2.62]:
        box(left,level,-3.301,1.914,.034,.028,brass)

def writing(left,depth):
    table(left,depth,3.51,1.26)
    books(left+1.03,1.,depth,5)
    candle(left-1.27,1.,depth-.196)
    box(left,1.016,depth,1.29,.03,.776,ivory)
    for side in [-1,1]:
        rope(left+.645*side,1.06,depth-.445,(left+.645*side,1.06,depth+.445),gold,.053)
    for index in range(42):
        box(left-.45+(index//6)*.14,1.04,depth-.293+(index%6)*.106,random.uniform(.02,.09),.009,.053,ink)
    post(left,0,depth+1.17,.49,.165,cedar)
    post(left,.49,depth+1.17,.125,.439,jade)

shell("Suite")
moon(1.46)
window(-3.23,2.59,-3.942,4.86,2.684)
window(4.43,2.59,-3.942,2.21,2.684)
lantern(-.33,3.07,-2.29,.794)
lantern(3.16,3.07,-2.29,.794)
section="SuiteFloor"
runner(-1.17,.938,5.82,3.15,jade)
for high,width,span,tint in [(.33,4.72,2.77,walnut),(.614,4.79,2.82,brass),(.694,4.41,2.68,ivory),(.794,3.07,2.43,wine),(.881,.92,2.41,silk)]:
    box(-3.06 if high<.75 else (-2.46 if high<.85 else -3.41),high,-2.118,width,.513 if high==.33 else .102,span,tint)
for across in [-5.377,-.742]:
    for depth in [-3.49,-.76]:
        column(across,depth,3.53)
    for level in [1.18,3.37]:
        box(across,level,-2.11,.156,.171,2.77,cedar)
    for step in range(15):
        fraction=step/14
        width=.4+.68*abs(fraction-.345)*1.98
        shift=1 if across< -2 else -1
        for pleat in range(8):
            box(across+shift*width*(pleat+.5)/8,.712+fraction*2.67,-.579+.057*(pleat%2),width/8+.012,.2,.082,(gold if step==5 else (wine if pleat%2 else silk)))
box(-3.067,3.539,-2.116,5.06,.241,3.146,walnut)
box(-3.067,3.539,-.52,5.01,.066,.045,brass)
box(-3.067,3.673,-2.116,4.91,.042,2.956,bronze)
box(-3.067,3.702,-2.116,4.78,.035,2.816,lace)
for index in range(17):
    box(-5.347+index*.285,3.735,-2.116,.044,.051,2.76,gold if index%4==0 else cedar)
for index in range(5):
    box(-3.067,3.759,-3.438+index*.66,4.75,.054,.058,bronze)
for offset in range(-2,3):
    frame(-3.067+offset*.951,3.511,-.458,.916,.203,sea)
swags(-5.49,-.64,3.462,-.42,silk)
for depth in [-1.629,-2.583]:
    box(-4.721,.899,depth,.549,.243,.818,paper)
writing(2.92,-2.39)
plant(5.36,-2.66,1.53)
table(-4.79,1.59,1.31,1.32)
pot(-4.73,1.,1.54,.624,jade)
candle(-5.12,1.,1.842)
dinner(3.59,2.149,True)

shell("Tea")
moon(0)
for side in [-1,1]:
    window(3.78*side,2.58,-3.946,3.77,2.89)
    swags(3.774*side-2.08,3.774*side+2.08,4.424,-3.22,green)
    lantern(1.91*side,3.231,-3.081,.84)
    frame(2.66*side,2.466,-3.39,.792,2.919,jade)
section="TeaFloor"
runner(0,.71,2.66,5.74,green)
box(.06,.238,-2.814,1.92,.476,1.084,lace)
table(0,-1.731,5.59,1.24)
box(0,.493,-1.71,5.38,.962,1.069,walnut)
for index in range(-2,3):
    frame(index*1.027,.49,-1.17,.985,.789,jade)
for across in [-1.99,-1.03,1.91]:
    herbs(across,1.,-1.731,["7ca250","d3c464","537536"])
pot(.71,1.,-1.731,.757,jade)
beam(point(.71,1.32,-1.731),point(.278,1.62,-1.731),.13,jade,12,.069)
for side in [-1,1]:
    dinner(3.641*side,1.135,True)
    plant(5.19*side,-1.563,1.456)
    table(4.26*side,-2.971,2.65,1.149)
    for slot in range(4):
        pot(side*(3.383+slot*.57),1.,-2.929,.73,ceramics[slot])
    for spot in [3.38,4.86]:
        lantern(side*spot,3.39,-2.313,.651)
export_rooms("hospitality")

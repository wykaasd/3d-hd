"""Build the walk graph for both versions from the original west core and new lots."""
from pathlib import Path
import numpy as np
from PIL import Image,ImageDraw
from scipy import ndimage
import southcity
ROOT=Path(__file__).resolve().parents[2]
W,H=2816,2112
BRIDGES=[(1510,24),(1970,36),(2530,25)]

def make():
    old=Image.open(Path(__file__).with_name("qinghe_base.png")).convert('L')
    img=Image.new('L',(W,H),0)
    img.paste(old,(0,0))
    d=ImageDraw.Draw(img)
    def rect(x,z,x1,z1,n=0):d.rectangle((x,z,x1,z1),n)
    def lot(x,z,w,h):rect(x-w,z-h,x+w,z+h)
    def tree(x,z,r=15):d.ellipse((x-r,z-r,x+r,z+r),0)
    rect(1356,244,2756,658,255)
    rect(1225,341,1444,441,255)
    rect(1215,645,1380,661,255)
    rect(1224,954,2756,999,255)
    rect(1250,938,2756,965,255)
    for x,w in BRIDGES:rect(x-w,640,x+w,963,255)
    for x,_ in southcity.ROUTE:rect(x-32,956,x+32,1020,255)
    # Path clearance at hearths, dye racks, and the walls of the lecture hall.
    for x in [1582,2028,2510]:
        rect(x-32,145,x+32,262,255)
        rect(x-41,141,x+41,199,255)
        lot(x-42,229,7,8)
        lot(x+42,229,7,8)
    for row in [(1445,274,69,17),(1681,486,81,17),(1745,272,59,17),(2386,570,59,19),
                (1453,519,55,59),(1790,519,52,13),(1800,546,75,42),(2094,503,116,56),
                (1835,318,12,93),(2209,318,12,93),(2416,478,55,62),(2586,478,55,62),
                (2723,478,39,60),(2406,583,8,11),(2562,583,8,11),(2510,305,39,14),
                (2297,305,39,14),(2672,305,39,14),(1508,332,8,8),(1656,332,8,8)]:
        lot(*row)
    for x in [2360,2521,2687]:lot(x,487,24,29)
    for x,z in [(1368,297),(1504,297),(1750,331),(1818,331),(2230,251),(2450,251),(2628,258),(2750,258),
                (1809,574),(1914,574),(2290,551),(2370,551),(2088,427),(2184,427),
                (1396,576),(1641,458),(1701,448),(1953,249),(2183,238),(2350,468),(2744,402),
                (1536,607),(2154,637),(2280,437),(1935,610),(2332,334),(2720,598)]:
        lot(x,z,10,10)
    for a,b in [(1366,252),(1368,514),(1780,453),(2668,577),(1596,571),(1914,559),
                (2241,495),(1403,923),(1812,925),(2179,929),(2707,925),(1327,462)]:
        tree(a,b,16)
    for a in (1375,1640,1890,2101,2266,2390,2650):
        rect(a-10,653,a+27,673)
        rect(a-10,919,a+46,941)
    southcity.plan(d)
    # The kiln lamp meets a stair and the night-market table almost touches
    # the awning. Give the six-unit path graph a contiguous corner at each.
    rect(2561,1260,2595,1279)
    rect(1280,1828,1299,1841)
    # Reopen the waterside paving in front of the western tea room. The
    # capstan and lamp at the end of the landing sit outside this path.
    rect(33,645,181,666,255)
    # Keep the original walkable core bit-for-bit, including all landing points.
    data=np.array(img)
    before=np.asarray(old)
    data[:len(before),:before.shape[1]]|=before
    # Each grid edge in the six-unit navigation lattice traverses a solid strip.
    # Trim isolated tips left by two intersecting collision perimeters.
    comp,n=ndimage.label(data>140)
    data[comp!=comp[409,86]]=0
    # A one-pixel path behind a cart can still be thinner than a whole A*
    # step. Remove inaccessible pockets so click and keyboard agree.
    for _ in range(4):
        grid,num=ndimage.label(data[::6,::6]>140)
        if num==1:break
        for z,x in np.argwhere((grid>0)&(grid!=grid[68,16]))*6:
            data[z-3:z+4,x-3:x+4]=0
        comp,n=ndimage.label(data>140)
        data[comp!=comp[409,86]]=0
    assert num==1
    assert not np.any((before>140)&(data[:1056,:1280]<140))
    for x,z in southcity.ACTORS+southcity.SIGHTS+southcity.ROUTE:
        assert data[z,x]>140,(x,z)
    assert ndimage.label(data>140)[1]==1
    print('walkable',np.count_nonzero(before),'->',np.count_nonzero(data),
          'components',1,'factor',round(np.count_nonzero(data)/np.count_nonzero(before),3))
    Image.fromarray(data).save(ROOT/'pixel'/'town_walk.png')
if __name__=='__main__':make()

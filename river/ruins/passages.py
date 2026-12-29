"""Luoxia shoreline walkways. Shared plan for both visual modes.
All coordinates are model units. Every stair rises toward negative Z.
"""
from math import hypot,sin,cos,atan2,pi
import numpy as np
from PIL import Image,ImageDraw

# Numbers are the safe widths. The decorated deck extends beyond both edges.
paths={
    'west': ([(129,378),(111,349),(109,309),(146,283),(206,264),(194,232),(156,216)],29),
    'lake': ([(532,376),(573,376),(631,393),(693,438),(749,451),(837,432),
              (883,432),(948,447),(1002,468),(1081,466)],35),
    'high': ([(875,431),(916,390),(911,350),(949,314),(986,291),(1002,246)],30),
    'south': ([(761,790),(799,752),(815,706),(783,660),(798,606)],30)
}
courts={
    'west':(156,216,55,23),
    'lake':(837,432,52,15),
    'high':(1002,246,70,24),
    'south':(798,606,50,27)
}
def walkway_grid(w=1312,h=944):
    im=Image.new("L",(w,h))
    d=ImageDraw.Draw(im)
    for key,(points,width) in paths.items():
        d.line(points,255,width)
        for x,z in points:
            r=width*.52
            d.ellipse((x-r,z-r,x+r,z+r),255)
        x,z,a,b=courts[key]
        d.rectangle((x-a,z-b,x+a,z+b),255)
    # Quantise the limbs, not existing paths. This keeps every old save valid.
    yy,xx=np.mgrid[:h,:w]
    return np.asarray(im)[np.minimum(h-1,(yy+3)//6*6),np.minimum(w-1,(xx+3)//6*6)]>0

def height(x,z,key):
    # Keep across-land elevation continuous at all four junctions.
    clamp=np.clip if isinstance(z,np.ndarray) else lambda v,a,b:max(a,min(b,v))
    if key=='west':
        return 53+clamp(350-z,0,119)*.5
    if key=='south':
        t=clamp((z-669)/140,0,1)
        return 21-13*t*t*(3-2*t)-clamp((753-z)/59,0,1)*7
    return (53-24*clamp((x-553)/117,0,1)+14*clamp((x-696)/94,0,1)
        -22*clamp((x-915)/136,0,1)*clamp((z-380)/40,0,1)
        +68*clamp((405-z)/134,0,1)*clamp((x-869)/24,0,1))

def station(points,index):
    x,z=points[index]
    u,v=points[max(0,index-1)]
    q,r=points[min(index+1,len(points)-1)]
    dx,dz=q-u,r-v
    l=hypot(dx,dz)
    return -dz/l,dx/l

def sample(path,j,t,r):
    p=path[j];q=path[j+1]
    a=station(path,j);b=station(path,j+1)
    return tuple(p[k]+(q[k]-p[k])*t+(a[k]+(b[k]-a[k])*t)*r for k in (0,1))

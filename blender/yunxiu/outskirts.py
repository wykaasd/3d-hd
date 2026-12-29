"""Outer ridges for the rotating high camera. Leave both water connections,
the field approach and the entire active street grid open. Coordinates in m.
"""
from massifs import P, Part, pineland, plant, karst, sin, cos, smooth, COLORS

def outskirts():
    # Cut the raised southern bank into a chain of foothills. The old lip
    # stays in front of the cliffs. The highest ridge is well behind it.
    for tile in range(7):
        g=Part("Shelf_Southern"+str(tile+1),folder='08 · 烟江外岭')
        r=g.rng.uniform
        for j in range(5):
            x=70.+tile*36.85+j*7.38+r(-1.15,1.22)
            trough=1.-smooth(3.,17.,abs(x-94.))
            z=110.45+6.33*cos(x*.091)+r(-1.11,1.36)+12.21*trough
            # The quay lens can pull back to 0.81×. Leave its near strip open.
            z+=9.25*(1.-smooth(21.,47.,abs(x-182.)))
            profile=4.17*sin(x*.113)-2.63*cos(x*.376)
            width=r(9.38,15.)
            level=15.124+profile+r(.19,3.)
            y=-1.7
            pineland(g,P(x,y,z),width,width*1.144,level-y,3,0,.83,1.)
            pineland(g,P(x+2.631,y,z+7.324),width*1.49,width*1.158,level*1.95+5.17,4,1,.67,.96)
            if j%2==0:
                q=P(x-2.,7.3,z+r(23.,29.))
                high=44.942+profile*.72+9.64*cos(x*.088)+r(-4.,3.7)
                pineland(g,q,width*2.02,width*1.84,high,4,1,.536,.881)
                karst(g,q+P(1.51,8.,r(12.,23.)),width*2.32,width*2.34,
                      high+14.33+11.*sin(x*.13),g.rng.choice(COLORS),.291,.078)
    # Farm edges fold away on both sides of the narrow east-west approach.
    # Keep the view between the village and the mill open along the river.
    for s in [1,-1]:
        for i in range(4):
            g=Part('Shelf_Field'+('N' if s<0 else 'S')+str(i+1),folder='09 · 山坳')
            r=g.rng.uniform
            for k in range(5):
                x=-27.32+i*26.11+k*5.223+r(-1.,1.)
                z=(27.13+3.11*cos(.151*x)+1.27*sin(x*.46)+r(-1.,1.))*s
                delta=1.-smooth(5.,12.,abs(x-3.5))
                z+=s*(7.82*delta+(.0 if s<0 else 4.472))
                if s>0:z+=10.4*smooth(24.,51.,x)
                h=6.+2.82*sin(x*.33+s)+r(-1.28,1.69)
                if -15.<x<34.:h*=.766
                pineland(g,P(x,-1.2,z),r(6.34,8.87),r(7.17,9.41),h+1.78,3,0,.84,.96)
                step=s*(8.916+r(-1.47,4.88))
                cap=21.41+10.2*sin(x*.121)+4.71*s
                # The western notch lets a low sun through to the rooftops.
                cap*=.42+.58*smooth(-4.,33.,x)
                pineland(g,P(x+2.07,1.,z+step),r(12.1,18.11),r(16.4,23.2),cap,4,1,.79,.99)
                if k%2:
                    pineland(g,P(x-2.89,2.,z+step+s*17.8),r(21.78,29.52),r(18.,26.96),
                             (34.24+9.51*sin(x*.151+s*.79))*(.46+.54*smooth(-4.,33.,x)),3,1,.47,.915)
    # Far side of the east gate. The canal continues between the outcrops
    # to its surveyed end. Keep crowns outside the gate camera orbit.
    for j in range(3):
        g=Part('Shelf_Eastern'+str(j+1),folder='09 · 山坳')
        r=g.rng.uniform
        for i in range(9):
            z=-69.+(j*9+i)*7.128+r(-1.13,.73)
            river=1.-smooth(6.,18.,abs(z-45.))
            if river>.91:continue
            x=306.88+r(-2.67,4.01)+sin(z*.164)*3.
            h=19.923+7.*cos(z*.151)+r(-2.692,5.446)
            w=r(11.06,16.)
            pineland(g,P(x,-2.,z),w,w*1.06,h+8.2,3,1,.72,.96)
            if river<.07:
                pineland(g,P(x-12.,-1.24,z),w*1.11,w*.961,h*.943+3.,3,1,.646,.876)
            if i%2==0:
                q=P(x+17.47,4.,z+1.037)
                pineland(g,q,w*2.14,w*1.757,h*1.837+8.4,4,1,.739,.9)
                top=karst(g,q+P(24.8,1.5,-8.),w*2.74,w*3.,h*1.99+19.14,g.rng.choice(COLORS),.242,.131)
                plant(g,top-P(0,.67,0),r(5.95,9.5))
    # A far saddle closes the reverse view through the village.
    g=Part('Shelf_OldPass',folder='09 · 山坳')
    r=g.rng.uniform
    for j in range(10):
        z=-49.66+j*10.97
        high=9.02+3.67*cos(z*.13)
        x=-42.14+r(-1.27,2.271)
        pineland(g,P(x,-2.3,z),r(13.14,23.03),r(14.67,21.61),high,4,1,.81,.97)
        pineland(g,P(x-17.46,-2.01,z),r(17.87,32.),r(21.,29.),high*1.14+9.6,4,1,.476,.9)

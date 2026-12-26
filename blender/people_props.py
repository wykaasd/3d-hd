"""Wearable equipment for the Qingxi cast, in Tangmen rest-pose centimetres.

Only the hero's four switchable props require separate mesh names. Residents'
accessories stay with their clothing so that hands are free for daily actions.
"""

from math import cos, pi, sin, tau


RATTAN = 'CB8745'
WOOD = '86452E'
CORD = 'AD3328'
BRONZE = 'C98C45'
CREAM = 'FFE1A2'
INK = '242538'
BLUE = '386CAF'


def _leaf(t, base, dx, dy, rise, width, color):
    x, y, z = base
    # An arched, folded leaf, with a central ridge and lighter veins.
    length = max(.1, (dx * dx + dy * dy) ** .5)
    def point(u, v):
        w = (u * 2 - 1) * width * (.025 + sin(pi * v) ** .8)
        return (x + dx * v - dy * w / length, y + dy * v + dx * w / length,
                z + rise * v + sin(v * pi) * (width + 1.3) - abs(w) * .42)
    t.g.patch(point, 2, 4, lambda p, i, j: t.fade(color, 'FBEF90', .26 if j == 1 else .02))


def _basket(t):
    t.part('Pack', 'chest')
    g = t.g
    # Open basket, woven over twelve standing ribs. The offset between each
    # pair of courses reverses every other row, including at the back seam.
    def wall(a, z, outward=0):
        v = (z - 75) / 44
        return (sin(a) * (13.5 + 4.5*v + outward),
                26 - cos(a) * (9.4 + 3.6*v + outward), z)
    def ring(z, r, c):
        g.tube([wall(tau * j / 24, z) for j in range(24)], r, c, n=6, closed=True)

    g.lathe([(74, 13, 9, 0, 26), (75, 13.4, 9.3, 0, 26),
             (118.8, 17.8, 12.8, 0, 26), (119.4, 16.9, 11.9, 0, 26),
             (110, 15.9, 11.2, 0, 26)], '764129', n=24)
    for k in range(12):
        a = tau * k / 12
        g.tube([wall(a, z, .41) for z in (75, 119)], .69, '9D5731', n=6)
    for k in range(12):
        z = 76 + k * 3.53
        rows = [[wall(j * tau / 24, h, .5 + .87*cos(pi*j/2 + k*pi))
                 for j in range(24)] for h in (z, z + 3.2)]
        g.grid(rows, lambda p, i, j: t.fade('B67139', 'F2BF71', .18 + .37*i + .15*(k % 2)), caps=False)
    for z, r, c in [(75, 1.46, '734029'), (76.9, .68, 'EDB862'),
                    (85.2, .72, '8D4324'), (112.8, .9, WOOD),
                    (117, .83, 'E3A25D'), (119, 1.65, '8E4927'), (120, .91, 'ECC37C')]:
        ring(z, r, c)
    for s in (-1, 1):
        # The straps run down the front of the overcoat, under the arms,
        # and back to the bottom hoop. Width is along the shoulder.
        path = [(11, 17, 114), (14.4, 9, 119), (14.8, .7, 122.6),
                (15.2, -7, 120), (14.2, -11.8, 113), (13.1, -13.7, 104),
                (13.5, -11.7, 96), (16, -5.8, 90), (18.5, 6.5, 86),
                (13.4, 20.5, 84)]
        strap = [(s*x, y, z) for x, y, z in path]
        g.tube(strap, .97, '633729', n=8, steps=2, normal=(1, 0, 0), flat=2.1)
        g.tube([(s*x, y-.78, z+.3) for x,y,z in path[2:7]], .32, RATTAN, n=6, steps=2)
        g.tube([(s*13.3+d, -14.35, 104) for d in (-2.5, 2.5)], .83, BRONZE, t.BRASS, 7)
        for a in (s*.78, s*2.12):
            for da in (-.049, .049):
                g.tube([wall(a+da, 116, 1), wall(a+da, 119, 1.75),
                        wall(a+da, 121, .4), wall(a+da, 119, -1.63)], .42, CREAM, n=5)
    for k in range(14):
        a = tau * k / 14
        x, y = sin(a), cos(a)
        _leaf(t, (x*4, 26+y*3, 110), x*(13 + k%4), y*(9+k%3),
              12 + 3*(k%5), 2.7 + .3*(k%4), ('63863F','466D45','88A94D')[k%3])
    for k in range(3):
        x = -3.4 - 2.4*k
        g.tube([(0, 26, 111), (x, 30, 128-k*2)], .42, '809949', n=5)
        g.orb((x, 30, 128-k*2), (1.44, 1.36, 2.8), 'AE524E', n=7, l=4)

    # A separate piece of blue cloth folded over the right rear rim. The
    # sloping edge and two pale stitches are visible in the farewell shot.
    t.part('Fold', 'chest')
    profile = [(113, -1.8), (118, -2.2), (121.5, -.9), (121.7, 1.4),
               (119.8, 2.4), (115.3, 2.84), (110.1, 3.73), (105.6, 3.85)]
    def cloth(u, i, extra=0):
        angle = -2.08 - (u-.5) * (.91+.018*i)
        z, d = profile[i]
        z += ((u-.5)*4 + sin(2*pi*u)*1.3) * (i/7)**3
        return wall(angle, z, d + extra + .48*sin(5*pi*u + .17*i))
    t.g.grid([[cloth(j/12, i) for j in range(13)] for i in range(8)],
             lambda p, i, j: t.fade(BLUE, '92CAE6', .21+.19*sin(j*1.33)), loop=False)
    for i, c in ((6, '8AC9E7'), (7, '264676')):
        t.g.tube([cloth(j/12, i, .12) for j in range(13)], .36, c, n=5)
    for i in (3, 8):
        t.g.tube([cloth(j/12, 6, .58) for j in (i, i+1)], .36, 'FFF0D6', n=5)


def _sword(t, steel, simple=False):
    """Scabbard and wrapped grip hung from the left hip, clear of the pack."""
    g = t.g
    def p(d, h=0, x=0):
        return 19.5 + .145*d + x, -13.5 + .86*d + .49*h, 85 - .49*d + .86*h
    def band(lo, hi, r, c, m=t.SILK):
        g.tube([p(lo), p(hi)], r, c, m, 8, normal=(0, .49, .86), flat=1.52)
    edge = '88D8DD' if steel else 'EFB46B'
    # Two suspension loops connect the weapon to the belt.
    for d, y in ((5, -7), (16, 3)):
        g.tube([(15*t.bulk, y, 87), p(d, 2.6), p(d, 0)], 1.13, WOOD, n=6)
    g.tube([p(0), p(4), p(67), p(73), p(75)], [2.32, 2.4, 1.98, 1.5, .35],
           '244058' if steel else '9E512D', n=8, normal=(0, .49, .86), flat=1.52)
    g.tube([p(1, 3.4), p(68, 2.91), p(74, .65)], .41, edge, n=5)
    for lo, r in ((.7, 2.55), (15, 2.51), (66, 2.12)):
        band(lo, lo+2, r, BRONZE, t.BRASS)
    g.tube([p(-1, -9), p(-2, -5), p(-1.4), p(-.4, 5), p(-1.5, 9)],
           [.84, 1.69, 2.75, 1.69, .84], 'DEAC5F' if steel else WOOD, t.BRASS, 8)
    band(-20, -1, 1.53, INK if steel else '87452F')
    for i in range(5):
        band(-18+i*3, -16.8+i*3, 1.64, edge)
    g.orb(p(-20), (2.63, 2.73, 2.65), BRONZE, t.BRASS, 8, 5)
    if not simple:
        g.orb(p(-1.4, 0, 2.28), (.93, 1.64, 1.64), edge, t.ENAMEL, 8, 5)
        x, y, z = p(-20)
        g.tube([p(-20), (x+1, y-1, z-5), (x+2.5, y, z-9)], .37, CORD, n=6)
        t.tassel(x+2.5, y, z-9, 12.1, 1.87, CORD if steel else 'BF522E')


def _cargo(t, name, job):
    """Lacquer book boxes, trade bundles and creels share a harness."""
    t.part('Carry', 'chest')
    g = t.g
    back = {1: 18, 3: 16}.get(t.who, 13)
    for side in (-1, 1):
        path = [(12, back+4, 109), (15, 8, 119), (15, 0, 123),
                (14, -10, 118), (13, -14, 109), (14, -12, 98),
                (18, -4, 94), (18, 7, 89), (13, back+3, 87)]
        g.tube([(side*x*t.bulk, y*t.bulk, z) for x,y,z in path], 1.17,
               WOOD, n=6, normal=(1,0,0), flat=1.7)
    y = back + 6.5
    if job == '渔人':
        g.lathe([(79, 10, 6, 0, y), (82, 14, 9, 0, y), (95, 15, 9.5, 0, y),
                 (102, 10, 7, 0, y), (106, 9, 6, 0, y), (109, 11, 7, 0, y)],
                RATTAN, n=12, pleat=.055, waves=6)
        for z, w, d in ((82,14,9), (92,15,9.5), (104,10,6.5), (108,11,7)):
            g.lathe([(z, w+.6, d+.6, 0, y), (z+1.65, w+.6, d+.6, 0, y)], WOOD, n=12)
        g.lathe([(109, 9, 5.8, 0, y), (109.4, 9, 5.8, 0, y)], INK, n=12)
        # Two crossed bamboo rods and a bright float.
        for s in (-1, 1):
            g.tube([(s*7, y, 106), (s*19, y+5, 124)], [.92, .54], CREAM, n=5)
        g.orb((16, y+4, 119.5), (1.6, 1.6, 3.5), CORD, n=6, l=4)
        return
    books = job in ('学子','信使')
    color = '355971' if books else ('A05635' if name == '挑夫石大' else '9C7341')
    width = 13 if books else 18
    top = 109 if books else 113
    g.lathe([(78, width-2, 5.2, 0, y), (80, width, 7, 0, y),
             (top-1, width, 7, 0, y), (top, width-1, 6, 0, y)],
            color, n=12, ex=4.5)
    for z in (80, top-4):
        g.lathe([(h, width+.7, 7.46, 0, y) for h in (z,z+3)], WOOD, n=12, ex=4.5)
    for s in (-1, 1):
        x = s*width*.59
        g.tube([(x, y-4, 80), (x, y+6, 78), (x, y+7.4, 82),
                (x, y+7.4, top-1), (x, y+6, top), (x, y-5, top)],
               1.38, BRONZE if books else CREAM, n=6)
    if books:
        for i in range(2):
            x = -5+9*i
            g.tube([(x,y,top-2), (x+2*i,y,top+9+5*i)], 3.41, 'F9D99D', n=8)
            g.tube([(x+i,y,top+4),(x+1.4*i,y,top+6)], 3.56, CORD, n=8)
    else:
        g.tube([(-21,y,119), (21,y,119)], 6.6, t.under, n=10)
        for x in (-11,11):
            g.tube([(x-1,y,119), (x+1,y,119)], 6.87, CREAM, n=10)
        if job == '脚夫':
            g.tube([(-31,y+8,83), (0,y+9,97), (31,y+7,116)],
                   [1.6, 2.22, 1.6], RATTAN, n=6)


def _service_towel(t, name):
    t.part('Carry', 'chest')
    s = 1 if name == '何玉麒' else -1
    def rail(u, i):
        x,y,z = [(14,12,108), (15,7,121), (15,0,123.7), (14,-9,121),
                 (13,-15.4,112), (13,-16.4,101), (14,-16.6,93)][i]
        return (s*(x*t.bulk + (u-.5)*9), y+.48*cos(u*tau*2), z+(u-.5)*i*.44)
    t.g.grid([[rail(j/8,i) for j in range(9)] for i in range(7)], 'F2E1BC', loop=False, flip=s>0)
    for i in (5,6):
        t.g.tube([rail(j/8, i) for j in range(9)], .51, t.under, n=5)


def _basket_flowers(t, x, produce):
    g = t.g
    g.lathe([(62, 5.2, 3.7, x,-20), (74, 7.21, 4.6, x,-18)], RATTAN, n=10)
    for z in (64,70,73):
        w = (z-62)/6 + 5.75
        g.lathe([(h,w,4.55,x,-20+(z-62)/6) for h in (z,z+1)], WOOD, n=10)
    for j in range(5):
        _leaf(t, (x,-18.7,70), (j-2)*4.5, -3.75, 7+(j%2)*5, 2.37,
              ('68914F','496C40')[j%2])
    for i in range(3):
        px = x + (i-1)*4.12
        z = 75 + (i%2)*2.5
        if produce:
            g.orb((px,-20,z), (2.69,2.52,2.8), ('DB5334','F2A138')[i%2], n=7, l=4)
        else:
            for k in range(5):
                a = k*tau/5
                g.orb((px+1.72*sin(a),-22,z+1.72*cos(a)), (1.36,.87,1.44),
                      ('C6556A','FFF1C2')[i%2], n=5, l=3)
            g.orb((px,-22.7,z), (1.16,.83,1.12), 'E7B550', n=5, l=3)


def _belt_item(t, name, job):
    t.part('Tools', 'pelvis')
    g = t.g
    # Hang small tools opposite the long tails on the Tangmen sash.
    x = (-1 if t.who in (1,3) else 1) * 11.8 * t.bulk
    g.tube([(x*.82, -13*t.bulk, 85), (x, -17*t.bulk, 81),
            (x,-18.7,75), (x,-19,70)], .74, WOOD, n=6)
    if job == '医者' or name in ('林伯','柳伯','青衫客','吴七','孟行舟'):
        c = '6DB691' if job == '医者' else 'CB7B35'
        g.lathe([(56,2.4,2.4,x,-20), (59,5.77,5.77,x,-20), (64,6,6,x,-20),
                 (68,2.5,2.5,x,-20), (71,4.1,4.1,x,-20), (74,3.9,3.9,x,-20),
                 (77,1.87,1.87,x,-20)], c, t.ENAMEL, 10)
        for z,r,h in ((67,3.65,1.91), (76,2.74,1.48), (77.3,1.72,2.8)):
            g.lathe([(z,r,r,x,-20),(z+h,r,r,x,-20)], CORD if z==67 else WOOD, n=8)
        if job == '医者':
            for d in (-1,1):
                _leaf(t, (x,-21,70), 7*d, -3.2, 8, 2.3, '688F47')
    elif job in ('门人', '学子', '先生') or name == '陌生少年':
        g.lathe([(60,5,2,x,-20), (64,6,2,x,-20), (77,5.8,2,x,-18)],
                'C8984D', n=8, ex=4)
        g.lathe([(62,4,1.2,x,-21.6), (75,4.75,1.2,x,-20.4)], t.navy, n=8, ex=4)
        t.diamond(x,-23,68,3,4,CREAM,t.jade)
    elif job in ('村童','孩童') or name == '余生':
        # Four twisted paper sails, attached by a brass pin.
        g.tube([(x,-18,79), (x+1,-22,61)], .74, RATTAN, n=5)
        for k in range(4):
            a = .25 + k*pi/2
            def wing(u, v):
                b = a - u*.93 - .5*v
                return (x + (.4+7.3*v)*sin(b), -23 + 2.4*u*v, 69 + (.4+7.3*v)*cos(b))
            g.patch(wing, 2, 2, (t.accent, CREAM, t.jade, 'E7673C')[k])
        g.orb((x,-23,69), (1.51,1.24,1.51), 'F59D37', n=7, l=4)
    elif job == '农人' and name not in ('沈婶','桂婶'):
        for k in range(3):
            xx = x + (k-1)*4
            g.tube([(x,-19,76), (xx,-21,67), (xx+1,-22,58)], .63, 'B99038', n=5)
            for j in range(4):
                g.orb((xx+j*.28+(-1)**j, -22, 66-j*2.3), (1.21,1.35,2.37),
                      ('FAC558','EAA73C')[j%2], n=5, l=3, tilt=.56*(-1)**j)
        g.tube([(x,-19.55,72), (x,-19.8,75)], 2.67, CORD, n=7)
    elif name in ('卖花婆','杏娘','杜老汉','桂婶','沈婶'):
        _basket_flowers(t, x, name in ('杏娘','桂婶','沈婶'))
    elif job in ('织工','舟人'):
        for i in range(3):
            y = -19.5-i
            c = (t.accent, t.jade, CREAM)[i] if job == '织工' else (WOOD, RATTAN, 'F7CA83')[i]
            g.tube([(x+5.61*sin(a*tau/10), y, 69+(8.5-i*.4)*cos(a*tau/10))
                    for a in range(10)], 1.26, c, n=5, closed=True)
        g.tube([(x-3,-21,76), (x+3,-21,76)], 1.85, CORD, n=7)
    elif name in ('石青','谭师傅') or job == '戏班' or name == '卖伞人':
        if name in ('石青','谭师傅'):
            for i in range(3):
                xx = x + (i-1)*3.9
                g.tube([(x,-20,78),(xx,-23,63)], 1.11, RATTAN, n=6)
                g.tube([(xx,-23,64),(xx,-23,61),(xx,-23,56)], [.9,1.61,.1], INK, n=6)
        else:
            # A pleated fan with exposed wooden ribs.
            for i in range(8):
                a = (i-3.5)*.134
                g.tube([(x,-20,77), (x+19*sin(a), -22, 77-19*cos(a))],
                       [.51, 1.91], (t.accent, CREAM)[i%2], n=5)
        g.tube([(x,-20,74),(x,-21,77)], 2.26, CORD, n=7)
    elif job in ('匠人','石工'):
        c = RATTAN if name == '丁木匠' else '425366'
        g.tube([(x-4, -20, 55), (x+2, -20, 77)], 1.54, WOOD, n=7)
        g.tube([(x-6,-20,76),(x+8,-20,72)], 3.77, c, n=6)
        for j in (-1,1):
            g.tube([(x+1+j*5,-20,74-j*1.4), (x+1+j*7,-20,74-j*2.0)], 4.11, BRONZE, n=6)
    elif job == '商户' or name == '陆掌柜':
        # Pocket counting frame, with a different bead count on each rail.
        g.lathe([(63,7,1.8,x,-20), (76,7,1.8,x,-20)], WOOD, n=8, ex=6)
        for i in range(4):
            xx = x + (i-1.5)*2.81
            g.tube([(xx,-22,64), (xx,-22,75)], .36, BRONZE, n=5)
            for j in range(3):
                g.orb((xx,-22,65 + j*2.6 + 3.9*(j>=i)), (1.26,1.2,1.1), CREAM, n=5, l=3)
    else:
        g.lathe([(62,2.9,1.7,x,-20), (65,6,3,x,-20), (72,6.2,3.2,x,-19),
                 (76,3.2,2.3,x,-18), (78,4.73,3.2,x,-18)], t.under, n=10, pleat=.067, waves=5)
        g.tube([(x,-18,75), (x,-18,77)], 3.78, t.accent, n=7)
        t.diamond(x,-22.7,69,3.25,4.22,CREAM,t.jade)


def build(t, name, job):
    if name == '阿禾':
        _basket(t)
        for tag in ('Sword', 'Wood'):
            t.part(tag, 'pelvis')
            _sword(t, tag == 'Sword')
    elif name == '娘':
        return
    elif job in ('守卫','镖师') or name in ('苏师姐','值门弟子'):
        t.part('Tools', 'pelvis')
        _sword(t, True, simple=True)
    elif job in ('脚夫','信使','渔人','学子') or name in ('货郎高福','顾行商'):
        _cargo(t, name, job)
    elif job == '茶娘' or name in ('何玉麒','苗嫂'):
        _service_towel(t, name)
    elif job:
        _belt_item(t, name, job)

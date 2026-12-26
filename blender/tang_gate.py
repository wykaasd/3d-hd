"""Tangmen's double-eaved entry. All dimensions are relative to MountainGate."""
from math import sin, cos

from luoxia import (p, up, face, box, beam, turned, lantern, brass, gold, ink,
                    red, vermilion, timber, stone, pale, grey)

INDIGO = '142d39'
PINE = '18484a'
TURQUOISE = '31938a'
JADE = '65c2a3'
BRONZE = '99522b'
SUN = 'ffda82'
TILES = ('1a4350', '224e58', '264c57', '163d49')


def feather(x, y, z, angle, length, width):
    """A tapered gilt barb with a nested enamel eye, in the plane of the sign."""
    axis = p(sin(angle), cos(angle), 0)
    side = p(cos(angle), -sin(angle), 0)
    origin = p(x, y, z)
    def at(t, w, depth):
        return origin + length*t*axis + width*w*side + p(0, 0, -depth if z < -.5 else depth)
    for base, tip, half, depth, paint in [
            (0, 1, 1, 0, gold), (.14, .90, .78, .008, PINE),
            (.42, .81, .57, .016, JADE), (.49, .73, .36, .024, INDIGO)]:
        mid = .62
        face([at(base, 0, depth), at(mid, half, depth),
              at(tip, 0, depth), at(mid, -half, depth)], paint)


def wing_tips(at, out, size):
    """Upswept cast bronze blades along the corner ribs."""
    a = at
    b = a + (out*.24 + up*.11)*size
    c = b + (out*.14 + up*.36)*size
    beam(a, b, .125*size, BRONZE, 6, .089*size)
    beam(b, c, .095*size, gold, 6, .012*size)
    beam(a, b + up*.19*size - out*.15*size, .069*size, TURQUOISE, 5, .009*size)


def canopy(y, width, depth, inner_width, inner_depth, rise, curl, count):
    """Concave slopes sweep into pointed tips, with a full underside for low views."""
    def pt(side, u, t):
        w = width + (inner_width-width)*t
        d = depth + (inner_depth-depth)*t
        x, z = ((u*w, d), (w, -u*d), (-u*w, -d), (-w, u*d))[side]
        return p(x, y + rise*t**1.8 + curl*u**4*(1-t)**2, z)

    for side in range(4):
        spans = count if side % 2 == 0 else 12
        for i in range(spans):
            u, v = 2*i/spans-1, 2*(i+1)/spans-1
            a, b = pt(side, u, 0), pt(side, v, 0)
            for bottom, top, paint in [(-.22, -.168, PINE), (-.168, -.12, gold),
                                       (-.12, -.065, BRONZE), (-.065, .016, INDIGO)]:
                face([a+up*bottom, b+up*bottom, b+up*top, a+up*top], paint)
            # Simple faces for glazed tile rolls avoid thousands of hidden tube caps.
            for j in range(5):
                t, s = j/5, (j+1)/5
                a, b, c, d = pt(side, u, t), pt(side, v, t), pt(side, v, s), pt(side, u, s)
                face([a, b, c, d], TILES[(i+j//3) % len(TILES)])
                face([a-up*.22, d-up*.22, c-up*.22, b-up*.22], ink)
                if i == 0:
                    beam(a+up*.03, d+up*.03, .096, BRONZE, 6, caps=False)
                    beam(a+up*.11, d+up*.11, .033, gold, 5, caps=False)
                else:
                    low, high = (b-a).normalized()*.034, (c-d).normalized()*.034
                    face([a-low, a+up*.048, d+up*.048, d-high], '43737b')
                    face([a+up*.048, a+low, d+high, d+up*.048], '27636b')
            a = pt(side, u, 0)
            if i == 0:
                out = (a - pt(side, u, .2))
                out.z = 0.
                wing_tips(a, out.normalized(), 1.08)
            elif i % 2 == 0:
                outward = (pt(side, v, 0)-a).normalized().cross(up)
                beam(a-up*.02, a-up*.02+outward*.051, .06, brass, 6, .041)
    box(0, y+rise-.085, 0, 2*inner_width, .17, 2*inner_depth, INDIGO)


def ridge():
    beam(p(-2.36, 7.17, 0), p(2.36, 7.17, 0), .152, PINE, 8)
    beam(p(-2.41, 7.29, 0), p(2.41, 7.29, 0), .065, gold, 6)
    for s in (-1, 1):
        wing_tips(p(s*2.19, 7.22, 0), p(s, 0, 0), 1.56)
        # Three feather points echo the fan set into the lower frieze.
        for i in range(3):
            x = s*(1.39 + i*.245)
            beam(p(x, 7.28, 0), p(x+s*.17, 7.50+i*.09, 0),
                 .088, brass if i == 1 else TURQUOISE, 5, .008)
    for i in range(-3, 4):
        feather(0, 7.20, -.024*abs(i), i*.383, .797-.029*abs(i), .126)
    turned(p(0, 7.245, 0), [(0, .246, PINE), (.116, .248, brass),
            (.18, .183, gold), (.30, .118, TURQUOISE), (.35, .04, SUN)], 8)


def gate_piers():
    for side in (-1, 1):
        x = side*2.68
        # Stone plinths bridge both ranks of columns without encroaching on the road.
        for y, w, h, d, paint in [(.012, 1.62, .22, 2.53, grey),
                                 (.173, 1.54, .13, 2.44, stone),
                                 (.253, 1.59, .081, 2.49, pale),
                                 (.348, 1.46, .123, 2.36, grey)]:
            box(side*3.03, y, 0, w, h, d, paint)
        box(side*3.13, 2.11, 0, 1.13, 3.43, 1.28, timber)
        for k in (-1, 1):
            z = k*.765
            turned(p(x, 0, z), [(.408, .416, grey), (.54, .411, stone),
                   (.67, .348, pale), (.742, .323, BRONZE), (.793, .33, gold),
                   (1.08, .292, red), (3.13, .278, vermilion), (3.207, .304, brass),
                   (3.275, .307, INDIGO), (3.33, .315, gold), (3.69, .313, red),
                   (3.771, .344, PINE), (3.885, .373, brass)], 10)
            turned(p(side*3.65, 0, z), [(.41, .242, stone), (.618, .186, brass),
                   (3.46, .169, red), (3.57, .213, gold), (3.84, .215, PINE)], 8)
            # Carved screens and elongated feather inlays flank the opening.
            box(3.17*side, 2.03, k*.731, .64, 3.01, .19, brass)
            box(3.17*side, 2.03, k*.842, .544, 2.881, .054, INDIGO)
            for j in (0, 1):
                feather(3.18*side, .659+j*1.36, k*.918, 0, 1.34, .209)
            for j in range(3):
                box(3.17*side, .637+1.378*j, k*.91, .573, .053, .083, gold)
            # Dougong. The end blocks widen as the projecting arms reach the eave.
            for j, paint in enumerate((timber, PINE, red, TURQUOISE)):
                y = 3.806 + j*.209
                d = .493 + j*.277
                box(x, y, k*(.78+d*.5), .272, .163, d, paint)
                box(x, y+.082, k*(.72+d), .647+j*.205, .158, .187, paint)
                for edge in (-1, 1):
                    box(x + edge*(.271+j*.101), y+.151, k*(.72+d), .126, .079, .204, brass)
            beam(p(x, 3.47, k*.91), p(x, 4.07, k*1.73), .106, timber, 6)
            lantern(p(2.60*side, 4.024, 1.68*k), 1.066)


def crossbeam():
    for y, width, h, depth, color in [
            (3.81, 7.91, .144, 1.71, ink), (3.91, 8.13, .068, 1.86, brass),
            (4.057, 8.246, .232, 1.82, red), (4.205, 8.47, .071, 1.92, gold),
            (4.47, 8.653, .468, 1.96, PINE), (4.747, 8.81, .103, 2.11, red),
            (4.86, 8.922, .127, 2.242, BRONZE), (4.995, 8.997, .162, 2.36, ink)]:
        box(0, y, 0, width, h, depth, color)
    for j in range(-10, 11):
        box(.413*j, 4.975+.137*(j/10)**4, 0, .129, .172, 3.76, timber)
    for k in (-1, 1):
        for side in (-1, 1):
            for j in range(3):
                x = side*(2.53 + j*.67)
                beam(p(x, 4.599, k*1.044), p(x+side*.385, 4.994, 1.682*k),
                     .124, PINE, 4)
                box(x, 4.833, 1.614*k, .591, .134, .221, brass)
                box(x, 4.934, 1.614*k, .602, .073, .227, red)
            # Stagger the inlays to keep the folded barbs in front of the last arm.
            for j in range(4):
                feather(side*1.824, 4.369, (2.146+j*.009)*k,
                        side*(1.004+j*.304), 1.085+j*.143, .138)
            box(.996*side, 4.405, k*1.421, .208, .477, 1.22, timber)

    # The gilded frame surrounds a quiet charcoal field. Godot adds the calligraphy.
    for z, w, h, d, color in [(1.982, 3.924, 1.28, .203, ink),
                             (2.095, 3.835, 1.21, .054, gold),
                             (2.133, 3.742, 1.111, .036, PINE),
                             (2.157, 3.642, 1.076, .024, brass),
                             (2.172, 3.587, 1.024, .012, '231f24')]:
        box(0, 4.36, z, w, h, d, color)
    for s in (-1, 1):
        for d in (-1, 1):
            box(1.663*s, 4.36+.439*d, 2.186, .226, .043, .032, gold)
            box(1.751*s, 4.36+.367*d, 2.186, .045, .186, .032, gold)
        feather(1.64*s, 4.081, 2.188, 0, .558, .114)
    # The courtyard side carries an enamel fan rather than reversed lettering.
    box(0, 4.36, -1.989, 3.927, 1.228, .165, brass)
    box(0, 4.36, -2.091, 3.753, 1.084, .058, INDIGO)
    for j in range(-4, 5):
        feather(.101*j, 3.935, -2.212+.009*abs(j), j*.29, .89+.059*abs(j), .152)


def build_gate():
    from tang_school import complete
    gate_piers()
    crossbeam()
    canopy(5.248, 5.288, 2.036, 3.086, .917, .659, .724, 32)
    box(0, 5.89, 0, 5.956, .406, 1.792, red)
    for k in (-1, 1):
        for i in range(-5, 6):
            box(.554*i, 5.946, k*.944, .133, .308, .213, PINE)
        box(0, 6.028, k*.986, 6.052, .084, .243, gold)
    canopy(6.223, 3.902, 1.473, 2.38, .071, .942, .531, 24)
    ridge()
    complete('MountainGate', 0, 8.5)

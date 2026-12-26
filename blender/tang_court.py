"""Tang school paving. Eight peacock-feather blades form a flush bronze rotor."""
from math import cos, pi, sin
from random import Random

from tang_school import box, complete, face, p, slab, up

INK = '2a484a'
JADE = '387873'
PATINA = '52938a'
BRONZE = 'ad814d'
GILT = 'dfb568'
FIELD = 'a3aaa0'
STONE = ('b9b7a8', 'b7b5a7', 'adafa5', 'bfbcae', 'b5b6ae', 'bcbcb0')
HALF = pi / 8
EDGE = 3.4


def _band(a, b, color):
    # The two radial edges can meet at a point, e.g. the tip of a blade.
    if a[0] == a[1] and b[0] == b[1]:
        return
    poly = [a[0], b[0]]
    if b[0] != b[1]:
        poly.append(b[1])
    if a[0] != a[1]:
        poly.append(a[1])
    face(poly, color)


def _rotor():
    # All inlays share one surface, including the triangular stone spandrels.
    # Consecutive rows give the half widths of shaft, eye, rim and barbs in
    # fractions of a half-sector. Dark and light halves suggest cut metal.
    uniform = tuple(i/6 for i in range(1, 6))
    rows = [
        (.70, uniform),
        (.78, (.11, .11, .11, .23, .36)),
        (1.11, (.075, .075, .075, .31, .41)),
        (1.42, (.06, .06, .06, .54, .63)),
        (1.66, (.04, .04, .19, .66, .73)),
        (1.88, (.025, .18, .31, .72, .79)),
        (2.05, (.15, .24, .33, .68, .75)),
        (2.19, (.175, .26, .33, .56, .63)),
        (2.33, (.10, .17, .25, .41, .49)),
        (2.46, (0., 0., .10, .24, .32)),
        (2.54, (0., 0., 0., .14, .22)),
        (2.67, (0., 0., 0., 0., .07)),
        (2.74, (0., 0., 0., 0., 0.)),
        (2.80, uniform),
    ]
    for k in range(8):
        for side in (-1, 1):
            def point(r, fraction):
                theta = (2*k + side*fraction) * HALF
                if r is None:
                    r = EDGE / max(abs(sin(theta)), abs(cos(theta)))
                return p(r*sin(theta), .012, r*cos(theta))

            def fill(near, far, color):
                if side < 0:
                    near, far = near[::-1], far[::-1]
                _band(near, far, color)

            # Turquoise core, brass teeth, dark bearings and the outer index
            # ring. The pointed hub and outer notches echo the same eight axes.
            for i in range(6):
                angles = (i/6, (i+1)/6)
                hub = [point(.59-.31*t, t) for t in angles]
                rim = [point(3.085-.17*t, t) for t in angles]
                edge = [point(0, t) for t in angles]
                for radius, color in [
                    (.13, PATINA), (.20, INK), (.24, BRONZE),
                    (hub, GILT if side > 0 else BRONZE),
                    (.61, INK), (.70, GILT),
                    (2.80, None), (2.85, BRONZE),
                    (rim, JADE if i > 0 else GILT),
                    (3.14, INK if i != 5 else BRONZE),
                    (3.20, GILT), (3.30, INK), (None, STONE[k % 6])
                ]:
                    outer = radius if isinstance(radius, list) else [point(radius, t) for t in angles]
                    if color:
                        fill(edge, outer, color)
                    edge = outer
            prev = None
            for r, widths in rows:
                edge = [point(r, t) for t in (0., *widths, 1.)]
                if prev:
                    shade = GILT if side > 0 else BRONZE
                    colors = [shade if r <= 1.88 else INK, PATINA, GILT,
                              JADE if side > 0 else INK, shade, FIELD]
                    for j, color in enumerate(colors):
                        fill(prev[j:j+2], edge[j:j+2], FIELD if r == 2.80 else color)
                prev = edge


def _paving(rng):
    def blocks(x0, x1, z0, z1, cols, rows, palette=STONE):
        w, d = (x1-x0)/cols, (z1-z0)/rows
        for i in range(cols):
            for j in range(rows):
                slab(x0+w*(i+.5), z0+d*(j+.5), w-.008, d-.008,
                     .012, rng.choice(palette), '7f827a')

    for s in (-1, 1):
        def strip(inner, outer, longitudinal, start, end, count, palette):
            a, b = sorted((s*inner, s*outer))
            if longitudinal:
                blocks(a, b, start, end, 1, count, palette)
            else:
                blocks(start, end, a, b, count, 1, palette)

        # Paving leaves an exact square opening for the inset. The main
        # entrance has a paired bronze guide leading to the centre line.
        blocks(*sorted((EDGE*s, 6.88*s)), -EDGE, EDGE, 3, 10)
        for start, end in [(-5.17, -EDGE), (EDGE, 5.17)]:
            blocks(*sorted((1.44*s, 6.88*s)), start, end, 4, 3)
        blocks(*sorted((7.40*s, 8.50*s)), -6.27, 7.13, 1, 18)
        blocks(*sorted((1.44*s, 7.4*s)), 5.69, 7.13, 5, 2)
        blocks(*sorted((1.44*s, 3.3*s)), 7.13, 8.44, 2, 2)
        for a, b, color in [(0., .10, INK), (.10, .18, BRONZE), (.18, .52, '657775')]:
            strip(6.88+a, 6.88+b, True, -5.17, 5.17, 9, [color])
            for left, right in [(-7.4, -1.44), (1.44, 7.4)]:
                strip(5.17+a, 5.17+b, False, left, right, 5, [color])
        for start, end, count in [(-6.27, -EDGE, 4), (EDGE, 8.44, 7)]:
            strip(1.23, 1.30, True, start, end, count, [BRONZE])
            strip(1.30, 1.44, True, start, end, count, [INK])
    for a, b in [(-7.4, -1.44), (1.44, 7.4)]:
        blocks(a, b, -6.27, -5.69, 5, 1)
    blocks(-1.23, 1.23, -6.27, -EDGE, 2, 4)
    blocks(-1.23, 1.23, EDGE, 8.44, 2, 7)


def _leaves(rng):
    for _ in range(132):
        x, z = rng.uniform(-7.1, 7.1), rng.uniform(-5.58, 6.54)
        if x*x+z*z < 18 or (abs(x)<5.8 and rng.random() < .54):
            continue
        angle = rng.random()*2*pi
        v = p(sin(angle), 0, cos(angle))*rng.uniform(.035, .084)
        w = up.cross(v)
        center = p(x,.022,z)
        hue = rng.choice(('af3726', 'bf4a21', 'c04d25', 'df7324'))
        for s in (-1, 1):
            face([center-v*.6, center+w*.95*s+v*.42, center+v*.55][::-s], hue)
            face([center, center+w*.38*s+v*.45, center+v*1.35+up*.009][::-s], hue)


def build_court():
    rng = Random(799)
    box(0,-.373,0,24,.74,18,'686664')
    _paving(rng)
    _rotor()
    _leaves(rng)
    complete('TrainingCourt')

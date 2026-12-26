"""千机殿. Two swept tile roofs and a bronze peacock above the central bay.

The rear shelf ends 1.15 m behind the building's pivot. The lower gallery
opens towards the courtyard (+Z), with an asymmetric roof over the balcony.
"""
from math import cos, sin, tau

from tang_school import (p, up, box, turned, face, beam, lantern, column,
                         balustrade, plaque, complete, ink, timber, red,
                         vermilion, brass, gold, grey, pale, stone, teal)


INDIGO = '162e39'
LACQUER = '831e19'
PATINA = '247979'
GLINT = '76bfaa'
BRONZE = '83502b'
WINDOW = 'ffcc74'
FRONT = p(0, 0, 1)
RIGHT = p(1, 0, 0)


def strip(a, b, width, colour):
    """Flat cut brass on the front of a door, shutter or lintel."""
    side = FRONT.cross(b - a).normalized() * (width / 2)
    face([a + side, a - side, b - side, b + side], colour)


def feather(base, tip, width, colour):
    """Lance-shaped peacock feather, folded down the central vein."""
    axis = tip - base
    edge = FRONT.cross(axis).normalized() * width
    knuckle = base + axis * .62
    raised = knuckle + FRONT * width * .34
    for s, c in ((-1, colour), (1, PATINA)):
        left = base + axis * .33 + edge * s * .64
        right = knuckle + edge * s
        face([base, left, raised], c)
        face([raised, left, right], c)
        face([raised, right, tip], GLINT if s == 1 else colour)
    for size, offset, pigment in ((.68, .365, gold), (.39, .42, INDIGO)):
        a = raised + FRONT * width * (offset - .34)
        face([a - axis * size * .31, a + edge * size,
              a + axis * size * .31, a - edge * size], pigment)


def medallion(x, y, z, radius, count):
    """Fan of throwing blades mounted on a dark circular escutcheon."""
    center = p(x, y, z)
    for size, offset, colour in ((1., 0., brass), (.92, .029, INDIGO)):
        beam(center + FRONT * offset, center + FRONT * (offset + .03),
             radius * size, colour, 24, caps=True)
    center += FRONT * .068
    for j in range(count):
        angle = (j - (count - 1) * .5) * 3.53 / (count - 1)
        origin = center - up * (radius * .24)
        tip = center + (RIGHT * sin(angle) + up * cos(angle)) * (radius * .91)
        feather(origin, tip, radius * .16, '37a79b')
    # Three flared gold tails point down into the door leaves.
    for j in (-1, 0, 1):
        a = center - up * (.22 * radius) + FRONT * .032
        b = center + (RIGHT * j * .52 - up * (.91 - abs(j) * .22)) * radius
        wing = FRONT.cross(b - a).normalized() * radius * .125
        face([a, a.lerp(b, .43) + wing, b + FRONT * .04, a.lerp(b, .43) - wing], gold)
    a = center - up * radius * .21 + FRONT * .047
    beam(a, a + FRONT * .065, radius * .24, gold, 10, radius * .16)
    beam(a + FRONT * .065, a + FRONT * .083, radius * .12, vermilion, 8)


def screen(x, z, y, w, h, lights):
    """Mortised paper screens with a lozenge lattice above and below."""
    box(x, y, z, w, h, .11, timber)
    a = p(x, y, z + .064)
    half = w * .46
    top = h * .444
    face([a - RIGHT * half - up * top, a + RIGHT * half - up * top,
          a + RIGHT * half + up * top, a - RIGHT * half + up * top], WINDOW)
    a += FRONT * .007
    gap = half * 2 / lights
    for i in range(lights + 1):
        b = a + RIGHT * (i * gap - half)
        strip(b - up * top, b + up * top, .054, ink)
        if i < lights:
            for s in (-1, 1):
                corner = b + up * (s * (top - gap * .65))
                peak = b + up * (s * top) + RIGHT * gap * .5
                strip(corner, peak, .037, ink)
                strip(peak, corner + RIGHT * gap, .037, ink)
    for s in (-1, 1):
        for offset, thick, c in ((0, .081, brass), (gap * .65, .052, ink)):
            b = a + up * (s * (top - offset)) + FRONT * .007
            strip(b - RIGHT * half, b + RIGHT * half, thick, c)


def plinth():
    for y, h, w, d, c in ((.067, .36, 15.61, 2.75, grey),
                           (.318, .16, 15.81, 2.81, stone),
                           (.442, .105, 15.87, 2.86, pale),
                           (.525, .072, 15.66, 2.74, timber)):
        box(0, y, .314, w, h, d, c)
    for i in range(4):
        z = 2.434 - i * .244
        box(0, .071 + i * .136, z, 4.29, .143, .284, stone)
        box(0, .139 + i * .136, z + .033, 4.31, .045, .251, pale)
    for s in (-1, 1):
        x = s * 2.259
        a = p(x, .177, 2.43)
        b = p(x, .609, 1.61)
        beam(a, b, .182, grey, 4)
        beam(a + up * .099, b + up * .099, .137, pale, 4)
        for i in range(4):
            box((2.94 + 1.312 * i) * s, .273, 1.701, 1.22, .217, .046, grey)


def entrance():
    box(0, 2.495, -.379, 14.92, 3.93, 1.346, LACQUER)
    box(0, 2.333, .355, 4.17, 3.482, .21, ink)
    for s in (-1, 1):
        # Cast brass studs and a single roundel spanning the door leaves.
        box(.911 * s, 2.355, .493, 1.791, 3.405, .118, red)
        box(1.766 * s, 2.332, .563, .045, 3.344, .057, brass)
        for j in range(5):
            for i in range(4):
                if i < 2 and j in (1, 2, 3):
                    continue
                a = p((.247 + i * .421) * s, 1.015 + j * .619, .555)
                beam(a, a + FRONT * .071, .073, gold, 6, .044)
        for j in range(4):
            x = s * (2.798 + j * 1.265)
            screen(x, .362, 2.694, 1.219, 2.222, 4)
            box(x, 1.139, .367, 1.172, .69, .154, timber)
            box(x, 1.139, .455, 1.033, .56, .045, red)
            mid = p(x, 1.139, .491)
            for sign in (-1, 1):
                b = mid + RIGHT * .369 * sign
                for direction in (-1, 1):
                    strip(b, mid + up * .184 * direction, .043, brass)
        balustrade(p(2.352 * s, .571, 1.571), p(7.173 * s, .571, 1.571), 12)
        for x in (2.233, 4.771, 7.22):
            x *= s
            column(x, 1.362, 3.951, .561, .218)
            # Tiers of projecting dougong spread the load above each post.
            for tier, c in enumerate((red, PATINA, vermilion)):
                box(x, 3.987 + tier * .164, 1.628 + tier * .109,
                    .758 + tier * .371, .146, .444, c)
            for side in (-1, 1):
                a = p(x, 3.434, 1.459)
                b = p(x + side * .856, 4.174, 1.459)
                beam(a, b, .129, timber, 4)
                beam(a + FRONT * .123, b + FRONT * .123, .04, brass, 4)
        for x in (2.98, 5.844):
            lantern(p(s * x, 4.195, 2.02), 1.19)
    # Leave the feather tips clear of the plaque from the raised play camera.
    medallion(0, 1.983, .568, .754, 9)
    for y, width, height, c in ((4.019, 15.27, .14, red), (4.142, 15.53, .12, gold),
                                (4.323, 15.74, .256, INDIGO), (4.491, 15.86, .085, brass)):
        box(0, y, .426, width, height, 3.022, c)
    # The Godot inscription sits at (0, 3.67, 2.236), ahead of the board.
    plaque(0, 3.67, 2.049, 3.985, 1.128)
    for sign in (-1, 1):
        for j in range(8):
            mid = p(sign * (2.569 + .647 * j), 4.329, 1.95)
            wing = RIGHT * .222
            face([mid - wing, mid + up * .096, mid + wing, mid - up * .096], gold)
    complete('AncestralHall', 0, -7.85)


def swept_roof(y, half_width, front, rear, ridge_width, ridge_depth, rise, lift):
    """Truncated lower hip and full upper hip share one swept tile profile."""
    center_z = (front - rear) * .5
    depth = (front + rear) * .5

    def at(side, u, t):
        w = half_width + (ridge_width - half_width) * t
        d = depth + (ridge_depth - depth) * t
        x, z = ((u * w, d), (w, -u * d), (-u * w, -d), (-w, u * d))[side]
        h = y + rise * t**1.76 + lift * u**4 * (1 - t)**2
        return p(x, h, center_z + z)

    for side in range(4):
        n = 44 if side % 2 == 0 else 12
        for i in range(n):
            u = i * 2 / n - 1
            v = (i + 1) * 2 / n - 1
            a, b = at(side, u, 0), at(side, v, 0)
            edge = (b - a).normalized().cross(up)
            for high, low, c in ((.009, -.076, '275365'), (-.076, -.153, vermilion),
                                 (-.153, -.206, gold), (-.206, -.301, INDIGO)):
                face([a + up * low, b + up * low, b + up * high, a + up * high], c)
            if i % 2 == 0:
                beam(a - up * .036, a - up * .036 + edge * .083, .071, brass, 6)
            for j in range(6):
                c, d = at(side, v, (j + 1) / 6), at(side, u, (j + 1) / 6)
                face([a, b, c, d], ('143647', '1c4352', '1b4051')[(i + j * 2) % 3])
                face([a - up * .299, d - up * .299, c - up * .299, b - up * .299], ink)
                if i == 0:
                    beam(a + up * .038, d + up * .038, .124, PATINA, 6, caps=False)
                    beam(a + up * .153, d + up * .153, .042, gold, 5, caps=False)
                else:
                    offset = (b - a).normalized() * .053
                    face([a - offset, a + up * .062, d + up * .062, d - offset], '365f6b')
                    face([a + up * .062, a + offset, d + offset, d + up * .062], '254956')
                a, b = d, c
        # Raised corners, gilt feather tips, and two small ridge guardians.
        a = at(side, -1., 0.)
        out = (a - at(side, -1., .144)).normalized()
        b = a + out * .401 + up * .135
        beam(a, b, .136, PATINA, 7, .086)
        beam(b, b + up * .371 - out * .057, .093, gold, 6, .012)
        if side in (0, 1):
            lantern(a - out * .295 - up * .244, .866)
        for t in (.235, .435):
            origin = at(side, -1., t) + up * .137
            turned(origin, [(0, .116, BRONZE), (.141, .098, brass), (.196, .135, gold),
                            (.299, .084, brass), (.413, .024, gold)], 6)
    box(0, y + rise - .103, center_z, 2 * ridge_width, .205, ridge_depth * 2, INDIGO)


def clerestory():
    # The upper storey sits inside the flat crown of the lower roof.
    box(0, 6.971, .476, 11.568, 2.489, 1.915, LACQUER)
    for sign in (-1, 1):
        for x in (2.414, 4.486):
            screen(sign * x, 1.479, 7.017, 1.903, 1.53, 6)
            screen(sign * x, -.519, 7.017, 1.903, 1.53, 6)
        for x in (1.329, 3.453, 5.631):
            turned(p(x * sign, 5.87, 1.656), [(0, .17, ink), (.155, .208, brass),
                   (1.861, .131, vermilion), (1.978, .18, gold), (2.174, .205, red)], 8)
            box(x * sign, 7.911, 1.795, .72, .157, .564, teal)
        lantern(p(5.013 * sign, 8.051, 1.998), .872)
    box(0, 7.041, 1.474, 2.691, 1.938, .133, INDIGO)
    for y, thick, w, c in ((5.98, .12, 11.949, gold), (6.119, .16, 11.957, teal),
                           (7.862, .166, 12.16, timber), (7.99, .068, 12.32, gold),
                           (8.144, .207, 12.684, INDIGO)):
        box(0, y, .517, w, thick, 2.472, c)
    medallion(0, 7.024, 1.764, .983, 9)


def crown():
    center = p(0, 10.533, .371)
    for h, r, colour in ((0, .164, INDIGO), (.163, .064, gold)):
        beam(center + up * h - RIGHT * 4.76, center + up * h + RIGHT * 4.76, r, colour, 8)
    for sign in (-1, 1):
        # A pair of stylised bronze chiwen turn back towards the crowning pearl.
        side = RIGHT * sign
        a = center + side * 4.516
        b = a + side * .495 + up * .223
        neck = b + side * .181 + up * .392
        head = neck - side * .287 + up * .185
        beam(a, b, .213, BRONZE, 8, .243)
        beam(b, neck, .239, brass, 8, .17)
        beam(neck, head, .174, gold, 7, .146)
        beam(head, head - side * .247 - up * .092, .132, brass, 7, .065)
        beam(neck, neck + side * .338 + up * .403, .153, gold, 6, .022)
        beam(b, b + side * .58 + up * .102, .162, PATINA, 6, .024)
        beam(head + FRONT * .141, head + FRONT * .182, .052, INDIGO, 7)
        for i in range(3):
            a = center + side * (.145 + i * .176) + up * .151
            b = center + side * (.461 + i * .336) + up * (1.064 - i * .267)
            feather(a, b, .133, brass)
    turned(center, [(0, .284, INDIGO), (.178, .316, PATINA), (.262, .347, gold),
                   (.381, .194, brass), (.601, .089, PATINA), (.756, .205, gold),
                   (.898, .196, brass), (1.032, .077, gold), (1.403, .008, gold)], 10)


def build_hall():
    plinth()
    entrance()
    swept_roof(4.704, 8.544, 2.68, 1.747, 5.97, 1.195, 1.246, .933)
    clerestory()
    swept_roof(8.307, 7.086, 2.438, 1.696, 4.721, .113, 2.224, 1.122)
    crown()
    complete('AncestralRoof', 0, -7.85)

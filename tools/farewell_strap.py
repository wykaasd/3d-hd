"""Draw the hand-authored layers for the strap cut-in. Run with Python 3 + Pillow.

Coordinates are native artwork pixels, the cut-in script controls all motion.
"""
from pathlib import Path
from math import sin, cos, radians, hypot
from random import Random
from PIL import Image, ImageDraw, ImageFilter

OUT = Path(__file__).resolve().parents[1] / "farewell" / "strap"
OUT.mkdir(parents=True, exist_ok=True)
rng = Random(730)
ink = "241b2b"
W, H = 320, 200


def sheet(width=W, height=H):
    global art, draw
    art = Image.new("RGBA", (width, height))
    draw = ImageDraw.Draw(art)


def save(name):
    art.save(OUT / (name + ".png"), optimize=True)


def poly(c, *xy):
    draw.polygon(xy, "#" + c)


def line(c, *xy, w=1):
    draw.line(xy, "#" + c, width=w, joint="curve")


def tint(a, b, amount):
    return "".join("%02x" % round(int(a[i:i+2], 16)*(1-amount)+int(b[i:i+2], 16)*amount)
                   for i in range(0, 6, 2))


def grass(x, y, length, angle, radius, colors):
    """A tapered herb leaf with the central vein facing the window."""
    dx, dy = sin(radians(angle)), -cos(radians(angle))
    xp, yp = x+dx*length*.54, y+dy*length*.54
    tx, ty = x+dx*length+dy*radius*.6, y+dy*length-dx*radius*.6
    poly(colors[0], x, y, xp+dy*radius, yp-dx*radius, tx, ty,
         xp-dy*radius*.3, yp+dx*radius*.3)
    poly(colors[1], x, y, xp-dy*radius, yp+dx*radius, tx, ty, xp, yp)
    line(colors[2], x, y, xp, yp, tx-dx*length*.24, ty-dy*length*.24)


def window():
    """Lattice shadows beyond the eaves. Keep this plane soft at pixel scale."""
    sheet(W, 180)
    for y in range(180):
        hue = tint("937459", "d2b675", min(1, y/70))
        hue = tint(hue, "4e573d", max(0, (y-71)/114))
        line(hue, 0, y, W, y)
    for i in range(100):
        x, y = rng.randint(0, 165), rng.randint(0, 120)
        h = rng.uniform(2, 14)
        color = rng.choice(["90914c", "b6a956", "e4bf5a", "eca65d", "f6df91", "927138"])
        draw.ellipse((x-h, y-h*.7, x+h, y+h*.7), "#" + color)
    for i in range(55):
        x, y = rng.randint(22, 129), rng.randint(22, 117)
        h = rng.randint(2, 6)
        draw.ellipse((x-h, y-h, x+h, y+h), rng.choice(["#ffeaaf", "#ffe2a3", "#fff6c9"]))
    line("403034", 59, -9, 42, 88, 10, 136, w=9)
    line("4d3f39", 56, 43, 83, 29, 113, 0, w=5)
    for y in range(116, 186, 22):
        line("624537", 0, y, 167, y-6, w=14)
        line("c59764", 0, y-7, 166, y-13, w=3)
    for x, w in [(2, 36), (94, 15), (121, 4)]:
        line("432933", x, -4, x+7, 190, w=w)
        line("7c4933", x+w*.5, -4, x+w*.5+7, 190, w=w//2)
        line("d79049", x+w*.68, -4, x+w*.68+7, 190, w=3)
    line("4d3435", -4, 33, 114, 28, w=11)
    line("713d2b", -4, 37, 114, 32, w=4)
    line("2b2132", 0, 2, 183, 0, w=15)
    soft = art.filter(ImageFilter.GaussianBlur(2.9))
    glaze = Image.new("RGBA", art.size)
    brush = ImageDraw.Draw(glaze)
    for i in range(11):
        x, y, r = rng.randint(30, 91), rng.randint(42, 103), rng.uniform(1.2, 4)
        brush.ellipse((x-r, y-r, x+r, y+r), "#fff3c094")
    veil = Image.new("RGBA", art.size)
    ImageDraw.Draw(veil).polygon([(5, 129), (82, 21), (154, 16), (29, 155)], "#ffd99660")
    soft.alpha_composite(veil.filter(ImageFilter.GaussianBlur(9)))
    soft.alpha_composite(glaze.filter(ImageFilter.GaussianBlur(.62)))
    soft.save(OUT / "window.png", optimize=True)


def basket():
    """Split cane, an elliptical rim with a braided rim binding and herb bundle."""
    sheet()
    poly(ink, 196, 89, 211, 56, 287, 46, 320, 57, 340, 200, 224, 200)
    poly("472636", 205, 76, 216, 58, 253, 52, 300, 49, 334, 54, 330, 94)
    line("915137", 213, 60, 255, 52, 301, 50, 330, 54, w=4)
    line("da9352", 217, 58, 255, 50, 301, 48, 330, 52)
    # Loose medicines, crisp silhouettes against the softer courtyard.
    for i in range(65):
        x = rng.randint(229, 330)
        y = 80-int((x-226)*.16)+rng.randint(-4, 4)
        grass(x, y, rng.randint(16, 56), rng.randint(-47, 48), rng.randint(2, 5),
              rng.choice([("48543b", "24363a", "7a7b42"),
                          ("839343", "354636", "b8ad53"),
                          ("526647", "213338", "899354")]))
    for x, y, w in [(277, 64, -20), (290, 53, -10), (314, 52, -11), (259, 62, -16)]:
        line("534431", x, y+16, x+w, y-18, w=2)
        for j in range(6):
            ax = int(x+w*(1.-j*.084))
            ay = y-18+j*3
            ax += -2 if j%2 else 2
            poly("662f29", ax-2, ay, ax-1, ay-2, ax+2, ay-1, ax+2, ay+2, ax-2, ay+2)
            line("bf5430", ax-1, ay-2, ax+1, ay-1, ax, ay+1, w=2)
            line("efaf54", ax-1, ay-2, ax-2, ay-1)
    for i in range(56):
        x = rng.randint(228, 329)
        y = 91-int((x-226)*.19)+rng.randint(-4, 4)
        grass(x, y, rng.randint(19, 39), rng.randint(-65, 65), rng.randint(3, 6),
              rng.choice([("91a54e", "446644", "d6c361"),
                          ("75864a", "29413b", "afab59"),
                          ("445e3d", "1f2e32", "88994a")]))
    poly("472635", 210, 93, 232, 76, 349, 57, 349, 200, 222, 200)
    # Each row changes from over to under. Vary occlusion, width and hue per strand.
    def cane(x, y):
        return round(x+.058*y), round(y-.16*(x-220)+.00043*(x-273)**2)
    for row in range(-1, 14):
        for col in range(13):
            x, y = 199+col*10, 92+row*9
            vertical = bool((col+row)%2)
            dark = max(0., min(1., (275-x)/54))
            hue = rng.choice(["c37a3d", "ad5c2d", "b66835", "d38843", "bd6530"])
            hue = tint(hue, "572939", dark*.69)
            def point(s, h):
                if vertical:
                    s, h = h, s
                return cane(x+s, y+h)
            for a, b, c, d, color in [
                    (-5, -4, 10, 4, tint(hue, "431f29", .69)), (-4, -4, 9, 2, hue),
                    (-3, -4, 5, -3, tint(hue, "ffe697", .29)),
                    (6, -3, 9, 2, tint(hue, "693029", .5)),
                    (-4, 2, 4, 2, tint(hue, "572337", .4))]:
                poly(color, *point(a,b), *point(c,b), *point(c,d), *point(a,d))
            if rng.random() < .7:
                line(tint(hue, "ffe580", .17), *point(-2, 0), *point(3, 0))
    for y in (103, 156, 161, 188):
        for displacement, color, width in [(2, "472136", 4), (0, "864225", 4),
                                           (-1, "c78045", 2), (-2, "f3bd68", 1)]:
            line(color, *cane(214, y+displacement), *cane(271, y+displacement),
                 *cane(338, y+displacement), w=width)
    for n in range(222, 356, 34):
        for displacement, color, width in [(2, "4b2632", 7), (0, "8d482b", 6),
                                           (-1, "cf8243", 3), (-2, "dfa55a", 1)]:
            line(color, *cane(n+displacement, 82), *cane(n+displacement, 201), w=width)
        for y in [106, 162, 191]:
            for d in (-3, 0, 3):
                line("44273a", *cane(n-5, y+d), *cane(n+6, y+d-4), w=3)
                line("b57a51", *cane(n-5, y+d-1), *cane(n+6, y+d-5))
    for yoff, c, w in [(3, "321e2f", 21), (1, "783a28", 17), (-1, "bc7534", 12),
                       (-5, "ecad59", 5), (-7, "ffda88", 1), (2, "904722", 2),
                       (5, "572e31", 1)]:
        line(c, *cane(207, 84+yoff), *cane(266, 84+yoff), *cane(340, 84+yoff), w=w)
    for x in range(206, 341, 14):
        for dx in [0, 4]:
            line("42202f", *cane(x+dx, 75), *cane(x+dx+7, 94), w=5)
            line("ac6941", *cane(x+dx, 75), *cane(x+dx+7, 93), w=3)
            line("edb96d", *cane(x+dx, 74), *cane(x+dx+4, 84))
    # Worn hemp attachment securing the pad to the rim.
    for x in range(235, 249, 6):
        line("341e2d", x, 98, x-5, 69, x+3, 65, w=9)
        line("976042", x, 98, x-5, 69, x+3, 65, w=6)
        line("dfa56a", x-2, 92, x-6, 69, x+1, 65, w=2)
    save("basket")


def shoulder():
    sheet()
    # Nape, loose hair and the cream facing of A-he's linen jacket.
    poly(ink, 103, 0, 241, 0, 239, 35, 229, 48, 222, 71, 238, 95,
         246, 159, 245, 202, 89, 202, 79, 170, 81, 121, 99, 96, 121, 80,
         131, 61, 115, 42, 104, 37, 96, 21)
    poly("a65242", 99, 0, 193, 0, 192, 55, 143, 78, 121, 61, 111, 42, 98, 36, 94, 25)
    poly("ee8b56", 94, 0, 149, 0, 146, 35, 130, 42, 147, 61, 132, 72,
         118, 54, 115, 40, 109, 37, 100, 36, 96, 30)
    poly("ffc383", 96, 0, 134, 0, 121, 24, 107, 33, 99, 32, 95, 27)
    line("ffe6ad", 96, 26, 99, 31, 105, 32)
    poly("251d2f", 116, 0, 251, 0, 247, 15, 235, 33, 250, 27, 239, 43,
         221, 50, 211, 65, 205, 58, 187, 66, 194, 52, 157, 57, 163, 47, 145, 51,
         154, 39, 132, 43, 138, 35, 119, 38, 126, 24, 116, 28)
    poly("3a2b3c", 120, 0, 242, 0, 235, 17, 215, 29, 231, 26,
         202, 41, 180, 42, 193, 35, 155, 40, 166, 27, 138, 36, 146, 25, 124, 32)
    poly("543544", 128, 0, 164, 0, 154, 13, 135, 24, 143, 11, 129, 20)
    for (x, y) in [(151, 6), (173, 24), (179, 25), (227, 5), (232, 6), (211, 13)]:
        line("6e4945", x, y, x-8, y+9, x-18, y+14)
    line("563439", 119, 17, 114, 28, 112, 39, 117, 46, w=2)
    line("2d2433", 115, 25, 109, 33, 112, 44)
    line("845147", 225, 0, 212, 11, 193, 18)
    line("2d2433", 228, 48, 239, 52, 251, 44)
    line("221e2e", 200, 47, 217, 56, 236, 53)
    poly("1b2f3b", 82, 199, 78, 139, 84, 113, 112, 75, 139, 50,
         168, 43, 215, 54, 229, 72, 248, 145, 245, 201)
    poly("985943", 79, 157, 74, 133, 83, 107, 112, 74, 145, 46, 166, 45, 166, 72, 99, 157)
    poly("eeae71", 78, 142, 76, 132, 84, 108, 113, 74, 145, 46, 163, 47, 109, 114)
    poly("ffdf9e", 76, 129, 84, 107, 108, 77, 136, 52, 151, 49, 125, 71, 95, 108)
    line("fff1bd", 79, 116, 84, 106, 103, 83, 127, 59, 144, 47, w=2)
    line("954736", 108, 81, 119, 69, 140, 53)
    poly("205467", 79, 150, 91, 113, 135, 65, 168, 48, 205, 54, 220, 72, 229, 132,
         202, 183, 153, 200, 96, 202)
    poly("2e7d83", 82, 139, 93, 113, 121, 87, 147, 64, 176, 55, 205, 60,
         217, 69, 215, 90, 192, 152, 161, 184, 143, 163, 116, 166, 103, 143)
    poly("4d9b93", 86, 134, 98, 108, 124, 82, 155, 60, 176, 56, 191, 65,
         175, 87, 167, 120, 148, 144, 119, 140, 108, 126, 94, 131, 99, 119)
    poly("94c9a9", 91, 126, 99, 106, 119, 88, 131, 77, 130, 89, 105, 119, 101, 116)
    line("c1d9ae", 96, 111, 115, 89, 143, 65, w=2)
    poly("143844", 244, 201, 212, 167, 200, 173, 203, 152, 221, 98, 225, 80, 243, 135)
    poly("276172", 231, 110, 218, 162, 227, 159, 215, 184, 235, 168, 241, 144)
    poly("184858", 95, 199, 87, 163, 134, 175, 109, 151, 163, 180, 156, 189, 209, 157,
         201, 178, 188, 191, 212, 187, 230, 205)
    poly("2b747c", 206, 177, 187, 197, 177, 200, 187, 186, 168, 190, 205, 171)
    line("184456", 198, 120, 180, 145, 147, 171, w=2)
    line("367c83", 238, 157, 223, 177, 199, 184)
    line("81baa1", 101, 126, 108, 118, 117, 116)
    for x, y in [(194, 133), (191, 125), (182, 140), (113, 132), (174, 156),
                 (214, 114), (185, 176), (172, 157), (209, 141), (101, 134)]:
        line("438988", x, y, x+3, y-2)

    # Underlying ochre webbing. The blue scrap envelops the hard strap over the clavicle.
    poly("183345", 92, 183, 112, 157, 127, 101, 163, 53, 196, 53, 226, 67, 229, 80,
         250, 84, 249, 106, 230, 111, 232, 133, 203, 111, 181, 135, 153, 162, 126, 199)
    poly("3c2431", 79, 191, 107, 148, 134, 84, 186, 46, 207, 49, 225, 62,
         232, 70, 248, 75, 246, 102, 223, 97, 198, 81, 162, 109, 137, 160, 106, 205)
    poly("9d4f30", 81, 191, 107, 150, 137, 82, 185, 48, 205, 51, 222, 62,
         232, 72, 246, 76, 244, 99, 226, 95, 200, 78, 159, 110, 135, 160, 104, 203)
    poly("cb7f40", 83, 189, 118, 131, 136, 144, 121, 169, 107, 178, 96, 200)
    poly("d0854b", 182, 51, 204, 52, 224, 66, 231, 74, 246, 77, 243, 86, 224, 80, 207, 68)
    line("ffcf77", 183, 49, 204, 51, 224, 65, 232, 74, 245, 76, w=2)
    line("773732", 205, 68, 224, 83, 243, 89)
    line("ffcf77", 85, 187, 114, 141, w=2)
    for x in range(112, 83, -4):
        y = round(147+(112-x)*1.56)
        line("8b472e", x+1, y, x+15, y+10, w=2)
        line("ebb56a", x, y+2, x+11, y+10)
    for x in range(222, 240, 4):
        y = round(68+(x-222)*.61)
        line("7d422e", x, y+3, x-7, y+17)
        line("eda454", x+1, y, x-2, y+7)
    line("291f32", 246, 74, 252, 77, 251, 92, 246, 102, 239, 104, 238, 94, w=5)
    line("95573c", 246, 74, 251, 77, 250, 92, 245, 101, 239, 103, 238, 94, w=3)
    line("e8b86c", 246, 74, 251, 77, 250, 86)
    # Thick indigo pad, chambray folds, needlework and slight pilling.
    poly("182342", 98, 145, 105, 120, 118, 90, 141, 61, 161, 46, 180, 42,
         201, 47, 216, 58, 213, 68, 204, 90, 184, 109, 163, 141, 141, 158, 119, 154)
    poly("172d57", 101, 142, 107, 118, 120, 90, 142, 62, 161, 47, 180, 44,
         200, 48, 214, 58, 211, 68, 202, 89, 183, 106, 159, 139, 139, 155, 118, 152)
    poly("244b8d", 102, 138, 110, 115, 123, 89, 140, 67, 164, 48, 184, 45,
         201, 49, 212, 58, 207, 63, 201, 82, 176, 102, 147, 141, 132, 148, 109, 144)
    poly("3178c1", 104, 133, 111, 110, 125, 85, 143, 63, 162, 49, 181, 45,
         199, 50, 207, 55, 184, 66, 170, 90, 159, 98, 137, 131, 131, 138, 115, 138)
    poly("469adb", 105, 129, 111, 109, 124, 87, 142, 64, 162, 50, 180, 46,
         198, 50, 176, 51, 159, 59, 137, 83, 130, 103, 117, 117, 116, 130)
    poly("72c1ef", 110, 115, 117, 98, 130, 78, 146, 61, 163, 49, 178, 46,
         188, 48, 171, 49, 156, 58, 144, 69, 133, 80, 130, 85, 120, 100)
    line("bee7ef", 121, 89, 139, 66, 154, 54, 163, 49, 175, 46, w=2)
    line("88cfef", 106, 123, 110, 110, 116, 100)
    poly("234884", 115, 92, 120, 87, 128, 89, 144, 102, 129, 97)
    line("579cd2", 120, 94, 129, 98, 138, 105)
    poly("2b64a6", 174, 58, 196, 54, 179, 59, 162, 69)
    line("8ed2ef", 169, 57, 181, 54, 193, 54)
    poly("244b8d", 103, 130, 118, 133, 129, 128, 114, 137, 105, 136)
    poly("1e3a71", 136, 153, 150, 132, 177, 113, 172, 120, 154, 125)
    line("21529a", 112, 130, 118, 108, 132, 90, 150, 68, 166, 58)
    line("3178c1", 140, 142, 160, 119, 177, 96, 199, 75)
    line("162e58", 144, 147, 164, 118, 188, 89, 200, 77, 204, 65)
    line("558fce", 111, 137, 123, 141, 135, 141, 151, 133)
    for i in range(240):
        x, y = rng.randint(105, 212), rng.randint(45, 149)
        color = art.getpixel((x, y))
        if color[2] > color[1]+48 and color[2] > 129:
            to = "469adb" if rng.random() > .4 else "1c3465"
            hue = tint("%02x%02x%02x" % color[:3], to, .24)
            line(hue, x, y, x+rng.choice([0,1,2]), y-rng.choice([0,1]))
    # Hand-sewn saddle stitches, ivory catches on the tops and shadows in each needle hole.
    for points in [
            [(109,127),(112,118),(116,109),(121,101),(126,93),(131,86),(138,77),
             (144,70),(150,64),(158,58),(166,53),(175,50)],
            [(139,147),(146,140),(152,132),(158,124),(164,116),(171,107),
             (178,98),(184,91),(191,84),(198,77),(201,69)],
            [(108,140),(117,143),(126,145),(136,146)]]:
        for (x, y), (a, b) in zip(points, points[1:]):
            length = rng.uniform(.51, .76)
            end = round(x+(a-x)*length), round(y+(b-y)*length)
            line("182443", x, y+1, end[0], end[1]+1, w=3)
            line("dfae70", x, y, *end, w=2)
            line("fff4c4", x, y, *end)
    for x, y in [(146,109),(147,105),(149,103)]:
        line("1a335b", x, y+1, x+7, y+4, w=3)
        line("d09a5a", x+1, y, x+7, y+3, w=2)
        line("ffefaf", x, y, x+5, y+2)
    line("fff6d1", 151, 106, 155, 107, w=2)
    save("shoulder")


def palm():
    """Left hand. Fingers hold the inside edge while the thumb smooths the pad."""
    sheet(173, 260)
    # Curled fingertips behind the raised first knuckle.
    poly("40202b", -21, 167, 43, 141, 57, 118, 66, 108, 72, 99, 84, 96,
         91, 88, 103, 86, 111, 79, 118, 79, 127, 87, 129, 94, 125, 104,
         118, 107, 114, 114, 116, 128, 111, 146, 103, 157, 92, 166, 31, 221)
    poly("a35245", 84, 100, 108, 85, 117, 80, 126, 88, 127, 94, 123, 102,
         113, 106, 114, 130, 105, 145, 86, 126)
    poly("d87955", 99, 111, 102, 88, 112, 81, 117, 81, 126, 89, 124, 96, 118, 102)
    poly("ffb175", 92, 100, 105, 85, 113, 81, 118, 82, 125, 88, 125, 93,
         120, 95, 116, 89, 115, 95, 108, 101)
    line("ffdda5", 104, 85, 111, 81, 117, 81, 121, 85, w=2)
    line("ad5341", 113, 92, 116, 96, 124, 100)
    line("e88458", 118, 94, 122, 97)
    poly("e78c5f", 17, 169, 48, 140, 57, 120, 66, 109, 73, 101, 83, 98, 92, 90,
         102, 87, 109, 91, 118, 102, 116, 109, 112, 115, 113, 130, 109, 147, 93, 164, 31, 210)
    poly("ffba7e", 43, 158, 61, 116, 68, 110, 73, 101, 84, 98, 92, 90,
         102, 88, 110, 95, 101, 102, 88, 115, 84, 122, 79, 122, 72, 138, 58, 148)
    poly("ffcc8b", 54, 138, 61, 118, 70, 108, 78, 105, 72, 114, 69, 122)
    poly("ffe0a6", 59, 120, 66, 110, 73, 100, 83, 98, 92, 90, 102, 87,
         106, 90, 98, 90, 91, 96, 87, 102, 85, 101, 78, 103, 71, 112, 66, 114)
    line("fff1bc", 72, 102, 78, 99, 83, 98)
    line("a35245", 82, 100, 87, 99, 94, 103, 98, 108, 98, 112)
    line("b45842", 68, 109, 77, 107, 84, 112)
    line("d9744f", 66, 116, 71, 115, 78, 119)
    line("ffe5a9", 88, 100, 93, 102, 95, 106)
    line("ffe5a9", 78, 108, 83, 112)
    line("cb6747", 104, 96, 111, 99, 116, 104)
    poly("de7855", 110, 95, 118, 103, 116, 109, 109, 118, 102, 121, 110, 108)
    line("f59667", 95, 107, 92, 115, 85, 122)
    line("e58455", 84, 113, 84, 117, 78, 124)
    line("cd684b", 93, 123, 98, 120, 103, 113)
    line("ffd992", 94, 90, 98, 89, 103, 89)
    poly("bc5d47", 73, 163, 93, 145, 96, 133, 104, 118, 111, 113, 114, 133, 108, 147, 93, 163, 85, 180)
    poly("a35245", 98, 145, 108, 139, 111, 129, 112, 144, 100, 157, 86, 168, 80, 164)
    line("bf6348", 94, 125, 89, 131, 87, 139)
    line("ba6348", 80, 130, 76, 136, 75, 141)
    line("ffcc82", 63, 126, 59, 135)
    line("e7925b", 88, 147, 83, 150, 80, 155)
    # Mulberry linen. A narrow strip of ochre is sewn to the cream cuff.
    poly(ink, -24, 151, 12, 132, 34, 125, 45, 118, 53, 116, 73, 125, 86, 140,
         99, 162, 99, 177, 87, 190, 77, 190, 31, 243, -22, 250)
    poly("6d3742", 2, 152, 30, 128, 47, 119, 55, 118, 71, 126, 85, 140, 97, 163,
         97, 176, 87, 188, 62, 188, 47, 166)
    poly("c28968", 28, 132, 47, 120, 54, 119, 69, 126, 85, 142, 95, 163,
         95, 174, 85, 186, 73, 185, 48, 161)
    poly("ffdea4", 29, 132, 46, 121, 54, 120, 68, 126, 80, 139, 87, 153,
         83, 157, 90, 166, 79, 179, 55, 153)
    poly("fff0ba", 34, 130, 46, 121, 54, 120, 68, 126, 58, 126, 43, 135)
    poly("ebaf75", 48, 142, 58, 130, 60, 124, 59, 134)
    poly("dfa772", 58, 149, 74, 138, 79, 137, 68, 143)
    line("82423a", 78, 160, 90, 154)
    line("fff1c4", 77, 160, 88, 153)
    line("8b4731", 82, 177, 92, 170)
    poly("5d314b", -13, 153, 13, 135, 29, 127, 40, 128, 57, 138, 75, 156, 86, 180,
         75, 193, 31, 240, -13, 252)
    poly("db974f", 9, 139, 28, 128, 39, 129, 56, 138, 74, 156, 83, 179, 78, 187, 69, 174, 34, 144)
    line("ffdc85", 24, 131, 38, 130, 53, 138, 70, 155, w=2)
    line("6d3742", 34, 137, 48, 144, 65, 161, 76, 182, w=2)
    poly("9b4658", -10, 149, 19, 134, 31, 133, 45, 141, 61, 155, 73, 177,
         69, 186, 25, 236, -15, 250)
    poly("cb6b63", -12, 154, 19, 134, 31, 133, 44, 141, 23, 142, -5, 162,
         5, 160, 27, 156, 1, 174)
    poly("e79275", 0, 144, 19, 134, 31, 133, 40, 138, 24, 136)
    poly("703144", -12, 203, 45, 167, 15, 192, 65, 168, 46, 190, 13, 224)
    line("ec9967", 40, 143, 53, 155, 68, 176)
    line("6a3745", 36, 146, 49, 160, 61, 178)
    save("palm")


def thumb():
    # Pivot at 111, 128. Separating the thumb lets the nail roll over the loose end.
    sheet(172, 166)
    poly("43202e", 104, 119, 112, 111, 121, 107, 129, 105, 143, 99, 149, 98,
         153, 100, 155, 104, 154, 110, 148, 116, 136, 124, 124, 136, 112, 147, 104, 152, 96, 148)
    poly("ad5045", 97, 130, 111, 114, 126, 108, 143, 101, 149, 99, 153, 101,
         154, 105, 152, 110, 147, 115, 136, 122, 123, 135, 111, 146, 103, 151, 96, 148)
    poly("e78c5f", 94, 131, 104, 120, 112, 113, 121, 109, 131, 106, 143, 100, 150, 100,
         153, 104, 151, 110, 145, 115, 133, 121, 117, 136, 106, 146, 95, 149, 91, 142)
    poly("ffba7e", 90, 141, 97, 130, 107, 117, 120, 110, 131, 107, 144, 101,
         151, 101, 151, 107, 145, 114, 134, 117, 122, 124, 115, 129, 108, 129)
    poly("ffd28f", 100, 128, 107, 117, 120, 109, 130, 106, 145, 99, 150, 100,
         138, 105, 128, 112, 122, 112, 117, 117, 108, 119)
    line("ffedb5", 105, 120, 112, 113, 120, 109, 130, 106, 143, 100, 149, 99, w=2)
    line("ffdea2", 106, 120, 102, 126)
    line("cb6549", 122, 112, 124, 113, 126, 117)
    line("ed9e67", 125, 112, 127, 114, 127, 117)
    # Short unpolished nail, a half-moon of reflected light from the doorway.
    poly("c76d53", 132, 109, 136, 105, 145, 101, 149, 102, 150, 106, 145, 111, 136, 115)
    poly("ffbf93", 133, 109, 136, 105, 145, 101, 149, 102, 149, 106, 144, 110, 136, 113)
    poly("ffdfac", 138, 105, 145, 101, 149, 102, 149, 106, 145, 109, 145, 106)
    line("fff0c3", 136, 106, 144, 102, 148, 102)
    line("fda074", 133, 108, 135, 112)
    line("ffe9ad", 132, 110, 134, 114)
    line("c66448", 99, 149, 106, 145, 112, 140)
    line("fba56d", 92, 144, 99, 140)
    save("thumb")


def light():
    """Soft falloff, warm bounce on the left, cooler at the edge of the basket."""
    sheet(W, 180)
    for y in range(180):
        for x in range(W):
            r = hypot((x-142)/185, (y-103)/118)
            weight = min(1, max(0, (r-.34)/1.1))
            art.putpixel((x,y), (28,16,39,round(166*weight**1.55)))
    save("falloff")


if __name__ == "__main__":
    window()
    basket()
    shoulder()
    palm()
    thumb()
    light()

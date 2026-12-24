"""Build the Luoxia Ridge kit with Blender -b -t 4 --python blender/luoxia.py.

The gallery positions make editing convenient. In Godot, instance each object's
mesh at its own pivot, as in qinghe.gd. Front is +Z in Godot and -Y in Blender.
"""
from math import cos, pi, sin, tau
from pathlib import Path
from random import Random
from functools import lru_cache

import bpy
from mathutils import Vector


ROOT = Path(__file__).resolve().parents[1]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.preferences.filepaths.save_version = 0
rng = Random(1119)
ink, timber, red, vermilion = "382227", "70332a", "af3024", "cb492a"
teal, gold, brass, glow = "1f615e", "f7bd5a", "c38742", "ffe3a3"
tile, slate, lip = "233846", "384e5c", "657986"
stone, grey, pale = "938d80", "645f5d", "c7bba1"
material = bpy.data.materials.new("Luoxia mineral pigments")
if material.node_tree is None:
    material.use_nodes = True
material.use_backface_culling = False
bsdf = material.node_tree.nodes.get("Principled BSDF")
bsdf.inputs["Roughness"].default_value = .89
paint_node = material.node_tree.nodes.new("ShaderNodeVertexColor")
paint_node.layer_name = "Paint"
paint_node.location = (-300, 180)
material.node_tree.links.new(paint_node.outputs["Color"], bsdf.inputs["Base Color"])
vertices, polygons, pigments = [], [], []


def p(x, y, z):
    return Vector((x, -z, y))


up = p(0, 1, 0)


@lru_cache(None)
def tint(rgb):
    return tuple((value / 255) ** 2.2 for value in bytes.fromhex(rgb)) + (1.,)


def face(row, color):
    polygons.append(range(len(vertices), len(vertices) + len(row)))
    vertices.extend(row)
    pigments.extend([tint(color)] * len(row))


def finish(name, x, z):
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(vertices, [], polygons)
    assert not mesh.validate(), name
    mesh.update()
    attr = mesh.color_attributes.new("Paint", "BYTE_COLOR", "POINT")
    attr.data.foreach_set("color", [c for color in pigments for c in color])
    mesh.materials.append(material)
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(obj)
    obj.location = p(x, 0, z)
    print(name, len(mesh.loop_triangles), "triangles")
    vertices.clear()
    polygons.clear()
    pigments.clear()


def join(a, b, color):
    for i in range(len(a)):
        face([a[i-1], a[i], b[i], b[i-1]], color)


def beam(a, b, radius, color, n=6, tip=None, caps=True):
    axis = (b - a).normalized()
    r = axis.orthogonal().normalized()
    s = axis.cross(r)
    ring = [r * cos(i*tau/n) + s * sin(i*tau/n) for i in range(n)]
    bottom = [a + v * radius for v in ring]
    top = [b + v * (tip if tip is not None else radius) for v in ring]
    if caps:
        face(bottom[::-1], color)
        face(top, color)
    join(bottom, top, color)


def turned(origin, profile, n=8):
    """A vertical lathe. Each entry carries color for the band below it."""
    rays = [p(sin((i+.5)*tau/n), 0, cos((i+.5)*tau/n)) for i in range(n)]
    prev = []
    for y, radius, color in profile:
        ring = [origin + up*y + ray*radius for ray in rays]
        if prev:
            join(prev, ring, color)
        else:
            face(ring[::-1], color)
        prev = ring
    face(prev, color)


def box(x, y, z, w, h, d, color):
    base = [p(x+u*w/2, y-h/2, z+v*d/2) for u, v in ((-1,1),(1,1),(1,-1),(-1,-1))]
    top = [v+up*h for v in base]
    face(base[::-1], color)
    join(base, top, color)
    face(top, color)


def lantern(anchor, size):
    # Silk lantern with two brass ferrules and a fine tassel.
    rings = [(-1.39, .04, red), (-1.07, .014, vermilion), (-1.04, .115, gold),
             (-.97, .12, brass), (-.89, .202, "ff631c"), (-.855, .212, gold),
             (-.68, .24, "f32912"), (-.49, .212, "ff5223"), (-.46, .206, gold),
             (-.39, .13, "ff7421"), (-.32, .13, brass), (-.31, .018, gold), (0, .018, brass)]
    turned(anchor, [(h*size, r*size, c) for h, r, c in rings], 10)
    for i in range(5):
        ray = p(sin(i*tau/5), 0, cos(i*tau/5))
        beam(anchor+size*(ray*.209-up*.48), anchor+size*(ray*.209-up*.88), size*.014, gold, 4)


def roof(side, columns, point, ornate=True):
    """One curved slope. Each perimeter runs counterclockwise from above."""
    bands = 6 if ornate else 4
    def at(i, j):
        return point(side, i/columns, j/bands)
    for i in range(columns):
        start, end = at(i, 0), at(i+1, 0)
        for j in range(bands):
            a, b, c, d = at(i,j), at(i+1,j), at(i+1,j+1), at(i,j+1)
            color = rng.choice((tile, "2b424e", "2d414f", "324654", "253945"))
            face([a,b,c,d], color)
            face([a-up*.24,d-up*.24,c-up*.24,b-up*.24], ink)
            # Rounded cover tiles and the pale hip at the perimeter.
            width = .068 if i == 0 else .029
            if i == 0 or i % 2 == 0:
                if i == 0:
                    beam(a+up*.04, d+up*.04, width, lip, 6, caps=False)
                else:
                    across = (b-a).normalized()*width
                    face([a-across, a+up*width, d+up*width, d-across], slate)
                    face([a+up*width, a+across, d+across, d+up*width], "506472")
        for top, low, color in ((.01, -.064, slate), (-.064, -.155, timber),
                                (-.155, -.182, brass), (-.182, -.24, teal)):
            face([start+up*low, end+up*low, end+up*top, start+up*top], color)
        if i % 2 == 0:
            out = (end-start).normalized().cross(up)
            beam(start-up*.025, start-up*.025+out*.053, .057, brass if ornate else lip, 6)
            # Flower-shaped tile ends under the drip line.
            beam(start-up*.025+out*.053, start-up*.025+out*.065, .024, gold, 5)
    if ornate:
        a = at(0,0)
        out = (a-at(0,1)).normalized()
        b = a+out*.24+up*.08
        beam(a, b, .115, lip, 6, .081)
        beam(b, b+out*.06+up*.22, .081, brass, 6, .012)
        lantern(a-up*.08-out*.28, .93)


def hip_roof(y, width, depth, inner_w, inner_d, rise, lift):
    def vertex(side, t, h):
        w = width + (inner_w-width)*h
        d = depth + (inner_d-depth)*h
        u = 2*t-1
        x, z = ((w*u,d), (w,-d*u), (-w*u,-d), (-w,d*u))[side]
        return p(x, y+rise*h**1.72+lift*abs(u)**4*(1-h)**2, z)
    for side in range(4):
        roof(side, 36 if side%2 == 0 else 26, vertex)
    box(0, y+rise-.05, 0, 2*inner_w, .1, 2*inner_d, tile)


def bracket(base, direction):
    # Small stacked bracket sets, visible from underneath the eaves.
    for j, color in enumerate((timber, teal, red, teal)):
        depth = .1+j*.075
        origin = base+up*(j*.101)
        beam(origin-direction*.09, origin+direction*depth, .093, color, 4)
        if j%2:
            cross = direction.cross(up)*(.11+.066*j)
            beam(origin+direction*depth-cross, origin+direction*depth+cross, .07, brass, 4)


def facade(left, right, height, panels, entrance):
    delta = right-left
    normal = delta.normalized().cross(up)
    span = delta.length/panels
    def point(x, y, push=0):
        return left+delta*(x/panels)+up*y+normal*push
    def panel(x, w, bottom, top, push, color):
        face([point(x-w/2, bottom, push), point(x+w/2, bottom, push),
              point(x+w/2, top, push), point(x-w/2, top, push)], color)
    panel(panels/2, panels, 0, height, 0, timber)
    for index in range(panels):
        x = index+.5
        if entrance and index == panels//2:
            panel(x, 1.27, .0, height-.32, .04, ink)
            for sign in (-1, 1):
                panel(x+sign*.288, .551, .09, height-.42, .064, red)
                for level in (.32, .86, 1.31, 1.75):
                    for pos in (.12, .309, .48):
                        stud = point(x+pos*sign, level, .066)
                        beam(stud, stud+normal*.037, .034, brass, 6)
                knob = point(x+sign*.1, 1.08, .07)
                beam(knob, knob+normal*.088, .085, gold, 8, .063)
            continue
        width = .76
        low, high = .68, height-.49
        panel(x, .9, .11, height-.28, .016, red)
        panel(x, .77, .18, .56, .024, "83201a")
        panel(x, .81, low-.044, high+.04, .027, ink)
        panel(x, width, low, high, .031, rng.choice((glow, "ffcc74", "edac55")))
        for slot in range(-2, 3):
            panel(x+slot*width/6, .039/span, low, high, .041, ink)
        for y in [low+.14, low+.32, high-.14, high-.32]:
            panel(x, width, y-.023, y+.023, .046, timber)
        for sign in (-1,1):
            panel(x+sign*.398, .022/span, low-.055, high+.055, .05, brass)
    for y, color, radius in ((.07,ink,.094), (.6, timber,.052), (height-.38,teal,.077),
                             (height-.25, gold,.04), (height-.14,timber,.102)):
        if y == .6 and entrance:
            for start,end in [(0,panels//2-.13), (panels//2+1.13,panels)]:
                beam(point(start,y,.067),point(end,y,.067),radius,color,4)
        else:
            beam(point(0,y,.067),point(panels,y,.067),radius,color,4)
    for i in range(panels):
        origin = point(i,0,.146)
        if entrance and i in [panels//2, panels//2+1]:
            origin += delta.normalized() * (-.133 if i == panels//2 else .133)
        turned(origin, [(0,.155,stone), (.28,.155,stone), (.34,.116,brass),
                        (height-.62,.113,vermilion), (height-.56,.121,gold),
                        (height-.3,.128,red), (height-.19,.173,teal)], 8)
        bracket(origin+up*(height-.35), normal)


def balustrade(a, b, sections):
    for j in range(sections+1):
        base = a.lerp(b,j/sections)
        if j%3:
            beam(base,base+up*.62,.034,red,5)
        else:
            turned(base, [(0,.074,ink), (.62,.063,red), (.763,.084,ink),
                          (.816,.078,gold), (.908,.015,brass)], 6)
    for h, r, color in ((.14,.052,timber), (.54,.032,gold), (.68,.077,red)):
        beam(a+up*h, b+up*h, r, color)


def lodge():
    for y,w,h,d,c in ((-.04,7.94,.4,5.02,grey), (.22,7.78,.12,4.9,stone),
                      (.32,8.01,.1,5.17,pale), (4.31,6.84,.24,4.71,timber),
                      (4.455,6.89,.06,4.73,brass)):
        box(0,y,0,w,h,d,c)
    for i in range(3):
        box(0,.05+i*.121,3.002-.266*i,2.35-.12*i,.13,.42,(stone,pale,stone)[i])
    for level,(y,w,d,top) in enumerate(((.37,3.45,2.0,3.49),(4.485,2.65,1.59,6.94))):
        corners = [p(s*w,y,t*d) for s,t in ((-1,1),(1,1),(1,-1),(-1,-1))]
        for side, left in enumerate(corners):
            facade(left, corners[(side+1)%4], top-y, 3 if side%2 else 5, not (level or side))
        box(0, top-.038, 0, 2*w+.32, .146, 2*d+.32, ink)
        if level:
            corners = [p(s*3.33,y,t*2.28) for s,t in ((-1,1),(1,1),(1,-1),(-1,-1))]
            for i, v in enumerate(corners):
                balustrade(v,corners[(i+1)%4],15 if i%2==0 else 9)
    hip_roof(3.53,4.58,3.16,3.26,2.24,.79,.58)
    hip_roof(7.01,4.14,3.04,2.14,.072,2.24,.72)
    # Raised ridge, two inward-looking finials and gilt roof crest.
    beam(p(-2.17,9.27,0),p(2.17,9.27,0),.128,slate,8)
    beam(p(-2.17,9.37,0),p(2.17,9.37,0),.045,brass)
    for sign in (-1,1):
        a = p(1.94*sign,9.23,0)
        b = p(2.24*sign,9.51,0)
        c = p(2.34*sign,9.86,0)
        beam(a,b,.2,slate,7,.14)
        beam(b,c,.148,slate,7,.062)
        beam(c,c+p(-.14*sign,.15,0),.084,gold,6,.012)
        beam(b,b+p(-.31*sign,.124,0),.11,lip,6,.045)
        lantern(p(sign*1.52,3.43,2.36),.78)
        for depth in (-1,1):
            # Three small ceramic figures along each descending hip.
            for j in range(3):
                t = .135+.103*j
                crest = p((4.14-2*t)*sign,7.01+2.24*t**1.72+.72*(1-t)**2,
                          (3.04-2.968*t)*depth)
                turned(crest,[(0,.087,slate),(.124,.073,lip),(.174,.052,slate),
                               (.21,.064,lip),(.245,.025,brass)],5)
    turned(p(0,9.33,0), [(0,.19,slate),(.14,.12,brass),(.28,.163,gold),(.55,.02,brass)])
    box(0,2.95,2.223,2.41,.72,.25,brass)
    box(0,2.95,2.345,2.25,.564,.064,ink)
    finish("MistLodge",0,0)


def pavilion():
    # Six roof corners, with openings through the front and rear bays.
    origin = p(0,0,0)
    turned(origin, [(-.31,2.26,grey),(.035,2.26,stone),(.09,2.23,pale),
                    (.12,2.13,grey),(.18,2.13,stone)],6)
    rays = [p(sin((i+.5)*tau/6),0,cos((i+.5)*tau/6)) for i in range(6)]
    for i, ray in enumerate(rays):
        a,b = ray*1.87, rays[i-1]*1.87
        turned(a, [(.18,.184,grey),(.39,.184,stone),(.49,.12,pale),(.58,.12,brass),
                   (2.69,.114,red),(2.75,.135,gold),(3.11,.138,red)],10)
        if i%3:
            balustrade(a+up*.18,b+up*.18,6)
            beam(.89*a+up*.56,.89*b+up*.56,.16,timber,4)
        for y,r,c in ((2.88,.085,teal),(3.0,.084,brass),(3.12,.13,red)):
            beam(a+up*y,b+up*y,r,c)
        bracket(a+up*2.95,ray)
        for v in (b,rays[(i+1)%6]*1.87):
            beam(a+up*2.41,a.lerp(v,.26)+up*2.89,.07,timber,5)
    def vertex(side,t,h):
        ray = rays[side-1].lerp(rays[side],t)
        return ray*(2.91-2.85*h)+up*(3.31+1.83*h**1.76+.5*abs(2*t-1)**4*(1-h)**2)
    for i in range(6):
        roof(i,12,vertex)
    turned(up*5.03,[(0,.24,tile),(.16,.24,slate),(.27,.12,brass),(.39,.19,gold),
                    (.54,.083,brass),(.61,.118,gold),(.91,.013,brass)])
    finish("MaplePavilion",9,0)


def temple_wall():
    rust = "bf4a30"
    box(0,-.03,0,6,.71,.54,grey)
    box(0,.367,0,6,.105,.58,stone)
    box(0,2.64,0,6,.185,.54,timber)
    box(0,2.53,0,6,.064,.52,pale)
    for x in (-2,2):
        box(x,1.46,0,2,2.082,.44,rust)
    box(0,.46,0,2,.084,.44,rust)
    box(0,2.46,0,2,.084,.44,rust)
    # The round window is an actual opening, including the stone reveal.
    def ring(angle,r,z):
        return p(cos(angle)*r, 1.46+sin(angle)*r, z)
    for i in range(24):
        a,b = i*tau/24,(i+1)*tau/24
        def square(angle,z):
            return ring(angle,.96/max(abs(sin(angle)),abs(cos(angle))),z)
        for sign in (-1,1):
            z = .22*sign
            row = [ring(a,.71,z),square(a,z),square(b,z),ring(b,.71,z)]
            # Use a one-unit half width at the sides of the square reveal.
            for k in (1,2):
                row[k].x /= .96
            face(row if sign>0 else row[::-1],rust)
            beam(ring(a,.713,z),ring(b,.713,z),.088,pale,6,caps=False)
            beam(ring(a,.63,z),ring(b,.63,z),.038,grey,6,caps=False)
        face([ring(a,.618,.22),ring(b,.618,.22),ring(b,.618,-.22),ring(a,.618,-.22)],stone)
    for i in range(8):
        a,b = i*tau/8,(i+1)*tau/8
        c = (a+b)/2
        for j in (a,b):
            beam(ring(j,.24,0),ring(c,.705,0),.03,timber,6)
        beam(ring(a,.24,0),ring(b,.24,0),.028,brass,6)
    for sign in (-1,1):
        def tile_at(x,t):
            return p(x,2.694+.34*t*t,.47*sign*(1-t))
        for i in range(24):
            x = i/4-3
            for j in (0,.5):
                row = [tile_at(x,j),tile_at(x+.25,j),tile_at(x+.25,j+.5),tile_at(x,j+.5)]
                face(row if sign>0 else row[::-1],tile if i%3 else slate)
                beam(row[0],row[3],.049,slate,5)
        beam(tile_at(-3,0),tile_at(3,0),.083,ink)
    beam(p(-3,3.04,0),p(3,3.04,0),.094,slate,8)
    finish("TempleWall",16,0)


def lamp():
    turned(p(0,0,0),[(-.21,.32,grey),(.083,.31,grey),(.16,.24,stone),(.19,.25,pale),
                     (.26,.119,stone),(.69,.099,stone),(.76,.182,grey),(.81,.31,stone),
                     (.88,.31,pale),(.92,.24,grey)],6)
    turned(up*.91,[(0,.194,gold),(.31,.197,"ffde81")],6)
    for i in range(6):
        base = p(.219*sin((i+.5)*tau/6),.898,.219*cos((i+.5)*tau/6))
        beam(base,base+up*.324,.041,grey,4)
    turned(up*1.19,[(0,.247,grey),(.05,.324,stone),(.082,.394,grey),(.132,.392,pale),
                    (.183,.182,stone),(.295,.093,grey),(.325,.093,pale),
                    (.395,.041,stone)],6)
    finish("StoneLamp",-6,0)


def tablet():
    # A rough-cut stele, planar on its south face to receive the game's title.
    outline = [(-.68,-.28),(.7,-.28),(.68,.19),(.565,.52),(.585,1.39),
               (.509,1.93),(.46,2.11),(.238,2.29),(-.203,2.19),(-.45,1.917),
               (-.558,1.58),(-.53,1.22),(-.619,.62)]
    layers = []
    for depth,w,h in ((-.43,.72,.85),(-.243,1,1),(.16,1,1),(.3,.804,.913)):
        layers.append([p(x*w,(y-1.08)*h+1.08,depth) for x,y in outline])
    face(layers[0][::-1],grey)
    for depth in range(3):
        a,b = layers[depth],layers[depth+1]
        for i in range(len(a)):
            colors = ("958d7a","bdb192","868276","a79c87") if depth<2 else ("cec1a3","b7ae97","c1ba9f")
            face([a[i-1],a[i],b[i],b[i-1]],rng.choice(colors))
    face(layers[-1],"d4c7a7")
    for i in range(28):
        x,y = rng.uniform(-.41,.41),rng.uniform(.065,.49)
        width = rng.uniform(.017,.131)
        face([p(x,y,.306),p(x+width,y+.028,.306),p(x,y+rng.uniform(.045,.124),.306)],
             rng.choice(("9b9b6b","bdb695","ada581")))
    for i in range(5):
        base = p(rng.choice((-1,1))*rng.uniform(.37,.56),-.06,rng.uniform(.16,.29))
        turned(base, [(0,.22,grey),(.18,.18,stone),(.23,.11,"827d5f")],5)
    finish("Tablet",-8,0)


def pagoda():
    turned(p(0,0,0),[(-.38,1.09,grey),(.19,1.09,stone),(.23,1.04,pale),
                     (.29,.94,stone),(.39,.89,grey),(.47,.98,pale),
                     (.54,.89,stone),(.72,.72,stone),(.78,.82,pale)],8)
    h = .78
    for i in range(5):
        s = 1-.106*i
        body = 1.21 if not i else .72
        turned(up*h,[(d*s,r*s,c) for d,r,c in [(0,.72,grey),(.09,.72,stone),(.19,.623,pale),
                         (body-.09,.608,"b9ad94"),(body,.675,stone),(body+.045,.78,grey),
                         (body+.16,.98,stone),(body+.196,1.08,grey),(body+.26,1.08,pale),
                         (body+.34,.74,stone),(body+.44,.58,grey)]])
        for j in range(8):
            out = p(sin(j*tau/8),0,cos(j*tau/8))
            side = up.cross(out)
            center = out*(.59*s)+up*h
            def port(x,y):
                return center+side*x*s+up*y*s
            face([port(-.132,.213),port(.132,.213),port(.132,body-.29),port(0,body-.149),
                  port(-.132,body-.29)],ink)
            if not i:
                for k in (-1,1):
                    beam(port(k*.188,.219),port(k*.188,.917),.042,stone)
                beam(port(0,.228),port(0,.741),.062,brass,7,.032)
        h += (body+.44)*s
    turned(up*h,[(0,.34,grey),(.118,.28,pale),(.214,.185,stone),(.3,.26,pale),(.44,.155,stone),
                 (.49,.208,grey),(.59,.083,brass),(.69,.126,gold),(.93,.019,brass)])
    finish("StonePagoda",-11,0)


def pine():
    # Weather-bent limbs with broken silhouettes, dark undersides and sunlit tips.
    bark, bark_light = "493127","624234"
    def twig(a,b,r0,r1):
        beam(a,b,r0,rng.choice((bark,bark,bark_light)),7,r1)
    def pad(origin,radius):
        rays = [p(sin(i*tau/10),rng.uniform(-.077,.07),cos(i*tau/10))
                *radius*rng.uniform(.76,1.22) for i in range(10)]
        lower = [origin+v*.69-up*(.19*radius) for v in rays]
        edge = [origin+v for v in rays]
        high = [origin+v*.54+up*(.25*radius) for v in rays]
        center = origin+up*(.355*radius)
        for i,outer in enumerate(edge):
            face([origin-up*(radius*.26),lower[i],lower[i-1]],"18342d")
            face([lower[i-1],lower[i],outer,edge[i-1]],rng.choice(("19382d","204638","244932")))
            face([edge[i-1],outer,high[i],high[i-1]],rng.choice(("2c5638","446235","294c35","3d603a")))
            face([high[i-1],high[i],center],rng.choice(("567436","708441","63843c","456137")))
            for j in (-1,1):
                side = (edge[i-1]-outer)*.28*j
                face([outer+side,outer-side,outer+up*(.17*radius)+rays[i]*rng.uniform(.07,.33)],
                     rng.choice(("4e7336","2f5236","66813b")))
    for j in range(7):
        direction = p(sin(j*tau/7),0,cos(j*tau/7))
        twig(up*.4,direction*.65-up*.15,.2,.074)
    trunk = [p(0,-.25,0),p(.123,.57,.034),p(.61,1.77,-.09),p(.53,2.21,-.15),
             p(-.13,2.84,-.24),p(-.34,3.61,.04),p(-.23,3.99,.19),p(.38,4.73,.21),
             p(.55,5.18,-.09),p(.4,5.68,-.1)]
    # Share each bend's cross section to keep the trunk continuous.
    previous = []
    for i, origin in enumerate(trunk):
        tangent = (trunk[min(i+1,len(trunk)-1)]-trunk[max(i-1,0)]).normalized()
        horizontal = tangent.cross(p(0,0,1)).normalized()
        vertical = tangent.cross(horizontal)
        ring = [origin+(horizontal*cos(j*tau/9)+vertical*sin(j*tau/9))*(.371-i*.032)
                for j in range(9)]
        if previous:
            for j in range(9):
                face([previous[j-1],previous[j],ring[j],ring[j-1]],bark_light if j%3==1 else bark)
        else:
            face(ring[::-1],bark)
        previous = ring
    face(previous,bark)
    for i,(index,angle,length,radius) in enumerate(((2,1.49,2.46,.96),(3,3.481,1.73,.84),
             (4,-1.26,2.57,.98),(5,.18,1.43,.74),(5,-2.9,1.3,.71),(6,1.61,1.92,.83),
             (7,-1.42,1.32,.815),(8,2.48,1.13,.715),(9,.73,.61,.67))):
        ray = p(sin(angle),0,cos(angle))
        side = up.cross(ray)
        a = trunk[index]
        b = a+ray*(length*.55)+up*.13
        c = a+ray*length+up*.41+side*.21
        twig(a,b,.145-i*.009,.08)
        twig(b,c,.09,.051)
        for j in (-1,0,1):
            point = c if j==0 else b.lerp(c,.47)+side*(radius*.82*j)
            top = point+up*rng.uniform(.21,.55)
            twig(c if j==0 else b,top,.065,.029)
            pad(top,radius*rng.uniform(.62,1.06))
    finish("OldPine",-17,0)


def build():
    lodge()
    pavilion()
    temple_wall()
    lamp()
    tablet()
    pagoda()
    pine()
    bpy.context.view_layer.update()
    # Make the saved file open on the whole kit in vertex color mode.
    for screen in bpy.data.screens:
        for area in screen.areas:
            if area.type == "VIEW_3D":
                space = area.spaces.active
                space.shading.color_type = "VERTEX"
                space.region_3d.view_location = p(0,3,0)
                space.region_3d.view_distance = 28
                space.region_3d.view_rotation = p(0,-.42,-1).to_track_quat("-Z","Y")
    bpy.ops.wm.save_as_mainfile(filepath=str(ROOT/"blender/luoxia.blend"), compress=True)
    bpy.ops.export_scene.gltf(filepath=str(ROOT/"models/luoxia.glb"), export_format="GLB",
                              export_apply=True, export_vertex_color="MATERIAL", export_animations=False)


if __name__ == "__main__":
    build()

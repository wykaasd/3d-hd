import bpy
from math import sin, cos, tau
from mathutils import Vector
from pathlib import Path

root = Path(__file__).resolve().parents[1]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.preferences.filepaths.save_version = 0
groups = {}
bones = {}
layer = "body"
joint = "Chest"
ink = "141322"
hair = "232135"
shine = "494763"
skin = "efb684"
shade = "bd7251"
red = "a12032"
silk = "ef4935"
brass = "da9952"
gold = "ffda84"
ivory = "edd9bb"
boots = "302439"
wrap = "86503f"

def location(left, height, depth):
    return Vector((left, -depth, height))

def bone(name, parent, left, height, depth=0):
    global joint
    joint = name
    bones[name] = (parent,location(left,height,depth))

def panel(points, tone):
    verts, polygons, paints, indices = groups.setdefault(layer,([],[],[],{}))
    start = len(verts)
    verts.extend(points)
    polygons.append(list(range(start,len(verts))))
    tint = tuple((int(tone[index:index+2],16)/255)**2.2 for index in (0,2,4))+(1.,)
    paints.extend([tint]*len(points))
    indices.setdefault(joint,[]).extend(range(start,len(verts)))

def loft(rows, tone, sides=14):
    previous = None
    for number,(left,height,depth,width,span) in enumerate(rows):
        ring = [location(left+width*sin(tau*step/sides),height,depth+span*cos(tau*step/sides)) for step in range(sides)]
        if previous is None:
            panel(ring[::-1],tone)
        else:
            for step in range(sides):
                panel([previous[step-1],previous[step],ring[step],ring[step-1]],tone)
        previous=ring
    panel(previous,tone)

def oval(left,height,depth,width,tall,span,tone):
    loft([(left,height+tall*shift,depth,width*amount,span*amount) for shift,amount in [(-1,.18),(-.68,.76),(-.19,1),(.27,.97),(.72,.74),(1,.21)]],tone)

def band(left,height,depth,width,tall,span,tone):
    loft([(left,height-tall*.5,depth,width,span),(left,height+tall*.5,depth,width,span)],tone)

def stroke(path, tone, sides=7):
    previous=None
    for index,entry in enumerate(path):
        center=location(*entry[:3])
        tangent=location(*path[min(index+1,len(path)-1)][:3])-location(*path[max(index-1,0)][:3])
        across=tangent.cross(Vector((0,1,0)))
        if across.length<.0001: across=Vector((1,0,0))
        across.normalize()
        normal=tangent.normalized().cross(across)
        ring=[center+across*entry[3]*cos(step*tau/sides)+normal*entry[-1]*sin(step*tau/sides) for step in range(sides)]
        if previous is None: panel(ring[::-1],tone)
        else:
            for step in range(sides): panel([previous[step-1],previous[step],ring[step],ring[step-1]],tone)
        previous=ring
    panel(previous,tone)

def strip(points,depth,tone):
    panel([location(left,height,depth) for left,height in points],tone)

bone("Root",None,0,0)
bone("Chest","Root",0,1.01)
band(0,1.594,0,.092,.245,.084,shade)
bone("Head","Chest",0,1.625,.01)
loft([(0,1.648,.084,.038,.059),(0,1.682,.045,.111,.118),(0,1.755,.027,.174,.155),(0,1.855,.016,.194,.17),(0,1.968,.003,.19,.172),(0,2.042,-.012,.127,.14)],skin,24)
oval(0,1.774,.181,.015,.026,.021,"df9868")
stroke([(-.039,1.717,.173,.002),(-.006,1.722,.178,.005),(.039,1.719,.173,.002)],"733d3b")
for side in [-1,1]:
    oval(side*.182,1.794,.001,.032,.053,.034,skin)
    oval(side*.192,1.797,.026,.018,.035,.012,shade)
    def facial(points,depth,tone):
        panel([location(side*left,high,depth-left*.32) for left,high in points],tone)
    facial([(.022,1.869),(.085,1.887),(.14,1.882),(.102,1.875),(.032,1.854)],.207,ink)
    facial([(.041,1.797),(.081,1.787),(.118,1.802),(.088,1.793)],.199,"c18065")
    layer="eyes"
    facial([(.028,1.815),(.059,1.83),(.119,1.836),(.105,1.807),(.056,1.803)],.207,"fff0d7")
    facial([(.053,1.827),(.095,1.835),(.09,1.805),(.07,1.802),(.056,1.806)],.209,"301e26")
    facial([(.062,1.816),(.084,1.819),(.082,1.806),(.064,1.806)],.21,"955024")
    facial([(.062,1.824),(.072,1.824),(.072,1.816),(.062,1.816)],.212,"fff3cc")
    facial([(.023,1.813),(.05,1.837),(.118,1.843),(.138,1.852),(.114,1.829),(.054,1.822)],.214,ink)
    layer="blink"
    facial([(.024,1.815),(.108,1.821),(.125,1.829),(.107,1.81),(.042,1.807)],.207,ink)
    layer="body"
loft([(0,1.654,-.085,.099,.075),(0,1.766,-.089,.188,.13),(0,1.905,-.057,.224,.217),(0,1.999,-.015,.23,.221),(0,2.067,-.025,.188,.184),(0,2.113,-.049,.098,.101),(0,2.125,-.06,.026,.023)],hair,20)
for side in [-1,1]:
    for index in range(4):
        offset=index*.039
        stroke([(side*.07,2.084,-.065+offset,.052,.055),(side*(.18+index*.01),2.-offset*.25,-.09+offset*1.6,.051,.054),(side*(.207-index*.01),1.876,-.141+offset*2.18,.043,.044),(side*(.217-index*.013),1.693+offset,-.172+offset*2.42,.004)],ink if index%2==0 else hair)
    stroke([(side*.183,1.965,.112,.045),(side*.179,1.847,.106,.043),(side*.167,1.689,.091,.004)],ink)
    stroke([(side*.166,2.049,.091,.009),(side*.212,1.975,.1,.014),(side*.194,1.899,.117,.001)],shine)
for index,(start,mid,end,tip) in enumerate([(-.1,-.161,-.184,1.818),(-.083,-.102,-.149,1.882),(-.041,-.061,-.097,1.913),(.024,.029,-.033,1.84),(.062,.091,.066,1.914),(.084,.122,.16,1.849),(.094,.176,.193,1.784)]):
    depth=.196-.37*abs(mid)
    stroke([(start,2.081,.036,.049,.049),(mid,2.015,depth,.066,.048),(mid,1.958,depth+.009,.054,.044),(end,tip,.217-.38*abs(end),.002)],hair if index%2 else ink)
    stroke([(start,2.078,.116,.003),(mid,2.014,depth+.048,.011),(mid,1.989,depth+.056,.002)],shine)
oval(0,2.117,-.136,.101,.085,.09,ink)
band(0,2.099,-.135,.117,.048,.103,red)
stroke([(-.165,2.101,-.138,.01),(.156,2.118,-.135,.013)],brass)
oval(.157,2.119,-.135,.022,.021,.023,gold)
band(0,2.108,-.135,.119,.012,.104,gold)
bone("Tail","Head",0,2.125,-.17)
for side in [-1,0,1]:
    stroke([(0,2.14,-.172,.052),(side*.044,2.151,-.272,.066),(side*.065,2.022,-.341,.059),(side*.067,1.834,-.363,.052),(side*.045,1.56+side*.069,-.455,.002)],ink if side else hair)
bone("Ribbon","Tail",0,2.132,-.216)
for side in [-1,1]:
    stroke([(0,2.134,-.215,.021),(side*.137,2.04,-.286,.043,.013),(side*.211,1.871,-.354,.043,.011),(side*.298,1.747,-.462,.046,.011),(side*.357,1.622+side*.052,-.68,.019)],red if side<0 else silk)

for side,tag in [(-1,"Left"),(1,"Right")]:
    hip=side*.115
    ankle=side*.139
    bone("Thigh"+tag,"Root",hip,.967)
    loft([(ankle,.485,.01,.083,.084),(ankle,.584,.014,.11,.109),(hip,.84,0,.124,.123),(hip,1.,0,.116,.113)],"303248")
    bone("Shin"+tag,"Thigh"+tag,ankle,.538,.014)
    loft([(ankle,.13,0,.062,.063),(ankle,.27,-.012,.073,.088),(ankle,.407,-.01,.102,.112),(ankle,.49,.01,.101,.103),(ankle,.584,.014,.08,.093)],boots)
    for step in range(6):
        band(ankle,.208+step*.042,-.006,.071+step*.006,.04,.085+step*.006,["655354","9e8770","7a685f"][step%3])
    band(ankle,.465,.007,.108,.041,.112,ink)
    bone("Foot"+tag,"Shin"+tag,ankle,.121)
    loft([(ankle,.014,.041,.09,.161),(ankle,.057,.045,.094,.172),(ankle,.103,.036,.091,.152),(ankle,.178,0,.075,.082),(ankle,.222,0,.077,.08)],boots)
    band(ankle,.037,.047,.095,.026,.174,"b89368")
    band(ankle,.141,.004,.083,.041,.101,wrap)
    shoulder=side*.267
    hand=side*.337
    bone("Arm"+tag,"Chest",shoulder,1.469)
    bone("Wrist"+tag,"Arm"+tag,hand,1.169,-.022)
    loft([(hand,.923,.021,.069,.077),(hand,1.117,-.015,.086,.082),(hand,1.219,-.025,.093,.084)],wrap)
    for level in range(3):
        band(hand,.951+level*.072,.012-level*.014,.078+level*.006,.034,.087,ink if level==1 else brass)
    oval(hand,.871,.043,.066,.095,.067,skin)
    oval(hand-side*.043,.9,.083,.032,.053,.031,skin)
    band(hand,.924,.032,.073,.033,.078,boots)
    bone("Hem"+tag,"Chest",side*.105,1.04)
for layer,cloth,dark,accent,hem in [
    ("linen","316d80","1a354c","9ac1bd",.739),
    ("jade","4a998c","154358","efdfa5",.586),
    ("ember","88323c","322037","f3a05a",.755)]:
    joint="Chest"
    stroke([(-.15,1.471,-.122,.014),(-.06,1.301,-.168,.011),(.088,1.11,-.146,.011)],accent)
    stroke([(.204,1.268,.091,.009),(.144,1.219,.122,.012),(.012,1.169,.145,.004)],dark)
    stroke([(-.207,1.283,.085,.004),(-.131,1.218,.127,.009),(-.073,1.168,.143,.002)],dark)
    loft([(0,.967,0,.208,.141),(0,1.13,0,.188,.135),(0,1.387,0,.252,.161),(0,1.478,0,.279,.148),(0,1.533,0,.214,.12),(0,1.56,0,.088,.092)],cloth,18)
    band(0,1.556,0,.123,.083,.11,dark)
    strip([(-.078,1.514),(.071,1.514),(.026,1.388)],.16,ivory)
    stroke([(-.115,1.571,.102,.037),(-.055,1.472,.149,.037),(.055,1.333,.163,.036)],dark)
    stroke([(.124,1.571,.098,.039),(.067,1.463,.153,.04),(-.053,1.289,.162,.04),(-.162,1.127,.102,.033)],dark)
    stroke([(.106,1.574,.132,.013),(.053,1.463,.193,.012),(-.063,1.289,.203,.011),(-.177,1.13,.126,.011)],accent)
    stroke([(-.09,1.551,.143,.009),(-.045,1.471,.189,.009),(.004,1.418,.192,.008)],accent)
    for side,tag in [(-1,"Left"),(1,"Right")]:
        shoulder=side*.265
        hand=side*.337
        joint="Arm"+tag
        loft([(hand,1.122,-.024,.092,.102),(hand,1.207,-.02,.122,.129),(shoulder,1.458,0,.113,.135),(shoulder,1.515,0,.079,.091),(shoulder,1.54,0,.026,.027)],cloth)
        band(hand,1.154,-.022,.118,.063,.125,dark)
        band(hand,1.193,-.022,.123,.017,.13,accent)
        if layer=="ember":
            oval(shoulder+side*.021,1.449,0,.121,.107,.15,dark)
            band(shoulder+side*.021,1.423,0,.126,.034,.158,brass)
        joint="Hem"+tag
        lower=hem-.042*side
        loft([(side*.144,lower,.006,.145,.185),(side*.134,.867,0,.143,.185),(side*.094,1.022,0,.122,.151),(side*.09,1.084,0,.126,.141)],cloth)
        band(side*.144,lower+.025,.006,.149,.054,.19,dark)
        band(side*.144,lower+.058,.006,.15,.015,.189,accent)
        if layer=="jade":
            stroke([(side*.13,1.,-.111,.066),(side*.2,.61,-.19,.08),(side*.22,.406,-.254,.016)],dark)
layer="body"
joint="Chest"
band(0,1.064,0,.223,.137,.16,boots)
for high in [1.008,1.119]: band(0,high,0,.225,.015,.163,brass)
band(0,1.057,0,.228,.052,.164,red)
oval(.023,1.06,.17,.058,.057,.017,brass)
oval(.023,1.06,.19,.035,.035,.011,"52ae9c")
oval(-.189,.98,.102,.079,.104,.081,"76402c")
band(-.189,1.012,.102,.084,.029,.084,"bd854e")
oval(-.189,1.005,.187,.016,.016,.01,gold)
bone("Sash","Chest",.142,1.036,.14)
stroke([(.14,1.05,.138,.039,.018),(.189,.913,.195,.041,.016),(.194,.748,.212,.027,.013),(.133,.635,.194,.014,.009)],red)
joint="Chest"
layer="pack"
loft([(0,.96,-.273,.161,.134),(0,1.555,-.292,.244,.191)],"93522d")
for row in range(11):
    band(0,.991+.055*row,-.274-.0017*row,.176+.0077*row,.038,.147+.0056*row,"dc9748" if row%2 else "c27b40")
for side in [-1,1]:
    stroke([(side*.165,1.121,.086,.024),(side*.191,1.403,.129,.023),(side*.209,1.527,.033,.025),(side*.196,1.474,-.243,.023)],wrap)
for step in range(12):
    angle=step*tau/12
    stroke([(.167*sin(angle),.966,-.273+.141*cos(angle),.012),(.25*sin(angle),1.557,-.292+.2*cos(angle),.015)],"6d3c2b")
    stroke([(.085*sin(angle),1.529,-.29+.068*cos(angle),.012),(.19*sin(angle),1.61,-.29+.135*cos(angle),.045),(.273*sin(angle),1.695+.064*cos(3*angle),-.29+.164*cos(angle),.001)],["82a940","4a7a43"][step%2])
for layer,metal,edge in [("wood","a26233","e7aa61"),("sword","243653","98dbdf")]:
    stroke([(.284,.49,-.816,.019),(.28,.531,-.779,.044),(.254,1.09,.089,.048)],metal)
    stroke([(.254,1.09,.089,.032),(.264,1.25,.333,.029)],boots)
    stroke([(.254,1.18,.029,.024),(.254,1.,.15,.024)],brass)
    for index in range(6):
        center=location(.259,1.102+index*.027,.111+index*.042)
        stroke([(.259,center.z,-center.y,.035),(.259,center.z+.009,-center.y+.014,.035)],edge)
    oval(.265,1.26,.345,.043,.042,.043,brass)

skeleton=bpy.data.armatures.new("AheSkeleton")
actor=bpy.data.objects.new("AheRig",skeleton)
bpy.context.collection.objects.link(actor)
bpy.context.view_layer.objects.active=actor
actor.select_set(True)
bpy.ops.object.mode_set(mode='EDIT')
for name,(parent,head) in bones.items():
    part=skeleton.edit_bones.new(name)
    part.head=head
    part.tail=head+Vector((0,0,.105))
    if parent: part.parent=skeleton.edit_bones[parent]
bpy.ops.object.mode_set(mode='OBJECT')
material=bpy.data.materials.new("SilkAndInk")
material.use_nodes=True
shader=material.node_tree.nodes.get("Principled BSDF")
shader.inputs["Roughness"].default_value=.93
pigment=material.node_tree.nodes.new("ShaderNodeVertexColor")
pigment.layer_name="Pigment"
material.node_tree.links.new(pigment.outputs["Color"],shader.inputs["Base Color"])
for name,(vertices,faces,colors,weights) in groups.items():
    mesh=bpy.data.meshes.new(name)
    mesh.from_pydata(vertices,[],faces)
    mesh.update()
    paint=mesh.color_attributes.new(name="Pigment",type='BYTE_COLOR',domain='POINT')
    paint.data.foreach_set("color",[channel for color in colors for channel in color])
    mesh.materials.append(material)
    node=bpy.data.objects.new(name,mesh)
    bpy.context.collection.objects.link(node)
    node.parent=actor
    for part,indices in weights.items(): node.vertex_groups.new(name=part).add(indices,1.,"REPLACE")
    node.modifiers.new("Binding","ARMATURE").object=actor
bpy.ops.export_scene.gltf(filepath=str(root/"models/ahe.glb"),export_format="GLB",export_animations=False,export_skins=True)
for node in actor.children: node.hide_set(node.name not in ["body","eyes","linen"])
bpy.ops.wm.save_as_mainfile(filepath=str(root/"blender/ahe.blend"))

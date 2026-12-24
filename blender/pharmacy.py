from pathlib import Path
exec(compile(Path(__file__).with_name("interior_parts.py").read_text(encoding="utf-8"),"interior_parts.py","exec"))box(0,-.21,0,12.66,.37,8.62,ink)
for row in range(22):
    depth=(row-10.5)*.38
    left=-6.2
    while left<6.19:
        width=min(random.uniform(1.51,3.65),6.2-left)
        box(left+width*.5,-.026,depth,width-.012,.052,.369,random.choice(timber))
        left+=width
for side in [-1,1]:
    box(side*6.16,.057,0,.25,.16,8.53,walnut)
    box(0,.057,side*4.13,12.55,.16,.17,walnut)
box(0,.013,1.2,4.18,.024,3.42,"812b2c")
for border,color in [(.046,brass),(.093,ink),(.178,bronze),(.222,gold)]:
    for side in [-1,1]:
        box(side*(2.09-border),.029,1.2,.026,.009,3.42-2*border,color)
        box(0,.029,1.2+side*(1.71-border),4.18-2*border,.009,.028,color)
for index in range(46):
    for side in [-1,1]:
        box((index-22.5)*.088,.014,1.2+side*1.775,.036,.02,.124,"cd9758")
for index in range(16):
    angle=index*pi/8
    axis=point(cos(angle),0,sin(angle))
    tangent=point(-sin(angle),0,cos(angle))
    center=point(0,.033,1.2)
    face([center+axis*.22,center+axis*.68+tangent*.123,center+axis*(1.25 if index%2 else .94),center+axis*.68-tangent*.123],bronze if index%2 else "bf6840")
post(0,.029,1.2,.012,.244,brass)
post(0,.041,1.2,.008,.185,walnut)
section="North"
box(0,2.55,-4.21,12.5,5.1,.24,"d9be95")
for level in [.16,.82,4.45,4.91]:
    box(0,level,-4,12.52,.181,.32,walnut)
for side in [-1,1]:
    for across in [1.93,5.89]:
        post(side*across,0,-3.91,5.1,.149,lace)
        for high in [.18,4.06,4.44]: post(side*across,high,-3.91,.109,.18,bronze)
    center=side*3.903
    box(center,2.02,-3.78,3.67,3.86,.57,ink)
    for row in range(8):
        for column in range(7):
            left=center+(column-3)*.5
            high=.454+row*.424
            depth=-3.452+(.127 if random.random()<.036 else 0)
            box(left,high,depth,.465,.391,.197,random.choice(timber))
            box(left,high+.058,depth+.107,.26,.111,.025,"e9c58e")
            for shift in [-.057,.017,.076]:
                box(left+shift,high+.059,depth+.123,.027,.056,.008,walnut)
            post(left,high-.105,depth+.143,.066,.036,brass)
    for high in [.183,3.75,3.85]:
        box(center,high,-3.719,3.78,.092,.969,cedar if high!=3.75 else gold)
    for column in range(8):
        pot(center+(column-3.5)*.438,3.9,-3.68,random.uniform(.37,.59),random.choice(ceramics))
    lantern(side*2.17,3.51,-2.66,.93)
    lantern(side*5.55,3.17,-2.99,.77)
    box(side*1.653,2.37,-3.67,.38,2.73,.123,"692326")
    for high in [1.05,3.69]: box(side*1.653,high,-3.59,.405,.038,.04,gold)
for radius,color,thick in [(1.369,cedar,.117),(1.258,gold,.026),(1.21,walnut,.035)]:
    ring(0,2.32,-3.94,radius,thick,color)
for offset in [-1.06,-.94,.94,1.06]:
    box(offset,2.32,-3.934,.045,2*math.sqrt(1.49-offset*offset),.08,walnut)
for high in [1.49,3.15]: box(0,high,-3.926,1.92,.046,.059,walnut)
for width,height,depth,color in [(3.36,.978,-3.724,walnut),(3.217,.865,-3.631,brass),(3.138,.771,-3.6,jade)]:
    box(0,4.117,depth,width,height,.115,color)

for side in [-1,1]:
    section="West" if side<0 else "East"
    box(6.19*side,2.38,0,.24,4.76,8.47,"d9ae7c")
    for level in [.27,1.02,4.11,4.53]:
        box(6*side,level,0,.297,.14,8.33,walnut)
    for depth in [-3.9,-.92,2.36,4.]:
        post(6*side,.03,depth,4.68,.17,cedar)
    box(side*5.99,2.54,.72,.169,2.86,3.11,"ffd37c")
    for column in range(13):
        box(side*5.877,2.55,-.75+column*.245,.082,2.96,.045,lace)
    for high in [1.17,1.42,1.62,2.72,3.46,3.76,4.]:
        box(side*5.84,high,.71,.094,.05,3.11,cedar)
    for high in [.13,.85,1.61,2.37,3.13,3.89]:
        box(side*5.66,high,-2.34,.82,.103,2.5,cedar)
        for col in range(4):
            pot(side*5.61,high+.055,-3.18+col*.572,random.uniform(.39,.68),random.choice(ceramics))
    lantern(side*5.25,3.26,1.93,.94)
    plant(side*5.33,3.22,1.29)
section="South"
for side in [-1,1]:
    box(side*3.7,2.41,4.17,5.02,4.82,.2,"dab487")
    box(side*3.7,2.78,4.02,4.35,2.37,.164,"ffd37c")
    for index in range(16):
        box(side*(1.62+index*.28),2.78,3.91,.066,2.38,.069,walnut)
    for high in [1.56,1.86,3.5,3.93]:
        box(side*3.7,high,3.86,4.63,.082,.08,walnut)
    post(side*1.25,0,4,4.71,.19,cedar)
    lantern(side*1.57,2.85,3.56,.84)
box(0,4.2,4.02,12.47,.57,.39,walnut)

section="Counter"
box(0,.515,-1.48,6.35,1.03,1.029,walnut)
for side in [-1,1]:
    for column in range(3):
        left=side*(.52+column*1.036)
        box(left,.515,-.945,.959,.738,.069,bronze)
        box(left,.515,-.903,.902,.675,.037,teal if column==0 else lace)
        for sign in [-1,1]:
            beam(point(left,.719,-.877),point(left+.241*sign,.512,-.877),.014,brass)
            beam(point(left,.303,-.877),point(left+.241*sign,.512,-.877),.014,brass)
        box(left,.506,-.864,.071,.072,.048,gold)
for level,color in [(.12,ink),(.925,brass),(1.03,cedar),(1.119,bronze)]:
    box(0,level,-1.476,6.65,.089,1.186,color)
books(-1.43,1.17,-1.42,3)
for side in [-1,1]:
    box(.55+.194*side,1.171,-1.38,.374,.027,.54,ivory)
    for line in range(5):
        box(.55+(.062+.068*line)*side,1.19,-1.38,.018,.01,.426,ink)
for column in range(3):
    pot(-2.93+column*.41,1.17,-1.41,.68-column*.11,ceramics[column])
post(1.64,1.17,-1.51,.438,.14,jade)
for index in range(6):
    beam(point(1.64,1.54,-1.51),point(1.64+random.uniform(-.18,.18),2.02+random.random()*.26,-1.51+random.uniform(-.12,.12)),.022,cedar)
post(2.57,1.17,-1.56,.09,.283,walnut)
post(2.57,1.25,-1.56,.885,.032,brass)
beam(point(2.12,2.12,-1.56),point(3.02,2.12,-1.56),.034,brass)
for left in [2.16,2.98]:
    for shift in [-.183,.183]: beam(point(left,2.12,-1.56),point(left+shift,1.64,-1.56),.009,gold)
    beam(point(left,1.58,-1.56),point(left,1.64,-1.56),.09,brass,16,.206)
section="Fixtures"
table(-4.34,.57,2.33,1.19)
books(-4.98,1.,.41,5)
books(-4.61,1.,.91,2)
box(-4.012,1.021,.554,.631,.04,.858,paper)
for line in range(6):
    box(-4.25+.083*line,1.05,.547,.018,.012,.569,cedar)
pot(-3.43,1,.344,.49,jade)
post(-4.16,0,1.91,.51,.201,walnut)
post(-4.16,.51,1.91,.12,.398,lace)
plant(-5.21,-.6,1.19)
table(4.44,.008,2.28,1.11)
for index,tone in enumerate([["648529","97b64e"],["bc4328","e86623"]]):
    herbs(3.94+index*.942,1.,0,tone)
for index in range(5):
    left=3.49+index*.47
    for offset in [-.13,0,.13]:
        beam(point(left,3.57,-.771),point(left+offset,2.923+random.random()*.24,-.79),.029,random.choice(["647a38","afa23c","d77a41"]),7,.104)
    beam(point(left,3.56,-.771),point(left,3.787,-.771),.012,gold)
beam(point(3.26,3.794,-.77),point(6.16,3.794,-.77),.041,walnut)
post(4.13,0,1.93,.56,.471,"6f5040")
post(4.13,.56,1.93,.126,.512,ink)
post(4.13,.68,1.93,.107,.4,"ffd37c")
pot(4.13,.767,1.93,1.036,jade)
beam(point(3.93,1.26,1.93),point(3.51,1.58,1.93),.133,jade,12,.071)
for depth in [1.27,2.06,2.73]:
    pot(5.19,.01,depth,.93,random.choice(ceramics))
section="Front"
for side in [-1,1]:
    table(side*3.33,3.55,2.58,.89)
    for index,tone in enumerate([["f1c369","d59249"],["516c2e","97a44f"],["c53525","852324"]]):
        herbs(side*(2.48+index*.856),1.,3.55,tone)
    plant(side*1.57,3.59,1.06)
mat=bpy.data.materials.new("Mineral colors")
mat.use_nodes=True
mat.use_backface_culling=False
shader=mat.node_tree.nodes.get("Principled BSDF")
shader.inputs["Roughness"].default_value=.89
node=mat.node_tree.nodes.new('ShaderNodeVertexColor')
node.layer_name="Paint"
mat.node_tree.links.new(node.outputs["Color"],shader.inputs["Base Color"])
for name,(vertices,faces,colors) in groups.items():
    mesh=bpy.data.meshes.new(name)
    mesh.from_pydata(vertices,[],faces)
    mesh.update()
    paint=mesh.color_attributes.new(name="Paint",type='BYTE_COLOR',domain='POINT')
    paint.data.foreach_set("color",[component for tint in colors for component in tint])
    model=bpy.data.objects.new(name,mesh)
    bpy.context.collection.objects.link(model)
    mesh.materials.append(mat)
    print(name,len(faces))
bpy.ops.wm.save_as_mainfile(filepath=str(root/"blender/pharmacy.blend"))
bpy.ops.export_scene.gltf(filepath=str(root/"models/pharmacy.glb"),export_format='GLB',export_apply=True)

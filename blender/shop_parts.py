from pathlib import Path
exec(compile(Path(__file__).with_name("interior_parts.py").read_text(encoding="utf-8"),"interior_parts.py","exec"))
random.seed(426)
wine="872435"
silk="ad3540"
sea="1b5b60"
green="367c77"
honey="ffce73"
ebony="351f29"

def rope(left,high,depth,end,tint,width=.028):
    beam(point(left,high,depth),point(*end),width,tint,7)

def frame(left,height,depth,width,tall,tone):
    box(left,height,depth,width,tall,.097,ebony)
    box(left,height,depth+.064,width-.084,tall-.077,.049,brass)
    box(left,height,depth+.102,width-.143,tall-.14,.051,tone)

def swags(left,right,top,depth,tint):
    for step in range(32):
        ends=[]
        for offset in (step,step+1):
            phase=offset/32
            drop=sin(phase*pi)**.7
            across=left+(right-left)*phase
            ends.append((across,top-drop*.41,depth+.07*sin(phase*20*pi),.12+.37*drop))
        for lower,upper,color in [(0,.89,tint),(.89,.96,gold),(.96,1,walnut)]:
            face([point(across,high-height*amount,front) for (across,high,front,height),amount in [(ends[0],lower),(ends[1],lower),(ends[1],upper),(ends[0],upper)]],color)
    for across in [left,right]:
        rope(across,top,depth,(across,top-.49,depth),gold,.018)
        post(across,top-.68,depth,.21,.051,silk)

def runner(left,depth,width,span,tint):
    box(left,.015,depth,width,.02,span,tint)
    for gap,line,color in [(.044,.043,brass),(.125,.048,ebony),(.186,.023,honey)]:
        for side in [-1,1]:
            box(left+side*(width/2-gap),.029,depth,line,.008,span-2*gap,color)
            box(left,.029,depth+side*(span/2-gap),width-2*gap,.008,line,color)
    for side in [-1,1]:
        for piece in range(28):
            box(left+(piece-13.5)*width/28,.017,depth+side*(span/2+.064),.041,.02,.151,brass)
    for step in range(12):
        angle=step*pi/6
        axis=point(cos(angle),0,sin(angle))
        normal=point(-sin(angle),0,cos(angle))
        middle=point(left,.036,depth)
        radius=min(width,span)*.37
        face([middle+axis*.17,middle+axis*radius*.62+normal*.094,middle+axis*radius,middle+axis*radius*.62-normal*.094],bronze if step%2 else gold)
    post(left,.037,depth,.01,.206,brass)
    post(left,.047,depth,.009,.154,ebony)

def dinner(left,depth,tea=False):
    post(left,.01,depth,.106,.52,walnut)
    post(left,.115,depth,.69,.174,cedar)
    post(left,.77,depth,.097,1.01,bronze)
    post(left,.866,depth,.073,1.04,lace)
    post(left,.94,depth,.023,.96,bronze)
    post(left,.963,depth,.014,.926,walnut)
    for seat in range(4):
        angle=pi*.5*seat
        across=left+cos(angle)*1.241
        front=depth+sin(angle)*1.241
        if not (left==3.88 and seat==3):
            post(across,.021,front,.414,.131,cedar)
            post(across,.434,front,.093,.297,bronze)
            post(across,.526,front,.06,.278,teal if tea else wine)
        across=left+cos(angle)*.751
        front=depth+sin(angle)*.751
        beam(point(across,.977,front),point(across,1.11,front),.081,ivory,12,.144)
        post(across,1.112,front,.012,.126,"965430" if tea else "fff0d4")
        for offset in [.0,.045]:
            rope(across+.14+offset,.989,front-.22,(across+.21+offset,.989,front+.18),gold,.011)
    pot(left-.31,.98,depth-.15,.564,"4b9081" if tea else "e5d3a6")
    for shift,tint in [(.26,"b7cf52"),(-.27,"ed9a41")]:
        across=left+shift
        front=depth+(.27 if shift<0 else -.03)
        post(across,.98,front,.064,.243,ivory)
        for index in range(8):
            angle=index*pi*.25
            post(across+.137*cos(angle),1.045,front+.137*sin(angle),.072,.062,tint if index%2 else "edcb77")

def jar(left,high,depth,size):
    for lower,upper,bottom,top,tone in [(0,.31,.205,.349,"44282b"),(.31,.51,.349,.331,"513438"),(.51,.615,.331,.18,"472332"),(.615,.7,.17,.17,ink),(.7,.787,.24,.14,"bb242a")]:
        beam(point(left,high+size*lower,depth),point(left,high+size*upper,depth),size*bottom,tone,12,size*top)
    center=point(left,high+.351*size,depth+.349*size)
    face([center+point(cos(step*pi/2)*.151*size,sin(step*pi/2)*.151*size,0) for step in range(4)],"dc3726")
    box(left,high+.351*size,depth+.356*size,.087*size,.069*size,.014,brass)

def column(left,depth,high):
    post(left,0,depth,high,.137,lace)
    for level,width,tall,tint in [(0,.219,.349,ink),(.34,.22,.078,bronze),(.47,.15,.036,brass),(high-.456,.166,.058,brass),(high-.318,.206,.149,teal),(high-.17,.269,.149,bronze)]:
        post(left,level,depth,tall,width,tint)

def window(left,height,depth,width,tall):
    frame(left,height,depth,width,tall,"ffd37c")
    for side in [-1,1]:
        for edge in [.2,.46]:
            box(left,height+side*tall*edge,depth+.157,width,.052,.051,walnut)
    for index in range(-5,6):
        box(left+index*width*.089,height,depth+.157,.041,tall,.051,walnut)

def shell(name):
    global section
    section=name+"Floor"
    box(0,-.21,0,12.67,.388,8.62,ink)
    for row in range(22):
        depth=(row-10.5)*.38
        left=-6.2
        while left<6.19:
            width=min(random.uniform(1.51,3.65),6.2-left)
            box(left+width*.5,-.026,depth,max(.01,width-.012),.052,.369,random.choice(timber))
            left+=width
    for side in [-1,1]:
        section=name+'Floor'
        box(side*6.16,.057,0,.25,.16,8.53,walnut)
        box(0,.057,side*4.13,12.55,.16,.17,walnut)
        section=name+("East" if side>0 else "West")
        box(side*6.19,2.37,0,.24,4.75,8.4,"b88056" if name=="Inn" else "d9bc93")
        for spot in [-3.98,-.98,2.3,4.]:
            column(side*6.,spot,4.57)
        for level in [.24,1.01,3.92,4.54]: box(side*6,level,0,.27,.145,8.33,walnut)
        for middle in [-2.43,.64]:
            box(side*5.98,2.376,middle,.119,2.54,2.69,"ffd37c")
            for step in range(-5,6):
                box(side*5.872,2.384,middle+step*.244,.095,2.68,.041,lace)
            for high in [1.16,1.49,2.06,3.26,3.66]:
                box(side*5.84,high,middle,.086,.042,2.76,walnut)
        lantern(5.36*side,3.19,1.88,.87)
        plant(5.49*side,3.59,.92 if name=="Inn" else 1.31)
    box(0,.049,4.041,2.175,.082,.23,bronze)
    for step in [0,1]:
        for side in [-1,1]:
            rope(0,.067,3.915-step*.148,(.196*side,.067,3.801-step*.148),honey,.022)
    section=name+"South"
    for side in [-1,1]:
        box(3.64*side,2.31,4.17,4.99,4.61,.189,walnut)
        for col in [2.56,4.68]: window(side*col,2.36,3.76,1.99,2.48)
        column(1.14*side,3.97,4.7)
        lantern(1.63*side,3.38,3.38,.93)
    box(0,4.34,4.04,12.56,.49,.47,cedar)
    section=name+"North"
    box(0,2.51,-4.21,12.56,5.06,.27,"c08859" if name=="Inn" else "dec69d")
    for level in [.23,.98,4.29,4.89]:
        box(0,level,-4.04,12.48,.16,.21,walnut)
    for left in [-5.99,-2.78,2.78,5.99]: column(left,-4.01,5.)

def moon(left):
    for radius,bar,tint in [(1.42,.12,walnut),(1.326,.029,brass),(1.544,.038,bronze)]:
        ring(left,2.54,-3.826,radius,bar,tint)

def candle(left,base,depth):
    post(left,base,depth,.057,.19,bronze)
    post(left,base+.04,depth,.33,.062,walnut)
    post(left,base+.36,depth,.059,.157,brass)
    post(left,base+.418,depth,.3,.09,silk)
    beam(point(left,base+.718,depth),point(left+.025,base+.927,depth),.065,"ffd37c",9,.008)

def export_rooms(filename):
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
    bpy.ops.wm.save_as_mainfile(filepath=str(root/f"blender/{filename}.blend"))
    bpy.ops.export_scene.gltf(filepath=str(root/f"models/{filename}.glb"),export_format='GLB',export_apply=True)

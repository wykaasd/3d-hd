extends RefCounted
## Angular bedding planes for the waterline and the vault. Use the same
## horizontal footprint at the base and progressively chip away the crown.
const FINISH := 16

static func rock(patch,top: Vector3,span: Vector2,height: float,color: Color) -> void:
    var rng:=RandomNumberGenerator.new()
    rng.seed=hash(top)
    var ring:=PackedVector3Array()
    var turn:=rng.randf_range(-.27,.27)
    for i in 9:
        var a:=TAU*float(i)/9.+turn+rng.randf_range(-.092,.092)
        ring.append(Vector3(span.x*cos(a),0.,span.y*sin(a))*rng.randf_range(.82,1.04))
    fracture(patch,top,ring,height,color)

static func fracture(patch,top: Vector3,outline: PackedVector3Array,height: float,stone: Color) -> void:
    var rng:=RandomNumberGenerator.new()
    rng.seed=hash(top)
    var axis:=Vector3.RIGHT.rotated(Vector3.UP,rng.randf_range(0.,TAU))
    var lean:=axis*minf(.36,height*.115)
    var grain:=minf(height*.21,.38)
    var previous:=PackedVector3Array()
    var count:=outline.size()
    var split:=rng.randf_range(.36,.64)
    var crack:=rng.randf_range(.02,.186)
    var width_top:=rng.randf_range(.34,.68)
    # A dark fissure under a projecting lip. Both sides of an edge share
    # vertices even when the fault line runs diagonally across a boulder.
    for k in 6:
        var rim:=PackedVector3Array()
        var h:float=[0.,split-.16,split,split+.048,split*.4+.578,.972][k]
        var width:float=[1.,.966,.945-crack,.947,.774,width_top][k]
        for i in count:
            var dir:=outline[i]*Vector3(1.,0.,1.)
            var rake:=axis.dot(dir.normalized())
            var amount:=width*(1.+rng.randf_range(-.13,.11) if k>0 else 1.)
            var ledge:=top+dir*amount+lean*h
            ledge.y-=height*(1.-h)
            if k>0:
                ledge.y+=grain*(.92*rake+.49*sin(float(i)*3.7+top.x))
            rim.append(ledge)
        if k>0:
            var shade:float=[1.,.65,.73,.52,.9,.99][k]
            for i in count:
                var j:=(i+1)%count
                var pigment:=stone*Color(shade,shade,shade)
                pigment=pigment.darkened(.105*rng.randf())
                _face(patch,previous[i],previous[j],rim[j],pigment,top)
                _face(patch,previous[i],rim[j],rim[i],pigment,top)
        previous=rim
    var crest:=top+lean+Vector3.UP*grain*.46
    for i in count:
        patch.triangle(crest,previous[i],previous[(i+1)%count],stone.lightened(.081),FINISH)

static func _face(patch,a: Vector3,b: Vector3,c: Vector3,color: Color,centre: Vector3) -> void:
    var normal:=(b-a).cross(c-a).normalized()
    if normal.dot((a-centre)*Vector3(1.,0.,1.))<0.: normal=-normal
    patch.triangle(a,b,c,color,FINISH,normal)

static func vault(bank,spec: Dictionary) -> void:
    var top:=Vector3((spec.x+spec.X)*.5,spec.top,(spec.z+spec.Z)*.5)
    var footprint:=PackedVector3Array()
    for point in spec.outline:
        footprint.append(Vector3(point[0]-top.x,0.,point[1]-top.z))
    var stone:=Color(spec.tint)
    var patch=bank._patch(top)
    # The pedestal is below the arena. Maintain the collision outline at
    # floor level and facet only the visible protrusion above it.
    var foot:=top
    foot.y=2.30
    fracture(patch,top,footprint,maxf(top.y-foot.y,.31),stone)
    for i in footprint.size():
        var a:=foot+footprint[i]
        var b:=foot+footprint[(i+1)%footprint.size()]
        var low:=Vector3.UP*(foot.y-float(spec.y))
        var normal:=((a+b)*.5-foot).normalized()
        patch.panel(a,b,b-low,a-low,stone.darkened(.31),FINISH,normal)
    bank.contacts.stamp(foot,Vector2(1.13,1.21),.64,.45)

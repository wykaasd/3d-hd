extends SceneTree
## The imported scenery has no physics bodies. Test triangle clearance on
## the centreline and both sides of every new road and open courtyard.
const Realm=preload("res://world/realm.gd")
var realm:=Realm.new()
var stage:=preload("res://world/stage.gd").new()
var touched:=0
var bad:=0
var measured:=0
var samples:={}
func _initialize():
    call_deferred("_start")
func _start():
    root.add_child(stage)
    realm.assemble(JSON.parse_string(FileAccess.get_file_as_string("res://world/index.json")))
    stage.setup(realm)
    stage.select_region(1)
    var segments:=realm.seams.duplicate()
    for x in range(10,23):
        segments.append([realm.cells[Vector2i(x,17)],realm.cells[Vector2i(x+1,17)]])
    for seam in segments:
        var a:Vector3=realm.positions[seam[0]]
        var b:Vector3=realm.positions[seam[1]]
        var p:=a
        var d:=Vector2(b.x-a.x,b.z-a.z)
        var count:=ceili(d.length()/.3)
        for j in count+1:
            var side:=d.normalized().orthogonal()
            for step in [-.91,-.74,0.,.74,.91]:
                var at:Vector3=p+Vector3(side.x,0.,side.y)*step
                var floor_at:=realm.place(at)
                if not floor_at.is_finite():
                    if step==0.:
                        bad+=1
                        push_error("Absent walkable surface "+str(at))
                    continue
                var cell:=Realm.grid(floor_at)
                if not samples.has(cell):samples[cell]=[]
                samples[cell].append(floor_at)
                measured+=1
            if j<count:p=realm.walk(p,d/count)
    for part in stage.find_children("*","MeshInstance3D",true,false):
        if part.layers==2 or not part.mesh or not part.visible:continue
        probe(part.mesh,part.global_transform,str(part.get_path()))
    for part in stage.find_children("*","MultiMeshInstance3D",true,false):
        if part.layers==2 or not part.multimesh or not part.material_override:continue
        for i in part.multimesh.instance_count:
            probe(part.multimesh.mesh,part.global_transform*part.multimesh.get_instance_transform(i),str(part.get_path()))
    print("CLEARANCE meshes=",touched," samples=",measured," FAIL=",bad+realm.errors)
    stage.free()
    quit(1 if bad or realm.errors or measured==0 or touched==0 else 0)
func probe(mesh:Mesh,xf:Transform3D,what:String)->void:
    var box:=(xf*mesh.get_aabb()).grow(.21)
    var lo:=Realm.grid(box.position)
    var hi:=Realm.grid(box.end)
    var tri:TriangleMesh
    var key:=Vector2i.ZERO
    for cx in range(lo.x,hi.x+1):
        for cz in range(lo.y,hi.y+1):
            key=Vector2i(cx,cz)
            if not samples.has(key):continue
            for pt:Vector3 in samples[key]:
                if pt.x<box.position.x or pt.x>box.end.x or pt.z<box.position.z or pt.z>box.end.z or pt.y+.34>box.end.y or pt.y+1.76<box.position.y:continue
                if not tri:
                    tri=TriangleMesh.new()
                    if not tri.create_from_faces(xf*mesh.get_faces()):
                        bad+=1
                        push_error("Cannot inspect "+what)
                        return
                    touched+=1
                var at:=pt+Vector3.UP*1.02
                for delta in [Vector3.UP*.69,Vector3.RIGHT*.23,Vector3.BACK*.23]:
                    var result:=tri.intersect_segment(at-delta,at+delta)
                    if result.is_empty():continue
                    bad+=1
                    push_error("Obstruction %s near %s at %s"%[what,pt,result.position])
                    return

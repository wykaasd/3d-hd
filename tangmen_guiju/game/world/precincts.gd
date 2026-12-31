extends Node3D
## Compounds beside the playable terraces. Dimensions include their stone
## plinths. Planting and contour generation reserve these same footprints.
const Architecture=preload("res://world/architecture.gd")
const SITES:=[
    ["AncestralHall",Vector3(-21,12,-174),Vector2(29.,10.),1.56,0],
    ["WestBelfry",Vector3(-41,12,-171),Vector2(8.,8.),1.29,0],
    ["EastBelfry",Vector3(-1,12,-171),Vector2(8.,8.),1.29,0],
    ["Infirmary",Vector3(-48,12,-155),Vector2(7.,16.),1.23,90],
    ["Kitchen",Vector3(6,12,-155),Vector2(7.,16.),1.23,-90],
    ["StonePagoda",Vector3(-31,8.6,-138),Vector2(4.6,4.6),1.61,0],
    ["StonePagoda",Vector3(-11,8.6,-138),Vector2(4.6,4.6),1.61,0],
    ["TempleWall",Vector3(-39,7.2,-120),Vector2(10.,2.),1.51,0],
    ["TempleWall",Vector3(-9,7.2,-120),Vector2(10.,2.),1.51,0],
    ["MaplePavilion",Vector3(-39,2.4,-10.9),Vector2(9.,7.),1.15,0],
    ["EastTimeBell",Vector3(39,2.4,-132),Vector2(7.,7.),1.04,0],
    ["MaplePavilion",Vector3(161,4.8,19),Vector2(9.,7.),1.13,0],
    ["StonePagoda",Vector3(116,4.8,13),Vector2(4.,4.),1.17,0],
    ["House0",Vector3(-10,2.4,26),Vector2(10.,8.),.87,-90],
    ["House3",Vector3(-33,2.4,24),Vector2(10.,8.),1.03,0],
    ["House2",Vector3(-4,2.4,-20),Vector2(9.,9.),.82,-90],
    ["MaplePavilion",Vector3(19,2.4,-94),Vector2(9.,7.),1.1,90],
    ["StonePagoda",Vector3(55,2.4,-114),Vector2(4.,4.),1.26,0],
    ["House0",Vector3(40,2.4,-99),Vector2(8.,8.),.78,0],
    ["House1",Vector3(110,4.8,33),Vector2(10.,8.),.92,90],
    ["Kitchen",Vector3(146,2.4,-36),Vector2(13.,6.),.97,0],
    ["Infirmary",Vector3(173,2.4,-26),Vector2(12.,6.),.89,0],
    ["House0",Vector3(196,2.4,-36),Vector2(10.,9.),.97,-90],
    ["House3",Vector3(193,2.4,-48),Vector2(10.,9.),.92,-90],
    ["House0",Vector3(196,2.4,-60),Vector2(9.,8.),.9,-90],
    ["EastBelfry",Vector3(215,0,-81),Vector2(8.,8.),1.17,0],
    ["WestBelfry",Vector3(155,0,-85),Vector2(8.,8.),1.11,0],
    ["TempleWall",Vector3(217,0,-115),Vector2(10.,2.),1.52,0],
    ["TempleWall",Vector3(203,0,-115),Vector2(10.,2.),1.52,0],
    ["WestBelfry",Vector3(184,0,-116),Vector2(8.,8.),1.37,0],
    ["EastBelfry",Vector3(236,0,-116),Vector2(8.,8.),1.37,0],
    ["TempleWall",Vector3(189,4.8,-181),Vector2(9.,2.),1.5,0],
    ["TempleWall",Vector3(198,4.8,-181),Vector2(9.,2.),1.5,0],
    ["TempleWall",Vector3(222,4.8,-181),Vector2(9.,2.),1.5,0],
    ["TempleWall",Vector3(231,4.8,-181),Vector2(9.,2.),1.5,0],
    ["TempleWall",Vector3(252,4.8,-147),Vector2(2.,9.),1.5,90],
    ["TempleWall",Vector3(252,4.8,-138),Vector2(2.,9.),1.5,90],
    ["TempleWall",Vector3(168,4.8,-138),Vector2(2.,9.),1.5,90],
    ["StonePagoda",Vector3(177,4.8,-175),Vector2(5.,5.),1.45,0],
    ["StonePagoda",Vector3(243,4.8,-175),Vector2(5.,5.),1.45,0],
    ["TempleWall",Vector3(178,0,-117),Vector2(3.,8.),1.18,90],
    ["TempleWall",Vector3(242,0,-117),Vector2(3.,8.),1.18,90],
    ["StonePagoda",Vector3(143,4.8,-166),Vector2(4.,4.),1.18,0],
    ["EastBelfry",Vector3(114,4.8,-154),Vector2(7.,7.),1.11,0],
    ["MaplePavilion",Vector3(128,4.8,-94),Vector2(10.,7.),1.25,0]
]
var meshes:={}
var pigment:ShaderMaterial

func build(paths,buildings:Architecture) -> void:
    pigment=buildings.wood
    var library:Node3D=preload("res://world/kit/valley.glb").instantiate()
    for part in library.find_children("*","MeshInstance3D",true,false):
        meshes[str(part.name)]=part.mesh
    library.free()
    for site in SITES:
        var p:Vector3=site[1]
        var platform:Vector2=site[2]
        var height:=p.y+2.54
        var batch=paths._patch(p)
        batch.beam(p-Vector3.UP*(height*.5+.08),Vector3(platform.x,height,platform.y),Color("6b7066"),9)
        batch.beam(p-Vector3.UP*.14,Vector3(platform.x+.31,.33,platform.y+.31),Color("aba38c"),17)
        var xf:=Basis(Vector3.UP,deg_to_rad(site[4]))*Basis.from_scale(Vector3.ONE*site[3])
        var piece:=_part(site[0],p,xf)
        if site[0]=="AncestralHall":buildings.inscribe(piece,site[0],"","祖 师 堂")
        if site[0] in ["Kitchen","Infirmary","AncestralHall"]:
            _part("AncestralRoof" if site[0]=="AncestralHall" else (site[0]+"Roof"),p,xf)
    for x in [-.2,12.6]:
        _part("Barge",Vector3(x,-.59,87.8),Basis(Vector3.UP,-.17 if x<0. else .16)*Basis.from_scale(Vector3.ONE*1.19))
    var gate:=_part("MountainGate",Vector3(-21,7.5,-134.4),Basis.from_scale(Vector3(2.21,1.22,.72)))
    buildings.inscribe(gate,"MountainGate","","上  院")
    for x in [-27.,-15.]:
        _part("ProcessionLamp1",Vector3(x,7.2,-134.),Basis.from_scale(Vector3.ONE*.86))
    meshes.clear()

func _part(model:String,p:Vector3,xf:Basis) -> MeshInstance3D:
    var item:=MeshInstance3D.new()
    item.name=model
    item.mesh=meshes[model]
    var offset:=Vector3.ZERO
    if model not in ["Kitchen","Infirmary","AncestralHall","InfirmaryRoof","KitchenRoof","AncestralRoof"]:
        var box:=item.mesh.get_aabb()
        offset=Vector3(box.get_center().x,box.position.y,box.get_center().z)
    item.transform=Transform3D(xf,p-xf*offset)
    item.material_override=pigment
    add_child(item)
    return item

extends SceneTree
# Verify the assets Godot actually imported. The strip is addressed by
# numeric panel ID in the two surface shaders, so order and alignment matter.
const Plates=preload("res://world/tiles.gd")
const ORDER:=["tile_roof","tile_cedar","tile_ochre","tile_turf","tile_stone"]
var failures:=0

func _check(ok:bool,where:String) -> void:
    if ok:return
    failures+=1
    if failures<=12:printerr("FAIL ",where)

func _plate(index:int,strip:Image) -> void:
    var key:String=ORDER[index]
    var tile:Image=Plates.PLATES[key].get_image()
    if tile.get_size()!=Vector2i(48,48) or tile.is_compressed() or tile.has_mipmaps():
        _check(false,key+" needs lossless 48x48 pixels")
        return
    var levels:={}
    var heights:={}
    for y in 48:
        for x in 48:
            var c:=tile.get_pixel(x,y)
            var h:=strip.get_pixel(index*48+x,y).r8
            _check(c.a8==255,key+" opacity")
            _check(levels.get(c,h)==h and heights.get(h,c)==c,key+" height alignment")
            levels[c]=h
            heights[h]=c
    _check(levels.size()>=4 and levels.size()<=6,key+" palette")
    var scale:Array=heights.keys()
    scale.sort()
    var contrast:int=scale[-1]-scale[0]
    if key=="tile_ochre":
        _check(contrast<24,key+" quiet soil")
    else:
        _check(contrast>128 and heights[scale[0]].get_luminance()<.23,key+" dark seam")
    print(key," inks=",levels.size()," range=",contrast)

func _spray(key:String) -> void:
    var leaf:Image=Plates.SPRAYS[key].get_image()
    if leaf.get_size()!=Vector2i(32,32) or leaf.is_compressed() or leaf.has_mipmaps():
        _check(false,key+" needs lossless 32x32 pixels")
        return
    var inks:={}
    var solid:=0
    var silhouette:=PackedByteArray()
    for y in 32:
        for x in 32:
            var c:=leaf.get_pixel(x,y)
            _check(c.a8==0 or c.a8==255,key+" binary cutout")
            silhouette.append(c.a8)
            if c.a8==0:continue
            solid+=1
            inks[c]=true
    _check(solid>120 and solid<910,key+" clear shape")
    _check(inks.size()>=4 and inks.size()<=6,key+" palette")
    var code:=hash(silhouette)
    _check(not shapes.has(code),key+" distinct silhouette")
    shapes[code]=true

var shapes:={}
func _initialize() -> void:
    var strip:Image=Plates.PLATES.relief_strip.get_image()
    var aligned:=strip.get_size()==Vector2i(240,48) and not strip.is_compressed() and not strip.has_mipmaps()
    _check(aligned,"height strip")
    if aligned:
        for i in ORDER.size():_plate(i,strip)
    for key in Plates.SPRAYS:_spray(key)
    print("PAINT plates=",ORDER.size()," sprays=",shapes.size()," FAIL=",failures)
    quit(1 if failures else 0)

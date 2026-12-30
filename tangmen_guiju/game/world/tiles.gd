extends RefCounted

# The five height panels use the same order as the paint masters in
# tools/paint_tiles.gd. Bind once per material, never per mesh instance.
const PLATES := {
    "tile_roof": preload("res://world/tiles/roof.png"),
    "tile_cedar": preload("res://world/tiles/cedar.png"),
    "tile_ochre": preload("res://world/tiles/ochre.png"),
    "tile_turf": preload("res://world/tiles/turf.png"),
    "tile_stone": preload("res://world/tiles/masonry.png"),
    "relief_strip": preload("res://world/tiles/height.png")
}
const SPRAYS := {
    "pine_spray": preload("res://world/tiles/pine.png"),
    "leaf_spray": preload("res://world/tiles/broadleaf.png"),
    "bamboo_spray": preload("res://world/tiles/bamboo.png")
}

static func bind(material: ShaderMaterial, leaves:=false) -> void:
    var plates: Dictionary = SPRAYS if leaves else PLATES
    for key in plates: material.set_shader_parameter(key,plates[key])

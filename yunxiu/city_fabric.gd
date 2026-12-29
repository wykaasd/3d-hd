@tool
extends RefCounted
## Index is baked in UV2 when importing the shop library. Preserve UV0 in metres,
## tile repeat, authored colours and normals. One material for all shop surfaces.
const SWATCHES=["Teak","Lacquer","Chalk","Ashlar","Shale","Fieldstone","Tile","Reed",
	"Woven","Bronze","Paper","Silk","SilkLamp","Porcelain","Slab","Earth","Grass",
	"Cut","Window","Lozenge","Moss","Slate","Needles"]
const CATEGORY={"Tile":1,"SilkLamp":2,"Window":3,"Bronze":4,"Slab":5,"Slate":5,
	"Shale":5,"Ashlar":5,"Fieldstone":5,"Silk":6,"Chalk":7,"Porcelain":8,"Needles":9}
static var layers:Texture2DArray
static func pigments()->Texture2DArray:
	if layers:return layers
	var images:Array[Image]=[]
	for label in SWATCHES:
		var tex:Texture2D=load("res://yunxiu/swatch/"+label+".png")
		var img:=tex.get_image()
		if not img or img.is_empty():return null
		if img.is_compressed():img.decompress()
		img.clear_mipmaps()
		img.convert(Image.FORMAT_RGBA8)
		img.resize(128,128,Image.INTERPOLATE_NEAREST)
		img.generate_mipmaps()
		images.append(img)
	var palette:=Texture2DArray.new()
	if palette.create_from_images(images)!=OK:
		push_error("Could not assemble storefront palette")
		return null
	layers=palette
	return layers

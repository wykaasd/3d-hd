extends RefCounted
## Matches tools/diorama/{bake_surface,surface_library}.py. The base mesh is
## always playable, including while a new lighting bake is being prepared.
static var pages=[]
var field=ImageTexture3D.new()
var lamps=ImageTexture3D.new()
var transmission=ImageTexture3D.new()
var has_windows=false
var canopy=ImageTexture.new()
var origin=Vector3.ZERO
var extent=Vector3.ONE
var input
var dims=Vector3i.ONE
var ready=false

static func read_pages():
	if pages:return
	var file=FileAccess.open("res://diorama/sets/materials.bin",FileAccess.READ)
	var version=file.get_32()
	assert(version==1)
	var edge=file.get_32()
	var n=file.get_32()
	for i in 2:
		var layers:Array[Image]=[]
		for j in n:
			var img=Image.create_from_data(edge,edge,false,Image.FORMAT_RGBA8,file.get_buffer(edge*edge*4))
			img.generate_mipmaps(i==1)
			layers.append(img)
		var tex=Texture2DArray.new()
		var result=tex.create_from_images(layers)
		assert(result==OK)
		pages.append(tex)
	var masks=FileAccess.get_file_as_bytes("res://diorama/sets/joinery.bin")
	var ink=Image.create_from_data(512,512,false,Image.FORMAT_RGBA8,masks)
	ink.generate_mipmaps()
	pages.append(ImageTexture.create_from_image(ink))

func open(name,mesh_size,batches):
	var path="res://diorama/sets/"+name+".surface.bin"
	if not FileAccess.file_exists(path):return
	var file=FileAccess.open(path,FileAccess.READ)
	if file.get_buffer(4).get_string_from_ascii()!="QXS3" or file.get_32()!=mesh_size or file.get_32()!=batches:
		push_warning("Regenerate lighting for "+name+" with tools/diorama/bake_surface.py")
		return
	input=file
	dims=Vector3i(file.get_32(),file.get_32(),file.get_32())
	origin=Vector3(file.get_float(),file.get_float(),file.get_float())*.04
	extent=Vector3(dims.x,dims.z,dims.y)*file.get_float()*.04

func read_block():
	var n=input.get_32()
	var size=input.get_32()
	if n==0:return PackedByteArray()
	return input.get_buffer(size).decompress(n,FileAccess.COMPRESSION_DEFLATE)

func frames(arrays,points):
	if not input:return
	var raw=read_block()
	if raw.size()!=points*16:return
	arrays[Mesh.ARRAY_TEX_UV]=raw.slice(0,points*8).to_vector2_array()
	arrays[Mesh.ARRAY_TEX_UV2]=raw.slice(points*8).to_vector2_array()

func volume(texture,d):
	var data=read_block()
	var cross_section=d.x*d.y*2
	var z_planes:Array[Image]=[]
	for k in d.z:
		z_planes.append(Image.create_from_data(d.x,d.y,false,Image.FORMAT_RG8,data.slice(k*cross_section,(k+1)*cross_section)))
	return texture.create(Image.FORMAT_RG8,d.x,d.y,d.z,false,z_planes)

func upload():
	if not input:return
	var status=volume(field,dims)
	var leaves=Image.create_from_data(dims.x,dims.y,false,Image.FORMAT_L8,read_block())
	leaves.generate_mipmaps()
	canopy=ImageTexture.create_from_image(leaves)
	var status2=volume(lamps,dims/2)
	if input.get_position()+8<input.get_length():
		has_windows=volume(transmission,dims)==OK
	input=null
	ready=status==OK and status2==OK
	if not ready:push_warning("Spatial occlusion field could not be uploaded")

func apply(mat):
	read_pages()
	mat.set_shader_parameter("pigments",pages[0])
	mat.set_shader_parameter("relief",pages[1])
	mat.set_shader_parameter("joinery",pages[2])
	mat.set_shader_parameter("lighting_enabled",ready)
	if has_windows:mat.set_shader_parameter("transmission",transmission)
	else:mat.set_shader_parameter("transmission",null)
	if ready:
		mat.set_shader_parameter("sky_grid",field)
		mat.set_shader_parameter("lamps",lamps)
		mat.set_shader_parameter("crown",canopy)
		mat.set_shader_parameter("grid_origin",origin)
		mat.set_shader_parameter("grid_extent",extent)

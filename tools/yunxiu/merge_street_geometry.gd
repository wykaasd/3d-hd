@tool
extends EditorScenePostImport
## Only the imported, runnable library gets packed. Source .blend and .glb
## preserve each individual face colour, material slot and embedded texture.
const Swatches=preload("res://yunxiu/city_fabric.gd")

func _post_import(scene:Node)->Object:
	var count:=0
	for item:MeshInstance3D in scene.find_children("*","MeshInstance3D",true,false):
		item.mesh=combine(item.mesh,str(item.name))
		count+=1
	print("Yunxiu compiled ",count," prototypes")
	return scene

func combine(source:ArrayMesh,label:String)->ArrayMesh:
	var catalog:=ImporterMesh.new()
	var count:=2 if label.begins_with("House") else 1
	for group in count:
		var pos:=PackedVector3Array()
		var normals:=PackedVector3Array()
		var uvs:=PackedVector2Array()
		var keys:=PackedVector2Array()
		var tints:=PackedColorArray()
		var faces:=PackedInt32Array()
		for i in source.get_surface_count():
			var name:=source.surface_get_material(i).resource_name.trim_prefix("Yx_")
			var k:=Swatches.SWATCHES.find(name)
			assert(k>=0,"Missing swatch "+name)
			var trim:=name not in ["Tile","Teak","Lacquer","Ashlar","Chalk","Fieldstone","Shale"]
			if count==2 and int(trim)!=group:continue
			var arrays:=source.surface_get_arrays(i)
			var points:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
			var ids:PackedInt32Array=arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX]!=null else PackedInt32Array()
			var offset:=pos.size()
			if ids.is_empty():
				for j in points.size():faces.append(offset+j)
			else:
				for j in ids:faces.append(j+offset)
			pos.append_array(points)
			uvs.append_array(arrays[Mesh.ARRAY_TEX_UV])
			normals.append_array(arrays[Mesh.ARRAY_NORMAL])
			if arrays[Mesh.ARRAY_COLOR]!=null:tints.append_array(arrays[Mesh.ARRAY_COLOR])
			else:
				var white:=PackedColorArray()
				white.resize(points.size())
				white.fill(Color.WHITE)
				tints.append_array(white)
			var coords:=PackedVector2Array()
			coords.resize(points.size())
			coords.fill(Vector2(k,Swatches.CATEGORY.get(name,0)))
			keys.append_array(coords)
		if pos.is_empty():continue
		var result:=[]
		result.resize(Mesh.ARRAY_MAX)
		result[Mesh.ARRAY_VERTEX]=pos
		result[Mesh.ARRAY_NORMAL]=normals
		result[Mesh.ARRAY_TEX_UV]=uvs
		result[Mesh.ARRAY_TEX_UV2]=keys
		result[Mesh.ARRAY_COLOR]=tints
		result[Mesh.ARRAY_INDEX]=faces
		catalog.add_surface(Mesh.PRIMITIVE_TRIANGLES,result,[],{},null,"Details" if group else "Structure")
	# The automatic LOD in the source import has one surface per material.
	# Regenerate after consolidation so both near and far draws stay batched.
	catalog.generate_lods(25.,60.,[])
	var mesh:=catalog.get_mesh()
	mesh.resource_name=label
	return mesh

extends SceneTree

func _initialize()->void:
	for file in OS.get_cmdline_user_args():
		var zone:Node3D=load("res://models/"+file+".glb").instantiate()
		var mats:Dictionary={}
		var n:=0
		for node in zone.find_children("*","MeshInstance3D",true,false):
			n+=1
			if n<=23:print(node.name," ",node.position," ",node.mesh.get_surface_count())
			for i in node.mesh.get_surface_count():
				var mat=node.get_active_material(i)
				if not mat or mats.has(mat.resource_name):continue
				var texture=mat.albedo_texture
				mats[mat.resource_name]=[mat.vertex_color_use_as_albedo,mat.vertex_color_is_srgb,texture.resource_path.get_file() if texture else "-",str(mat.albedo_color)]
		print(file," mesh ",n," materials ",mats.size())
		print(str(mats).left(690))
		zone.free()
	quit(0)

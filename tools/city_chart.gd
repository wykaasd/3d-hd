extends SceneTree
## Bake a shared town chart and ground painting using only our game mesh.
## The high camera keeps streets aligned with the click and navigation masks.
func _initialize():run.call_deferred()

func run():
	var args=OS.get_cmdline_user_args()
	if args.size()!=1 or DisplayServer.get_name()=="headless":
		printerr("Pass one output PNG path after -- and use a rendering driver.")
		quit(1)
		return
	var vp=SubViewport.new()
	vp.own_world_3d=true
	vp.size=Vector2i(2816,1962)
	vp.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var s=preload("res://diorama/stage.gd").new()
	vp.add_child(s)
	s.show_set(2)
	s.compose(Vector2(1408,1056),1100.,68.,0.,0.,4.)
	s.illumination(0.,0.)
	s.camera.cull_mask=1
	s.camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	s.camera.size=vp.size.y*s.S
	s.camera.far=268.
	var angle=acos(vp.size.y/2112.)
	var p=Vector3(1408.,0.,1056.)*s.S
	s.camera.position=p+128.*Vector3(0.,cos(angle),sin(angle))
	s.camera.look_at(p,Vector3.UP)
	s.sun.directional_shadow_max_distance=175.
	s.sun.directional_shadow_split_1=.64
	s.sky.ambient_light_energy=.78
	for b in s.zone.get_children():
		if b.name.begins_with("hide_lid") or b.name.begins_with("hide_gallery_"):b.visible=false
		if b.name=="land_oldRiver":
			for mesh in b.get_children():
				if mesh is MeshInstance3D and mesh.name.begins_with("water"):
					mesh.layers=1
					mesh.material_override=s.material("water")
	for i in 5:await RenderingServer.frame_post_draw
	var img=vp.get_texture().get_image()
	img.resize(2816,2112,Image.INTERPOLATE_BILINEAR)
	img.convert(Image.FORMAT_RGB8)
	var status=img.save_png(args[0])
	print("CITY CHART ",img.get_size()," result ",status)
	vp.queue_free()
	await process_frame
	quit(status)

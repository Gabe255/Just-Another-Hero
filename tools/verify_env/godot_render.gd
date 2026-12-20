extends SceneTree
func _init():
	var cam := Camera3D.new(); cam.position = Vector3(0, 1, 4); root.add_child(cam)
	var m := MeshInstance3D.new(); m.mesh = BoxMesh.new(); root.add_child(m)
	var l := DirectionalLight3D.new(); l.rotation_degrees = Vector3(-45, 30, 0); root.add_child(l)
	await process_frame; await process_frame; await process_frame
	print("RENDER method=", ProjectSettings.get_setting("rendering/renderer/rendering_method"), " gpu=", RenderingServer.get_video_adapter_name(), " api=", RenderingServer.get_video_adapter_api_version())
	root.get_texture().get_image().save_png(OS.get_environment("OUT")); quit()

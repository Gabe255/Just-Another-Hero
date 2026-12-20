extends SceneTree
func _init():
	var doc := GLTFDocument.new(); var st := GLTFState.new()
	var err := doc.append_from_file(OS.get_environment("GLB"), st)
	var root := doc.generate_scene(st)
	var ap: AnimationPlayer = root.find_children("*", "AnimationPlayer", true, false)[0] if root else null
	var sk := root.find_children("*", "Skeleton3D", true, false)
	print("GODOT err=", err, " skeletons=", sk.size(), " bones=", sk[0].get_bone_count() if sk.size() else 0, " anims=", ap.get_animation_list() if ap else [])
	quit()

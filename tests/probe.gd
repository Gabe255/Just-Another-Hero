extends SceneTree

func _initialize() -> void:
	quit(0 if validate() else 1)

func validate() -> bool:
	var preview := Image.load_from_file("res://probe.png")
	if preview == null or preview.get_size() != Vector2i(256, 256):
		return false
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	if doc.append_from_file("res://probe.glb", state) != OK:
		return false
	var scene := doc.generate_scene(state)
	if scene == null:
		return false
	root.add_child(scene)
	var player := scene.find_children("*", "AnimationPlayer", true, false)
	var skeleton := scene.find_children("*", "Skeleton3D", true, false)
	var meshes := scene.find_children("*", "MeshInstance3D", true, false)
	if player.size() != 1 or skeleton.size() != 1 or meshes.size() != 1:
		return false
	var rig: Skeleton3D = skeleton[0]
	var anim: AnimationPlayer = player[0]
	if rig.get_bone_count() != 1 or meshes[0].skin == null or anim.get_animation_list().is_empty():
		return false
	anim.play(anim.get_animation_list()[0])
	anim.seek(0, true)
	var initial := rig.get_bone_pose_rotation(0)
	anim.seek(0.5, true)
	var angle := initial.angle_to(rig.get_bone_pose_rotation(0))
	print("PNG 256x256, skinned mesh, one bone, rotation delta (rad) ", angle)
	print("Connected gamepads ", Input.get_connected_joypads())
	return absf(angle - 0.6) < 0.03

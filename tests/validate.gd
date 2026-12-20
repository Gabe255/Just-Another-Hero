extends SceneTree

func _initialize() -> void:
	quit(0 if check() else 1)

func check() -> bool:
	var doc := GLTFDocument.new()
	var data := GLTFState.new()
	if doc.append_from_file("res://assets/ArmoredHero.glb", data) != OK:
		return false
	var scene := doc.generate_scene(data)
	root.add_child(scene)
	var rig: Skeleton3D = scene.find_children("*","Skeleton3D",true,false)[0]
	var player: AnimationPlayer = scene.find_children("*","AnimationPlayer",true,false)[0]
	var model: MeshInstance3D = scene.find_children("*","MeshInstance3D",true,false)[0]
	var shaded := preload("res://assets/armor.gd").apply_to(model)
	print("Cel surfaces ",shaded," total ",model.mesh.get_surface_count())
	if shaded == 0 or shaded >= model.mesh.get_surface_count():
		return false
	print("Bones ",rig.get_bone_count()," binds ",model.skin.get_bind_count()," triangles ",model.mesh.get_faces().size()/3)
	if rig.get_bone_count()!=22 or model.skin.get_bind_count()!=22:
		return false
	for i in rig.get_bone_count():
		print(rig.get_bone_name(i))
	for clip in ["Idle","Deploy","Retract"]:
		if not player.has_animation(clip):
			return false
		player.play(clip)
		var track := rig.find_bone("Chest" if clip=="Idle" else ("Wing.L" if clip=="Deploy" else "Helmet"))
		if track < 0:
			return false
		player.seek(0,true)
		var start := rig.get_bone_pose(track)
		player.seek(player.current_animation_length * (0.25 if clip=="Idle" else 1.0),true)
		var end := rig.get_bone_pose(track)
		print(clip," ",player.current_animation_length," s ",start.basis.get_scale()," -> ",end.basis.get_scale()," angle ",start.basis.get_rotation_quaternion().angle_to(end.basis.get_rotation_quaternion()))
		if start.is_equal_approx(end) or not end.is_finite():
			return false
		if clip=="Idle":
			player.seek(player.current_animation_length,true)
			if not rig.get_bone_pose(track).is_equal_approx(start):
				return false
	return true

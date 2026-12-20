extends SceneTree
## Loads the GLB at runtime, plays Idle, renders frames. GLB=path OUT=dir godot --path P -s godot_check.gd
func _init():
	var doc := GLTFDocument.new(); var st := GLTFState.new()
	var err := doc.append_from_file(OS.get_environment("GLB"), st)
	var hero := doc.generate_scene(st); root.add_child(hero)
	var sk: Skeleton3D = hero.find_children("*", "Skeleton3D", true, false)[0]
	var ap: AnimationPlayer = hero.find_children("*", "AnimationPlayer", true, false)[0]
	var mi: MeshInstance3D = hero.find_children("*", "MeshInstance3D", true, false)[0]
	print("GODOT err=%d bones=%d anims=%s surfaces=%d skin=%s" % [err, sk.get_bone_count(), ap.get_animation_list(), mi.mesh.get_surface_count(), mi.skin != null])
	var env := WorldEnvironment.new(); env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR; env.environment.background_color = Color(0.03, 0.045, 0.11)
	env.environment.glow_enabled = true; root.add_child(env)
	var cam := Camera3D.new(); root.add_child(cam); cam.fov = 40; cam.look_at_from_position(Vector3(1.8, 1.35, 3.6), Vector3(0, 0.98, 0)); cam.make_current()
	var l := DirectionalLight3D.new(); l.rotation_degrees = Vector3(-40, 35, 0); root.add_child(l)
	ap.play("Idle")
	var head := sk.find_bone("Head"); var y0 := sk.get_bone_global_pose(head).origin
	for f in 3: await process_frame
	root.get_texture().get_image().save_png(OS.get_environment("OUT") + "/godot_f0.png")
	ap.seek(1.0, true); for f in 3: await process_frame
	var y1 := sk.get_bone_global_pose(head).origin
	root.get_texture().get_image().save_png(OS.get_environment("OUT") + "/godot_f1.png")
	print("GODOT idle_moves_head=%s delta=%.4f" % [y0.distance_to(y1) > 0.001, y0.distance_to(y1)])
	quit()

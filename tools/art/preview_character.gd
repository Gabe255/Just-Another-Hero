extends SceneTree
## Turnaround + closeup + pose test of a character GLB with the comic shader, in Godot itself.
## GLB=... OUT=dir [POSE=1] godot --path <project with res://assets/art> --resolution 720x960 -s preview_character.gd
const Comic := preload("res://assets/art/comic_apply.gd")

func _init() -> void:
	var doc := GLTFDocument.new(); var st := GLTFState.new()
	if doc.append_from_file(OS.get_environment("GLB"), st) != OK:
		push_error("glb load failed"); quit(1); return
	var hero := doc.generate_scene(st); root.add_child(hero)
	Comic.apply(hero)
	var env := WorldEnvironment.new(); env.environment = Environment.new(); var e := env.environment
	e.background_mode = Environment.BG_COLOR; e.background_color = Color(0.11, 0.13, 0.2)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color(0.5, 0.55, 0.75); e.ambient_light_energy = 0.55
	e.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	root.add_child(env)
	var sun := DirectionalLight3D.new(); sun.rotation_degrees = Vector3(-38, -32, 0); sun.light_energy = 1.4; root.add_child(sun)
	var floor := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(40, 40); floor.mesh = pm
	var fm := StandardMaterial3D.new(); fm.albedo_color = Color(0.16, 0.18, 0.26); floor.material_override = fm; root.add_child(floor)
	var sk: Skeleton3D = hero.find_children("*", "Skeleton3D", true, false)[0]
	var ap: AnimationPlayer = hero.find_children("*", "AnimationPlayer", true, false)[0]
	var out := OS.get_environment("OUT")
	if OS.get_environment("POSE") == "1":
		ap.play("WingsDeploy"); ap.seek(0.5, true)
		_rot(sk, "UpperArm.L", Vector3(0, 0, 70)); _rot(sk, "ForeArm.L", Vector3(-80, 0, 0))
		_rot(sk, "UpperArm.R", Vector3(-50, 0, -15)); _rot(sk, "ForeArm.R", Vector3(-95, 0, 0))
		_rot(sk, "UpLeg.L", Vector3(-55, 0, 0)); _rot(sk, "Leg.L", Vector3(85, 0, 0)); _rot(sk, "Spine2", Vector3(0, 18, 0))
	else:
		ap.play("Idle"); ap.seek(0.0, true)
	var cam := Camera3D.new(); root.add_child(cam); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.size = 2.1; cam.make_current()
	var views := {"front": 0.0, "three_quarter": 35.0, "side": 90.0, "back": 180.0}
	if OS.get_environment("POSE") == "1":
		views = {"pose_three_quarter": 30.0, "pose_back": 160.0}
	for v in views:
		var a := deg_to_rad(views[v])
		var target := Vector3(0, 0.98, 0)
		cam.look_at_from_position(target + Vector3(sin(a), 0.12, cos(a)).normalized() * 6.0, target)
		for f in 4: await process_frame
		root.get_texture().get_image().save_png("%s/%s.png" % [out, v])
	if OS.get_environment("POSE") != "1":
		cam.size = 0.55; var t := Vector3(0, 1.72, 0)
		cam.look_at_from_position(t + Vector3(sin(0.5), 0.05, cos(0.5)).normalized() * 6.0, t)
		for f in 4: await process_frame
		root.get_texture().get_image().save_png(out + "/closeup_helmet.png")
	print("PREVIEW_OK")
	quit()

func _rot(sk: Skeleton3D, bone: String, deg: Vector3) -> void:
	var i := sk.find_bone(bone)
	sk.set_bone_pose_rotation(i, sk.get_bone_rest(i).basis.get_rotation_quaternion() * Quaternion.from_euler(deg * PI / 180.0))

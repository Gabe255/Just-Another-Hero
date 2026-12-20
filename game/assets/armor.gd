extends RefCounted

static func apply_to(model: MeshInstance3D) -> int:
	var count := 0
	for i in model.mesh.get_surface_count():
		var source := model.mesh.surface_get_material(i) as StandardMaterial3D
		if source == null or source.emission_enabled:
			continue
		var material := ShaderMaterial.new()
		material.shader = preload("res://assets/armor.gdshader")
		material.set_shader_parameter("pigment",source.albedo_color)
		model.set_surface_override_material(i,material)
		count += 1
	return count

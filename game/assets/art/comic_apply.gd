## Replaces imported glTF materials with the comic shader, keyed by material name suffix.
## Usage: preload("res://assets/art/comic_apply.gd").apply(node)   (walks all MeshInstance3D children)
## Suffix contract (docs/ART_HANDOFF.md): _Suit, _Armor, _Metal, _Energy, _Glass, _Fabric, _Skin, _Paint,
## anything else = generic toon. Names ending _NoInk skip the outline.
extends RefCounted

const TOON := preload("res://assets/art/shaders/comic_toon.gdshader")
const INK := preload("res://assets/art/shaders/comic_outline.gdshader")
static var _cache := {}

static func apply(root: Node, outline_width := 2.2) -> void:
	for mi in root.find_children("*", "MeshInstance3D", true, false):
		var m: MeshInstance3D = mi
		for i in m.mesh.get_surface_count():
			var src := m.mesh.surface_get_material(i)
			if src == null:
				continue
			var key := "%s|%s" % [src.get_instance_id(), outline_width]
			if not _cache.has(key):
				_cache[key] = _convert(src, outline_width)
			m.set_surface_override_material(i, _cache[key])

static func _convert(src: Material, outline_width: float) -> Material:
	var n := src.resource_name
	var sm := ShaderMaterial.new()
	sm.shader = TOON
	sm.resource_name = n + "_comic"
	if src is BaseMaterial3D:
		var b: BaseMaterial3D = src
		sm.set_shader_parameter("albedo", b.albedo_color)
		if b.albedo_texture:
			sm.set_shader_parameter("albedo_texture", b.albedo_texture)
		if b.emission_enabled:
			sm.set_shader_parameter("emission_color", b.emission)
			sm.set_shader_parameter("emission_energy", clampf(b.emission_energy_multiplier, 0.0, 3.0))
	if n.ends_with("_Energy"):
		sm.set_shader_parameter("emission_energy", 1.25)
		sm.set_shader_parameter("rim_strength", 0.0)
		sm.set_shader_parameter("halftone_strength", 0.0)
	elif n.ends_with("_Metal"):
		sm.set_shader_parameter("specular_strength", 1.0)
		sm.set_shader_parameter("rim_strength", 0.5)
	elif n.ends_with("_Glass"):
		sm.set_shader_parameter("specular_strength", 1.2)
		sm.set_shader_parameter("halftone_strength", 0.0)
	elif n.ends_with("_Suit") or n.ends_with("_Fabric"):
		sm.set_shader_parameter("rim_strength", 0.25)
	if outline_width > 0.0 and not n.ends_with("_NoInk") and not n.ends_with("_Energy") and not n.ends_with("_Glass"):
		var ink := ShaderMaterial.new()
		ink.shader = INK
		ink.set_shader_parameter("width_px", outline_width)
		sm.next_pass = ink
	return sm

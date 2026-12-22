// Colored halo around a silhouette. Same inverted hull as the ink outline, but pushed away from the
// camera along the view ray, so it can only ever show around the body and never on top of it.
shader_type spatial;
render_mode unshaded, cull_front, depth_draw_opaque, shadows_disabled;

uniform vec4 ink : source_color = vec4(1.0, 0.25, 0.32, 1.0);
uniform float width_px : hint_range(0.0, 16.0) = 5.0;

void vertex() {
	vec4 view = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	view.xyz *= 1.0 + 0.6 / max(length(view.xyz), 0.6);
	vec4 clip = PROJECTION_MATRIX * view;
	vec3 n = (PROJECTION_MATRIX * vec4(mat3(MODELVIEW_MATRIX) * NORMAL, 0.0)).xyz;
	// Width is authored for a 648-line screen, so it looks the same at every resolution.
	clip.xy += normalize(n.xy + vec2(1e-6)) / VIEWPORT_SIZE * width_px * (VIEWPORT_SIZE.y / 648.0) * 2.0 * clip.w;
	POSITION = clip;
}

void fragment() {
	ALBEDO = ink.rgb;
}

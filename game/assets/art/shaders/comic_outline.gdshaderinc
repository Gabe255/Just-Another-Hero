// Inverted-hull ink outline with a constant on-screen width in pixels (works for perspective and
// orthographic cameras). Thins out with distance so far buildings don't turn into ink blobs.
render_mode unshaded, cull_front, depth_draw_opaque;

uniform vec4 ink : source_color = vec4(0.02, 0.02, 0.04, 1.0);
uniform float width_px : hint_range(0.0, 8.0) = 2.2;
uniform float fade_start = 25.0; // metres; beyond this the line thins to 40%

#ifdef PEOPLE
uniform vec4 palette[32] : source_color;
#endif

void vertex() {
	vec4 clip = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	vec3 n_clip = (PROJECTION_MATRIX * vec4(mat3(MODELVIEW_MATRIX) * NORMAL, 0.0)).xyz;
	float dist = length((MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz);
	float w = width_px * clamp(fade_start / max(dist, 0.001), 0.4, 1.0);
	clip.xy += normalize(n_clip.xy + vec2(1e-6)) / VIEWPORT_SIZE * w * 2.0 * clip.w;
	POSITION = clip;
#ifdef PEOPLE
	if (palette[int(UV.x * 32.0)].a < 0.1) POSITION = vec4(9.0, 9.0, 9.0, 1.0);
#endif
}

void fragment() {
	ALBEDO = ink.rgb;
}

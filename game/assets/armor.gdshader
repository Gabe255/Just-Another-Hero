shader_type spatial;
render_mode unshaded;
uniform vec4 pigment : source_color;
void fragment() {
	vec3 n = normalize(mat3(INV_VIEW_MATRIX) * NORMAL);
	float d = abs(dot(n, vec3(-0.46,0.71,0.52)));
	vec2 band = d < 0.12 ? vec2(0.28,0.001) :
		(d < 0.48 ? vec2(0.66,0.003) :
		(d < 0.85 ? vec2(1.0,0.007) : vec2(1.25,0.025)));
	ALBEDO = pigment.rgb * band.x + vec3(band.y);
}

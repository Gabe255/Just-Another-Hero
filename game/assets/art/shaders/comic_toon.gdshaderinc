// Comic cel shading: two light bands, tinted shadow, halftone dots in the shadow side, rim light,
// optional stepped specular for metal. Works in Forward+, Mobile and Compatibility.
render_mode diffuse_lambert, specular_disabled;

uniform vec4 albedo : source_color = vec4(0.5, 0.5, 0.5, 1.0);
uniform sampler2D albedo_texture : source_color, filter_linear_mipmap, hint_default_white;
uniform vec4 shadow_tint : source_color = vec4(0.42, 0.46, 0.68, 1.0); // multiplied into the shadow side
uniform float band_mid : hint_range(0.0, 1.0) = 0.45;   // brightness of the middle band
uniform float band_edge : hint_range(-1.0, 1.0) = 0.05; // N.L threshold between shadow and light
uniform float band_softness : hint_range(0.0, 0.2) = 0.02;
uniform float halftone_strength : hint_range(0.0, 1.0) = 0.35;
uniform float halftone_scale : hint_range(2.0, 24.0) = 7.0; // dot spacing in pixels
uniform vec4 rim_color : source_color = vec4(0.35, 0.55, 1.0, 1.0);
#ifndef PEOPLE
uniform float rim_strength : hint_range(0.0, 2.0) = 0.35;
uniform float specular_strength : hint_range(0.0, 2.0) = 0.0; // >0 for metal accents
#endif
uniform vec4 emission_color : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform float emission_energy : hint_range(0.0, 8.0) = 0.0;

#ifdef PEOPLE
// One welded body: UV.x picks the garment. Alpha: 0 taken off, .6 metal, .8 skin and paint, 1 cloth.
uniform vec4 palette[32] : source_color;
varying flat vec4 coat;
void vertex() {
	coat = palette[int(UV.x * 32.0)];
	if (coat.a < 0.1) VERTEX = vec3(0.0);
}
#endif

void fragment() {
#ifdef PEOPLE
	vec3 base = coat.rgb;
	float rim_strength = coat.a > 0.9 ? 0.25 : coat.a > 0.7 ? 0.35 : 0.5;
#else
	vec3 base = albedo.rgb * texture(albedo_texture, UV).rgb;
#endif
	ALBEDO = base;
	EMISSION = emission_color.rgb * emission_energy;
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 4.0);
	EMISSION += rim_color.rgb * rim * rim_strength * (0.25 + base * 2.0);
	// A clean edge of sky light from above, so dark suits never melt into a dark street.
	float up = clamp((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).y * 0.6 + 0.5, 0.0, 1.0);
	float edge = smoothstep(0.60, 0.66, (1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0)) * (0.55 + 0.45 * up));
	EMISSION += mix(rim_color.rgb, vec3(1.0), 0.35) * edge * (0.10 + base * 0.35);
}

void light() {
#ifdef PEOPLE
	float specular_strength = coat.a < 0.7 ? 1.0 : 0.0;
#endif
	float ndl = dot(NORMAL, LIGHT);
	float lit = smoothstep(band_edge - band_softness, band_edge + band_softness, ndl);
	float top = smoothstep(0.55 - band_softness, 0.55 + band_softness, ndl);
	float shade = mix(band_mid * lit, 1.0, top);
	float shadowed = min(lit, ATTENUATION);
	shade = mix(0.0, shade, step(0.5, ATTENUATION) * 0.85 + 0.15 * ATTENUATION);
	// halftone: light dots that grow toward the lit side, only in shadow
	vec2 cell = fract(FRAGCOORD.xy / halftone_scale) - 0.5;
	float radius = 0.5 * clamp(ndl * 0.5 + 0.5, 0.0, 1.0);
	float dots = (1.0 - step(radius, length(cell))) * (1.0 - lit) * halftone_strength;
	vec3 shadow_col = shadow_tint.rgb * (0.35 + dots);
	vec3 col = mix(shadow_col, vec3(1.0), shade);
	DIFFUSE_LIGHT += col * LIGHT_COLOR * 0.4;
	if (specular_strength > 0.0) {
		float spec = step(0.94, dot(reflect(-LIGHT, NORMAL), VIEW)) * lit * ATTENUATION;
		SPECULAR_LIGHT += spec * specular_strength * LIGHT_COLOR * 0.4;
	}
}

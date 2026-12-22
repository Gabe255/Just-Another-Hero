shader_type spatial;
render_mode unshaded, cull_back, depth_draw_never;
uniform float phase;
uniform float counter;
uniform vec3 deep=vec3(.025,.32,.98);
uniform vec3 bright=vec3(.45,.96,1.); // both follow the suit color
void fragment() {
 vec2 p = UV * 2.0 - 1.0;
 float r = length(p);
 if (r > 1.0) { discard; }
 float edge = smoothstep(0.9, 1.0, r);
 float ring = 1.0 - smoothstep(0.0, 0.016, abs(r - 0.86));
 float wave = 1.0 - smoothstep(0.0, 0.055, abs(r - fract(phase)));
 ALBEDO = mix(deep,bright,edge + counter*.4);
 ALPHA = clamp(0.13 + 0.7 * edge + 0.44 * ring + 0.16 * wave + counter*.15, 0.0, 1.0);
}

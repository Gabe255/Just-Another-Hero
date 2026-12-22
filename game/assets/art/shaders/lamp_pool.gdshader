// A street light's pool on the ground. Two flat rings like a printed comic, brighter in the rain.
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled, fog_disabled;
uniform float night = 0.;
void fragment(){
 float r=length(UV*2.-1.);
 float glow=(1.-smoothstep(.0,1.,r))*.6+(1.-smoothstep(.52,.56,r))*.22;
 ALBEDO=COLOR.rgb*glow*night*.5;
}

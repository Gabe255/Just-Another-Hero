shader_type spatial;
render_mode unshaded, depth_draw_never, shadows_disabled;
// Soft contact shadow under furniture: a box that fades at its rim.
void fragment(){
 vec2 q=abs(UV-.5)*2.;
 float d=length(max(q-.55,0.))/.45;
 ALBEDO=vec3(.03,.03,.10);
 ALPHA=.5*(1.-smoothstep(0.,1.,d));
}

// Headlights on the road: two soft cones that widen and fade away from the bumper.
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled, fog_disabled;
uniform float night = 0.;
void fragment(){
 float along=UV.y; // 0 at the bumper
 float spread=mix(.07,.2,along);
 float x=UV.x-.5;
 float cone=max(1.-smoothstep(spread*.55,spread,abs(x-.17-along*.05)),1.-smoothstep(spread*.55,spread,abs(x+.17+along*.05)));
 ALBEDO=vec3(1.,.82,.52)*cone*pow(1.-along,1.4)*smoothstep(0.,.04,along)*night*.5;
}

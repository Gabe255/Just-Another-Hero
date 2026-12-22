// One box of drops that wraps around the camera: no particles to simulate, one draw call.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
uniform vec3 eye;
uniform float flakes=0.;
uniform float amount=1.;
const vec3 SPAN=vec3(26.,18.,26.);
void vertex(){
 vec3 seed=INSTANCE_CUSTOM.xyz;
 float fall=mix(23.,2.1,flakes)*(.8+.4*seed.x);
 vec3 p=seed*SPAN;
 p.y-=TIME*fall;
 p.x+=mix(TIME*2.6,sin(TIME*.8+seed.z*20.)*1.1,flakes);
 p=mod(p-eye,SPAN)-SPAN*.5+eye;
 vec3 right=normalize(cross(vec3(0.,1.,0.),INV_VIEW_MATRIX[2].xyz));
 vec3 up=mix(vec3(-.11,1.,0.),normalize(cross(INV_VIEW_MATRIX[2].xyz,right)),flakes);
 vec2 size=mix(vec2(.034,1.05),vec2(.11,.11),flakes)*step(INSTANCE_CUSTOM.w,amount);
 VERTEX=p+right*VERTEX.x*size.x+up*VERTEX.y*size.y;
 MODELVIEW_MATRIX=VIEW_MATRIX;
}
void fragment(){
 ALBEDO=mix(vec3(.72,.84,1.),vec3(1.),flakes);
 ALPHA=mix(.55,.95,flakes)*smoothstep(1.2,3.,-VERTEX.z);
}

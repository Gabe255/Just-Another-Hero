// Paint on a ribbed steel wall. `done` 0..1: chalk outline on bare wall, painted from the bottom up.
shader_type spatial;
render_mode diffuse_lambert, specular_disabled;
uniform sampler2D art : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform float done=1.;
uniform vec3 bare : source_color=vec3(.23,.26,.34);
void fragment(){
 float rib=fract(UV.x*18.);
 vec3 c=texture(art,UV).rgb;
 vec2 e=vec2(.0028,.0056);
 vec3 w=vec3(.3,.59,.11);
 float l=dot(textureLod(art,UV,1.).rgb,w);
 float edge=abs(l-dot(textureLod(art,UV+vec2(e.x,0.),1.).rgb,w))+abs(l-dot(textureLod(art,UV+vec2(0.,e.y),1.).rgb,w));
 vec3 chalk=mix(bare,vec3(.93,.95,1.),smoothstep(.1,.3,edge)*.85);
 // Roller strokes: every strip stops at its own height, and runs a little.
 float strip=floor(UV.x*26.);
 float top=done*1.16-.08+.055*sin(strip*12.9898)-.03*smoothstep(.25,.0,abs(fract(UV.x*26.)-.5));
 float wet=step(1.-UV.y,top);
 c=mix(chalk,c,wet);
 ALBEDO=c*(1.-.16*smoothstep(.86,.95,rib)+.05*smoothstep(.0,.08,rib)*(1.-smoothstep(.08,.16,rib)));
 EMISSION=c*.07;
 ROUGHNESS=1.;
}

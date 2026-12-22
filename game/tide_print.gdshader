shader_type spatial;
render_mode specular_disabled;
// Screen-printed breakwater panorama. A continuous ink border, two
// rolling wave layers and a flying gull on a field of sun rays.
uniform float aspect=4.;
uniform vec3 gold : source_color=vec3(1.,.824,.235);
uniform vec3 paper : source_color=vec3(.984,.957,.886);
uniform vec3 ink : source_color=vec3(.051,.059,.102);
uniform vec3 sky : source_color=vec3(.095,.52,.54);
float wing(vec2 p){
 p.x=abs(p.x);
 return abs(p.y-.31*p.x+.48*p.x*p.x)-max(0.,.038-.063*p.x);
}
void fragment(){
 vec2 p=(UV-.5)*vec2(aspect,-1.);
 vec2 sun=p-vec2(.42,.023);
 float d=length(sun);
 float ray=fract(atan(sun.y,sun.x)*3.82);
 vec3 c=mix(sky,paper,.28*step(.63,ray));
 if (d<.387) c=ink;
 if (d<.366) c=mix(vec3(.93,.153,.062),gold,smoothstep(-.23,.23,p.y));
 float ridge=p.y+.181-.07*sin(p.x*5.);
 if(ridge<.04)c=paper;
 if(ridge<.014)c=ink;
 if(ridge<-.02)c=sky;
 if(p.y<-.33-.06*sin(7.*p.x))c=ink;
 float bird=wing((p-vec2(-.15,.1))*vec2(.9,-1.));
 if(bird<.012)c=paper;
 if(bird<.0)c=ink;
 vec2 dots=fract((p+vec2(p.y*.5,0.))*29.)-.5;
 c=mix(c,ink,.38*step(length(dots),.245)*step(p.y,-.18));
 if(abs(p.x)>aspect*.5-.04 || abs(p.y)>.46)c=ink;
 ALBEDO=c;
 EMISSION=.19*c;
}

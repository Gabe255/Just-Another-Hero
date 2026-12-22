shader_type spatial;
render_mode specular_disabled;
uniform vec4 paint : source_color;
uniform float finish=0.0;
global uniform float snow;
varying vec3 place;
varying vec3 face;
void vertex(){
 place=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 face=abs(MODEL_NORMAL_MATRIX*NORMAL);
}
float grain(vec2 p){
 vec3 p3=fract(p.xyx*vec3(.1031,.1030,.0973));
 p3+=dot(p3,p3.yzx+33.33);
 return fract((p3.x+p3.y)*p3.z);
}
void fragment(){
 vec3 col=paint.rgb;
 vec2 uv=vec2(face.x>.5?place.z:place.x,place.y);
 if(face.y>.7)uv=place.xz;
 if(finish>=2.0){
  float grime=grain(floor(uv*3.))*.05+grain(floor(uv*42.))*.12;
  if(finish==2.) {
   float d=abs(uv.x);
   col*=.75+smoothstep(2.2,5.,d)*.18-smoothstep(6.,8.7,d)*.47+grime;
   col*=1.-.19*smoothstep(.80,.985,abs(sin(d*1.9)));
  } else {
   vec2 seams=abs(fract(uv/1.92)-.5);
   col*=(.92+grime)*(.77+.23*step(max(seams.x,seams.y),.493));
   col*=1.-.36*smoothstep(11.4,12.5,abs(uv.x))*(1.-step(14.,abs(uv.x)));
  }
 } else if(face.y<.5) {
  vec2 unit=finish==0.?vec2(.51,.221):vec2(1.36,.65);
  vec2 p=uv/unit;
  if(finish==0.)p.x+=mod(floor(p.y),2.)*.5;
  float tint=grain(floor(p));
  vec2 q=abs(fract(p)-.5);
  float gap=smoothstep(.46,.495,max(q.x,q.y));
  float fade=1.-smoothstep(14.,48.,length(VERTEX));
  col*=1.+(.19*(tint-.5)-gap*.28)*fade;
  col*=.78+.22*smoothstep(0.,7.,place.y);
 }else{
  vec2 q=abs(fract(uv/2.6)-.5);
  col=mix(vec3(.092,.131,.185),vec3(.19,.22,.26),step(.484,max(q.x,q.y)));
 }
 if(face.y>.7&&finish!=1.){
  float patchy=finish==2.?smoothstep(.25,.75,abs(sin(abs(uv.x)*1.9))):1.; // tyre tracks stay dark
  col=mix(col,vec3(.84,.89,.98),snow*.9*patchy);
 }
 ALBEDO=col;
 ROUGHNESS=1.;
}

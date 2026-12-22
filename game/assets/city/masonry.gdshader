shader_type spatial;
render_mode specular_disabled;
uniform vec4 paint : source_color;
uniform float finish=0.0;
uniform sampler2D ink:filter_linear_mipmap,repeat_enable;
global uniform float snow;
global uniform float wet;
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
 vec3 shine=vec3(0.);
 vec2 uv=vec2(face.x>.5?place.z:place.x,place.y);
 if(face.y>.7)uv=place.xz;
 if(finish>=2.0){
  vec4 t=texture(ink,uv/16.);
  float k=(finish==2.?t.r:t.g)*2.;
  if(finish==2.) {
   float d=abs(uv.x);
   col*=.82+smoothstep(2.2,5.,d)*.18-smoothstep(6.,8.7,d)*.47;
   col*=1.-.12*smoothstep(.80,.985,abs(sin(d*1.9)));
   col*=k*k;
  } else {
   col*=k*k*.97;
   col*=1.-.36*smoothstep(11.4,12.5,abs(uv.x))*(1.-step(14.,abs(uv.x)));
  }
  if(wet>.01&&face.y>.7){
   col*=1.-.3*wet;
   float puddle=smoothstep(.86-.6*wet,.9-.6*wet,t.a);
   float streak=step(.8,fract(place.x*.35+place.z*.22+VIEW.x*2.));
   vec3 sky=vec3(.50,.70,1.)*(.45+.65*pow(1.-clamp(VIEW.y,0.,1.),2.));
   col=mix(col,sky*(.55+.3*streak),puddle*.85);
   shine=puddle*(vec3(.03,.05,.10)+vec3(.22,.13,.10)*streak);
   col*=1.-.35*(smoothstep(.80-.6*wet,.84-.6*wet,t.a)-puddle);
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
 EMISSION=shine;
 ROUGHNESS=1.;
}

// Roads, sidewalks and lawns: paint colour times one hand-inked tile (tools/ground_ink.py), plus kerbs, gutters, manholes and puddles.
shader_type spatial;
render_mode specular_disabled,diffuse_lambert;
uniform sampler2D ink:filter_linear_mipmap,repeat_enable;
global uniform float snow;
global uniform float wet;
varying float mode;
varying vec2 place;
varying vec2 local;
varying vec2 span;
void vertex(){
 mode=INSTANCE_CUSTOM.x;
 place=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
 span=vec2(length(MODEL_MATRIX[0].xyz),length(MODEL_MATRIX[2].xyz))*.5;
 local=VERTEX.xz*2.*span;
}
void fragment(){
 vec3 c=COLOR.rgb;
 vec3 glow=vec3(0.);
 if(mode>.1){
  vec4 t=texture(ink,place/16.);
  float broad=texture(ink,place.yx/173.+.31,2.).r;
  bool upright=span.x<span.y;
  float across=upright?local.x:local.y;
  float along=upright?place.y:place.x;
  float edge=min(span.x,span.y)-abs(across);
  float k;
  if(mode<.3){
   k=t.r*2.;
   k*=1.-.16*step(edge,.5)-.10*step(edge,.22);
   float lane=abs(abs(across)-2.45);
   k*=1.-.055*smoothstep(.42,.2,abs(lane-.78));
   float reach=length(vec2(abs(across)-2.45,mod(along+(across>0.?0.:11.),26.)-13.));
   if(reach<.46&&span.y+span.x>20.){
    vec2 q=abs(fract(place*7.)-.5);
    k=reach>.4?.42:(reach>.35?.8:mix(.6,.9,step(.27,max(q.x,q.y))));
   }
  }else if(mode<.5){
   k=t.g*2.;
   if(min(span.x,span.y)<2.){
    if(edge<.27)k=1.12*(1.-.35*step(.47,abs(fract(along/1.5)-.5)));
    if(abs(edge-.285)<.022)k=.5;
   }
  }else k=t.b*2.;
  c*=k*k*(1.+(broad-.5)*.9);
  if(mode<.5&&wet>.01){
   c*=1.-.3*wet;
   float puddle=smoothstep(.86-.6*wet,.9-.6*wet,t.a);
   float rim=smoothstep(.80-.6*wet,.84-.6*wet,t.a)-puddle;
   vec3 sky=vec3(.50,.70,1.)*(.45+.65*pow(1.-clamp(VIEW.y,0.,1.),2.));
   float streak=step(.8,fract(place.x*.35+place.y*.22+VIEW.x*2.));
   c=mix(c,sky*(.55+.3*streak),puddle*.85);
   glow+=puddle*(vec3(.03,.05,.10)+vec3(.22,.13,.10)*streak);
   c*=1.-rim*.35;
  }
 }
 c=mix(c,vec3(.84,.89,.98),snow*(mode>.1&&mode<.3?.62:.95));
 ALBEDO=c;
 EMISSION=glow;
 ROUGHNESS=1.;
}

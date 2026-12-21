shader_type spatial;
render_mode specular_disabled;
uniform float night=0.;
varying float mode;
varying vec3 place;
void vertex(){
 mode=INSTANCE_CUSTOM.x;
 place=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
 vec3 c=COLOR.rgb;
 vec3 glow=vec3(0.);
 if(mode>.1){
  if(mode<.65) {
   // Painted diagonal reflection and a skyline silhouette in window glass.
   float x=place.x+place.z;
   float streak=fract(.66*x-.32*place.y+.09*VIEW.x);
   float rim=smoothstep(.82,.87,streak)*(1.-smoothstep(.95,.99,streak));
   c=mix(c,vec3(.12,.27,.48),.24)+vec3(.095,.15,.2)*rim;
   if(mode>.33){
    c=mix(c,vec3(1.,.49,.115),night);
    glow+=vec3(1.,.5,.17)*night*.76;
   }else glow+=c*.13;
  } else glow+=c*(.24+night*1.27);
 }
 ALBEDO=c;
 EMISSION=glow;
 ROUGHNESS=.91;
}

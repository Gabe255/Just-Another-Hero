shader_type spatial;
render_mode diffuse_lambert, specular_disabled;
uniform vec4 paint : source_color = vec4(1.0);
uniform float night = 0.0;
uniform float mixed = 0.0; // 1: every copy picks its own body colour
varying vec3 coat;
varying vec3 place;
void vertex(){
 coat=paint.rgb;
 if(mixed>.5){
  int pick=int(mod(floor(MODEL_MATRIX[3].z/3.)*5.+floor(MODEL_MATRIX[3].x)*3.,8.));
  coat=pick==0?vec3(.60,.08,.08):pick==1?vec3(.04,.18,.46):pick==2?vec3(.86,.45,.05):pick==3?vec3(.05,.27,.16):pick==4?vec3(.78,.16,.04):pick==5?vec3(.24,.09,.46):pick==6?vec3(.80,.76,.60):vec3(.03,.05,.14);
 }
 place=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
 float code=UV.x;
 vec3 ink=OUTPUT_IS_SRGB ? pow(COLOR.rgb,vec3(.455)) : COLOR.rgb;
 if(abs(code-.5)<.1){ink=coat;}
 if(abs(code-.75)<.1){
  float stripe=step(.76,fract((place.x+place.z)*.8+place.y*1.65));
  ink+=vec3(.055,.12,.18)*stripe;
 }
 ALBEDO=ink;
 ROUGHNESS=.83;
 EMISSION=ink*(.07+night*.11);
 if(code<.34)EMISSION+=ink*(.36+night*2.);
}
void light(){
 float key=dot(NORMAL,LIGHT);
 float tone=.26+.49*smoothstep(-.04,.08,key)+.32*smoothstep(.57,.72,key);
 DIFFUSE_LIGHT+=ALBEDO*LIGHT_COLOR*ATTENUATION*tone*.36;
}

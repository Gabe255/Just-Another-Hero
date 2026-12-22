shader_type spatial;
render_mode diffuse_lambert, specular_disabled, cull_disabled;
// instance custom x = peck 0..1 on the ground, wing phase in the air
uniform bool fly = false;
void vertex(){
 if(fly){
  float s=sign(VERTEX.x);
  float reach=max(abs(VERTEX.x)-.06,0.);
  float a=sin(TIME*26.+INSTANCE_CUSTOM.x*6.28)*(.95+reach);
  VERTEX.x=s*(min(abs(VERTEX.x),.06)+reach*cos(a));
  VERTEX.y+=reach*sin(a);
 }else{
  // tip the whole bird about its feet, tail up
  float a=INSTANCE_CUSTOM.x*.75;
  vec3 v=VERTEX;
  float k=smoothstep(.05,.13,v.y);
  VERTEX.z=mix(v.z,v.z*cos(a)+(v.y-.1)*sin(a),k);
  VERTEX.y=mix(v.y,.1+(v.y-.1)*cos(a)-v.z*sin(a),k);
 }
}
void fragment(){
 ALBEDO=OUTPUT_IS_SRGB?pow(COLOR.rgb,vec3(.455)):COLOR.rgb;
 EMISSION=ALBEDO*.12;
}

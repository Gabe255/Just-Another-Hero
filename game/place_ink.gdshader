shader_type spatial;
render_mode specular_disabled;
varying float glow;
varying float face;
void vertex(){
 glow=step(.8,INSTANCE_CUSTOM.x);
 face=dot(normalize(MODEL_NORMAL_MATRIX*NORMAL),normalize(vec3(.44,.86,.29)));
}
void fragment(){
 vec3 paint=COLOR.rgb;
 vec2 paper=fract((FRAGCOORD.xy+vec2(FRAGCOORD.y*.45,0.))*.25)-.5;
 float dots=(1.-smoothstep(.16,.31,length(paper)))*step(face,.05);
 ALBEDO=paint*(.9+.1*step(.35,face)-dots*.23);
 EMISSION=paint*(.16+.84*glow);
}

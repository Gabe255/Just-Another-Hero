shader_type spatial;
render_mode unshaded, shadows_disabled;
// A room drawn behind flat glass: the view ray is followed to the far wall, so it shifts as you walk past.
// One quad per window. Instance color = wall paint, instance custom x = seed.
uniform float night = 0.;
varying vec3 at;
varying vec3 ray;
varying vec2 half_size;
varying float seed;
float hash(float n){return fract(sin(n*91.7+seed*37.3)*4375.5);}
float box(vec2 p,vec2 c,vec2 b){vec2 d=abs(p-c)-b;return max(d.x,d.y);}
float on(float d){return 1.-smoothstep(0.,fwidth(d)+.002,d);}
void vertex(){
 seed=INSTANCE_CUSTOM.x;
 vec3 x=MODEL_MATRIX[0].xyz;vec3 y=MODEL_MATRIX[1].xyz;
 half_size=vec2(length(x),length(y))*.5;
 vec3 nx=normalize(x);vec3 ny=normalize(y);vec3 nz=cross(nx,ny);
 at=vec3(VERTEX.xy*half_size*2.,0.);
 vec3 v=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz-CAMERA_POSITION_WORLD;
 ray=vec3(dot(v,nx),dot(v,ny),dot(v,nz));
}
void fragment(){
 float depth=4.2;
 vec3 d=normalize(ray);
 d.z=min(d.z,-.02);
 vec3 t=vec3(((d.x>0.?half_size.x:-half_size.x)-at.x)/(abs(d.x)<.0001?.0001:d.x),((d.y>0.?half_size.y:-half_size.y)-at.y)/(abs(d.y)<.0001?.0001:d.y),-depth/d.z);
 float far=min(t.x,min(t.y,t.z));
 vec3 p=at+d*far;
 vec3 wall=COLOR.rgb;
 vec3 c;
 float kind=floor(hash(1.)*3.); // 0 office lobby, 1 gallery, 2 bar
 float floor_y=-half_size.y;
 if(far==t.y&&d.y>0.){ // ceiling with light strips
  c=wall*.55;
  c=mix(c,vec3(1.,.97,.86),on(abs(fract(p.z*.7+.5)-.5)-.12)*step(abs(p.x),half_size.x*.8));
 }else if(far==t.y){ // checked floor
  float k=mod(floor(p.x*1.4)+floor(p.z*1.4),2.);
  c=mix(vec3(.16,.19,.32),vec3(.3,.34,.5),k)+wall*.12;
 }else if(far==t.x){c=wall*.62;c=mix(c,wall*.4,on(abs(fract(p.z*.5)-.5)-.03));}
 else{
  c=wall*.86;
  c=mix(c,wall*.5,step(p.y,floor_y+.75));
  if(kind<1.){ // name plate and lift doors
   c=mix(c,vec3(.08,.1,.2),on(box(p.xy,vec2(half_size.x*.42,floor_y+1.05),vec2(.5,1.05))));
   c=mix(c,vec3(.72,.76,.86),on(box(p.xy,vec2(half_size.x*.42-.22,floor_y+1.),vec2(.19,.95)))+on(box(p.xy,vec2(half_size.x*.42+.22,floor_y+1.),vec2(.19,.95))));
   c=mix(c,vec3(1.,.82,.24),on(box(p.xy,vec2(-half_size.x*.4,floor_y+1.85),vec2(.5,.16))));
  }else if(kind<2.){ // framed pictures
   for(float i=-1.;i<2.;i+=1.){
    vec2 q=vec2(i*half_size.x*.62,floor_y+1.6);
    vec3 paint=.5+.5*cos(6.28*(hash(i+5.)+vec3(0.,.33,.67)));
    c=mix(c,vec3(.98,.95,.88),on(box(p.xy,q,vec2(.42,.5))));
    c=mix(c,paint,on(box(p.xy,q,vec2(.34,.42))));
    c=mix(c,paint.brg*.8,on(length(p.xy-q-vec2(.05,-.1))-.2));
   }
  }else{ // shelves of bottles
   for(float i=0.;i<3.;i+=1.){
    float y=floor_y+1.15+i*.5;
    c=mix(c,vec3(.12,.1,.18),on(box(p.xy,vec2(0.,y),vec2(half_size.x*.85,.03))));
    float cell=floor(p.x/.17);
    float tall=.16+.16*hash(cell+i*31.);
    vec3 glass=.5+.5*cos(6.28*(hash(cell*3.+i)+vec3(0.,.33,.67)));
    c=mix(c,glass,on(box(vec2(p.x-(cell+.5)*.17,p.y),vec2(0.,y+.03+tall*.5),vec2(.055,tall*.5)))*step(abs(p.x),half_size.x*.82));
   }
  }
 }
 c*=1.-.28*smoothstep(1.,depth*1.4,far);
 // A cut-out row of things halfway in: people, a plant, a counter.
 vec3 m=at+d*(-1.7/d.z);
 if(abs(m.x)<half_size.x&&abs(m.y)<half_size.y){
  vec3 dark=vec3(.09,.09,.2)+wall*.12;
  float bar=box(m.xy,vec2(half_size.x*(hash(9.)-.5),floor_y+.5),vec2(.85,.5));
  c=mix(c,dark*1.7,on(bar));
  c=mix(c,wall*1.05,on(box(m.xy,vec2(half_size.x*(hash(9.)-.5),floor_y+1.02),vec2(.92,.05))));
  for(float i=0.;i<2.;i+=1.){
   if(hash(i+20.)<.35)continue;
   vec2 q=vec2(half_size.x*(hash(i+14.)*1.6-.8),floor_y);
   float man=min(length(m.xy-q-vec2(0.,1.62))-.13,min(box(m.xy,q+vec2(0.,1.13),vec2(.17,.32))-.05,box(m.xy,q+vec2(0.,.42),vec2(.12,.42))-.02));
   c=mix(c,mix(dark,.5+.5*cos(6.28*(hash(i+3.)+vec3(0.,.33,.67))),.35),on(man));
  }
  if(hash(30.)>.4){
   vec2 q=vec2(half_size.x*.8*sign(hash(31.)-.5),floor_y);
   c=mix(c,vec3(.72,.35,.25),on(box(m.xy,q+vec2(0.,.22),vec2(.17,.22))));
   float leaf=min(length((m.xy-q-vec2(.14,.85))*vec2(1.3,.8))-.27,length((m.xy-q-vec2(-.14,.78))*vec2(1.3,.8))-.25);
   c=mix(c,vec3(.13,.47,.34),on(leaf));
  }
 }
 c=c*mix(.74,1.12,night)+wall*.1*night;
 // Painted reflection on the glass.
 float x=(at.x+at.y*.55)*.42+seed*3.;
 float s=on(abs(fract(x)-.5)-.09)+on(abs(fract(x+.24)-.5)-.025);
 c=mix(c,vec3(.72,.86,1.),s*mix(.24,.07,night));
 ALBEDO=pow(max(c,0.),vec3(2.2)); // painted in sRGB
}

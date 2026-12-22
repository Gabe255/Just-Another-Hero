shader_type spatial;
render_mode diffuse_lambert, specular_disabled;
// Drawn surfaces for rooms. UV is stretched to metres by "size".
// Floors: 0 planks, 1 checker, 2 tile, 3 carpet, 4 arcade carpet. Walls: 5 wainscot, 6 brick, 7 subway tile, 8 stripes. 9 street view, 10 ceiling, 11 game screen, 12 rug.
uniform vec4 a : source_color = vec4(1.);
uniform vec4 b : source_color = vec4(.5);
uniform int style = 0;
uniform vec2 size = vec2(4.);
uniform float day = 1.;
uniform vec2 win = vec2(0.); // centre and width of the front windows, for the sun patches on the floor
uniform float seed = 0.;
float hash(vec2 p){return fract(sin(dot(p,vec2(41.3,289.1)))*4375.5);}
float line(float d,float w){float f=fwidth(d);return 1.-smoothstep(w,w+f*1.5,abs(d));}
float cell(float x,float s){return (fract(x/s+.5)-.5)*s;}
vec3 hue(float h){return .55+.45*cos(6.283*(h+vec3(0.,.33,.67)));}
void fragment(){
 vec2 m=UV*size;
 bool wall=(style>=5&&style<=8);
 if(wall||style==9||style==11)m.y=size.y-m.y;
 vec3 c=a.rgb;
 vec3 glow=vec3(0.);
 if(style==0){
  float row=floor(m.x/.17);
  float at=m.y+hash(vec2(row,3.))*1.9;
  float seg=floor(at/1.9);
  c*=.8+.3*hash(vec2(row,seg));
  c*=1.-.05*step(.5,fract(m.x*47.+sin(m.y*3.+row)*.6));
  c=mix(c,b.rgb,.75*max(line(cell(m.x-.085,.17),.004),line(cell(at-.95,1.9),.005)));
 }else if(style==1||style==2){
  float s=style==1?.5:.62;
  vec2 q=floor(m/s);
  c=(style==1&&mod(q.x+q.y,2.)>.5)?b.rgb:a.rgb*(.94+.08*hash(q));
  c*=1.-.28*max(line(cell(m.x-s*.5,s),.006),line(cell(m.y-s*.5,s),.006));
 }else if(style==3){
  c*=.93+.12*hash(floor(m*34.));
 }else if(style==4){
  vec2 q=floor(m/.55);
  vec2 f=fract(m/.55)-.5+vec2(hash(q)-.5,hash(q+7.)-.5)*.4;
  float k=hash(q+2.);
  float d=k<.35?abs(length(f)-.16)-.03:(k<.6?length(f)-.07:(k<.85?max(abs(f.x+f.y*.6)-.035,abs(f.y)-.2):abs(f.y-sin(f.x*16.)*.06)-.03+step(.24,abs(f.x))));
  c=mix(c,hue(hash(q+5.))*.85,1.-smoothstep(0.,.02,d));
 }else if(style==5||style==8){
  if(style==8)c*=.93+.09*step(.5,fract(m.x/.34));
  float low=1.-step(1.,m.y);
  c=mix(c,b.rgb,low);
  float px=cell(m.x-.45,.9);
  float inner=max(abs(px)-.34,abs(m.y-.52)-.3);
  c*=1.-low*(.2*line(inner,.008)-.08*step(inner,0.));
  c=mix(c,b.rgb*1.22,line(m.y-1.02,.035));
  c*=1.-.4*line(m.y-.975,.006);
 }else if(style==6){
  float row=floor(m.y/.13);
  float x=m.x+mod(row,2.)*.16;
  vec2 q=vec2(floor(x/.32),row);
  c*=.82+.3*hash(q);
  c=mix(c,b.rgb,max(line(cell(x-.16,.32),.007),line(cell(m.y-.065,.13),.007)));
 }else if(style==7){
  float low=1.-step(1.62,m.y);
  float row=floor(m.y/.15);
  float x=m.x+mod(row,2.)*.15;
  vec3 t=b.rgb*(.94+.1*hash(vec2(floor(x/.3),row)));
  t*=1.-.2*max(line(cell(x-.15,.3),.005),line(cell(m.y-.075,.15),.005));
  c=mix(c,t,low);
  c*=1.-.35*line(m.y-1.62,.01);
 }else if(style==9){
  vec2 p=m/size.y;
  vec3 sky=mix(vec3(.02,.03,.10),vec3(.33,.66,.95),day);
  c=mix(mix(vec3(.10,.08,.25),vec3(.86,.94,1.),day),sky,smoothstep(.15,1.,p.y));
  for(int k=0;k<2;k++){
   float w=k==0?.34:.52;
   float col=floor((p.x+seed)/w);
   float h=(k==0?.62:.36)+.3*hash(vec2(col,float(k)+seed));
   if(p.y<h){
    vec3 wallc=mix(mix(vec3(.05,.06,.16),vec3(.07,.08,.2),float(k)),mix(vec3(.55,.7,.9),mix(vec3(.72,.42,.36),vec3(.36,.46,.7),hash(vec2(col,9.))),float(k)),day);
    vec2 g=vec2(fract((p.x+seed)/w)*4.,p.y*(k==0?16.:11.));
    float lit=step(.24,fract(g.x))*step(fract(g.x),.76)*step(.3,fract(g.y))*step(fract(g.y),.8)*step(g.y,h*(k==0?16.:11.)-1.);
    float on=step(.45,hash(floor(g)+vec2(col*7.,float(k))));
    c=mix(wallc,mix(mix(vec3(.1,.11,.24),vec3(1.,.8,.42),on),vec3(.3,.46,.68),day),lit);
   }
  }
  float shine=smoothstep(.02,.0,abs(fract(p.x*.7-p.y*.35+.2)-.5)-.07)*.13;
  glow=(c+shine)*mix(.85,1.,day);
  c=vec3(0.);
 }else if(style==11){
  vec2 q=floor(UV*vec2(40.,30.));
  float t=TIME*(.6+hash(vec2(seed,1.))*.7)+seed*3.;
  c=vec3(.02,.02,.08)+hue(seed*.17)*.12*step(.93,hash(q+floor(vec2(0.,t*6.))*vec2(1.,-1.)));
  vec2 ship=vec2(20.+sin(t*1.3)*12.,25.);
  c=mix(c,hue(seed*.31+.1),step(abs(q.x-ship.x)+abs(q.y-ship.y),2.6));
  for(int k=0;k<5;k++){
   float fk=float(k);
   vec2 e=vec2(fract(hash(vec2(fk,seed))+t*.05*(fk-2.))*40.,fract(t*(.12+.04*fk)+hash(vec2(fk,seed+4.)))*30.);
   c=mix(c,hue(fk*.21+seed*.1),step(max(abs(q.x-e.x),abs(q.y-e.y)),1.6+mod(fk,2.)));
  }
  c+=vec3(1.,.9,.4)*step(abs(q.y-1.5),1.)*step(q.x,12.+mod(floor(t*2.),14.))*step(2.,q.x);
  glow=c*(.85+.15*step(.5,fract(UV.y*60.)));
  c=vec3(0.);
 }else if(style==12){
  vec2 e=min(m,size-m);
  float d=min(e.x,e.y);
  c=mix(c,b.rgb,step(.1,d)*step(d,.2)+step(.3,d)*step(d,.34));
  c*=.92+.12*hash(floor(m*40.));
 }
 vec2 edge=min(m,size-m);
 if(style<=4||style==10)c*=mix(.62,1.,smoothstep(0.,.75,min(edge.x,edge.y)));
 if(wall)c*=mix(.66,1.,smoothstep(0.,.5,m.y))*mix(.74,1.,smoothstep(0.,.7,min(edge.x,size.y-m.y)));
 if(style<=4&&win.y>0.){
  // Sun through the front windows: two skewed patches crossed by the window bars.
  float back=size.y-m.y;
  float x=abs(m.x-size.x*.5+back*.42-.4);
  vec2 q=vec2(x-win.x,back-1.75);
  float inside=(1.-smoothstep(win.y*.5-.06,win.y*.5,abs(q.x)))*(1.-smoothstep(.98,1.06,abs(q.y)));
  inside*=1.-max(line(q.x,.05),line(q.y-.35,.04));
  c+=c*vec3(.72,.5,.2)*inside*day;
 }
 ALBEDO=c;
 EMISSION=glow+c*.05;
 ROUGHNESS=1.;
}

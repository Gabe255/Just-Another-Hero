// Drawn sky: a clean gradient, flat two-tone clouds, a sun or moon you can point at, stars, and print dots at the horizon.
shader_type sky;
uniform vec3 sky_top_color : source_color = vec3(.25,.55,.9);
uniform vec3 sky_horizon_color : source_color = vec3(.7,.86,1.);
uniform vec3 cloud_lit : source_color = vec3(1.);
uniform vec3 cloud_shade : source_color = vec3(.7,.78,.95);
uniform float cover = .5; // 0 clear, 1 overcast
uniform float night = 0.;
uniform float drift = 0.;
float hash(vec2 p){vec3 q=fract(p.xyx*.1031);q+=dot(q,q.yzx+33.33);return fract((q.x+q.y)*q.z);}
float noise(vec2 p){
 vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);
 return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);
}
float puff(vec2 p){return noise(p)*.55+noise(p*2.3+7.)*.3+noise(p*5.1+3.)*.15;}
void sky(){
 float h=EYEDIR.y;
 vec3 col=mix(sky_horizon_color,sky_top_color,smoothstep(0.,.55,pow(max(h,0.),.62)));
 if(h<0.)col=mix(sky_horizon_color,sky_top_color*.5,smoothstep(0.,.5,-h));
 else if(!AT_CUBEMAP_PASS){
  vec2 cell=fract(SKY_COORDS*vec2(260.,90.))-.5;
  col+=(1.-step(.34*(1.-smoothstep(.02,.3,h)),length(cell*vec2(1.,1.))))*.035*(1.-night);
  if(LIGHT0_ENABLED){
   float d=distance(EYEDIR,LIGHT0_DIRECTION);
   vec3 disc=mix(LIGHT0_COLOR*vec3(1.,.97,.86),vec3(.93,.95,1.),night);
   col+=disc*(1.-smoothstep(.0,.55,d))*mix(.16,.07,night);
   col=mix(col,disc,1.-smoothstep(.052,.056,d));
   if(night>.4)col=mix(col,sky_top_color*1.6,(1.-smoothstep(.046,.05,distance(EYEDIR,normalize(LIGHT0_DIRECTION+vec3(.03,.012,.0))))));
  }
  if(night>.05){
   vec2 g=EYEDIR.xz/(h+.35)*34.;
   float star=hash(floor(g));
   col+=step(.965,star)*(1.-smoothstep(.02,.11,length(fract(g)-.5)))*night*smoothstep(.08,.35,h)*vec3(.8,.88,1.);
  }
  vec2 p=EYEDIR.xz/(h+.16)*1.05+vec2(drift,drift*.35);
  float edge=mix(.74,.34,cover);
  float body=puff(p);
  float mask=smoothstep(edge,edge+.02,body)*smoothstep(.015,.1,h);
  float lit=smoothstep(edge+.055,edge+.075,puff(p+vec2(.05,.09)));
  col=mix(col,mix(cloud_lit,cloud_shade,lit*.85),mask*.94);
 }
 COLOR=col;
}

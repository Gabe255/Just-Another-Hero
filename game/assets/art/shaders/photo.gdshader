shader_type canvas_item;
uniform sampler2D screen : hint_screen_texture, filter_linear;
uniform int style=0;
void fragment(){
 vec3 c=texture(screen,SCREEN_UV).rgb;
 float l=dot(c,vec3(.3,.59,.11));
 vec2 cell=fract(mat2(vec2(.7,.7),vec2(-.7,.7))*FRAGCOORD.xy/6.)-.5;
 float dots=step(length(cell),.62*(1.-l));
 if(style==1)c=l<.16?vec3(.05,.06,.1):mix(vec3(.98,.96,.89),vec3(.05,.06,.1),dots*step(l,.62));
 else if(style==2)c=mix(vec3(l),c,.7)*vec3(1.22,.95,.72)+vec3(.09,.02,.05);
 else if(style==3)c=mix(vec3(l),c,.55)*vec3(.62,.8,1.25)+vec3(0.,.02,.07);
 else if(style==4)c=mix(floor(c*5.+.5)/5.*vec3(1.05,1.,.86),vec3(.08,.07,.15),dots*.35);
 COLOR=vec4(c,1.);
}

shader_type spatial;
#include "res://art/coast.gdshaderinc"
varying vec3 world;
float rand2(vec2 a) {
 vec3 f = fract(vec3(a.xyx)*vec3(.1031,.11369,.13787));
 f += dot(f, f.yzx + 19.19);
 return fract((f.x + f.y) * f.z);
}
float noise2(vec2 xy) {
 vec2 g=floor(xy),f=fract(xy);
 f=f*f*(3.-2.*f);
 return mix(mix(rand2(g),rand2(g+vec2(1.,0.)),f.x),mix(rand2(g+vec2(0.,1.)),rand2(g+1.),f.x),f.y);
}
void vertex(){
 world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 VERTEX.y-=.151*(waterline(world.x,TIME)-50.15-coast_offset(world.x));
}
void fragment(){
 vec2 p=world.xz;
 float t=TIME*.35;
 float coast=p.y-waterline(p.x,TIME);
 float chop=noise2(p*vec2(.72,2.4)+vec2(t,-t));
 float ripple=noise2(p*vec2(3.2,5.6)+vec2(t,t));
 float waves=sin(coast*5.+t*4.+noise2(p*.82)*3.);
 float wavelet=chop*.57+ripple*.28+waves*.15;
 float crest=1.-smoothstep(.03,.46,abs(coast+.18*(ripple-.5)));
 float foam=(1.-smoothstep(0.,1.54,coast))*smoothstep(.32,.68,wavelet)+crest*.58;
 foam=clamp(foam,0.,1.);
 vec3 water=mix(vec3(.021,.356,.348),vec3(.008,.066,.148),smoothstep(0.,16.,coast+noise2(p*.4)*3.));
 water=mix(vec3(.12,.39,.33),water,smoothstep(0.,1.25,coast));
 ALBEDO=mix(water*(.83+.23*chop),vec3(.82,.88,.86),foam);
 ROUGHNESS=.24+foam*.47;
 SPECULAR=.34;
 float atten=1.-smoothstep(14.,55.,distance(CAMERA_POSITION_WORLD,world));
 NORMAL_MAP=vec3(.5+atten*.12*(chop-.5),.5+atten*.19*(wavelet-.4),1.);
}

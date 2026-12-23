shader_type spatial;
varying vec3 world;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 vec2 p=world.xz;
 float wave=sin(p.x*3.+cos(p.y*9.+TIME))*cos(p.y*5.+TIME*1.6);
 ALBEDO=mix(vec3(.015,.32,.49),vec3(.11,.76,.73),.52+wave*.18+.24*cos(p.y*.13));
 ROUGHNESS=.25;
 NORMAL_MAP=vec3(.5+wave*.12,.5+.12*sin(p.y*8.+TIME),1.);
}

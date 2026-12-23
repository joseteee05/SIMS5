shader_type spatial;
#include "res://art/coast.gdshaderinc"
uniform sampler2D diffuse : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D detail : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
varying vec3 world;
void vertex(){
 world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 float fall=max(0.,world.z-47.6);
 // Keep the walkable strip level, then lower the terrain into the surf.
 float offset=coast_offset(world.x)*smoothstep(0.,1.4,fall);
 VERTEX.y-=.151*max(0.,fall-offset);
}
void fragment(){
 vec2 uv=vec2(world.x,-world.z)/5.5;
 float wave=world.z-waterline(world.x,TIME);
 float wet=smoothstep(-1.6,-.38,wave);
 vec3 grain=texture(diffuse,uv).rgb;
 float soft=texture(diffuse,uv*.27).r;
 ALBEDO=grain*vec3(1.,.90,.76)*(.87+soft*.33)*(1.-wet*.45);
 ROUGHNESS=mix(.81,.24,wet);
 SPECULAR=.26;
 NORMAL_MAP=texture(detail,uv).rgb;
 NORMAL_MAP_DEPTH=mix(1.,.46,wet);
}

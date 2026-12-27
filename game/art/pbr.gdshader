shader_type spatial;
uniform sampler2D diffuse : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float span=2.;
uniform float reflectivity=0.76;
#include "res://art/snow_layer.gdshaderinc"
varying vec2 tile;
varying vec2 ground;
varying float upward;
void vertex() {
 ground=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
 upward=step(.5,NORMAL.y);
 vec3 scale3=vec3(length(MODEL_MATRIX[0].xyz),length(MODEL_MATRIX[1].xyz),length(MODEL_MATRIX[2].xyz));
 vec3 p=VERTEX*scale3;
 if(abs(NORMAL.y)>0.5) tile=vec2(p.x,p.z*sign(NORMAL.y));
 else if(abs(NORMAL.z)>0.5) tile=vec2(p.x*sign(NORMAL.z),-p.y);
 else tile=vec2(-p.z*sign(NORMAL.x),-p.y);
 tile=tile/span;
}
void fragment(){
 vec3 tex=texture(diffuse,tile).rgb;
 ALBEDO=tex*COLOR.rgb;
 NORMAL_MAP=texture(normal_tex,tile).rgb;
 NORMAL_MAP_DEPTH=1.05;
 ROUGHNESS=reflectivity-tex.g*0.19;
 if(cover>.001 && upward>.5){
  float snow=snow_mask(ground,cover);
  ALBEDO=mix(ALBEDO,texture(powder,ground/7.5).rgb,snow);
  NORMAL_MAP=mix(NORMAL_MAP,texture(powder_normal,ground/7.5).rgb,snow);
  ROUGHNESS=mix(ROUGHNESS,.88,snow);
 }
}

shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform sampler2D wild : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rock : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 forest : source_color = vec3(.23,.41,.19);
uniform vec3 field : source_color = vec3(.6,.68,.28);
uniform float snow_line = 100.0;
varying vec3 point;
varying float slope;
void vertex() {
	point=VERTEX;
	slope=1.0-max(NORMAL.y,0.);
}
void fragment() {
	vec3 grass=texture(wild,point.xz/7.1).rgb;
	vec3 stone=texture(rock,point.xz/11.0).rgb;
	float patch=texture(wild,(point.xz+point.y*1.6)/110.).g;
	float wood=smoothstep(.35,.8,.86*patch+point.y*.023+grass.g*.29);
	vec3 meadow=mix(field,forest,wood)*(.32+grass.g*1.43);
	vec3 base=mix(meadow,stone*.65,smoothstep(.16,.42,slope+grass.r*.17));
	float snow=smoothstep(snow_line,snow_line+4.,point.y-9.*slope+patch*3.);
	ALBEDO=mix(base,vec3(.76,.85,.98)*(.73+.4*grass.r),snow);
	ROUGHNESS=.96;
	SPECULAR=.12;
}

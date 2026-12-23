shader_type spatial;
render_mode cull_disabled, depth_draw_never;
uniform sampler2D hairs : source_color, filter_linear_mipmap_anisotropic;
uniform vec3 tint : source_color;
void fragment() {
	vec4 strand=texture(hairs,UV);
	ALBEDO=mix(strand.rgb,tint,.64);
	ALPHA=.92*strand.a;
	SPECULAR=.08;
	ROUGHNESS=.95;
}

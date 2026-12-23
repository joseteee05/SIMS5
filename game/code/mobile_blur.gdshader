shader_type canvas_item;
uniform sampler2D screen : hint_screen_texture, filter_linear_mipmap;
void fragment() {
	vec3 background = textureLod(screen,SCREEN_UV,3.0).rgb;
	COLOR = vec4(background*vec3(0.90,0.93,0.98),1.);
}

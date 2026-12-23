shader_type spatial;
render_mode diffuse_burley;
uniform sampler2D iris : source_color, filter_linear_mipmap_anisotropic;
instance uniform vec2 gaze;
void fragment() {
	// Each eye has a separate UV island and a clear, independently lit cornea.
	vec2 center = UV.x < .5 ? vec2(.294,.708) : vec2(.708,.294);
	vec2 uv = UV - center;
	vec2 look = (uv - gaze)*.89;
	vec3 pigment=texture(iris,center+look).rgb;
	float lash_shadow=smoothstep(-.145,.05,uv.y);
	float catchlight=1.-smoothstep(.007,.017,length(look-vec2(-.034,-.037)));
	ALBEDO=pigment*mix(.3,.74,lash_shadow);
	ROUGHNESS=.42;
	SPECULAR=.16;
	EMISSION=vec3(.69,.75,.80)*catchlight;
}

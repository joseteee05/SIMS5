uniform float cover : hint_range(0.,1.) = 0.;
uniform sampler2D drift_map : filter_linear_mipmap,repeat_enable;
uniform sampler2D powder : source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D powder_normal : hint_normal,filter_linear_mipmap,repeat_enable;

// A shared world-space pattern avoids seams between adjacent terrain meshes.
float snow_mask(vec2 at, float depth) {
	float wind = texture(drift_map,at*vec2(.068,.095)).r;
	float fine = texture(drift_map,at*.73).r;
	float bank = (wind-.5)*.81+(fine-.5)*.23;
	return smoothstep(.08,.57,depth+bank)*smoothstep(0.,.17,depth);
}

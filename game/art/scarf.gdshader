shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform vec3 wool : source_color;
void fragment(){
	vec2 yarn=UV*vec2(180.,31.);
	float stitch=sin(yarn.x*TAU+1.6*abs(fract(yarn.y)-.5));
	float thread=.5+.5*stitch;
	float rib=(thread-.5)*(1.-smoothstep(.15,.55,fwidth(yarn.x)));
	float band=1.-smoothstep(.04,.081,abs(fract(UV.x*4.+UV.y*.055)-.5));
	vec3 dye=mix(wool,vec3(.68,.57,.45),.48*band);
	ALBEDO=dye*(.9+.20*rib+.14*COLOR.r);
	ROUGHNESS=.88;
	SPECULAR=.21;
	RIM=.18;
	RIM_TINT=.67;
}

uniform sampler2D skin_map : source_color,filter_linear_mipmap_anisotropic;
uniform vec3 tone : source_color;
uniform float blush;
float oval(vec2 uv,vec2 c,vec2 w){
	vec2 p=(uv-c)/w;
	return exp(-dot(p,p));
}
void fragment(){
	// The eyes, mouth and nose use the same atlas on each of the four rigs.
	vec2 p=vec2(UV.x,abs(UV.y-.5168));
	vec3 base=texture(skin_map,UV).rgb;
	vec3 low=textureLod(skin_map,UV,3.).rgb;
	base=mix(base,low,.38);
	float cheeks=oval(p,vec2(.862,.042),vec2(.018,.021));
	float nose=oval(p,vec2(.873,.0),vec2(.007,.009));
	float lips=oval(p,vec2(.899,.0),vec2(.0105,.024));
	float eyelid=oval(p,vec2(.832,.032),vec2(.007,.017));
	float socket=oval(p,vec2(.837,.033),vec2(.011,.021));
	float forehead=oval(p,vec2(.811,.0),vec2(.035,.048));
	float accent=clamp(cheeks+.34*nose,0.,1.);
	vec3 paint=tone*mix(vec3(.72,.52,.408),base,.81);
	paint*=mix(vec3(1.),vec3(1.09,.70,.65),blush*accent);
	paint*=mix(vec3(1.),vec3(1.,.4,.48),blush*lips);
	paint*=mix(vec3(1.),vec3(.49,.31,.31),eyelid*blush);
	paint*=1.-.16*socket;
	paint+=tone*vec3(.043,.029,.022)*(forehead+.42*cheeks);
	// Reduce the direct highlight in the sRGB compatibility pipeline.
	if (OUTPUT_IS_SRGB) {
		paint *= vec3(.91,.888,.875);
	}
	ALBEDO=paint;
	ROUGHNESS=.63-.19*lips-.093*nose-.043*forehead;
	SPECULAR=.19+.055*lips;
#ifdef SKIN_SCATTER
	SSS_STRENGTH=.075;
#endif
	RIM=.067;
	RIM_TINT=.64;
}

shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform sampler2D strands : source_color, filter_linear_mipmap_anisotropic;
uniform vec3 tint : source_color;
uniform float silver=0.;
uniform bool sculpted = false;
void fragment(){
	vec4 tex=texture(strands,UV);
	float u=UV.x+.004*sin(UV.y*26.+UV.x*32.);
	float depth=dot(tex.rgb,vec3(.49,.42,.09));
	float bands=.83+.11*cos(u*101.)+.068*sin(u*212.)+.036*cos(u*737.);
	float shine=pow(max(0.,cos(UV.y*9.+u*1.6-1.6)),9.);
	float scale=.26+2.03*sqrt(depth);
	if(sculpted){
		bands=.81+.12*cos(UV.x*38.)+.072*sin(UV.x*105.);
		shine=pow(max(0.,cos(UV.y*11.+UV.x*.5-2.)),12.);
		scale=(.67+.34*sin(UV.y*PI))*(.89+.11*smoothstep(.02,.275,UV.y));
	}
	// Group silver strands in locks, maintaining the inherited root colour.
	float lock=.5+.24*sin(u*126.+.9*sin(UV.y*5.))+.18*sin(u*511.+UV.y*2.)+.08*sin(u*1528.);
	float grey=smoothstep(lock-.21,lock+.25,silver)*smoothstep(0.,.20,silver);
	vec3 dye=mix(tint,vec3(.374,.378,.397),grey);
	vec3 pigment=dye*bands*(scale+.15*shine);
	ALBEDO=pigment;
	ALPHA=sculpted?1.:tex.a;
	ALPHA_SCISSOR_THRESHOLD=.23;
	SPECULAR=.18;
	ROUGHNESS=.51-.045*shine;
	RIM=.15;
	RIM_TINT=.76;
}

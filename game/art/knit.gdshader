shader_type spatial;
uniform sampler2D fabric : source_color, filter_linear_mipmap_anisotropic;
uniform vec3 dye : source_color;
void fragment(){
	vec3 map=texture(fabric,UV).rgb;
	bool sleeve=UV.y>.5 && UV.x>.715;
	if(UV.y<.436 || sleeve){
		vec2 uv=UV;
		bool front=uv.x>.5 && !sleeve;
		float fold=clamp(.65+.83*map.b,.68,1.26);
		float stitch=.975+.025*sin(uv.y*1030.)*cos(uv.x*900.);
		// Local shirt coordinates are independent of the model's height or pose.
		float along=front?uv.x-.5:uv.x;
		float stripe=abs(fract(along*14.+.18)-.5);
		float bands=1.-smoothstep(.045,.07,stripe);
		float center_panel=1.-smoothstep(.107,.145,length(uv-vec2(.787,.231)));
		fold=mix(fold,.92+.055*cos(uv.y*13.),center_panel);
		vec3 cotton=mix(dye,vec3(.85,.76,.55),bands*.8);
		if(sleeve){ cotton=mix(dye,dye*.68,bands); }
		if(map.r>map.b*1.12 && center_panel<.01) cotton=vec3(.82,.59,.28);
		if(along>.396 && !sleeve && map.g<.10 && map.b<.23) cotton=dye*.46;
		map=cotton*fold*stitch;
	}
	ALBEDO=map;
	SPECULAR=.19;
	ROUGHNESS=.85;
	RIM=.12;
	RIM_TINT=.69;
}

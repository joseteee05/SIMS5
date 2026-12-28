shader_type spatial;
uniform vec4 tint : source_color = vec4(.18,.56,.58,1.);
void fragment() {
	vec2 stitch = UV * vec2(84.,53.);
	float rib = sin(stitch.x*6.28318)*cos(stitch.y*6.28318);
	vec2 dot_uv = fract(UV*vec2(17.,10.))-.5;
	float embroidery = 1.-smoothstep(.085,.14,length(dot_uv));
	ALBEDO = mix(tint.rgb*(1.+.048*rib),vec3(.94,.83,.62),.65*embroidery);
	ROUGHNESS = .91;
	RIM = .12;
	RIM_TINT = .65;
}

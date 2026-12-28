shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
uniform sampler2D pattern : source_color, hint_default_white;
uniform vec3 shade : source_color;
uniform bool fringe = false;
uniform float presence = 1.;
varying float height;
void vertex() {
	height = VERTEX.y;
}
void fragment() {
	vec4 tex = texture(pattern,UV);
	if(fringe && tex.a<.32) discard;
	// Shared coverage keeps the eyes, hair and jaw on a single depth layer.
	float grain=fract(52.982 * fract(dot(floor(FRAGCOORD.xy),vec2(.06711056,.00583715))));
	float coverage=mix(.11,.91,smoothstep(.03,1.31,height));
	if (grain > presence*coverage) discard;
	vec3 n=FRONT_FACING ? NORMAL : -NORMAL;
	float edge=pow(1.-clamp(dot(n,VIEW),0.,1.),2.9);
	float diffuse=.47+.53*max(dot(n,normalize(vec3(.32,.68,.67))),0.);
	vec3 silver=mix(vec3(.019,.12,.19),vec3(.70,1.,.945),edge);
	float lightness=dot(tex.rgb*shade,vec3(.24,.62,.14));
	ALBEDO=silver*.74+diffuse*(.025+lightness)*vec3(.56,1.05,1.12);
}

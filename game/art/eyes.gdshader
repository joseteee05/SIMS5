shader_type spatial;
render_mode diffuse_burley;
uniform sampler2D iris : source_color, filter_linear_mipmap_anisotropic;
uniform vec3 pigment : source_color = vec3(.32,.54,.48);
instance uniform vec2 gaze;
void fragment() {
	vec2 center = UV.x < .5 ? vec2(.294,.708) : vec2(.708,.294);
	vec2 v = (UV - center - gaze)/.126;
	float r = length(v);
	float phi = atan(v.y,v.x);
	float fiber = dot(texture(iris,center+v*.112).rgb,vec3(.44,.45,.11));
	float lines=.91+.094*sin(phi*59.+r*3.)+.057*cos(phi*91.-r*2.);
	vec3 color=mix(vec3(.32,.145,.041),pigment,smoothstep(.35,.68,r));
	color*=lines*(.37+.62*smoothstep(-.55,.76,v.y)+min(.64,2.1*fiber));
	color=mix(color,vec3(.009,.013,.022),smoothstep(.71,.95,r));
	color=mix(vec3(.005,.007,.012),color,smoothstep(.46,.56,r));
	float sclera=smoothstep(.95,1.035,r);
	color=mix(color,vec3(.69,.665,.61),sclera);
	float shade=smoothstep(-.67,.42,v.y);
	float catchlight=1.-smoothstep(.088,.185,length(v-vec2(-.29,-.29)));
	catchlight+=.62*(1.-smoothstep(.052,.108,length(v-vec2(.34,.32))));
	ALBEDO=color*mix(.36,.79,shade);
	ROUGHNESS=.42;
	SPECULAR=.13;
	EMISSION=vec3(1.34,1.45,1.6)*catchlight + color*(.024+.043*shade);
}

shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform float axle=1.48;
uniform float half_length=2.37;

void fragment(){
	vec2 p=abs(UV-.5)*vec2(6.4,3.8);
	vec2 edge=max(p-vec2(half_length-.54,.56),vec2(0.));
	float soft=1.-smoothstep(.0,.97,length(edge));
	vec2 wheel=(p-vec2(axle,.85))*vec2(.78,1.3);
	float contact=1.-smoothstep(.08,.38,length(wheel));
	ALBEDO=vec3(.012,.009,.012);
	ALPHA=.76*soft+.27*contact;
}

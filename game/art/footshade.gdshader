shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
instance uniform vec4 ankles=vec4(.13,.05,-.13,.05);
instance uniform vec2 pressure=vec2(1.);
float patch(vec2 v){
	return exp(-dot(v,v));
}
void fragment(){
	vec2 point=(UV-.5)*vec2(1.42,1.52);
	vec2 spread=vec2(11.9,6.1);
	float shade=pressure.x*patch((point-ankles.xy)*spread)+pressure.y*patch((point-ankles.zw)*spread);
	ALBEDO=vec3(.014,.019,.035);
	ALPHA=.27*patch(point*vec2(3.1,3.8))+.44*shade;
}

shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_add, shadows_disabled;
uniform vec3 tint : source_color=vec3(1.,.72,.38);
uniform float intensity=0.;
void vertex(){
	vec4 view=VIEW_MATRIX*vec4(MODEL_MATRIX[3].xyz,1.);
	view.xy+=VERTEX.xy;
	view.z+=.20;
	POSITION=PROJECTION_MATRIX*view;
}
void fragment(){
	vec2 p=UV*2.-1.;
	float d=length(p);
	float halo=.45*exp(-d*4.8)+.53*exp(-d*13.);
	float streak=.094*exp(-abs(p.y)*75.)*(1.-smoothstep(.0,.82,abs(p.x)));
	ALBEDO=tint;
	ALPHA=(halo+streak)*intensity*(1.-smoothstep(.73,1.,d));
}

shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform bool flake=false;
uniform vec3 room=vec3(999.,0.,999.);
varying float strength;
void vertex(){
	vec3 p=MODEL_MATRIX[3].xyz;
	vec3 right=INV_VIEW_MATRIX[0].xyz;
	vec3 up=flake?INV_VIEW_MATRIX[1].xyz:vec3(.17,1.,.04);
	POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(p+right*VERTEX.x+up*VERTEX.y,1.);
	vec2 footprint=abs(p.xz-room.xz);
	float outside=1.-step(footprint.x,4.35)*step(footprint.y,4.45);
	strength=outside*smoothstep(.15,.43,p.y)*(1.-smoothstep(8.,13.,p.y))*smoothstep(.48,2.,distance(CAMERA_POSITION_WORLD,p));
}
void fragment(){
	float a=1.-smoothstep(.0,.51,length(UV-vec2(.5)));
	ALBEDO=flake?vec3(.83,.91,1.):vec3(.61,.8,.93);
	ALPHA=strength*a*(flake?.96:.63);
}

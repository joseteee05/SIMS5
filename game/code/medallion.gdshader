shader_type canvas_item;

void fragment() {
	float r = 2.0 * length(UV - 0.5);
	float edge = fwidth(r);
	vec4 face = texture(TEXTURE, UV);
	vec3 sky = mix(vec3(0.13,0.36,0.43),vec3(0.99,0.83,0.54),clamp(0.9*UV.y + UV.x*0.3,0.,1.));
	vec3 rim = mix(vec3(0.97,1.,1.), vec3(0.20,1.,0.64), UV.y);
	vec3 core = mix(sky, face.rgb, face.a);
	COLOR = vec4(mix(core, rim, smoothstep(0.94-edge,0.94+edge,r)),1.0-smoothstep(1.-edge,1.,r));
}

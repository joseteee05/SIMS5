shader_type spatial;
uniform float lamps=0.;
uniform bool rear=false;
varying float plate;
void vertex(){
	plate=step(abs(VERTEX.z),.27);
}
void fragment(){
	vec3 tint=rear?vec3(.79,.014,.003):vec3(.75,.85,1.);
	float active=lamps*(1.-plate);
	ALBEDO=mix(tint,vec3(.82,.83,.76),plate);
	EMISSION=active*tint*(rear?2.45:3.26);
	ROUGHNESS=.21;
	METALLIC=.37;
}

shader_type spatial;

uniform sampler2D street : filter_linear_mipmap,repeat_enable;
uniform vec3 paint : source_color=vec3(.94,.63,.1);
uniform bool glazing=false;
uniform float lamps=0.;
varying vec3 world;

void vertex(){
	world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}

void fragment(){
	vec3 n=normalize(mat3(INV_VIEW_MATRIX)*NORMAL);
	vec3 ray=normalize(world-CAMERA_POSITION_WORLD);
	vec3 reflection=reflect(ray,n);
	float incidence=clamp(dot(n,-ray),0.,1.);
	float grazing=pow(1.-incidence,4.);
	vec2 uv=vec2(atan(reflection.x,reflection.z)/TAU+.39,acos(clamp(reflection.y,-1.,1.))/PI);
	vec3 panorama=textureLod(street,uv,glazing?.55:1.75).rgb;
	panorama=panorama/(panorama+.74);
	vec3 tint=mix(vec3(.83,.94,1.),vec3(.33,.40,.65),lamps);
	vec3 city=panorama*tint;
	float dusk=lamps*(1.-smoothstep(-.13,.42,reflection.y));
	city+=vec3(.88,.54,.24)*dusk*smoothstep(.55,.93,panorama.r);
	if(glazing){
		ALBEDO=vec3(.011,.026,.041);
		EMISSION=city*(.32+.41*grazing);
		METALLIC=.19;
		ROUGHNESS=.12;
		SPECULAR=.51;
	}else{
		ALBEDO=paint*(.93-.29*grazing);
		EMISSION=city*(.061+.22*grazing)+paint*vec3(.015,.021,.036);
		METALLIC=.32;
		ROUGHNESS=.24;
		SPECULAR=.5;
		CLEARCOAT=.71;
		CLEARCOAT_ROUGHNESS=.22;
	}
}

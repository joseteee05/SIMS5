shader_type spatial;
uniform sampler2D exterior : filter_linear_mipmap,repeat_enable;
uniform float lamps=0.;
varying vec3 world;
varying vec2 pane;
varying vec3 across;
varying float shop;
void vertex(){
	world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	pane=VERTEX.xy;
	across=normalize(MODEL_MATRIX[0].xyz);
	shop=step(2.1,length(MODEL_MATRIX[0].xyz));
}
float block(vec2 p,vec2 c,vec2 size){
	vec2 delta=abs(p-c)-size;
	return 1.-smoothstep(-.003,.003,max(delta.x,delta.y));
}
void fragment(){
	vec3 ray=normalize(world-CAMERA_POSITION_WORLD);
	vec3 outward=mat3(INV_VIEW_MATRIX)*NORMAL;
	vec3 refl=reflect(ray,outward);
	vec2 p=vec2(atan(refl.x,refl.z)/TAU+.35,acos(clamp(refl.y,-1.,1.))/PI);
	vec3 outside=textureLod(exterior,p,.25).rgb;
	outside=outside/(outside+.91);
	float facing=abs(dot(ray,outward));
	vec2 offset=vec2(dot(ray,across),ray.y)/max(.29,facing);
	vec2 rear=pane+offset*.32;
	float stripe=smoothstep(.22,.235,abs(pane.x))*(.32+.19*cos(123.*pane.x));
	vec3 inside=mix(vec3(.015,.011,.007),vec3(.29,.215,.136),stripe);
	if(shop>.5){
		// Interior layers give the storefronts parallax from the street.
		vec2 unit=vec2(fract(rear.x*3.+.5)-.5,rear.y);
		float lightpool=exp(-dot(unit*vec2(3.1,5.),unit*vec2(3.1,5.)));
		inside=vec3(.041,.032,.029)+vec3(.29,.138,.049)*lightpool;
		float shelf=fract(rear.y*5.+.14);
		float bottles=step(.24,shelf)*step(shelf,.73)*step(.26,fract(rear.x*29.));
		inside=mix(inside,vec3(.092,.077,.045),bottles*.45);
		inside*=.55+.45*smoothstep(.12,.19,shelf);
		inside+=vec3(.18,.086,.029)*block(vec2(0.,shelf),vec2(0.,.20),vec2(1.,.017));
		vec2 front=pane+offset*.095;
		vec2 lamp=vec2(fract(front.x*3.+.5)-.5,front.y-.138);
		inside*=1.-.86*block(lamp,vec2(0.,.265),vec2(.007,.231));
		inside+=vec3(2.1,1.15,.36)*exp(-length(lamp*vec2(7.,19.))*2.3);
		inside=mix(inside,vec3(.093,.054,.03),block(lamp,vec2(0.,.04),vec2(.124-.99*lamp.y,.034)));
		inside+=vec3(2.35,1.36,.52)*(1.-smoothstep(.047,.06,length(lamp*vec2(.66,1.82))));
		inside=mix(inside,vec3(.084,.043,.026),1.-smoothstep(-.24,-.23,front.y));
		inside+=vec3(.33,.16,.039)*block(front,vec2(0.,-.255),vec2(1.,.008));
	}
	float f=.15+.48*pow(1.-facing,3.);
	float occupied=step(.24,fract(sin(dot(floor(world.xz*.4),vec2(37.32,58.4)))*99.5));
	if(shop<.5) inside+=vec3(.69,.31,.095)*occupied*lamps*(.72+stripe)*(.58+.42*rear.y);
	EMISSION=inside*(.79+lamps*shop*.54)+f*outside*vec3(.64,.8,1.)*(1.-.88*lamps);
	ALBEDO=vec3(.008,.015,.022);
	ROUGHNESS=.21;
	SPECULAR=.12;
}

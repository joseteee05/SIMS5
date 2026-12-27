shader_type sky;
uniform sampler2D cirrus : filter_linear_mipmap,repeat_enable;
uniform sampler2D field : filter_linear_mipmap,repeat_enable;
uniform vec3 solar=vec3(.6,.5,.5);
uniform float daylight=1.;
uniform float cloudiness=.1;
uniform float mist=0.;
uniform float drift=0.;
uniform float phase=0.;

float random(vec2 p){
	vec3 q=fract(p.xyx*vec3(.1031,.103,.0973));
	q+=dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
void sky(){
	vec3 ray=EYEDIR;
	float h=max(ray.y,0.);
	float edge=pow(1.-h,3.);
	float toward=clamp(dot(ray,solar),0.,1.);
	float sunset=exp(-abs(solar.y)*6.5)*(1.-cloudiness*.89);
	vec3 night=mix(vec3(.004,.009,.038),vec3(.048,.088,.16),edge);
	vec3 zenith=mix(vec3(.055,.218,.545),vec3(.77,.94,1.14),edge);
	vec3 blue=mix(night,zenith,daylight);
	vec3 peach=mix(vec3(.15,.077,.27),vec3(1.7,.485,.14),edge);
	blue=mix(blue,peach,sunset*(.51+.48*toward));
	// Project two cloud decks at different heights. The upper one keeps the HDR's fine edges.
	vec2 high=vec2(fract(SKY_COORDS.x+drift*.18),SKY_COORDS.y);
	vec3 veil=min(textureLod(cirrus,high,0.).rgb,vec3(2.));
	blue=mix(blue,veil,.77*daylight*(1.-cloudiness)*(1.-sunset));
	vec2 uv=ray.xz/(max(.0,ray.y)+.11)*.082+vec2(drift,.27*drift);
	float field0=textureLod(field,uv,0.).r;
	float field1=textureLod(field,uv*2.9+vec2(.31,drift*.5),0.).r;
	float w=.79*field0+.21*field1;
	float ridge=.73-.43*cloudiness;
	float over=smoothstep(ridge-.07,ridge+.14,w)*smoothstep(.0,.08,h);
	float glow=exp(-length(ray-solar)*4.8);
	vec3 light=vec3(1.,.51,.203)*sunset+vec3(1.,.89,.71)*daylight;
	blue+=light*(glow*.92+pow(toward,360.)*.54+8.*smoothstep(.99991,.99997,toward));
	vec3 gray=mix(vec3(.028,.046,.09),vec3(.29,.375,.51),daylight);
	blue=mix(blue,gray,cloudiness*cloudiness*.8);
	vec3 cloud=mix(vec3(.026,.036,.073),vec3(1.,1.02,1.04),daylight);
	float thickness=smoothstep(ridge,.83,w);
	cloud*=mix(.98,.49,thickness)*mix(1.,.49,cloudiness);
	cloud+=light*(.28+glow*1.6)*(1.-thickness)*(1.-cloudiness);
	cloud=mix(blue,cloud,.91*smoothstep(.0,.16,h));
	if (!AT_CUBEMAP_PASS && daylight<.56 && h>.005){
		vec2 stars=ray.xz/(ray.y+.56)*425.;
		float pinpoint=random(floor(stars));
		float a=1.-smoothstep(.03,.34,length(fract(stars)-.5));
		float fade=(1.-smoothstep(.0,.56,daylight))*smoothstep(.01,.17,h);
		blue+=vec3(.9,.95,1.)*a*step(.996,pinpoint)*fade;
		vec3 moon=normalize(vec3(cos(phase),.62,sin(phase)));
		float radius=length(ray-moon);
		float sea=textureLod(field,ray.xy*12.,0.).r;
		float face=1.-smoothstep(.022,.0238,radius);
		blue+=vec3(.78,.89,1.)*fade*(.175*exp(-radius*9.)+face*(.82+sea*1.3));
	}
	vec3 colour=mix(blue,cloud,over);
	colour=mix(colour,mix(gray,vec3(.63,.69,.76),daylight),mist*.89);
	COLOR=colour;
}

shader_type spatial;
uniform float contact : hint_range(0.,1.) = 1.;
uniform float child_scale = .91;
varying vec3 here;
void vertex(){
	here=VERTEX;
}
void fragment(){
	vec2 loc=here.xz;
	vec2 tile=fract((loc+.5)*vec2(14.,14.))-.5;
	float thread=sin(loc.x*1794.)*cos(loc.y*1660.);
	float tuft=1.-smoothstep(.0,.09,length(tile));
	vec2 local=(loc+vec2(.03,0.))/child_scale;
	vec2 head=(local+vec2(.178,0.))*vec2(9.7,10.);
	vec2 body=(local-vec2(.016,0.))*vec2(5.2,9.);
	vec2 feet=(local-vec2(.26,0.))*vec2(10.,7.6);
	float shadow=exp(-dot(head,head))+.84*exp(-dot(body,body))+.51*exp(-dot(feet,feet));
	float seam=1.-smoothstep(.0,.004,abs(max(abs(loc.x)-.383,abs(loc.y)-.177)));
	vec3 linen=mix(vec3(.94,.80,.62),vec3(.31,.56,.52),.54*seam+.22*tuft);
	ALBEDO=linen*(1.+.035*thread)*(1.-.56*min(1.2,shadow)*contact);
	ROUGHNESS=.88;
}

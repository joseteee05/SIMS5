uniform sampler2D skin_map : source_color,filter_linear_mipmap_anisotropic;
uniform vec3 tone : source_color;
uniform float blush;
uniform float maturity=0.;
uniform float youth=0.;
uniform float infancy=0.;
uniform vec4 down_color : source_color = vec4(0.);
uniform float freckles = 0.0;
float dots(vec2 coord) {
	vec2 cell=floor(coord);
	vec3 seed=fract(vec3(cell.xyx)*vec3(.1031,.103,.0973));
	seed+=dot(seed,seed.yzx+33.33);
	vec3 rnd=fract((seed.xxy+seed.yzz)*seed.zyx);
	vec2 d=fract(coord)-(.19+.62*rnd.xy);
	float edge=max(.013,min(.3,fwidth(coord.x)+fwidth(coord.y))*.48);
	float radius=.079+.117*rnd.z;
	return smoothstep(.43,.88,rnd.z)*(1.-smoothstep(radius-edge,radius+edge,length(d)));
}
float oval(vec2 uv,vec2 c,vec2 w){
	vec2 p=(uv-c)/w;
	return exp(-dot(p,p));
}
void fragment(){
	// The eyes, mouth and nose use the same atlas on each of the four rigs.
	vec2 p=vec2(UV.x,abs(UV.y-.5168));
	vec3 base=texture(skin_map,UV).rgb;
	vec3 low=textureLod(skin_map,UV,3.).rgb;
	base=mix(base,low,.38);
	float cheeks=oval(p,vec2(.862,.042),vec2(.018,.021));
	float nose=oval(p,vec2(.873,.0),vec2(.007,.009));
	float lips=oval(p,vec2(.899,.0),vec2(.0105,.024));
	float eyelid=oval(p,vec2(.832,.032),vec2(.007,.017));
	float socket=oval(p,vec2(.837,.033),vec2(.011,.021));
	float forehead=oval(p,vec2(.811,.0),vec2(.035,.048));
	float accent=clamp(cheeks+.34*nose,0.,1.);
	vec3 paint=tone*mix(vec3(.72,.52,.408),base,.81);
	paint*=mix(vec3(1.),vec3(1.09,.70,.65),blush*accent);
	paint*=mix(vec3(1.),vec3(1.,.4,.48),blush*lips);
	paint*=mix(vec3(1.),vec3(.49,.31,.31),eyelid*blush);
	paint*=1.-(.16+.13*maturity)*socket;
	paint*=mix(vec3(1.),vec3(1.11,.94,.88),youth*cheeks);
	// Subtle contrast along the eyelid, the nasolabial fold and forehead.
	float eye_line=oval(p,vec2(.846,.034),vec2(.0028,.015));
	float fold=p.y-.013-1.11*(p.x-.872);
	float smile_line=exp(-pow(abs(fold)*423.,2.))*oval(p,vec2(.887,.029),vec2(.011,.013));
	float crease=pow(max(0.,cos(p.x*995.+2.24*cos(p.y*40.))),6.)*oval(p,vec2(.803,.0),vec2(.011,.035));
	float near_face=1.-smoothstep(.00052,.0031,length(fwidth(UV)));
	paint*=1.-maturity*near_face*(.24*eye_line+.22*smile_line+.09*crease);
	paint*=1.-maturity*.16*oval(p,vec2(.851,.034),vec2(.009,.029));
	// Model UVs hold the pattern still during expressions and head turns.
	float freckles_zone=oval(p,vec2(.858,.037),vec2(.014,.028))+.64*oval(p,vec2(.859,.0),vec2(.008,.025));
	float detail=1.-smoothstep(.0007,.003,length(fwidth(UV)));
	float marks=(dots(UV*317.)+.68*dots(UV*193.+.33))*freckles_zone;
	paint*=1.-vec3(.49,.65,.79)*clamp(marks*freckles*detail,0.,1.);
	paint+=tone*vec3(.043,.029,.022)*(forehead+.42*cheeks);
	// Keep the infant skin tone from the family, with less contrast around
	// the eyelids and lips than the adult albedo map.
	if (infancy>0.) {
		vec3 soft=tone*mix(vec3(.64,.46,.36),low,.52);
		soft*=mix(vec3(1.),vec3(1.05,.86,.83),accent);
		soft*=mix(vec3(1.),vec3(.94,.74,.72),lips);
		paint=mix(paint,soft,.69*infancy);
		if (down_color.a>0.) {
			float weave=UV.y*3450.+32.*sin(UV.x*31.+UV.y*6.);
			float fade=1.-smoothstep(.2,2.,fwidth(weave));
			float fuzz=.56+fade*(.14*sin(weave)+.08*cos(weave*2.7));
			paint=mix(paint,down_color.rgb,clamp(fuzz*COLOR.r,0.,1.));
		}
	}
	// Reduce the direct highlight in the sRGB compatibility pipeline.
	if (OUTPUT_IS_SRGB) {
		paint *= vec3(.91,.888,.875);
	}
	ALBEDO=paint;
	ROUGHNESS=.63+.046*maturity-.027*youth-.19*lips-.093*nose-.043*forehead;
	SPECULAR=(.19+.055*lips)*(1.-.52*infancy);
#ifdef SKIN_SCATTER
	SSS_STRENGTH=.075;
#endif
	RIM=.067;
	RIM_TINT=.64;
}

shader_type spatial;
render_mode diffuse_burley;
uniform vec3 base : source_color;
uniform bool feline=false;
uniform bool canine=false;
uniform int region=0;
varying vec3 p;
void vertex(){
	p=VERTEX;
}
float noise2(vec2 xy){
	vec2 i=floor(xy);
	vec2 uv=fract(xy);
	uv=uv*uv*(3.0-2.0*uv);
	vec4 s=dot(i,vec2(107.53,39.17))+vec4(0.,107.53,39.17,146.70);
	vec4 r=fract(sin(s)*4375.58);
	return mix(mix(r.x,r.y,uv.x),mix(r.z,r.w,uv.x),uv.y);
}
void fragment(){
	vec2 axis=vec2(p.x+.41*p.z,p.y+.5*p.z);
	if(region==1){axis=vec2(p.z,p.y+.52*p.x);}
	float fuzz=noise2(axis*vec2(410.,73.))-.5;
	float fiber=noise2(axis*vec2(975.,162.)+fuzz)-.5;
	float strand=fuzz*.23+fiber*.155;
	vec3 v=p+.011*strand;
	vec3 cream=OUTPUT_IS_SRGB?vec3(.846,.777,.674):vec3(.76,.664,.54);
	float mask=0.;
	float shade=1.;
	if (region==1){
		// Darken the spine and draw a lighter belly and chest.
		shade=.71+.27*smoothstep(.22,.37,v.y)-.23*smoothstep(.38,.47,v.y);
		mask=1.-smoothstep(.163,.19,v.y-.12*v.z);
		if(feline){
			float stripe=sin(88.*v.z+sin(28.*v.y)*.71+v.y*6.);
			shade*=1.-.37*smoothstep(.51,.91,stripe)*smoothstep(.23,.36,v.y);
		}
	}else if(region==2){
		// Muzzle, eye sockets and blaze. The pattern stays fixed while the head turns.
		float x=abs(v.x);
		float y=v.y;
		float brow=length((vec2(x,y)-vec2(.061,.014))*vec2(.79,1.));
		shade=1.-.54*(1.-smoothstep(.015,.043,brow))*smoothstep(.035,.106,v.z);
		mask=(1.-smoothstep(-.037,-.023,y+.48*x))*smoothstep(-.038,.106,v.z);
		if(canine){
			float width=.007+.012*smoothstep(.035,.09,y)+.036*(1.-smoothstep(-.024,.027,y));
			mask=max(mask,(1.-smoothstep(width,width+.007,x))*smoothstep(.045,.093,v.z));
		}
		if(feline){
			float tabby=sin(158.*x-34.*y+sin(63.*y)*.39);
			shade*=1.-.39*smoothstep(.06,.099,y)*smoothstep(.32,.89,tabby);
		}
	}else if(region==3){
		shade=.78-.16*smoothstep(-.18,-.036,v.y);
		mask=1.-smoothstep(-.235,-.215,v.y+v.z*.24);
	}else if(region==4){
		shade=.51+.22*smoothstep(-.08,.055,v.y);
	}else if(region==5){
		mask=smoothstep(feline?.39:.21,feline?.425:.237,v.y);
		if(feline){shade*=.74+.23*sin(63.*v.y);}
	}
	ALBEDO=mix(base*shade,cream,mask)*(1.+strand);
	ROUGHNESS=.88;
	SPECULAR=.12;
	RIM=.168;
	RIM_TINT=.69;
}

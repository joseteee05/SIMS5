shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

// Small woven suns and a double seam follow the curved cloth, including the hem.
void fragment() {
	vec2 st=UV/vec2(2.2,2.3);
	vec2 repeat=st*vec2(11.,6.);
	repeat.x+=mod(floor(repeat.y),2.)*.5;
	vec2 p=fract(repeat)-.5;
	float disk=length(p);
	float star=abs(p.x*p.y)*15.+dot(p,p)*.55;
	float aa=max(.005,fwidth(disk));
	float motif=1.-smoothstep(.085-aa,.085+aa,star);
	float seed=1.-smoothstep(.058-aa,.058+aa,disk);
	float edge=smoothstep(.094,.108,st.y);
	float line=1.-smoothstep(.002,.006,abs(st.y-.076));
	float stitch=line*step(.38,fract(89.*st.x));
	float seam=1.-smoothstep(.006,.011,abs(st.y-.122));
	vec3 flax=vec3(.95,.84,.67);
	vec3 moss=vec3(.089,.322,.316);
	vec3 cloth=mix(flax,moss,edge);
	cloth=mix(cloth,flax,(.52*motif+.21*seed)*smoothstep(.15,.21,st.y));
	cloth=mix(cloth,vec3(.91,.53,.17),stitch+seam*.77);
	float thread=sin(st.x*1358.)*cos(st.y*713.);
	ALBEDO=cloth*(1.+.054*thread);
	ROUGHNESS=.93;
	SPECULAR=.13;
}

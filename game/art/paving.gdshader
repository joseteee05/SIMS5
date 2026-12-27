shader_type spatial;
uniform sampler2D diffuse : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D field : filter_linear_mipmap,repeat_enable;
uniform sampler2D reflection : filter_linear,repeat_disable;
uniform float span=2.;
uniform float reflectivity=.8;
uniform float wetness=0.;
uniform float rain=0.;
#include "res://art/snow_layer.gdshaderinc"
uniform bool road=false;
uniform bool planar=false;
varying vec3 world;
varying vec2 tile;
varying float top;
void vertex(){
	vec3 scale3=vec3(length(MODEL_MATRIX[0].xyz),length(MODEL_MATRIX[1].xyz),length(MODEL_MATRIX[2].xyz));
	vec3 p=VERTEX*scale3;
	top=step(.5,NORMAL.y);
	tile=(abs(NORMAL.y)>.5?vec2(p.x,p.z*sign(NORMAL.y)):(abs(NORMAL.z)>.5?vec2(p.x*sign(NORMAL.z),-p.y):vec2(-p.z*sign(NORMAL.x),-p.y)))/span;
	world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
	vec3 tex=texture(diffuse,tile).rgb;
	vec3 detail=texture(normal_tex,tile).rgb;
	ALBEDO=tex*COLOR.rgb;
	EMISSION=vec3(0.);
	NORMAL_MAP=detail;
	NORMAL_MAP_DEPTH=1.05;
	ROUGHNESS=reflectivity-tex.g*.19;
	if(wetness>.002 && top>.5){
		vec2 uv=world.xz*.085;
		float hollow=texture(field,uv).r*.74+texture(field,uv*4.).r*.26;
		float level=.76-.35*wetness;
		float puddle=smoothstep(level-.085,level+.072,hollow+.045*tex.g);
		float wet=wetness*(.35+.65*puddle);
		float fresnel=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),3.);
		float close=1.-smoothstep(8.,42.,distance(world,CAMERA_POSITION_WORLD));
		vec2 waves=texture(field,uv*2.75+TIME*.019).rg-.5;
		waves.y=texture(field,uv*5.7-TIME*.023).r-.5;
		vec2 cell=world.xz*1.72;
		vec2 centre=texture(field,floor(cell)*.3).rr;
		float t=fract(TIME*1.62+centre.x*47.);
		vec2 radial=fract(cell)-centre;
		float d=length(radial);
		float ring=sin(86.*(d-t*.33))*exp(-33.*abs(d-t*.33))*rain*close*(1.-t);
		waves+=ring*radial*1.8;
		NORMAL_MAP.xy+=waves*.085;
		NORMAL_MAP_DEPTH=mix(1.,.19,puddle);
		ALBEDO*=1.-wet*.56;
		ROUGHNESS=mix(.53,.095,wet);
		SPECULAR=.56;
		if(planar){
			vec2 coord=vec2(SCREEN_UV.x,1.-SCREEN_UV.y);
			coord+=waves*vec2(.012,.036)*close+(detail.xy-.5)*vec2(.056,.10)*(1.14-puddle);
			vec3 reflected=texture(reflection,clamp(coord,.001,.999)).rgb;
			EMISSION=reflected*wet*(.13+.59*fresnel)*(.22+.78*close);
			ALBEDO*=1.-.56*fresnel*wet;
		}
	}
	if(cover>.001 && top>.5){
		float depth=cover;
		if(road){
			// Horizontal lanes are centred 1.35 m either side of each street.
			float row=abs(mod(world.z+9.,18.)-9.);
			float axis=abs(mod(world.x,18.)-9.);
			float stripe=min(abs(row-1.35),abs(axis-1.35));
			float track=abs(stripe-.76);
			float cleared=1.-smoothstep(.085,.245,track);
			float shoulder=smoothstep(1.95,2.52,min(row,axis));
			depth*=mix(.67,1.,shoulder)*(1.-cleared*.92);
		}
		float snow=snow_mask(world.xz,depth);
		ALBEDO=mix(ALBEDO,texture(powder,world.xz/7.5).rgb,snow);
		NORMAL_MAP=mix(NORMAL_MAP,texture(powder_normal,world.xz/7.5).rgb,snow);
		NORMAL_MAP_DEPTH=mix(NORMAL_MAP_DEPTH,1.,snow);
		ROUGHNESS=mix(ROUGHNESS,.88,snow);
		EMISSION*=1.-snow;
	}
}

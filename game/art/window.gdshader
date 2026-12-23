shader_type spatial;
uniform sampler2D exterior : filter_linear_mipmap,repeat_enable;
varying vec3 world;
varying vec2 pane;
void vertex(){
 world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 pane=VERTEX.xy;
}
void fragment(){
 vec3 ray=normalize(world-CAMERA_POSITION_WORLD);
 vec3 outward=mat3(INV_VIEW_MATRIX)*NORMAL;
 vec3 refl=reflect(ray,outward);
 vec2 p=vec2(atan(refl.x,refl.z)/TAU+.35,acos(clamp(refl.y,-1.,1.))/PI);
 vec3 outside=textureLod(exterior,p,1.1).rgb;
 outside=outside/(outside+.7);
 float facing=abs(dot(ray,outward));
 float stripe=smoothstep(.22,.235,abs(pane.x))*(.32+.19*cos(123.*pane.x));
 vec3 curtain=mix(vec3(.015,.011,.007),vec3(.29,.215,.136),stripe);
 vec3 inside=curtain+vec3(.024,.012,.002)*cos(10.*pane.y);
 float f=.26+.55*pow(1.-facing,3.);
 EMISSION=inside+.72*f*outside*vec3(.79,.88,1.0);
 ALBEDO=vec3(.008,.015,.022);
 ROUGHNESS=.15;
 SPECULAR=.15;
}

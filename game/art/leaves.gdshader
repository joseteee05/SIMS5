shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform sampler2D leaf : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D detail : hint_normal, filter_linear_mipmap;
uniform sampler2D rough : filter_linear_mipmap;

uniform float wind=1.;
uniform float autumn=0.;
uniform float frost=0.;
varying float hue;
void vertex() {
 vec3 pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 float t=TIME*(1.32+.36*wind);
 hue=.5+.5*sin(dot(pos.xz,vec2(.73,.42))+pos.y*.91);
 float sway=sin(dot(pos.xz,vec2(.56,.23))+t);
 float flutter=sin(dot(pos,vec3(3.1,2.4,.51))+2.7*t);
 float gust=.57+.43*sin(t*.4+.13*pos.z);
 float bend=wind*(.028*sway+.009*flutter)*gust*smoothstep(.22,2.2,VERTEX.y);
 // Apply displacement in world space so nearby trees share a wind direction.
 VERTEX+=inverse(mat3(MODEL_MATRIX))*vec3(bend,.25*bend,.38*bend);
}
void fragment() {
 vec4 base=texture(leaf,UV);
 vec3 canopy=mix(base.rgb,vec3(2.4,.59,.19)*base.g,autumn*(.52+.46*hue));
 canopy=mix(canopy,vec3(.75,.82,.86),frost*smoothstep(.35,.91,hue)*.84);
 ALBEDO=canopy;
 ALPHA=base.a;
 ALPHA_SCISSOR_THRESHOLD=.42;
 ROUGHNESS=clamp(texture(rough,UV).g,.42,1.);
 SPECULAR=.24;
 NORMAL_MAP=texture(detail,UV).rgb;
 NORMAL_MAP_DEPTH=.7;
 BACKLIGHT=canopy*.28;
}

shader_type spatial;
// An urban panorama under the screen-space reflections. The lightweight distant
// buildings use the same material as the towers in the walkable district.
uniform sampler2D city_map : filter_linear_mipmap,repeat_enable;
uniform float lamps = 0.0;
varying vec3 world;
varying vec2 panes;
varying float tower;

float hash(vec2 p) {
 vec3 h=fract(p.xyx*vec3(.1031,.103,.0973));
 h+=dot(h,h.yzx+33.33);
 return fract((h.x+h.y)*h.z);
}

void vertex(){
 world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 tower=hash(floor(MODEL_MATRIX[3].xz*2.));
 vec3 extent=vec3(length(MODEL_MATRIX[0].xyz),length(MODEL_MATRIX[1].xyz),length(MODEL_MATRIX[2].xyz));
 vec3 local=VERTEX*extent;
 float across=abs(NORMAL.z)>.5?local.x:local.z;
 panes=vec2(across/(.91+.48*tower),world.y/3.06)+vec2(.5,-.05);
}
void fragment(){
 vec2 uv=fract(panes);
 vec2 id=floor(panes);
 float variation=hash(id+tower);
 vec3 ray=normalize(world-CAMERA_POSITION_WORLD);
 vec3 outward=mat3(INV_VIEW_MATRIX)*NORMAL;
 vec3 refl=reflect(ray,normalize(outward+vec3(.013*uv.x,.012*uv.y,.008*variation)));
 vec2 sphere=vec2(atan(refl.x,refl.z)/TAU+.15,acos(clamp(refl.y,-1.,1.))/PI);
 vec3 exterior=textureLod(city_map,sphere,.6).rgb;
 exterior=exterior/(exterior+.65);
 float fresnel=pow(1.-abs(dot(outward,ray)),3.);
 vec2 edge=min(uv,1.-uv);
 vec2 aa=max(fwidth(panes)*.72,vec2(.001));
 vec2 pane=smoothstep(vec2(.027,.047)-aa,vec2(.027,.047)+aa,edge);
 float glass=pane.x*pane.y;
 float shade=step(variation,.25)*smoothstep(variation*3.+.15,variation*3.+.17,uv.y);
 vec3 tint=mix(vec3(.58,.79,.92),vec3(.98,.87,.71),tower);
 vec3 city=exterior*tint*(.53+.25*variation+.26*fresnel)*(1.-.94*lamps);
 float back=clamp(uv.y-.18*ray.y,0.,1.);
 float blinds=mix(.93,.52+.24*sin(uv.y*82.),step(.82,variation));
 float desk=step(.16+.075*step(.5,uv.x),back);
 float light=desk*(.27+.54*back)*blinds;
 light+=.8*(1.-smoothstep(0.,.04,abs(back-.82)))*step(abs(uv.x-.5),.33);
 vec3 warmth=mix(vec3(1.,.52,.23),vec3(1.,.88,.69),hash(id+8.));
 vec3 indoor=warmth*lamps*step(.69,variation)*light;
 EMISSION=glass*(city+indoor);
 ALBEDO=mix(vec3(.108,.13,.16),.017*tint+.065*shade,glass);
 ROUGHNESS=mix(.7,.19,glass);
 SPECULAR=.26;
}

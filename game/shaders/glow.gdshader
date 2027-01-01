shader_type spatial; render_mode cull_disabled;
#include "common.gdshaderinc"
instance uniform vec4 icol:source_color=vec4(1.0,1.0,1.0,1.0); instance uniform float energy=1.0; uniform float pulse=0.15; uniform vec3 tint:source_color=vec3(1.0);
void fragment(){ vec3 c=lin(COLOR.rgb)*icol.rgb*tint; float f=pow(1.0-clamp(dot(NORMAL,VIEW),0.0,1.0),2.0); ALBEDO=c*0.6; EMISSION=c*(0.7+f*0.9)*energy*(1.0+sin(TIME*2.5)*pulse); ROUGHNESS=0.4; }

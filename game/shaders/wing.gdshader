shader_type spatial; render_mode cull_disabled;
#include "common.gdshaderinc"
instance uniform vec4 icol:source_color=vec4(1.0); instance uniform float rate=14.0;
void vertex(){ float a=sin(TIME*rate+MODEL_MATRIX[3].x*3.0)*0.9*COLOR.a; float s=abs(VERTEX.z); VERTEX.y+=a*s*1.2; VERTEX.z*=1.0-abs(a)*0.25; }
void fragment(){ ALBEDO=lin(COLOR.rgb)*icol.rgb; EMISSION=ALBEDO*0.25; ROUGHNESS=0.8; }

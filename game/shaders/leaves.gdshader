shader_type spatial; render_mode cull_disabled,depth_prepass_alpha;
#include "common.gdshaderinc"
// Laubkarten mit Wind und Durchlicht. COLOR.a = Windgewicht
uniform sampler2D tex:source_color,filter_linear_mipmap_anisotropic; uniform sampler2D noise_t:repeat_enable; uniform vec3 tint:source_color=vec3(1.0); uniform float wind=1.0;
varying float v;
void vertex(){ vec3 o=(MODEL_MATRIX*vec4(0,0,0,1)).xyz; vec3 w=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; float g=textureLod(noise_t,w.xz*0.018-vec2(TIME*0.045,TIME*0.02),0.0).g; float s=COLOR.a*wind;
	vec3 d=vec3(sin(TIME*1.3+w.x*0.5)*0.05+(g-0.4)*0.42,sin(TIME*2.1+w.x*1.7+w.y*1.3)*0.05,sin(TIME*1.7+w.z*0.9)*0.05)*s*smoothstep(0.0,3.0,w.y-o.y+0.6); VERTEX+=(inverse(MODEL_MATRIX)*vec4(d,0.0)).xyz; v=fract(o.x*0.37+o.z*0.71); }
void fragment(){ vec4 t=texture(tex,UV); ALPHA=t.a; ALPHA_SCISSOR_THRESHOLD=0.42; ALPHA_ANTIALIASING_EDGE=0.3; ALPHA_TEXTURE_COORDINATE=UV*vec2(textureSize(tex,0));
	vec3 c=t.rgb*lin(COLOR.rgb)*tint*mix(0.85,1.15,v)*1.25; ALBEDO=c; BACKLIGHT=c*0.95; SSS_STRENGTH=0.25; ROUGHNESS=0.85; SPECULAR=0.15; if(!FRONT_FACING) NORMAL=-NORMAL; NORMAL=normalize(NORMAL); }

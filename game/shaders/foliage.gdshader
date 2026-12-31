shader_type spatial; render_mode cull_disabled;
#include "common.gdshaderinc"
// Gras, Blumen, Farne: echte Geometrie, Wind, weicht Spielern aus. INSTANCE_CUSTOM/COLOR.a = Gewicht
uniform sampler2D noise_t:repeat_enable; uniform vec3 tint:source_color=vec3(1.0); uniform float wind=1.0; uniform float glow=0.0; uniform float flatn=0.0;
global uniform vec3 player_a; global uniform vec3 player_b;
void push(vec3 o,vec3 p,float w,inout vec3 d){ vec3 q=o-p; float l=length(q*vec3(1.0,0.5,1.0)); float k=smoothstep(1.1,0.1,l)*w; d.xz+=normalize(q.xz+vec2(0.001))*k*0.35; d.y-=k*0.22; }
void vertex(){ vec3 o=(MODEL_MATRIX*vec4(0,0,0,1)).xyz; vec3 w=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; float g=textureLod(noise_t,o.xz*0.03-vec2(TIME*0.07,TIME*0.03),0.0).g; float s=COLOR.a;
	vec3 d=vec3((g-0.35)*0.42+sin(TIME*2.3+o.x*1.7)*0.03,-g*0.05,sin(TIME*1.9+o.z*2.0)*0.05)*s*wind; push(o,player_a,s,d); push(o,player_b,s,d); VERTEX+=(inverse(MODEL_MATRIX)*vec4(d,0.0)).xyz; if(flatn>0.0) NORMAL=normalize(mix(NORMAL,vec3(0.0,1.0,0.25),flatn)); 
	COLOR.rgb*=mix(0.82,1.18,fract(o.x*3.7+o.z*5.1)); }
void fragment(){ vec3 c=lin(COLOR.rgb)*tint; ALBEDO=c; BACKLIGHT=c*0.9; SSS_STRENGTH=0.2; ROUGHNESS=0.8; SPECULAR=0.2; EMISSION=c*glow; if(!FRONT_FACING&&flatn==0.0) NORMAL=-NORMAL; }

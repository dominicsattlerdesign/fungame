shader_type spatial; render_mode cull_disabled;
#include "common.gdshaderinc"
// Ferne Berge: Fels, Wiesenhänge, Schnee; Dunst wächst zum Fuß hin
uniform sampler2D rock_t:source_color,repeat_enable,filter_linear_mipmap_anisotropic; uniform sampler2D noise_t:repeat_enable,filter_linear_mipmap; uniform vec3 dunst:source_color; uniform vec3 unten:source_color; uniform float schnee_y=99.0; uniform float haze=0.5;
varying vec3 wp; varying vec3 wn;
void vertex(){ wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; wn=normalize(MODEL_NORMAL_MATRIX*NORMAL); }
void fragment(){ vec3 n=normalize(wn); vec3 w=tri_w(n); vec3 p=wp*0.035; vec3 r=texture(rock_t,p.zy).rgb*w.x+texture(rock_t,p.xz).rgb*w.y+texture(rock_t,vec2(p.x,-p.y)).rgb*w.z; float nz=texture(noise_t,wp.xz*0.012+wp.y*0.01).r; 
	vec3 c=r*mix(vec3(1.0),dunst*1.6,0.55); float s=smoothstep(-2.0,3.0,wp.y-schnee_y+(nz-0.5)*9.0)*smoothstep(0.25,0.6,n.y+nz*0.25); c=mix(c,vec3(0.86,0.9,0.96),s);
	float h=clamp(haze+0.45*smoothstep(12.0,-6.0,wp.y),0.0,0.97); ALBEDO=c*(1.0-h); EMISSION=mix(dunst,unten,smoothstep(16.0,-4.0,wp.y))*h*0.85; ROUGHNESS=0.95; SPECULAR=0.1; }

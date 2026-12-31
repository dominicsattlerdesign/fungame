shader_type spatial; render_mode cull_disabled,blend_mix,depth_draw_never;
uniform sampler2D noise_t:repeat_enable,filter_linear_mipmap; uniform sampler2D caus:repeat_enable,filter_linear_mipmap; uniform vec3 a:source_color=vec3(0.12,0.58,0.86); uniform vec3 b:source_color=vec3(0.95,1.0,1.0); uniform float speed=0.55; uniform float len=8.0; uniform float wid=3.0;
void vertex(){ VERTEX.z+=sin(UV.x*14.0+TIME*3.0+UV.y*8.0)*0.05; }
void fragment(){ vec2 u=vec2(UV.x*wid,UV.y*len); float t=TIME*speed; float n=texture(noise_t,vec2(u.x*0.22,u.y*0.045-t*0.35)).g*0.6+texture(noise_t,vec2(u.x*0.5+0.3,u.y*0.07-t*0.6)).b*0.55; float s=smoothstep(0.58,0.86,n); float st=texture(caus,vec2(u.x*0.35,u.y*0.05-t*0.5)).r;
	float foam=clamp(s+st*0.35+smoothstep(0.82,1.0,UV.y)*0.9+smoothstep(0.06,0.0,UV.y)*0.6,0.0,1.0); float ed=smoothstep(0.0,0.10+0.08*n,UV.x)*smoothstep(1.0,0.90-0.08*n,UV.x);
	vec3 c=mix(a,b,foam); ALBEDO=c; EMISSION=c*0.12; ALPHA=ed*mix(0.72,0.98,foam)*smoothstep(1.02,0.93,UV.y+n*0.05); ROUGHNESS=0.25; NORMAL=normalize(vec3(n-0.55,0.1,1.0)); }

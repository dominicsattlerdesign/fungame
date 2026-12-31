shader_type spatial; render_mode cull_disabled;
// Fotogescannte Modelle (Felsen, Farne, Blumen): eigene UVs, Relief, Wind für Pflanzen, Farbtausch der Blüten
uniform sampler2D tex:source_color,filter_linear_mipmap_anisotropic; uniform sampler2D ntex:hint_normal,filter_linear_mipmap_anisotropic; uniform sampler2D noise_t:repeat_enable; uniform vec3 tint:source_color=vec3(1.0); uniform float bright=1.2; uniform float wind=0.0; uniform float durch=0.0; uniform vec3 bluete=vec3(0.0); uniform float rough=0.85; uniform float grau=0.0;
global uniform vec3 player_a; global uniform vec3 player_b;
void push(vec3 o,vec3 p,float w,inout vec3 d){ vec3 q=o-p; float l=length(q*vec3(1.0,0.5,1.0)); float k=smoothstep(1.1,0.1,l)*w; d.xz+=normalize(q.xz+vec2(0.001))*k*0.3; d.y-=k*0.15; }
void vertex(){ if(wind>0.0){ vec3 o=(MODEL_MATRIX*vec4(0,0,0,1)).xyz; float s=clamp(VERTEX.y*1.6,0.0,1.0)*wind; float g=textureLod(noise_t,o.xz*0.03-vec2(TIME*0.07,TIME*0.03),0.0).g; vec3 d=vec3((g-0.35)*0.35+sin(TIME*2.3+o.x*1.7+VERTEX.x*3.0)*0.03,0.0,sin(TIME*1.9+o.z*2.0)*0.05)*s; push(o,player_a,s,d); push(o,player_b,s,d); VERTEX+=(inverse(MODEL_MATRIX)*vec4(d,0.0)).xyz; } }
void fragment(){ vec3 c=texture(tex,UV).rgb; if(bluete.r+bluete.g+bluete.b>0.0){ float w=smoothstep(1.15,1.6,c.r/(c.g+0.02))*smoothstep(0.05,0.2,c.r); c=mix(c,bluete*(c.r*0.8+c.g*0.5),w); }
	c=mix(c,vec3(dot(c,vec3(0.3,0.6,0.1))),grau); c*=tint*bright; ALBEDO=c; BACKLIGHT=c*durch*1.5; if(durch>0.0) SSS_STRENGTH=0.2; ROUGHNESS=rough; SPECULAR=0.3; NORMAL_MAP=texture(ntex,UV).rgb; NORMAL_MAP_DEPTH=1.3; }

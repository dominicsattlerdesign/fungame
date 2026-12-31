shader_type spatial; render_mode cull_disabled,depth_prepass_alpha;
// Figuren & Kreaturen: 2D-Teile in der 3D-Welt, beleuchtet, umfärbbar (Kostüme), Treffer-Blitz
uniform float eigen=0.2; uniform sampler2D tex:source_color,filter_linear_mipmap_anisotropic,repeat_disable; 
instance uniform vec4 region=vec4(0.0,0.0,1.0,1.0); instance uniform vec4 flash=vec4(1.0,1.0,1.0,0.0); instance uniform vec4 recol=vec4(0.0,0.0,0.0,0.0); instance uniform vec2 satval=vec2(1.0,1.0); instance uniform float wob=0.0;
varying vec2 ruv;
vec3 rgb2hsv(vec3 c){ vec4 K=vec4(0.0,-1.0/3.0,2.0/3.0,-1.0); vec4 p=mix(vec4(c.bg,K.wz),vec4(c.gb,K.xy),step(c.b,c.g)); vec4 q=mix(vec4(p.xyw,c.r),vec4(c.r,p.yzx),step(p.x,c.r)); float d=q.x-min(q.w,q.y); return vec3(abs(q.z+(q.w-q.y)/(6.0*d+1e-10)),d/(q.x+1e-10),q.x); }
vec3 hsv2rgb(vec3 c){ vec3 p=abs(fract(c.xxx+vec3(1.0,2.0/3.0,1.0/3.0))*6.0-3.0); return c.z*mix(vec3(1.0),clamp(p-1.0,0.0,1.0),c.y); }
void vertex(){ VERTEX.x+=sin(TIME*5.0+UV.y*5.0)*wob*(1.0-UV.y); ruv=UV; UV=region.xy+UV*region.zw; }
void fragment(){ vec4 t=texture(tex,UV); vec3 c=t.rgb; if(recol.w>0.0){ vec3 h=rgb2hsv(c); float d=abs(fract(h.x-recol.x+0.5)-0.5); float k=smoothstep(recol.w,recol.w*0.6,d)*smoothstep(0.12,0.3,h.y); vec3 q=hsv2rgb(vec3(fract(h.x+recol.y),clamp(h.y*satval.x,0.0,1.0),clamp(h.z*satval.y,0.0,1.0))); c=mix(c,q,k); }
	ALPHA=t.a; ALPHA_SCISSOR_THRESHOLD=0.5; ALPHA_ANTIALIASING_EDGE=0.3; ALPHA_TEXTURE_COORDINATE=UV*vec2(textureSize(tex,0));
	c=mix(c,flash.rgb,flash.a); ALBEDO=c*0.88; SSS_STRENGTH=0.12; EMISSION=c*eigen+flash.rgb*flash.a*0.5; ROUGHNESS=0.9; SPECULAR=0.1; NORMAL=normalize(vec3((ruv.x-0.5)*1.5,(0.55-ruv.y)*1.0,1.0)); if(!FRONT_FACING) NORMAL.x=-NORMAL.x; }

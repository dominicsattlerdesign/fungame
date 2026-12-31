shader_type spatial; render_mode depth_draw_always,cull_disabled;
// Wasser: Wellen, Tiefenfarbe, Brechung, Schaum an Ufern, Kaustik, Himmelsreflexion
uniform sampler2D n1:hint_normal,repeat_enable,filter_linear_mipmap; uniform sampler2D n2:hint_normal,repeat_enable,filter_linear_mipmap; uniform sampler2D caus:repeat_enable,filter_linear_mipmap; uniform sampler2D screen:hint_screen_texture,filter_linear_mipmap,repeat_disable; uniform sampler2D depth_t:hint_depth_texture,filter_nearest,repeat_disable;
uniform vec3 shallow:source_color=vec3(0.18,0.78,0.74); uniform vec3 deep:source_color=vec3(0.02,0.22,0.42); uniform vec3 sky:source_color=vec3(0.62,0.82,1.0); uniform float flow=0.05; uniform float amp=0.09; uniform float clarity=2.6;
varying vec3 wp;
float h(vec2 p){ return sin(p.x*0.7+TIME*1.1)*0.5+sin(p.y*0.9-TIME*0.8+p.x*0.3)*0.5+sin((p.x+p.y)*1.6+TIME*1.9)*0.22; }
void vertex(){ wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; VERTEX.y+=h(wp.xz)*amp; float e=0.2; NORMAL=normalize(vec3((h(wp.xz-vec2(e,0))-h(wp.xz+vec2(e,0)))*amp/(2.0*e),1.0,(h(wp.xz-vec2(0,e))-h(wp.xz+vec2(0,e)))*amp/(2.0*e))); }
void fragment(){ vec2 f=vec2(TIME*flow,0.0); vec3 a=texture(n1,wp.xz*vec2(0.028,0.05)-f*0.5).rgb*2.0-1.0; vec3 b=texture(n2,wp.xz*vec2(0.05,0.09)-f+vec2(0.0,TIME*0.015)).rgb*2.0-1.0; vec2 nn=(a.xy+b.xy);
	vec3 wn=normalize(vec3(nn.x*0.16,1.0,nn.y*0.16)); NORMAL=normalize((VIEW_MATRIX*vec4(wn,0.0)).xyz);
	float d=texture(depth_t,SCREEN_UV).r; vec4 v=INV_PROJECTION_MATRIX*vec4(SCREEN_UV*2.0-1.0,d,1.0); float th=max(-v.z/v.w+VERTEX.z,0.0);
	vec2 suv=SCREEN_UV+nn*0.025*clamp(th,0.0,1.0); float d2=texture(depth_t,suv).r; vec4 v2=INV_PROJECTION_MATRIX*vec4(suv*2.0-1.0,d2,1.0); float th2=-v2.z/v2.w+VERTEX.z; if(th2<0.0){suv=SCREEN_UV;th2=th;}
	vec3 bg=textureLod(screen,suv,0.0).rgb; float k=1.0-exp(-th2/clarity); vec3 cs=texture(caus,wp.xz*0.16+f*0.6+nn*0.03).rgb; float ca=min(cs.r,texture(caus,wp.zx*0.13-f*0.5).g+0.3)*0.9;
	vec3 wc=mix(shallow,deep,smoothstep(0.0,1.0,k)); vec3 c=mix(bg*mix(vec3(1.0),shallow*1.6,0.55),wc,k*0.92); c+=ca*0.16*shallow*(1.0-k*0.6);
	float fr=pow(1.0-clamp(dot(NORMAL,VIEW),0.0,1.0),3.5); c=mix(c,sky,fr*0.65);
	float fo=smoothstep(0.75,0.0,th+(cs.b-0.5)*0.9)+smoothstep(0.96,1.0,cs.r)*0.12; fo*=0.55+0.45*sin(th*9.0-TIME*2.0); fo=clamp(fo+smoothstep(0.16,0.02,th),0.0,1.0);
	ALBEDO=mix(c*0.35,vec3(0.95,1.0,1.0),fo); EMISSION=c*0.62*(1.0-fo); ROUGHNESS=mix(0.06,0.7,fo); SPECULAR=0.6; METALLIC=0.0; }

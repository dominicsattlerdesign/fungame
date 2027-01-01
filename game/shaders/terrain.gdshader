shader_type spatial; render_mode cull_disabled;
#include "common.gdshaderinc"
// Gelände: Gras, Weg und Fels mit triplanarer Projektion. COLOR.r = Tiefe unter der Oberkante (m/2), COLOR.g = Wegmaske
uniform sampler2D grass_t:source_color,repeat_enable,filter_linear_mipmap_anisotropic; uniform sampler2D rock_t:source_color,repeat_enable,filter_linear_mipmap_anisotropic; uniform sampler2D dirt_t:source_color,repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D rock_n:hint_normal,repeat_enable,filter_linear_mipmap; uniform sampler2D dirt_n:hint_normal,repeat_enable,filter_linear_mipmap; uniform sampler2D grass_n:hint_normal,repeat_enable,filter_linear_mipmap; uniform sampler2D noise_t:repeat_enable,filter_linear_mipmap;
uniform vec3 grass_tint:source_color=vec3(1.0); uniform vec3 rock_tint:source_color=vec3(1.0); uniform float water_y=-100.0; uniform vec3 ga=vec3(0.78,0.95,0.72); uniform vec3 gb=vec3(1.22,1.1,0.8); uniform vec3 rock_mul=vec3(1.0); uniform float caus=0.0; uniform float flat_top=0.0; uniform sampler2D caus_t:repeat_enable,filter_linear_mipmap;
global uniform vec3 player_a; global uniform vec3 player_b;
float kontakt(vec3 p,vec3 q){ vec3 d=p-q; d.x*=0.8; return 1.0-0.75*smoothstep(0.55,0.0,length(d.xz))*smoothstep(1.2,0.0,abs(d.y)); }
varying vec3 wp; varying vec3 wn;
void vertex(){ wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; wn=normalize(MODEL_NORMAL_MATRIX*NORMAL); }
vec3 tri(sampler2D t,vec3 p,vec3 w){ return texture(t,p.zy).rgb*w.x+texture(t,p.xz).rgb*w.y+texture(t,vec2(p.x,-p.y)).rgb*w.z; }
void fragment(){
	vec3 n=normalize(wn)*(FRONT_FACING?1.0:-1.0); vec3 w=tri_w(n); vec4 nz=texture(noise_t,wp.xz*0.037+wp.y*0.02); vec4 nz2=texture(noise_t,vec2(wp.x+wp.z*0.7,wp.y*0.6)*0.13);
	vec3 g=mix(tri(grass_t,wp*0.21,w)*0.6+tri(grass_t,wp*0.083+0.3,w)*0.4,tri(grass_t,wp*0.19,w),flat_top); g*=grass_tint*mix(ga,gb,nz.g);
	vec3 r=mix(tri(rock_t,wp*0.27,w),tri(rock_t,wp*0.085+0.4,w),0.4)*rock_tint*rock_mul*mix(0.75,1.2,nz.r); if(flat_top>0.5) r=tri(rock_t,wp*0.2,w)*rock_mul*mix(0.85,1.12,nz.r); 
	vec3 d=texture(dirt_t,wp.xz*0.26).rgb*mix(0.95,1.35,nz.r);
	float depth=COLOR.r*2.0; r=mix(r,tri(dirt_t,wp*0.23,w),smoothstep(1.3,0.5,depth+nz2.r*0.6)*0.75);
	float gm=smoothstep(0.62,0.36,depth+(nz2.g-0.5)*0.9+(nz2.b-0.5)*0.35)*smoothstep(0.25,0.6,n.y+0.55*step(depth,0.75));
	float moss=smoothstep(0.35,0.75,n.y+(nz2.r-0.5)*0.5)*0.8; float pm=smoothstep(0.42,0.6,COLOR.g+(nz.b-0.5)*0.35+(nz2.g-0.5)*0.35);
	vec3 top=mix(g,d,pm); vec3 c=mix(mix(r,g*0.75,moss),top,gm); float wet=smoothstep(0.7,0.0,wp.y-water_y);
	// großräumige Farbwechsel, Feuchte- und Schmutzflecken, Rinnspuren an Wänden
	float f1=fbm(wp*0.33); float f2=fbm(wp*1.7+11.0); float rinn=fbm(vec3(wp.x*1.6,wp.y*0.16,wp.z*1.6)); c*=mix(0.68,1.3,f1)*mix(0.84,1.14,f2); c=mix(c,c*vec3(1.14,1.02,0.8),smoothstep(0.5,0.72,f1)*gm*(1.0-pm)); c*=mix(1.0,mix(0.55,1.15,smoothstep(0.32,0.6,rinn)),(1.0-gm)*(1.0-n.y)*0.8);
	c*=mix(1.0,0.5,wet); ALBEDO=c; ROUGHNESS=mix(mix(0.92,0.8,1.0-gm),0.25,wet); SPECULAR=0.25;
	vec3 nm=(texture(rock_n,wp.zy*0.27).rgb*w.x+texture(rock_n,wp.xz*0.27).rgb*w.y+texture(rock_n,vec2(wp.x,-wp.y)*0.27).rgb*w.z)*2.0-1.0; vec3 nd=texture(dirt_n,wp.xz*0.26).rgb*2.0-1.0; vec3 ng=texture(grass_n,wp.xz*0.21).rgb*2.0-1.0; nm=mix(nm,mix(ng,nd,pm),gm);
	vec3 t=normalize(cross(vec3(0,0,1)+n.zxy*0.01,n)); vec3 b=cross(n,t); NORMAL=normalize((VIEW_MATRIX*vec4(n+(t*nm.x+b*nm.y)*0.95,0.0)).xyz);
	if(caus>0.0){ vec2 q=wp.xz*0.13+vec2(wp.y*0.05); float ca=min(texture(caus_t,q+vec2(TIME*0.03,TIME*0.017)).r,texture(caus_t,q*1.13-vec2(TIME*0.026,-TIME*0.02)).g+0.15); EMISSION=c*ca*caus*2.4*clamp(n.y+0.35,0.0,1.0)*vec3(0.75,1.0,1.0); }
	AO=mix(1.0,0.75,smoothstep(0.2,0.8,depth)*smoothstep(1.6,0.6,depth)); AO*=mix(0.72,1.0,smoothstep(0.25,0.55,f2)); float lum=dot(c,vec3(0.33)); ROUGHNESS=clamp(ROUGHNESS-0.12*(0.35-lum),0.05,1.0);
	float ks=kontakt(wp,player_a)*kontakt(wp,player_b); AO*=ks; ALBEDO*=mix(0.45,1.0,ks); AO_LIGHT_AFFECT=0.35;
}

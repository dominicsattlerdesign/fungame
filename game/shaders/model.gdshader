shader_type spatial; render_mode cull_disabled;
#include "common.gdshaderinc"
// Universeller Objekt-Shader: Vertexfarbe x triplanare Textur (Objektraum), optional Moos auf Oberseiten
uniform sampler2D tex:source_color,repeat_enable,filter_linear_mipmap_anisotropic,hint_default_white; uniform sampler2D ntex:hint_normal,repeat_enable,filter_linear_mipmap; uniform sampler2D moss_t:source_color,repeat_enable,filter_linear_mipmap;
uniform float tscale=0.6; uniform float tex_amt=1.0; uniform float nstr=0.8; uniform float moss=0.0; uniform float rough=0.8; uniform float metal=0.0; uniform float spec=0.4; uniform float bright=1.6; uniform float rim=0.15; uniform float sss=0.0; uniform vec3 tint:source_color=vec3(1.0);
varying vec3 op; varying vec3 on; varying float wy;
void vertex(){ mat3 m=mat3(MODEL_MATRIX); vec3 s=vec3(length(m[0]),length(m[1]),length(m[2])); op=VERTEX*s; on=NORMAL; wy=normalize(MODEL_NORMAL_MATRIX*NORMAL).y; }
void fragment(){
	float seite=FRONT_FACING?1.0:-1.0;   // beidseitig: Oberseite auch bei gedrehten Flächen richtig erkennen
	vec3 w=tri_w(normalize(on)); vec3 p=op*tscale; vec3 t=texture(tex,p.zy).rgb*w.x+texture(tex,p.xz).rgb*w.y+texture(tex,vec2(p.x,-p.y)).rgb*w.z;
	vec3 c=lin(COLOR.rgb)*mix(vec3(1.0),t*bright,tex_amt)*tint; float ms=moss*smoothstep(0.35,0.8,wy*seite+dot(t,vec3(0.4))-0.2); c=mix(c,texture(moss_t,op.xz*0.35).rgb,ms);
	float fl=fbm(op*1.3+3.0); c*=mix(0.8,1.18,fl); ALBEDO=c; if(sss>0.0){ SSS_STRENGTH=sss; BACKLIGHT=c*0.35; }
	ROUGHNESS=mix(rough,0.95,ms); METALLIC=metal; SPECULAR=spec; RIM=rim; RIM_TINT=0.6;
	if(nstr>0.0){ vec3 nm=(texture(ntex,p.zy).rgb*w.x+texture(ntex,p.xz).rgb*w.y+texture(ntex,vec2(p.x,-p.y)).rgb*w.z)*2.0-1.0; vec3 n=normalize(NORMAL); vec3 tt=normalize(cross(vec3(0.02,1.0,0.03),n)); vec3 b=cross(n,tt); NORMAL=normalize(n+(tt*nm.x+b*nm.y)*nstr*0.6*(1.0-ms)); }
}

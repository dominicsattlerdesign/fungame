shader_type spatial; render_mode cull_disabled;
#include "common.gdshaderinc"
uniform float glow=0.9; uniform vec3 tint:source_color=vec3(1.0); uniform sampler2D noise_t:repeat_enable; uniform sampler2D screen:hint_screen_texture,filter_linear_mipmap; varying vec3 op;
void vertex(){ op=VERTEX; }
void fragment(){ vec3 c=lin(COLOR.rgb)*tint; float f=pow(1.0-clamp(dot(NORMAL,VIEW),0.0,1.0),2.0); float in1=texture(noise_t,op.xy*0.8+VIEW.xy*0.5).r; vec3 bg=textureLod(screen,SCREEN_UV+NORMAL.xy*0.05,1.5).rgb; float sp=pow(max(dot(normalize(NORMAL),normalize(VIEW+vec3(0.3,0.5,0.0))),0.0),30.0);
	ALBEDO=c*0.5; ROUGHNESS=0.05; SPECULAR=0.9; METALLIC=0.15; EMISSION=bg*c*0.45+c*glow*(0.25+f*1.3+in1*0.5)+vec3(sp)*0.7; }

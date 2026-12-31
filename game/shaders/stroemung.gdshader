shader_type spatial; render_mode unshaded,blend_add,cull_disabled,depth_draw_never,shadows_disabled;
// Strömung bzw. Wind: Streifen, die entlang UV.x fließen
uniform sampler2D noise_t:repeat_enable,filter_linear_mipmap; instance uniform vec4 icol:source_color=vec4(0.6,0.95,1.0,1.0); instance uniform float amt=1.0; instance uniform vec2 dim=vec2(6.0,3.0); instance uniform float tempo=1.0;
void fragment(){ vec2 p=UV*dim; float s=texture(noise_t,vec2(p.x*0.05-TIME*0.32*tempo,p.y*0.55)).r*0.6+texture(noise_t,vec2(p.x*0.09-TIME*0.5*tempo,p.y*1.1+0.4)).b*0.4; float k=smoothstep(0.55,0.85,s); float e=smoothstep(0.0,0.12,UV.x)*smoothstep(1.0,0.88,UV.x)*smoothstep(0.0,0.18,UV.y)*smoothstep(1.0,0.82,UV.y); ALBEDO=icol.rgb; ALPHA=(k*0.55+0.06)*e*amt*(icol.r>0.8?0.45:1.0); }

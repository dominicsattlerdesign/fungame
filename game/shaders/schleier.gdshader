shader_type spatial; render_mode unshaded,blend_add,cull_disabled,depth_draw_never,shadows_disabled;
// Zauberschleier über geschlossenen Toren: zeigt, dass der Weg auch weiter oben versperrt ist
uniform sampler2D noise_t:repeat_enable,filter_linear_mipmap; instance uniform vec4 icol:source_color=vec4(1.0,0.5,0.6,1.0); instance uniform float amt=1.0;
void fragment(){ float y=1.0-UV.y; float n=texture(noise_t,vec2(UV.x*0.5,y*1.6-TIME*0.10)).r; float n2=texture(noise_t,vec2(UV.x*0.9+0.3,y*2.6-TIME*0.17)).b; float k=smoothstep(0.35,0.8,n*0.6+n2*0.5); float e=smoothstep(0.0,0.25,UV.x)*smoothstep(1.0,0.75,UV.x)*pow(1.0-y,0.7); ALBEDO=icol.rgb; ALPHA=(0.10+0.42*k)*e*amt; }

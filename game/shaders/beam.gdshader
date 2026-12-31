shader_type spatial; render_mode unshaded,blend_add,cull_disabled,depth_draw_never,shadows_disabled;
instance uniform vec4 icol:source_color=vec4(0.5,1.0,0.95,1.0); instance uniform float amt=1.0; uniform sampler2D noise_t:repeat_enable;
void fragment(){ float x=abs(UV.y-0.5)*2.0; float n=texture(noise_t,vec2(UV.x*0.6-TIME*0.9,UV.y*0.4)).g; float c=exp(-x*x*40.0)*1.6+exp(-x*x*5.0)*(0.35+0.5*n)*(1.0-x); ALBEDO=mix(icol.rgb,vec3(1.0),exp(-x*x*60.0)*0.8)*c; ALPHA=clamp(c,0.0,1.0)*amt; }

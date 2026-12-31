shader_type spatial; render_mode unshaded,cull_disabled,depth_draw_never,shadows_disabled,fog_disabled;
void fragment(){ float l=smoothstep(0.006,0.0,UV.y); ALBEDO=mix(vec3(0.05,0.55,0.80),vec3(0.75,1.0,1.0),l); ALPHA=mix(0.10+0.14*smoothstep(0.0,0.5,UV.y),0.65,l); }

shader_type spatial; render_mode unshaded,cull_disabled,fog_disabled;
uniform vec3 top:source_color; uniform vec3 bottom:source_color; uniform sampler2D noise_t:repeat_enable;
void fragment(){ float n=texture(noise_t,UV*vec2(6.0,1.0)).r; ALBEDO=mix(bottom,top,smoothstep(0.0,1.0,UV.y))*(0.94+0.12*n); }

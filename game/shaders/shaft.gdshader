shader_type spatial; render_mode unshaded,blend_add,cull_disabled,depth_draw_never,shadows_disabled,fog_disabled;
uniform sampler2D tex:filter_linear_mipmap; uniform sampler2D noise_t:repeat_enable; uniform vec3 col:source_color=vec3(1.0,0.9,0.6); uniform float amt=0.22; varying vec3 o;
void vertex(){ o=(MODEL_MATRIX*vec4(0,0,0,1)).xyz; }
void fragment(){ float n=texture(noise_t,vec2(UV.x*0.25+o.x*0.13+TIME*0.008,0.3)).g; ALBEDO=col; ALPHA=texture(tex,UV).a*amt*smoothstep(0.25,0.8,n)*(0.8+0.2*sin(TIME*0.5+o.x)); }

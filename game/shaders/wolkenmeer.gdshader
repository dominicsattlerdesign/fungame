shader_type spatial; render_mode depth_draw_never,shadows_disabled;
// Weiches Wolkenmeer unter der Stadt
uniform sampler2D noise_t:repeat_enable,filter_linear_mipmap; varying vec3 wp;
float h(vec2 p){ return textureLod(noise_t,p*0.012+vec2(TIME*0.003,0.0),0.0).g*0.65+textureLod(noise_t,p*0.035-vec2(TIME*0.004,0.0),0.0).r*0.35; }
void vertex(){ wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; VERTEX.y+=(h(wp.xz)-0.5)*7.0; }
void fragment(){ float a=h(wp.xz); float b=h(wp.xz+vec2(1.6,1.2)); vec3 c=mix(vec3(0.62,0.72,1.0),vec3(1.0,0.98,0.97),clamp((a-b)*7.0+0.55,0.0,1.0)); ALBEDO=c*0.5; EMISSION=c*0.24; ROUGHNESS=1.0; ALPHA=smoothstep(0.18,0.42,a)*0.96; }

shader_type spatial; render_mode unshaded,shadows_disabled;
uniform sampler2D caus:repeat_enable,filter_linear_mipmap; varying vec3 wp;
void vertex(){ wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; }
void fragment(){ vec2 p=wp.xz*0.055; float c=min(texture(caus,p+vec2(TIME*0.02,TIME*0.013)).r,texture(caus,p*1.17-vec2(TIME*0.017,-TIME*0.012)).g+0.1); float d=clamp(length(wp.xz-CAMERA_POSITION_WORLD.xz)/75.0,0.0,1.0); ALBEDO=mix(vec3(0.16,0.66,0.86)+vec3(0.8,1.0,0.95)*c*1.3,vec3(0.09,0.48,0.70),d); }

shader_type spatial;
// Lava: zähe, leuchtende Schollen
uniform sampler2D noise_t:repeat_enable,filter_linear_mipmap; uniform sampler2D caus:repeat_enable,filter_linear_mipmap; varying vec3 wp;
void vertex(){ wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; VERTEX.y+=sin(wp.x*0.5+TIME*0.8)*0.12+sin(wp.z*0.7-TIME*0.6)*0.1; }
void fragment(){ vec2 p=wp.xz*0.085; float w=texture(noise_t,p*0.7+vec2(TIME*0.010,0.0)).g; float c=max(texture(caus,p+w*0.22+vec2(TIME*0.012,TIME*0.004)).r,texture(caus,p*0.6-w*0.2-vec2(TIME*0.007,0.0)).g*0.8); float k=clamp(c*1.1+smoothstep(0.45,0.8,texture(noise_t,p*1.3-vec2(TIME*0.02,0.0)).r)*0.8,0.0,1.0);
	ALBEDO=mix(vec3(0.12,0.03,0.03),vec3(0.35,0.08,0.01),k); EMISSION=mix(vec3(0.16,0.012,0.0),vec3(1.35,0.2,0.0),k*k)*(0.9+0.12*sin(TIME*1.7+wp.x*0.3)); ROUGHNESS=0.7; }

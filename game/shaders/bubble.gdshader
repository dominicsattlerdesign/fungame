shader_type spatial; render_mode blend_mix,depth_draw_never,cull_back;
instance uniform vec4 icol:source_color=vec4(0.6,0.9,1.0,1.0);
void vertex(){ VERTEX+=NORMAL*sin(TIME*4.0+VERTEX.y*6.0)*0.03; }
void fragment(){ float f=pow(1.0-clamp(dot(NORMAL,VIEW),0.0,1.0),2.2); vec3 ir=0.5+0.5*cos(6.28*(f*1.2+vec3(0.0,0.33,0.67))+TIME); ALBEDO=mix(icol.rgb,ir,0.35); EMISSION=ALBEDO*f*0.8; ALPHA=0.10+f*0.75; ROUGHNESS=0.05; SPECULAR=1.0; }

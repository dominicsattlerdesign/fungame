shader_type spatial; render_mode cull_disabled;
instance uniform vec4 icol:source_color=vec4(0.5,0.5,0.55,1.0);
void vertex(){ float s=UV.x; VERTEX.z+=sin(TIME*5.0-s*5.0)*0.12*s; VERTEX.y+=sin(TIME*3.0-s*4.0)*0.05*s; }
void fragment(){ ALBEDO=icol.rgb*mix(1.0,0.75,step(0.5,fract(UV.x*2.0+UV.y*2.0))); EMISSION=ALBEDO*0.15; BACKLIGHT=ALBEDO*0.4; }

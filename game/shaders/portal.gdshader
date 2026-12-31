shader_type spatial; render_mode unshaded,cull_disabled,blend_mix,depth_draw_never;
uniform sampler2D noise_t:repeat_enable; instance uniform vec4 icol:source_color=vec4(0.4,0.8,1.0,1.0); instance uniform float amt=1.0; uniform bool disc=true;
void fragment(){ vec2 p=(UV-0.5)*2.0; float r=length(p); float a=atan(p.y,p.x); float n=texture(noise_t,vec2(a*0.318+r*0.7-TIME*0.06,r*0.6-TIME*0.16)).g; float n2=texture(noise_t,vec2(a*0.159-r*0.5+TIME*0.04,r*0.9-TIME*0.10)).b; float s=smoothstep(0.35,0.75,n*0.7+n2*0.5); 
	vec3 c=mix(icol.rgb*0.35,icol.rgb*1.5,s)+vec3(1.0)*pow(max(1.0-r,0.0),3.0)*0.9+vec3(1.0,0.95,1.0)*smoothstep(0.80,0.95,n*0.6+n2*0.6); float al=disc?smoothstep(1.0,0.9,r):1.0; ALBEDO=c; ALPHA=al*amt*mix(0.75,1.0,s); }

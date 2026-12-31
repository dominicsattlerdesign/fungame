shader_type sky;
uniform vec3 top:source_color=vec3(0.16,0.42,0.86); uniform vec3 horizon:source_color=vec3(0.75,0.90,1.0); uniform vec3 ground:source_color=vec3(0.45,0.62,0.66); uniform vec3 cloud:source_color=vec3(1.0); uniform vec3 cloud_sh:source_color=vec3(0.68,0.75,0.92); uniform float cover=0.52; uniform float stars=0.0; uniform sampler2D noise_t:repeat_enable,filter_linear_mipmap;
void sky(){ float y=EYEDIR.y; vec3 c=mix(horizon,top,pow(clamp(y*1.25,0.0,1.0),0.5)); c=mix(c,ground,smoothstep(0.0,-0.15,y)); 
	if(LIGHT0_ENABLED){ float d=dot(EYEDIR,LIGHT0_DIRECTION); c+=LIGHT0_COLOR*(pow(max(d,0.0),350.0)*2.5+smoothstep(0.9988,0.9993,d)*6.0+pow(max(d,0.0),7.0)*0.16); }
	if(y>0.0&&!AT_CUBEMAP_PASS){ vec2 p=EYEDIR.xz/(y+0.22); float a=texture(noise_t,p*0.09+vec2(TIME*0.0016,0.0)).g*0.62+texture(noise_t,p*0.23-vec2(TIME*0.0022,0.0)).r*0.38; float b=texture(noise_t,p*0.09+vec2(TIME*0.0016+0.012,0.02)).g*0.62+0.19; float k=smoothstep(cover,cover+0.2,a); c=mix(c,mix(cloud,cloud_sh,clamp((b-a)*3.0+0.55,0.0,1.0)),k*smoothstep(0.0,0.14,y)*0.92);
		if(stars>0.0){ vec2 q=p*70.0; vec2 i=floor(q); float h=fract(sin(dot(i,vec2(12.98,78.23)))*43758.5); float s=smoothstep(0.35,0.0,length(fract(q)-0.5))*step(0.985,h); c+=s*stars*(0.6+0.4*sin(TIME*3.0+h*90.0))*(1.0-k); } }
	COLOR=c; }

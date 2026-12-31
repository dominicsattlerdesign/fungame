shader_type canvas_item;
uniform float k=0.0;
void fragment(){ vec2 p=(UV-0.5)*vec2(16.0,9.0); float a=atan(p.x,-p.y)+(1.0-k)*0.6; float s=abs(fract(a*5.0/6.2832+0.5)-0.5)*2.0; float r=length(p)*mix(1.0,1.75,s); float R=(1.0-k)*19.0; float m=smoothstep(R-0.05,R+0.05,r); float e=smoothstep(R+0.5,R+0.4,r)*m; COLOR=vec4(mix(vec3(0.09,0.10,0.25),vec3(1.0,0.82,0.35),e),m); }

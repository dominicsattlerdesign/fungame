vec3 lin(vec3 c){ return pow(max(c,vec3(0.0)),vec3(2.2)); }
vec3 tri_w(vec3 n){ vec3 b=pow(abs(n),vec3(6.0)); return b/(b.x+b.y+b.z); }
// Prozedurales Rauschen (ohne Textur): Wertrauschen und mehrere Oktaven davon
float hash3(vec3 p){ p=fract(p*0.3183099+vec3(0.1,0.17,0.13)); p*=17.0; return fract(p.x*p.y*p.z*(p.x+p.y+p.z)); }
float vnoise(vec3 x){ vec3 i=floor(x); vec3 f=fract(x); f=f*f*(3.0-2.0*f); return mix(mix(mix(hash3(i),hash3(i+vec3(1,0,0)),f.x),mix(hash3(i+vec3(0,1,0)),hash3(i+vec3(1,1,0)),f.x),f.y),mix(mix(hash3(i+vec3(0,0,1)),hash3(i+vec3(1,0,1)),f.x),mix(hash3(i+vec3(0,1,1)),hash3(i+vec3(1,1,1)),f.x),f.y),f.z); }
float fbm(vec3 p){ return vnoise(p)*0.53+vnoise(p*2.03+7.1)*0.27+vnoise(p*4.1+3.3)*0.14+vnoise(p*8.3)*0.06; }

vec3 lin(vec3 c){ return pow(max(c,vec3(0.0)),vec3(2.2)); }
vec3 tri_w(vec3 n){ vec3 b=pow(abs(n),vec3(6.0)); return b/(b.x+b.y+b.z); }

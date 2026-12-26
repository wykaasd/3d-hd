float hash12(vec2 p) {
	vec3 s=fract(p.xyx*vec3(.1031,.11369,.13787));
	s+=dot(s,s.yzx+19.19);
	return fract((s.x+s.y)*s.z);
}
float noise(vec2 v) {
	vec2 i=floor(v),f=fract(v);
	f=f*f*(3.-2.*f);
	return mix(mix(hash12(i),hash12(i+vec2(1.,0.)),f.x),mix(hash12(i+vec2(0.,1.)),hash12(i+1.),f.x),f.y);
}

// Differentiate a height in metres on the view-space surface. This also works
// on the unwrapped procedural quarters, whose glTFs carry no UV tangents.
vec3 from_height(vec3 p,vec3 n,float height){
	vec3 x=dFdx(p), y=dFdy(p);
	vec3 a=cross(y,n), b=cross(n,x);
	float det=dot(x,a);
	vec3 slope=dFdx(height)*a+dFdy(height)*b;
	float mag=length(slope);
	return normalize(n-sign(det)*slope/max(max(abs(det),mag*2.4),.0000001));
}

// Keep the same pigments and weather at all three settings. The inexpensive
// path uses bevels and interpolated mesh normals without differentiating a
// height field. Both higher settings limit the slope of tiny grit highlights.
vec3 surface_relief(vec3 p, vec3 n, float height, int quality) {
	if (quality == 0) return n;
	vec3 bumped = from_height(p,n,height);
	return normalize(mix(n,bumped,quality == 1 ? .72 : .84));
}

vec3 soften_pigment(vec3 pigment, float strength) {
	return mix(pigment,vec3(dot(pigment,vec3(.277,.596,.127))),strength);
}

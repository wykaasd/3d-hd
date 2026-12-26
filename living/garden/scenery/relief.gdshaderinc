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

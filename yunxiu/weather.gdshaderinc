uniform float clock;
uniform float dusk;
uniform vec3 lead;
const vec3 span=vec3(52.,30.,52.);

// Recenter a periodic rain volume at the actor. Only particles crossing the
// outside of the volume recycle. Camera turns reveal the same patch of air.
vec3 center_in_world(vec3 base,vec3 moving) {
	return base+mod(moving-base+.5*span,span)-.5*span;
}
float boundary(vec3 offset) {
	vec3 c=abs(offset)/span;
	return 1.-smoothstep(.404,.499,max(max(c.x,c.y),c.z));
}
float in_front(vec3 p,vec3 mark) {
	vec2 sep=p.xy*(mark.z/min(-.01,p.z))-mark.xy;
	return (1.-smoothstep(.65,1.61,length(sep)*.884))*step(mark.z,p.z);
}

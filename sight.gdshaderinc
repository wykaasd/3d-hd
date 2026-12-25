float sight_noise(vec2 pixel) {
	return fract(52.982*fract(dot(floor(pixel),vec2(.06711056,.00583715))));
}

float sight_mask(vec3 point,vec3 target) {
	float depth=-target.z;
	if(depth<.01 || point.z<target.z-.32) return 0.;
	vec2 offset=point.xy*depth/max(.01,-point.z)-target.xy;
	float radius=length(offset*vec2(.91,.83));
	float edge=1.-smoothstep(1.48,3.26,radius);
	float foreground=1.-smoothstep(.11,.41,-point.z/depth);
	return max(edge,foreground)*smoothstep(-.32,.12,point.z-target.z);
}

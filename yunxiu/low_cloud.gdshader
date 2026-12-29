shader_type fog;
// Local condensation along the water. Work in the world's XZ coordinates:
// the ripples, foam and stationary banks must never follow the camera.
uniform vec3 tint : source_color;
uniform float strength;
uniform float breeze;
float hash(vec2 p){
	vec3 j=fract(vec3(p.x,p.y,p.x)*vec3(.1031,.103,.0973));
	j+=dot(j,j.yzx+33.33);
	return fract((j.x+j.y)*j.z);
}
float puff(vec2 p){
	vec2 o=floor(p);
	vec2 uv=smoothstep(vec2(0.),vec2(1.),fract(p));
	return mix(mix(hash(o),hash(o+vec2(1.,0.)),uv.x),
		mix(hash(o+vec2(0.,1.)),hash(o+vec2(1.)),uv.x),uv.y);
}
void fog(){
	vec2 p=WORLD_POSITION.xz;
	float cycle=TIME*.078*breeze;
	float broad=puff(.57*p+vec2(-cycle,.37*cycle));
	float wisps=puff(p*1.413-vec2(.79*cycle,.093*cycle));
	float volume=smoothstep(.13,.826,broad*.692+wisps*.424);
	vec3 uv=UVW*2.-1.;
	float arc=max(1.-dot(uv,uv),0.);
	DENSITY=strength*arc*arc*volume;
	ALBEDO=tint;
	EMISSION=tint*.047*DENSITY;
}

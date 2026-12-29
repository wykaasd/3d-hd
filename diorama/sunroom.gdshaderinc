// Chamber daylight. Native spacing is 25 units per metre. Both surfaces
// and the air volume use this same projector on the north-facing plane.
uniform sampler3D transmission : filter_linear, repeat_disable;
uniform vec4 window_ray=vec4(.8,1.55,2.8,1.65);
uniform int shutter=0;
uniform float chamber=0.;
float band(float x,float w,float fuzz){
	return 1.-smoothstep(w,w+fuzz,abs(x));
}
float window_light(vec3 at,float fuzz){
	float h=(at.z+4.2)/window_ray.y;
	vec2 q=vec2(at.x+h*window_ray.x,at.y+h);
	float aperture=window_ray.w;
	vec2 offset=q-vec2(window_ray.z,2.52);
	float hard=band(offset.x,aperture-.06,.13+fuzz)*band(offset.y,1.28,.12+fuzz);
	float bars=1.;
	if(shutter==1){
		hard=1.-smoothstep(1.39,1.50+fuzz,length(offset));
		bars=1.-.7*band(abs(offset.x)-1.07,.043,.07+fuzz);
	}else if(shutter==3){
		hard=band(offset.x,aperture+.29,.26+fuzz)*band(offset.y,1.39,.13+fuzz);
		bars=1.-.86*band(offset.x+.51,.071,.087+fuzz);
	}else{
		if(shutter==2)hard=band(offset.x,aperture,.096+fuzz)*band(offset.y,.61,.13+fuzz);
		float x=abs(fract(offset.x/(shutter==4?.53:.43)+.5)-.5)*.43;
		float y=abs(fract(offset.y/.91+.5)-.5)*.91;
		float vertical=band(x,.031,.062+fuzz);
		float crossbar=band(y,.044,.058+fuzz);
		if(shutter==5)crossbar*=.44;
		bars=1.-.84*max(vertical,crossbar);
	}
	float fill=band(q.x+window_ray.z*.87,1.21,.28+fuzz)*band(q.y-2.46,1.11,.21+fuzz);
	float soft=1.-smoothstep(.36,3.37,length(offset));
	return (hard*bars+.16*soft+fill*(.105+bars*.17))*smoothstep(-.26,.095,h);
}
vec2 sun_reach(vec3 at,vec3 origin,vec3 extent){
	vec3 uv=(at-origin)/extent;
	float side=min(min(uv.x,1.-uv.x),min(uv.z,1.-uv.z));
	return textureLod(transmission,uv.xzy,0.).rg*smoothstep(.012,.088,side);
}

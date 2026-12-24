shader_type spatial;
render_mode cull_disabled;
varying vec3 spot;
varying vec3 pigment;
void vertex(){
	spot=VERTEX;
	pigment=COLOR.rgb;
}
float grain(vec3 point){
	vec3 seed=fract(point*.1031);
	seed+=dot(seed,seed.yxz+33.33);
	return fract((seed.x+seed.y)*seed.z);
}
void fragment(){
	vec3 base=pigment;
	float dirt=grain(floor(spot*31.));
	float fibre=grain(floor(spot*vec3(24.,3.,22.)));
	float wood=smoothstep(.04,.17,base.r-base.b);
	float streak=sin(spot.y*64.+sin(spot.x*4.3+spot.z*3.)*1.35);
	float wear=.84+dirt*.23+wood*(.12*fibre+.035*streak);
	float tint=.82+.18*smoothstep(.0,1.3,spot.y);
	ALBEDO=mix(base,vec3(dot(base,vec3(.31,.56,.13))),.13)*wear*tint;
	float paper=smoothstep(.80,.91,base.r)*(1.-smoothstep(.73,.91,base.b));
	EMISSION=paper*base*vec3(.21,.19,.12);
	ROUGHNESS=.89;
	SPECULAR=.18;
}

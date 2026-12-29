shader_type canvas_item;
render_mode unshaded;
// Beyond the last modeled ridge. Layered haze follows the camera bearing.
// All periods close at 360 degrees. The nearest mountains are real geometry.
uniform vec2 bearing=vec2(0.,1.);
uniform float pitch=0.;
uniform float wet=0.;
uniform vec3 haze:source_color=vec3(.63,.73,.82);
float seed(vec2 p){
	vec3 q=fract(vec3(p.xyx)*vec3(.1031,.1030,.0973));
	q+=dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
float wash(vec2 p){
	vec2 a=floor(p),u=smoothstep(vec2(.0),vec2(1.),fract(p));
	return mix(mix(seed(a),seed(a+vec2(1.,0.)),u.x),mix(seed(a+vec2(0.,1.)),seed(a+1.),u.x),u.y);
}
void fragment(){
	vec2 uv=floor(SCREEN_UV*vec2(712.,400.))/vec2(712.,400.);
	vec2 axis=normalize(bearing+vec2(bearing.y,-bearing.x)*(uv.x-.5)*1.119);
	float h=uv.y+pitch*1.14;
	vec3 light=mix(vec3(.728,.832,.885),vec3(.979,.919,.806),smoothstep(.011,.46,h));
	light=mix(light,vec3(.732,.812,.902),wet*.664);
	float cloud=wash(axis*7.3+vec2(2.34+TIME*.011,h*17.))*.636+
				wash(axis*13.46+vec2(1.39+TIME*.018,h*39.))*.311;
	light=mix(light,vec3(.992,.985,.916),.719*smoothstep(.423,.852,cloud));
	for(int i=0;i<3;i++){
		float band=float(i);
		vec2 p=axis*11.37+vec2(2.43,8.12)*band;
		float rim=.132+band*.145+.178*wash(p)+.057*wash(p*5.92)+.01*wash(p*66.22);
		float gap=h-rim;
		vec3 ridge=mix(vec3(.491,.673,.794),vec3(.294,.481,.596),.39*band);
		ridge*=.799+.21*wash(p*3.31+vec2(gap*.7,gap*3.5))+.041*wash(p*25.);
		float fog=smoothstep(-.06,.204,gap+.166*(cloud-.46));
		light=mix(light,mix(ridge,vec3(.811,.873,.92),fog),smoothstep(-.004,.004,gap)*(.64+.124*band));
	}
	vec3 user_light=COLOR.rgb;
	COLOR=vec4(mix(light*user_light,haze,.32+.22*wet),1.);
}

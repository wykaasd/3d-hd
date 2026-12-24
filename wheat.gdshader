shader_type spatial;
render_mode cull_disabled,unshaded;
uniform sampler2D grain : source_color, filter_linear_mipmap;
uniform vec4 climate;
void vertex(){
	VERTEX.y-=UV.y<.5?(.55*climate.x+.82*climate.z):0.;
	vec3 origin=MODEL_MATRIX[3].xyz;
	float wave=sin(origin.x*1.56-TIME*2.73+origin.z*.86);
	VERTEX.x+=pow(1.-UV.y,2.)*(wave*.111+.047*sin(TIME*4.6+origin.z*3.));
}
void fragment(){
	vec4 hue=texture(grain,UV);
	if(hue.a<.42) discard;
	vec3 crop=hue.rgb*COLOR.rgb;
	float value=dot(crop,vec3(.37,.53,.10));
	crop=mix(crop,vec3(.64,.88,.34)*value,max(climate.x,climate.y));
	crop=mix(crop,vec3(.71,.81,.92)*(.32+value),climate.z);
	ALBEDO=crop*mix(vec3(1.),vec3(.23,.32,.53),climate.w);
}

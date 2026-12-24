shader_type spatial;
render_mode cull_disabled,unshaded;
uniform sampler2D grain : source_color, filter_linear_mipmap;
void vertex(){
	vec3 origin=MODEL_MATRIX[3].xyz;
	float wave=sin(origin.x*1.56-TIME*2.73+origin.z*.86);
	VERTEX.x+=pow(1.-UV.y,2.)*(wave*.111+.047*sin(TIME*4.6+origin.z*3.));
}
void fragment(){
	vec4 hue=texture(grain,UV);
	if(hue.a<.42) discard;
	ALBEDO=hue.rgb*COLOR.rgb;
}

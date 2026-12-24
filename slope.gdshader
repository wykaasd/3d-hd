shader_type spatial;
uniform sampler2D soil : source_color,filter_linear_mipmap;
void vertex(){
	VERTEX.y+=smoothstep(-4.5,2.5,VERTEX.x)*.19;
}
void fragment(){
	ALBEDO=texture(soil,UV*vec2(.09375,.53125)+vec2(.01,.271875)).rgb*.88;
	ROUGHNESS=1.;
}

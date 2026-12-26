shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform sampler2D flow : filter_linear_mipmap,repeat_enable;
uniform float night;
void vertex(){
	VERTEX.z+=.06*sin(TIME*3.+VERTEX.x*5.+UV.y*10.);
}
void fragment(){
	// The meshed fall is quadratic in UV.y, so steady texture motion
	// accelerates down the face as the water clears the upper ledge.
	vec2 first=texture(flow,UV*vec2(.65,.47)-vec2(0.,TIME*.27)).rg;
	vec2 second=texture(flow,UV*vec2(.32,.82)+vec2(.044*first.y,-TIME*.48)).rb;
	float ribbon=.64*first.x+.38*second.x+.41*second.y+.39*first.y-.365;
	float foam=smoothstep(.67,.99,UV.y+.1*first.y);
	vec3 water=mix(vec3(.34,.57,.61),vec3(.94,.979,.946),clamp(ribbon+.32*foam,0.,1.));
	ALBEDO=water*mix(vec3(1.),vec3(.32,.41,.59),night);
	ALPHA=smoothstep(.0,.83,ribbon+.17+foam*.13)*smoothstep(.0,.14,min(UV.x,1.-UV.x)+.12*(first.y-.5));
}

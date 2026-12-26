shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
void vertex(){
	VERTEX.z+=.032*sin(TIME*2.2+VERTEX.x*5.+UV.y*8.);
}
void fragment(){
	float s=UV.x*20.+sin(UV.y*8.+TIME)*.22;
	float t=UV.y-.68*TIME;
	float drops=.52+.2*sin(s*4.5)+.14*sin(s*9.6+sin(t*16.))+.073*cos(s*11.1+t*4.);
	float ribbon=drops+.22*sin(t*18.+sin(s*2.2)*3.)+.11*cos(t*37.+s);
	ALBEDO=mix(vec3(.46,.68,.7),vec3(.973,.988,.941),clamp(ribbon+.19*smoothstep(.7,1.,UV.y),0.,1.));
	ALPHA=smoothstep(.06,.76,ribbon+.21)*smoothstep(.0,.11,min(UV.x,1.-UV.x)+.033*sin(s*7.+t*6.));
}

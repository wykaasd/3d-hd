shader_type spatial;
render_mode unshaded;
varying flat float life;
void vertex(){
	float t=fract(TIME*(.42+.77*INSTANCE_CUSTOM.x)+INSTANCE_CUSTOM.y);
	life=1.-smoothstep(.46,1.,t);
	float w=INSTANCE_CUSTOM.w*6.283+t*7.7;
	VERTEX*=life*(.641+.49*INSTANCE_CUSTOM.z);
	VERTEX.xz+=t*vec2(.207*sin(w),.133+.128*cos(w));
	VERTEX.y+=t*(.812+1.346*INSTANCE_CUSTOM.z);
}
void fragment(){
	ALBEDO=vec3(1.,.31,.036)*life;
	EMISSION=vec3(2.78,.977,.067)*life;
}

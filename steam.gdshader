shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform float phase;
varying float rise;
void vertex(){
	rise=fract(TIME*.42+phase);
	MODELVIEW_MATRIX=VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0],INV_VIEW_MATRIX[1],INV_VIEW_MATRIX[2],MODEL_MATRIX[3]);
	VERTEX.xy*=.39+.76*rise;
	VERTEX.xy+=vec2(sin(phase*8.+TIME*2.)*.155+rise*rise*.42,rise*1.64);
}
void fragment(){
	vec2 pos=UV-.5;
	ALBEDO=vec3(1.,.946,.808);
	ALPHA=.47*sin(3.14159*rise)*pow(1.-smoothstep(.01,.49,length(pos)),2.);
}

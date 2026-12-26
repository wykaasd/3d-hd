shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled;
#include "res://sight.gdshaderinc"
uniform float night = 0.;
uniform float removal = 0.;
varying float size;
void vertex() {
	size = length(MODEL_MATRIX[0].xyz);
	MODELVIEW_MATRIX = VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0]*size,INV_VIEW_MATRIX[1]*size,
		INV_VIEW_MATRIX[2]*size,MODEL_MATRIX[3]);
	VERTEX.z += .112;
}
void fragment() {
	if (removal>0. && sight_noise(FRAGCOORD.xy)<removal) discard;
	vec2 s = UV-.5;
	float hearth = step(3.,size);
	s.y *= 1. + hearth*.42;
	float q = dot(s,s);
	float fade = 1. - smoothstep(.08,.25,q);
	float strength = (.12+.108*night+.14*hearth) * fade / (1.+q*34.);
	ALBEDO = mix(vec3(1.,.56,.167),vec3(1.,.304,.04),hearth);
	ALPHA = strength;
}

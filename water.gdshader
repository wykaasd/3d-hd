shader_type spatial;
render_mode unshaded;
uniform sampler2D reflection : filter_linear;
uniform float night;
uniform float frost;
varying vec2 coord;
void vertex(){coord=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;}
void fragment(){
	float crest=sin(coord.y*23.+TIME*1.5+sin(coord.x*4.+TIME))*sin(coord.y*15.-TIME+coord.x);
	float edge=smoothstep(2.,3.3,abs(coord.x-3.5));
	vec2 uv=vec2(SCREEN_UV.x+.006*crest,1.-SCREEN_UV.y+.016*crest);
	vec3 sky=texture(reflection,uv).rgb;
	ALBEDO=mix(vec3(.107,.395,.43),sky,.43)+.047*crest+edge*vec3(.07,.15,.078)+smoothstep(.91,1.,crest)*.27;
	ALBEDO=mix(ALBEDO,vec3(.68,.81,.87),frost*(.29+.61*edge));
	ALBEDO*=mix(vec3(1.),vec3(.27,.44,.68),night);
}

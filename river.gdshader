shader_type spatial;
render_mode unshaded;
varying vec2 place;
void vertex(){place=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;}
void fragment(){
	float swell=sin(place.y*12.+sin(place.x*2.5+TIME)+TIME*1.5)*sin(place.x*1.93-place.y*18.+TIME*.54);
	float band=sin(place.y*5.4-place.x*.83+TIME*.65);
	float shore=1.-smoothstep(0.,2.,min(abs(place.x-89.),abs(place.x-99.)));
	ALBEDO=mix(vec3(.116,.323,.343),vec3(.31,.61,.557),.5+.23*swell+.14*band+shore*.4)+smoothstep(.91,1.,swell)*vec3(.75,.59,.41);
}

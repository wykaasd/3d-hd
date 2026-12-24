shader_type spatial;
render_mode unshaded;
uniform float night;
uniform float rain;
uniform float frost;
varying vec2 place;
void vertex(){place=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;}
void fragment(){
	float swell=sin(place.y*12.+sin(place.x*2.5+TIME)+TIME*1.5)*sin(place.x*1.93-place.y*18.+TIME*.54);
	float band=sin(place.y*5.4-place.x*.83+TIME*.65);
	float shore=1.-smoothstep(0.,2.,min(abs(place.x-89.),abs(place.x-99.)));
	ALBEDO=mix(vec3(.116,.323,.343),vec3(.31,.61,.557),.5+.23*swell+.14*band+shore*.4)+smoothstep(.91,1.,swell)*vec3(.75,.59,.41);
	vec2 cell=place*1.54;
	float ring=length(fract(cell)-.5)-fract(TIME*1.47+sin(dot(floor(cell),vec2(17.,43.))))*.44;
	ALBEDO+=rain*(1.-smoothstep(.0,.032,abs(ring)))*.17;
	ALBEDO=mix(ALBEDO,vec3(.65,.8,.91),frost*(.38+.52*shore));
	ALBEDO*=mix(vec3(1.),vec3(.19,.32,.57),night);
	float glint=pow(max(0.,cos(place.x*1.25+swell*.15)),14.);
	ALBEDO+=night*glint*max(0.,band)*vec3(.89,.38,.086);
}

shader_type spatial;
render_mode unshaded;
uniform float night;
uniform float rain;
uniform float frost;
varying vec2 place;
void vertex(){place=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;}
void fragment(){
	vec2 p=place;
	p+=.34*vec2(sin(p.y*.57+p.x*.3),cos(p.x*.83-p.y*.33))+.08*sin(3.*p+TIME*.31);
	float swell=sin(p.y*12.+sin(p.x*2.5+TIME)+TIME*1.5)*sin(p.x*1.93-p.y*17.+TIME*.54);
	float spec=sin(17.*p.y+p.x*4.6+2.4*sin(p.x*2.2-TIME)+1.1*TIME)*sin(5.3*p.x+22.*p.y-TIME);
	float motes=sin(.88*p.x+.46*p.y+TIME*.36)*sin(3.54*p.y+1.34*p.x+sin(.8*p.y+TIME));
	float band=sin(p.y*4.8-p.x*.83+TIME*.65);
	float wash=cos(place.y*.59+sin(place.x*.83))*sin(place.x*.64+sin(place.y*.74));
	float uv_dist=UV.y>3.5?UV.x:min(UV.x,1.-UV.x);
	float shore=1.-smoothstep(.01,.21,uv_dist+.006*swell);
	ALBEDO=mix(vec3(.078,.269,.294),vec3(.275,.584,.515),.49+.062*swell+.04*band+.119*wash+.11*motes+.086*spec+shore*.42)+smoothstep(.90,1.,swell)*vec3(.39,.38,.25)*max(0.,wash+.42);
	ALBEDO*=.79+.21*smoothstep(.01,.095,uv_dist);
	ALBEDO+=smoothstep(.83,.98,spec)*max(.0,motes+.28)*vec3(.84,.76,.57);
	float rim=sin(uv_dist*210.+band*1.6-TIME*1.1);
	ALBEDO+=vec3(.16,.22,.19)*smoothstep(.87,.99,rim)*shore*max(0.,swell+.22);
	vec2 cell=place*1.54;
	float ring=length(fract(cell)-.5)-fract(TIME*1.47+sin(dot(floor(cell),vec2(17.,43.))))*.44;
	ALBEDO+=rain*(1.-smoothstep(.0,.032,abs(ring)))*.17;
	ALBEDO=mix(ALBEDO,vec3(.65,.8,.91),frost*(.38+.52*shore));
	ALBEDO*=mix(vec3(1.),vec3(.19,.32,.57),night);
	float glint=pow(max(0.,cos(place.x*1.25+swell*.15)),14.);
	ALBEDO+=night*glint*max(0.,band)*vec3(.89,.38,.086);
}

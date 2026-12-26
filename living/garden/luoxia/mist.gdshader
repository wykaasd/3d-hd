shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled;
uniform float density=.4;
uniform vec3 mist_color : source_color = vec3(.93,.9,.84);
varying vec3 spot;
float rand_at(vec2 v){
	vec3 a=fract(v.xyx*vec3(.1031,.103,.0973));
	a+=dot(a,a.yzx+33.33);
	return fract((a.x+a.y)*a.z);
}
float cloud(vec2 p){
	vec2 i=floor(p),f=smoothstep(vec2(0.),vec2(1.),fract(p));
	return mix(mix(rand_at(i),rand_at(i+vec2(1.,0.)),f.x),mix(rand_at(i+vec2(0.,1.)),rand_at(i+1.),f.x),f.y);
}
void vertex(){spot=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
	vec2 p=vec2(spot.x+spot.z*.31,spot.z*.35+spot.y*2.)*.18;
	p.x-=TIME*.079;
	float pattern=cloud(p)*.63+cloud(p*2.9+vec2(0.,TIME*.056))*.25+.12*cloud(p*8.);
	float fade=1.-smoothstep(.15,1.,length(UV*2.-1.)+.16*pattern);
	ALBEDO=mist_color+pattern*.067;
	ALPHA=smoothstep(2.,8.,distance(CAMERA_POSITION_WORLD,spot))*smoothstep(.11,.79,pattern)*fade*density;
}

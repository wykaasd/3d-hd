shader_type spatial;
render_mode cull_disabled, unshaded, depth_draw_never;
uniform float night=0.;
uniform bool flat_pass=false;
uniform bool clay=false;
float dice(vec2 k){
	vec3 v=fract(k.xyx*vec3(.1031,.11369,.1213));
	v+=dot(v,v.yzx+19.19);
	return fract((v.x+v.y)*v.z);
}
float dash(vec2 p){
	vec2 cell=floor(p),t=smoothstep(vec2(0.),vec2(1.),fract(p));
	return mix(mix(dice(cell),dice(cell+vec2(1.,0.)),t.x),
		mix(dice(cell+vec2(0.,1.)),dice(cell+1.),t.x),t.y);
}
varying vec3 point;
void vertex(){
	float air=COLOR.r;
	float bend=smoothstep(-.219,.61,UV.y);
	float h=UV.y-TIME;
	VERTEX.z+=bend*(.036*sin(h*7.+UV2.x*11.3)+.066*cos(h*4.77+UV2.x*2.47));
	VERTEX.x+=bend*(.023+.059*air)*sin(h*6.11+UV2.x*3.71);
	point=VERTEX;
}
void fragment(){
	float air=COLOR.r;
	float body=COLOR.g;
	float rib=COLOR.b;
	float t=UV.y/UV2.y;
	// The 32 px/m lateral coordinate is stable in space. Downward motion
	// follows the mesh's parabolic flight, so each dash speeds up as it falls.
	float x=floor(UV2.x*32.)/32.;
	float flow=floor((UV.y-TIME)*36.)/36.;
	float wave=sin(flow*3.+x*2.7)*.022+sin(flow*9.+x*3.)*.011;
	float filament=dash(vec2((x+wave)*4.24,flow*2.65));
	float coarse=dash(vec2((x-wave*.85)*2.57,flow*1.338+.22));
	float streak=dash(vec2((x+wave)*12.716,flow*5.26+1.));
	float splash=dash(vec2(x*6.84,flow*23.2));
	float head=1.-smoothstep(-.21,.053,t);
	float impact=smoothstep(.748,.986,t+.116*(filament-.5));
	float edge=2.*min(UV.x,1.-UV.x);
	float breeze=.173*filament+.09*coarse+.106*streak-.151;
	float fringe=smoothstep(.0,.212,edge+breeze);
	float cloud=clamp(.35*filament+.193*coarse+.212*streak+.177*rib+.126*air+.078*splash,0.,1.);
	float foam=smoothstep(.557,.743,cloud+impact*(.154+.19*splash));
	float shimmer=smoothstep(.657,.714,.641*streak+.217*filament+.141*splash);
	float sun=.69+.26*coarse+.086*streak;
	vec3 shade=mix(vec3(.026,.102,.152),vec3(.103,.323,.363),cloud);
	vec3 foam_tone=mix(vec3(.358,.664,.692),vec3(.9,.986,.957),foam);
	vec3 water=mix(shade,foam_tone,smoothstep(.313,.612,cloud));
	water=mix(water,vec3(.893,.959,.958),.416*shimmer+.154*impact);
	water*=sun*(1.-head*.41);
	water=mix(water,vec3(.164,.439,.468),head*.4);
	vec3 tint=mix(vec3(.733,.883,.958),vec3(.058,.114,.215),night);
	ALBEDO=water*(flat_pass?vec3(1.):tint);
	float hole=smoothstep(.069,.312,cloud+.164*body-.138*air);
	float cut=1.-smoothstep(.78,1.,t)*smoothstep(.062,.569,.58-splash);
	ALPHA=fringe*hole*cut*clamp(.392+.344*cloud+.157*foam+.19*body-.14*air,.19,.953);
	if(clay){ALBEDO=vec3(.54,.58,.612)*sun;ALPHA=fringe*.715;}
}

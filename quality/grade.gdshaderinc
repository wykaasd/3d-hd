// Native depth of field, glow and tone mapping run in the 3D viewport.
uniform float night;
uniform float dusk;
uniform float urban=0.;
uniform float panorama = 0.0;
uniform float dialogue = 0.0;
uniform int finish_level=1;
uniform bool open_shade=false;
uniform sampler2D frame_tex : hint_screen_texture, repeat_disable, filter_nearest;
uniform float rain;
uniform float flakes;
uniform float seconds;
uniform bool storm;
float hash_cell(vec2 cell){
	vec3 seed=fract(cell.xyx*vec3(.1031,.11369,.13787));
	seed+=dot(seed,seed.yzx+19.19);
	return fract((seed.x+seed.y)*seed.z);
}
float fall(vec2 uv,float scale,float speed,bool snowing){
	vec2 pixel=uv*vec2(1280.,720.);
	float clock=seconds*speed;
	pixel.x+=snowing?sin(clock*.66+uv.y*4.)*11.+clock*4.:pixel.y*.21;
	pixel.y-=clock*(snowing?48.:775.);
	vec2 grid=pixel/(scale*(snowing?vec2(37.):vec2(25.,51.)));
	float seed=hash_cell(floor(grid));
	vec2 delta=fract(grid)-vec2(.13+.74*seed,.2+.6*fract(seed*41.));
	if(snowing) return (1.-smoothstep(.018,.068,length(delta)))*step(seed,flakes)*(.39+.43*seed);
	return (1.-smoothstep(.0,.034,abs(delta.x)))*(1.-smoothstep(.0,.28,abs(delta.y)))*step(seed,rain)*.46;
}
uniform float town=0.;
uniform float interior=0.;

void fragment(){
	vec2 coord=SCREEN_UV;
	float fringe=dialogue*smoothstep(.175,.47,length((coord-vec2(.5,.53))*vec2(1.32,1.)));
	vec3 scene=textureLod(frame_tex,coord,0.).rgb;
	scene*=1.-.112*smoothstep(.29,.71,length(coord-.5));
	if(rain>.001){
		float streaks=fall(coord,.82,1.,false);
		if(finish_level>0)streaks+=fall(coord,1.41,1.47,false);
		scene=mix(scene,vec3(.74,.88,1.),streaks*.62);
	}
	if(flakes>.001){
		float snow=fall(coord,.93,.75,true)+fall(coord,1.63,1.21,true);
		if(finish_level>0)snow+=fall(coord,2.46,1.7,true);
		scene=mix(scene,vec3(.95,.98,1.),snow);
	}
	if(storm) scene+=vec3(.11,.14,.19)*exp(-mod(seconds,13.7)*9.);
	COLOR=vec4(scene*(1.-fringe*.31),1.);
}

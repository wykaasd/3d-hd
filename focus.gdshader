shader_type canvas_item;
uniform float night;
uniform float dusk;
uniform float urban=0.;
uniform float panorama = 0.0;
uniform float dialogue = 0.0;
uniform sampler2D frame_tex : hint_screen_texture, repeat_disable, filter_linear_mipmap;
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
void fragment(){
	vec2 coord=SCREEN_UV;
	float blur=1.65*smoothstep(.752,.91,coord.y)+1.12*(1.-smoothstep(.185,.39,coord.y));
	float fringe=dialogue*smoothstep(.175,.47,length((coord-vec2(.5,.53))*vec2(1.32,1.)));
	blur+=fringe*1.65;
	vec3 scene=textureLod(frame_tex,coord,blur*(1.-panorama*.95)).rgb;
	if(urban>.01){
		vec3 flare=textureLod(frame_tex,coord,2.7).rgb;
		vec3 haze=textureLod(frame_tex,coord,4.5).rgb;
		scene+=urban*(max(flare-.61,vec3(0.))*.43+max(haze-.54,vec3(0.))*.29);
		float luma=dot(scene,vec3(.28,.58,.14));
		scene+=urban*mix(vec3(.012,.022,.046),vec3(.065,.032,-.005),smoothstep(.13,.73,luma));
		scene=mix(scene,(scene-.38)*1.04+.38,urban);
	}
	float shade=1.-.36*smoothstep(.34,.72,length(coord-.5));
	shade-=(.51-.23*urban)*smoothstep(.78,1.,coord.y)+.38*(1.-smoothstep(.0,.22,coord.y))*(1.-smoothstep(.15,.53,coord.x));
	scene=mix(scene,vec3(1.,.77,.48),.12*(1.-night)*(1.-smoothstep(.0,.7,coord.y)));
	scene=scene*vec3(.98,.975,1.)*shade+vec3(.029,.02,.033);
	vec3 lights=textureLod(frame_tex,coord,3.5).rgb;
	scene+=max(lights-vec3(.36,.26,.18),vec3(0.))*vec3(.7,.54,.41)*night;
	scene=mix(scene,scene*vec3(.75,.86,1.03)+vec3(.003,.01,.033),night*(1.-smoothstep(.27,.72,scene.r)));
	scene+=dusk*vec3(.087,.023,.013)*(1.-coord.y);
	if(rain>.001){
		float streaks=fall(coord,.82,1.,false)+fall(coord,1.41,1.47,false);
		scene=mix(scene,vec3(.74,.88,1.),streaks*.62);
	}
	if(flakes>.001){
		float snow=fall(coord,.93,.75,true)+fall(coord,1.63,1.21,true)+fall(coord,2.46,1.7,true);
		scene=mix(scene,vec3(.95,.98,1.),snow);
	}
	if(storm) scene+=vec3(.11,.14,.19)*exp(-mod(seconds,13.7)*9.);
	COLOR=vec4(scene*(1.-fringe*.31),1.);
}

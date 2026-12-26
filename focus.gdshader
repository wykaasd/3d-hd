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
uniform float town=0.;
uniform float interior=0.;

// Filter the remaining high-contrast stair steps and thin highlights in the 3D
// image. HUD and map are drawn on later canvas layers and stay pixel exact.
vec3 smooth_edges(vec2 uv,vec2 px,vec3 center){
	vec3 y=vec3(.299,.587,.114);
	float a=dot(textureLod(frame_tex,uv-px,0.).rgb,y);
	float b=dot(textureLod(frame_tex,uv+px*vec2(1.,-1.),0.).rgb,y);
	float c=dot(textureLod(frame_tex,uv+px*vec2(-1.,1.),0.).rgb,y);
	float d=dot(textureLod(frame_tex,uv+px,0.).rgb,y);
	float m=dot(center,y);
	float lo=min(m,min(min(a,b),min(c,d)));
	float hi=max(m,max(max(a,b),max(c,d)));
	if(hi-lo<max(.045,hi*.105))return center;
	vec2 line=vec2(c+d-a-b,a+c-b-d);
	float strength=min(abs(line.x),abs(line.y))+.035*(a+b+c+d)+.009;
	vec2 ray=px*clamp(line/strength,vec2(-5.),vec2(5.));
	vec3 inner=.5*(textureLod(frame_tex,uv+ray/6.,0.).rgb+textureLod(frame_tex,uv-ray/6.,0.).rgb);
	vec3 outer=.5*inner+.25*(textureLod(frame_tex,uv+ray*.5,0.).rgb+textureLod(frame_tex,uv-ray*.5,0.).rgb);
	float test=dot(outer,y);
	return mix(center,(test<lo||test>hi)?inner:outer,.78);
}
void fragment(){
	vec2 coord=SCREEN_UV;
	float blur=1.65*smoothstep(.752,.91,coord.y)+1.12*(1.-smoothstep(.185,.39,coord.y));
	float fringe=dialogue*smoothstep(.175,.47,length((coord-vec2(.5,.53))*vec2(1.32,1.)));
	blur*=.68-.12*town-.17*interior;
	blur+=fringe*1.25;
	float mip=blur*(1.-panorama*.95);
	vec3 scene=textureLod(frame_tex,coord,mip).rgb;
	// Resolve architectural edges on the 3D pass only. Text, ink panels
	// and the hand-painted insert are drawn above this layer.
	if(mip<.84)scene=mix(scene,smooth_edges(coord,SCREEN_PIXEL_SIZE,scene),(.81+.19*town)*(1.-smoothstep(.21,.84,mip)));
	if(urban>.01){
		vec3 flare=textureLod(frame_tex,coord,2.7).rgb;
		vec3 haze=textureLod(frame_tex,coord,4.5).rgb;
		scene+=urban*(max(flare-.61,vec3(0.))*.43+max(haze-.54,vec3(0.))*.29)*(1.-.25*town);
		scene+=town*.095*max(haze-.375,vec3(0.));
		float luma=dot(scene,vec3(.28,.58,.14));
		scene+=urban*mix(vec3(.012,.022,.046),vec3(.065,.032,-.005),smoothstep(.13,.73,luma));
		scene=mix(scene,(scene-.38)*1.04+.38,urban);
	}
	float shade=1.-(.245+.085*town)*smoothstep(.34,.72,length(coord-.5));
	shade-=(.29-.076*interior)*smoothstep(.81,1.,coord.y)+.26*(1.-smoothstep(.0,.22,coord.y))*(1.-smoothstep(.15,.53,coord.x));
	scene=mix(scene,vec3(1.,.81,.59),.078*(1.-night)*(1.-interior*.8)*(1.-smoothstep(.0,.7,coord.y)));
	scene=scene*vec3(.98,.975,1.)*shade+vec3(.029,.02,.033);
	vec3 lights=textureLod(frame_tex,coord,3.5).rgb;
	scene+=max(lights-vec3(.36,.26,.18),vec3(0.))*vec3(.7,.54,.41)*night;
	scene=mix(scene,scene*vec3(.75,.86,1.03)+vec3(.003,.01,.033),night*(1.-smoothstep(.27,.72,scene.r)));
	scene+=dusk*vec3(.058,.023,.013)*(1.-coord.y);
	{
		float grade=.74+.26*town;
		vec3 flame=textureLod(frame_tex,coord,2.2).rgb;
		float paper=max(0.,flame.r-max(flame.b*1.26,flame.g*.92)-.036);
		float spread=max(0.,lights.r-max(lights.b*1.1,lights.g*.96));
		scene+=grade*night*(paper+.72*spread)*vec3(.21,.153,.081);
		float light=dot(scene,vec3(.3,.59,.11));
		scene=mix(scene,vec3(light),.068+.085*interior+.058*rain);
		// Cooler shade, warm sunlit highlights, a gradual shoulder over paper and lamps.
		scene+=grade*(1.-night)*mix(vec3(-.014,.009,.029),vec3(.034,.016,-.011),smoothstep(.18,.75,light));
		scene+=(1.-urban)*(.048*max(lights-.44,vec3(0.))+.026*(scene-.35));
		vec3 excess=max(scene-.76,vec3(0.));
		scene-=grade*(excess-excess/(1.+3.15*excess));
	}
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

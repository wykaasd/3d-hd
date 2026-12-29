// Fit the focus ellipse to the projected soles and head at the active zoom.
uniform vec4 actor_plane = vec4(-2.,-2.,0.,0.);
uniform float night;
uniform float dusk;
uniform float urban=0.;
uniform float panorama = 0.0;
uniform float dialogue = 0.0;
uniform int finish_level=1;
uniform bool open_shade=false;
#ifdef PAPER_LITE
uniform sampler2D frame_tex : hint_screen_texture, repeat_disable, filter_linear;
#else
uniform sampler2D frame_tex : hint_screen_texture, repeat_disable, filter_linear_mipmap;
#endif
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

// World only, before lettering. Sample a cross at output resolution to
// distinguish a terrace on a diagonal from a flat, low-contrast surface.
vec3 ink_sample(vec2 uv){
	return textureLod(frame_tex,uv,0.).rgb;
}
vec3 smooth_edges(vec2 uv,vec2 px,vec3 center){
	vec3 weights=vec3(.299,.587,.114);
	vec2 dx=vec2(px.x,0.);
	vec2 dy=vec2(0.,px.y);
	vec3 north=ink_sample(uv-dy),south=ink_sample(uv+dy);
	vec3 east=ink_sample(uv+dx),west=ink_sample(uv-dx);
	float n=dot(north,weights),s=dot(south,weights);
	float e=dot(east,weights),w=dot(west,weights);
	float m=dot(center,weights);
	float lo=min(m,min(min(n,s),min(w,e)));
	float hi=max(m,max(max(n,s),max(w,e)));
	float span=hi-lo;
	if(span<max(.027,hi*.067)) return center;
	vec3 mean=(north+south+east+west)*.25;
	float subpixel=abs(dot(mean,weights)-m)/span;
	float detail=smoothstep(.14,.86,subpixel);
#ifdef PAPER_LITE
	// Five taps total and no screen mip chain on the light preset.
	return mix(center,mean,.08+.42*detail);
#else
	// The tangent follows the edge. Resolve thin roof trim and glints
	// separately when opposite gradients cancel at a one-pixel line.
	vec2 along=vec2(s-n,w-e);
	if(finish_level==2){
		// On roof corners and narrow latticework a 3x3 Sobel estimate
		// gives a steadier tangent than the four immediate neighbours.
		float nw=dot(ink_sample(uv-dx-dy),weights);
		float ne=dot(ink_sample(uv+dx-dy),weights);
		float sw=dot(ink_sample(uv-dx+dy),weights);
		float se=dot(ink_sample(uv+dx+dy),weights);
		along=.5*along+.25*vec2(sw+se-nw-ne,nw+sw-ne-se);
	}
	float length_max=max(abs(along.x),abs(along.y));
	vec3 color=center;
	if(length_max>span*.19){
		vec2 step_uv=px*(along/length_max);
		vec3 near_pair=.5*(ink_sample(uv-step_uv*.57)+ink_sample(uv+step_uv*.57));
		vec3 far_pair=.5*(ink_sample(uv-step_uv*1.48)+ink_sample(uv+step_uv*1.48));
		float probe=dot(far_pair,weights);
		float agree=1.-smoothstep(span*.18,span*.48,abs(probe-dot(near_pair,weights)));
		color=mix(center,mix(near_pair,far_pair,.32*agree),.77);
	}
	return mix(color,mean,.035+.41*detail);
#endif
}
// Gentle highlight rolloff keeps the detail of sunlit plaster, roofs and
// snow. Red lanterns retain their warmth as the landscape cools at night.
vec3 grade_landscape(vec3 color,vec2 coord){
	float y=dot(color,vec3(.251,.652,.097));
	float day=1.-night;
	vec3 shadow=vec3(.005,.014,.021);
	vec3 sunlight=vec3(.022,.012,-.004);
	color+=mix(shadow,sunlight,smoothstep(.16,.77,y))*day;
	// Lift diffuse midtones without bleaching white roofs or the painted sky.
	float fill=(open_shade ? .235 : .048)+.086*panorama;
	color+=max(vec3(0.),color*(1.-color))*mix(fill,.144,night);
	float chroma=max(color.r,max(color.g,color.b))-min(color.r,min(color.g,color.b));
	float wash=.055+.092*smoothstep(.19,.65,chroma)+.052*rain+.028*interior;
	color=mix(color,vec3(y),wash);
	color+=vec3(.008,.011,.016)*(1.-smoothstep(.06,.45,y));
	color+=dusk*vec3(.045,.018,.009)*(1.-coord.y);
	color=mix(color,color*vec3(.79,.90,1.01)+vec3(.011,.02,.043),
		night*(1.-smoothstep(.24,.64,color.r)));
	// A light edge shade leaves the foreground ground texture legible.
	color*=1.-(.082+.024*town)*smoothstep(.31,.72,length(coord-.5));
	vec3 over=max(color-.735,vec3(0.));
	return color-over+over/(1.+2.46*over);
}
void fragment(){
	vec2 coord=SCREEN_UV;
	vec2 delta=(coord-actor_plane.xy)/max(actor_plane.zw,vec2(.001));
	float actor=1.-smoothstep(.9,1.26,length(delta));
	float fringe=dialogue*smoothstep(.175,.47,length((coord-vec2(.5,.53))*vec2(1.32,1.)));
#ifdef PAPER_LITE
	vec3 sharp=ink_sample(coord);
	vec3 scene=mix(smooth_edges(coord,SCREEN_PIXEL_SIZE,sharp),sharp,actor*.9);
#else
	float blur=1.24*smoothstep(.774,1.,coord.y)+.97*(1.-smoothstep(.0,.257,coord.y));
	blur*=1.-actor;
	float mip=(blur*(1.-interior*.28)+fringe*.81)*(1.-panorama*.98);
	vec3 scene=textureLod(frame_tex,coord,mip).rgb;
	if(mip<.69)
		scene=mix(scene,smooth_edges(coord,SCREEN_PIXEL_SIZE,scene),(1.-actor*.93)*(1.-smoothstep(.14,.69,mip)));
	vec3 nearby=textureLod(frame_tex,coord,2.45).rgb;
	vec3 shimmer=max(nearby-vec3(.67,.66,.60),vec3(0.));
	scene+=shimmer*(.118+.105*urban);
	if (night>.001){
		vec3 lights=textureLod(frame_tex,coord,3.55).rgb;
		float amber=max(0.,nearby.r-max(nearby.b*1.18,nearby.g*.94)-.033);
		scene+=night*(max(lights-vec3(.32,.25,.18),vec3(0.))*vec3(.53,.39,.25)+amber*vec3(.19,.115,.05));
	}
#endif
	scene=grade_landscape(scene,coord);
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

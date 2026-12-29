shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, depth_draw_never, depth_test_disabled;
#include "res://diorama/sunroom.gdshaderinc"
uniform sampler2D screen : hint_screen_texture, filter_linear_mipmap, repeat_disable;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest, repeat_disable;
uniform float focus=26.;
uniform float width=19.;
uniform float lens=.90;
uniform float twilight=0.;
uniform float moon=0.;
uniform float haze=.06;
uniform float heat=1.;
uniform float inside=0.;
uniform float adapt=0.;
uniform int zone;
uniform float phase;
uniform bool lighting_enabled;
uniform sampler3D lamps : filter_linear, repeat_disable;
uniform sampler2DArray pigments : filter_linear_mipmap, repeat_enable;
uniform vec3 grid_origin;
uniform vec3 grid_extent;
uniform vec3 eye_point;
uniform vec4 openings[12];
uniform int opening_count;
float weather(vec2 p){
	return textureLod(pigments,vec3(p,7.),1.2).r;
}
// Closest approach between the visible ray and each sunlit column. Fade the
// far side at opaque depth so the beam can pass behind a roof or foreground.
float columns(vec3 pos,vec3 ray,float range){
	vec2 slant=zone==0?vec2(.36,-.61):vec2(.69,.284);
	vec2 slope=ray.xz+slant*ray.y;
	float inv=1./max(.01,dot(slope,slope));
	float amount=0.;
	for(int i=0;i<opening_count;i++){
		vec4 gap=openings[i];
		vec3 v=pos-gap.xyz;
		vec2 line=v.xz+slant*v.y;
		float k=dot(line,slope)*inv;
		float h=v.y-k*ray.y;
		float radius=gap.w*clamp(1.08-h*.046,.54,1.26);
		float d=length(line-slope*k)/radius;
		if(d<1. && k>-radius && k<range && h>-.92 && h<11.){
			float edge=(1.-smoothstep(.23,1.,d))*smoothstep(-radius,.76*radius,k);
			float shaft=smoothstep(-.92,.69,h)*(1.-smoothstep(6.,11.,h));
			float ray_id=(line.x*slope.y-line.y*slope.x)*sqrt(inv)/gap.w;
			float grain=weather(vec2(.41*ray_id+phase*.003,gap.z*.107));
			float streak=weather(vec2(2.6*ray_id+phase*.008,gap.x*.29));
			float filaments=.26+.92*smoothstep(.24,.765,grain)+.39*smoothstep(.29,.72,streak);
			amount+=edge*shaft*filaments;
		}
	}
	return amount;
}
float spray(vec3 pos,vec3 ray,vec3 centre,vec3 radius,float speed){
	vec3 d=(pos-centre)/radius;
	vec3 v=ray/radius;
	float t=max(.0,dot(d,v)/dot(v,v));
	vec3 at=d-v*t;
	float soft=1.-smoothstep(.07,1.,length(at));
	float curl=weather(at.xy*vec2(.49,.27)+centre.xy*.37+vec2(-.027,.045)*phase*speed);
	return soft*(.36+curl*.92);
}
void vertex() { POSITION=vec4(VERTEX.xy,1.,1.); }
float distance_at(vec2 uv, mat4 projection) {
	float d=texture(depth_tex,uv).r;
	vec3 ndc=vec3(uv,d)*2.-1.;
	if(!OUTPUT_IS_SRGB)ndc.z=d;
	vec4 pos=projection*vec4(ndc,1.);
	return -pos.z/pos.w;
}
void fragment(){
	vec2 uv=SCREEN_UV;
	float range=distance_at(uv,INV_PROJECTION_MATRIX);
	float depth=(range-focus)/width;
	vec2 q=uv-.5;
	float dusk=zone==0?0.:4.*moon*(1.-moon);
	float soft=smoothstep(.105,.46,abs(depth))*3.39 + smoothstep(.247,.51,abs(q.y))*1.66;
	float coc=soft*lens+adapt*1.24;
	if(zone==2)coc*=1.+.42*inside;
	vec3 col=textureLod(screen,uv,coc*.82).rgb;
	if(coc>.14){
		vec3 b=col;
		for(int i=0;i<10;i++){
			vec2 dir=vec2(cos(float(i)*2.4),sin(float(i)*2.4));
			b+=textureLod(screen,uv+dir*sqrt(float(i)+1.)*coc*vec2(.000387,.00069),coc*.75).rgb;
		}
		col=mix(col,b/11.,smoothstep(.14,.91,coc));
	}
	vec3 shine=textureLod(screen,uv,3.8).rgb;
	vec3 glow=textureLod(screen,uv,5.4).rgb;
	float shade=0.;
	for(int i=0;i<6;i++){
		float ang=float(i)*2.4;
		vec2 dir=vec2(cos(ang),sin(ang));
		vec2 delta=dir*vec2(.5625,1.)*(.005+.002*float(i));
		float diff=(range-distance_at(uv+delta,INV_PROJECTION_MATRIX))/width;
		shade+=smoothstep(.006,.024,diff)*(1.-smoothstep(.027,.099,diff));
	}
	col*=1.-shade*.049;
	col+=max(vec3(0),shine-.717)*.247+max(vec3(0),glow-.619)*.25;
	if(zone==2)col+=max(vec3(0),shine-.555)*vec3(.196,.143,.083)*(.27+.73*moon);
	float luma=dot(col,vec3(.25,.61,.14));
	float aqua=smoothstep(.08,.41,min(col.g,col.b)-col.r);
	col=mix(vec3(luma),col,.897-.061*aqua+.035*moon);
	col*=1.-.053*aqua;
	// Roll off highlights without clipping the honey colour in the windows.
	col=.985*col+.047*col*col-.393*max(vec3(0.),col-.65);
	col*=mix(vec3(1.),vec3(1.044,1.0,.949),heat);
	vec4 near_ray=INV_PROJECTION_MATRIX*vec4(q*2.,.55,1.);
	vec3 axis=mat3(INV_VIEW_MATRIX)*(near_ray.xyz/max(.0001,-near_ray.z));
	vec3 pos=CAMERA_POSITION_WORLD+axis*range;
	float distance_haze=smoothstep(.077,.859,depth)*haze;
	vec3 mist=mix(vec3(.477,.682,.746),vec3(.641,.744,.736),heat);
	col=mix(col,mist,distance_haze);
	// Sun breaks and low mist are anchored to world space. Hero depth stays sharp.
	float line=pos.x+pos.y*.697+pos.z*.335;
	float shafts=weather(vec2(line*.043+phase*.0012,phase*.0018+.24));
	float strand=weather(vec2(line*.214-phase*.0022,phase*.002+.92));
	float sunbeam=smoothstep(.276,.74,shafts)*(.63+.37*smoothstep(.154,.731,strand));
	float depth_amount=smoothstep(-.178,.427,depth)*.73+.164;
	float bright=1.-smoothstep(.2,1.35,uv.x*.91+uv.y*.4);
	float fade=chamber>.5?.08:zone==0?.6:1.;
	float backlight=(.28+.72*bright)*fade;
	col+=vec3(.11,.094,.071)*backlight*sunbeam*depth_amount*(1.-moon);
	float openings_light=columns(pos,axis,range);
	vec3 actor=pos-eye_point;
	float offset=dot(actor,axis)/dot(axis,axis);
	float silhouette=length(actor-offset*axis);
	openings_light*=.48+.52*smoothstep(.55,1.26,silhouette);
	vec3 shaft_color=mix(vec3(.269,.218,.116),vec3(.064,.104,.159),moon);
	shaft_color=mix(shaft_color,vec3(.43,.187,.059),dusk);
	col+=shaft_color*openings_light*fade*(1.-.62*col)*(1.-.6*inside);
	col+=vec3(.115,.082,.027)*backlight*max(.0,.96-uv.x*.89-uv.y)*(1.-moon);
	float lower=1.-smoothstep(-1.9,1.7,pos.y);
	float billow=weather(pos.xz*vec2(.045,.133)+vec2(.006,.0012)*phase);
	float mistmask=(.35+.65*billow)*lower*smoothstep(-.227,.341,depth);
	// Shallow vapour hugging both waterways. Test its height on the view
	// ray, and attenuate where the ray ends at a parapet or a passer-by.
	if(zone==2){
		float t=clamp((pos.y+.064)/min(axis.y,-.01),0.,range);
		vec3 water=pos-axis*t;
		float canal=1.-smoothstep(2.82,5.29,abs(water.z-31.37));
		float pool=(1.-smoothstep(2.16,3.32,abs(water.z-62.27)))*smoothstep(743.,877.,water.x*25.);
		float veil=weather(water.xz*vec2(.069,.246)+phase*vec2(-.013,.018));
		float vapour=max(canal,pool)*(.36+.64*veil)*smoothstep(.0,1.28,t+.18);
		col=mix(col,mix(vec3(.776,.875,.852),vec3(.36,.577,.73),moon),vapour*(.18+.09*moon));
	}
	if(zone>=3)col=mix(col,vec3(.51,.71,.8),mistmask*(zone==4?.32:.21));
	if(zone==3){
		float droplets=spray(pos,axis,vec3(464.,35.,300.)*.04,vec3(6.8,1.7,2.17),1.);
		droplets+=.82*spray(pos,axis,vec3(563.,34.,306.)*.04,vec3(2.72,1.53,1.72),1.19);
		droplets+=.58*spray(pos,axis,vec3(424.,124.,267.)*.04,vec3(2.3,.93,1.),1.24);
		droplets+=.64*spray(pos,axis,vec3(505.,90.,274.)*.04,vec3(2.1,1.,1.38),1.17);
		droplets+=.67*spray(pos,axis,vec3(819.,16.,315.)*.04,vec3(7.1,1.04,2.3),.51);
		droplets+=.46*spray(pos,axis,vec3(736.,13.,521.)*.04,vec3(6.76,.89,2.41),.42);
		col=mix(col,vec3(.786,.927,.953),min(.49,droplets*.42));
	}
	col*=1.-smoothstep(.11,.49,-depth)*.22;
	float warm_light=smoothstep(.45,.91,col.r)*smoothstep(.081,.44,col.r-col.b);
	col=mix(col,col*vec3(.488,.585,.88)+vec3(.026,.034,.063),twilight*(1.-moon*warm_light*.82));
	col+=moon*max(vec3(0.),shine-.51)*vec3(.267,.201,.093);
	float halation=max(0.,shine.r-.48)*smoothstep(.06,.32,shine.r-shine.b);
	halation+=max(0.,glow.r-.384)*smoothstep(.04,.245,glow.r-glow.b)*.81;
	col+=vec3(.24,.088,.016)*halation*(moon+dusk*.29);
	col+=vec3(.087,.024,.002)*dusk*smoothstep(-.26,.38,depth);
	vec2 scatter=vec2(0.);
	if(lighting_enabled && (moon>.001 || zone==0)){
		// Depth-bounded samples keep lantern glow on the correct side of roofs.
		vec3 cell=(pos-grid_origin)/grid_extent;
		vec3 stepv=axis*.342/grid_extent;
		for(int j=0;j<9;j++){
			vec3 at=cell-stepv*(float(j)-.49);
			scatter+=textureLod(lamps,at.xzy,0.).rg*(1.-float(j)*.0625);
		}
		scatter*=.172;
	}
	col+=(vec3(.56,.223,.058)*scatter.x+vec3(.057,.38,.469)*scatter.y)*((zone==2?.77:.59)*moon+(zone==0?.17:.0));
	float dark=1.-smoothstep(.011,.398,luma);
	col+=vec3(.014,.02,.036)*dark;
	vec3 atmosphere=mix(vec3(.835,.947,1.09),vec3(1.,.99,.96),smoothstep(.201,.81,luma));
	col*=mix(vec3(1.),atmosphere,(zone==0?.19:.56)*(1.-moon*.72));
	col+=vec3(.016,.024,.031)*smoothstep(.16,.46,depth)*moon;
	if(chamber>.5){
		// Integrate only from the first opaque surface back to the top of
		// the room. A character or a stair in front shortens the lit segment.
		float span=clamp((4.59-pos.y)/max(.08,-axis.y),0.,10.);
		float shafts_sum=0.;
		float drift=fract(52.982*fract(dot(FRAGCOORD.xy,vec2(.06711056,.00583715))));
		for(int j=0;j<14;j++){
			vec3 p=pos-axis*(span*(float(j)+drift)/14.);
			float ff=smoothstep(-.14,.28,p.y)*(1.-smoothstep(2.55,4.27,p.y));
			float bright_air=window_light(p,.13)*ff;
			if(bright_air>.008){
				vec2 direct=sun_reach(p,grid_origin,grid_extent);
				shafts_sum+=bright_air*dot(direct,vec2(.75,.25));
			}
		}
		shafts_sum*=span/14.;
		vec3 daybeam=mix(vec3(1.,.776,.462),vec3(.297,.553,.92),moon);
		daybeam=mix(daybeam,vec3(1.,.489,.193),sin(moon*3.14)*.48);
		float thin=weather((pos.xz+vec2(window_ray.x,-window_ray.y)*pos.y)*.13+phase*.002);
		col+=daybeam*shafts_sum*(.064+.026*thin)*(1.-moon*.39)*(1.-.76*col);
		float peak=max(shine.r,max(shine.g,shine.b));
		col+=max(vec3(0.),glow-.41)*vec3(.19,.145,.08)+shine*(.17*smoothstep(.46,.98,peak));
		float luminous=smoothstep(.15,.78,dot(col,vec3(.24,.615,.145)));
		col=mix(col*vec3(.862,.935,1.075)+vec3(.003,.009,.024),col*vec3(1.044,1.028,.978),luminous);
		col+=vec3(.021,.008,.003)*sin(moon*3.14);
	}
	col*=1.-(.68+.42*chamber)*dot(q,q);
	if(adapt>.001){
		float edge=smoothstep(.14,.81,length(q*vec2(1.21,1.)));
		col*=1.-adapt*(.11+.58*edge);
		col+=vec3(.104,.058,.027)*adapt*(1.-edge)*(1.-moon);
	}
	ALBEDO=col;
}

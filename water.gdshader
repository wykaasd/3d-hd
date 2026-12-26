shader_type spatial;
render_mode cull_disabled;
uniform bool mirrored=true;
uniform sampler2D reflection : filter_linear, repeat_disable;
uniform float night;
uniform float frost;
uniform float dusk;
uniform float cloud;
uniform float rain;
uniform float aspect=1.;
varying vec2 place;

void vertex(){
	place=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
}

#include "res://flow_noise.gdshaderinc"

void fragment(){
	float t=TIME;
	float footprint=max(length(dFdx(place)),length(dFdy(place)));
	float detail=1.-smoothstep(.035,.15,footprint);
	float bank=max(.0,3.26-abs(place.x-3.5));
	float reach=1.-smoothstep(5.,11.,abs(place.y));
	vec2 drift=place.yx-vec2(.56*t,.0);
	float deep=noise(place*.41+vec2(.0,.025*t));
	float braid=noise(drift*vec2(.48,.84)+deep);
	vec2 bent=drift+vec2(braid*.62,.22*deep+.28*braid);
	float wave=noise(bent*vec2(1.21,3.72)+vec2(0.,t*.21))-.5;
	float ripple=noise(bent*vec2(3.12,9.72)-vec2(.3*t,.18*t))-.5;
	float wash=sin(1.42*bent.x+2.06*bent.y+braid*4.7+.51*t);
	float flow=wave+.18*wash+detail*.56*ripple;
	float depth=smoothstep(.08,2.29,bank+.34*(deep-.5)+wave*.17);
	vec3 green=mix(vec3(.054,.316,.319),vec3(.13,.454,.426),deep);
	vec3 water=mix(vec3(.337,.553,.442),green,depth);
	float fresnel=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),3.);
	vec3 sky=mix(vec3(.68,.79,.82),vec3(1.,.73,.46),dusk);
	water=mix(water,sky,.064+.29*fresnel);
	water+=vec3(.053,.099,.097)*(flow+braid-.48);
	if(mirrored){
		vec2 uv=vec2((SCREEN_UV.x-.5)*aspect+.5,1.-SCREEN_UV.y);
		uv+=vec2(.0038*wash+.007*wave,.018*flow+.0028*(braid-.5))*(.66+.39*rain);
		vec2 pixel=.68/vec2(textureSize(reflection,0));
		vec3 tint=.25*(texture(reflection,uv+pixel).rgb+texture(reflection,uv-pixel).rgb
			+texture(reflection,uv+vec2(pixel.x,-pixel.y)).rgb+texture(reflection,uv+vec2(-pixel.x,pixel.y)).rgb);
		float edge=1.-smoothstep(.449,.497,max(abs(uv.x-.5),abs(uv.y-.5)));
		water=mix(water,tint*vec3(.94,.956,1.),edge*(.305+.16*fresnel));
	} else {
		// Reflect the local sky, retaining the shade under the bridge.
		water=mix(water,sky*(.74+.12*braid),.15+.13*fresnel);
	}
	// A short cross-current breaks up long lines when looking across the bridge.
	float cross_wave=noise(place*vec2(2.32,4.21)+vec2(braid-.09*t,-1.23*t));
	water+=vec3(.041,.069,.063)*(cross_wave-.5)*detail;
	float arch=1.-smoothstep(.55,1.95,abs(place.y-3.+.14*wash));
	float shore=1.-smoothstep(.0,.76,bank+.11*flow);
	water*=1.-.31*arch-.2*shore;
	// Short wakes where the waterwheel meets the race, advected downstream.
	vec2 from_wheel=place-vec2(.91,-1.56);
	float radius=length(from_wheel*vec2(1.4,.82));
	float train=sin(radius*14.-t*4.7+wave*3.);
	float wake=(1.-smoothstep(.09,1.89,radius))*smoothstep(-.4,.15,from_wheel.y);
	float foam=(1.-smoothstep(.037,.1+footprint,abs(bank-.23-.11*flow)))*smoothstep(.49,.87,braid);
	float sheen=.71*wave+.52*ripple+.086*wash+.57*(cross_wave-.5);
	float width=.056+.85*fwidth(sheen);
	float sun=smoothstep(.35-width*.42,.5+width,sheen)*smoothstep(.23,.73,braid);
	water+=vec3(.7,.88,.76)*(.23*foam+.44*wake*(.6+.37*train+.31*ripple))*detail;
	water+=mix(vec3(.86,.97,.9),vec3(1.,.68,.27),dusk)*sun*detail*(.6-.43*arch)*(1.-.82*cloud);
	water=mix(water,vec3(.49,.61,.67),cloud*.16);
	if(rain>.001){
		vec2 cell=place*1.63;
		vec2 id=floor(cell);
		float age=fract(t*(1.07+.26*hash12(id+5.))+hash12(id));
		float ring=abs(length(fract(cell)-.31-.38*vec2(hash12(id+2.),hash12(id+4.)))-age*.29);
		water+=rain*detail*(1.-smoothstep(.0,.041+footprint,ring))*(.156-.15*age)*smoothstep(.0,.11,age);
	}
	water=mix(water,vec3(.67,.81,.86)+braid*.045,frost*(.31+.59*(1.-depth)));
	water*=mix(vec3(1.),vec3(.26,.4,.63),night);
	water+=night*wake*vec3(.09,.053,.01)*(.54+flow);
	water=mix(water,sky*mix(vec3(.49),vec3(.12,.16,.26),night),.27*(1.-reach));
	ALBEDO=water*.20;
	EMISSION=water*.81;
	ROUGHNESS=1.;
	SPECULAR=0.;
}

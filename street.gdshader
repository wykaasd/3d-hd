shader_type spatial;
uniform sampler2D coverage : filter_linear_mipmap, repeat_disable;
uniform sampler2D shelter : filter_linear_mipmap, repeat_disable;
uniform float wet;
uniform float snow;
uniform float green;
varying vec2 place;
float rand_at(vec2 point){
	vec3 mixval=fract(point.xyx*vec3(.1031,.1030,.0973));
	mixval+=dot(mixval,mixval.yzx+33.33);
	return fract((mixval.x+mixval.y)*mixval.z);
}
float noise_at(vec2 pos){
	vec2 base=floor(pos);
	vec2 offset=smoothstep(vec2(0.),vec2(1.),fract(pos));
	return mix(mix(rand_at(base),rand_at(base+vec2(1.,0.)),offset.x),mix(rand_at(base+vec2(0.,1.)),rand_at(base+1.),offset.x),offset.y);
}
void vertex(){
	place=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
}
void fragment(){
	float coarse=noise_at(place*.66);
	float chips=noise_at(floor(place*27.)*.26);
	vec2 pos=place*vec2(.91,1.74)+.047*chips;
	pos.x+=rand_at(vec2(floor(pos.y),.5))*1.87;
	vec2 section=fract(pos);
	float line=min(min(section.x,1.-section.x),min(section.y,1.-section.y)*.55);
	float vein=rand_at(floor(pos));
	vec3 stone=mix(vec3(.375,.376,.385),vec3(.639,.598,.493),vein*.58+coarse*.42);
	float fleck=rand_at(floor(place*43.));
	stone+=.057*fleck+.045*rand_at(floor(place*12.))+.097*chips;
	stone*=.64+.36*smoothstep(.003,.031,line+chips*.018);
	stone+=.09*(1.-smoothstep(.009,.024,abs(section.y-.055)));
	stone=mix(stone,vec3(.285,.325,.155),.58*smoothstep(.49,.88,coarse+.24*chips)*(1.-smoothstep(.0,.056,line)));
	float amount=texture(coverage,(place-vec2(75.,-74.))/vec2(200.,150.)).r;
	float grain=rand_at(floor(place*7.))*.069+rand_at(floor(place*20.))*.062;
	float moss=sin(place.x*.87+sin(place.y*.92))*sin(place.y*.7+sin(place.x*1.53));
	vec3 meadow=mix(vec3(.208,.282,.154),vec3(.43,.428,.203),.53+moss*.26)+grain;
	float track=smoothstep(.34,.93,amount+moss*.09+(chips-.5)*.28);
	meadow*=.57+.52*coarse+.26*chips;
	float soil=smoothstep(.0,.34,amount)*(1.-smoothstep(.32,.86,amount));
	meadow=mix(meadow,vec3(.46,.372,.245)+.14*chips,.42*soil);
	vec2 court=place-vec2(182.,-10.);
	float ring=length(court);
	stone*=1.-.23*(1.-smoothstep(.04,.13,abs(ring-8.35)));
	stone+=.058*(1.-smoothstep(.07,.17,abs(ring-8.11)));
	meadow*=mix(vec3(1.),vec3(.66,1.15,.92),green);
	float shade=texture(shelter,(place-vec2(75.,-74.))/vec2(200.,150.)).r;
	stone=mix(meadow,stone*vec3(.855,.85,.845),track);
	stone*=1.-.67*shade;
	stone*=.87+.13*smoothstep(.83,.98,amount);
	float patches=noise_at(place*.32+TIME*.009)*.45+noise_at(place*1.85+vec2(sin(TIME)*.075,0.))*.34+chips*.21;
	stone*=mix(.74,.99,smoothstep(.21,.58,patches));
	float pool=wet*smoothstep(.49,.73,coarse*.68+chips*.2+patches*.12)*track;
	stone*=1.-.29*wet;
	stone=mix(stone,vec3(.36,.52,.63)+.19*chips,pool);
	float cover=snow*clamp(.82+(coarse-.3)*1.4+chips*.19-.38*track,.12,1.);
	ALBEDO=mix(stone,vec3(.74,.79,.90)+fleck*.05,cover);
	ROUGHNESS=1.-.89*pool;
	SPECULAR=.08+.74*pool;
}

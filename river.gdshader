shader_type spatial;
uniform sampler2D reflection : filter_linear, repeat_disable;
uniform float aspect = 1.;
uniform float reflected = 0.;
uniform float night;
uniform float rain;
uniform float frost;
uniform float cloud;
uniform float dusk;
varying vec2 place;
void vertex(){place=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;}

float hash12(vec2 p) {
	vec3 s=fract(p.xyx*vec3(.1031,.11369,.13787));
	s+=dot(s,s.yzx+19.19);
	return fract((s.x+s.y)*s.z);
}
float noise(vec2 v) {
	vec2 i=floor(v),f=fract(v);
	f=f*f*(3.-2.*f);
	return mix(mix(hash12(i),hash12(i+vec2(1.,0.)),f.x),mix(hash12(i+vec2(0.,1.)),hash12(i+1.),f.x),f.y);
}
void fragment(){
	// Flow is parameterised along the channel, across its curved banks.
	float t=TIME;
	bool stream=UV.y<2.5;
	bool lake=UV.y>3.5;
	float lateral=lake?UV.x*30.:UV.x*12.;
	float wet_edge=lake?lateral:min(UV.x,1.-UV.x)*12.;
	float shore=max(0.,wet_edge-.55);
	// The western channel and the two eastern sheets overlap. Use the
	// same world-space flow coordinates at both mouths, with no false bank.
	float bend=104.+18.*smoothstep(41.,76.,place.y);
	float join=(1.-smoothstep(bend+1.,bend+14.,place.x))*smoothstep(26.,34.,place.y);
	shore=mix(shore,5.,join*smoothstep(bend-10.,bend-4.,place.x));
	vec2 p=vec2(stream?place.y+62.:place.x+(lake?18.:0.),lateral);
	p=mix(p,vec2(place.y+62.,place.x-bend+6.),join);
	vec2 moving=p-vec2(t*.49,0.);
	float scale=max(length(dFdx(place)),length(dFdy(place)));
	float close=1.-smoothstep(.065,.34,scale);
	float medium=1.-smoothstep(.15,.68,scale);
	float broad=noise(place*.21+vec2(.016*t,.0));
	float wash=noise(moving*vec2(.31,.65)+broad);
	vec2 swell=p+vec2(1.3*wash,.73*broad+.45*wash);
	float bow=sin(1.96*swell.x+3.6*swell.y-t*.8+sin(swell.x*.89-t*.19));
	float wave=noise(swell*vec2(.88,3.5)-vec2(.37*t,.52*t))-.5;
	float ripple=noise((swell+.058*bow)*vec2(2.76,6.7)+vec2(-.68*t,-.8*t))-.5;
	float breeze=noise((place+vec2(.04*bow,.073*wave))*vec2(4.76,9.4)+vec2(-.84*t,-.8*t))-.5;
	float crest=medium*wave+close*(ripple*.54+breeze*.38)+bow*.13;
	float depth=smoothstep(.21,3.7,shore+1.05*(wash-.5));
	vec3 emerald=mix(vec3(.049,.327,.323),vec3(.146,.496,.449),broad);
	vec3 water=mix(vec3(.391,.629,.478),emerald,depth);
	water+=vec3(.049,.093,.088)*(wash-.5)+vec3(.089,.13,.129)*crest;
	vec3 sky=mix(vec3(.69,.8,.795),vec3(1.,.655,.39),dusk);
	float fresnel=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),3.);
	water=mix(water,sky,.084+.26*fresnel);
	if (reflected>.001){
		vec2 offset=vec2(.005*bow+.011*wave+.007*ripple,.027*crest+.007*(wash-.5))*(.55+.42*rain);
		vec2 uv=vec2((SCREEN_UV.x-.5)*aspect+.5,1.-SCREEN_UV.y)+offset;
		vec2 pitch=vec2(.00098,.00275);
		vec3 mirror=.25*(texture(reflection,uv+pitch).rgb+texture(reflection,uv-pitch).rgb+texture(reflection,uv+vec2(pitch.x,-pitch.y)).rgb+texture(reflection,uv+vec2(-pitch.x,pitch.y)).rgb);
		float fade=1.-smoothstep(.45,.5,abs(uv.x-.5));
		water=mix(water,mix(mirror,mirror*vec3(.9,.94,1.),.6),reflected*fade*(.258+fresnel*.24));
	}
	// Broken sun streaks and wakelets widen and soften with distance.
	float sheen=wave+.44*ripple+.09*bow+.46*breeze;
	float feather=.085+.63*fwidth(sheen);
	float glint=smoothstep(.43-feather*.37,.55+feather,sheen)*smoothstep(.32,.78,wash);
	float border=abs(shore-.34-.084*bow-.107*wave);
	float foam=(1.-smoothstep(.012,.06+scale,border))*smoothstep(.48,.82,wash)*medium;
	float trail=UV2.x+.076*bow+.11*wave;
	float wake=(1.-smoothstep(.015,.113+scale,abs(trail-.36))) * smoothstep(.02,.39,crest+.17)*medium;
	water+=(glint*.392*close+foam*.25+wake*.154)*(1.-.83*cloud)*mix(vec3(.96,1.,.93),vec3(1.,.69,.25),dusk);
	water*=mix(.66,1.,smoothstep(.0,.72,shore))*(1.-.475*UV2.x);
	water=mix(water,vec3(.62,.74,.81),cloud*.12);
	if (rain>.001) {
		vec2 cell=place*1.48;
		vec2 id=floor(cell);
		float age=fract(t*(1.04+.35*hash12(id+5.))+hash12(id));
		vec2 centre=vec2(hash12(id+2.),hash12(id-1.))*.33+.335;
		float radius=length(fract(cell)-centre)-age*.31;
		water+=rain*close*(1.-smoothstep(.0,.034+scale,abs(radius)))*(.16-.15*age)*smoothstep(.0,.13,age);
	}
	water=mix(water,vec3(.64,.8,.86)+.06*wash,frost*(.38+.52*(1.-depth)));
	water*=mix(vec3(1.),vec3(.25,.36,.61),night);
	water+=night*UV2.y*max(.0,.19+crest)*vec3(.82,.37,.109);
	ALBEDO=water*.23;
	EMISSION=water*.78;
	ROUGHNESS=1.;
	SPECULAR=0.;
}

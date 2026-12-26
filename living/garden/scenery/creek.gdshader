shader_type spatial;
render_mode unshaded, cull_disabled;

uniform bool mirrored=true;
uniform sampler2D reflection : filter_linear, repeat_disable;
uniform sampler2D grain : filter_linear_mipmap, repeat_enable;
uniform float rain;
varying vec2 place;

void vertex() {
	place = (MODEL_MATRIX*vec4(VERTEX,1.)).xz;
}

float seed(vec2 p) {
	vec3 h = fract(p.xyx * vec3(.1031,.103,.0973));
	h += dot(h,h.yzx+33.33);
	return fract((h.x+h.y)*h.z);
}

void fragment() {
	float bank = -7.85+.44*sin(place.y*.57)+.18*cos(place.y);
	float across = place.x-bank;
	float path = place.y-.51*TIME;
	vec3 current = texture(grain,vec2(across*.23,path*.185)).rgb;
	vec3 eddy = texture(grain,place*vec2(.21,.465)-vec2(.036,.167)*TIME).rgb;
	float phase = place.y*9.2-3.02*TIME+current.g*6.7+sin(place.x*3.35);
	float wave = sin(phase)*.57 + sin(phase*1.85+6.*eddy.g)*.29;
	float shallow = smoothstep(.34,1.29,abs(across)+.14*(current.g-.5));
	float crest = smoothstep(.72,1.,wave+.36*(eddy.b-.42));
	float fleck = smoothstep(.54,.84,current.g)*smoothstep(.42,.8,eddy.g);
	vec3 aqua = mix(vec3(.11,.302,.34),vec3(.303,.591,.54),.23+.65*shallow+.22*current.b);
	vec2 drift = vec2((current.g-.5)*.013+.002*wave,.004*wave+(eddy.g-.5)*.017);
	vec2 uv = vec2(SCREEN_UV.x,1.-SCREEN_UV.y)+drift;
	vec3 sky = mix(vec3(.43,.58,.56),vec3(.68,.77,.79),current.g);
	vec3 glint = mirrored ? texture(reflection,clamp(uv,vec2(.002),vec2(.998))).rgb : sky;
	vec3 water = mix(aqua,glint,.422-.162*shallow);
	water += vec3(.021,.049,.049)*(wave+.82*(eddy.g-.5));
	water += vec3(.36,.351,.285)*(crest*(.38+.48*current.g)+fleck*.27);
	float splash = length((place-vec2(-7.53,-5.39))*vec2(1.,.81));
	float foam = 1.-smoothstep(.126,.96,splash+.26*(current.b-.35)+.119*wave);
	float ripple = smoothstep(.63,.98,sin(splash*17.-4.9*TIME+2.17*eddy.g));
	water = mix(water,vec3(.866,.929,.898),foam*(.64+.38*eddy.b));
	water += vec3(.178,.228,.223)*ripple*(1.-smoothstep(.42,1.77,splash));
	if (rain > .01) {
		vec2 grid = place*1.38;
		float phase_drop = seed(floor(grid));
		vec2 center = vec2(phase_drop,fract(phase_drop*41.2))*.28+.36;
		float age = fract(TIME*1.38+phase_drop*4.21);
		float dist = length(fract(grid)-center)-age*.347;
		float ring = 1.-smoothstep(.0,.012+fwidth(dist),abs(dist));
		water = mix(water,water*vec3(.86,.93,1.02),rain);
		water += vec3(.213,.242,.257)*rain*ring*(1.-age);
	}
	ALBEDO = water;
}

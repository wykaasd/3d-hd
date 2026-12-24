shader_type canvas_item;
render_mode unshaded;

// Light, dry paper and five thin washes of distant, mist-shrouded peaks.
float hash(vec2 p) {
	vec3 v = fract(p.xyx * vec3(0.1031, 0.1030, 0.0973));
	v += dot(v, v.yxz + 33.33);
	return fract((v.x + v.y) * v.z);
}

float noise_at(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 w = f*f*(3.0-2.0*f);
	return mix(mix(hash(i), hash(i + vec2(1., 0.)), w.x),
			   mix(hash(i + vec2(0., 1.)), hash(i+1.), w.x), w.y);
}

float ink(vec2 p) {
	return 0.56*noise_at(p) + 0.26*noise_at(p*2.3+6.) +
		   0.13*noise_at(p*5.1+2.) + 0.05*noise_at(p*10.9);
}

void fragment() {
	vec2 p = UV;
	float fiber = hash(floor(FRAGCOORD.xy)) - 0.5;
	float wash = ink(p*vec2(15., 10.)) - 0.5;
	float grain = ink(p*vec2(180., 180.)) - 0.5;
	vec3 paper = vec3(0.984, 0.968, 0.915);
	float edges = pow(abs(p.x-0.5)*2., 1.9);
	vec3 c = paper - vec3(0.04,0.07,0.09) * (0.62*edges + 0.21 + 0.44*wash);
	vec2 sun_pos = vec2(0.737,0.145);
	float r = length((p - sun_pos) * vec2(1.77778, 1.0));
	c = mix(c, vec3(0.875,0.377,0.210), (1.0-smoothstep(.051,.053,r+grain*.001)) *
		clamp(1.1-3.8*p.y+wash*.35,0.,1.));
	float mist = ink(p*vec2(9., 40.)) - 0.5;
	for (int i=0; i<5; i++) {
		float layer = float(i);
		float edge = pow(abs(p.x-.5)*2., 1.48);
		float ridge = ink(vec2(p.x*20. + 12.6*layer, layer*2.7+0.3*p.y));
		float height = 0.325-0.175*edge + layer*0.081 + (ridge-.5)*0.245;
		float y = p.y - height + grain*.005 + wash*.01;
		float fade = 1.0-smoothstep(.005,.186,y+mist*.09);
		float ink_weight = (0.073+layer*.042) * (.52 + edge*.77) * (1.0+grain*.4+wash*.45);
		vec3 color = mix(vec3(.44,.52,.5),vec3(.05,.246,.237),layer*.22);
		c = mix(c, color, ink_weight * smoothstep(-.0008,.002,y) * fade);
	}
	c = mix(c,paper, smoothstep(.56,.80,p.y+mist*.047));
	c += fiber*.032 + grain*.022 + wash*.027;
	COLOR = vec4(c,1.);
}

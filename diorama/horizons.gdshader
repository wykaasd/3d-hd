shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
uniform float layer;
uniform float night;
uniform float clock_time;
varying vec3 landscape;
varying float light;

float hash21(vec2 p) {
	vec3 q = fract(p.xyx * vec3(.1031,.11369,.13787));
	q += dot(q, q.yzx + 19.19);
	return fract((q.x + q.y)*q.z);
}
float mist(vec2 p) {
	vec2 i = floor(p);
	vec2 f = smoothstep(vec2(0.),vec2(1.),fract(p));
	return mix(mix(hash21(i),hash21(i+vec2(1.,0.)),f.x),
		mix(hash21(i+vec2(0.,1.)),hash21(i+1.),f.x),f.y);
}
void vertex() {
	landscape = VERTEX * 25.;
	// Two-sided mountain ridges are lit from the west.
	vec3 n = NORMAL;
	if (n.z < 0.) n = -n;
	light = max(0., dot(n, vec3(-.69,.68,.24)));
}
void fragment() {
	float dusk = sin(3.14159*night);
	float y = landscape.y;
	vec2 uv = vec2(landscape.x + landscape.z*.28 - clock_time*3.1,y);
	float drift = mist(uv * vec2(.0038,.022));
	float bank = mist(uv * vec2(.011,.049) + drift*.54 + vec2(clock_time*.015,0.));
	float veil = smoothstep(.25,.83,drift*.61 + bank*.39);
	vec3 haze = mix(vec3(.92,.92,.80),vec3(.72,.85,.87),smoothstep(58.,298.,y));
	vec3 col;
	if (layer < .5) {
		float sky = smoothstep(-90.,530.,y+drift*50.);
		col = mix(vec3(1.,.84,.65),vec3(.42,.73,.84),sky);
		col = mix(col,vec3(1.,.96,.86),veil*.63);
		col += vec3(.25,.17,.10)*exp(-length((landscape.xy-vec2(280.,243.))/156.));
	} else {
		vec3 base = COLOR.rgb;
		float range = 1.-smoothstep(.06,4.4,layer);
		float depth = smoothstep(20.,72.,-VERTEX.z);
		float sun = .70+light*.47+drift*.12;
		base *= vec3(sun,sun*.93+.06,sun*.86+.14);
		float level = 12.+range*212.+drift*44.;
		float shelf = 1.-smoothstep(level-78.,level+88.,y+bank*24.);
		float air = .024+range*.49+depth*.095;
		air += (.062+range*.30)*shelf*(.74+veil);
		air += smoothstep(.5,.93,veil)*(.10+range*.29)*shelf;
		col = mix(base,haze,min(.94,air));
	}
	col = mix(col,col*vec3(1.03,.74,.73)+vec3(.10,.018,.022),dusk*.72);
	col = mix(col,col*vec3(.22,.36,.55)+vec3(.023,.035,.06),night);
	if (COLOR.r>.96 && COLOR.g>.61 && COLOR.b<.42)
		col=mix(col,vec3(1.,.71,.24),.27+night*.72);
	ALBEDO = OUTPUT_IS_SRGB ? col : pow(max(vec3(0.),col),vec3(2.2));
}

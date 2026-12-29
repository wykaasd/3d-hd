shader_type spatial;
render_mode cull_disabled, world_vertex_coords, unshaded;

uniform bool grass;
uniform vec4 climate;
uniform bool airborne;
uniform bool overview;
uniform float wind_time;
varying vec3 color;

void vertex() {
	vec4 seed = INSTANCE_CUSTOM;
	vec3 root = MODEL_MATRIX[3].xyz;
	vec3 offset = VERTEX-root;
	float t = seed.x;
	float phase = seed.z*TAU;
	float wave = sin(root.x*.38+root.z*.23-wind_time*1.64);
	if (grass) {
		color = mix(vec3(.305,.459,.203),vec3(.74,.502,.205),t*.6+seed.y*.39);
		VERTEX.x += offset.y*offset.y*(.103*wave+.066*sin(phase+wind_time*2.22));
	} else {
		color = mix(vec3(.94,.73,.19),vec3(1.,.424,.058),smoothstep(0.,.48,t));
		color = mix(color,vec3(.87,.089,.06),smoothstep(.45,.88,t));
		if (airborne) {
			// Drift down in a corkscrew, rolling around the midrib as each
			// leaf catches a different gust. Fade in/out by folding at the tips.
			float fall = fract(wind_time*(.112+.086*seed.w)+seed.y);
			float swing = fall*TAU*1.61+phase;
			float roll = swing*2.01+wave;
			offset.xy = mat2(vec2(cos(roll),sin(roll)),vec2(-sin(roll),cos(roll)))*offset.xy;
			offset.xz = mat2(vec2(cos(swing),sin(swing)),vec2(-sin(swing),cos(swing)))*offset.xz;
			VERTEX = root + offset*smoothstep(0.,.07,min(fall,1.-fall));
			VERTEX.x += cos(swing)*.61+fall*1.6-.62+wave*.21;
			VERTEX.z += sin(swing)*.68+wave*.18;
			VERTEX.y += (1.-fall)*(5.+seed.z*2.)+.22+.13*sin(roll);
			color *= .91+.18*cos(roll);
		} else {
			color *= .66+.30*seed.w;
		}
	}
	color = mix(color,grass ? vec3(.42,.64,.20) : vec3(1.,.73,.81),climate.x);
	color = mix(color,vec3(.29,.51,.13),climate.y);
	color = mix(color,vec3(.88,.92,.98),climate.z);
	color *= COLOR.rgb*mix(vec3(1.),vec3(.41,.47,.65),climate.w);
	if (overview || distance(CAMERA_POSITION_WORLD,root)>47.) VERTEX = root;
}

void fragment() {
	ALBEDO = OUTPUT_IS_SRGB ? color : pow(max(color,vec3(0.)),vec3(2.2));
}

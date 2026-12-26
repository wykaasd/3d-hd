shader_type spatial;
render_mode cull_disabled,unshaded,alpha_to_coverage;
uniform sampler2D grain : source_color, filter_linear_mipmap, repeat_disable;
uniform vec4 climate;
uniform vec2 sky_light;
varying float wind;
void vertex(){
	VERTEX.y-=UV.y<.5?(.55*climate.x+.82*climate.z):0.;
	vec3 origin=MODEL_MATRIX[3].xyz;
	wind=sin(origin.x*.92-TIME*1.83+origin.z*.64);
	float wave=wind*.78+.35*sin(origin.x*1.56-TIME*2.73+origin.z*.86);
	VERTEX.x+=pow(1.-UV.y,2.)*(wave*.092+.032*sin(TIME*3.5+origin.z*3.));
}
void fragment(){
	// Suppress isolated awns and keep the many overlapping cards cheap.
	// Clamp at the sheet boundary so stem colours cannot wrap onto the tips.
	vec4 hue=texture(grain,UV,.27);
	ALPHA=hue.a;
	ALPHA_SCISSOR_THRESHOLD=.44;
	ALPHA_ANTIALIASING_EDGE=.29;
	ALPHA_TEXTURE_COORDINATE=UV*vec2(textureSize(grain,0));
	vec3 crop=hue.rgb*COLOR.rgb;
	float value=dot(crop,vec3(.37,.53,.10));
	crop=mix(crop,vec3(.64,.88,.34)*value,max(climate.x,climate.y));
	crop=mix(crop,vec3(.71,.81,.92)*(.32+value),climate.z);
	float top=1.-smoothstep(.08,.91,UV.y);
	crop*=mix(vec3(.57,.63,.66),vec3(1.03,1.,.91),top);
	crop+=vec3(.074,.051,.015)*top*(.48+.52*wind)*(1.-climate.z);
	crop=mix(crop,vec3(dot(crop,vec3(.31,.57,.12))),.09+.19*sky_light.y);
	crop*=mix(vec3(1.),vec3(1.12,.82,.71),sky_light.x)*(1.-.21*sky_light.y);
	ALBEDO=crop*mix(vec3(1.),vec3(.23,.32,.53),climate.w);
}

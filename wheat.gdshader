shader_type spatial;
render_mode cull_disabled,alpha_to_coverage,diffuse_lambert,specular_disabled;
uniform sampler2D grain : source_color, filter_nearest_mipmap, repeat_disable;
uniform vec4 climate;
uniform vec2 sky_light;
varying float wind;
varying float patch;
void vertex(){
	vec3 origin=MODEL_MATRIX[3].xyz;
	patch=.51+.31*sin(origin.x*.921+origin.z*.75)+.18*sin(origin.x*.429+origin.z*1.71);
	float span=length(MODEL_MATRIX[0].xyz);
	float size=length(MODEL_MATRIX[1].xyz);
	float dx=sin(origin.x*109.35+origin.z*416.1);
	float dz=cos(origin.z*132.14+origin.x*101.32);
	origin+=vec3(.128*dx,-.023,.122*dz);
	vec3 eye=IN_SHADOW_PASS?MAIN_CAM_INV_VIEW_MATRIX[2].xyz:INV_VIEW_MATRIX[2].xyz;
	vec3 up=vec3(0,1,0);
	vec3 right=normalize(cross(up,eye));
	vec3 grain_axis=normalize(right+cross(right,up)*dx*.273);
	// Preserve height and the heel. Turning down a row used to reveal
	// paper-thin edges and bare brown stripes in the middle of the field.
	MODELVIEW_MATRIX=VIEW_MATRIX*mat4(vec4(grain_axis*span,0.),vec4(up*size,0.),vec4(cross(grain_axis,up),0.),vec4(origin,1.));
	VERTEX.y+=(1.-UV.y)*(.083*dz+.189*patch-.071-.37*climate.x-.48*climate.z);
	if(dx<0.)UV.x=1.-UV.x;
	wind=sin(origin.x*.92-TIME*1.83+origin.z*.64);
	float wave=wind*.78+.35*sin(origin.x*1.56-TIME*2.73+origin.z*.86);
	VERTEX.x+=pow(max(0.,1.-UV.y),2.)*(wave*.092+.032*sin(TIME*3.5+origin.z*3.));
}
void fragment(){
	// Suppress isolated awns and keep the many overlapping cards cheap.
	// Clamp at the sheet boundary so stem colours cannot wrap onto the tips.
	vec4 hue=texture(grain,UV,.27);
	ALPHA=hue.a;
	ALPHA_SCISSOR_THRESHOLD=.44;
	ALPHA_ANTIALIASING_EDGE=.29;
	ALPHA_TEXTURE_COORDINATE=UV*vec2(textureSize(grain,0));
	vec3 crop=hue.rgb*mix(vec3(1.),COLOR.rgb,.36);
	crop*=mix(vec3(1.04,.64,.284),vec3(.93,.855,.47),patch);
	crop*=.811+.285*patch;
	float value=dot(crop,vec3(.37,.53,.10));
	crop=mix(crop,vec3(.64,.88,.34)*value,max(climate.x,climate.y));
	crop=mix(crop,vec3(.71,.81,.92)*(.31+value),climate.z);
	float top=1.-smoothstep(.08,.91,UV.y);
	crop*=mix(vec3(.36,.49,.63),vec3(1.04,1.08,1.12),top);
	crop+=vec3(.048,.045,.014)*top*(.48+.52*wind)*(1.-climate.z);
	crop=mix(crop,vec3(dot(crop,vec3(.31,.57,.12))),.09+.19*sky_light.y);
	crop*=mix(vec3(1.),vec3(1.12,.82,.71),sky_light.x)*(1.-.21*sky_light.y);
	NORMAL=normalize(mat3(VIEW_MATRIX)*vec3(.04,.817,.247));
	ALBEDO=crop*.852;
	EMISSION=crop*mix(vec3(.346,.334,.387),vec3(.104,.152,.217),climate.w);
	ROUGHNESS=1.;
}

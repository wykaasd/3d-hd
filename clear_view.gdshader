shader_type spatial;
render_mode cull_disabled;
uniform vec3 center;
varying vec3 world_pos;
void vertex(){
	world_pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
	vec3 axis=normalize(center-CAMERA_POSITION_WORLD);
	vec3 offset=world_pos-center;
	float radius=length(cross(offset,axis));
	float fraction=clamp(dot(world_pos-CAMERA_POSITION_WORLD,axis)/length(center-CAMERA_POSITION_WORLD),.04,1.);
	float veil=smoothstep(3.3,7.8,radius/fraction);
	float noise=fract(52.982*fract(dot(FRAGCOORD.xy,vec2(.06711056,.00583715))));
	if(dot(offset,axis)<.4 && (fraction<.43 || noise>=veil))discard;
	ALBEDO=COLOR.rgb;
	ROUGHNESS=.9;
}

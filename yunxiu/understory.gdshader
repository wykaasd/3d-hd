shader_type spatial;
render_mode cull_disabled,diffuse_lambert,specular_disabled;
uniform sampler2D sheet:source_color,filter_nearest_mipmap,repeat_disable;
uniform vec4 climate;
uniform vec2 sky_light;
varying float variation;
void vertex(){
	vec3 root=MODEL_MATRIX[3].xyz;
	vec3 right=normalize(cross(vec3(0.,1.,0.),INV_VIEW_MATRIX[2].xyz));
	vec3 vertical=vec3(0.,1.,0.);
	float h=length(MODEL_MATRIX[1].xyz);
	float w=length(MODEL_MATRIX[0].xyz);
	MODELVIEW_MATRIX=VIEW_MATRIX*mat4(vec4(right*w,0.),vec4(vertical*h,0.),vec4(cross(right,vertical),0.),vec4(root,1.));
	float phase=root.x*1.87+root.z*2.09;
	variation=sin(phase*4.721);
	VERTEX.x+=(1.-UV.y)*(sin(phase*.714+TIME*2.03)*.078+variation*.119);
	VERTEX.y-=(1.-UV.y)*climate.z*.263;
}
void fragment(){
	vec4 c=texture(sheet,UV);
	if(c.a<.49)discard;
	vec3 ink=c.rgb;
	ink*=mix(vec3(.51,.57,.65),vec3(1.11,1.,.886),1.-UV.y);
	ink*=vec3(1.+.122*variation,.94+.088*variation,1.-.176*variation);
	ink=mix(ink,vec3(.63,.74,.86),climate.z*(1.-UV.y));
	NORMAL=normalize(mat3(VIEW_MATRIX)*vec3(.17,.747,.415));
	ALBEDO=ink*.88;
	EMISSION=ink*(.327-.181*climate.w-.064*sky_light.y);
	ROUGHNESS=1.;
}

shader_type spatial;
render_mode cull_disabled,unshaded;
#include "res://sight.gdshaderinc"
uniform vec3 sight_focus;
uniform bool sight_enabled=false;
uniform sampler2D leaves:source_color,filter_linear_mipmap;
uniform vec4 climate;
uniform bool face_camera;
uniform bool maple;
void vertex(){
	if(face_camera){
		vec3 vertical=vec3(0.,1.,0.);
		vec3 right=normalize(cross(vertical,INV_VIEW_MATRIX[2].xyz));
		if(MODEL_MATRIX[0].x<0.) UV.x=1.-UV.x;
		float height=length(MODEL_MATRIX[1].xyz);
		MODELVIEW_MATRIX=VIEW_MATRIX*mat4(vec4(right*height,0.),vec4(vertical*height,0.),vec4(cross(right,vertical),0.),MODEL_MATRIX[3]);
	}
}
void fragment(){
	vec4 leaf=texture(leaves,UV);
	if(leaf.a<.49)discard;
	if(sight_enabled && !IN_SHADOW_PASS){
		float mask=sight_mask(VERTEX,(VIEW_MATRIX*vec4(sight_focus,1.)).xyz);
		if(sight_noise(FRAGCOORD.xy)<mask) discard;
	}
	float value=dot(leaf.rgb,vec3(.32,.54,.14));
	float crown=1.-smoothstep(.58,.93,UV.y);
	vec3 tint=leaf.rgb;
	vec3 blossom=maple?vec3(1.53,1.04,1.21):vec3(.86,1.24,.48);
	tint=mix(tint,blossom*(.18+value*.91),climate.x*crown);
	tint=mix(tint,vec3(.55,1.28,.56)*(.084+value),climate.y*crown);
	tint=mix(tint,vec3(.63,.76,.92)*(value+.34),climate.z*(.31+.69*crown));
	if(face_camera) tint*=mix(vec3(.56,.55,.54),vec3(.97,.945,.872),smoothstep(.0,.93,1.-UV.y));
	ALBEDO=tint*mix(vec3(1.),vec3(.21,.29,.55),climate.w);
}

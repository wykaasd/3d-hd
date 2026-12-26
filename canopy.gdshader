shader_type spatial;
render_mode cull_disabled,unshaded,alpha_to_coverage;
#include "res://sight.gdshaderinc"
uniform vec3 sight_focus;
uniform bool sight_enabled=false;
uniform sampler2D leaves:source_color,filter_linear_mipmap,repeat_disable;
uniform vec4 climate;
uniform bool face_camera;
uniform bool maple;
uniform vec2 sky_light;
varying float phase;
void vertex(){
	phase=dot(MODEL_MATRIX[3].xz,vec2(.713,.228));
	if(face_camera){
		vec3 vertical=vec3(0.,1.,0.);
		vec3 right=normalize(cross(vertical,INV_VIEW_MATRIX[2].xyz));
		if(MODEL_MATRIX[0].x<0.) UV.x=1.-UV.x;
		float height=length(MODEL_MATRIX[1].xyz);
		MODELVIEW_MATRIX=VIEW_MATRIX*mat4(vec4(right*height,0.),vec4(vertical*height,0.),vec4(cross(right,vertical),0.),MODEL_MATRIX[3]);
	}
}
void fragment(){
	vec2 coord=UV;
	vec2 sheet=vec2(textureSize(leaves,0));
	vec2 dx=dFdx(UV), dy=dFdy(UV);
	vec2 footprint=(abs(dx)+abs(dy))*sheet;
	float distant=smoothstep(1.4,6.,max(footprint.x,footprint.y));
	float flutter=sin(TIME*1.42+phase+UV.y*8.)+.41*sin(TIME*2.84+phase*3.+UV.x*14.);
	// Ease out subpixel flutter on the distant tree line. Keep a single
	// filtered sample and the existing MSAA coverage path for cutout edges.
	coord.x+=.0021*flutter*smoothstep(.0,.86,1.-UV.y)*(1.-.72*distant);
	float spread=1.10+.19*distant;
	vec4 leaf=textureGrad(leaves,coord,dx*spread,dy*spread);
	ALPHA=leaf.a;
	ALPHA_SCISSOR_THRESHOLD=.48;
	ALPHA_ANTIALIASING_EDGE=.34;
	ALPHA_TEXTURE_COORDINATE=coord*sheet;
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
	{
		float open=smoothstep(.0,.93,1.-UV.y);
		tint*=mix(vec3(.53,.57,.63),vec3(1.,.972,.89),open);
		float green=clamp(climate.x+climate.y,0.,1.);
		tint=mix(tint,vec3(dot(tint,vec3(.27,.61,.12))),.08+.12*green+.21*sky_light.y);
		tint*=mix(vec3(1.),vec3(1.105,.835,.703),sky_light.x);
		tint*=1.-sky_light.y*.21;
		tint+=vec3(.038,.032,.004)*open*value*(1.-sky_light.y);
		tint+=vec3(.015,.023,.032);
	}
	ALBEDO=tint*mix(vec3(1.),vec3(.21,.29,.55),climate.w);
}

shader_type spatial;
render_mode cull_disabled,diffuse_lambert,specular_disabled;
#include "res://sight.gdshaderinc"
uniform vec3 sight_focus;
uniform bool sight_enabled=false;
uniform sampler2D leaves:source_color,filter_nearest_mipmap,repeat_disable;
uniform vec4 climate;
uniform bool face_camera;
uniform bool maple;
uniform bool hanging;
uniform vec2 sky_light;
varying float phase;
void vertex(){
	phase=dot(MODEL_MATRIX[3].xz,vec2(.713,.228));
	// Upright cards in every view. Use the gameplay view during the shadow
	// pass, too, so the silhouette and shade agree on the mill steps.
	vec3 vertical=vec3(0.,1.,0.);
	vec3 eye=IN_SHADOW_PASS?MAIN_CAM_INV_VIEW_MATRIX[2].xyz:INV_VIEW_MATRIX[2].xyz;
	vec3 right=normalize(cross(vertical,eye));
	float height=length(MODEL_MATRIX[1].xyz);
	float width=length(MODEL_MATRIX[0].xyz);
	if(MODEL_MATRIX[0].x<0.)UV.x=1.-UV.x;
	vec4 origin=MODEL_MATRIX[3];
	origin.y-=height*(face_camera?.008:.018);
	float drift=sin(TIME*1.43+phase)*.008;
	vec3 top=vertical+right*drift;
	MODELVIEW_MATRIX=VIEW_MATRIX*mat4(vec4(right*width,0.),vec4(top*height,0.),vec4(cross(right,vertical),0.),origin);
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
	if(hanging)coord.x+=.008*flutter*smoothstep(.12,.67,UV.y)*(1.-distant);
	vec4 leaf=textureGrad(leaves,coord,dx,dy);
	if(leaf.a<.46)discard;
	if(sight_enabled && !IN_SHADOW_PASS){
		vec3 actor=(VIEW_MATRIX*vec4(sight_focus,1.)).xyz;
		float mask=sight_mask(VERTEX,actor);
		// A tree crossed by the lens needs a clean pass at every yaw.
		// Peeling only a tiny circle out of it hides the path and companions.
		mask=max(mask,1.-smoothstep(.292,.427,-VERTEX.z/max(.01,-actor.z)));
		if(sight_noise(FRAGCOORD.xy)<mask) discard;
	}
	float value=dot(leaf.rgb,vec3(.32,.54,.14));
	float crown=1.-smoothstep(.58,.93,UV.y);
	vec3 tint=leaf.rgb;
	vec3 blossom=maple?vec3(1.53,1.04,1.21):vec3(.86,1.24,.48);
	tint=mix(tint,blossom*(.18+value*.91),climate.x*crown);
	tint=mix(tint,vec3(.55,1.28,.56)*(.084+value),(maple?smoothstep(.4,.99,climate.y):climate.y)*crown);
	// Snow catches the upper edges of clumps. Keep the deep foliage
	// and undersides blue-green. A single white wash loses the branches.
	if(climate.z>.003){
		vec4 cap=textureGrad(leaves,coord-vec2(0.,.019),dx,dy);
		float prev=dot(cap.rgb,vec3(.32,.54,.14))*cap.a;
		float frost=clamp(value*1.41+.24*(1.-cap.a)+.48*max(value-prev,0.)+.129*(1.-UV.y),0.,1.);
		float snow=smoothstep(.865,.995,frost*.49+climate.z*.68)*crown;
		vec3 blue=vec3(.115,.215,.28)*(.306+.968*value);
		tint=mix(tint,blue,climate.z*(.42+.488*crown));
		tint=mix(tint,vec3(.65,.76,.94)*(.72+.36*value),snow);
	}
	{
		float open=smoothstep(.0,.93,1.-UV.y);
		tint*=mix(vec3(.53,.57,.63),vec3(1.,.972,.89),open);
		float green=clamp(climate.x+climate.y,0.,1.);
		tint=mix(tint,vec3(dot(tint,vec3(.27,.61,.12))),.08+.12*green+.21*sky_light.y);
		tint*=mix(vec3(1.),vec3(1.105,.835,.703),sky_light.x);
		tint*=1.-sky_light.y*.21;
		tint+=vec3(.038,.032,.004)*open*value*(1.-sky_light.y);
		tint+=vec3(.007,.009,.015);
	}
	// Approximate the upper surface normals of each crown in world space.
	float curve=(UV.x-.5)*.89;
	NORMAL=normalize(mat3(VIEW_MATRIX)*vec3(curve,.83,.28+.16*value));
	ALBEDO=tint*.697;
	EMISSION=tint*mix(vec3(.276,.334,.423),vec3(.073,.119,.221),climate.w);
	ROUGHNESS=1.;
}

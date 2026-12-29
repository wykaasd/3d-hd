shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
#include "res://diorama/sunroom.gdshaderinc"

// Character quads stand upright at their feet, including near the back wall.
uniform sampler2D atlas : source_color, filter_nearest, repeat_disable;
uniform sampler3D lamps : filter_linear, repeat_disable;
uniform vec3 grid_origin;
uniform vec3 grid_extent;
uniform float moon;
varying vec3 sample_at;
void vertex(){
	sample_at=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
	vec4 ink=textureLod(atlas,UV,0.);
	if(ink.a<.5)discard;
	vec2 texel=1./vec2(textureSize(atlas,0));
	vec2 reach=sun_reach(sample_at,grid_origin,grid_extent);
	vec2 ember=textureLod(lamps,((sample_at-grid_origin)/grid_extent).xzy,0.).rg;
	float warm=clamp(dot(ember,vec2(1.35,.93)),0.,1.);
	float shaft=window_light(sample_at,.11)*reach.x;
	float open=window_light(sample_at,.75)*reach.y;
	vec2 edge=texel*vec2(sign(window_ray.x)*1.75,-2.);
	float outline=1.-textureLod(atlas,UV+edge,0.).a;
	float shoulder=1.-textureLod(atlas,UV+vec2(0.,-texel.y*3.),0.).a;
	vec3 sunny=mix(vec3(1.,.756,.376),vec3(.49,.708,1.),moon);
	vec3 blue=mix(vec3(.88,.877,.913),vec3(.71,.765,.92),moon);
	vec3 tone=blue+vec3(.26,.142,.068)*warm+sunny*(.24*shaft+.065*open);
	vec3 glint=sunny*(outline*(.25*shaft+.112*open)+.056*shoulder);
	glint+=shoulder*warm*vec3(.128,.066,.018);
	vec3 base=OUTPUT_IS_SRGB?ink.rgb:pow(ink.rgb,vec3(.45455));
	vec3 rgb=clamp(base*tone+glint+sunny*(.034*shaft)+vec3(.028,.009,.002)*warm,vec3(0.),vec3(1.));
	ALBEDO=OUTPUT_IS_SRGB?rgb:pow(rgb,vec3(2.2));
}

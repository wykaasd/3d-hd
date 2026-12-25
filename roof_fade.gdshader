shader_type spatial;
render_mode unshaded, cull_disabled;
#include "res://sight.gdshaderinc"
uniform sampler2D surface_map:source_color,filter_linear_mipmap;
uniform vec4 tint:source_color;
uniform float removal;
uniform vec3 tiling;
void fragment(){
	if(!IN_SHADOW_PASS && sight_noise(FRAGCOORD.xy)<removal)discard;
	ALBEDO=texture(surface_map,UV*tiling.xy).rgb*tint.rgb*COLOR.rgb;
}

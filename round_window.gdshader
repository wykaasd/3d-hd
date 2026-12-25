shader_type spatial;
render_mode unshaded;
#include "res://sight.gdshaderinc"
uniform float removal=0.;
uniform sampler2D mountains:source_color,filter_linear_mipmap;
uniform float night;
void fragment(){
	if(!IN_SHADOW_PASS && removal>0. && sight_noise(FRAGCOORD.xy)<removal)discard;
	if(length(UV-.5)>.5)discard;
	vec3 col=texture(mountains,UV*vec2(.42,.51)+vec2(.214,.101)).rgb;
	ALBEDO=mix(col*vec3(.75,.87,.96),col*vec3(.25,.49,.68)+vec3(.06,.1,.31),night);
}

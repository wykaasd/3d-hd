shader_type spatial;
render_mode unshaded;
#include "res://sight.gdshaderinc"
uniform float removal=0.;
uniform sampler2D mountains:source_color,filter_linear_mipmap;
uniform float night;
uniform vec4 sky_light=vec4(1.,.2,0.,0.);
void fragment() {
	if(!IN_SHADOW_PASS && removal>0. && sight_noise(FRAGCOORD.xy)<removal) discard;
	float radius = length(UV-.5);
	if(radius>.5) discard;
	vec3 view = texture(mountains,UV*vec2(.42,.51)+vec2(.214,.101)).rgb;
	float luminance = dot(view,vec3(.24,.63,.13));
	vec3 morning = mix(view*vec3(.91,.94,.98),vec3(.68,.764,.82),.12+sky_light.w*.34);
	vec3 evening = view*vec3(1.,.69,.49)+vec3(.152,.063,.03);
	vec3 moon = vec3(.067,.113,.214)+luminance*vec3(.18,.27,.342);
	vec3 scene = mix(mix(morning,evening,sky_light.z),moon,night);
	ALBEDO = scene * (1.-.46*smoothstep(.41,.5,radius));
}

shader_type spatial;
render_mode cull_disabled, unshaded, world_vertex_coords;
#include "res://sight.gdshaderinc"
#include "res://luoxia/clearance.gdshaderinc"

uniform sampler2D crown : source_color, filter_linear_mipmap, repeat_disable;
uniform int species;
uniform vec4 climate;
uniform vec3 eye;
uniform vec3 focus;
uniform bool overview;
uniform float wind_time;
varying float ripeness;
varying float brightness;

void vertex() {
	vec3 root = MODEL_MATRIX[3].xyz;
	float w = length(MODEL_MATRIX[0].xyz);
	float h = length(MODEL_MATRIX[1].xyz);
	vec3 right = normalize(vec3(INV_VIEW_MATRIX[0].x, 0., INV_VIEW_MATRIX[0].z));
	vec4 seed = INSTANCE_CUSTOM;
	vec2 grade = seed.zw*8.-4.;
	seed.zw = fract(seed.y*vec2(31.3,27.9));
	float branch = 1.-UV.y;
	float wind = sin(root.x*.38+root.z*.23-wind_time*1.64);
	float stir = sin(wind_time*2.27+seed.y*15.+4.*branch);
	float lean = (seed.y-.5)*.205 + wind*.015 + stir*.007;
	float width = (UV.x-.5) * (1.+(.5-seed.z)*(.9-branch)*.8);
	VERTEX = root + right*w*(width + lean*branch*branch);
	VERTEX.y += h*(branch-.033 + .048*width*(seed.w-.5));
	float rise = clamp(w*width*dot(right.xz,grade),-.31*h,.27*h);
	VERTEX.y += smoothstep(.76,1.,UV.y)*rise;
	// Let the upper canopy face the high map camera. Leave the roots and
	// shadow casters anchored to the terrain.
	if (overview && !IN_SHADOW_PASS) {
		VERTEX += (INV_VIEW_MATRIX[1].xyz-vec3(0.,1.,0.)) * h * branch * .35;
	}
	if (seed.w > .5) UV.x = 1.-UV.x;
	ripeness = seed.x + width*.072 + (.53-UV.y)*.096;
	brightness = (.86+.19*seed.z)*(.84+.18*branch);

	if (!overview && distance(eye,root)>69.) VERTEX = root;
}

void fragment() {
	// Distant mips merge the holes between fine branches. Compensate for
	// that extra coverage continuously and keep the silhouette in opaque depth.
	vec2 footprint = fwidth(UV)*vec2(textureSize(crown,0));
	float distant = smoothstep(1.5,7.,max(footprint.x,footprint.y));
	vec4 texel = texture(crown,UV,.18+.25*distant);
	if (texel.a < .43+.051*distant) discard;
	if (!overview && !IN_SHADOW_PASS) {
		float mask=ridge_mask(VERTEX,(VIEW_MATRIX*vec4(focus,1.)).xyz,0.);
		if(sight_noise(FRAGCOORD.xy)<mask) discard;
	}
	vec3 rgb = texel.rgb;
	if (!OUTPUT_IS_SRGB) rgb = pow(rgb,vec3(1./2.2));
	if (species == 0) {
		// Key the red pigment, keeping the original bark and the fine twigs.
		// At each altitude the sunlit side still turns earlier than the shade.
		float mask = smoothstep(.06,.29,rgb.r-rgb.b)*smoothstep(.12,.46,rgb.r);
		mask *= (1.-smoothstep(.76,.84,UV.y));
		float detail = dot(rgb,vec3(.54,.4,.06));
		float t = ripeness + .072*(.45-detail);
		vec3 tint = mix(vec3(.44,.56,.215),vec3(.837,.638,.214),smoothstep(-.10,.27,t));
		tint = mix(tint,vec3(.89,.425,.145),smoothstep(.20,.56,t));
		tint = mix(tint,vec3(.77,.223,.092),smoothstep(.46,.82,t));
		tint = mix(tint,vec3(.62,.137,.106),smoothstep(.74,1.055,t));
		tint = mix(tint, mix(vec3(.48,.72,.22),vec3(.77,.78,.32),t),climate.x);
		tint = mix(tint, mix(vec3(.19,.48,.18),vec3(.48,.63,.18),t),climate.y);
		vec3 pigment = tint*detail*1.56;
		pigment.gb *= .66+.94*rgb.g;
		pigment += vec3(.24,.285,.17)*smoothstep(.65,.95,detail);
		pigment += vec3(.04,.029,.047);
		rgb = mix(rgb,pigment,mask);
	} else if (species == 1) {
		float tint = smoothstep(.16,.75,ripeness)*smoothstep(.0,.14,rgb.g-rgb.b);
		rgb = mix(rgb,vec3(1.11*rgb.g,.72*rgb.g,.4*rgb.b),tint*.85*(1.-max(climate.x,climate.y)));
	}
	float frost=smoothstep(.08,.53,max(rgb.r,rgb.g))*(1.-smoothstep(.59,.85,UV.y));
	rgb=mix(rgb,vec3(.81,.86,.92),climate.z*frost);
	rgb *= brightness*mix(vec3(1.),vec3(.42,.49,.67),climate.w);
	// Keep colour variation in the backlit crowns, even in full autumn.
	vec3 peak=max(rgb-.72,vec3(0.));
	rgb=rgb-peak+peak/(1.+2.55*peak);
	ALBEDO = OUTPUT_IS_SRGB ? rgb : pow(rgb,vec3(2.2));
}

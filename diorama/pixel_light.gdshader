shader_type spatial;
render_mode cull_disabled, specular_disabled, diffuse_lambert;
// Keep the ink and the ramps in the original pixel texture. A lit outer edge,
// an ambient fill and the stage's shadow map place it in the same light as the set.
uniform sampler2D sheet : source_color, filter_nearest, repeat_disable;
uniform float moon = 0.;
uniform vec3 sun_side = vec3(1., 1., 0.);
uniform vec2 step_px;
uniform float tile_height;
uniform float mirror = 1.;
void fragment() {
	vec4 ink = textureLod(sheet, UV, 0.);
	if (ink.a < .5) discard;
	float foot = smoothstep(.67, .95, fract(UV.y * tile_height));
	vec2 edge = step_px * vec2(mirror * sign(sun_side.x) * 1.5, -1.7);
	float rim = 1. - textureLod(sheet, UV + edge, 0.).a;
	float top = 1. - textureLod(sheet, UV - vec2(0.,step_px.y), 0.).a;
	vec3 light = mix(vec3(1.,.79,.46),vec3(.46,.75,1.),moon);
	vec3 base = ink.rgb * COLOR.rgb;
	vec3 fill = mix(vec3(.80,.78,.76),vec3(.64,.69,.84),moon);
	EMISSION = base * fill * (1. - .14*foot) + light * (rim*.102 + top*.05);
	ALBEDO = base * .28;
	NORMAL = normalize(vec3(-.12, .42, 1.));
}

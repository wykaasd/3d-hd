shader_type spatial;
render_mode cull_disabled;
#include "res://sight.gdshaderinc"
#include "res://qinghe_relief.gdshaderinc"

uniform int material_quality = 1;
uniform sampler2D surface_map : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D fibres : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D paving : filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec4 tint = vec4(1.);
uniform vec2 tiling = vec2(1.);
uniform int kind;
uniform bool sheltered;
uniform vec2 weather;
uniform float night;
uniform float removal = 0.;

const int SOIL = 0;
const int TIMBER = 1;
const int LIME = 2;
const int STONE = 3;
const int STRAW = 4;
const int PAINT = 5;
const int TILE = 6;
const int LAMP = 7;

varying vec3 spot;
varying vec3 facing;
varying vec2 plane;
varying vec2 half_span;
varying float seed;

void vertex() {
	spot = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz;
	facing = normalize(MODEL_NORMAL_MATRIX * NORMAL);
	seed = fract(float(INSTANCE_ID) * .618034 + .236);
	// A single unit box is reused for rafters, posts and individual planks.
	// Follow its long axis in metres so the grain also turns with the wheel.
	vec3 scale = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz));
	vec3 size = abs(NORMAL);
	vec2 span = scale.xy;
	plane = VERTEX.xy;
	if (size.y > max(size.x, size.z)) {
		span = scale.xz;
		plane = VERTEX.xz;
	} else if (size.x > size.z) {
		span = scale.zy;
		plane = VERTEX.zy;
	}
	if (span.y > span.x) {
		span = span.yx;
		plane = plane.yx;
	}
	plane *= span;
	half_span = .5 * span;
}

void fragment() {
	// Reveal the doorway first. Keep the screen-door pattern in a narrow
	// moving band rather than stippling the entire cottage at half opacity.
	if (!IN_SHADOW_PASS && removal > 0.) {
		float span = length((spot - vec3(-4., 1.46, .55)) * vec3(.19, .153, .11));
		float front = .16 + .68 * clamp(span, 0., 1.);
		float amount = smoothstep(front - .16, front + .16, removal);
		if (sight_noise(FRAGCOORD.xy) < amount) discard;
	}
	vec3 paint = COLOR.rgb * tint.rgb;
	vec3 axis = abs(facing);
	vec2 wall = vec2(axis.x > axis.z ? spot.z : spot.x, spot.y);
	vec2 projected = axis.y > .64 ? spot.xz : wall;
	vec2 shift = vec2(seed, fract(7.71 * seed));
	vec2 coordinates = kind == TIMBER ? plane : projected;
	vec3 wash = texture(fibres, coordinates * .187).rgb;
	vec3 fine = .5 + .66 * (wash.brg - .5);
	if (material_quality > 0) {
		fine = texture(fibres, coordinates * .56 + shift).rgb;
	}
	float mineral = .23 * (fine.g - .5) + .26 * (wash.b - .5);
	// Smoothed cylinders share normals with their caps. Use the actual
	// facet slope for accumulation so snow never coats a vertical post.
	vec3 dx = dFdx(spot), dy = dFdy(spot);
	vec3 facet = cross(dx, dy);
	float skyward = facet.y * sign(dot(facet, facing)) / max(.00000001, length(facet));
	float upward = smoothstep(.27, .94, skyward);
	float foot = 1. - smoothstep(.05, .76, spot.y + .27 * (wash.g - .5));
	float edge = max(length(dx), length(dy));
	float detail = 1. - smoothstep(.026, .128, edge);
	float height = .006 * fine.g;
	float rough = .84;
	float sheen = .12;
	float spec = .16;
	vec3 light = vec3(0.);

	if (kind == SOIL) {
		// Preserve the hand-painted paths, grass margins and seasonal albedo.
		vec3 ground = texture(surface_map, UV * tiling).rgb * paint;
		vec3 grit = fine;
		if (material_quality == 2) grit = texture(fibres, spot.xz * 1.19).rgb;
		float road = smoothstep(.02, .16, ground.r - ground.g);
		float flecks = smoothstep(.67, .92, grit.g) * road;
		paint = ground * (.957 + mineral * .63 + .10 * (grit.b - .5));
		paint += vec3(.065, .056, .044) * flecks * detail;
		height = .012 * fine.g + .0045 * grit.b + .005 * flecks;
		rough = .95 - .1 * road;
		float hollow = .48 * wash.g + .37 * wash.b + .15 * grit.g;
		sheen = road * smoothstep(.54, .683, hollow + .082 * (weather.x - .8));
	} else if (kind == TIMBER) {
		// Long planks have continuous grain. Individual bridge boards are
		// deliberately cut from different parts of the same timber sheet.
		vec2 atlas = plane * vec2(.34, .62) + shift;
		vec3 oak = texture(surface_map, atlas).rgb;
		float vein = .54 + .84 * (oak.g - .26);
		if (material_quality > 0) vein = texture(fibres, plane.yx * vec2(.69, .13) + shift).r;
		vec2 margin = half_span - abs(plane);
		float rim = 1. - smoothstep(.001, .014 + edge * .65, min(margin.x, margin.y));
		float narrow = 1. - smoothstep(.28, .58, half_span.y);
		paint *= mix(oak, vec3(.475, .308, .206), .30 + .28 * narrow);
		paint *= 1.025 + .40 * (vein - .5) + mineral * .85 + .11 * (seed - .5);
		paint *= 1. - .21 * rim * detail - .105 * foot;
		paint += vec3(.04, .035, .026) * smoothstep(.57, .77, vein);
		height = .006 * vein + .008 * oak.g - .005 * rim;
		rough = .76;
		sheen = .32 + .27 * wash.g;
		spec = .205;
	} else if (kind == LIME) {
		vec3 plaster = texture(surface_map, wall * vec2(.301, .38)).rgb;
		paint *= mix(plaster, vec3(.959, .932, .865), .36) * (1. + mineral * .78);
		float damp = 1. - smoothstep(.15, 1.24, spot.y + .6 * (fine.g - .5));
		paint = mix(paint, vec3(.353, .373, .288), damp * (.38 + .37 * wash.g));
		paint *= 1. - .18 * smoothstep(1.91, 2.66, spot.y);
		height = .012 * plaster.g + .007 * fine.g;
		rough = .94;
	} else if (kind == STONE) {
		vec3 stone = texture(paving, projected * vec2(.12, .144)).rgb;
		// The pavilion uses the white default with a baked stone tint. Keep
		// that source on the light path as well as the village masonry map.
		vec3 masonry = texture(surface_map, projected * vec2(.34, .64)).rgb;
		vec3 face = mix(masonry, vec3(.487, .487, .456), .2);
		if (upward > .52) {
			face = vec3(.68, .68, .65) * (.525 + stone.g * .71 + stone.b * .135);
		}
		paint *= face * (1. + mineral);
		paint = mix(paint, vec3(.156, .217, .17), foot * smoothstep(.46, .76, wash.g) * .54);
		height = mix(masonry.g * .017, stone.r * .022, upward) + .004 * fine.g;
		sheen = .19 + .49 * stone.r;
	} else if (kind == STRAW) {
		vec3 straw = texture(surface_map, UV * tiling).rgb;
		// Dried ochre, silvered tips and shaded overlaps underneath the eaves.
		float value = dot(straw, vec3(.42, .47, .11));
		vec3 straw_hue = mix(straw, vec3(value * 1.07, value, value * .764), .52);
		paint *= straw_hue * (.782 + .194 * upward + mineral * 1.28);
		paint = mix(paint, vec3(.305, .31, .17), smoothstep(.56, .87, wash.g) * .46);
		height = .024 * value + .006 * fine.g;
		rough = .94;
	} else if (kind == TILE) {
		// Wangshan's roof already has modelled ribs. Use the stone wash to
		// break up the glaze without projecting a second row of ridges.
		paint *= .96 + mineral * 1.34;
		paint += vec3(.055, .067, .063) * smoothstep(.39, .84, wash.b);
		height = .009 * fine.g;
		sheen = .46;
		rough = .76;
		spec = .17;
	} else {
		// Pigment is baked per instance, including untextured vermilion rails,
		// earthenware, bedding, pebbles and the stream banks.
		float rock = 1. - smoothstep(.035, .17, abs(paint.r - paint.b));
		vec2 wood_uv = plane.yx * vec2(.49, .135);
		float grain = fine.r;
		if (material_quality > 0) grain = texture(fibres, wood_uv + shift).r;
		paint *= .976 + mineral * mix(.82, 1.29, rock) + (grain - .5) * .17 * (1. - rock);
		// Oxidised lacquer on painted rails, with restrained edge wear.
		float lacquer = smoothstep(.17, .32, paint.r - paint.g) * (1. - smoothstep(.11, .18, paint.g - paint.b));
		float ridge = min((half_span - abs(plane)).x, (half_span - abs(plane)).y);
		float wear = 1. - smoothstep(.001, .009 + .35 * edge, abs(ridge));
		paint = mix(paint, vec3(.66, .453, .246), lacquer * wear * detail * (.19 + .55 * fine.b));
		paint *= 1. - .12 * foot;
		height = mix(.004 * grain, .019 * fine.g, rock);
		// The lantern panel uses a different baked red from the drying chillies.
		float red = 1. - smoothstep(.006, .022, distance(COLOR.rgb, vec3(.918, .31, .11)));
		float lantern = kind == LAMP ? 1. : red;
		light = vec3(.98, .282, .047) * lantern * (.028 + night * .68) * (.46 + .54 * abs(dot(VIEW, NORMAL)));
	}

	// Keep the interior dry even when the removable roof is hidden.
	float cover = float(sheltered);
	if (kind != STRAW && spot.y < 2.42) {
		vec2 boundary = abs(spot.xz - vec2(-4., -1.82)) - vec2(3.08, 2.38);
		cover = max(cover, 1. - smoothstep(.0, .54, max(boundary.x, boundary.y)));
	}
	float waterline = (1. - smoothstep(-.437, -.226, spot.y + .089 * (fine.g - .5))) * step(.05, spot.x) * step(spot.x, 6.96);
	float wet = (1. - cover) * max(waterline, weather.x * (.35 + .65 * upward));
	float snow = (1. - cover) * weather.y * upward;
	snow *= smoothstep(.01, .67, weather.y + 1.22 * (wash.g - .54) + .64 * (fine.b - .55));
	snow *= (1. - waterline) * (.83 + .17 * fine.g);
	paint *= 1. - wet * (.17 + .13 * wash.g);
	float film = wet * upward * sheen;
	paint = mix(paint, vec3(.799, .865, .947) * (.882 + .153 * fine.g), snow * .86);
	float grazing = 1. - clamp(abs(dot(NORMAL, VIEW)), 0., 1.);
	light += vec3(.176, .235, .275) * film * (.17 + .83 * grazing) * (1. - .77 * night);
	NORMAL = surface_relief(VERTEX, NORMAL, height * detail * (1. - .57 * snow), material_quality);
	paint = soften_pigment(paint, kind == LAMP ? 0. : .046);
	ALBEDO = OUTPUT_IS_SRGB ? paint : pow(max(paint, vec3(0.)), vec3(2.2));
	ROUGHNESS = mix(clamp(rough + .072 * (fine.b - .5) - .30 * wet - .14 * film, .36, 1.), .96, snow);
	SPECULAR = spec + wet * (kind == TILE ? .078 : .11);
	EMISSION = light;
}

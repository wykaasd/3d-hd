shader_type spatial;
render_mode cull_disabled, unshaded, world_vertex_coords;

uniform sampler2D crown : source_color, filter_nearest_mipmap, repeat_disable;
uniform int species;
uniform vec4 climate;
uniform vec3 eye;
uniform vec3 focus;
uniform bool overview;
uniform bool moving;
uniform float wind_time;
varying float cover;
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

	// The tree is a vertical plane. Find the height of the sightline where
	// it crosses that plane, then soften the entire silhouette as we orbit.
	cover = 1.;
	if (!overview && !IN_SHADOW_PASS) {
		vec2 ray = focus.xz-eye.xz;
		float t = dot(root.xz-eye.xz,ray)/max(.01,dot(ray,ray));
		if (t < 1.) {
			float y = mix(eye.y,focus.y,t)-root.y;
			float x = length(root.xz-eye.xz-t*ray);
			float gap = max(x-w*.46, max(-y,y-h*.94));
			cover = smoothstep(.93,1.14,gap)*smoothstep(.60,.619,t);
			cover = mix(cover,1.,smoothstep(.982,1.,t));
			// Only dither during a moving transition. A stationary camera
			// should never leave the player behind a speckled silhouette.
			if (!moving) cover = step(.67,cover);
		}
	}
	// Skip hidden crowns before rasterization. Shadow visibility is unaffected.
	if (cover <= .12 || (!overview && distance(eye,root)>69.)) VERTEX = root;
}

void fragment() {
	vec2 footprint = fwidth(UV)*vec2(textureSize(crown,0));
	float distant = smoothstep(1.5,7.,max(footprint.x,footprint.y));
	vec4 texel = texture(crown,UV,.18+.25*distant);
	if (texel.a < .43+.051*distant) discard;
	if (cover < 1.) {
		float noise = fract(52.982*fract(dot(FRAGCOORD.xy, vec2(.06711056,.00583715))));
		if (noise >= cover) discard;
	}
	vec3 rgb = texel.rgb;
	if (!OUTPUT_IS_SRGB) rgb = pow(max(rgb,vec3(0.)),vec3(1./2.2));
	if (species == 0) {
		// Key the red pigment, keeping the original bark and the fine twigs.
		// At each altitude the sunlit side still turns earlier than the shade.
		float mask = smoothstep(.06,.29,rgb.r-rgb.b)*smoothstep(.12,.46,rgb.r);
		mask *= (1.-smoothstep(.76,.84,UV.y));
		float detail = dot(rgb,vec3(.54,.4,.06));
		float t = ripeness + .072*(.45-detail);
		vec3 tint = mix(vec3(.44,.56,.215),vec3(.89,.65,.165),smoothstep(-.10,.27,t));
		tint = mix(tint,vec3(.95,.394,.09),smoothstep(.20,.56,t));
		tint = mix(tint,vec3(.81,.149,.061),smoothstep(.46,.82,t));
		tint = mix(tint,vec3(.655,.066,.078),smoothstep(.74,1.055,t));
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
	ALBEDO = OUTPUT_IS_SRGB ? rgb : pow(max(rgb,vec3(0.)),vec3(2.2));
}

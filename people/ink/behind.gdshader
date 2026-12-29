shader_type spatial;
render_mode unshaded, depth_test_disabled, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;

// Same vertices and atlas UVs as the colour pass, including the foot pivot.
// Only the hidden section of the silhouette is picked out in warm ink.
uniform sampler2D depth_map : hint_depth_texture, filter_nearest, repeat_disable;
uniform sampler2D sheet : source_color, filter_nearest, repeat_disable;
uniform float lean = 0.;

void vertex() {
	VERTEX.x += VERTEX.y * lean;
}

void fragment() {
	float z=textureLod(depth_map,SCREEN_UV,0.).x;
	#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
		z=z*2.-1.;
	#endif
	vec4 occluder=INV_PROJECTION_MATRIX*vec4(SCREEN_UV*2.-1.,z,1.);
	float gap=occluder.z/occluder.w-VERTEX.z;
	// Leave feet naturally behind handrails and planks. Only use the
	// occlusion cue where the player's silhouette is actually obscured.
	float low=1.-smoothstep(39.,53.,mod(UV.y*512.,64.));
	if (gap<.08||low<.015) discard;
	vec2 d=1./vec2(textureSize(sheet,0));
	vec2 center=(floor(UV/d)+.5)*d;
	float inside=textureLod(sheet,center,0.).a;
	float rim=0.;
	for (int i=0;i<8;i++) {
		float a=float(i)*.785398163;
		vec2 delta=round(1.65*vec2(cos(a),sin(a)))*d;
		rim=max(rim,abs(inside-textureLod(sheet,center+delta,0.).a));
	}
	if (rim < .45) discard;
	ALBEDO=mix(vec3(.38,.19,.06),vec3(1.,.86,.53),inside);
	ALPHA=mix(.34,.81,inside)*smoothstep(.08,.29,gap)*low;
}

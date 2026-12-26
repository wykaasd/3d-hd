shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform float rough : hint_range(0., 1.) = 0.55;
uniform float metal : hint_range(0., 1.) = 0.0;
uniform int finish = -1;
uniform sampler2D silk : filter_linear_mipmap, repeat_enable;
varying vec3 local;

// Blender writes linear COLOR_0 values. Godot's compatibility renderer shades
// in sRGB. Do this only on the displayed instances, never on the imported GLB.
void vertex() {
	local = VERTEX;
	if (OUTPUT_IS_SRGB) {
		vec3 c = COLOR.rgb;
		COLOR.rgb = mix(12.92*c, 1.055*pow(c, vec3(1.0/2.4))-0.055, step(vec3(0.0031308), c));
	}
}

void fragment() {
	ALBEDO = COLOR.rgb;
	ROUGHNESS = rough;
	METALLIC = metal;
	SPECULAR = .23;
	// A soft, view-dependent sheen separates dyed cloth and lacquered hair.
	// Keep the face mostly diffuse and do not let jewellery light up at night.
	float edge = pow(1.-clamp(abs(dot(VIEW,NORMAL)),0.,1.),2.1);
	if (finish==0) {
		vec2 loom = vec2(local.x+.58*local.z,local.y)*vec2(3.1,1.2);
		vec2 threads = texture(silk,loom).rg-.5;
		ALBEDO *= .974+.105*threads.x+.045*threads.y;
		ALBEDO = mix(ALBEDO,vec3(.70,.79,.83),.13*edge);
		ROUGHNESS = .72+.09*threads.y;
		SPECULAR = .21;
	} else if (finish==1) {
		ALBEDO *= mix(vec3(.985,.973,.958),vec3(1.,.84,.80),edge*.64);
		ROUGHNESS = .76;
		SPECULAR = .17;
	} else if (finish==2) {
		ALBEDO += vec3(.083,.057,.048)*edge;
		ROUGHNESS = .53;
		SPECULAR = .29;
	} else if (finish==3) {
		ALBEDO += vec3(.17,.125,.057)*edge;
		ROUGHNESS = .39;
		METALLIC = .49;
		SPECULAR = .45;
	} else if (finish==4) {
		ALBEDO = mix(ALBEDO,vec3(.77,.96,.89),edge*.32);
		ROUGHNESS = .32;
		SPECULAR = .46;
	}
	// Skylight catches the upper silhouette, including beyond the lanterns.
	EMISSION=ALBEDO*vec3(.026,.039,.067)*(.4+.6*edge);
}

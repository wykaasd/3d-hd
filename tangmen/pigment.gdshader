shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform float rough : hint_range(0., 1.) = 0.55;
uniform float metal : hint_range(0., 1.) = 0.0;

// Blender writes linear COLOR_0 values. Godot's compatibility renderer shades
// in sRGB. Do this only on the displayed instances, never on the imported GLB.
void vertex() {
	if (OUTPUT_IS_SRGB) {
		vec3 c = COLOR.rgb;
		COLOR.rgb = mix(12.92*c, 1.055*pow(c, vec3(1.0/2.4))-0.055, step(vec3(0.0031308), c));
	}
}

void fragment() {
	ALBEDO = COLOR.rgb;
	ROUGHNESS = rough;
	METALLIC = metal;
	SPECULAR = 0.31;
}

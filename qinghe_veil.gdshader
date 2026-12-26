shader_type spatial;
render_mode cull_back,depth_draw_never,unshaded;
uniform vec3 sight_focus;
uniform float sight_amount=0.;
uniform float night=0.;
varying vec3 paint;
void vertex(){
	paint=pow(max(COLOR.rgb,vec3(.001)),vec3(.4545));
}
void fragment(){
	// Retain just a wash of the original silhouette outside the character's
	// reading area. The normal pass still casts the complete building's shadow.
	vec3 focus=(VIEW_MATRIX*vec4(sight_focus,1.)).xyz;
	vec2 offset=VERTEX.xy*focus.z/min(-.1,VERTEX.z)-focus.xy;
	float distance_to_player=length(offset*vec2(.86,.8));
	float rim=smoothstep(1.55,7.,distance_to_player);
	float face=.78+.22*max(0.,NORMAL.y);
	ALBEDO=mix(vec3(.31,.374,.40),paint,.65)*face*mix(vec3(1.),vec3(.32,.44,.72),night);
	ALPHA=.058*rim*sight_amount;
}

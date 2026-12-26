shader_type spatial;
render_mode cull_disabled;

uniform int role;
uniform float phase;

void vertex(){
	float t = TIME + phase;
	float group = UV.x;
	if (group > .125) {
		float breath = .01*sin(t*2.42);
		if (role == 1 && group > .9) {
			// Hammer, wrist and elbow share the same local fulcrum.
			float blow = smoothstep(.08,.82,.5-.5*cos(t*4.1));
			float a = 1.29*blow;
			vec2 hinge=vec2(.95,.16);
			mat2 rot=mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)));
			VERTEX.yz=rot*(VERTEX.yz-hinge)+hinge;
			NORMAL.yz=rot*NORMAL.yz;
		} else if (role == 2 && group > .625) {
			float a = .36*smoothstep(-.55,.79,cos(t*1.92));
			vec2 hinge=vec2(.98,0.);
			mat2 rot=mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)));
			VERTEX.yz=rot*(VERTEX.yz-hinge)+hinge;
			NORMAL.yz=rot*NORMAL.yz;
		}
		if (group<.625 || role!=0) VERTEX.y+=breath;
		if (group>.375 && group<.625){
			float a=.104*sin(t*1.08);
			VERTEX.xz=mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)))*VERTEX.xz;
		}
	}
}
void fragment(){
	ALBEDO=pow(max(COLOR.rgb,vec3(0.)),vec3(.455));
	ROUGHNESS=.8;
	SPECULAR=.13;
}

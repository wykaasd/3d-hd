shader_type spatial;
render_mode unshaded,cull_disabled,fog_disabled;
uniform vec3 tint : source_color=vec3(1.);
varying vec3 local;
#include "res://flow_noise.gdshaderinc"
void vertex(){
	local=VERTEX;
}
void fragment(){
	vec2 plane=vec2(local.x+local.z*.67,local.y-.19*local.z);
	float scale=max(length(dFdx(plane)),length(dFdy(plane)));
	float wash=noise(plane*vec2(3.5,5.3));
	float grain=(noise(plane*47.+wash)-.5)*(1.-smoothstep(.006,.03,scale));
	float haze=.11+.38*(1.-smoothstep(-.5,2.2,local.y+.25*wash));
	float rim=pow(1.-clamp(abs(dot(NORMAL,VIEW)),0.,1.),3.);
	vec3 stone=COLOR.rgb*(.9+.17*wash+.14*grain)+vec3(.085,.068,.044)*rim;
	ALBEDO=mix(stone,vec3(.85,.816,.742),haze)*tint;
}

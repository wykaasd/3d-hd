shader_type spatial;
render_mode unshaded,cull_disabled,fog_disabled;
uniform vec3 tint : source_color=vec3(1.);
varying vec3 local;
void vertex(){
	local=VERTEX;
}
void fragment(){
	vec3 cell=floor(local*57.);
	float grain=fract(sin(dot(cell,vec3(14.69,37.27,11.7)))*1234.56);
	float haze=.15+.32*(1.-smoothstep(-.5,2.2,local.y));
	ALBEDO=mix(COLOR.rgb*(.86+.19*grain),vec3(.86,.81,.7),haze)*tint;
}

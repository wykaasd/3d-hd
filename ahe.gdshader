shader_type spatial;
render_mode unshaded,cull_disabled;
uniform vec3 light_dir=vec3(-.5,.66,.68);
uniform float night;
uniform float dusk;
void fragment(){
	vec3 normal=normalize(NORMAL);
	if(normal.z<0.) normal=-normal;
	vec3 dye=pow(max(COLOR.rgb,vec3(.003)),vec3(.53));
	float light=dot(normal,normalize(light_dir));
	float level=.71+.17*smoothstep(-.2,-.09,light)+.145*smoothstep(.39,.47,light)+.074*step(.83,light);
	vec3 shade=mix(vec3(.74,.83,1.),vec3(1.06,1.,.97),smoothstep(-.58,.51,light));
	vec3 tone=mix(vec3(1.),vec3(.72,.82,1.),night)+vec3(.13,.02,-.04)*dusk;
	float rim=(1.-smoothstep(.08,.36,normal.z))*smoothstep(-.04,.62,light);
	ALBEDO=dye*level*shade*tone+rim*mix(vec3(.24,.17,.09),vec3(.15,.29,.46),night);
}

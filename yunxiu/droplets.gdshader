shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never;
uniform float night=0.;
varying float fade;
varying float mist;
void vertex(){
	vec4 seed=INSTANCE_CUSTOM;
	float t=fract((.714+.729*seed.r)*TIME+seed.a);
	float hump=4.*t*(1.-t);
	mist=step(.745,seed.g);
	vec3 p=MODEL_MATRIX[3].xyz;
	p.y+=hump*(.134+1.02*seed.b*seed.b);
	p.x+=t*(seed.g-.5)*3.4;
	p.z+=t*(seed.r-.41)*3.1;
	vec2 size=vec2(.038+seed.r*.067,.048+seed.b*.079);
	size+=vec2(.439,.257)*mist;
	vec3 eye=(VIEW_MATRIX*vec4(p,1.)).xyz;
	MODELVIEW_MATRIX=mat4(1.);
	VERTEX=eye+vec3(VERTEX.xy*size,0.);
	fade=smoothstep(0.,.36,hump)*(1.-.831*mist);
}
void fragment(){
	vec2 d=abs(UV-.5)*2.;
	float grain=max(d.x,d.y)+min(d.x,d.y)*.484;
	ALPHA=(1.-smoothstep(.821-.644*mist,1.,grain))*fade;
	ALBEDO=mix(vec3(.747,.928,.941),vec3(.059,.144,.243),night);
}

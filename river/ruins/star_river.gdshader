shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;

uniform float phase;
varying vec2 where;

float dust(vec2 p) {
	vec3 q = fract(vec3(p.xyx)*vec3(.1031,.1067,.1193));
	q += dot(q, q.zyx + 31.32);
	return fract((q.x+q.z)*q.y);
}
float swell(vec2 p) {
	vec2 i=floor(p), f=fract(p);
	f=f*f*(3.-2.*f);
	return mix(mix(dust(i),dust(i+vec2(1.,0.)),f.x),
		mix(dust(i+vec2(0.,1.)),dust(i+vec2(1.,1.)),f.x),f.y);
}
void vertex() {
	where=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
}
void fragment() {
	vec2 p=floor(where*11.)/11.;
	vec2 tide=p*vec2(.165,.32)+phase*vec2(.026,.001);
	float bank=swell(tide*.52+vec2(.1,.5));
	float wave=swell(tide*2.+bank);
	float fog=bank*.46+wave*.34+.18*swell(tide*4.+wave);
	fog+=.08*swell(tide*11.-phase*.037);
	float value=floor(fog*21.)/21.;
	vec3 ink=mix(vec3(.062,.106,.231),vec3(.11,.30,.42),smoothstep(.24,.53,value));
	ink=mix(ink,vec3(.565,.83,.866),smoothstep(.49,.77,value));
	ink+=smoothstep(.71,.96,fog)*vec3(.18,.14,.13);
	vec2 stars=p*1.2;
	float id=dust(floor(stars));
	float point=(1.-smoothstep(.007,.126,length(fract(stars)-.5)))*step(.87,id);
	ink+=.96*vec3(.98,.96,.85)*point*(.7+.3*sin(phase*1.67+id*65.));
	ink=mix(ink,vec3(.52,.704,.793),smoothstep(23.,70.,-where.y));
	ALBEDO=OUTPUT_IS_SRGB ? ink : pow(ink,vec3(2.2));
}

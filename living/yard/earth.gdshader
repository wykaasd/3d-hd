shader_type spatial;
uniform sampler2D grain : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float rain;
uniform float season;
varying vec2 xz;
void vertex(){
	xz=VERTEX.xz;
}
void fragment(){
	vec3 f=texture(grain,xz*.062).rgb;
	vec3 small=texture(grain,xz*.43).rgb;
	vec3 grit=texture(grain,xz*1.12).rgb;
	vec3 moss=mix(vec3(.32,.405,.20),vec3(.595,.52,.23),.29*f.g+.35*step(1.9,season));
	moss=mix(moss,vec3(.77,.78,.64),.68*step(2.9,season));
	vec3 earth=mix(vec3(.49,.37,.246),vec3(.71,.586,.373),f.b);
	vec2 cells=abs(fract((xz+vec2(1.39,0.0))/vec2(2.78,3.08))-.5)*2.;
	float edge=max(cells.x,cells.y);
	float wear=smoothstep(.42,.96,edge+.83*(small.g-.56));
	float path=1.-smoothstep(.63,1.44,abs(xz.x-.19*sin(xz.y)));
	float outside=step(6.82,abs(xz.x));
	float worn=clamp(.27+.47*wear+.56*path+1.30*(f.r-.6)-outside,0.,1.);
	vec3 paint=mix(moss,earth,worn);
	paint*=.62+.24*f.b+.32*small.g+.15*grit.r;
	paint*=1.-.23*smoothstep(5.32,7.79,max(abs(xz.x),abs(xz.y)));
	paint*=1.-.16*rain;
	ALBEDO=OUTPUT_IS_SRGB?paint:pow(paint,vec3(2.2));
	ROUGHNESS=.92-.34*rain;
	SPECULAR=.18;
}

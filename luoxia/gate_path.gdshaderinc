// The northern edge of the town mesh and the first row of the ridge meet at
// z = -74. Draw the same run of threshold stones in world space on both.
float gate_hash(vec2 p){
	vec3 h=fract(p.xyx*vec3(.1031,.103,.0973));
	h+=dot(h,h.yzx+33.33);
	return fract((h.x+h.y)*h.z);
}

void gate_path(vec2 xz, float pixel, float wetness, float frost,
		inout vec3 paint, inout float rough, inout float shine){
	vec2 q=xz-vec2(182.,-74.);
	if(abs(q.y)>3.45 || abs(q.x)>48.)return;
	float grain=mix(.5,gate_hash(floor(xz*14.)),1.-smoothstep(.025,.082,pixel));
	float mottling=sin(q.x*1.51+.64*sin(q.y*1.3))*cos(q.y*1.62+.52*sin(q.x*2.4));
	float width=mix(3.,2.14,smoothstep(-1.7,1.5,q.y));
	float shoulder=abs(q.x)-width+.11*mottling+.17*(grain-.5);
	float road=1.-smoothstep(-.17,.2,shoulder);
	float margin=smoothstep(-.06,1.25,shoulder);
	// Let the grass intermingle for a few metres. End the city paving on a
	// single broad course, rather than drawing two grids over one another.
	float band=mix(.86,2.85,margin);
	float mix_in=(1.-smoothstep(.25,band,abs(q.y)*(1.+.15*mottling)))
		*(1.-smoothstep(41.,48.,abs(q.x)));
	vec2 cell=vec2(xz.x*.91+.02,q.y*1.51+.23);
	cell.x+=gate_hash(vec2(floor(cell.y)-129.,.5))*1.87;
	vec2 edge=.5-abs(fract(cell)-.5);
	float mortar=smoothstep(.003,.026+.38*pixel,min(edge.x,edge.y*.55));
	vec3 rock=mix(vec3(.113,.138,.172),vec3(.296,.274,.242),gate_hash(floor(cell)));
	rock*=mix(.71,1.,mortar);
	vec3 moss=mix(vec3(.082,.167,.062),vec3(.209,.154,.069),.45+.32*mottling);
	vec3 color=mix(moss,rock,road)*(.93+.055*mottling+.12*(grain-.5));
	color=mix(color*(1.-.19*wetness),vec3(.76,.817,.94),frost*(.95-.63*road));
	paint=mix(paint,color,mix_in);
	rough=mix(rough,.92-.28*wetness,mix_in);
	shine=mix(shine,.13+.14*wetness,mix_in);
}

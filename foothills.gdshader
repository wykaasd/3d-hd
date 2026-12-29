shader_type spatial;
varying vec2 place;
varying float height;
float ridges(vec2 pos){
	float swell=1.2+.39*sin(pos.x*.13+cos(pos.y*.11))+.41*cos(pos.y*.14+sin(pos.x*.1));
	return swell+.17*sin(pos.x*.54+pos.y*.21)*cos(pos.y*.41);
}
void vertex(){
	place=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
	float edge=max(max(75.-place.x,place.x-270.),max(-place.y-74.,place.y-92.));
	float distant=smoothstep(.0,44.,edge);
	float valley=smoothstep(14.,37.,abs(place.y));
	valley*=mix(smoothstep(24.,40.,abs(place.y)),1.,smoothstep(62.,86.,place.x));
	float rise=7.*smoothstep(31.,46.,-place.y)*smoothstep(99.,128.,place.x);
	float river=1.-smoothstep(3.,6.,abs(place.x-94.+sin(place.y*.12)*1.3));
	float outflow=1.-smoothstep(3.,7.,abs(place.y-46.+sin(place.x*.13)));
	float estuary=1.-smoothstep(6.,14.,abs(place.y-41.));
	float cut=max(river,max(outflow,estuary)*smoothstep(264.,273.,place.x));
	height=rise+16.*distant*ridges(place)*valley*(1.-cut);
	float inset=smoothstep(94.,101.,place.x)*(1.-smoothstep(270.,273.,place.x));
	height-=inset*2.8*smoothstep(22.,31.,-place.y)*(1.-smoothstep(43.,50.,-place.y));
	// The northern valley has its own walkable terrain, tucked into these edges.
	float north=smoothstep(73.,78.,-place.y)*(1.-smoothstep(209.,220.,-place.y));
	float span=smoothstep(96.,105.,place.x)*(1.-smoothstep(243.,252.,place.x));
	height=mix(height,-5.,north*span);
	VERTEX.y+=height;
}
void fragment(){
	float leaf=fract(sin(dot(floor(place*2.),vec2(47.2,13.7)))*3721.2);
	float depth=ridges(place+vec2(1.,.5))-ridges(place-vec2(1.,.5));
	float ink=sin(.73*place.x+sin(place.y*1.31))*.46+sin(place.y*1.48+place.x*1.11)*.36+.21*leaf;
	vec3 grass=mix(vec3(.19,.29,.21),vec3(.56,.52,.25),clamp(.23*ridges(place*1.42)+leaf*.2+depth*.84,.0,1.));
	vec3 earth=grass*(.71+.13*ink);
	vec3 crag=vec3(.27,.296,.26)+.07*ink+.06*leaf;
	ALBEDO=mix(earth,crag,smoothstep(6.,21.,height)*(.64+.32*ink));
	ROUGHNESS=1.;
}

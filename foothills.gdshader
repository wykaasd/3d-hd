shader_type spatial;
uniform sampler2D cliffs:source_color,filter_nearest_mipmap,repeat_enable;
uniform sampler2D turf:source_color,filter_nearest_mipmap,repeat_enable;
uniform float snow=0.;
uniform float wet=0.;
varying vec2 place;
varying float height;
float ridges(vec2 pos){
	float swell=1.2+.39*sin(pos.x*.13+cos(pos.y*.11))+.41*cos(pos.y*.14+sin(pos.x*.1));
	return swell+.14*sin(pos.x*.304+pos.y*.21)*cos(pos.y*.278);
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
	// Carry the far reaches into the closing crags instead of a hard
	// horizon behind the last pier. The walkable banks never sample this.
	float rear=smoothstep(108.,136.,place.y)*smoothstep(97.,109.,place.x);
	height+=rear*(13.+ridges(place*.721)*10.);
	height+=smoothstep(312.,343.,place.x)*smoothstep(16.,39.,place.y)*(12.+8.*ridges(place));
	VERTEX.y+=height;
}
float seed(vec2 pt) {
	vec3 h=fract(vec3(pt.xyx)*vec3(.1031,.1077,.0954));
	h+=dot(h,h.zxy+21.719);
	return fract((h.x+h.y)*h.z);
}
float fnoise(vec2 p){
	vec2 s=floor(p), d=smoothstep(vec2(.0),vec2(1.),fract(p));
	return mix(mix(seed(s),seed(s+vec2(1,0)),d.x),mix(seed(s+vec2(0,1)),seed(s+vec2(1)),d.x),d.y);
}
void fragment(){
	vec2 p=floor(place*10.)*.1;
	vec3 norm=normalize(cross(dFdy(VERTEX),dFdx(VERTEX)));
	if(dot(norm,NORMAL)<0.)norm=-norm;
	NORMAL=normalize(mix(NORMAL,norm,.627));
	float uphill=1.-abs(dot(norm,(VIEW_MATRIX*vec4(0.,1.,0.,0.)).xyz));
	float phase=ridges(p*1.087)*.34+.19;
	vec2 cut=floor(p*1.78)*.562;
	float veins=fnoise(cut*.204+height*.011);
	float strata=fnoise(vec2(dot(cut,vec2(.081,.107)),height*.33)+veins*.183);
	float chips=seed(floor(p*2.82));
	float terraces=fract(height*.38+p.x*.031-p.y*.017+veins*.434);
	float apron=smoothstep(.17,.795,1.-uphill+veins*.427-.23);
	float moss=apron*smoothstep(.38,.89,veins*.657+.343*strata);
	vec3 rock=texture(cliffs,vec2(p.x+p.y*.67,height*.71-p.y*.55)*.232).rgb;
	vec3 meadow=texture(turf,p*.119).rgb*mix(vec3(.34,.62,.571),vec3(.616,.834,.82),phase);
	vec3 pigment=mix(vec3(.071,.093,.116),vec3(.236,.262,.305),phase);
	float ledge=clamp(.167*height+uphill*2.-.334,.0,1.);
	pigment=mix(pigment,vec3(.141,.189,.107),moss*.79);
	pigment*=.417+.487*strata+.113*chips+.249*veins;
	pigment*=.789+.33*smoothstep(.03,.13,terraces)-.09*smoothstep(.83,.979,terraces);
	meadow*=.711+veins*.328+chips*.171;
	vec3 base=mix(meadow,rock*pigment,ledge);
	float height_fog=smoothstep(2.2,14.,height);
	base=mix(base,vec3(.071,.125,.161),.274*height_fog);
	EMISSION=vec3(.029,.038,.045)*height_fog*(1.-.836*snow);
	base*=.77+.217*phase-.179*wet;
	ALBEDO=mix(base,vec3(.557,.697,.838)*(.618+.314*phase+.131*chips),snow*(1.-smoothstep(.17,.556,uphill+.116*strata)));
	ROUGHNESS=1.;
}

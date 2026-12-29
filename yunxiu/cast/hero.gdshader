shader_type spatial;
render_mode cull_disabled, specular_disabled, diffuse_lambert;
uniform sampler2D sheet : source_color, filter_nearest, repeat_disable;
uniform float moon;
uniform float sun_side = 1.;
uniform float lean;
uniform float outfit;
uniform float weapon;
uniform int direction;
uniform bool keepsake;
uniform bool is_ahe;
uniform bool seated;
uniform bool basket;
uniform float swing;

void vertex(){
	VERTEX.x += VERTEX.y * lean;
}

vec4 wicker(vec4 ink,vec2 q,bool behind){
	// Footprint of a flared split-bamboo basket in profile and from behind.
	float border=7.-floor(max(0.,q.y-4.)*.16);
	float edge=abs(q.x)-border;
	if(edge>0.||q.y<0.||q.y>=18.||(behind&&ink.a>.5))return ink;
	float braid=mod(floor((q.x+floor(q.y*.5)*2.)*.5)+floor(q.y*.5),2.);
	vec3 fiber=mix(vec3(.36,.137,.046),vec3(.61,.321,.108),braid);
	if(mod(q.y,3.)==2.)fiber*=.61;
	if(q.y<3.||q.y==15.)fiber=vec3(.77,.413,.132);
	if(q.y==0.||q.y==17.||edge>-.6)fiber=vec3(.074,.032,.027);
	if(keepsake&&q.y<7.+floor(q.x*.38)&&abs(q.x-1.)<4.)
		fiber=mix(vec3(.015,.112,.23),vec3(.098,.483,.612),step(.5,fract(q.x*.31)));
	return vec4(fiber,1.);
}

// Eye whites on the south-facing XX001 row can dominate at 1.3x.
// Keep the pupils readable and give Ahe a brief blink. The ink follows
// the authored 0,+1,0,-1 head bob independently of the animation clock.
vec3 expression(vec3 ink,vec2 p,float frame){
	float width=abs(p.x-31.5);
	float y=p.y-round(sin(frame*1.5707963));
	bool close=mod(TIME,4.673)<.108 || mod(TIME,12.191)<.092;
	if(width<5.&&y>=16.&&y<=18.){
		if(width<1.)return vec3(.919,.472,.273);
		if(width>3.8)return y==16.?ink:vec3(.881,.429,.239);
		if(close)return y==17.?vec3(.015,.009,.019):vec3(.892,.407,.253);
		if(y==16.)return width>2.?vec3(.074,.029,.036):ink;
		if(width<2.&&y==17.)return vec3(.064,.173,.142);
		if(width<2.&&y==18.)return vec3(.035,.091,.087);
		if(width>3.)return y==18.?vec3(.863,.561,.401):vec3(.017,.012,.021);
		if(y==17.)return vec3(.006,.011,.018);
		return vec3(.026,.18,.164);
	}
	if(width<4.65&&width>2.8&&y==19.)return vec3(.912,.321,.177);
	if(width<1.&&y==21.)return vec3(.612,.227,.132);
	return ink;
}

void fragment(){
	vec2 at=floor(UV*512.);
	vec2 p=mod(at,64.);
	// Small bent knees and a forward shoe under long robes. Snap the bend to
	// whole pixels in each frame, without touching the source texture.
	if(seated){
		float side=sin(float(direction)*.78539816);
		float turn=smoothstep(35.,45.,p.y);
		float hem=turn*(5.8-.7*smoothstep(49.,55.,p.y));
		p.x-=round(side*hem);
		at.x=floor(at.x/64.)*64.+clamp(p.x,0.,63.);
	}
	vec2 uv=(at+.5)/512.;
	vec4 ink=textureLod(sheet,uv,0.);
	if(is_ahe&&direction==0)ink.rgb=expression(ink.rgb,p,floor(at.x/64.));
	bool rear=direction>=3 && direction<=5;
	bool profile=direction==2||direction==6;
	float side=direction>=5?-1.:1.;
	if(outfit>.5&&p.y>23.&&p.y<54.&&ink.b>ink.r*.85&&ink.g>ink.r*.77){
		float l=dot(ink.rgb,vec3(.24,.64,.12));
		vec3 dye=outfit>1.5?vec3(1.37,.274,.154):vec3(.13,1.12,.66);
		ink.rgb=mix(ink.rgb,dye*l,.8);
	}
	if(weapon>.5){
		float t=p.y-33.;
		float dx=(p.x-31.)*side-12.+floor(t*.26);
		float width=abs(dx);
		if(t>=-9.&&t<21.&&(width<=1.||(width<=3.&&abs(t)<1.))&&(ink.a<.5||rear||profile)){
			vec3 paint=weapon>1.5?vec3(.043,.185,.232):vec3(.312,.127,.047);
			if(dx<0.)paint*=.43;
			if(t<0.)paint*=.72+.64*mod(t,2.);
			if(t==0.||t==-8.||t==19.||t==3.)paint=vec3(.96,.6,.139);
			if(t==20.||t== -9.)paint=vec3(.062,.038,.027);
			ink=vec4(paint,1.);
		}
	}
	if(basket){
		float x=profile?14.:direction==4||direction==0?0.:7.;
		vec2 loc=vec2(31.-x*side,26.+swing);
		ink=wicker(ink,p-loc,!rear);
	}
	if(ink.a<.5)discard;
	vec2 edge=vec2(sign(sun_side),-1.);
	float rim=1.-textureLod(sheet,uv+edge/512.,0.).a;
	float foot=smoothstep(37.,59.,p.y);
	vec3 fill=mix(vec3(.538,.577,.675),vec3(.34,.394,.647),moon);
	vec3 bounce=mix(vec3(1.,.68,.26),vec3(.24,.45,.89),moon);
	EMISSION=ink.rgb*fill*(1.-.24*foot)+bounce*rim*.136*(1.-foot);
	ALBEDO=ink.rgb*.593;
	NORMAL=normalize(vec3(-.09,.61,1.));
}

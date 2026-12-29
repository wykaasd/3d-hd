shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_schlick_ggx;
#include "res://diorama/sunroom.gdshaderinc"
uniform int kind;
uniform int zone;
uniform float garden_sill=0.;
uniform sampler2D traveller : filter_linear, repeat_disable;
uniform vec3 sole=vec3(0.,0.,1000.);
uniform vec2 pose;
uniform vec2 traveller_pixel=vec2(.0192);
uniform float phase=0.;
uniform float moon=0.;
uniform bool lighting_enabled=false;
uniform sampler3D sky_grid : filter_linear, repeat_disable;
uniform sampler3D lamps : filter_linear, repeat_disable;
uniform sampler2D crown : filter_linear_mipmap, repeat_disable;
uniform sampler2DArray pigments : filter_nearest_mipmap, repeat_enable;
uniform sampler2DArray relief : filter_nearest_mipmap, repeat_enable;
uniform sampler2D joinery : filter_linear_mipmap, repeat_enable;
uniform vec3 grid_origin;
uniform vec3 grid_extent;
varying vec3 wp;
varying vec3 norm;
float hash(vec2 p){
	vec3 x=fract(vec3(p.xyx)*.1031);
	x+=dot(x,x.yzx+33.33);
	return fract((x.x+x.y)*x.z);
}
vec4 pigment(vec2 p,float layer){
	return texture(pigments,vec3(p,layer));
}
vec2 bump(vec2 p,float layer){
	return texture(relief,vec3(p,layer)).rg*2.-1.;
}
vec4 cloud(vec2 p){
	return textureLod(pigments,vec3(p,7.),0.);
}
// Project the current walk frame along the same ray that passes through the
// lattice. The projection is evaluated on the actual receiving geometry.
float walking_shadow(vec3 p){
	float d=(p.z-sole.z)/window_ray.y;
	vec2 hit=p.xy-sole.xy+vec2(window_ray.x,1.)*d;
	if(d<0. || d>2.51 || hit.y<-.13 || hit.y>106.*traveller_pixel.y || abs(hit.x)>.88)return 0.;
	vec2 frame=vec2(80.,112.);
	vec2 at=pose*frame+vec2(40.,106.)+hit*vec2(1.,-1.)/traveller_pixel;
	if(any(lessThan(at-pose*frame,vec2(3.))) || any(greaterThan(at-pose*frame,frame-3.)))return 0.;
	vec2 px=1./(frame*vec2(20.,8.));
	vec2 r=px*(.53+1.47*d);
	vec2 uv=at*px;
	float a=textureLod(traveller,uv,0.).a*.36;
	a+=.16*(textureLod(traveller,uv+r,0.).a+textureLod(traveller,uv-r,0.).a);
	r.x=-r.x;
	a+=.16*(textureLod(traveller,uv+r,0.).a+textureLod(traveller,uv-r,0.).a);
	return a*(1.-.21*smoothstep(.61,2.15,d));
}
void vertex(){
	wp=(MODEL_MATRIX*vec4(VERTEX,1)).xyz;
	norm=MODEL_NORMAL_MATRIX*NORMAL;
	if(kind==2 || kind==3 || kind==14){
		float wave=sin(wp.x*.79+wp.z*1.2+phase*1.21)+.61*sin(wp.y*2.53+wp.z*1.16+phase*2.08);
		float gust=.68+.32*sin(phase*.71+wp.z*.21);
		float leaf=kind==2?smoothstep(0.,3.7,wp.y):(kind==14?.12:1.);
		VERTEX.x+=wave*gust*(.009+leaf*.036);
		VERTEX.z+=wave*.017;
	}
}
void fragment(){
	// Clip garden scenery to the transom from the active viewing angle,
	// including the closer conversational camera and short rear walls.
	if(garden_sill>0. && wp.z < -4.68 && wp.y > -.56 && CAMERA_POSITION_WORLD.z > -4.32) {
		vec3 view_ray=CAMERA_POSITION_WORLD-wp;
		vec2 window=wp.xy+view_ray.xy*((-4.32-wp.z)/view_ray.z);
		if(window.y>garden_sill || abs(window.x)>5.48) discard;
	}
	vec3 n=normalize(NORMAL);
	if(dot(n,VIEW)<0.)n=-n;
	vec3 normal=mat3(INV_VIEW_MATRIX)*n;
	vec3 a=abs(normal);
	bool top=a.y>.64;
	bool front=a.z>=a.x;
	vec2 p=top?wp.xz:(front?wp.xy:wp.zy);
	vec3 tan_u=top||front?vec3(1.,0.,0.):vec3(0.,0.,1.);
	vec3 tan_v=top?vec3(0.,0.,1.):vec3(0.,1.,0.);
	vec4 mottling=cloud(p*.121);
	vec4 rain=cloud(wp.xz*.048+wp.y*.023);
	vec2 jitter=floor(p*25.)/25.;
	float grit=(hash(jitter)-.5);
	vec3 tint=COLOR.rgb;
	vec2 face=UV2;
	vec2 corner=min(UV,1.-UV)*face;
	float edge=min(corner.x,corner.y);
	float size=min(face.x,face.y);
	float age=mottling.g*.62+rain.r*.38;
	float rough=.83;
	float shine=.13;
	float light=1.;
	vec2 detail=vec2(0.);
	vec2 bounce=vec2(0.);
	vec2 occ=vec2(0.);
	float treeshade=0.;
	if(lighting_enabled){
		vec3 sample_point=(wp+normal*.171+vec3(.0,.022,.0)-grid_origin)/grid_extent;
		float inside=smoothstep(.0,.065,min(min(sample_point.x,1.-sample_point.x),min(sample_point.z,1.-sample_point.z)));
		occ=texture(sky_grid,sample_point.xzy).rg*inside;
		bounce=texture(lamps,sample_point.xzy).rg*inside;
		vec2 tree=(wp.xz-vec2(1.18,-.87)-grid_origin.xz)/grid_extent.xz;
		treeshade=texture(crown,tree).r*inside;
	}
	if(kind==1 || kind==13){
		// Select the long axis for each post, floorboard, lintel and jamb.
		vec2 grain=p;
		vec2 dpdx=dFdx(p),dpdy=dFdy(p);
		vec2 gx=dFdx(UV.x)*dpdy-dFdy(UV.x)*dpdx;
		bool flip=size>.12?(abs(gx.x)>abs(gx.y))==(face.x>face.y):!top;
		grain=flip?p.yx:p;
		grain+=vec2(0.,.21*floor(dot(wp,abs(norm))*3.));
		vec2 q=grain*vec2(.214,.427);
		vec4 plank=pigment(q,0.);
		vec2 b=bump(q,0.);
		detail=(flip?b.yx:b)*.44;
		rough=plank.a;
		light=.98+.74*(plank.r-.5);
		float lip=(1.-smoothstep(.02,.83,edge))*smoothstep(1.32,4.5,size);
		float worn=smoothstep(.46,.83,age+plank.g*.2);
		float stain=clamp(.11*plank.g+lip*(.15+.26*worn)+.24*occ.x,0.,.7);
		tint=mix(tint,tint*.73+vec3(.29,.184,.104),stain);
		tint*=vec3(1.,.969,.937);
		light*=1.-.11*worn;
		shine=.21;
		if(kind==13){
			// Each carved band keeps its borders, even at differing lengths.
			float h=clamp(size,3.5,10.);
			vec2 xy=vec2(p.x*25./h,face.x<face.y?UV.x:UV.y)*.25;
			float line=texture(joinery,xy).g;
			float rim=texture(joinery,xy+vec2(0.,.012)).g;
			tint=mix(tint,vec3(.987,.698,.287),.77*line);
			light*=1.+(line-rim)*.34;
			shine+=line*.28;
			rough-=.18*line;
		}
	}else if(kind==14){
		vec2 loom=top?wp.xz:vec2(wp.x,-wp.y);
		vec4 silk=texture(joinery,loom*vec2(.378,.317));
		float fold=sin(loom.x*14.+1.6*sin(loom.y*2.)+sin(phase+loom.y)*.25);
		light=.958+.082*fold+.23*(silk.r-.5);
		tint=mix(tint,vec3(1.,.847,.539),silk.b*.247);
		detail=vec2(.106*fold,.039*silk.b);
		rough=.83;
		shine=.17;
	}else if(kind==15){
		vec2 screen_pos=vec2(wp.x+wp.z*.77,wp.y);
		vec2 drift=vec2(sin(wp.y*1.93+phase*.86),cos(phase*.53+wp.x*.81))*.005;
		vec4 paper=texture(joinery,screen_pos*.231+drift);
		float fibre=.092*grit+.162*(paper.r-.5);
		float border=1.-smoothstep(.2,2.1,edge);
		float soot=(zone==0?.41:.26)*paper.a*(1.-moon*.35);
		float glow=.76+moon*.415+fibre-soot-.13*border;
		EMISSION=tint*glow*vec3(1.,.965,.897)+moon*vec3(.082,.038,.015);
		if(chamber>.5)EMISSION=mix(EMISSION*vec3(1.25,1.18,1.09),vec3(.155,.267,.421)*(.86+paper.g*.32),moon);
		tint*=.175;
	}else if(kind==2 || kind==3){
		vec2 leaf_uv=p*.343+wp.y*vec2(.017,.052);
		vec4 leaf=pigment(leaf_uv,4.);
		if(kind==2 && leaf.g<.14 && mottling.g<.41 && tint.g>tint.r*1.11 && abs(norm.y)>.31)discard;
		float w=(leaf.r-.5)*.69+(rain.r-.5)*.43;
		float upper=smoothstep(.38,.87,leaf.b)*smoothstep(.27,.74,age);
		float thin=(1.-abs(dot(n,VIEW)))*smoothstep(.35,.83,leaf.r);
		tint+=thin*vec3(.121,.104,.027)*(1.-moon)*(.96-.71*occ.r);
		tint+=vec3(.101,.079,.017)*upper;
		float green=smoothstep(.0,.12,tint.g-tint.r);
		tint*=mix(vec3(1.,.947,.976),vec3(.904,1.005,.91),green);
		light=.985+w;
		detail=bump(leaf_uv,4.)*.45;
		normal=normalize(mix(normal,vec3(0.,1.,0.),kind==2?.5:.26));
		rough=.932;
		shine=.061;
	}else if(kind==4){
		// Warm silk and paper. Keep the centre lighter than the unlit rims.
		float warm=smoothstep(.08,.52,tint.r-tint.b);
		float wick=.95+.056*sin(phase*4.7+wp.x*2.)+.032*sin(phase*7.7+wp.z);
		EMISSION=tint*(.647+.16*age+moon*.455)*mix(1.,wick,warm);
		EMISSION+=vec3(.164,.059,.008)*moon*warm;
		if(chamber>.5)EMISSION+=tint*(.29+.33*moon);
		tint*=.29;
	}else if(kind==5 || kind==6){
		vec2 surface=kind==5?wp.xz:vec2(wp.x,wp.y);
		vec2 uv=kind==5?surface*vec2(.147,.58):surface*vec2(.93,.078);
		vec2 flow=kind==5?vec2(-.077,.082):vec2(.005,.379);
		vec2 advection=cloud(uv*.31+phase*flow*.39).rg-.5;
		vec4 rip=cloud(uv+advection*.13+phase*flow);
		float crest=smoothstep(.692,.902,rip.x*.67+rip.g*.33);
		if(kind==5){
			vec3 rich=vec3(.037,.203,.244);
			tint=mix(tint*vec3(.75,.95,.946),rich,.18+.28*occ.g+.18*occ.r);
			tint*=.98+.53*(rip.r-.5)+.31*(mottling.b-.5);
			EMISSION=tint*.12+vec3(.89,1.,.92)*crest*.71*(1.-moon*.66);
			detail=(rip.rg-.5)*.73;
			rough=.39;
			shine=.38;
		}else{
			vec2 stream=vec2(wp.x+wp.z*.06,wp.y);
			vec2 trails=cloud(stream*vec2(1.39,.062)+vec2(.0,phase*.427)).rg;
			float ribbon=cloud(stream*vec2(.79,.007)+vec2(rip.r*.012,phase*.055)).b;
			float foam=smoothstep(.53,.84,trails.g*.52+ribbon*.48);
			float wet=smoothstep(.24,.71,rip.x*.37+.63*ribbon);
			tint=mix(vec3(.099,.356,.421),vec3(.714,.861,.852),wet*.646+.237*foam+.11*trails.r);
			light=.843+.21*rip.g;
			EMISSION=tint*(.184+.29*trails.r)+vec3(.74,.92,.97)*foam*.33;
			detail=vec2((trails.r-.5)*.32,.03);
			rough=.48;
			shine=.15;
		}
	}else if(kind==8){
		// Lap joints, glaze wear and moss follow the modelled eave sections.
		vec2 q=p*.383;
		vec4 ceramic=pigment(q,2.);
		float lip=(1.-smoothstep(.075,.6,edge))*smoothstep(.76,2.,size);
		float chips=smoothstep(.5,.91,age+.32*ceramic.g);
		float course=fract((wp.z+wp.y*.32)*4.3+wp.x*.022);
		float join=1.-smoothstep(.022,.121,course);
		float bevel=1.-smoothstep(.04,.135,abs(course-.175));
		light=.96+.77*(ceramic.x-.5)+.19*(rain.r-.5);
		light*=1.-.14*lip+.13*bevel-.19*join;
		tint=mix(tint,tint*vec3(.62,.83,.83)+vec3(.116,.123,.056),chips*.46);
		tint+=vec3(.041,.044,.036)*lip*ceramic.r;
		rough=ceramic.a;
		detail=bump(q,2.)*.39+vec2(0.,(bevel-join)*.16);
		shine=.24;
	}else if(kind==9){
		METALLIC=.24;
		rough=.49;
		shine=.38;
		tint=mix(tint,tint*vec3(.61,.77,.79),smoothstep(.55,.75,age)*.72);
	}else if(kind==10){
		// Triplanar slate with irregular sediment lines and broad mineral bands.
		vec3 weight=pow(a,vec3(4.));
		weight/=max(.001,weight.x+weight.y+weight.z);
		vec3 tex=wp*vec3(.19,.224,.19);
		vec3 alts=tex+vec3(.127,0.,.016)*rain.x;
		vec4 rock=pigment(alts.zy,3.)*weight.x+pigment(tex.xz,3.)*weight.y+pigment(tex.xy,3.)*weight.z;
		vec2 crag=top?tex.xz:(front?tex.xy:alts.zy);
		detail=bump(crag,3.)*.64;
		float damp=1.-smoothstep(-1.1,1.6,wp.y);
		float ledge=smoothstep(.13,.82,normal.y)*.42;
		float moss=smoothstep(.57,.91,rock.g*.53+ledge+rain.g*.39+.17*damp);
		light=.99+.89*(rock.r-.49)+.17*(rock.b-.54)+.21*(rain.x-.5);
		light*=.845+.155*smoothstep(-.5,4.2,wp.y);
		// One continuous, dipping seam across adjoining pieces. Separate the
		// reflective cleavage from rusty layers and the narrow dark undercut.
		float distance_along=dot(wp.xz,vec2(.82,-.51));
		float bend=wp.y+distance_along*.164+.34*rain.g+.14*mottling.r;
		vec4 slate=pigment(vec2(distance_along*.079,bend*.37),3.);
		float seam=smoothstep(.57,.82,slate.g)*(.98-.79*a.y);
		float vein=fract(bend*.934+slate.b*.175);
		float flake=1.-smoothstep(.018,.113,abs(vein-.505));
		float crack=1.-smoothstep(.018,.081,abs(vein-.43));
		light*=1.+(slate.r-.49)*.51+seam*(.38*flake-.52*crack);
		tint=mix(tint,tint*vec3(1.24,.99,.83),seam*.67);
		detail.y+=seam*(flake-crack)*.21;
		tint+=vec3(.091,.112,.112)*smoothstep(.47,.82,slate.r)*max(.0,normal.y);
		tint=mix(tint,tint*vec3(.73,.95,.51)+vec3(.026,.098,.004),moss*.91);
		tint*=1.-damp*.15;
		rough=clamp(rock.a-damp*.32,.39,1.);
		shine=.19+.08*damp;
	}else if(kind==7 || kind==12){
		vec2 q=p*.33;
		vec4 stone=pigment(q,1.);
		float wet=smoothstep(.41,.85,rain.r*.67+stone.g*.33);
		float lip=(1.-smoothstep(.12,1.06,edge))*smoothstep(1.13,5.8,size);
		float broken=smoothstep(.41,.86,age+.12*stone.g);
		light=1.01+.55*(stone.r-.5)+.17*(rain.x-.5);
		light*=1.-.115*wet-.14*lip*broken;
		light+=lip*.092*smoothstep(.33,.64,stone.r);
		tint=mix(tint,tint*vec3(.69,.84,.58),smoothstep(.48,.98,stone.g)*(.17+lip*.57+occ.x*.41));
		detail=bump(q,1.)*.425;
		rough=clamp(stone.a-.17*wet,.35,.98);
		shine=.23;
		if(kind==12 && !top){
			vec2 block=p*vec2(1.43,4.27);
			block.x+=floor(block.y)*.51;
			vec2 gap=abs(fract(block)-.5);
			float grout=smoothstep(.397,.494,max(gap.x,gap.y));
			light*=1.-grout*.37+.21*(hash(floor(block))-.5);
			detail.y+=.23*grout*sign(fract(block.y)-.5);
		}
	}else{
		float layer=(!top || zone==0 || kind==11)?5.:6.;
		vec2 q=p*.346;
		vec4 clay=pigment(q,layer);
		light=.99+.65*(clay.r-.5)+.19*(mottling.x-.48);
		tint*=mix(vec3(1.),vec3(.82,.88,.77),clay.g*.42);
		detail=bump(q,layer)*.32;
		rough=clay.a;
		if(kind==11){
			float streak=texture(joinery,p*.156).r;
			float base=1.-smoothstep(.05,1.065,wp.y+.17*streak);
			float mark=smoothstep(.47,.88,streak+base*.21+.08*occ.x);
			light*=1.-.19*mark-.075*base;
			tint=mix(tint,vec3(.741,.624,.484),mark*.285+base*.15);
		}
	}
	if(kind!=4 && kind!=15){
		float airborne=zone==0?0.:1.;
		float overcast=textureLod(pigments,vec3(wp.xz*.021+vec2(.005,-.0022)*phase,7.),1.8).r;
		float shadow=smoothstep(.247,.612,overcast);
		float open_sky=1.-occ.y*.66;
		float cover=treeshade*airborne*(1.-smoothstep(1.46,4.45,wp.y));
		vec2 breeze=vec2(sin(phase*1.01+wp.x*.7),cos(phase*.82+wp.z*.75))*.012;
		float leaves=textureLod(pigments,vec3(wp.xz*.182+breeze,7.),.7).g;
		float mote=cover*smoothstep(.21,.72,leaves);
		float direct=airborne*(1.-moon)*open_sky;
		tint*=mix(vec3(1.),mix(vec3(.849,.896,.986),vec3(1.094,1.071,.998),shadow),direct);
		tint*=1.-mote*vec3(.41,.338,.219)*(1.-moon*.71);
		tint+=vec3(.039,.029,.014)*direct*cover*(1.-smoothstep(.18,.36,leaves));
		float cavity=.295*occ.x+.127*occ.y;
		if(kind==2 || kind==3)cavity*=.67;
		if(zone==0)cavity*=.74;
		if(kind==5 || kind==6)cavity*=.44;
		tint*=1.-cavity*vec3(1.,.91,.766);
		EMISSION+=(vec3(.69,.263,.069)*bounce.x+vec3(.037,.39,.49)*bounce.y)*(.013+.412*moon)*(.39+tint);
		light+=grit*.071;
	}
	if(chamber>.5 && kind!=15 && kind!=4){
		vec3 keydir=normalize(vec3(window_ray.x,1.,-window_ray.y));
		vec2 through=sun_reach(wp+.127*normal+.041*keydir,grid_origin,grid_extent);
		float incidence=max(.0,dot(normal,keydir));
		float beam=window_light(wp,.0);
		if(beam>.006)beam*=1.-.94*walking_shadow(wp);
		float dust=textureLod(pigments,vec3((wp.xz+wp.y*keydir.xz)*.29+vec2(.006,.009)*phase,7.),0.).r;
		float direct=beam*through.x*(.83+.27*dust)*(.26+1.34*incidence);
		float skirt=window_light(wp,.44)*through.y;
		float spill=through.y*(.64+.36*normal.y);
		float grazing=pow(1.-abs(dot(n,VIEW)),2.);
		float warm=sin(moon*3.14);
		vec3 sunlight=mix(vec3(1.,.826,.535),vec3(.275,.51,.93),moon);
		sunlight=mix(sunlight,vec3(1.08,.505,.167),warm*.64);
		float night_energy=mix(1.,.5,moon);
		float glitter=pow(max(.0,dot(normal,normalize(mat3(INV_VIEW_MATRIX)*VIEW+keydir))),kind==9?34.:14.);
		vec3 reflected=sunlight*night_energy*((shutter==3?.70:.96)*direct+.145*skirt);
		EMISSION+=reflected*(.081+tint*light)*(.98+.41*grazing);
		EMISSION+=sunlight*night_energy*glitter*beam*through.x*(kind==9?.64:.097);
		EMISSION+=tint*vec3(.143,.178,.218)*spill*(1.-.68*moon);
		float pools=dot(bounce,vec2(.71,.46));
		tint*=1.-.225*occ.r;
		EMISSION+=vec3(.39,.124,.022)*pools*(.35+.65*moon)*(.23+tint);
		if(wp.y<-.79){tint*=.41;EMISSION*=.025;}
	}
	vec3 perturb=tan_u*detail.x+tan_v*detail.y;
	normal=normalize(normal+perturb-normal*dot(perturb,normal));
	NORMAL=normalize(mat3(VIEW_MATRIX)*normal);
	vec3 col=clamp(tint*light,vec3(.0),vec3(1.16));
	ROUGHNESS=rough;
	SPECULAR=shine;
	ALBEDO=OUTPUT_IS_SRGB?col:pow(col,vec3(2.2));
}

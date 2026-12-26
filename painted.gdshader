shader_type spatial;
render_mode cull_disabled;
#include "res://sight.gdshaderinc"
#include "res://qinghe_relief.gdshaderinc"
uniform int material_quality = 1;
uniform vec3 sight_focus;
uniform float sight_amount=0.;
uniform float sight_near=0.;
uniform float night;
uniform bool town_palette;
uniform bool built=false;
uniform bool quay=false;
uniform bool can_clear=false;
uniform float house_width=0.;
uniform vec3 tile_glaze = vec3(1.);
uniform bool lit_windows;
uniform bool lit_lamps;
uniform float lighting_offset;
uniform float snow;
uniform float wet=0.;
uniform sampler2D fibres : filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D tiles : filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D stone_blocks : filter_linear_mipmap_anisotropic,repeat_enable;
varying float up;
varying vec3 spot;
varying vec3 axis;
varying vec3 pigment;
varying float seed;
void vertex(){
	up=abs((MODEL_MATRIX*vec4(NORMAL,0.)).y);
	spot=VERTEX;
	axis=abs(NORMAL);
	pigment=COLOR.rgb;
	seed=fract(dot(MODEL_MATRIX[3].xz,vec2(.28317,.37291)));
}
float grain(vec3 point){
	vec3 bits=fract(point*.1031);
	bits+=dot(bits,bits.yxz+33.33);
	return fract((bits.x+bits.y)*bits.z);
}
void fragment(){
	if (!IN_SHADOW_PASS && sight_amount>0.) {
		float mask=sight_mask(VERTEX,(VIEW_MATRIX*vec4(sight_focus,1.)).xyz);
		float amount=max(mask,sight_near)*sight_amount;
		// Limit the stipple to a narrow reveal edge once the camera has settled.
		if(town_palette) amount=mix(amount,smoothstep(.19,.39,amount),smoothstep(.55,1.,sight_amount));
		if(can_clear) amount=sight_amount;
		if (sight_noise(FRAGCOORD.xy)<amount) discard;
	}
	vec3 base=pigment;
	float pixel=max(length(dFdx(spot)),length(dFdy(spot)));
	// The 31 cells per metre noise is not mipmapped. Fold its contrast
	// into the mean as a cell approaches a single pixel in the distance.
	float fine=1.-smoothstep(.011,.043,pixel);
	float dirt=.5;
	if(material_quality>0) dirt=mix(.5,grain(floor(spot*31.)),fine);
	float wear=.955;
	// The full building pass supplies its own timber grain and plaster.
	if(!town_palette || !built){
		float wood=smoothstep(.04,.17,base.r-base.b);
		float fibre=.5;
		float streak=0.;
		if(material_quality>0){
			fibre=mix(.5,grain(floor(spot*vec3(24.,3.,22.))),fine);
			streak=sin(spot.y*58.+sin(spot.x*4.3+spot.z*3.)*1.35)*(1.-smoothstep(.021,.053,pixel));
		}
		wear+=.15*(dirt-.5)+wood*(.12*fibre+.024*streak);
	}
	float tint=.82+.18*smoothstep(.0,1.3,spot.y);
	ALBEDO=mix(base,vec3(dot(base,vec3(.31,.56,.13))),.13)*wear*tint;
	float paper=lit_windows?smoothstep(.72,.86,base.r)*smoothstep(.23,.42,base.g)*(1.-smoothstep(.64,.81,base.b)):0.;
	float lamp=lit_lamps?smoothstep(.56,.78,base.r)*(1.-smoothstep(.15,.28,base.g))*smoothstep(.68,1.5,spot.y):0.;
	float lanterns=smoothstep(lighting_offset,lighting_offset+.62,night);
	float pane=paper*smoothstep(.58,1.,spot.y);
	ROUGHNESS=.89;
	SPECULAR=.18;
	EMISSION=paper*base*vec3(.19,.15,.08)+lanterns*(pane*vec3(.9,.41,.085)+lamp*vec3(1.,.31,.038));
	if(town_palette){
		// Blender's vertex paint is linear. In Compatibility the lighting pass
		// takes display colours. Decode the small palette before layering detail.
		if(OUTPUT_IS_SRGB) ALBEDO=mix(ALBEDO,pow(max(ALBEDO,vec3(0.)),vec3(.4545)),.74);
		if (built){
			vec3 paint=pow(max(base,vec3(.0001)),vec3(.4545));
			float level=mod(spot.y+.025,3.22);
			float house=step(.01,house_width);
			float side=step(axis.z,axis.x);
			float along=mix(spot.x,spot.z,side);
			vec2 wall=vec2(along,mix(spot.y,spot.z,step(.77,axis.y)));
			vec2 shift=vec2(seed,.713*seed);
			vec3 lime=texture(fibres,wall*vec2(.245,.25)+shift).rgb;
			vec3 wash=.5+.72*(lime.bgr-.5);
			if(material_quality>0) wash=texture(fibres,wall*vec2(.071,.122)-shift).rgb;
			float roof=(1.-smoothstep(.115,.22,base.r))*smoothstep(.012,.031,base.b-base.r)*(1.-smoothstep(.025,.085,base.g-base.b));
			float plaster=house*smoothstep(.55,.625,base.r)*smoothstep(.46,.535,base.g)*smoothstep(.3,.375,base.b);
			float ochre=smoothstep(.05,.12,paint.r-paint.g)*smoothstep(.48,.71,paint.g);
			paper*=1.-plaster;
			pane=paper*smoothstep(.55,.9,spot.y);
			float vertical=smoothstep(.071,.108,base.r)*(1.-smoothstep(.32,.49,base.r));
			vec2 cedar=mix(wall.yx,wall,vertical);
			float veins=lime.r;
			if(material_quality>0) veins=texture(fibres,cedar*vec2(.61,.198)+shift).r;
			float patina=.145*(lime.g-.5)+.18*(wash.b-.5);
			float toe=1.-smoothstep(-.2,1.1,spot.y+.46*(lime.b-.5));
			float eaves=house*(.99-.46*smoothstep(1.94,3.25,level));
			float occlusion=mix(1.,eaves,house)*(.94+.06*smoothstep(.0,.14,level))*(1.-.2*toe);
			float lacquer=1.-smoothstep(.30,.56,base.r);
			vec3 timber=mix(paint,vec3(.46,.277,.164),.16*lacquer);
			timber=mix(timber,vec3(.44,.38,.30),patina*.65+.06*toe);
			timber*=.899+.105*seed+.39*(veins-.48)+patina;
			timber+=vec3(.04,.026,.014)*smoothstep(.36,.86,veins);
			// A darker timber band at the foot, with limewash bleeding into masonry.
			vec3 stucco=mix(vec3(.59,.558,.466),vec3(.98,.927,.808),clamp(.09+.6*lime.g+.53*wash.g+patina,0.,1.));
			float damp=1.-smoothstep(.06,1.65,spot.y+.47*(lime.b-.52));
			stucco=mix(stucco,vec3(.288,.316,.234),damp*(.36+.5*lime.b));
			stucco*=mix(vec3(.91,.933,.982),vec3(1.03,.994,.92),seed);
			float brick_y=spot.y*5.1;
			vec2 brick=vec2(along*2.34+.5*mod(floor(brick_y),2.),brick_y);
			vec2 joint=min(fract(brick),1.-fract(brick));
			// Preserve the energy of the narrow mortar seam as it recedes.
			// Use continuous wall coordinates before the alternating row offset.
			float masonry_detail=1.-smoothstep(.045,.178,pixel);
			float seam_width=.045+min(.238,1.9*pixel);
			float border=(1.-smoothstep(.008,seam_width,min(joint.x*1.68,joint.y)))
				*(.053/(seam_width+.008));
			vec3 ash=mix(vec3(.28,.30,.30),vec3(.54,.52,.45),lime.g);
			ash*=.827+.27*mix(.5,grain(vec3(floor(brick),1.7)),masonry_detail)+.21*mix(.08,border,masonry_detail);
			stucco=mix(stucco,ash,1.-smoothstep(.62,.72,spot.y+.15*lime.g+.06*lime.b));
			float slate=step(.243,base.r)*step(abs(base.r-base.g),.085)*(1.-plaster);
			vec3 finish=mix(timber,ash,slate);
			finish=mix(finish,stucco,plaster)*occlusion;
			// Align each tile valley with the existing raised ribs on the mesh.
			float apron=step(2.83,spot.y)*(1.-step(3.97,spot.y))*step(5.,house_width)*step(1.91,spot.z)*step(8.,house_width);
			float span=max(.1,house_width+mix(.87,.52,apron));
			float phase=(spot.x/span+.5)*floor(span*4.6)*.5;
			float slope=mix(3.48-abs(spot.z-.05),1.39-abs(spot.z-2.23),apron);
			vec2 clay_uv=mix(vec2(spot.x*.297,spot.z*.32),vec2(phase*.125,slope*.369),house);
			vec3 clay=texture(tiles,clay_uv,.22).rgb;
			float pooled=smoothstep(.5,.86,wash.g*.5+lime.g*.28+lime.b*.22);
			vec3 blue=mix(vec3(.16,.219,.249),vec3(.345,.426,.43),clay.b*.76+seed*.24);
			blue*=tile_glaze*(.594+clay.g*.46+patina)*mix(vec3(.74,.852,.915),vec3(1.13,1.053,.995),seed);
			blue=mix(blue,vec3(.355,.37,.209),pooled*.42);
			blue+=vec3(.048,.043,.032)*smoothstep(.25,.34,paint.r);
			blue*=mix(.94,1.10,smoothstep(.1,2.9,slope));
			blue*=1.-wet*.21;
			finish=mix(finish,blue,roof);
			float height=mix(.0032*veins,.0047*lime.g,plaster)+slate*.012*(1.-border*masonry_detail);
			height=mix(height,.032*mix(.47,clay.r,1.-smoothstep(.036,.128,pixel)),roof);
			NORMAL=surface_relief(VERTEX,NORMAL,height*(1.-smoothstep(.052,.195,pixel)),material_quality);
			ROUGHNESS=mix(.78+.09*lime.g,.737+.122*clay.b-.245*wet,roof);
			SPECULAR=.16+.051*roof+.045*ochre;
			// Paper shades are lit from within. Vary bays independently and leave
			// the white gables unlit at dusk.
			float unit_width=house_width>0.?house_width*.2:1.7;
			float bay=grain(vec3(floor(along/unit_width+.5),floor(spot.y/3.22),floor(seed*43.)));
			float lamp_core=pow(clamp(abs(dot(VIEW,NORMAL)),0.,1.),2.4);
			float falloff=.63+.37*smoothstep(.66,1.62,level)*(1.-smoothstep(1.85,2.69,level));
			float glow=lanterns*mix(.28,1.,smoothstep(.03,.65,bay))*(.87+.19*seed)*falloff;
			vec3 silk=mix(vec3(.57,.398,.219),vec3(.95,.797,.55),.44*lime.g+.45*bay);
			silk*=mix(.74,1.05,smoothstep(.49,1.86,level))*mix(.83,1.,seed);
			finish=mix(finish,silk*occlusion,paper);
			finish=mix(finish,paint*.92,lamp);
			finish=soften_pigment(finish,.056*(1.-max(paper,lamp)));
			ALBEDO=OUTPUT_IS_SRGB?finish:pow(max(finish,vec3(0.)),vec3(2.2));
			EMISSION=pane*vec3(1.,.57,.214)*(.058+glow*(.71+.24*lime.g));
			EMISSION+=lamp*mix(vec3(.80,.118,.021),vec3(1.45,.68,.155),lamp_core)*(.055+lanterns*.91);
		}else if(quay){
			// Cut stone and timber along the embankments share the bridge geometry.
			vec2 projected=mix(vec2(mix(spot.x,spot.z,step(axis.z,axis.x)),spot.y),spot.xz,step(.59,axis.y));
			vec2 crossway=mix(projected,projected.yx,1.-step(99.,spot.x));
			vec3 stone=texture(stone_blocks,crossway/vec2(10.9,8.7)).rgb;
			vec3 mineral=.5+.72*(stone-vec3(.57,.73,.54));
			if(material_quality>0) mineral=texture(fibres,projected*.37).rgb;
			float timber=smoothstep(.074,.163,base.r-base.g);
			float damp=1.-smoothstep(-.37,.32,spot.y+.16*(mineral.b-.5));
			float path=step(.78,axis.y)*step(.147,spot.y);
			float joint=mix(.882+.26*mineral.g,.604+.495*stone.g,path);
			ALBEDO*=mix(joint*(.74+.33*stone.b+.11*mineral.g),.74+.43*mineral.r,timber);
			ALBEDO=mix(ALBEDO,vec3(.14,.202,.128),damp*(.43+.38*mineral.g));
			ALBEDO*=1.-wet*.2;
			float depth=mix(.011*mineral.g+.021*stone.r*path,.004*mineral.r,timber);
			NORMAL=surface_relief(VERTEX,NORMAL,depth*(1.-smoothstep(.05,.19,pixel)),material_quality);
			ROUGHNESS=.89-.326*wet-.095*damp;
		}else{
			ALBEDO=mix(ALBEDO,vec3(dot(ALBEDO,vec3(.3,.58,.12))),.075);
		}
	}
	ALBEDO=mix(ALBEDO,vec3(.85,.91,1.),snow*smoothstep(.56,.92,up)*smoothstep(2.1,3.35,spot.y)*(.8+.2*dirt));
}

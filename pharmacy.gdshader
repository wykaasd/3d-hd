shader_type spatial;
render_mode cull_disabled;
#include "res://sight.gdshaderinc"
#include "res://qinghe_relief.gdshaderinc"

uniform float removal = 0.;
uniform float night = 0.;
uniform bool forge = false;
uniform bool silks = false;
uniform bool clay = false;
uniform bool flat_pass = false;
uniform sampler2DArray swatches : source_color,filter_nearest_mipmap,repeat_enable;
// Daylight, sun arc, sunset colour, cloud cover.
uniform vec4 sky_light = vec4(1., .2, 0., 0.);
uniform sampler2D contact : filter_linear, repeat_disable;
uniform sampler2D fibers : filter_linear_mipmap_anisotropic, repeat_enable;
varying vec3 local;
varying vec3 pigment;
varying vec3 axis;
varying vec4 finish;
varying vec3 glow;

float match_pigment(vec3 color, vec3 sample_color) {
	vec3 d = color - sample_color;
	return 1. - smoothstep(.00008, .00085, dot(d, d));
}

void vertex() {
	local = VERTEX;
	axis = NORMAL;
	pigment = COLOR.rgb;
	// Preserve the measured lamp, paper and forge colours when bringing in
	// the new metre-scale UVs and atlas coordinates.
	float brass = max(match_pigment(pigment,vec3(.745,.420,.106)),
		match_pigment(pigment,vec3(.745,.344,.062)));
	float steel = forge ? max(match_pigment(pigment,vec3(.176,.243,.298)),
		match_pigment(pigment,vec3(.560,.737,.754))) : 0.;
	float rug = float(local.y > .01 && local.y < .065 && !forge);
	float cloth = max(rug, float(silks && abs(local.x)>.74 && local.y>.39 &&
		local.y<4.32 && local.z> -3.96 && local.z<2.16 && abs(local.x)<5.63));
	float pane = match_pigment(pigment,vec3(1.,.66,.204));
	float paper = float(abs(local.x)>5.81 || abs(local.z)>3.61);
	float heat = forge ? match_pigment(pigment,vec3(1.,.071,.001)) : 0.;
	float coal = forge ? match_pigment(pigment,vec3(1.,.433,.005)) : 0.;
	finish = vec4(brass, steel, cloth, rug);
	glow = vec3(pane * paper, pane * (1.-paper), heat + .68*coal);
	if (heat > .5 && VERTEX.y > .93) {
		float wave = TIME * 5. + VERTEX.x * 10.;
		VERTEX.x += .055 * sin(wave);
		VERTEX.y += .087 * cos(wave * 1.17);
	}
}

// Local contact lighting in 8 cm voxels, packed as 8 x 8 horizontal slices.
// The visibility comes from each room's actual exported meshes, including props.
vec2 slice_uv(vec2 p, float layer) {
	return (vec2(mod(layer,8.), floor(layer*.125)) + p) * .125;
}

float visibility_at(vec3 p) {
	vec2 plane = clamp(p.xz/vec2(12.8,8.64) + .5, .005, .995);
	float y = clamp(p.y*12.5 - .5, 0., 62.999);
	float k = floor(y);
	return mix(texture(contact,slice_uv(plane,k)).r,
		texture(contact,slice_uv(plane,k+1.)).r, fract(y));
}

// A soft projection of the side windows. Position follows the sun rather than
// the camera. The grid softens with distance and in overcast weather.
float lattice(vec3 point) {
	float afternoon = smoothstep(.39,.61,sky_light.y);
	float x = mix(point.x,-point.x,afternoon) + 5.9;
	float along = point.z + x*(.33 + .19*sin(3.14159*sky_light.y));
	float up = point.y + x*(.60 + .74*sin(3.14159*sky_light.y));
	vec2 window = vec2(along-.66, up-2.4);
	float blur = .045 + .024 * max(x,0.);
	float edge = 1. - smoothstep(.81,1.16,
		max(abs(window.x)/1.42,abs(window.y)/1.34));
	float post = abs(fract(window.x/.244+.5)-.5)*.244;
	float bar = abs(fract((window.y+.34)/.91+.5)-.5)*.91;
	float light = smoothstep(.004,blur,post) * smoothstep(.008,blur,bar);
	return edge * (.36 + light*.64) * (1. - .9*sky_light.w) *
		sky_light.x * smoothstep(.15,1.,x) * abs(2.*afternoon-1.);
}

void fragment() {
	if (!IN_SHADOW_PASS && removal>0. && sight_noise(FRAGCOORD.xy)<removal) discard;
	vec3 n = normalize(axis) * (FRONT_FACING ? 1. : -1.);
	vec3 direction = abs(n);
	vec2 uv = direction.y>.59 ? local.xz : (direction.x>direction.z ? local.zy : local.xy);
	float floorboard = float(direction.y>.9 && abs(local.y)<.008);
	float metal = max(finish.r,finish.g);
	float wood = smoothstep(.025,.135,pigment.r-pigment.b) * (1.-metal) * (1.-finish.b);
	float board = floor(local.z/.38);
	vec2 grain_uv = uv * vec2(.35,.87) + vec2(.37,.13)*board*floorboard;
	vec2 fabric_uv = uv * .72;
	vec2 mat_uv = mix(grain_uv, fabric_uv, finish.b);
	vec3 detail = texture(fibers,mat_uv).rgb;
	vec3 cloth = texture(swatches,vec3(UV,round(UV2.x))).rgb;
	float timber = detail.r-.5;
	float mineral = detail.g-.5;
	float stitch = detail.b-.42;
	float relief = mix(.28*mineral, .63*timber+.12*mineral, wood);
	relief = mix(relief, stitch*.44+mineral*.09, finish.b);
	float plush = finish.a;
	if (plush>.5) {
		// Tonal lozenge motifs interrupt the plain cotton ground.
		vec2 pattern = abs(fract(local.xz*1.78+.5)-.5);
		float motif = abs(dot(pattern,vec2(1.))-.384);
		relief += .052*(1. - smoothstep(.006,.045,motif));
	}
	vec3 base = pow(max(pigment,vec3(.0013)),vec3(.779));
	float luma = dot(base,vec3(.28,.62,.1));
	base = mix(base,vec3(luma), .059 + .058*wood);
	base *= (1. + relief*.59)*mix(vec3(1.),cloth*(1.16+.091*floorboard),.87);
	// A pale lip and a narrow dark bevel on each plank catch glancing light.
	float seam = abs(fract(local.z/.38+.5)-.5)*.38;
	float aa = clamp(fwidth(local.z),.001,.048);
	float edge = smoothstep(.004,.014+aa,seam)-smoothstep(.014,.026+aa,seam);
	base *= 1. + floorboard * (.145*edge-.25*(1.-smoothstep(.0,.014+aa,seam)));
	float ao = visibility_at(local+n*.114);
	float exposure = smoothstep(.21,.94,ao);
	float open = clamp(.40+.77*ao,.54,1.);
	float sun = lattice(local) * max(.0, n.y+.22*abs(n.x)) * exposure;
	float cloud = sky_light.w;
	float day = sky_light.x;
	float dusk = sky_light.z;
	vec3 skylight = mix(vec3(.152,.198,.324),vec3(.291,.318,.352),day);
	skylight = mix(skylight,vec3(.32,.18,.139),dusk*.66);
	// Soft blue fill in the corners keeps dark varnish and ceramic silhouettes legible.
	vec3 bounce = base * skylight * (.68 + .39*exposure);
	bounce += vec3(.013,.017,.034) * (1.-luma) * (.81+night*.19);
	vec3 warm = mix(vec3(.98,.81,.55),vec3(1.,.56,.31),dusk);
	bounce += sun * warm * (.164 + base*.81);
	// The bounce from lamp sleeves is wider and warmer than the flame itself.
	float wall_fill = smoothstep(.4,2.3,local.y) * (1.-smoothstep(3.35,5.1,local.y));
	float lanterns = smoothstep(.95,3.41,-local.z) + .56*smoothstep(3.8,5.5,abs(local.x));
	bounce += (base+.058)*vec3(.31,.19,.092)*wall_fill*lanterns*(.72+night*.36);
	float floor_light = max(n.y,0.) * (1.-smoothstep(.0,1.32,local.y));
	bounce += base * vec3(.07,.083,.11) * day * floor_light;
	vec3 metal_tint = mix(vec3(.89,.58,.22),vec3(.53,.75,.85),finish.g);
	float glance = pow(1.-clamp(dot(VIEW,NORMAL),0.,1.),3.);
	bounce += metal_tint * metal * (.071+.139*glance) * (.77+detail.g*.4);
	// Paper screens, lanterns and the coals have separate emission curves.
	float window = glow.x;
	float lamp = glow.y;
	float diffusion = .56+.44*smoothstep(.87,3.93,local.y);
	vec3 paper = mix(vec3(.10,.159,.242),vec3(.82,.71,.55),day);
	paper = mix(paper,vec3(.81,.397,.17),dusk*.79);
	paper = mix(paper,paper.bgr,cloud*.32);
	vec3 glow_color = window * paper * diffusion * (1.+mineral*.17);
	float wick = .985+.012*sin(TIME*3.7+local.x)+.011*cos(TIME*5.1);
	glow_color += lamp * vec3(1.,.596,.175) * (.83+.16*night) * wick;
	if (forge) {
		float wave = .92 + .16*sin(TIME*7.+local.x*12.+local.y*4.);
		glow_color += glow.z * mix(vec3(1.28,.74,.103),vec3(1.,.215,.027),
			smoothstep(.7,1.31,local.y)) * wave;
		bounce += base * vec3(.045,.086,.12);
	}
	ALBEDO = base * open * (1.03-.76*window-.57*lamp);
	EMISSION = bounce * open * .808 + glow_color*vec3(1.133,.908,.81);
	ROUGHNESS = clamp(.81-.145*wood-.34*metal+.12*finish.b+.09*mineral,.31,.94);
	SPECULAR = .18+.18*wood+.37*metal;
	METALLIC = .41*metal;
	NORMAL = from_height(VERTEX,NORMAL,relief*(.003+.003*wood)+.0014*edge*floorboard);
	if(clay){
		ALBEDO=vec3(.441,.472,.527);
		EMISSION=vec3(0.);
		ROUGHNESS=.97;
		METALLIC=0.;
		SPECULAR=0.;
	}else if(flat_pass){
		ALBEDO=vec3(0.);
		EMISSION=pigment*cloth;
		SPECULAR=0.;
	}
}

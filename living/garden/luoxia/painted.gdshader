shader_type spatial;
render_mode cull_disabled;
#include "res://living/garden/scenery/relief.gdshaderinc"

uniform sampler2D fibre : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float night;
uniform float wet;
uniform bool lit_windows;
uniform bool lit_lamps;
varying vec3 spot;
varying vec3 axis;

void vertex() {
	spot = VERTEX;
	axis = NORMAL;
}

void fragment() {
	vec3 pigment = COLOR.rgb;
	vec3 side = abs(axis);
	vec2 wall = vec2(side.x > side.z ? spot.z : spot.x, spot.y);
	vec2 plane = side.y > .62 ? spot.xz : wall;
	vec3 wash = texture(fibre, plane * .22).rgb;
	vec3 grit = texture(fibre, plane * .64).rgb;
	float up = smoothstep(.19,.87,axis.y);
	float weathering = .39*(wash.g-.5) + .28*(grit.b-.5);
	float base = 1.-smoothstep(.02,.75,spot.y+.38*(wash.b-.5));
	float wood = smoothstep(.04,.23,pigment.r-pigment.g);
	float stone = (1.-wood)*(1.-smoothstep(.56,.76,pigment.r));
	float lime = smoothstep(.80,.95,pigment.r)*smoothstep(.72,.88,pigment.g)*smoothstep(.61,.73,pigment.b);
	float paper = lit_windows ? smoothstep(.81,.95,pigment.r)*smoothstep(.33,.68,pigment.g)*(1.-smoothstep(.49,.72,pigment.b)) : 0.;
	float lamp = lit_lamps ? smoothstep(.62,.79,pigment.r)*(1.-smoothstep(.17,.29,pigment.g))*smoothstep(1.05,1.40,spot.y) : 0.;
	float tile = smoothstep(.022,.049,pigment.b-pigment.r)*(1.-smoothstep(.42,.6,pigment.r));
	vec2 grain_uv = mix(plane,plane.yx,smoothstep(.40,.56,pigment.r));
	float grain = texture(fibre,grain_uv*vec2(.682,.138)).r;
	float height = (.006*grain + .004*grit.g)*wood + .013*stone*grit.g + lime*.005*grit.b;
	vec3 paint = mix(pigment,vec3(dot(pigment,vec3(.31,.56,.13))),.078);
	paint *= .977 + weathering + .44*wood*(grain-.5);
	paint *= 1.-.163*base;
	paint = mix(paint,vec3(.32,.34,.212),smoothstep(.58,.82,wash.g)*base*(stone*.51+lime*.57));
	// Keep the modeled tile runs. Only deepen the glaze along their valleys.
	// Stop the procedural tile pattern at two pixels per period.
	float valley = .5+.5*cos(spot.x*30.6)*(1.-smoothstep(.039,.102,fwidth(spot.x)));
	vec3 blue = pigment*vec3(.92,1.075,1.17)*(.897+weathering+.163*valley);
	blue += vec3(.045,.052,.051)*smoothstep(.47,.79,grit.b);
	paint = mix(paint,blue,tile);
	height += tile*(.008*wash.g+.005*valley);
	float film = wet*(.38+.62*up);
	paint *= 1.-.173*film;
	float pixel = max(length(dFdx(spot)),length(dFdy(spot)));
	NORMAL = from_height(VERTEX,NORMAL,height*(1.-smoothstep(.043,.116,pixel)));
	ALBEDO = OUTPUT_IS_SRGB ? paint : pow(max(paint,vec3(.001)),vec3(2.2));
	ROUGHNESS = .841 + .07*grit.g - .17*tile - .33*film;
	SPECULAR = .168 + .073*tile + .105*film;
	float warmth = .041+smoothstep(.02,.63,night)*.8;
	EMISSION = paper*pigment*vec3(.146,.097,.042)+warmth*(paper*vec3(.79,.36,.077)+lamp*vec3(.96,.24,.043));
}

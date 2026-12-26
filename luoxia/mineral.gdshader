shader_type spatial;
render_mode cull_disabled;
#include "res://sight.gdshaderinc"
#include "res://qinghe_relief.gdshaderinc"

// The mountain kit uses one Blender palette for roofs, screens, pillars and
// paving. Keep the pigments on the original geometry and add surface relief.
uniform sampler2D fibres : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tiles : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D lithic : source_color, filter_linear_mipmap, repeat_enable;
uniform vec3 sight_focus;
uniform float sight_amount;
uniform float sight_near;
uniform bool can_clear = false;
uniform float snow;
uniform float night;
uniform float wet;
uniform vec2 court_origin;
varying vec3 point;
varying vec3 paint;
varying vec3 axis;
varying float up;
varying float court;

void vertex() {
	point = VERTEX;
	paint = pow(max(COLOR.rgb, vec3(0.)),vec3(1./2.2));
	axis = abs(NORMAL);
	up = (MODEL_NORMAL_MATRIX*NORMAL).y;
	court = 1.-step(.01,distance(MODEL_MATRIX[3].xz,court_origin));
}

void fragment() {
	if (!IN_SHADOW_PASS && sight_amount>0.) {
		float mask = sight_mask(VERTEX,(VIEW_MATRIX*vec4(sight_focus,1.)).xyz);
		float amount = max(mask,sight_near)*sight_amount;
		// Fade the arch out of the way instead of leaving a screen of dots
		// across the actors when the camera has to sit behind the gate.
		amount = mix(amount,smoothstep(.06,.24,amount),smoothstep(.56,1.,sight_amount));
		if (sight_noise(FRAGCOORD.xy)<amount) discard;
	}
	float pixel = max(length(dFdx(point)),length(dFdy(point)));
	float detail = 1.-smoothstep(.035,.18,pixel);
	float top = step(.66,axis.y);
	vec2 plane = mix(vec2(mix(point.x,point.z,step(axis.z,axis.x)),point.y),point.xz,top);
	vec3 fibre = texture(fibres,plane*vec2(.63,.21)).rgb;
	vec3 stain = texture(fibres,plane*vec2(.12,.18)).rgb;
	float wash = .18*(fibre.g-.5)+.25*(stain.b-.5);
	float foot = 1.-smoothstep(.06,.95,point.y+.34*(stain.g-.5));
	float tile = smoothstep(.055,.117,paint.b-paint.r)*smoothstep(.01,.058,paint.b-paint.g);
	float stone = (1.-smoothstep(.083,.143,abs(paint.r-paint.g)))*(1.-tile);
	float lamp = smoothstep(.89,.94,paint.r)*(1.-smoothstep(.47,.57,paint.g))*(1.-smoothstep(.16,.21,paint.b));
	float gold = smoothstep(.69,.84,paint.r)*smoothstep(.40,.64,paint.g)*(1.-smoothstep(.41,.46,paint.b));
	// Warm paper has three tints in the source kit. Do not light gilt trim,
	// ivory masonry or fallen leaves as though they were windows.
	float paper = max(smoothstep(.851,.88,paint.g)*(1.-smoothstep(.66,.71,paint.b)),
		1.-smoothstep(.022,.05,min(distance(paint,vec3(1.,.8,.455)),distance(paint,vec3(.93,.675,.333)))));
	paper *= 1.-top;
	gold *= 1.-paper;
	vec3 surface = mix(paint,vec3(.39,.24,.18),.065);
	surface *= .92+wash+.35*(fibre.r-.5);
	surface *= mix(.99,.76,foot);
	surface = mix(surface,paint*(.97+wash),gold);
	float relief = .0035*fibre.r;

	// The cut stone already has bevels. Only add the grain of the granite,
	// keeping the practice circle and the small bronze inlays legible.
	vec3 strata = texture(lithic,plane*vec2(.171,.155)+.062*stain.bg).rgb;
	float mineral = dot(strata,vec3(.27,.54,.19));
	vec3 slab = mix(paint,vec3(.465,.496,.484),.22);
	slab *= .86+.43*(mineral-.48)+.15*(fibre.g-.5)+.16*(stain.b-.5);
	// The trail's freestanding rocks are generated in world coordinates.
	// Match them to the neighbouring cliffs, leaving marks on steps intact.
	float rock = step(95.,point.x)*(1.-smoothstep(.52,.62,paint.r));
	slab = mix(slab,strata*vec3(.61,.66,.72)+.16*paint,rock*.85);
	slab = mix(slab,slab*vec3(.74,.87,.66),smoothstep(.56,.87,stain.g)*.56);
	surface = mix(surface,slab,stone);
	relief = mix(relief,(.017+.052*rock)*mineral+.004*fibre.g,stone);

	// Match the two slopes of a hip roof. Turn the projection at the hip.
	vec2 course = mix(point.xz,point.zx,step(axis.z+.055,axis.x));
	vec3 clay = texture(tiles,course*vec2(.275,.363)).rgb;
	vec3 slate = mix(paint,vec3(.31,.414,.456),.52);
	slate *= .55+.69*clay.g+wash;
	slate = mix(slate,vec3(.33,.36,.232),smoothstep(.63,.91,stain.g)*.4);
	surface = mix(surface,slate,tile);
	// The school floor is a single mesh in terrace-local metres. Contact
	// shadows sit under the porticos and the bases of the two water buckets.
	if (court>.5 && point.y<.026) {
		float border = min(7.53-abs(point.x),5.88-abs(point.z));
		float bucket = length(vec2(abs(point.x)-1.1,point.z-3.2));
		float rack = length((point.xz-vec2(-4.2,0.))*vec2(.84,1.));
		float contact = smoothstep(.12,.53,bucket)*smoothstep(.30,.89,rack);
		surface *= (.68+.32*smoothstep(-.45,1.44,border))*(.61+.39*contact);
	}
	relief = mix(relief,.031*clay.r,tile);
	surface *= 1.-wet*mix(.09,.19,max(stone,tile));
	vec3 silk = mix(vec3(.60,.401,.241),vec3(.99,.81,.50),fibre.g);
	surface = mix(surface,silk,paper);
	surface = mix(surface,paint*.89,lamp);
	float frost = snow*smoothstep(.47,.9,up)*(.65+.31*stain.g);
	// The swept court picks up a dusting along the outer slabs first.
	if (court>.5 && point.y<.026) {
		frost *= .22+.64*smoothstep(2.87,6.3,length(point.xz)+stain.b);
	}
	surface = mix(surface,vec3(.73,.797,.866),frost);
	ALBEDO = OUTPUT_IS_SRGB ? surface : pow(max(surface,vec3(0.)),vec3(2.2));
	NORMAL = from_height(VERTEX,NORMAL,relief*detail*(1.-.83*frost));
	SPECULAR = .15+.10*tile+.18*gold;
	ROUGHNESS = clamp(.88-.13*tile-.24*gold-.27*wet+.08*frost,.4,.98);
	float evening = smoothstep(.06,.81,night);
	float core = pow(clamp(abs(dot(VIEW,NORMAL)),0.,1.),2.4);
	EMISSION = paper*vec3(1.,.57,.225)*(.05+evening*(.62+.24*fibre.g));
	EMISSION += lamp*mix(vec3(.76,.068,.018),vec3(1.51,.61,.102),core)*(.072+.93*evening);
}

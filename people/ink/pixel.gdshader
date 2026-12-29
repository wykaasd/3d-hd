shader_type spatial;
render_mode cull_disabled, specular_disabled, diffuse_lambert;

uniform sampler2D sheet : source_color, filter_nearest, repeat_disable;
uniform vec2 cell = vec2(80.,112.);
uniform float moon = 0.;
uniform float sun_side = 1.;
uniform float mirror = 1.;
uniform float lean = 0.;
uniform float outfit = 0.;
uniform float weapon = 0.;
uniform int direction = 0;
uniform bool keepsake = false;

// Sprite3D is positioned by its sole, so the tilt also pivots at the feet.
void vertex() {
	VERTEX.x += VERTEX.y * lean;
}

void fragment() {
	vec2 dims = vec2(textureSize(sheet,0));
	vec2 texel = floor(UV * dims);
	vec2 p = mod(texel,cell);
	vec4 ink = textureLod(sheet,(texel+.5)/dims,0.);
	bool rear = direction >= 3 && direction <= 5;
	if (outfit > .5 && p.y > 40. && p.y < 90.) {
		// Re-dye the muted linen ramp. Preserve skin, ink, hair and wicker.
		float warmth=ink.r-ink.b;
		if (ink.r>.27 && warmth>-.03 && warmth<.145 && ink.g>ink.r-.125) {
			vec3 dye = outfit>1.5 ? vec3(1.03,.42,.32) : vec3(.38,.94,.84);
			ink.rgb = dye*ink.r + vec3(.04,.035,.055)*smoothstep(.63,.86,ink.r);
		}
	}
	if (weapon>.5) {
		// Pixel scabbard, guard, wrapping and pommel. Switch the carrying side
		// with the profile, under the body on the retreating side.
		float side = direction>=5 ? -1. : 1.;
		float t = p.y-49.;
		float h = (p.x-39.5)*side-22.+floor(t*.22);
		float w = abs(h);
		if (t>=-11. && t<=39. && (w<2.6 || (w<5.6 && abs(t)<2.)) &&
				(ink.a<.5 || rear || direction==2 || direction==6)) {
			vec3 wood=weapon>1.5?vec3(.13,.26,.32):vec3(.56,.27,.13);
			vec3 gold=vec3(.97,.71,.32);
			vec3 blade=wood*(h<.0 ? .85:1.36);
			if (t<0.) blade=mix(wood,gold,.32*step(.5,fract(t*.35)));
			if (abs(t)<1.6 || t < -8. || t > 35. || abs(t-5.)<1.1) blade=gold;
			if (t==39. || t==-11. || w>(abs(t)<2.?4.6:1.6)) blade=vec3(.12,.08,.08);
			ink=vec4(blade,1.);
		}
	}
	if (keepsake) {
		float at = direction==2?13.:direction==6?66.:direction==3?48.:direction==5?31.:40.;
		vec2 q=p-vec2(at,48.);
		if (direction!=0 && abs(q.x)<4. && q.y>=0. && q.y<8.+floor(q.x*.38)) {
			ink=vec4(mix(vec3(.07,.24,.39),vec3(.36,.73,.84),step(.5,fract(q.x*.31))),1.);
		}
	}
	if (ink.a<.5) discard;
	vec2 edge=vec2(sign(sun_side)*mirror,-1.);
	float rim = 1.-textureLod(sheet,(texel+.5+edge)/dims,0.).a;
	float foot=smoothstep(.65,.97,p.y/cell.y);
	vec3 fill=mix(vec3(.66,.64,.63),vec3(.47,.56,.73),moon);
	EMISSION=ink.rgb*fill*(1.-.16*foot)+mix(vec3(1.,.74,.36),vec3(.26,.57,1.),moon)*rim*.12;
	ALBEDO=ink.rgb*.48;
	NORMAL=normalize(vec3(-.08,.51,1.));
}

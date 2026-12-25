shader_type canvas_item;
render_mode unshaded;
uniform float reveal = 1.0;
void fragment(){
	float tooth = fract(sin(dot(floor(UV * vec2(690.,351.)),vec2(34.21,53.71)))*980.4);
	float stamp = 1.0 - smoothstep(reveal*1.14-.12,reveal*1.14, UV.x+(UV.y-.5)*.03+tooth*.028);
	float ink = 1.0-smoothstep(.05,.93,texture(TEXTURE,UV).r);
	vec3 leaf = mix(vec3(1.,.99,.85),vec3(.94,.69,.35),smoothstep(.35,.79,UV.y));
	COLOR=vec4(leaf+tooth*.035,stamp*ink);
}

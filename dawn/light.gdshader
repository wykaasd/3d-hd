shader_type canvas_item;
render_mode unshaded;
uniform float clock;
uniform float fade;
uniform vec2 light;
float glint(vec2 coords){
	vec2 cell=floor(coords);
	float seed=fract(sin(dot(cell,vec2(12.95,78.21)))*1375.8);
	return pow(max(0.,sin(seed*91.+clock*2.3)),12.)*(1.-smoothstep(.01,.39,length(fract(coords)-.5)));
}
void fragment(){
	vec2 pos=UV;
	vec3 color=texture(TEXTURE,pos).rgb;
	vec2 ray=pos-vec2(.664,.234)+light*.009;
	float theta=atan(ray.x,ray.y);
	float dust=sin(theta*34.+clock*.31)*.45+sin(theta*79.-clock*.16)*.23+sin(theta*14.+clock*.23)*.32;
	float mist=(.74+.19*sin(clock*.54)+dust*.22)*(1.-smoothstep(.06,.65,length(ray)));
	color+=vec3(.99,.68,.28)*mist*.145*smoothstep(.23,.34,pos.y);
	float water=step(.918,pos.y)*step(.48,pos.x)*step(pos.x,.81);
	water=max(water,(1.-smoothstep(.063,.091,length((pos-vec2(.735,.89))*vec2(1.,1.3))))*step(.826,pos.y));
	water=max(water,(1.-smoothstep(.052,.091,length((pos-vec2(.604,.72))*vec2(1.,3.)))));
	float flash=glint(pos*vec2(97.,411.)+vec2(.13*clock,0.));
	color+=water*vec3(1.,.8,.38)*flash*1.33;
	float edge=smoothstep(.0,.71,length((pos-.5)*vec2(1.,.9)));
	color*=1.-.29*pow(edge,4.);
	color=mix(color,color*vec3(.41,.55,.62)+vec3(.008,.031,.042),(1.-smoothstep(.12,.427,pos.x))*.88);
	COLOR=vec4(color,fade);
}

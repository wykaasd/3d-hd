shader_type spatial;
render_mode cull_disabled, skip_vertex_transform, unshaded, depth_draw_never;
#include "res://yunxiu/weather.gdshaderinc"
varying flat float rain;
void vertex(){
	vec4 s=INSTANCE_CUSTOM;
	vec3 origin=MODEL_MATRIX[3].xyz;
	vec3 motion=vec3(-1.289-.277*sin(clock*.767),-7.226-s.w*2.481,.31);
	vec3 p=center_in_world(origin,s.xyz*span+vec3(-clock*1.289+.361*cos(clock*.767),motion.yz*clock));
	vec3 v=(VIEW_MATRIX*vec4(p,1.)).xyz;
	vec3 center=(VIEW_MATRIX*vec4(lead,1.)).xyz;
	vec3 direction=(VIEW_MATRIX*vec4(motion,0.)).xyz;
	vec2 axis=normalize(direction.xy-v.xy*direction.z/min(-.1,v.z));
	float dist=-v.z;
	float length_m=clamp(length(direction)*.026*(.65+s.y),.034,max(.041,.025*dist));
	float width=max(.015,distance(center,v)*.00038+.00171*dist);
	vec2 offset=vec2(axis.y,-axis.x)*width*VERTEX.x-axis*VERTEX.y*length_m;
	float gap=boundary(p-origin)*smoothstep(3.8,8.,dist)*(1.-smoothstep(22.,38.,dist));
	rain=(.314+.47*s.w)*gap*(1.-in_front(v,center)*.904);
	VERTEX=v+vec3(offset,0.);
}
void fragment(){
	float core=1.-smoothstep(.039,.5,abs(UV.x-.5));
	float tail=smoothstep(.0,.566,UV.y)*(1.-smoothstep(.862,1.,UV.y));
	ALBEDO=mix(vec3(.523,.651,.755),vec3(.326,.483,.749),dusk);
	ALPHA=rain*core*tail*.917;
}

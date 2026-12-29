shader_type spatial;
render_mode cull_disabled, skip_vertex_transform, diffuse_lambert, specular_disabled;
#include "res://yunxiu/weather.gdshaderinc"
varying flat float ice;
void vertex(){
	vec4 s=INSTANCE_CUSTOM;
	vec3 origin=MODEL_MATRIX[3].xyz;
	float phase=clock*(.72+s.w*.751)+s.x*113.;
	float flicker=.5+.5*cos(phase*1.81);
	vec3 wind=vec3(.216*clock+sin(phase)*.419,-clock*(.669+s.y*.64)+sin(phase*.813)*.086,cos(phase*1.149)*.363);
	vec3 p=center_in_world(origin,s.xyz*span+wind);
	vec3 v=(VIEW_MATRIX*vec4(p,1.)).xyz;
	vec3 center=(VIEW_MATRIX*vec4(lead,1.)).xyz;
	float gap=boundary(p-origin)*smoothstep(3.1,9.,-v.z)*(1.-smoothstep(28.,47.,-v.z));
	float k=1.-in_front(v,center)*.954;
	float r=(.024+.033*s.w+.012*flicker)*gap*k;
	r=min(r,-v.z*.0065);
	ice=(.57+.43*s.w)*(.761+.239*flicker);
	VERTEX=v+vec3(VERTEX.xy*max(0.,r),0.);
	NORMAL=vec3(0.,.79,.61);
}
void fragment(){
	vec2 h=abs(UV-.5);
	if(h.x+h.y>.709) discard;
	vec3 pearl=mix(vec3(.673,.811,1.),vec3(.351,.493,.823),dusk);
	ALBEDO=pearl*.362;
	EMISSION=pearl*ice*(.94-.21*dusk);
	ROUGHNESS=.91;
}

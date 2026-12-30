shader_type spatial;
render_mode unshaded,fog_disabled,cull_disabled,depth_draw_never,blend_mix;
#include "res://world/texels.gdshaderinc"
uniform vec3 hue : source_color=vec3(.14,.33,.37);
uniform float density=.51;
uniform float clock=0.;
uniform bool concentrated=false;
varying vec3 w;
float scatter(vec2 p){
    vec3 q=fract(p.xyx*vec3(.1031,.1030,.0973));
    q+=dot(q,q.yzx+33.33);
    return fract((q.x+q.y)*q.z);
}
float folds(vec2 p){
    vec2 i=floor(p),f=fract(p);
    f=f*f*(3.-2.*f);
    return mix(mix(scatter(i),scatter(i+vec2(1.,0.)),f.x),mix(scatter(i+vec2(0.,1.)),scatter(i+1.),f.x),f.y);
}
void vertex(){w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
    float t=clock*.07;
    vec2 p=texel_uv(w.xz);
    float a=folds(p*vec2(.23,.46)+vec2(t,.0));
    float b=folds(p*vec2(.12,.17)-vec2(t*.8,.0));
    float f=folds(p*vec2(.34,.98)+a*1.3+vec2(t,-.3*t));
    float fade=1.-smoothstep(.21,.49,length(UV-.5));
    if(!concentrated) fade=1.-smoothstep(.31,.5,length(UV-.5));
    ALBEDO=hue*(.64+.57*f+.24*a);
    ALPHA=density*smoothstep(.23,.76,a*.23+b*.47+f*.3)*fade;
}

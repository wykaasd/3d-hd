shader_type spatial;
render_mode cull_disabled, unshaded, fog_disabled;
#include "res://world/texels.gdshaderinc"
// The scene and terrain masks use one water level across the entire valley.
uniform sampler2D mirror : source_color, filter_nearest, repeat_disable;
uniform sampler2D coast : filter_nearest, repeat_disable;
uniform vec3 valley_origin;
uniform sampler2D shoreline : filter_linear,repeat_disable;
uniform vec4 extent;
uniform bool wide=false;
uniform float night=0.;
varying vec2 xz;
float hash(vec2 p){
    vec3 q=fract(vec3(p.xyx)*vec3(.1031,.1030,.0973));
    q+=dot(q,q.yzx+33.33);
    return fract((q.x+q.y)*q.z);
}
float n2(vec2 p){
    vec2 i=floor(p),f=fract(p);
    f=f*f*(3.-2.*f);
    return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+1.),f.x),f.y);
}
void vertex(){xz=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;}
void fragment(){
    vec2 p=texel_uv(xz);
    float t=TIME*.58;
    float swell=n2(p*vec2(.65,2.7)+vec2(-t*.24,.2*t));
    float glint=n2(p*vec2(1.85,12.7)+vec2(.31*t,swell*1.2-t*.68));
    float fine=n2(p*vec2(.93,5.11)+vec2(-.34*t,.17*t));
    vec2 wave=vec2(glint-.5,fine+swell-1.);
    vec2 uv=(p-valley_origin.xz+vec2(16.)+.17*wave)/vec2(128.,96.);
    vec2 basin=abs((p-valley_origin.xz-vec2(45.,32.))/vec2(56.,43.));
    float valley=1.-smoothstep(.69,1.,max(basin.x,basin.y));
    float edge=texture(coast,uv).r*valley;
    float shoal=texture(shoreline,(p-extent.xy+.28*wave)/extent.zw).r;
    edge=max(edge,shoal);
    vec3 day_deep=mix(vec3(.058,.417,.53),vec3(.104,.28,.31),valley);
    vec3 day_shallow=mix(vec3(.49,.85,.78),vec3(.45,.67,.54),valley);
    vec3 deep=mix(day_deep,vec3(.029,.088,.173),night);
    vec3 light=mix(day_shallow,vec3(.111,.286,.35),night);
    vec3 col=mix(deep,light,.42*n2(p*.23)+.29*fine+.29*swell);
    if(!wide){
        vec4 center=PROJECTION_MATRIX*VIEW_MATRIX*vec4(p.x,MODEL_MATRIX[3].y,p.y,1.);
        vec2 tex=vec2(.5)+center.xy/center.w*vec2(.5,-.5)+wave*vec2(.012,.029);
        vec3 refl=texture(mirror,tex).rgb;
        col=mix(col,refl*vec3(.8,.88,.92),.38+.115*swell);
    }
    col=mix(col*vec3(.64,.75,.79)+vec3(.12,.19,.14)*shoal,col,night);
    col*=1.-.23*edge;
    float foam=smoothstep(.12,.65,edge)*(1.-smoothstep(.70,.99,edge))*(.22+.78*glint);
    float glitter=smoothstep(.75,.94,glint)*smoothstep(.45,.7,fine);
    col+=vec3(.34,.75,.68)*(foam*.48+.16*smoothstep(.78,.89,swell));
    col+=vec3(1.,.91,.68)*glitter*mix(mix(.66,.42,valley),.29,night);
    ALBEDO=col;
}

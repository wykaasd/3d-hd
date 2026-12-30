shader_type spatial;
render_mode cull_disabled, unshaded, depth_draw_never;
#include "res://world/texels.gdshaderinc"

uniform float clock = 0.;
uniform bool night = false;
uniform bool wide = false;
uniform bool gorge = false;
varying float age;
varying vec3 world;

float hash(vec2 p){
    vec3 v=fract(p.xyx*vec3(.1031,.1197,.0973));
    v+=dot(v,v.yzx+27.19);
    return fract((v.x+v.z)*v.y);
}
float grain(vec2 p){
    vec2 q=floor(p), f=fract(p);
    f=f*f*(3.-2.*f);
    return mix(mix(hash(q),hash(q+vec2(1.,0.)),f.x),
               mix(hash(q+vec2(0.,1.)),hash(q+1.),f.x),f.y);
}
void vertex(){
    age=fract(clock*(COLOR.r>.8?1.34+.51*COLOR.g:.39)+COLOR.b);
    if(COLOR.r>.8){
        // A ballistic arc out of the plunge pool, then back through the surface.
        float h=.16+COLOR.g*.61;
        VERTEX.y+=4.*age*(1.-age)*h;
        VERTEX.xz+=age*vec2(sin(37.*COLOR.g),.18+.68*COLOR.b);
    }else if(COLOR.r>.61){
        age=fract(clock*.139+COLOR.b);
        VERTEX.y+=age*(.9+COLOR.g*1.21);
        VERTEX.x+=(age-.5)*2.1;
    }else if(COLOR.r>.2){
        VERTEX.y+=age*(.37+COLOR.g*.75);
        VERTEX.x+=age*.73;
    }
    world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
    vec2 local=texel_flow(world,UV);
    vec3 white=night?vec3(.43,.86,.87):vec3(.94,1.,.96);
    if(gorge) white=night?vec3(.55,.72,.88):vec3(.965,.99,1.);
    float opacity;
    vec3 color=white;
    if(COLOR.r<.2){
        // The stream is only a tinted film. Leave the moving reflection visible.
        vec2 p=texel_uv(world.xz);
        float r=length(local);
        float wave=grain(vec2(p.x*5.6,p.y*2.7-clock*3.2));
        float spark=grain(vec2(p.x*9.,p.y*14.-clock*4.5));
        float turbulence=COLOR.g;
        float curl=mix(local.y*.81,r,smoothstep(.35,.74,turbulence));
        float ring=fract(curl*3.1-clock*1.46+wave*.56+COLOR.b);
        float outer=(1.-smoothstep(.58,1.,r));
        float crest=step(.81,ring)*step(.43,wave)+.7*step(.76,spark);
        float churn=1.-smoothstep(.05,.66,r+.24*(spark-.5));
        float foam=clamp(crest*(.34+.46*turbulence)+(churn+.35*wave)*smoothstep(.54,1.,turbulence),0.,1.);
        color=mix(night?vec3(.09,.51,.60):vec3(.10,.79,.70),white,foam);
        if(gorge) color=mix(white*.72,white,foam);
        opacity=outer*min(1.,.23+.32*turbulence+.68*foam);
    }else if(COLOR.r<.8){
        float d=dot(UV,UV);
        float n=grain(local*3.+vec2(COLOR.g*12.,age*.9));
        opacity=(1.-smoothstep(.03,.93,d))*sin(age*3.14159)*(.07+.23*n);
        if(gorge){
            float wisp=grain(local*vec2(6.,4.)+vec2(COLOR.b*12.-age,age*1.7));
            opacity*=1.5*(.48+wisp);
            if(COLOR.r>.61) opacity*=smoothstep(.2,2.2,abs(world.x-30.5));
        }
    }else{
        opacity=(1.-smoothstep(.45,1.,age))*step(dot(UV,UV),1.);
    }
    ALBEDO=color;
    ALPHA=opacity*(wide?.68:1.);
}

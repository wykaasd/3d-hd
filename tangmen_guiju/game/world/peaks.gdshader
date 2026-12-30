shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
#include "res://world/texels.gdshaderinc"
uniform bool night=false;
uniform bool harbour=false;
uniform bool evening=false;
varying vec3 world;
varying vec3 face;
float rnd(vec2 p) {
    vec3 v=fract(p.xyx*vec3(.113,.103,.091));
    v+=dot(v,v.yzx+33.33);
    return fract((v.x+v.y)*v.z);
}
float ridge(vec2 p){
    vec2 i=floor(p),f=fract(p);
    f=f*f*(3.-2.*f);
    return mix(mix(rnd(i),rnd(i+vec2(1,0)),f.x),mix(rnd(i+vec2(0,1)),rnd(i+1.),f.x),f.y);
}
void vertex(){
    world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    face=NORMAL;
}
void fragment(){
    vec3 cell=texel_point(world);
    vec2 p=cell.xy+cell.z*vec2(.65,.13);
    float stone=ridge(p*vec2(1.34,.36));
    float strata=ridge(p*vec2(.37,2.8)+stone*.64);
    float vein=ridge(p*vec2(.43,.11)+stone*.41);
    float sun=clamp(dot(face,normalize(vec3(-.75,.66,.2))),0.,1.);
    vec3 hue=COLOR.rgb;
    if(UV.x<2.5){
        hue*=.54+.21*stone+.31*sun+.22*strata;
        hue=mix(hue,vec3(.18,.31,.27),smoothstep(.44,.73,vein+.20*stone)*.66);
        hue+=vec3(.18,.16,.105)*sun*step(.68,stone);
    }
    float cloud=ridge(p*vec2(.24,.67)+vec2(.014*TIME,0.));
    float mist=(1.-smoothstep(2.,12.,world.y+2.5*cloud))*.62;
    float depth=smoothstep(21.,135.,distance(world,CAMERA_POSITION_WORLD));
    float band=UV.x>2.5?0.:UV.x;
    float fade=clamp(.12+.32*depth+.15*band,0.,.85);
    hue=mix(hue,vec3(.51,.661,.79),fade);
    float close_bank=0.;
    if(harbour && UV.x<.5 && world.x<0.){
        close_bank=1.-smoothstep(32.,83.,distance(world,CAMERA_POSITION_WORLD));
        vec2 cut=vec2(cell.z+.45*cell.x,cell.y);
        float drift=ridge(cut*vec2(.56,.31));
        float grit=ridge(cut*vec2(4.6,3.3));
        float seam=fract(.72*cut.x+.48*drift+.13*cut.y+.036*grit);
        float bedding=fract(.65*cut.y+.79*drift-.25*cut.x+.13*grit+.17*stone);
        float joint=(1.-smoothstep(.01,.104,seam))*smoothstep(.21,.64,stone);
        float lip=(1.-smoothstep(0.,.125,bedding))*smoothstep(.38,.62,drift);
        vec3 slate=hue*(.73+.37*drift+.16*grit-.39*joint-.35*lip);
        slate+=vec3(.116,.101,.071)*step(.918,bedding)*step(.39,grit)*smoothstep(.31,.65,strata);
        slate=mix(slate,vec3(.29,.42,.23),.62*smoothstep(.62,.9,vein+.16*grit));
        hue=mix(hue,slate,close_bank);
    }
    if(harbour && UV.x>2.5 && UV.x<3.5){
        float spray=ridge((cell.xy+.37*cell.z)*vec2(6.7,12.8));
        float cluster=ridge((cell.xy+.37*cell.z)*vec2(2.6,3.7));
        if(.38*spray+.62*cluster<.386) discard;
        hue=mix(hue,vec3(.135,.29,.264),.56)*(.67+.5*spray+.22*stone);
    }
    hue=mix(hue,vec3(.87,.944,.94),.13*band+mist*(1.-.87*close_bank));
    if(evening) hue=mix(hue,vec3(.95,.74,.53),.23*depth+.15*mist);
    if(UV.x>3.5){
        float sky_h=smoothstep(7.,63.,world.y);
        vec2 field=cell.xy*vec2(.025,.056);
        float vapor=ridge(field)*.50+ridge(field*2.18)*.31+ridge(field*4.12)*.19;
        float cumulus=smoothstep(.37,.68,vapor-.12*sky_h);
        vec3 azure=evening?vec3(.43,.63,.8):vec3(.27,.58,.84);
        vec3 horizon=evening?vec3(1.,.79,.54):vec3(.88,.94,.99);
        hue=mix(horizon,azure,sky_h);
        vec3 white=evening?vec3(1.,.903,.71):vec3(.97,.99,1.);
        hue=mix(hue,white*(.9+.1*stone),cumulus*.79);
    }
    if(night) hue=hue*vec3(.35,.47,.62);
    ALBEDO=hue;
}

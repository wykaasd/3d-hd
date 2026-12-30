shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_schlick_ggx;
#include "res://world/cover.gdshaderinc"
// Channel UV.x stores the finish, UV.y the pigment strength.
// 0 paving, 1 boards, 2 turf, 3 trap, 4 cliff, 5 timber, 6 bronze, 7 leaf, 8 altar, 9 brick.
varying vec3 world_pos;
varying vec3 axis;
varying vec3 tint;
varying float kind;
uniform int map_id=1;

float hash(vec2 p) {
    vec3 f=fract(vec3(p.xyx)*vec3(.1031,.1030,.0973));
    f+=dot(f,f.yzx+33.33);
    return fract((f.x+f.y)*f.z);
}
float cloud(vec2 p) {
    vec2 i=floor(p),f=fract(p);
    f=f*f*(3.-2.*f);
    return mix(mix(hash(i),hash(i+vec2(1.,0.)),f.x),mix(hash(i+vec2(0.,1.)),hash(i+1.),f.x),f.y);
}
float gridline(vec2 f,float width) {
    vec2 dist=min(f,1.-f);
    return 1.-smoothstep(width,width+.017,min(dist.x,dist.y));
}
void vertex(){
    world_pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    axis=abs((MODEL_MATRIX*vec4(NORMAL,0.)).xyz);
    tint=COLOR.rgb;
    kind=UV.x;
    if(kind>6.5 && kind<7.5){
        VERTEX.x+=.038*sin(TIME*1.27+world_pos.y*.73+world_pos.z*.44);
    }
}
void fragment(){
    vec3 anchor=(VIEW_MATRIX*vec4(hero_at+vec3(0.,1.07,0.),1.)).xyz;
    if(!IN_SHADOW_PASS && hidden_at(world_pos,VERTEX,anchor,FRAGCOORD.xy)){discard;}
    vec3 p=world_pos;
    bool horizontal=axis.y>.68;
    vec2 uv=horizontal ? p.xz : vec2(axis.x>axis.z?p.z:p.x,p.y);
    vec2 q=floor(uv*21.)/21.;
    float noise=hash(q*23.73);
    float large=cloud(q*.27);
    float speck=cloud(q*4.4)*.64+noise*.36;
    vec3 ink=tint;
    float rough=.86;
    float metal=0.;
    vec3 glow=vec3(.0);
    if(kind<.5 || (kind>8.5 && kind<9.5)){
        vec2 uv2=uv+vec2(1.5);
        vec2 brick=horizontal ? uv2*vec2(.666667,1.333333) : uv2*vec2(.89,1.8);
        brick.x+=mod(floor(brick.y),2.)*.5;
        vec2 f=fract(brick);
        float seam=gridline(f,.008+.005*noise);
        float bevel=gridline(f,.043);
        float tile=hash(floor(brick));
        float shade=.81+.18*tile+.15*(speck-.5)+.23*(large-.5);
        ink*=shade*(1.-.33*seam)+.058*bevel*(1.-seam);
        if(map_id<4){ ink=mix(ink,ink*vec3(.67,.77,.68),smoothstep(.66,.86,large+.26*speck-.12)*.72); }
        if(!horizontal){ink*=vec3(.66,.69,.72);}
        rough=.86-.31*rain;
    } else if(kind<1.5 || (kind>4.5 && kind<5.5)){
        vec2 boards=uv*vec2(.4444,2.667);
        boards.x+=floor(boards.y)*.421;
        float gap=gridline(fract(boards),.012);
        float plank=hash(floor(boards));
        float thread=cloud(q*vec2(.92,13.7)+plank);
        ink*=.78+.28*plank+.17*(thread-.5)+.15*(speck-.5);
        ink*=1.-gap*(kind<1.5?.42:.09);
        if(!horizontal){ink*=.83;}
        rough=.82-.25*rain;
    } else if(kind<2.5){
        float patch=cloud(q*1.45);
        ink=mix(ink*vec3(.65,.72,.57),ink*vec3(1.05,1.11,.84),.55*speck+.45*large);
        ink=mix(ink,vec3(.37,.31,.23),smoothstep(.61,.79,patch)*.48);
        if(!horizontal){ink*=vec3(.58,.54,.53);}
    } else if(kind<3.5){
        vec2 cell=abs(fract((uv+1.5)/3.)-.5);
        float m=max(cell.x,cell.y);
        float border=(1.-smoothstep(.013,.03,abs(m-.395)))+(1.-smoothstep(.003,.013,abs(m-.44)));
        float inner=(1.-smoothstep(.015,.03,abs(cell.x+cell.y-.18)));
        ink*=.70+.24*speck;
        ink=mix(ink,vec3(.83,.56,.22),clamp(border+inner,0.,1.));
        glow=ink*(border+inner)*.18;
    } else if(kind<4.5){
        float rock=cloud(q*vec2(.9,1.57));
        float longlines=cloud(q*vec2(.34,3.1)+large);
        float lichen=.45*rock+.46*large+.13*noise;
        ink*=.60+.29*rock+.1*noise+.15*longlines;
        ink=mix(ink,vec3(.17,.29,.21),smoothstep(.51,.8,lichen)*.56);
        if(!horizontal){ink*=vec3(.70,.74,.76);}
    } else if(kind<6.5){
        ink*=.81+.23*speck;
        rough=.58;
        metal=.31;
        glow=ink*.08;
    } else if(kind<7.5){
        ink*=.76+.22*large+.16*noise;
        glow=ink*.05;
    } else {
        ink*=.79+.19*noise;
        glow=ink*(.36+.13*sin(TIME*1.66+uv.x));
    }
    if(chamber && p.z<16.65 && horizontal){
        float trace=abs(sin(length(p.xz-vec2(45.,8.))*1.68-TIME*.31));
        glow+=vec3(.083,.51,.43)*pow(trace,84.)*(.4+speck);
        ink*=vec3(.49,.84,.93);
    }
    float focus_shadow=1.-smoothstep(.12,.73,length((p.xz-hero_at.xz)*vec2(.89,1.3)));
    if(abs(hero_at.y-p.y)<.33) ink*=1.-.52*focus_shadow;
    if(map_id<=4 && !dark) {
        float leaves=cloud(floor((p.xz+p.y*.56)*8.)*.073+vec2(.01*TIME,.0));
        float dapples=1.-.21*smoothstep(.45,.69,leaves+.15*speck);
        ink*=dapples;
    }
    ALBEDO=ink*(1.-rain*.17);
    EMISSION=glow+ink*.032;
    ROUGHNESS=rough;
    SPECULAR=.18;
    METALLIC=metal;
}

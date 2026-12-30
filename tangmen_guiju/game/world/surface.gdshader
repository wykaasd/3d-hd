shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_schlick_ggx;
#include "res://world/cover.gdshaderinc"
// Channel UV.x stores the finish, UV.y the pigment strength.
// 0 paving, 1 boards, 2 turf, 3 trap, 4 cliff, 5 timber, 6 bronze, 7 leaf, 8 altar, 9 brick,
// 10 silk, 11 granite, 12 clay tiles, 13 lime, 14 packed earth, 15 bamboo.
varying vec3 world_pos;
varying vec3 axis;
varying vec3 tint;
varying float kind;
uniform int map_id=1;
uniform sampler2D coast : filter_linear,repeat_disable;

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
// Irregular, partly buried stone chips. Distances are in metres, so the
// same stone continues across the independent floor and bank meshes.
vec3 earth(vec2 q,float grain,float large,float speck) {
    vec2 a=q*vec2(1.58,2.07)+.14*speck;
    vec2 key=floor(a);
    float near=5.,next=6.,id=0.;
    for(int j=-1;j<=1;j++){
        for(int i=-1;i<=1;i++){
            vec2 tile=key+vec2(float(i),float(j));
            vec2 d=abs(a-tile-.14-.72*vec2(hash(tile),hash(tile-18.6)));
            float gap=dot(d,d)+.14*max(d.x,d.y);
            if(gap<near){
                next=near;
                near=gap;
                id=hash(tile+10.4);
            }else{next=min(gap,next);}
        }
    }
    float edge=smoothstep(.011,.106,next-near);
    float broad=cloud(q*.66+.3*speck);
    vec3 dirt=mix(vec3(.40,.316,.235),vec3(.72,.621,.479),large*.53+broad*.47);
    vec3 stone=mix(vec3(.44,.399,.353),vec3(.624,.59,.501),id);
    float paved=map_id==2?.48:.73;
    float exposed=smoothstep(paved,paved+.22,broad*.56+id*.33+large*.23+speck*.23);
    vec3 soil=mix(dirt,stone*(.79+.2*edge)+.08*step(.91,edge),exposed);
    soil*=.74+.29*speck+.15*grain+.105*step(.84,grain);
    soil*=1.-.29*(1.-edge)*exposed;
    float green=smoothstep(.76,.98,.36*speck+.5*large+.3*cloud(q*1.46));
    if(map_id==1 && q.y>47. && q.x<20.){
        float verge=abs(q.x-7.5-2.7*smoothstep(63.,71.,q.y));
        green=max(green,smoothstep(2.65,5.65,verge+1.55*broad+speck-.86));
    }
    if(map_id==2 && q.y>49.){
        green=max(green,smoothstep(2.4,5.3,abs(q.x-45.)+1.6*broad+speck-.92)*smoothstep(49.,56.,q.y));
    }
    return mix(soil,vec3(.27,.38,.18)*(.58+.53*speck+.51*broad),green*.91);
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
    if(!atlas && !IN_SHADOW_PASS && VERTEX.z>anchor.z*.48 && (kind>14.5 || (kind>6.5 && kind<7.5))){
        if(smoothstep(.22,.49,VERTEX.z/anchor.z)<stipple(FRAGCOORD.xy)){discard;}
    }
    vec3 p=world_pos;
    bool horizontal=axis.y>.68;
    vec2 uv=horizontal ? p.xz : vec2(axis.x>axis.z?p.z:p.x,p.y);
    vec2 q=floor(uv*21.)/21.;
    float noise=hash(q*23.73);
    float large=cloud(q*.27);
    float speck=cloud(q*4.4)*.64+noise*.36;
    vec2 shore=texture(coast,(p.xz+16.)/vec2(128.,96.)).rg;
    vec3 ink=tint;
    float rough=.86;
    float metal=0.;
    vec3 glow=vec3(.0);
    if(kind<.5 || (kind>8.5 && kind<9.5)){
        float chips=cloud(q*7.4);
        vec2 uv2=uv+1.5+vec2(chips-.5,speck-.5)*.068;
        vec2 brick=horizontal?uv2*vec2(.666667,1.333333):uv2*vec2(.89,1.8);
        brick.x+=mod(floor(brick.y),2.)*.5;
        vec2 f=fract(brick);
        float tile=hash(floor(brick));
        float seam=gridline(f,.009+.013*noise);
        float bevel=gridline(f,.049)*(1.-seam);
        float lip=max(step(.95,f.x),step(.94,f.y));
        float shade=.745+.23*tile+.25*(speck-.5)+.24*(large-.5);
        ink*=shade*(1.-.50*seam)+bevel*mix(.15,-.12,lip);
        ink*=mix(vec3(.93,.95,1.02),vec3(1.10,1.03,.96),tile);
        if(map_id<=4){
            float moss=smoothstep(.55,.85,.64*large+.34*speck+.19*seam+.1*chips);
            ink=mix(ink,ink*vec3(.64,.80,.54),moss*.8);
        }
        if(!horizontal){ink*=vec3(.66,.69,.72);}
        rough=.85;
        if(horizontal && rain>0.){
            // Shallow pools collect between the darker, lower paving stones.
            float pool=smoothstep(.43,.62,large*.53+cloud(q*1.37)*.26+.12*tile+.09*speck);
            float gleam=smoothstep(.49,.69,cloud(q*vec2(.6,3.4)+vec2(.1*TIME,0.)));
            float ring=length(fract(q*1.36)-.5);
            float phase=fract(TIME*1.37+hash(floor(q*1.36)));
            float drop=step(abs(ring-phase*.43),.037)*(1.-phase);
            glow+=vec3(.18,.30,.40)*(gleam*.64+drop*.92+.22)*pool;
            ink*=1.-.34*pool;
            rough=mix(.58,.23,pool);
        }
    } else if(kind<1.5 || (kind>4.5 && kind<5.5)){
        vec2 boards=uv*vec2(.4444,2.667);
        boards.x+=floor(boards.y)*.421;
        vec2 strip=fract(boards);
        float gap=gridline(strip,.013);
        float plank=hash(floor(boards));
        float curve=cloud(q*vec2(1.,2.)+plank);
        float thread=cloud(q*vec2(.88,15.7)+curve*1.33);
        float knot=sin((strip.y+curve*.68+plank)*31.);
        ink*=.70+.29*plank+.24*(thread-.5)+.10*(speck-.5)+.039*knot;
        ink*=1.-gap*(kind<1.5?.55:.11);
        if(kind<1.5 && horizontal){
            float peg=length(vec2((min(strip.x,1.-strip.x)-.054)*6.,strip.y-.5));
            ink*=1.-.68*(1.-smoothstep(.051,.098,peg));
            ink+=.052*step(.913,strip.y)*(1.-gap);
        }
        if(!horizontal){ink*=.83;}
        rough=.82-.25*rain;
    } else if(kind<2.5){
        float patch=cloud(q*1.45);
        float grass=cloud(q*vec2(7.9,4.1));
        vec3 turf=mix(vec3(.19,.31,.22),vec3(.53,.65,.30),.44*large+.31*grass+.25*noise);
        ink=mix(turf,ink,.27);
        ink*=.73+.32*grass+.14*step(.68,speck)+.14*large;
        ink=mix(ink,vec3(.37,.31,.23),smoothstep(.60,.86,patch+speck*.16)*.56);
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
    } else if(kind>14.5){
        ink*=.71+.24*cloud(q*vec2(9.6,.84))+.21*noise;
        ink*=.87+.15*smoothstep(.0,6.,p.y);
    } else if(kind>13.5){
        ink=horizontal?earth(q,noise,large,speck):vec3(.39,.343,.285)*(.7+.32*speck);
        rough=.93-rain*.41;
    } else if(kind>12.5){
        float weather=cloud(q*vec2(1.3,.84));
        ink*=.80+.095*weather+.096*large+.105*speck;
        ink*=1.-.20*smoothstep(.66,.95,.53*weather+.32*large+.31*speck);
        rough=.94;
    } else if(kind>11.5){
        float clay=hash(floor(vec2((axis.x>axis.z?p.z:p.x)*5.,p.y*6.3)));
        ink*=.68+.25*clay+.25*speck+.07*large;
        rough=.71-.26*rain;
    } else if(kind>10.5){
        float pores=cloud(q*vec2(4.6,2.9)+large);
        float crust=cloud(q*vec2(1.7,.68)+pores*.42);
        float bloom=smoothstep(.64,.86,.57*crust+.21*large+.22*speck+.12*noise);
        ink*=.68+.24*crust+.18*speck+.11*noise;
        ink=mix(ink,ink*vec3(.67,.70,.63),bloom*.76);
        ink+=vec3(.09,.083,.056)*step(.87,pores);
        rough=.87-.15*rain;
    } else if(kind>9.5){
        float rib=step(.74,fract(p.y*9.));
        glow=ink*vec3(1.36,1.04,.59)*(.98-.19*rib);
    } else {
        ink*=.79+.19*noise;
        glow=ink*(.36+.13*sin(TIME*1.66+uv.x));
    }
    if(chamber && horizontal && kind<.5){
        // Whole concentric seals connect the segmented bronze insets.
        vec2 center=p.z<17.?vec2(45.,9.):vec2(45.,24.);
        vec2 d=p.xz-center;
        float radius=length(d);
        float angle=atan(d.y,d.x+.0001);
        float mark=abs(fract(angle*3.81972)-.5);
        float ring=min(abs(radius-4.45),abs(radius-3.63));
        float cuts=step(.43,mark)*step(abs(radius-4.),.38);
        float ticks=step(.33,mark)*step(abs(radius-4.),.095);
        float sigil=max(max(ticks,cuts),1.-smoothstep(.022,.064,ring));
        ink=mix(ink,vec3(.83,.52,.21),.76*sigil);
        if(p.z<16.65){
            float trace=abs(sin(radius*1.09-TIME*.31));
            glow+=vec3(.083,.51,.43)*(pow(trace,82.)*(.23+speck)+sigil*.58);
            ink*=vec3(.46,.76,.85);
        }else{
            glow+=vec3(.86,.15,.029)*sigil*(.46+.24*sin(TIME*1.6));
            ink*=vec3(.82,.73,.88);
        }
    }
    if(horizontal && (kind<3.5 || (kind>13.5 && kind<14.5))){
        ink*=1.-.36*shore.g;
    }
    if(kind>13.5 && kind<14.5 && horizontal && map_id==1 && p.z>46.){
        float post=min(abs(abs(p.x-7.5)-3.),abs(abs(p.x-7.5)-7.4));
        float ao=length(vec2(post,max(abs(p.z-52.64)-.43,0.)));
        ink*=.6+.4*smoothstep(.4,1.47,ao);
    }
    if(kind>13.5 && kind<14.5 && horizontal && map_id==2 && p.y<.1){
        float west=length(max(abs(p.xz-vec2(34.6,44.2))-vec2(2.64,5.96),0.));
        float east=length(max(abs(vec2(abs(p.x-46.5)-6.,p.z-36.))-vec2(2.86,1.96),0.));
        ink*=.6+.4*smoothstep(.0,1.57,min(west,east));
    }
    float focus_shadow=1.-smoothstep(.12,.73,length((p.xz-hero_at.xz)*vec2(.89,1.3)));
    if(abs(hero_at.y-p.y)<.33) ink*=1.-.52*focus_shadow;
    if(map_id<=4 && !dark) {
        float leaves=cloud(floor((p.xz+p.y*.56)*8.)*.073+vec2(.01*TIME,.0));
        float branches=cloud(q*vec2(.77,.45)+leaves*.6);
        float density=(map_id<=2)?.32:.22;
        float dapples=1.-density*smoothstep(.48,.73,leaves*.72+branches*.34+.14*speck);
        ink*=dapples;
    }
    ALBEDO=ink*(1.-rain*.17);
    EMISSION=glow+ink*.032;
    ROUGHNESS=rough;
    SPECULAR=.18;
    METALLIC=metal;
}

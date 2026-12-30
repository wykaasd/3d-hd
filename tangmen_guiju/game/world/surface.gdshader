shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_schlick_ggx;
#include "res://world/cover.gdshaderinc"
#include "res://world/texels.gdshaderinc"
#include "res://world/paint.gdshaderinc"
#include "res://world/relief.gdshaderinc"
// UV.x stores the finish. UV.y marks treads, rooted leaves or the height of an earth shelf.
// 0 paving, 1 boards, 2 turf, 3 trap, 4 cliff, 5 timber, 6 bronze, 7 leaf, 8 altar, 9 brick,
// 10 silk, 11 granite, 12 clay tiles, 13 lime, 14 packed earth, 15 bamboo, 16 eroded rock.
varying vec3 world_pos;
varying vec3 axis;
varying vec3 tint;
varying float kind;
varying vec2 half_span;
uniform int map_id=1;
uniform sampler2D coast : filter_nearest,repeat_disable;
uniform sampler2D contacts : filter_nearest,repeat_disable;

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
vec3 earth(vec2 q,float grain,float large,float speck,float track) {
    vec2 a=q*vec2(1.81,2.24)+.12*speck;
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
    float broad=cloud(q*.84+.24*speck);
    float wear=smoothstep(.04,.96,track+speck*.22-.1);
    vec3 dirt=mix(vec3(.40,.316,.235),vec3(.72,.621,.479),large*.53+broad*.47);
    vec3 stone=mix(vec3(.44,.399,.353),vec3(.624,.59,.501),id);
    float paved=(map_id==2?.52:.73)-.09*wear;
    float exposed=smoothstep(paved,paved+.22,broad*.56+id*.33+large*.23+speck*.23);
    vec3 soil=mix(dirt,stone*(.79+.2*edge)+.08*step(.91,edge),exposed);
    soil*=.791+.24*speck+.071*grain+.048*step(.88,grain);
    float grit=hash(floor(q*vec2(10.,14.)));
    float chip=step(.86,grit)*step(.14,grain)*(1.-.70*wear);
    soil=mix(soil,stone*(.82+.36*grain),.43*chip);
    soil*=.95+.145*wear;
    soil*=1.-.29*(1.-edge)*exposed;
    // A common warm dust layer ties gravel and earth together. Keep the
    // broad worn path readable, but let the silhouette carry the fine detail.
    vec3 dust=mix(vec3(.444,.385,.302),vec3(.652,.575,.458),.46*large+.54*broad);
    soil=mix(soil,dust*(.95+.145*wear),.285);
    float green=smoothstep(.76,.98,.36*speck+.5*large+.3*cloud(q*1.46));
    if(map_id==1 && q.y>47. && q.x<20.){
        float verge=abs(q.x-7.5-2.7*smoothstep(63.,71.,q.y));
        green=max(green,smoothstep(2.65,5.65,verge+1.55*broad+speck-.86));
    }
    if(map_id==2 && q.y>49.){
        green=max(green,smoothstep(2.4,5.3,abs(q.x-45.)+1.6*broad+speck-.92)*smoothstep(49.,56.,q.y));
    }
    green*=1.-.72*wear;
    return mix(soil,vec3(.27,.38,.18)*(.58+.53*speck+.51*broad),green*.91);
}
void vertex(){
    world_pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    axis=abs(normalize(MODEL_NORMAL_MATRIX*NORMAL));
    half_span=abs(UV2);
    tint=COLOR.rgb;
    kind=UV.x;
    if(kind>6.5 && kind<7.5){
        VERTEX.x+=.038*step(-.5,UV.y)*sin(TIME*1.27+world_pos.y*.73+world_pos.z*.44);
    }
}
void fragment(){
    vec3 anchor=actor_center(hero_at,VIEW_MATRIX);
    if(!IN_SHADOW_PASS && hidden_at(world_pos,VERTEX,anchor,FRAGCOORD.xy,VIEW_MATRIX)){discard;}
    if(!atlas && !IN_SHADOW_PASS && VERTEX.z>anchor.z*.60 && ((kind>14.5 && kind<15.5) || (kind>6.5 && kind<7.5))){
        if(smoothstep(.43,.60,VERTEX.z/anchor.z)<stipple(FRAGCOORD.xy)){discard;}
    }
    vec3 p=texel_point(world_pos);
    bool horizontal=axis.y>.68;
    // Wrap one texel of soil over the retaining wall, including the tiny
    // lip where the walkable shelf meets its sloping shoulder.
    bool soil=kind>13.5 && kind<14.5;
    if(soil && !horizontal && abs(UV.y-world_pos.y)*TEXEL_PER_M<1.){
        horizontal=true;
        NORMAL=VIEW_MATRIX[1].xyz;
    }
    vec2 q=horizontal ? p.xz : vec2(axis.x>axis.z?p.z:p.x,p.y);
    float noise=hash(floor(q*TEXEL_PER_M));
    // UV2 is centred on the real quad. Neither treads nor stone blocks
    // receive a spurious bright diagonal where their triangles join.
    vec2 rim=(half_span-abs(UV2))*TEXEL_PER_M;
    float framed=step(.055,min(half_span.x,half_span.y));
    float trim=framed*(1.-step(1.,min(rim.x,rim.y)));
    float lip_light=trim*step(0.,rim.x<rim.y?-UV2.x:UV2.y);
    float large=cloud(q*.27);
    float speck=cloud(q*4.4)*.64+noise*.36;
    vec3 shore=texture(coast,(p.xz+16.)/vec2(128.,96.)).rgb;
    vec3 ink=tint;
    vec2 slope=vec2(0.);
    float spec=.18;
    float rough=.86;
    float metal=0.;
    vec3 glow=vec3(.0);
    bool abutment=soil && !horizontal;
    if(kind<.5 || (kind>8.5 && kind<9.5) || abutment){
        float chips=cloud(q*7.4);
        vec2 uv2=q+1.5+vec2(chips-.5,speck-.5)*.052;
        vec2 brick=horizontal?uv2*vec2(.666667,1.333333):uv2*vec2(.89,1.8);
        if(abutment){
            // The earth shelf is held by smaller staggered fieldstones.
            ink=mix(vec3(.43,.407,.352),vec3(.54,.545,.495),large);
            brick=uv2*vec2(1.17,2.44);
            brick.x+=.37*hash(vec2(floor(brick.y),3.));
        }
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
        if(abutment) ink*=.93+.18*step(.7,chips);
        vec2 size_m=horizontal?vec2(1.5,.75):(abutment?vec2(.855,.41):vec2(1.124,.556));
        slope=joint_slope(f,size_m,.19)*(1.-.8*seam);
        rough=.78+.1*tile+.067*seam;
        if(horizontal && rain>0.){
            // Shallow pools collect between the darker, lower paving stones.
            float pool=smoothstep(.43,.62,large*.53+cloud(q*1.37)*.26+.12*tile+.09*speck);
            float gleam=smoothstep(.49,.69,cloud(q*vec2(.6,3.4)+vec2(.1*TIME,0.)));
            float ring=length(fract(q*1.36)-.5);
            float phase=fract(TIME*1.37+hash(floor(q*1.36)));
            float drop=step(abs(ring-phase*.43),.037)*(1.-phase);
            glow+=vec3(.18,.30,.40)*(gleam*.64+drop*.92+.22)*pool;
            ink*=1.-.34*pool;
            rough=mix(.54,.35,pool);
            spec=mix(.34,.49,pool);
            slope*=1.-.53*pool;
        }
    } else if(kind<1.5 || (kind>4.5 && kind<5.5)){
        bool post=kind>4.5 && !horizontal && half_span.y>half_span.x*1.6;
        vec2 timber=post?q.yx:q;
        vec2 boards=timber*vec2(.4444,2.667);
        boards.x+=floor(boards.y)*.421;
        vec2 strip=fract(boards);
        vec2 inset=min(strip,1.-strip)*vec2(2.25,.375)*TEXEL_PER_M;
        float gap=1.-smoothstep(.18,.69,min(inset.x,inset.y));
        float plank=hash(floor(boards));
        float curve=cloud(timber*vec2(.74,2.04)+plank);
        float thread=cloud(timber*vec2(.84,17.2)+curve*1.39);
        float knot=sin((strip.y+curve*.68+plank)*31.);
        float fiber=.29*(plank-.5)+.24*(thread-.5)+.10*(speck-.5)+.039*knot;
        ink*=.845+fiber*(horizontal && kind<1.5?.73:1.);
        ink*=1.-gap*(kind<1.5?.24:.19);
        if(kind>4.5){
            float curl=abs(fract(timber.y*7.+.27*curve+.18*thread)-.5);
            ink*=.95+.095*step(.21,curl)+.12*(thread-.5);
            ink*=1.+.26*lip_light-.08*trim;
        }
        vec2 grain_slope=joint_slope(strip,vec2(2.25,.375),kind<1.5?.10:.065);
        grain_slope.y+=(thread-.5)*.049;
        slope=post?grain_slope.yx:grain_slope;
        if(kind<1.5 && horizontal){
            float peg=length(vec2((min(strip.x,1.-strip.x)-.054)*6.,strip.y-.46-.08*plank));
            float worn=hash(floor(boards)+vec2(step(.5,strip.x),.37));
            ink*=1.-.34*(1.-smoothstep(.047,.102,peg))*(.44+.56*worn);
            ink+=.052*step(.913,strip.y)*(1.-gap);
        }
        if(!horizontal){ink*=.83;}
        if(UV.y>1.5) ink=ink*1.1+vec3(.054,.047,.035);
        rough=.70+.12*thread-.22*rain;
        spec=.24+.12*rain;
    } else if(kind<2.5){
        float patch=cloud(q*1.45);
        float grass=cloud(q*vec2(7.9,4.1));
        vec3 turf=mix(vec3(.19,.31,.22),vec3(.53,.65,.30),.44*large+.31*grass+.25*noise);
        ink=mix(turf,ink,.27);
        ink*=.73+.32*grass+.14*step(.68,speck)+.14*large;
        ink=mix(ink,vec3(.37,.31,.23),smoothstep(.60,.86,patch+speck*.16)*.56);
        if(!horizontal){ink*=vec3(.58,.54,.53);}
    } else if(kind<3.5){
        vec2 cell=abs(fract((q+1.5)/3.)-.5);
        float m=max(cell.x,cell.y);
        float border=(1.-smoothstep(.013,.03,abs(m-.395)))+(1.-smoothstep(.003,.013,abs(m-.44)));
        float inner=(1.-smoothstep(.015,.03,abs(cell.x+cell.y-.18)));
        ink*=.70+.24*speck;
        ink=mix(ink,vec3(.83,.56,.22),clamp(border+inner,0.,1.));
        glow=ink*(border+inner)*.18;
    } else if(kind<4.5 || kind>15.5){
        float rock=cloud(q*vec2(1.45,2.7));
        float strata=cloud(q*vec2(.61,5.4)+large);
        float cut=.46*rock+.31*strata+.23*speck;
        float band=step(.41,cut)+step(.62,cut);
        ink*=.72+.167*band+.091*noise;
        float lichen=.37*rock+.25*large+.24*speck+.15*noise+.13*axis.y;
        float moss=smoothstep(.66,.79,lichen);
        if(map_id<=4){
            vec3 green=mix(vec3(.16,.274,.157),vec3(.386,.516,.23),step(.82,lichen));
            ink=mix(ink,green,.81*moss);
        }
        if(!horizontal) ink*=vec3(.74,.81,.85);
        ink+=vec3(.123,.126,.092)*lip_light*(.52+.48*noise);
        ink*=1.-.11*(trim-lip_light);
        float wet_rock=max(rain,1.-smoothstep(.04,.68,abs(p.y+.48)+.27*speck));
        rough=mix(.81+.07*moss,.46+.053*speck,wet_rock);
        spec=mix(.18,.40,wet_rock);
        slope=vec2(rock-.5,strata-.5)*.09;
        if(kind>15.5){
            // Bands continue across adjacent faces. Dark joints and chips break
            // up the ledge before a wet sheen catches the last half metre.
            vec2 r=vec2(p.x+.41*p.z,p.y+.13*p.x-.08*p.z);
            float warp=cloud(r*.94);
            float vein=fract(2.43*r.y+.57*warp+.15*speck);
            float fault=step(.86,vein)*smoothstep(.28,.68,warp);
            ink*=1.02-.30*fault+.13*step(vein,.12);
            float line=map_id==3?-1.35:(map_id==4?-.48:-1.16);
            float wet=1.-smoothstep(.04,.68,p.y-line+.14*(warp-.5));
            ink*=mix(vec3(1.),vec3(.47,.61,.67),wet);
            rough=mix(.78+.086*moss,.39,wet);
            spec=mix(.20,.46,wet);
            if(map_id==3 || map_id==4){
                float foam=1.-smoothstep(.015,.119,abs(p.y-line-.052-.083*sin(TIME*1.3+r.x*3.1)));
                glow+=vec3(.17,.36,.37)*foam*(.27+.74*speck);
            }
            slope=vec2(speck-.5,warp-.5)*.09;
            slope.y+=.12*fault;
        }
    } else if(kind<6.5){
        ink*=.81+.23*speck;
        rough=.37+.12*speck;
        spec=.49;
        metal=.56;
        glow=ink*.04;
        slope=(vec2(large,speck)-.5)*.086;
    } else if(kind<7.5){
        float tuft=step(.48,speck)+step(.76,speck);
        ink*=mix(vec3(.68,.79,.91),vec3(1.23,1.13,.93),.5*tuft)*(.89+.15*large+.08*noise);
        glow=ink*.025;
    } else if(kind>14.5){
        ink*=.71+.24*cloud(q*vec2(9.6,.84))+.21*noise;
        ink*=.87+.15*smoothstep(.0,6.,p.y);
    } else if(kind>13.5){
        ink=earth(q,noise,large,speck,shore.b);
        rough=.93-rain*.41;
        spec=.13+.23*rain;
    } else if(kind>12.5){
        float weather=cloud(q*vec2(1.3,.84));
        ink*=.80+.095*weather+.096*large+.105*speck;
        ink*=1.-.20*smoothstep(.66,.95,.53*weather+.32*large+.31*speck);
        rough=.94;
    } else if(kind>11.5){
        // The sloped roof already has half-round cover tiles. Shade across
        // each real ridge, and draw the cross-course joint one pixel wide.
        float run=axis.x>axis.z?p.z:p.x;
        vec2 course=vec2(run*5.,p.y*6.3);
        float clay=hash(floor(course));
        float join=step(.79,fract(course.y))*step(.31,axis.y);
        ink*=.74+.24*clay+.21*speck+.064*large+.13*step(.82,axis.y)-.22*join;
        ink*=1.-.13*step(axis.y,.19);
        ink+=vec3(.041,.057,.071)*lip_light;
        float crown=sin(6.283185*fract(course.x));
        vec2 tile_slope=vec2(-.104*crown,.135*(step(.78,fract(course.y))-step(fract(course.y),.21)));
        slope=horizontal && axis.x>axis.z?tile_slope.yx:tile_slope;
        rough=.46+.074*clay-.11*rain;
        spec=.40+.065*rain;
    } else if(kind>10.5){
        float pores=cloud(q*vec2(4.6,2.9)+large);
        float crust=cloud(q*vec2(1.7,.68)+pores*.42);
        float bloom=smoothstep(.64,.86,.57*crust+.21*large+.22*speck+.12*noise);
        ink*=.68+.24*crust+.18*speck+.11*noise;
        ink=mix(ink,ink*vec3(.67,.70,.63),bloom*.76);
        float bevel=lip_light*(.62+.38*speck);
        ink+=vec3(.09,.083,.056)*step(.87,pores);
        ink*=1.-.15*(trim-lip_light);
        ink+=vec3(.157,.148,.108)*bevel;
        float moss=smoothstep(.69,.87,.58*crust+.18*large+.24*noise);
        ink=mix(ink,ink*vec3(.63,.73,.41),moss*(horizontal?.62:.29));
        rough=.79+.082*pores-.34*rain;
        spec=.23+.22*rain;
        slope=vec2(pores-.5,crust-.5)*.071;
    } else if(kind>9.5){
        float rib=step(.74,fract(p.y*9.));
        glow=ink*vec3(1.36,1.04,.59)*(.98-.19*rib);
    } else {
        ink*=.79+.19*noise;
        glow=ink*(.36+.13*sin(TIME*1.66+q.x));
    }
    if(UV.y<-.5 && !horizontal && (abs(kind-5.)<.5 || abs(kind-13.)<.5)){
        float foot=-UV.y-1.;
        float head=(kind>12.5?3.1:2.45)-foot;
        float streak=cloud(q*vec2(3.7,.84));
        ink=patina(ink,foot,head,streak,noise,kind>12.5?.93:.35);
    }
    if(chamber && horizontal && kind<.5){
        // Whole concentric seals connect the segmented bronze insets.
        bool lower=p.z>35. && p.y<.1;
        float seal_z=lower?(p.z>45.?51.:39.):(p.z<17.?9.:24.);
        vec2 center=vec2(45.,seal_z);
        vec2 d=p.xz-center;
        float radius=length(d);
        float angle=atan(d.y,d.x+.0001);
        float mark=abs(fract(angle*3.81972)-.5);
        float reach=lower?(p.z>45.?3.17:1.18):4.;
        float width=lower?.295:.41;
        float ring=abs(abs(radius-reach)-width);
        float cuts=step(.43,mark)*step(abs(radius-reach),width);
        float ticks=step(.33,mark)*step(abs(radius-reach),.095);
        float sigil=max(max(ticks,cuts),1.-smoothstep(.022,.064,ring));
        if(lower) {
            // 新月内缘留一道明弧，八个铆点错开环外的刻度。
            float moon=step(radius,1.59)*smoothstep(1.45,1.52,length(d+vec2(.55,.26)));
            float stud=step(.14,abs(fract(angle*1.27324)-.5))*step(abs(radius-2.39),.065);
            if(seal_z>45.) sigil=max(sigil,max(.64*moon,stud));
            ink=mix(ink,vec3(.49,.27,.12)*(.73+.31*speck),step(abs(radius-reach),width)*.81);
        }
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
    if(chamber && horizontal && kind>7.5 && kind<8.5 && abs(p.z-42.)<=1.51) {
        float edge=abs(p.z-42.);
        float bevel=1.-smoothstep(.026,.067,abs(edge-1.26));
        float teeth=step(.81,fract(p.x*1.33))*step(1.17,edge);
        float flow=cloud(p.xz*vec2(1.96,8.3)+vec2(TIME*.58,0.));
        vec3 fluid=mix(vec3(.25,.058,.095),vec3(.73,.204,.121),flow*.78+.18*noise);
        ink=mix(fluid,vec3(.21,.115,.102),smoothstep(.93,1.23,edge));
        ink=mix(ink,vec3(.75,.43,.13),max(bevel,teeth));
        glow=ink*(.14+.39*smoothstep(.59,.86,flow)+.11*bevel);
        rough=.33;
    }
    if(horizontal && (kind<3.5 || soil)){
        vec3 ao=texture(contacts,(p.xz+16.)/vec2(128.,96.)).rgb;
        float contact=p.y<1.2?ao.r:(p.y<3.6?ao.g:ao.b);
        ink*=1.-contact*vec3(1.,.96,.85);
    }
    if(soil && horizontal && map_id==1 && p.z>46.){
        float post=min(abs(abs(p.x-7.5)-3.),abs(abs(p.x-7.5)-7.4));
        float ao=length(vec2(post,max(abs(p.z-52.64)-.43,0.)));
        ink*=.6+.4*smoothstep(.4,1.47,ao);
    }
    float focus_shadow=1.-smoothstep(.12,.73,length((p.xz-hero_at.xz)*vec2(.89,1.3)));
    if(abs(hero_at.y-p.y)<.33) ink*=1.-.52*focus_shadow;
    if(horizontal && !atlas){
        for(int i=0;i<speaker_count;i++){
            vec4 foot=speakers[i];
            if(abs(foot.y-p.y)>.31 || distance(foot.xyz,hero_at)>=21.)continue;
            float shadow=1.-smoothstep(.12,.71,length((p.xz-foot.xz)*vec2(.92,1.42)));
            ink*=1.-(.39-.5*foot.w)*shadow;
        }
    }
    if(map_id<=4 && !dark) {
        float leaves=cloud(floor((p.xz+p.y*.56)*8.)*.073+vec2(.01*TIME,.0));
        float branches=cloud(q*vec2(.77,.45)+leaves*.6);
        float density=(map_id<=2)?.32:.22;
        float dapples=1.-density*smoothstep(.48,.73,leaves*.72+branches*.34+.14*speck);
        ink*=dapples;
    }
    ink=glaze(ink,kind>7.5 && kind<10.5?.08:.21);
    vec3 relief=face_slope(slope,horizontal,axis.x>axis.z);
    NORMAL=tilt(NORMAL,(VIEW_MATRIX*vec4(relief,0.)).xyz);
    ALBEDO=ink*(1.-rain*.17);
    EMISSION=glow+ink*.016;
    ROUGHNESS=rough;
    SPECULAR=spec;
    METALLIC=metal;
}

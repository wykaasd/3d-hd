shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_schlick_ggx;
#include "res://world/cover.gdshaderinc"
#include "res://world/texels.gdshaderinc"
#include "res://world/paint.gdshaderinc"
#include "res://world/relief.gdshaderinc"
#include "res://world/tiles.gdshaderinc"
// UV.x stores the finish. UV.y marks treads, rooted leaves or the height of an earth shelf.
// 0 paving, 1 boards, 2 turf, 3 trap, 4 cliff, 5 timber, 6 bronze, 7 leaf, 8 altar, 9 brick,
// 10 silk, 11 granite, 12 clay tiles, 13 lime, 14 packed earth, 15 bamboo, 16 eroded rock,
// 17 solid dressed stone.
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
// The path artist paints a signed distance in the coast mask. Interpolate
// only the distance, then cut on the painted grid. Colour is never filtered.
float lawn(vec2 q){
    vec2 pt=(q+16.)*4.-.5;
    vec2 off=fract(pt);
    vec2 a=floor(pt)+.5;
    vec2 inv=1./vec2(512.,384.);
    float nw=texture(coast,a*inv).b;
    float ne=texture(coast,(a+vec2(1.,0.))*inv).b;
    float sw=texture(coast,(a+vec2(0.,1.))*inv).b;
    float se=texture(coast,(a+1.)*inv).b;
    return 1.-2.*mix(mix(nw,ne,off.x),mix(sw,se,off.x),off.y);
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
    vec3 p=texel_point(world_pos-district_origin);
    bool horizontal=axis.y>.68;
    // Wrap one texel of soil over the retaining wall, including the tiny
    // lip where the walkable shelf meets its sloping shoulder.
    bool soil=kind>13.5 && kind<14.5;
    if(soil && !horizontal && abs(UV.y-world_pos.y)*TEXEL_PER_M<1.){
        horizontal=true;
        NORMAL=VIEW_MATRIX[1].xyz;
    }
    vec2 q=horizontal ? p.xz : vec2(axis.x>axis.z?p.z:p.x,p.y);
    vec2 cell_px=painted_cell(q);
    // UV2 is centred on the real quad. Neither treads nor stone blocks
    // receive a spurious bright diagonal where their triangles join.
    vec2 rim=(half_span-abs(UV2))*TEXEL_PER_M;
    float framed=step(.055,min(half_span.x,half_span.y));
    float trim=framed*(1.-step(1.,min(rim.x,rim.y)));
    float lip_light=trim*step(0.,rim.x<rim.y?-UV2.x:UV2.y);
    vec3 shore=texture(coast,(p.xz+16.)/vec2(128.,96.)).rgb;
    vec3 ink=tint;
    vec2 slope=vec2(0.);
    float spec=.18;
    float rough=.86;
    float metal=0.;
    vec3 glow=vec3(.0);
    bool abutment=soil && !horizontal;
    if(kind>16.5){
        ink=tint*(.863+.17*lip_light-.35*(trim-lip_light));
        if(framed>.5 && min(rim.x,rim.y)<2. && trim<.5) ink*=1.11;
        rough=.78;
    } else if(kind<.5 || (kind>8.5 && kind<9.5) || (kind>10.5 && kind<11.5) || abutment){
        bool paving=horizontal && kind<.5;
        vec3 limestone=abutment?vec3(.46,.43,.36):tint;
        ink=granite(cell_px,limestone,paving);
        if(paving && map_id==1){
            // Match the eastern landing to the practice yard, retaining light
            // on the 1px chamfers. White blockout floors must not clip to white.
            if(p.x>69.) ink*=vec3(.65,.67,.69);
            else if(p.y>4.65) ink*=vec3(.79,.81,.84);
        }
        if(paving && map_id==0)ink*=vec3(.69,.71,.73);
        if(paving && map_id==4)ink*=vec3(.84,.85,.87);
        slope=gradient_at(4.,cell_px)*(paving?.18:.32);
        if(!paving && framed>.5){
            ink*=1.-.76*(trim-lip_light);
            ink+=vec3(.163,.136,.082)*lip_light;
        }
        if(!horizontal) ink*=vec3(.78,.82,.85);
        rough=.78;
        spec=.23;
        if(horizontal && rain>0.){
            // Only the moving weather field uses continuous noise.
            float pool=smoothstep(.4,.66,cloud(q*.67));
            float gleam=smoothstep(.49,.69,cloud(q*vec2(.6,3.4)+vec2(.1*TIME,0.)));
            float ring=length(fract(q*1.36)-.5);
            float phase=fract(TIME*1.37+hash(floor(q*1.36)));
            float drop=step(abs(ring-phase*.43),.037)*(1.-phase);
            ink=ink*(1.-.34*pool)+vec3(.18,.30,.40)*(gleam*.64+drop*.92+.22)*pool;
            rough=mix(.54,.35,pool);
            spec=mix(.34,.49,pool);
            slope*=1.-.53*pool;
        }
    } else if(kind<1.5 || (kind>4.5 && kind<5.5)){
        bool post=kind>4.5 && !horizontal && half_span.y>half_span.x*1.6;
        vec2 timber=post?cell_px.yx:cell_px;
        ink=cedar(timber,tint,kind<1.5);
        vec2 grain_slope=gradient_at(1.,timber)*(kind<1.5?.14:.21);
        slope=post?grain_slope.yx:grain_slope;
        if(kind>4.5 && framed>.5){
            ink*=1.-.75*(trim-lip_light);
            ink+=vec3(.124,.076,.031)*lip_light;
        }
        if(tint.r<.09 || tint.b>tint.r*1.2) ink=tint;
        else if(kind>4.5) ink*=vec3(.78,.78,.81);
        if(UV.y>1.5) ink=ink*1.1+vec3(.054,.047,.035);
        rough=.72-.22*rain;
        spec=.24+.12*rain;
    } else if(kind<2.5 || soil){
        // A hard one-pixel turf lip. Only its outer three cells receive
        // ordered coverage. No blended green haze across the worn road.
        vec3 tuft=texture(tile_turf,cell_px/48.).rgb;
        float edge=soil?(map_id==0?-10.:lawn(cell_px/(.5*TEXEL_PER_M))*(.5*TEXEL_PER_M)):10.;
        edge+=clamp((tuft.g-.58)*11.,-2.,2.)+3.*bayer4(cell_px)-1.5;
        if(edge>=0.){
            ink=tuft*vec3(.639,.707,.814)*(edge<1.?vec3(.33,.36,.21):vec3(1.));
            if(!horizontal) ink*=.53;
            rough=.92-rain*.26;
            slope=gradient_at(3.,cell_px)*.19;
        }else{
            ink=texture(tile_ochre,cell_px/48.).rgb*vec3(.646,.625,.719)*(.982+.035*shore.b);
            rough=.90-rain*.38;
            slope=gradient_at(2.,cell_px)*.13;
        }
        spec=.13+.23*rain;
    } else if(kind<3.5){
        vec2 cell=abs(fract((q+1.5)/3.)-.5);
        float m=max(cell.x,cell.y);
        float border=(1.-smoothstep(.013,.03,abs(m-.395)))+(1.-smoothstep(.003,.013,abs(m-.44)));
        float inner=(1.-smoothstep(.015,.03,abs(cell.x+cell.y-.18)));
        ink*=.82;
        ink=mix(ink,vec3(.83,.56,.22),clamp(border+inner,0.,1.));
        glow=ink*(border+inner)*.18;
    } else if(kind<4.5 || kind>15.5){
        float noise=hash(cell_px);
        float large=cloud(q*.27);
        float speck=cloud(q*2.2)*.64+noise*.36;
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
        ink*=.91+.17*lip_light;
        rough=.39;
        spec=.49;
        metal=.56;
        glow=ink*.04;
    } else if(kind<7.5){
        ink*=vec3(.72,.81,.79);
        rough=.92;
    } else if(kind>14.5){
        ink*=.75+.12*smoothstep(.0,6.,p.y);
    } else if(kind>12.5){
        ink=mix(ink,vec3(.965,.867,.66),.51);
        rough=.94;
    } else if(kind>11.5){
        // Run the rows along the ridge and the pans down the fall line.
        bool across=axis.x>axis.z;
        vec2 roof=across?cell_px.yx:cell_px;
        if(horizontal){
            float side=dot((INV_VIEW_MATRIX*vec4(NORMAL,0.)).xyz,across?vec3(1.,0.,0.):vec3(0.,0.,1.))<0.?-1.:1.;
            roof.y*=side;
            ink=texture(tile_roof,roof/48.).rgb*mix(vec3(.94,.936,.85),tint*2.48,.25);
            vec2 roll=gradient_at(0.,roof)*vec2(.57,.33*side);
            slope=across?roll.yx:roll;
        }else{
            ink=tint*.61+lip_light*vec3(.12,.113,.084);
        }
        rough=.49-.11*rain;
        spec=.40+.065*rain;
    } else if(kind>9.5){
        float rib=step(.74,fract(p.y*9.));
        glow=ink*vec3(1.36,1.04,.59)*(.98-.19*rib);
    } else {
        ink*=.89;
        glow=ink*(.36+.13*sin(TIME*1.66+q.x));
    }
    if(UV.y<-.5 && !horizontal && (abs(kind-5.)<.5 || abs(kind-13.)<.5)){
        float foot=-UV.y-1.;
        float head=(kind>12.5?3.1:2.45)-foot;
        vec2 extent=half_span*TEXEL_PER_M;
        ink=wall_ink(ink,q,framed>.5?rim:vec2(50.),extent,foot-(kind>12.5?.3:.21),head,kind>12.5);
    }
    if(kind>12.5 && kind<13.5 && !horizontal && UV.y>=-.5 && min(half_span.x,half_span.y)>1.){
        ink=wall_ink(ink*.89,q,rim,half_span*TEXEL_PER_M,half_span.y+UV2.y-.74,half_span.y-UV2.y,true);
    }
    if(chamber && horizontal && kind<.5){
        // Whole concentric seals connect the segmented bronze insets.
        float speck=texture(tile_stone,cell_px/48.).r;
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
        vec3 fluid=mix(vec3(.25,.058,.095),vec3(.73,.204,.121),flow*.92);
        ink=mix(fluid,vec3(.21,.115,.102),smoothstep(.93,1.23,edge));
        ink=mix(ink,vec3(.75,.43,.13),max(bevel,teeth));
        glow=ink*(.14+.39*smoothstep(.59,.86,flow)+.11*bevel);
        rough=.33;
    }
    if(horizontal && map_id!=0 && (kind<3.5 || soil)){
        vec3 ao=texture(contacts,(p.xz+16.)/vec2(128.,96.)).rgb;
        float contact=p.y<1.2?ao.r:(p.y<3.6?ao.g:ao.b);
        ink*=1.-contact*vec3(1.,.96,.85);
    }
    if(soil && horizontal && map_id==1 && p.z>46.){
        float post=min(abs(abs(p.x-7.5)-3.),abs(abs(p.x-7.5)-7.4));
        float ao=length(vec2(post,max(abs(p.z-52.64)-.43,0.)));
        ink*=.6+.4*smoothstep(.4,1.47,ao);
    }
    float focus_shadow=1.-smoothstep(.12,.73,length((p.xz+district_origin.xz-hero_at.xz)*vec2(.89,1.3)));
    if(abs(hero_at.y-p.y)<.33) ink*=1.-.52*focus_shadow;
    if(horizontal && !atlas){
        for(int i=0;i<speaker_count;i++){
            vec4 foot=speakers[i];
            if(abs(foot.y-p.y)>.31 || distance(foot.xyz,hero_at)>=21.)continue;
            float shadow=1.-smoothstep(.12,.71,length((p.xz+district_origin.xz-foot.xz)*vec2(.92,1.42)));
            ink*=1.-(.39-.5*foot.w)*shadow;
        }
    }
    ink=glaze(ink,(kind>7.5 && kind<10.5) || soil?.05:.11);
    vec3 relief=face_slope(slope,horizontal,axis.x>axis.z);
    NORMAL=tilt(NORMAL,(VIEW_MATRIX*vec4(relief,0.)).xyz);
    ALBEDO=ink*(1.-rain*.17);
    EMISSION=glow;
    ROUGHNESS=rough;
    SPECULAR=spec;
    METALLIC=metal;
}

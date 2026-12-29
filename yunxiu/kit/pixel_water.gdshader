shader_type spatial;
render_mode cull_disabled, specular_disabled, diffuse_lambert;
// Map UV.x to shallow water (1) / deep water (0). Opaque, no screen/depth read needed.
uniform vec4 deep : source_color = vec4(.025,.32,.44,1.);
uniform vec4 mid : source_color = vec4(.046,.65,.69,1.);
uniform vec4 shallows : source_color = vec4(.46,.84,.73,1.);
uniform vec4 sunlit : source_color = vec4(.94,1.,.93,1.);
uniform float pixels_m : hint_range(2.,120.) = 28.;
uniform float ripple_speed : hint_range(0.,4.) = 1.;
uniform float edge_foam : hint_range(0.,1.) = .46;
uniform float reflect_strength : hint_range(0.,1.) = 0.;
uniform sampler2D mirror : source_color, filter_linear,repeat_disable;
// Yunxiu keeps one reflection viewport across all connected waters.
// 0 = generic UV.x, 1 = mill, 2 = Qinghe, 3 = lotus pool, 4 = ridge lake.
uniform int waterway=0;
uniform sampler2D reflection:source_color,filter_linear,repeat_disable;
uniform bool mirrored=false;
uniform bool waterfall=false;
uniform float aspect=1.;
uniform float reflected=0.;
uniform float flood=0.;
uniform vec4 climate;
uniform float rain;
uniform float frost;
uniform float dusk;
uniform float night;
uniform float cloud;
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
void vertex(){VERTEX.y+=flood;xz=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;}
void fragment(){
    vec2 p=floor(xz*pixels_m+.5)/pixels_m;
    float ice=frost;
    float dark=night;
    float shore=UV.x;
    float mask=1.;
    if(waterway==1) {
        float bank=max(0.,3.25-abs(p.x-3.5));
        shore=1.-smoothstep(.035,2.12,bank);
        mask=1.-.29*(1.-smoothstep(.44,1.41,abs(p.y-3.)));
    }
    if(waterway==2){
        // For Qinghe, UV.x is the measured distance in metres to either
        // bank, including the return around the two western corners.
        float bed=n2(p*.914+1.3)+.48*n2(p*2.49);
        float bank=UV.x+.476*(bed-.71);
        shore=1.-smoothstep(.08,2.79,bank);
        mask=1.-.62*UV2.x;
    }
    if(waterway==3){
        shore=smoothstep(.38,1.1,length((p-vec2(57.48,9.68))/vec2(7.49,3.65)));
        ice=climate.x;dark=climate.z;
    }
    if(waterway==4){
        float radius=length((UV-.5)*2.4);
        if(radius>1.12)discard;
        shore=smoothstep(.22,1.152,radius);
        ice=climate.z;dark=climate.w;
    }
    float t=TIME*ripple_speed*(1.-ice*.79);
    float drift=n2(p*vec2(.65,2.7)+vec2(-t*.24,.2*t));
    // At the confluence the current turns north. Cross ripples retain
    // a short silhouette from any of the fully orbiting camera headings.
    float stream=waterway==2?1.-smoothstep(93.,110.,p.x):0.;
    // Blend intensities, not coordinates. Interpolating rotated points
    // near the confluence would collapse them to a single line at t=.5.
    vec2 crossflow=stream>.5?p.yx:p;
    vec2 phase=vec2(.31*t,drift*1.2-t*.68);
    float glint=n2(crossflow*vec2(1.85,12.3)+phase);
    if(stream>.001 && stream<.999){
        float a=n2(p*vec2(1.85,12.3)+phase);
        float b=n2(p.yx*vec2(1.85,12.3)+phase);
        glint=mix(a,b,stream);
    }
    float fine=n2(p*vec2(1.32,5.11)+vec2(-.34*t,.17*t));
    float depth=shore+.14*(drift-.52)+.11*(n2(p*.8)-.5)+.045*(fine-.5);
    vec3 col=mix(deep.rgb,mid.rgb,smoothstep(.03,.86,depth));
    col=mix(col,shallows.rgb,smoothstep(.7,1.015,depth));
    col*=.91+.16*drift+.11*fine+.08*glint;
    float gain=waterway==0?reflect_strength:(waterway==2?reflected:float(mirrored))*.335;
    if(gain>.001){
        vec2 uv=vec2(SCREEN_UV.x,1.-SCREEN_UV.y)+vec2((glint-.5)*.019,(fine+glint-1.)*.027);
        uv.x=(uv.x-.5)*aspect+.5;
        vec3 refl=waterway==0?texture(mirror,uv).rgb:texture(reflection,uv).rgb;
        gain*=1.-smoothstep(.455,.503,max(abs(uv.x-.5),abs(uv.y-.5)));
        float w=gain*clamp(.7+fine*.49-.45*smoothstep(.86,1.,depth),0.,1.);
        col=mix(col,refl*vec3(.68,.87,.95),w);
    }
    float crest=smoothstep(.72,.94,glint)*smoothstep(.32,.73,fine+drift*.31);
    float beach=1.-smoothstep(.007,.018,abs(shore+.01*drift+.019*sin(t*1.31+p.x*.62)-.978));
    float lines=smoothstep(.834,.948,glint)*smoothstep(.52,.75,fine);
    float spark=step(.947,glint)*smoothstep(.4,.85,sin(t*1.5+p.y));
    float caustic=1.-smoothstep(.0,.065,abs(drift*.66+fine*.34-.52));
    if(waterway==2){
        float change=length(fwidth(xz));
        float detail=1.-smoothstep(.054,.327,change);
        // At map scale, longer crests replace the point highlights.
        float broad=n2(p*vec2(.337,1.89)+vec2(t*.19,t*.66));
        if(stream>.001)broad=mix(broad,n2(p.yx*vec2(.337,1.89)+vec2(t*.19,t*.66)),stream);
        float rivergrain=smoothstep(.65,.96,broad)*smoothstep(.31,.65,drift);
        col*=.902+.212*broad;
        float channel=UV.x+.276*drift+.096*sin(t*.79+p.x*1.33+p.y)-.519;
        float broken=smoothstep(.354,.713,fine*.694+drift*.413);
        beach=(1.-smoothstep(.012,.113,abs(channel)))*broken*.54*detail;
        beach+=.197*detail*UV2.x*(1.-smoothstep(.047,.125,abs(broad-.45)))*broken;
        crest*=.36+.49*detail;
        lines=lines*detail*.72+.243*rivergrain;
        spark*=detail*.84;
        col+=vec3(.024,.045,.044)*rivergrain;
        col*=1.-.168*(1.-smoothstep(.0,.81,UV.x));
    }
    col*=1.+.23*caustic*smoothstep(.62,.88,shore);
    col=mix(col,sunlit.rgb,min(.87,crest*.181+beach*edge_foam*(.35+fine)+lines*.34));
    vec3 sheen=mix(sunlit.rgb,vec3(1.,.61,.2),dusk);
    if(waterway==1||waterfall){
        float r=waterfall?length((p-vec2(133.38,-136.737))*vec2(.6,1.)):length((p-vec2(.87,-1.69))*vec2(.82,1.18));
        float size=waterfall?2.734:1.;
        float rings=smoothstep(.69,1.,sin(17.*r/size-t*4.62+drift*2.));
        float spray=(1.-smoothstep(.051,size,r+.2*glint))*(.12+.46*glint);
        col=mix(col,vec3(.74,.97,.92),spray+.18*rings*(1.-smoothstep(.22,size*2.,r)));
    }
    if(rain>.015){
        vec2 id=floor(p*1.46);
        float seq=fract(t*(1.04+.35*hash(id+5.))+hash(id));
        float delta=length(fract(p*1.46)-.32-.35*vec2(hash(id+2.),hash(id-1.)))-seq*.31;
        col+=rain*(1.-smoothstep(.0,.051,abs(delta)))*(.17-.17*seq)*smoothstep(.0,.13,seq);
    }
    col=mix(col,vec3(.62,.753,.858)+fine*.083,ice*(.22+.68*shore));
    col*=mask;
    ALBEDO=col;
    EMISSION=(col*.163+sheen*(spark*.787+lines*.297+beach*edge_foam*.16)*(1.-.74*cloud))*mix(vec3(1.),vec3(.13,.24,.46),dark);
    if(waterway==2)EMISSION+=dark*UV2.y*max(.0,glint-.25)*vec3(.68,.237,.059);
    ROUGHNESS=.72;
}

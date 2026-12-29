shader_type spatial;
render_mode diffuse_lambert, specular_disabled, cull_disabled;
// Continuous ground beds only. One texture, two scales, world-locked sampling.
// trail entries store the ends of an XZ segment in metres. Leave trail_count at zero for wild ground.
uniform sampler2D base_map : source_color, filter_nearest_mipmap, repeat_enable;
uniform vec4 tint : source_color = vec4(1.0);
uniform vec4 worn : source_color = vec4(0.76,0.63,0.52,1.0);
// Yunxiu: compacted loess, cut stone, frost, and wet margins share the world grid.
uniform sampler2D earth_map : source_color, filter_nearest_mipmap, repeat_enable;
uniform sampler2D stone_map : source_color, filter_nearest_mipmap, repeat_enable;
uniform vec4 season; // snow, wet, night, new growth
uniform bool village=true;
uniform bool approach=false;
uniform bool flat_pass=false;
uniform float tile_m : hint_range(0.05,80.0) = 5.0;
uniform float pixels_m : hint_range(2.0,180.0) = 28.0;
uniform float path_width : hint_range(0.05,12.0) = 1.45;
uniform float wear : hint_range(0.0,1.0) = 0.5;
uniform float wheel_marks : hint_range(0.0,1.0) = 0.0;
uniform int trail_count = 0;
uniform vec4 trails[32];
varying vec2 xz;
float hash(vec2 p){
    vec3 q=fract(vec3(p.xyx)*vec3(.1031,.1030,.0973));
    q+=dot(q,q.yzx+33.33);
    return fract((q.x+q.y)*q.z);
}
float n2(vec2 p){
    vec2 i=floor(p),f=fract(p);
    f=f*f*(3.0-2.0*f);
    return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+1.0),f.x),f.y);
}
void vertex(){
    xz=(MODEL_MATRIX*vec4(VERTEX,1.0)).xz;
    if(approach)VERTEX.y+=.19*smoothstep(80.,87.,xz.x);
}
void fragment(){
    vec2 p=floor(xz*pixels_m+.5)/pixels_m;
    float a=n2(p*.35), b=n2(p*1.57), c=n2(p*5.2);
    vec2 uv=(p+.34*vec2(a,b*.24+a))/tile_m;
    vec2 v=mat2(vec2(.79,.61),vec2(-.61,.79))*uv*.66;
    vec3 broad=texture(base_map,uv).rgb;
    vec3 close=texture(base_map,v+vec2(.34,.73)).rgb;
    vec3 col=mix(broad,close,smoothstep(.22,.78,n2(p*.62)));
    float outskirts=smoothstep(13.45,19.14,p.x);
    vec3 turf=mix(vec3(.607,.841,.759),vec3(.719,.855,.825),outskirts);
    col*=turf*tint.rgb*(.799+.235*a+.116*c);
    col*=mix(vec3(.713,1.032,1.16),vec3(.972,1.053,.95),smoothstep(.18,.764,a*.72+b*.28));
    vec3 green=col*vec3(.74,1.12,1.02);
    col=mix(col,green,.68*season.w);
    float bed=1.-smoothstep(.04,1.02,abs(abs(p.x-3.5)-3.25));
    col*=1.-.23*bed;
    float d=1.e6;
    float traffic=0.;
    for(int i=0;i<min(trail_count,32);i++){
        vec2 from=trails[i].xy;
        vec2 dv=trails[i].zw-from;
        float t=clamp(dot(p-from,dv)/max(.0001,dot(dv,dv)),0.0,1.0);
        vec2 gap=p-from-dv*t;
        d=min(d,dot(gap,gap));
    }
    if(trail_count>0){
        float spur=village?0.:smoothstep(1.997,4.652,abs(p.y-3.));
        d=sqrt(d)/(village?mix(path_width,2.56,outskirts):mix(path_width,1.017,spur));
        float edge=d+(b-.5)*.31+(a-.5)*.56+(c-.5)*.19;
        float w=1.-smoothstep(.49,1.17,edge);
        traffic=w;
        vec3 loam=texture(earth_map,uv*1.13).rgb*vec3(.862,.889,.946);
        vec3 compact=mix(loam,worn.rgb,.22)*(.81+.16*a+.19*b+.08*c);
        compact=mix(compact,compact*vec3(.64,.75,.74),bed);
        if (village) {
            // The old road is strongest at the bridgeheads. Keep turf and
            // isolated cobbles at the margins, never a rectangular stamp.
            float anchor=1.-smoothstep(3.72,9.4,abs(p.x-3.5));
            float edge2=edge+.28*(n2(floor(p*vec2(2.1,3.5)))-.5);
            float pavers=(1.-smoothstep(.321,.838,edge2))*(.816+.168*anchor)*(1.-outskirts);
            pavers*=smoothstep(.04,.39,a*.38+b*.62+anchor*.17);
            vec2 setts=p/vec2(2.69,2.26)+.009*vec2(c,a);
            vec3 stones=texture(stone_map,setts).rgb*vec3(.472,.483,.517);
            stones*=.68+.34*a+.339*n2(floor(p*vec2(1.5,3.45)));
            compact=mix(compact,stones,pavers);
        }
        float road_into_town=smoothstep(83.,89.,p.x)*(1.-smoothstep(.5,1.,d));
        vec3 flatstone=texture(stone_map,(p+.034*vec2(b,c))/vec2(2.47,2.55)).rgb*vec3(.47,.423,.389);
        compact=mix(compact,flatstone,road_into_town*(.78+.177*c));
        col=mix(col,compact,w*wear);
        float line=abs(d+(b-.5)*.06+(a-.5)*.18-.42);
        col*=1.-(village?mix(wheel_marks,.247,outskirts):wheel_marks)*(1.-spur)*(1.-smoothstep(.017,.077,line))*smoothstep(.25,.68,b);
    }
    float grain=hash(floor(p*pixels_m*.57));
    col*=1.+step(.982,grain)*.081-step(grain,.017)*.10;
    col*=1.-season.y*(.16+.24*b);
    float coverage=smoothstep(.08,.82,season.x-traffic*(.736-.21*c)+.45*(b-.5)+.31*(a-.5)+.245*(c-.5));
    col=mix(col,vec3(.724,.796,.893)*(.77+.104*a+.104*c+.12*b),coverage);
    ALBEDO=col;
    ROUGHNESS=1.-season.y*.35;
    if(flat_pass){EMISSION=col;ALBEDO=vec3(0.);}
}

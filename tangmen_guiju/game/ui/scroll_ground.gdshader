shader_type canvas_item;
render_mode unshaded;
uniform sampler2D cells: filter_nearest, repeat_disable;
uniform vec2 origin;
uniform vec2 cell_px;
uniform int district=1;

float hash(vec2 p){
    vec3 v=fract(p.xyx*vec3(.1213,.1031,.0932));
    v+=dot(v,v.yzx+34.43);
    return fract((v.x+v.y)*v.z);
}
float noise(vec2 p){
    vec2 c=floor(p),f=fract(p);
    f=f*f*(3.-2.*f);
    return mix(mix(hash(c),hash(c+vec2(1.,0.)),f.x),
               mix(hash(c+vec2(0.,1.)),hash(c+1.),f.x),f.y);
}
float wash(vec2 p){
    return .53*noise(p)+.28*noise(p*2.1)+.13*noise(p*4.7)+.06*noise(p*11.);
}
// A union of rounded cells. Retain the actual openings and stairs, lose the
// axis-aligned construction lines. g,b are the terrace levels and road mask.
vec3 island(vec2 p){
    vec2 centre=floor(p+.5);
    float land=2.,empty=2.,h=0.,way=0.,sum=0.;
    for(int y=-1;y<=1;y++) {
        for(int x=-1;x<=1;x++) {
            vec2 cell=centre+vec2(float(x),float(y));
            vec2 txt=vec2(0.);
            if(all(greaterThanEqual(cell,vec2(0.))) && all(lessThanEqual(cell,vec2(31.,21.)))){
                txt=texture(cells,(cell+.5)/vec2(32.,22.)).rg;
            }
            vec2 delta=abs(p-cell);
            float dist=length(max(delta-.5,0.));
            if(txt.x<.05) { empty=min(empty,dist); continue; }
            land=min(land,dist);
            vec2 tent=max(vec2(1.)-delta,0.);
            float w=tent.x*tent.y;
            sum+=w;
            h+=txt.x*w;
            way+=txt.y*w;
        }
    }
    return vec3(land-empty-.095,vec2(h,way)/max(sum,.001));
}
void fragment(){
    vec2 px=UV*vec2(1600.,900.);
    vec2 p=(px-origin)/cell_px;
    float paper=wash(px*.012);
    float fibre=noise(px*vec2(.07,.66))-.5;
    float grit=hash(floor(px*1.5))-.5;
    float dye=wash(px*.027)-.5;
    float ink=noise(px*.22)-.5;
    vec3 sheet=vec3(.943,.892,.763)+vec3(.10,.134,.152)*(paper-.49);
    vec3 water=vec3(.36,.62,.59);
    vec3 low=vec3(.64,.714,.487);
    vec3 high=vec3(.839,.75,.493);
    if(district==2) {water=vec3(.28,.595,.585);low=vec3(.721,.769,.522);}
    if(district==3) {water=vec3(.221,.457,.46);low=vec3(.452,.602,.431);high=vec3(.665,.716,.535);}
    if(district==4) {water=vec3(.309,.614,.66); low=vec3(.801,.685,.455);high=vec3(.867,.765,.581);}
    if(district==5) {water=vec3(.375,.501,.584);low=vec3(.577,.648,.643);high=vec3(.75,.605,.434);}
    if(district==6) {water=vec3(.552,.278,.277);low=vec3(.774,.536,.427);high=vec3(.713,.655,.557);
        water=mix(vec3(.204,.569,.591),water,smoothstep(5.2,7.2,p.y+dye*2.));}
    vec2 border=abs((px-vec2(641.,467.))/vec2(633.,381.));
    float edge=1.-smoothstep(.72,1.02,max(border.x,border.y)+dye*.13);
    float flow=wash(px*vec2(.0056,.027));
    float wet=clamp(.64+.72*dye+.29*(flow-.5),.18,.86);
    if(district==1) wet*=.54;
    vec3 col=mix(sheet,water,wet*edge);
    vec2 ripple=vec2(px.x*.028,px.y*.49+noise(px*.022)*3.);
    float stroke=smoothstep(.66,.89,noise(ripple))*smoothstep(.4,.6,flow);
    col=mix(col,sheet,stroke*edge*.78);
    vec2 warp=vec2(dye,.56*(flow-.5)+dye)*.88+vec2(ink*.087);
    if(district>=5) warp*=.44;
    vec3 coast=island(p+warp);
    float d=coast.x;
    vec3 shore=vec3(.198,.343,.313);
    if(district>=5) shore=vec3(.262,.245,.216);
    // Wet ink, dry pale strip, vertical facing and the sunlit top of the land.
    float foam=1.-smoothstep(.24,.60,d);
    col=mix(col,sheet,.70*foam);
    col=mix(col,water,(1.-smoothstep(.22,.42,d))*.46);
    col=mix(col,sheet,.84*(1.-smoothstep(.04,.09,abs(d-.27))));
    float bank=island(p+warp-vec2(.033,.19)).x;
    float tooth=noise(px*vec2(.34,.044));
    col=mix(col,shore*(.82+.55*tooth+.45*dye),1.-smoothstep(.026,.068,bank));
    col=mix(col,shore,1.-smoothstep(.017,.066,d));
    vec3 ground=mix(low,high,coast.y);
    ground=mix(ground,sheet,.18+.12*coast.z);
    ground+=vec3(.295*dye+.16*(paper-.5)+.051*ink);
    ground=mix(ground,shore,.32*smoothstep(-.24,-.08,d));
    ground=mix(ground,sheet,.72*smoothstep(-.109,-.044,d));
    col=mix(col,ground,1.-smoothstep(-.025,.003,d));
    col+=vec3(.042*fibre+.051*grit+.014*ink);
    COLOR=vec4(col,1.);
}

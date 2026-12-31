shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_schlick_ggx;
#include "res://world/cover.gdshaderinc"
#include "res://world/texels.gdshaderinc"
uniform sampler2D canopy : filter_linear,repeat_disable;
uniform vec4 extent;
uniform sampler2D grass : source_color,filter_nearest,repeat_enable;
uniform sampler2D cliff : source_color,filter_nearest,repeat_enable;
varying vec3 place;
varying vec3 face;
void vertex(){
    place=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    face=NORMAL;
}
void fragment(){
    if(!IN_SHADOW_PASS && hidden_at(place,VERTEX,actor_center(hero_at,VIEW_MATRIX),FRAGCOORD.xy,VIEW_MATRIX))discard;
    vec3 pos=texel_point(place);
    vec3 turf=texture(grass,pos.xz*.24).rgb;
    vec2 plane=abs(face.x)>abs(face.z)?pos.zy:pos.xy;
    vec3 rock=texture(cliff,plane*vec2(.098,.12)).rgb;
    // The plantings taper to stone under the cliff lip and to ochre at
    // the waterline. The tonal bands are part of the mesh, not screen noise.
    float band=floor(COLOR.r*5.)*.2;
    vec3 meadow=mix(vec3(.068,.145,.109),vec3(.426,.463,.17),band);
    meadow*=vec3(.64,.69,.79)+turf*.63;
    vec3 shale=mix(vec3(.116,.15,.142),vec3(.32,.329,.232),band);
    shale*=vec3(.58,.62,.68)+.84*rock;
    float ledge=step(.71+.12*COLOR.b,face.y+.081*turf.g);
    vec3 paint=mix(shale,meadow,ledge);
    paint=mix(paint,paint*vec3(.57,.74,.96),.65*COLOR.b);
    float edge=1.-smoothstep(-.47,.27,pos.y+turf.g*.17);
    paint=mix(paint,vec3(.17,.171,.093)*(.74+.31*rock.r),edge);
    ALBEDO=paint*COLOR.g*texture(canopy,(pos.xz-extent.xy)/extent.zw).r*(1.-.17*rain);
    SPECULAR=.14;
    ROUGHNESS=.93;
}

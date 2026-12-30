// Each hand-painted pixel covers four metric grid cells. A 48 px plate
// spans four metres. Keep the height samples inside their own panel when
// looking across a repeat seam, including faces in negative coordinates.
uniform sampler2D tile_roof : source_color, filter_nearest, repeat_enable;
uniform sampler2D tile_cedar : source_color, filter_nearest, repeat_enable;
uniform sampler2D tile_ochre : source_color, filter_nearest, repeat_enable;
uniform sampler2D tile_turf : source_color, filter_nearest, repeat_enable;
uniform sampler2D tile_stone : source_color, filter_nearest, repeat_enable;
uniform sampler2D relief_strip : filter_nearest, repeat_enable;
vec2 painted_cell(vec2 m){
    return floor(m*(.5*TEXEL_PER_M))+.5;
}
float relief_at(float plate,vec2 pixel){
    vec2 tap=vec2(48.*plate,0.)+mod(pixel,48.);
    return texture(relief_strip,tap/vec2(240.,48.)).r;
}
vec2 gradient_at(float plate,vec2 pixel){
    vec2 step_x=vec2(1.,0.);
    vec2 step_y=vec2(0.,1.);
    return vec2(relief_at(plate,pixel-step_x)-relief_at(plate,pixel+step_x),
                relief_at(plate,pixel-step_y)-relief_at(plate,pixel+step_y));
}
vec3 cedar(vec2 cell,vec3 tint,bool deck){
    vec3 plank=texture(tile_cedar,cell/48.).rgb;
    float value=dot(tint,vec3(.32,.58,.10));
    // Continue the joinery through the architraves, retaining very dark
    // recesses and the original distinction between stain and worn wood.
    vec3 stain=mix(vec3(.70,.44,.27),tint,.41)*clamp(.29+1.9*value,.09,1.3);
    vec3 pigment=plank*vec3(1.63,2.73,3.85)*stain;
    return deck?mix(plank*vec3(1.11,1.41,1.69),tint, .35):pigment;
}
vec3 granite(vec2 cell,vec3 tint,bool floor_face){
    vec3 block=texture(tile_stone,cell/48.).rgb;
    vec3 stone=mix(vec3(.64,.64,.63),tint,.61);
    vec3 ink=block*stone*vec3(1.60,1.66,1.73);
    return floor_face ? mix(ink,stone,.47) : ink;
}

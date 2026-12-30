shader_type spatial;
render_mode cull_disabled, specular_disabled, ambient_light_disabled;
uniform sampler2D frame : source_color, filter_nearest, repeat_disable;
uniform vec3 wash : source_color = vec3(1.);
void vertex(){
    // Match Sprite3D's full billboard in both the main and reflected camera.
    MODELVIEW_MATRIX=VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0],INV_VIEW_MATRIX[1],
                                     INV_VIEW_MATRIX[2],MODEL_MATRIX[3]);
}
void fragment(){
    vec4 texel=texture(frame,UV);
    if(texel.a<.5){discard;}
    // Retain the painted shading and let the cutout write real scene depth.
    float value=dot(texel.rgb,vec3(.213,.715,.072));
    ALBEDO=texel.rgb*wash*(1.-.096*smoothstep(.68,.98,value));
    EMISSION=ALBEDO*.701;
}
void light(){
    // A camera-facing card has no useful diffuse normal. The shadow map
    // still supplies actual attenuation beneath eaves and between pillars.
    if(LIGHT_IS_DIRECTIONAL){
        DIFFUSE_LIGHT+=vec3(.126*ATTENUATION);
    }else{
        DIFFUSE_LIGHT+=min(vec3(.061),LIGHT_COLOR*ATTENUATION*.017);
    }
}

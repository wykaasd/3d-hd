// Offset at the depth of the 156 x 128 billboard, in metres. A small
// vertical capsule follows its silhouette at every zoom. Being near the
// lens alone never makes a leaf or a complete roof disappear.
float ridge_mask(vec3 point,vec3 focus,float extra) {
	if (focus.z>-.1 || point.z<focus.z-.05) return 0.;
	vec2 offset=point.xy*(-focus.z)/max(.01,-point.z)-focus.xy;
	offset.y=max(0.,abs(offset.y)-.32);
	float r=length(offset);
	return 1.-smoothstep(.74+extra,1.16+extra,r);
}

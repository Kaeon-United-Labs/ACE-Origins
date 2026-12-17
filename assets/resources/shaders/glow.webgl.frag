precision highp float;
varying vec2 vUv;
uniform vec3 starColor;
uniform float strength;
void main(void) {
	float r = length(vUv);
	if (r > 1.0) discard;
	// from the limb of the star outwards: a hot ring, then a long soft fall
	float core = exp(-pow(r * 3.2, 2.0));
	float halo = pow(1.0 - r, 3.0) * 0.5;
	float ray = pow(max(0.0, 1.0 - r), 6.0);
	vec3 col = starColor * (core * 1.4 + halo + ray * 0.6) * strength;
	gl_FragColor = vec4(col, clamp(core + halo, 0.0, 1.0));
}

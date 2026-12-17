precision highp float;
precision highp sampler2D;
varying vec3 vWorld;
varying vec2 vUv;
uniform vec3 planetCenter;
uniform float planetRadius;
uniform float innerRadius;
uniform float outerRadius;
uniform vec3 iceAlbedo;
uniform vec3 dustAlbedo;
uniform float seed;
uniform float frequency;
uniform vec3 axis;

uniform vec3 sunPos[4];
uniform vec3 sunCol[4];
uniform int nSuns;


vec3 hash33(vec3 p) {
	p = vec3(dot(p, vec3(127.1, 311.7, 74.7)), dot(p, vec3(269.5, 183.3, 246.1)), dot(p, vec3(113.5, 271.9, 124.6)));
	return fract(sin(p) * 43758.5453123) * 2.0 - 1.0;
}
float vnoise(vec3 p) {
	vec3 i = floor(p), f = fract(p);
	vec3 u = f * f * (3.0 - 2.0 * f);
	float a = dot(hash33(i + vec3(0, 0, 0)), f - vec3(0, 0, 0));
	float b = dot(hash33(i + vec3(1, 0, 0)), f - vec3(1, 0, 0));
	float c = dot(hash33(i + vec3(0, 1, 0)), f - vec3(0, 1, 0));
	float d = dot(hash33(i + vec3(1, 1, 0)), f - vec3(1, 1, 0));
	float e = dot(hash33(i + vec3(0, 0, 1)), f - vec3(0, 0, 1));
	float g = dot(hash33(i + vec3(1, 0, 1)), f - vec3(1, 0, 1));
	float h = dot(hash33(i + vec3(0, 1, 1)), f - vec3(0, 1, 1));
	float k = dot(hash33(i + vec3(1, 1, 1)), f - vec3(1, 1, 1));
	return mix(mix(mix(a, b, u.x), mix(c, d, u.x), u.y), mix(mix(e, g, u.x), mix(h, k, u.x), u.y), u.z);
}
float fbm3(vec3 p, int oct) {
	float s = 0.0, a = 0.5;
	for (int i = 0; i < 8; i++) {
		if (i >= oct) break;
		s += a * vnoise(p);
		p = p * 2.03 + vec3(7.1, 3.3, 1.7);
		a *= 0.5;
	}
	return s;
}


// distance along a ray to a sphere: x is the near hit, y the far (both negative or x > y for a miss)
vec2 raySphere(vec3 o, vec3 d, float r) {
	float b = dot(o, d);
	float c = dot(o, o) - r * r;
	float disc = b * b - c;
	if (disc < 0.0) return vec2(1.0, -1.0);
	float s = sqrt(disc);
	return vec2(-b - s, -b + s);
}

void main(void) {
	float r = mix(innerRadius, outerRadius, vUv.x);
	float u = (r - innerRadius) / (outerRadius - innerRadius);
	float bands = fbm3(vec3(r / planetRadius * frequency, seed * 7.0, 0.0), 6) * 0.5 + 0.5;
	float gaps = smoothstep(0.30, 0.55, fbm3(vec3(r / planetRadius * frequency * 0.35, seed * 3.0, 4.0), 4) * 0.5 + 0.5);
	float edge = smoothstep(0.0, 0.05, u) * (1.0 - smoothstep(0.93, 1.0, u));
	float density = clamp(bands * gaps * 1.4, 0.0, 1.0) * edge;
	if (density < 0.02) discard;
	vec3 albedo = mix(dustAlbedo, iceAlbedo, bands);
	vec3 light = vec3(0.0);
	for (int i = 0; i < 4; i++) {
		if (i >= nSuns) break;
		vec3 L = normalize(sunPos[i] - vWorld);
		// the planet's shadow falls across the rings
		vec2 sh = raySphere(vWorld - planetCenter, L, planetRadius);
		float lit = (sh.x > 0.0) ? 0.0 : 1.0;
		light += sunCol[i] * (0.28 + 0.72 * abs(dot(normalize(axis), L))) * lit;
	}
	vec3 col = albedo * light * 1.4;
	vec3 mapped = col / (1.0 + col * 0.18);
	gl_FragColor = vec4(pow(clamp(mapped, 0.0, 1.0), vec3(1.0 / 2.2)), density * 0.92);
}

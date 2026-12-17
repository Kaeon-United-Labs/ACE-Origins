precision highp float;
precision highp sampler2D;
varying vec3 vDir;
uniform float seed;
uniform float density;
uniform float band;
uniform vec3 bandAxis;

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


// stars: a cell of the sphere holds at most one, at a place and brightness of its own
vec3 stars(vec3 d, float scale, float threshold, float sizeScale) {
	vec3 p = d * scale;
	vec3 cell = floor(p);
	vec3 local = fract(p) - 0.5;
	vec3 h = hash33(cell + seed) * 0.5 + 0.5;
	vec3 centre = (hash33(cell * 1.7 + seed + 9.0)) * 0.30;
	float r = h.x;
	if (r < threshold) return vec3(0.0);
	float mag = pow((r - threshold) / (1.0 - threshold), 3.0);
	float dist = length(local - centre);
	float core = smoothstep(0.09 * sizeScale, 0.0, dist);
	vec3 tint = mix(vec3(1.0, 0.82, 0.62), vec3(0.72, 0.82, 1.0), h.y);
	return tint * core * (0.25 + 2.5 * mag);
}

void main(void) {
	vec3 d = normalize(vDir);
	vec3 col = vec3(0.0);
	col += stars(d, 90.0, 1.0 - 0.06 * density, 1.0);
	col += stars(d, 190.0, 1.0 - 0.05 * density, 0.9);
	col += stars(d, 420.0, 1.0 - 0.03 * density, 0.8) * 0.8;
	// the band of the galaxy: dense along a great circle, broken by dust
	float lat = dot(d, normalize(bandAxis));
	float strength = exp(-lat * lat * 14.0);
	float cloud = fbm3(d * 3.0 + seed, 5) * 0.5 + 0.5;
	float dust = fbm3(d * 7.0 + 11.0 + seed, 5) * 0.5 + 0.5;
	vec3 glow = mix(vec3(0.34, 0.30, 0.38), vec3(0.62, 0.52, 0.42), cloud) * strength * (0.55 + 0.9 * cloud) * (1.0 - 0.7 * smoothstep(0.35, 0.7, dust));
	col += glow * band * 0.22;
	col += stars(d, 700.0, 1.0 - 0.18 * strength * density, 0.8) * strength * 0.5;
	gl_FragColor = vec4(col, 1.0);
}

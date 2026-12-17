// Made from ace.planetclouds's WebGL variant by Tools/glsl-to-gdshader.mjs. Edit that one, and run it again.
shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;

varying vec3 vWorld;

uniform vec3 camPos;
uniform vec3 planetCenter;
uniform float cloudRadius;
uniform mat3 spin;
uniform float coverage;
uniform float freq;
uniform float time;
uniform float seed;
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

void vertex() {
	vec4 w = MODEL_MATRIX * vec4(VERTEX, 1.0);
	vWorld = w.xyz;
}

void fragment() {
	vec3 o = camPos - planetCenter;
	vec3 d = normalize(vWorld - camPos);
	vec2 hit = raySphere(o, d, cloudRadius);
	if (hit.y < 0.0) discard;
	float t = hit.x > 0.0 ? hit.x : hit.y;
	vec3 p = o + d * t;
	vec3 n = normalize(p);
	vec3 local = spin * n;
	float base = fbm3(local * freq + vec3(seed, time * 0.0004, 0.0), 5);
	float detail = fbm3(local * freq * 3.4 + vec3(time * 0.0016, seed, 3.0), 4);
	float c = base + 0.28 * detail;
	float amount = smoothstep(0.30 - coverage * 0.5, 0.52 - coverage * 0.5, c);
	if (amount < 0.01) discard;
	vec3 light = vec3(0.0);
	for (int i = 0; i < 4; i++) {
		if (i >= nSuns) break;
		vec3 L = normalize(sunPos[i] - planetCenter);
		float ndl = dot(n, L);
		light += sunCol[i] * (smoothstep(-0.1, 0.35, ndl) * (0.18 + 0.82 * max(ndl, 0.0)));
	}
	vec3 col = vec3(0.92, 0.94, 0.97) * light * (1.0 - 0.25 * smoothstep(0.35, 0.8, c));
	vec3 mapped = col / (1.0 + col * 0.18);
	{ vec4 _out = vec4(pow(clamp(mapped, 0.0, 1.0), vec3(1.0 / 2.2)), amount * 0.95); ALBEDO = pow(max(_out.rgb, vec3(0.0)), vec3(2.2)); ALPHA = _out.a; }
}

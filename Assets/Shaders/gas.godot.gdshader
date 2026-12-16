// Made from ace.gas's WebGL variant by Tools/glsl-to-gdshader.mjs. Edit that one, and run it again.
shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;

varying vec3 vWorld;
varying vec3 vObj;

uniform vec3 camPos;
uniform vec3 planetCenter;
uniform vec3 colour1;
uniform vec3 colour2;
uniform vec3 colour3;
uniform float sharpness;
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

void vertex() {
	vObj = normalize(VERTEX);
	vec4 w = MODEL_MATRIX * vec4(VERTEX, 1.0);
	vWorld = w.xyz;
}

void fragment() {
	vec3 n = normalize(vObj);
	vec3 N = normalize(vWorld - planetCenter);
	float lat = n.y;
	// bands of latitude, bent by turbulence, with storms that drift along them
	float warpX = fbm3(vec3(lat * 3.0, n.x * 2.0 + seed, n.z * 2.0), 4);
	float bands = sin(lat * 14.0 + warpX * 4.5 + fbm3(n * 5.0 + vec3(time * 0.003, seed, 0.0), 4) * 1.4);
	float t = smoothstep(-1.0, 1.0, bands * (sharpness * 0.28));
	float t2 = smoothstep(-0.2, 0.9, sin(lat * 6.0 + warpX * 2.0 + seed));
	vec3 col = mix(mix(colour1, colour2, t), colour3, t2 * 0.55);
	col += 0.08 * fbm3(n * 24.0 + seed, 4);
	vec3 V = normalize(camPos - vWorld);
	vec3 light = vec3(0.0);
	for (int i = 0; i < 4; i++) {
		if (i >= nSuns) break;
		vec3 L = normalize(sunPos[i] - vWorld);
		float ndl = dot(N, L);
		light += sunCol[i] * (smoothstep(-0.15, 0.25, ndl) * (0.1 + 0.9 * max(ndl, 0.0)));
	}
	vec3 lit = pow(col, vec3(2.2)) * light * 1.5;
	vec3 mapped = lit / (1.0 + lit * 0.18);
	{ vec4 _out = vec4(pow(clamp(mapped, 0.0, 1.0), vec3(1.0 / 2.2)), 1.0); ALBEDO = pow(max(_out.rgb, vec3(0.0)), vec3(2.2)); ALPHA = _out.a; }
}

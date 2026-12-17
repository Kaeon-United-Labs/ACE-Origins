// Made from ace.star's WebGL variant by Tools/glsl-to-gdshader.mjs. Edit that one, and run it again.
shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;

varying vec3 vWorld;
varying vec3 vObj;

uniform vec3 camPos;
uniform vec3 starColor;
uniform float time;
uniform float seed;
uniform float power;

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
	vec3 V = normalize(camPos - vWorld);
	float mu = clamp(dot(n, V), 0.0, 1.0);
	// granulation, drifting slowly, and larger cooler patches
	float g1 = fbm3(n * 9.0 + vec3(0.0, time * 0.02, seed), 5);
	float g2 = fbm3(n * 3.0 + vec3(seed, time * 0.01, 0.0), 4);
	float spots = smoothstep(0.30, 0.55, g2) * 0.45;
	float surface = 0.82 + 0.5 * g1 - spots;
	// limb darkening
	float limb = 0.35 + 0.65 * pow(mu, 0.6);
	vec3 col = starColor * surface * limb * power;
	col = mix(col, starColor * power * 1.15, 0.12);
	{ vec4 _out = vec4(col, 1.0); ALBEDO = pow(max(_out.rgb, vec3(0.0)), vec3(2.2)); ALPHA = _out.a; }
}

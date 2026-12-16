// Made from ace.atmosphere's WebGL variant by Tools/glsl-to-gdshader.mjs. Edit that one, and run it again.
shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;

varying vec3 vWorld;

uniform vec3 camPos;
uniform vec3 planetCenter;
uniform float groundRadius;
uniform float atmoRadius;
uniform float scaleHeight;
uniform vec3 rayleigh;
uniform float mieStrength;
uniform float density;
uniform vec3 sunPos[4];
uniform vec3 sunCol[4];
uniform int nSuns;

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
	vec2 atm = raySphere(o, d, atmoRadius);
	if (atm.y < 0.0) discard;
	vec2 gnd = raySphere(o, d, groundRadius);
	float t0 = max(atm.x, 0.0);
	float t1 = atm.y;
	if (gnd.y > 0.0 && gnd.x > 0.0 && gnd.x < t1) t1 = gnd.x;
	if (t1 <= t0) discard;
	float steps = 14.0;
	float dt = (t1 - t0) / steps;
	vec3 sum = vec3(0.0);
	float opticalView = 0.0;
	for (int i = 0; i < 14; i++) {
		vec3 p = o + d * (t0 + dt * (float(i) + 0.5));
		float h = length(p) - groundRadius;
		float rho = exp(-max(h, 0.0) / scaleHeight) * density;
		opticalView += rho * dt;
		for (int s = 0; s < 4; s++) {
			if (s >= nSuns) break;
			vec3 L = normalize(sunPos[s] - planetCenter);
			vec2 hit = raySphere(p, L, atmoRadius);
			float lightLen = max(hit.y, 0.0);
			// density toward the sun, by a mean over its path
			float hm = max(length(p + L * lightLen * 0.4) - groundRadius, 0.0);
			float opticalSun = exp(-hm / scaleHeight) * density * lightLen * 0.55;
			vec2 shadow = raySphere(p, L, groundRadius);
			float blocked = (shadow.x > 0.0) ? 0.0 : 1.0;
			vec3 att = exp(-(opticalSun + opticalView) * rayleigh);
			float mu = dot(d, L);
			float phaseR = 0.75 * (1.0 + mu * mu);
			float g = 0.76;
			float phaseM = (1.0 - g * g) / pow(1.0 + g * g - 2.0 * g * mu, 1.5) * 0.5;
			vec3 scatter = rayleigh * phaseR + vec3(mieStrength / scaleHeight * phaseM);
			vec3 sc = sunCol[s]; sc = mix(sc, vec3(max(sc.r, max(sc.g, sc.b))), 0.65);
				sum += sc * scatter * att * rho * dt * blocked * 1.15;
		}
	}
	vec3 transmit = exp(-opticalView * rayleigh);
	float alpha = clamp(1.0 - (transmit.r + transmit.g + transmit.b) / 3.0, 0.0, 1.0);
	vec3 mapped = sum / (1.0 + sum);
	{ vec4 _out = vec4(pow(clamp(mapped, 0.0, 1.0), vec3(1.0 / 2.2)), alpha); ALBEDO = pow(max(_out.rgb, vec3(0.0)), vec3(2.2)); ALPHA = _out.a; }
}

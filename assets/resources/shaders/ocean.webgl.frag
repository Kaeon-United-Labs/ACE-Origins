precision highp float;
precision highp sampler2D;
varying vec3 vWorld;
varying vec3 vNormal;
varying float vDepth;
uniform vec3 camPos;
uniform vec3 planetCenter;
uniform float time;
uniform vec3 shallowColor;
uniform vec3 deepColor;
uniform vec3 skyColor;
uniform sampler2D waves;

uniform vec3 sunPos[4];
uniform vec3 sunCol[4];
uniform int nSuns;

void main(void) {
	vec3 N0 = normalize(vNormal);
	vec3 V = normalize(camPos - vWorld);
	float dist = length(camPos - vWorld);
	vec3 up = normalize(vWorld - planetCenter);
	// ripples as the tangent plane sees them
	vec3 t1 = normalize(cross(up, vec3(0.31, 0.93, 0.19)));
	vec3 t2 = cross(up, t1);
	vec2 uvw = vec2(dot(vWorld, t1), dot(vWorld, t2));
	vec2 a = texture2D(waves, uvw / 38.0 + vec2(time * 0.011, time * 0.007)).xy * 2.0 - 1.0;
	vec2 b = texture2D(waves, uvw / 9.0 + vec2(-time * 0.019, time * 0.013)).xy * 2.0 - 1.0;
	float fade = 1.0 / (1.0 + dist * 0.0007);
	vec3 N = normalize(N0 + (t1 * (a.x + 0.5 * b.x) + t2 * (a.y + 0.5 * b.y)) * 0.28 * fade);
	float depth = max(vDepth, 0.0);
	float shoal = exp(-depth / 140.0);
	vec3 water = mix(deepColor, shallowColor, shoal);
	water = water * 2.4 + skyColor * 0.05;
	float fres = pow(1.0 - clamp(dot(N, V), 0.0, 1.0), 4.0);
	vec3 col = water * 0.0;
	vec3 spec = vec3(0.0);
	float sunLit = 0.0;
	for (int i = 0; i < 4; i++) {
		if (i >= nSuns) break;
		vec3 L = normalize(sunPos[i] - vWorld);
		float day = smoothstep(-0.1, 0.2, dot(up, L));
		float ndl = max(dot(N, L), 0.0);
		col += water * sunCol[i] * (0.06 + 0.9 * ndl) * day;
		vec3 H = normalize(L + V);
		spec += sunCol[i] * pow(max(dot(N, H), 0.0), 220.0) * 2.0 * day;
		sunLit += day;
	}
	col += (skyColor * 0.55 + vec3(0.1)) * (0.18 + fres * 0.8) * clamp(sunLit, 0.0, 1.0);
	col += spec;
	// foam where the ground comes close to the surface
	float foam = smoothstep(7.0, 0.0, depth) * smoothstep(-5.0, 0.0, vDepth);
	col += foam * 0.5 * clamp(sunLit, 0.0, 1.0);
	float alpha = clamp(0.42 + (1.0 - shoal) * 0.58 + fres * 0.3 + foam * 0.4, 0.0, 1.0);
	alpha *= smoothstep(-6.0, 1.5, vDepth);
	vec3 mapped = col / (1.0 + col * 0.18);
	gl_FragColor = vec4(pow(clamp(mapped, 0.0, 1.0), vec3(1.0 / 2.2)), alpha);
}

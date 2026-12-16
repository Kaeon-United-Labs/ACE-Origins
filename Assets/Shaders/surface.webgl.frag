precision highp float;
precision highp sampler2D;
varying vec3 vWorld;
varying vec3 vNormal;
varying float vHeight;
uniform vec3 camPos;
uniform vec3 planetCenter;
uniform vec3 axis;
uniform float seaLevel;
uniform float warmth;
uniform float barren;
uniform float tileNear;
uniform vec3 skyColor;
uniform vec3 tint;
uniform sampler2D grassT, rockT, sandT, iceT;

uniform vec3 sunPos[4];
uniform vec3 sunCol[4];
uniform int nSuns;


vec3 lin(vec3 c) { return pow(c, vec3(2.2)); }

// one layer, sampled along all three axes so that cliffs do not stretch
vec3 tri(sampler2D t, vec3 p, vec3 n, float tile, float f) {
	vec3 w = pow(abs(n), vec3(4.0));
	w /= (w.x + w.y + w.z);
	vec3 a = lin(texture2D(t, p.zy / tile).rgb);
	vec3 b = lin(texture2D(t, p.xz / tile).rgb);
	vec3 c = lin(texture2D(t, p.xy / tile).rgb);
	vec3 near = a * w.x + b * w.y + c * w.z;
	vec3 w2 = w;
	vec3 far = lin(texture2D(t, p.zy / (tile * 23.0)).rgb) * w2.x + lin(texture2D(t, p.xz / (tile * 23.0)).rgb) * w2.y + lin(texture2D(t, p.xy / (tile * 23.0)).rgb) * w2.z;
	return mix(near, far, f);
}

void main(void) {
	vec3 rel = vWorld - planetCenter;
	vec3 up = normalize(rel);
	vec3 N = normalize(vNormal);
	float dist = length(camPos - vWorld);
	float lat = abs(dot(up, normalize(axis)));
	float slope = 1.0 - clamp(dot(N, up), 0.0, 1.0);
	float h = vHeight - seaLevel;      // metres above the sea (or the lowest ground, where there is no sea)

	// the temperature: cold toward the poles and the heights, warm at the equator
	float cold = clamp(lat * 1.15 - warmth + h / 9000.0, 0.0, 1.0);
	float f = smoothstep(120.0, 1600.0, dist);
	float steep = smoothstep(0.10, 0.34, slope);
	float beach = (1.0 - smoothstep(10.0, 90.0, h)) * (1.0 - steep);
	float snow = smoothstep(0.55, 0.78, cold + (h > 3000.0 ? 0.15 : 0.0)) * (1.0 - smoothstep(0.35, 0.6, slope));
	float rockW = max(steep, smoothstep(2500.0, 6500.0, h));

	vec3 p = vWorld;
	vec3 col = vec3(0.0);
	float wRock = clamp(rockW, 0.0, 1.0);
	float wSand = beach * (1.0 - wRock);
	float wSnow = snow * (1.0 - wRock * 0.7);
	float wGrass = max(1.0 - wRock - wSand - wSnow, 0.0) * (1.0 - barren);
	float wDust = max(1.0 - wRock - wSand - wSnow, 0.0) * barren;
	float sum = wRock + wSand + wSnow + wGrass + wDust;
	wRock /= sum; wSand /= sum; wSnow /= sum; wGrass /= sum; wDust /= sum;

	if (wRock > 0.01) col += wRock * tri(rockT, p, N, tileNear * 2.0, f);
	if (wSand > 0.01) col += wSand * tri(sandT, p, N, tileNear, f);
	if (wSnow > 0.01) col += wSnow * tri(iceT, p, N, tileNear, f);
	if (wGrass > 0.01) col += wGrass * tri(grassT, p, N, tileNear, f) * vec3(0.82, 0.95, 0.7);
	if (wDust > 0.01) col += wDust * tri(sandT, p, N, tileNear * 1.7, f) * vec3(0.55, 0.52, 0.5);
	col *= tint;

	// light from every star near enough to matter
	vec3 light = vec3(0.0);
	for (int i = 0; i < 4; i++) {
		if (i >= nSuns) break;
		vec3 L = normalize(sunPos[i] - vWorld);
		float ndl = dot(N, L);
		float lit = max(ndl, 0.0);
		float wrap = max((ndl + 0.18) / 1.18, 0.0);
		float upNdl = dot(up, L);
		float day = smoothstep(-0.12, 0.18, upNdl);
		light += sunCol[i] * mix(wrap, lit, 0.6) * day;
	}
	vec3 ambient = skyColor * (0.012 + 0.03 * clamp(light.r + light.g + light.b, 0.0, 1.0));
	vec3 lit = col * (light * 3.4 + ambient);
	vec3 mapped = lit / (1.0 + lit * 0.18);
	gl_FragColor = vec4(pow(clamp(mapped, 0.0, 1.0), vec3(1.0 / 2.2)), 1.0);
}

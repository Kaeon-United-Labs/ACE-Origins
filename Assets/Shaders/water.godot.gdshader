// Made from ace.water's WebGL variant by Tools/glsl-to-gdshader.mjs. Edit that one, and run it again.
shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;

varying vec3 vWorld;

uniform vec3 camPos;
uniform vec3 sunDir;
uniform vec3 sunColor;
uniform vec3 fogColor;
uniform float fogDensity;
uniform float time;
uniform float level;
uniform vec3 shallowColor;
uniform vec3 deepColor;
uniform vec3 underColor;
uniform vec4 rect;
uniform vec4 hinfo;
uniform vec4 rect2;
uniform vec4 hinfo2;
uniform vec2 fadeA;
uniform vec2 fadeB;
uniform float under;
uniform sampler2D heightMap : filter_nearest, repeat_disable;
uniform sampler2D heightMap2 : filter_nearest, repeat_disable;
uniform sampler2D normA : filter_linear_mipmap, repeat_enable;
uniform sampler2D normB : filter_linear_mipmap, repeat_enable;
uniform samplerCube sky : filter_linear_mipmap;
uniform vec4 rect3;
uniform vec4 hinfo3;
uniform vec2 fade3;
uniform sampler2D heightMap3 : filter_nearest, repeat_disable;
uniform vec4 rect4;
uniform vec4 hinfo4;
uniform vec2 fade4;
uniform sampler2D heightMap4 : filter_nearest, repeat_disable;
uniform vec4 rect5;
uniform vec4 hinfo5;
uniform vec2 fade5;
uniform sampler2D heightMap5 : filter_nearest, repeat_disable;
uniform vec4 rect6;
uniform vec4 hinfo6;
uniform vec2 fade6;
uniform sampler2D heightMap6 : filter_nearest, repeat_disable;

float decode3(vec2 texel) {
	return texture(heightMap3, texel / hinfo3.x).r * hinfo3.z + hinfo3.y;
}

float decode4(vec2 texel) {
	return texture(heightMap4, texel / hinfo4.x).r * hinfo4.z + hinfo4.y;
}

float decode5(vec2 texel) {
	return texture(heightMap5, texel / hinfo5.x).r * hinfo5.z + hinfo5.y;
}

float decode6(vec2 texel) {
	return texture(heightMap6, texel / hinfo6.x).r * hinfo6.z + hinfo6.y;
}

float decode(vec2 texel) {
	return texture(heightMap, texel / hinfo.x).r * hinfo.z + hinfo.y;
}

float decode2(vec2 texel) {
	return texture(heightMap2, texel / hinfo2.x).r * hinfo2.z + hinfo2.y;
}

// the ground's height under a point, interpolated by hand (the 16 bits are in two channels); a second map covers a second island
float elevAt(vec2 xz) {
	vec2 uv = vec2(0.5 + (xz.x - rect.x) / rect.z, 0.5 + (xz.y - rect.y) / rect.w);
	if (uv.x < 0.0 || uv.y < 0.0 || uv.x > 1.0 || uv.y > 1.0) {
		vec2 uw = vec2(0.5 + (xz.x - rect2.x) / rect2.z, 0.5 + (xz.y - rect2.y) / rect2.w);
		if (rect2.z <= 0.0 || uw.x < 0.0 || uw.y < 0.0 || uw.x > 1.0 || uw.y > 1.0) {

			{
				vec2 u3 = vec2(0.5 + (xz.x - rect3.x) / rect3.z, 0.5 + (xz.y - rect3.y) / rect3.w);
				if (rect3.z > 0.0 && u3.x >= 0.0 && u3.y >= 0.0 && u3.x <= 1.0 && u3.y <= 1.0) {
					vec2 q3 = u3 * hinfo3.x - 0.5;
					vec2 j3 = floor(q3);
					vec2 g3 = fract(q3);
					return mix(
						mix(decode3(j3 + vec2(0.5, 0.5)), decode3(j3 + vec2(1.5, 0.5)), g3.x),
						mix(decode3(j3 + vec2(0.5, 1.5)), decode3(j3 + vec2(1.5, 1.5)), g3.x), g3.y);
				}
			}

			{
				vec2 u4 = vec2(0.5 + (xz.x - rect4.x) / rect4.z, 0.5 + (xz.y - rect4.y) / rect4.w);
				if (rect4.z > 0.0 && u4.x >= 0.0 && u4.y >= 0.0 && u4.x <= 1.0 && u4.y <= 1.0) {
					vec2 q4 = u4 * hinfo4.x - 0.5;
					vec2 j4 = floor(q4);
					vec2 g4 = fract(q4);
					return mix(
						mix(decode4(j4 + vec2(0.5, 0.5)), decode4(j4 + vec2(1.5, 0.5)), g4.x),
						mix(decode4(j4 + vec2(0.5, 1.5)), decode4(j4 + vec2(1.5, 1.5)), g4.x), g4.y);
				}
			}

			{
				vec2 u5 = vec2(0.5 + (xz.x - rect5.x) / rect5.z, 0.5 + (xz.y - rect5.y) / rect5.w);
				if (rect5.z > 0.0 && u5.x >= 0.0 && u5.y >= 0.0 && u5.x <= 1.0 && u5.y <= 1.0) {
					vec2 q5 = u5 * hinfo5.x - 0.5;
					vec2 j5 = floor(q5);
					vec2 g5 = fract(q5);
					return mix(
						mix(decode5(j5 + vec2(0.5, 0.5)), decode5(j5 + vec2(1.5, 0.5)), g5.x),
						mix(decode5(j5 + vec2(0.5, 1.5)), decode5(j5 + vec2(1.5, 1.5)), g5.x), g5.y);
				}
			}

			{
				vec2 u6 = vec2(0.5 + (xz.x - rect6.x) / rect6.z, 0.5 + (xz.y - rect6.y) / rect6.w);
				if (rect6.z > 0.0 && u6.x >= 0.0 && u6.y >= 0.0 && u6.x <= 1.0 && u6.y <= 1.0) {
					vec2 q6 = u6 * hinfo6.x - 0.5;
					vec2 j6 = floor(q6);
					vec2 g6 = fract(q6);
					return mix(
						mix(decode6(j6 + vec2(0.5, 0.5)), decode6(j6 + vec2(1.5, 0.5)), g6.x),
						mix(decode6(j6 + vec2(0.5, 1.5)), decode6(j6 + vec2(1.5, 1.5)), g6.x), g6.y);
				}
			}
			return hinfo.w;
		}
		vec2 q = uw * hinfo2.x - 0.5;
		vec2 j = floor(q);
		vec2 g = fract(q);
		float a2 = decode2(j + vec2(0.5, 0.5));
		float b2 = decode2(j + vec2(1.5, 0.5));
		float c2 = decode2(j + vec2(0.5, 1.5));
		float d2 = decode2(j + vec2(1.5, 1.5));
		return mix(mix(a2, b2, g.x), mix(c2, d2, g.x), g.y);
	}
	vec2 p = uv * hinfo.x - 0.5;
	vec2 i = floor(p);
	vec2 f = fract(p);
	float a = decode(i + vec2(0.5, 0.5));
	float b = decode(i + vec2(1.5, 0.5));
	float c = decode(i + vec2(0.5, 1.5));
	float d = decode(i + vec2(1.5, 1.5));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

// how much of an island is to be seen from here (the ground itself fades out by the same rule, far off): 1 whole, 0 gone
float seenAt(vec2 xz, float dist) {
	vec2 uv = vec2(0.5 + (xz.x - rect.x) / rect.z, 0.5 + (xz.y - rect.y) / rect.w);
	if (uv.x >= 0.0 && uv.y >= 0.0 && uv.x <= 1.0 && uv.y <= 1.0)
		return fadeA.y > fadeA.x ? 1.0 - smoothstep(fadeA.x, fadeA.y, dist) : 1.0;
	vec2 uw = vec2(0.5 + (xz.x - rect2.x) / rect2.z, 0.5 + (xz.y - rect2.y) / rect2.w);
	if (rect2.z > 0.0 && uw.x >= 0.0 && uw.y >= 0.0 && uw.x <= 1.0 && uw.y <= 1.0)
		return fadeB.y > fadeB.x ? 1.0 - smoothstep(fadeB.x, fadeB.y, dist) : 1.0;

	{
		vec2 u3 = vec2(0.5 + (xz.x - rect3.x) / rect3.z, 0.5 + (xz.y - rect3.y) / rect3.w);
		if (rect3.z > 0.0 && u3.x >= 0.0 && u3.y >= 0.0 && u3.x <= 1.0 && u3.y <= 1.0)
			return fade3.y > fade3.x ? 1.0 - smoothstep(fade3.x, fade3.y, dist) : 1.0;
	}

	{
		vec2 u4 = vec2(0.5 + (xz.x - rect4.x) / rect4.z, 0.5 + (xz.y - rect4.y) / rect4.w);
		if (rect4.z > 0.0 && u4.x >= 0.0 && u4.y >= 0.0 && u4.x <= 1.0 && u4.y <= 1.0)
			return fade4.y > fade4.x ? 1.0 - smoothstep(fade4.x, fade4.y, dist) : 1.0;
	}

	{
		vec2 u5 = vec2(0.5 + (xz.x - rect5.x) / rect5.z, 0.5 + (xz.y - rect5.y) / rect5.w);
		if (rect5.z > 0.0 && u5.x >= 0.0 && u5.y >= 0.0 && u5.x <= 1.0 && u5.y <= 1.0)
			return fade5.y > fade5.x ? 1.0 - smoothstep(fade5.x, fade5.y, dist) : 1.0;
	}

	{
		vec2 u6 = vec2(0.5 + (xz.x - rect6.x) / rect6.z, 0.5 + (xz.y - rect6.y) / rect6.w);
		if (rect6.z > 0.0 && u6.x >= 0.0 && u6.y >= 0.0 && u6.x <= 1.0 && u6.y <= 1.0)
			return fade6.y > fade6.x ? 1.0 - smoothstep(fade6.x, fade6.y, dist) : 1.0;
	}
	return 1.0;
}

void vertex() {
	vec4 w = MODEL_MATRIX * vec4(VERTEX, 1.0);
	vWorld = w.xyz;
}

void fragment() {
	vec3 toEye = camPos - vWorld;
	float dist = length(toEye);
	vec3 V = toEye / dist;
	vec2 xz = vWorld.xz;

	// ripples: large swell, a middle layer going the other way, and fine ones that fade with distance
	vec2 s1 = texture(normA, xz * 0.011 + vec2(time * 0.010, time * 0.006)).xy * 2.0 - 1.0;
	vec2 s2 = texture(normB, xz * 0.037 + vec2(-time * 0.017, time * 0.012)).xy * 2.0 - 1.0;
	vec2 s3 = texture(normA, xz * 0.121 + vec2(time * 0.031, -time * 0.026)).xy * 2.0 - 1.0;
	float fine = 1.0 / (1.0 + dist * 0.006);
	float calm = 1.0 / (1.0 + dist * 0.0006);
	vec2 slope = (s1 * 0.5 + s2 * 0.34) * calm + s3 * 0.2 * fine;
	vec3 N = normalize(vec3(slope.x * 0.42, 1.0, slope.y * 0.42));

	vec3 col;
	float alpha = 1.0;

	if (camPos.y >= level) {
		// ---- from above
		float elev = elevAt(xz);
		float depth = level - elev;
		float seen = seenAt(xz, dist);

		if (under > 0.5) {

			// the sheet laid under the islands: open sea, where there is land that is fading out, so that what shows through it is sea
			if (depth > 0.12 || seen > 0.995) discard;
			depth = 70.0;

		} else {

			if (depth < -0.3) discard;

			// far off, the shoals and the surf of an island go with it
			depth = mix(70.0, depth, seen);
		}

		float shoal = 1.0 - exp(-max(depth, 0.0) * 0.07);
		vec3 body = mix(shallowColor, deepColor, shoal);

		float F = 0.02 + 0.98 * pow(1.0 - max(dot(N, V), 0.0), 5.0);
		F = mix(F, 0.02 + 0.98 * pow(1.0 - max(V.y, 0.0), 5.0), clamp(dist * 0.0004, 0.0, 1.0));
		vec3 R = reflect(-V, N);
		R.y = abs(R.y);
		vec3 refl = texture(sky, R).rgb;

		float sd = max(dot(R, sunDir), 0.0);
		vec3 glitter = vec3(1.0, 0.93, 0.78) * (pow(sd, 500.0) * 7.0 + pow(sd, 36.0) * 0.28) * length(sunColor) * 0.33;
		col = mix(body, refl, F) + glitter;

		// foam: right at the shore, and breakers rolling in across the shallows
		float shore = 1.0 - smoothstep(0.0, 0.9, depth);
		float lap = 0.5 + 0.5 * sin(depth * 1.9 - time * 1.1 + s1.x * 4.0 + s2.y * 2.0);
		float lacy = texture(normB, xz * 0.19 + vec2(time * 0.004, -time * 0.003)).x;
		float band = (1.0 - smoothstep(0.6, 3.4, depth)) * smoothstep(0.55, 0.9, lap * 0.75 + lacy * 0.5);
		float foam = clamp(shore * (0.55 + lacy * 0.6) + band * 0.65, 0.0, 1.0);
		col = mix(col, vec3(0.94, 0.97, 0.99), foam * 0.92);

		alpha = 1.0 - exp(-max(depth, 0.0) * 0.26);
		alpha = mix(alpha, 1.0, F);
		alpha = max(alpha, foam * 0.95);
		alpha *= smoothstep(-0.3, 0.12, depth);
	} else {
		// ---- from below: a window of sky, then only water
		if (under > 0.5) discard;
		vec3 up = -V;
		up.xz += slope * 0.35;
		up = normalize(up);
		float cosi = abs(up.y);
		float sini = sqrt(max(1.0 - cosi * cosi, 0.0));
		float sint = sini * 1.333;
		vec2 horiz = normalize(up.xz + vec2(1e-5));
		vec3 outDir = normalize(vec3(horiz.x * min(sint, 0.999), sqrt(max(1.0 - min(sint * sint, 0.998), 0.0)), horiz.y * min(sint, 0.999)));
		vec3 seen = texture(sky, outDir).rgb * vec3(0.55, 0.85, 1.0);
		float window = 1.0 - smoothstep(0.72, 0.78, sint);
		float ring = smoothstep(0.55, 0.75, sint) * (1.0 - smoothstep(0.75, 0.9, sint));
		col = mix(underColor * 0.9, seen, window) + vec3(0.1, 0.22, 0.3) * ring * 0.5;
		float sd = max(dot(outDir, sunDir), 0.0);
		col += vec3(1.0, 0.95, 0.8) * pow(sd, 260.0) * 3.0 * window;
	}

	float fog = 1.0 - exp(-pow(dist * fogDensity, 2.0));
	col = mix(col, fogColor, clamp(fog, 0.0, 1.0));
	{ vec4 _out = vec4(col, alpha); ALBEDO = pow(max(_out.rgb, vec3(0.0)), vec3(2.2)); ALPHA = _out.a; }
}

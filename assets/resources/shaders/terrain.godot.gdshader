// Made from ace.terrain's WebGL variant by Tools/glsl-to-gdshader.mjs. Edit that one, and run it again.
shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, depth_draw_always;

varying vec3 vWorld;
varying vec3 vNormal;

uniform vec3 camPos;
uniform vec3 sunDir;
uniform vec3 sunColor;
uniform vec3 skyColor;
uniform vec3 groundColor;
uniform vec3 fogColor;
uniform float fogDensity;
uniform float exposure;
uniform vec3 grassTint;
uniform vec4 rect;
uniform vec4 tiles;
uniform vec2 fade;
uniform sampler2D splat : filter_linear_mipmap, repeat_disable;
uniform sampler2D forestMap : filter_linear_mipmap, repeat_disable;
uniform sampler2D grassD : filter_linear_mipmap, repeat_enable;
uniform sampler2D grassN : filter_linear_mipmap, repeat_enable;
uniform sampler2D dirtD : filter_linear_mipmap, repeat_enable;
uniform sampler2D dirtN : filter_linear_mipmap, repeat_enable;
uniform sampler2D rockD : filter_linear_mipmap, repeat_enable;
uniform sampler2D rockN : filter_linear_mipmap, repeat_enable;
uniform sampler2D sandD : filter_linear_mipmap, repeat_enable;
uniform sampler2D sandN : filter_linear_mipmap, repeat_enable;
uniform sampler2D snowD : filter_linear_mipmap, repeat_enable;
uniform sampler2D snowN : filter_linear_mipmap, repeat_enable;

vec3 lin(vec3 c) { return pow(c, vec3(2.2)); }

// Near the viewer the layer tiles finely. Further away it fades to its own average colour, modulated by a
// very large tile so the landscape keeps a believable variation instead of a visible repeat.
vec3 sampleLayer(sampler2D t, vec2 p, float tile, float far, float f) {
	vec3 near = lin(texture(t, p / tile).rgb);
	vec3 mean = lin(texture(t, p / far, 9.0).rgb);
	vec3 macro = lin(texture(t, p / far).rgb) / max(mean, vec3(0.02));
	macro = clamp(macro, vec3(0.55), vec3(1.7));
	vec3 mid = clamp(lin(texture(t, p / (tile * 4.3)).rgb) / max(mean, vec3(0.02)), vec3(0.6), vec3(1.6));
	return mix(near, mean, f) * mix(vec3(1.0), macro, 0.4) * mix(vec3(1.0), sqrt(mid), 0.55 * (1.0 - f));
}

void vertex() {
	vec4 w = MODEL_MATRIX * vec4(VERTEX, 1.0);
	vWorld = w.xyz;
	vNormal = normalize(mat3(MODEL_MATRIX) * NORMAL);
}

void fragment() {
	vec3 N = normalize(vNormal);
	vec3 toCam = camPos - vWorld;
	float dist = length(toCam);
	vec2 p = vWorld.xz;

	vec2 suv = vec2(0.5 + (vWorld.x - rect.x) / rect.z, 0.5 + (vWorld.z - rect.y) / rect.w);
	vec4 sp = texture(splat, suv);

	// steep ground is rock whatever the splat map says
	float steep = smoothstep(0.24, 0.46, 1.0 - N.y);
	float wRock = clamp(max(sp.r, steep), 0.0, 1.0);
	float wSnow = sp.b;      // (what the splat map says, whatever the slope: steep faces between ledges are not bare)
	float wSand = sp.g * (1.0 - steep);
	wRock *= 1.0 - wSnow;
	float wDirt = sp.a * (1.0 - steep);
	float wGrass = max(1.0 - wRock - wSnow - wSand - wDirt, 0.0);
	float total = wRock + wSnow + wSand + wDirt + wGrass;
	wRock /= total; wSnow /= total; wSand /= total; wDirt /= total; wGrass /= total;

	float f = smoothstep(tiles.w * 0.25, tiles.w * 1.1, dist);
	float tn = tiles.x, tf = tiles.y;

	vec3 albedo = vec3(0.0);
	vec2 nm = vec2(0.0);
	vec3 nr = vec3(0.0);
	float detail = 1.0 - smoothstep(40.0, 260.0, dist);

	if (wGrass > 0.003) {
		albedo += wGrass * sampleLayer(grassD, p, tn, tf, f) * grassTint;
		if (detail > 0.0) nm += wGrass * (texture(grassN, p / tn).xy * 2.0 - 1.0);
	}
	if (wDirt > 0.003) {
		albedo += wDirt * sampleLayer(dirtD, p, tn, tf, f);
		if (detail > 0.0) nm += wDirt * (texture(dirtN, p / tn).xy * 2.0 - 1.0);
	}
	if (wSand > 0.003) {
		albedo += wSand * sampleLayer(sandD, p, tn * 1.2, tf, f);
		if (detail > 0.0) nm += wSand * (texture(sandN, p / (tn * 1.2)).xy * 2.0 - 1.0);
	}
	if (wSnow > 0.003) {
		albedo += wSnow * sampleLayer(snowD, p, tn * 1.5, tf, f);
		if (detail > 0.0) nm += wSnow * (texture(snowN, p / (tn * 1.5)).xy * 2.0 - 1.0);
	}
	if (wRock > 0.003) {
		vec3 bw = pow(abs(N), vec3(4.0));
		bw /= (bw.x + bw.y + bw.z);
		float rt = tiles.z;
		vec3 r = bw.y * sampleLayer(rockD, p, rt, rt * 27.3, f)
			+ bw.x * sampleLayer(rockD, vWorld.zy, rt, rt * 27.3, f)
			+ bw.z * sampleLayer(rockD, vWorld.xy, rt, rt * 27.3, f);
		float rl = dot(r, vec3(0.3, 0.59, 0.11));
		r = mix(r, vec3(rl), 0.4) * vec3(0.88, 0.9, 0.97);
		albedo += wRock * r;
		// the relief of the rock is projected from all three ways, as its colour is, so that a cliff is rough as well as flat ground
		if (detail > 0.0) {
			vec2 ny = texture(rockN, p / rt).xy * 2.0 - 1.0;
			vec2 nx = texture(rockN, vWorld.zy / rt).xy * 2.0 - 1.0;
			vec2 nz = texture(rockN, vWorld.xy / rt).xy * 2.0 - 1.0;
			nr += wRock * (bw.y * vec3(ny.x, 0.0, ny.y) + bw.x * vec3(0.0, nx.y, nx.x) + bw.z * vec3(nz.x, nz.y, 0.0));
		}
		albedo *= mix(1.0, 0.82, wRock * steep);
	}

	// woodland: darker, greener ground under the trees, which is also what shows from far above
	float woods = texture(forestMap, suv).r;
	albedo *= mix(vec3(1.0), vec3(0.5, 0.66, 0.42), woods * 0.9);

	vec3 n = normalize(N + vec3(nm.x, 0.0, nm.y) * 0.9 * detail + nr * 1.25 * detail);

	float ndl = max(dot(n, sunDir), 0.0);
	vec3 hemi = mix(groundColor, skyColor, n.y * 0.5 + 0.5);
	vec3 col = albedo * (sunColor * ndl + hemi * 1.45) * exposure;

	// PBR materials apply fog after the gamma curve, so the haze is mixed in display space here as well
	float fog = 1.0 - exp(-pow(dist * fogDensity, 2.0));
	col = pow(col, vec3(1.0 / 2.2));
	col = mix(col, fogColor, clamp(fog, 0.0, 1.0));

	// far enough away the ground is less and less there, and then not there at all
	float seen = fade.y > fade.x ? 1.0 - smoothstep(fade.x, fade.y, dist) : 1.0;

	if (seen <= 0.004) discard;

	{ vec4 _out = vec4(col, seen); ALBEDO = pow(max(_out.rgb, vec3(0.0)), vec3(2.2)); ALPHA = _out.a; }
}

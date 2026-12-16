// A hand-written Godot variant of ace.puff (the generator does not convert instanced billboards).
// One quad drawn once for each puff: the instance's place is the puff's middle, its scale the puff's size,
// and its custom data's first value the puff's seed. Where the browser's variant takes them from
// instance attributes, this takes them from the instance.
shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, depth_draw_never;

uniform vec3 drift;
uniform float spin;
uniform vec2 spinAt;
uniform vec4 clearAt[16];
uniform float base;
uniform float tall;
uniform vec3 sunDir;
uniform vec3 sunColor;
uniform vec3 fogColor;
uniform float fogDensity;
uniform float time;
uniform float opacity;
uniform vec3 litColor;
uniform vec3 shadeColor;
uniform sampler2D cloudMap : filter_linear_mipmap, repeat_enable;

varying vec2 vP;
varying float vSeed;
varying float vHeight;
varying float vDist;
varying float vSize;
varying float vFade;
varying vec3 vSun;

void vertex() {
	vec3 right = INV_VIEW_MATRIX[0].xyz;
	vec3 up = INV_VIEW_MATRIX[1].xyz;
	vec3 toward = INV_VIEW_MATRIX[2].xyz;
	vec3 eye = INV_VIEW_MATRIX[3].xyz;

	float size = length(MODEL_MATRIX[0].xyz);
	vec3 centre = MODEL_MATRIX[3].xyz + drift;
	float cs = cos(spin);
	float sn = sin(spin);
	vec2 rel = centre.xz - spinAt;
	centre.xz = vec2(rel.x * cs - rel.y * sn, rel.x * sn + rel.y * cs) + spinAt;

	// a puff gives way to what is to be kept clear of cloud: it is gone where it would cut into it
	float fade = 1.0;
	for (int i = 0; i < 16; i++) {
		vec4 s = clearAt[i];
		if (s.w > 0.0) fade = min(fade, smoothstep(0.0, size * 0.9 + 30.0, distance(centre, s.xyz) - s.w - size * 0.75));
	}
	vFade = fade;

	vec3 corner = centre + (right * VERTEX.x + up * VERTEX.y) * size;
	vP = VERTEX.xy;
	vSeed = INSTANCE_CUSTOM.x;
	vHeight = clamp((centre.y - base) / tall, 0.0, 1.0);
	vDist = length(centre - eye);
	vSize = size;
	vSun = vec3(dot(sunDir, right), dot(sunDir, up), dot(sunDir, toward));

	// the corner is in the world: put it back in the model's frame, which the engine takes forward from here
	VERTEX = (inverse(MODEL_MATRIX) * vec4(corner, 1.0)).xyz;
}

void fragment() {
	float r2 = dot(vP, vP);
	if (r2 >= 1.0) discard;

	vec2 nuv = vP * 0.45 + vec2(vSeed * 7.13, vSeed * 3.71) + vec2(time * 0.0016, 0.0);
	float n = texture(cloudMap, nuv).r * 0.5 + texture(cloudMap, nuv * 2.9 + 0.31).r * 0.32 + texture(cloudMap, nuv * 7.3 + 0.7).r * 0.18;

	float body = 1.0 - r2;
	float dens = body * 1.15 - (1.0 - n) * 0.95;
	if (dens <= 0.0) discard;
	float alpha = smoothstep(0.0, 0.3, dens);

	vec3 nrm = normalize(vec3(vP + (n - 0.5) * 0.7, sqrt(max(1.0 - r2, 0.02))));
	float facing = dot(nrm, normalize(vSun)) * 0.5 + 0.5;
	float core = clamp(dens * 1.4, 0.0, 1.0);
	float lit = clamp(facing * 1.3 - core * 0.28 + vHeight * 0.45 - 0.1, 0.0, 1.0);
	vec3 col = mix(shadeColor, litColor, lit);
	col *= 0.6 + 0.4 * clamp(length(sunColor) * 0.33, 0.0, 1.5);

	float nearFade = smoothstep(vSize * 0.12, vSize * 0.9, vDist);
	float farFade = 1.0 - smoothstep(6500.0, 9500.0, vDist);
	alpha *= nearFade * farFade * opacity * vFade;
	if (alpha < 0.004) discard;

	float fog = 1.0 - exp(-pow(vDist * fogDensity, 2.0));
	col = mix(col, fogColor, clamp(fog, 0.0, 1.0));

	ALBEDO = pow(max(col, vec3(0.0)), vec3(2.2));
	ALPHA = alpha;
}

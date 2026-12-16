precision highp float;
varying vec2 vP;
varying float vSeed;
varying float vHeight;
varying float vDist;
varying float vSize;
varying float vFade;
uniform vec3 camPos;
uniform vec3 sunView;
uniform vec3 sunColor;
uniform vec3 fogColor;
uniform float fogDensity;
uniform float time;
uniform float opacity;
uniform vec3 litColor;
uniform vec3 shadeColor;
uniform sampler2D cloudMap;

void main(void) {
	float r2 = dot(vP, vP);
	if (r2 >= 1.0) discard;

	vec2 nuv = vP * 0.45 + vec2(vSeed * 7.13, vSeed * 3.71) + vec2(time * 0.0016, 0.0);
	float n = texture2D(cloudMap, nuv).r * 0.5 + texture2D(cloudMap, nuv * 2.9 + 0.31).r * 0.32 + texture2D(cloudMap, nuv * 7.3 + 0.7).r * 0.18;

	float body = 1.0 - r2;                          // thick in the middle, nothing at the rim
	float dens = body * 1.15 - (1.0 - n) * 0.95;     // the noise eats the rim away, so it is not a circle
	if (dens <= 0.0) discard;
	float alpha = smoothstep(0.0, 0.3, dens);

	// shaded as a sphere with a rough skin, lit from the sun's side
	vec3 nrm = normalize(vec3(vP + (n - 0.5) * 0.7, sqrt(max(1.0 - r2, 0.02))));
	float facing = dot(nrm, normalize(sunView)) * 0.5 + 0.5;
	float core = clamp(dens * 1.4, 0.0, 1.0);
	float lit = clamp(facing * 1.3 - core * 0.28 + vHeight * 0.45 - 0.1, 0.0, 1.0);
	vec3 col = mix(shadeColor, litColor, lit);
	col *= 0.6 + 0.4 * clamp(length(sunColor) * 0.33, 0.0, 1.5);

	// near: a puff the viewer is in or near gives way; far: it thins into the haze
	float nearFade = smoothstep(vSize * 0.12, vSize * 0.9, vDist);
	float farFade = 1.0 - smoothstep(6500.0, 9500.0, vDist);
	alpha *= nearFade * farFade * opacity * vFade;
	if (alpha < 0.004) discard;

	float fog = 1.0 - exp(-pow(vDist * fogDensity, 2.0));
	col = mix(col, fogColor, clamp(fog, 0.0, 1.0));
	gl_FragColor = vec4(col, alpha);
}

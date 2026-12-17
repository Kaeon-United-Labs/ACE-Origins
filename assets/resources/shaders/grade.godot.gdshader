// Made from ace.grade's WebGL variant by Tools/glsl-to-gdshader.mjs. Edit that one, and run it again.
shader_type canvas_item;

uniform sampler2D textureSampler : hint_screen_texture, filter_linear, repeat_disable;
uniform vec3 g1;
uniform vec3 g2;
uniform vec3 shadowTint;
uniform vec3 highlightTint;
uniform vec2 texel;

vec3 aces(vec3 x) {
	return clamp((x * (2.51 * x + 0.03)) / (x * (2.43 * x + 0.59) + 0.14), 0.0, 1.0);
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	vec3 c = texture(textureSampler, SCREEN_UV).rgb;

	// a little sharpening, from the four neighbours
	vec3 blur = (texture(textureSampler, SCREEN_UV + vec2(texel.x, 0.0)).rgb + texture(textureSampler, SCREEN_UV - vec2(texel.x, 0.0)).rgb +
		texture(textureSampler, SCREEN_UV + vec2(0.0, texel.y)).rgb + texture(textureSampler, SCREEN_UV - vec2(0.0, texel.y)).rgb) * 0.25;
	c = clamp(c + (c - blur) * g2.z, 0.0, 1.0);

	vec3 lin = pow(c, vec3(2.2)) * g1.x;
	vec3 d = pow(aces(lin), vec3(1.0 / 2.2));

	float l = dot(d, vec3(0.299, 0.587, 0.114));
	d *= mix(shadowTint, highlightTint, smoothstep(0.12, 0.85, l));
	d = mix(vec3(l), d, g1.y);
	d = (d - 0.5) * g1.z + 0.5;

	vec2 q = SCREEN_UV - 0.5;
	d *= 1.0 - dot(q, q) * g2.x * 2.2;
	d += (hash(SCREEN_UV * 1000.0 + fract(g2.y)) - 0.5) * 0.02 * step(0.001, g2.x);

	COLOR = vec4(clamp(d, 0.0, 1.0), 1.0);
}

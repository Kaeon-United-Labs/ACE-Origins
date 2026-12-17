precision highp float;
attribute vec3 position;
attribute vec2 uv;
uniform mat4 world;
uniform mat4 viewProjection;
varying vec3 vWorld;
varying vec2 vUv;
void main(void) {
	vec4 w = world * vec4(position, 1.0);
	vWorld = w.xyz;
	vUv = uv;
	gl_Position = viewProjection * w;
}

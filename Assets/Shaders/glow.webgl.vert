precision highp float;
attribute vec3 position;
attribute vec2 uv;
uniform mat4 world;
uniform mat4 viewProjection;
varying vec2 vUv;
void main(void) {
	vUv = uv * 2.0 - 1.0;
	gl_Position = viewProjection * world * vec4(position, 1.0);
}

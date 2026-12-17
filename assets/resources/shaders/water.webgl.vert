precision highp float;
attribute vec3 position;
uniform mat4 world;
uniform mat4 viewProjection;
varying vec3 vWorld;
void main(void) {
	vec4 w = world * vec4(position, 1.0);
	vWorld = w.xyz;
	gl_Position = viewProjection * w;
}

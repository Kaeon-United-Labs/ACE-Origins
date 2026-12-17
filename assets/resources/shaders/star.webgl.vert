precision highp float;
attribute vec3 position;
uniform mat4 world;
uniform mat4 viewProjection;
varying vec3 vWorld;
varying vec3 vObj;
void main(void) {
	vObj = normalize(position);
	vec4 w = world * vec4(position, 1.0);
	vWorld = w.xyz;
	gl_Position = viewProjection * w;
}

precision highp float;
attribute vec3 position;
attribute vec3 normal;
attribute vec2 uv;
uniform mat4 world;
uniform mat4 viewProjection;
varying vec3 vWorld;
varying vec3 vNormal;
varying float vHeight;
void main(void) {
	vec4 w = world * vec4(position, 1.0);
	vWorld = w.xyz;
	vNormal = normalize(mat3(world) * normal);
	vHeight = uv.x;
	gl_Position = viewProjection * w;
}

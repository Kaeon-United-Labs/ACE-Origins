precision highp float;
attribute vec3 position;
attribute vec4 world0;
attribute vec4 world1;
attribute vec4 world2;
attribute vec4 world3;
uniform mat4 viewProjection;
uniform vec3 camPos;
uniform vec3 camRight;
uniform vec3 camUp;
uniform vec3 drift;
uniform float spin;
uniform vec2 spinAt;
uniform vec4 clearAt[16];
uniform float base;
uniform float tall;
varying vec2 vP;
varying float vSeed;
varying float vHeight;
varying float vDist;
varying float vSize;
varying float vFade;
void main(void) {
	float size = world0.x;
	vec3 centre = world3.xyz + drift;
	float cs = cos(spin), sn = sin(spin);
	vec2 rel = centre.xz - spinAt;
	centre.xz = vec2(rel.x * cs - rel.y * sn, rel.x * sn + rel.y * cs) + spinAt;
	/* a puff gives way to what is to be kept clear of cloud (a rock): it is gone where it would cut into it, and the more so the larger it is */
	float fade = 1.0;
	for(int i = 0; i < 16; i++) {
		vec4 s = clearAt[i];
		if(s.w > 0.0) fade = min(fade, smoothstep(0.0, size * 0.9 + 30.0, distance(centre, s.xyz) - s.w - size * 0.75));
	}
	vFade = fade;
	vec3 corner = centre + (camRight * position.x + camUp * position.y) * size;
	vP = position.xy;
	vSeed = world3.w;
	vHeight = clamp((centre.y - base) / tall, 0.0, 1.0);
	vDist = length(centre - camPos);
	vSize = size;
	gl_Position = viewProjection * vec4(corner, 1.0);
}

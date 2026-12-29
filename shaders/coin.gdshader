shader_type spatial;
// Pennies. With "heap" on, each instance sits on the height map and tilts with the slope.
render_mode world_vertex_coords;
uniform bool heap = false;
uniform sampler2D heights : filter_linear, repeat_disable;
uniform vec2 origin;
uniform vec2 extent;
varying float tone;
varying vec2 face;
varying float top;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float height(vec2 p) { return textureLod(heights, (p - origin) / extent, 0.0).r; }

void vertex() {
	face = UV * 2.0 - 1.0; top = COLOR.r;
	vec3 o = MODEL_MATRIX[3].xyz;
	tone = heap ? hash(o.xz) : float(INSTANCE_ID % 17) / 17.0;
	if (heap) {
		float h = height(o.xz); float e = 0.2;
		vec3 n = normalize(vec3(height(o.xz - vec2(e, 0.0)) - height(o.xz + vec2(e, 0.0)), 2.0 * e, height(o.xz - vec2(0.0, e)) - height(o.xz + vec2(0.0, e))));
		vec3 q = VERTEX - o; vec3 t = normalize(cross(n, vec3(0.0, 0.0, 1.0))); vec3 b = cross(t, n);
		mat3 r = mat3(t, n, b);
		float s = smoothstep(0.004, 0.03, h);
		VERTEX = vec3(o.x, 0.0, o.z) + r * q * s + vec3(0.0, h + o.y * 0.5 * s, 0.0);
		VERTEX.y = max(VERTEX.y, 0.004 * s);
		if (h < 0.004) VERTEX = vec3(o.x, -1.0, o.z);
		NORMAL = normalize(r * NORMAL);
	}
}

void fragment() {
	vec3 c = mix(vec3(0.50, 0.17, 0.07), vec3(0.88, 0.40, 0.18), tone);
	if (tone > 0.93) c = vec3(0.98, 0.58, 0.32);
	if (tone < 0.05) c = vec3(0.24, 0.40, 0.30);
	float r = length(face);
	float rim = smoothstep(0.74, 0.78, r) - smoothstep(0.84, 0.88, r);
	float one = step(abs(face.x), 0.09) * step(abs(face.y), 0.42) + step(abs(face.y - 0.40), 0.07) * step(abs(face.x), 0.24) + step(abs(face.y + 0.28), 0.10) * step(abs(face.x + 0.12), 0.12);
	c *= 1.0 - 0.38 * top * clamp(rim + one, 0.0, 1.0);
	ALBEDO = c; METALLIC = 0.35; ROUGHNESS = 0.34; SPECULAR = 0.65;
	EMISSION = c * 0.10;
}

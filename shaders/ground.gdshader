shader_type spatial;
// The copper mass under the coins.
render_mode world_vertex_coords;
uniform sampler2D heights : filter_linear, repeat_disable;
uniform vec2 origin;
uniform vec2 extent;
float height(vec2 p) { return textureLod(heights, (p - origin) / extent, 0.0).r; }
varying vec3 w;
varying float rim;
void vertex() {
	vec2 p = VERTEX.xz; float h = height(p); float e = 0.2;
	VERTEX.y = h > 0.004 ? h - 0.015 : -0.05;
	// The rim drops to the floor, so a pile against a wall has a front.
	vec2 q = (p - origin) / extent;
	if (min(min(q.x, q.y), min(1.0 - q.x, 1.0 - q.y)) < 0.0005) { VERTEX.y = 0.0; rim = 1.0; } else rim = 0.0;
	NORMAL = normalize(vec3(height(p - vec2(e, 0.0)) - height(p + vec2(e, 0.0)), 2.0 * e, height(p - vec2(0.0, e)) - height(p + vec2(0.0, e))));
	w = VERTEX;
}
// Painted coins, for the front of a pile and for whatever shows between the real ones.
vec4 disc(vec2 p, float r) {
	vec2 c = floor(p); float n = fract(sin(dot(c, vec2(12.9, 78.2))) * 43758.5);
	vec2 d = fract(p) - 0.5 + (vec2(n, fract(n * 7.0)) - 0.5) * 0.3; float l = length(d * vec2(1.0, 1.0 + n * 0.7));
	return vec4(mix(vec3(0.36, 0.12, 0.05), vec3(0.80, 0.35, 0.15), fract(n * 13.0)) * (l > r * 0.72 && l < r * 0.84 ? 0.65 : 1.0), step(l, r));
}
void fragment() {
	bool front = rim > 0.001; vec2 p = (front ? vec2(w.x, w.y) : w.xz) * 7.0;
	vec3 c = vec3(0.24, 0.08, 0.035); vec4 a = disc(p, 0.5); vec4 b = disc(p + vec2(0.5, 0.37), 0.46);
	c = mix(c, a.rgb * 0.7, a.a); c = mix(c, b.rgb, b.a);
	ALBEDO = c * (front ? 0.9 : 0.6); ROUGHNESS = 0.55;
}

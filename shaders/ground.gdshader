shader_type spatial;
// The copper mass under the coins.
render_mode world_vertex_coords;
uniform sampler2D heights : filter_linear, repeat_disable;
uniform vec2 origin;
uniform vec2 extent;
float height(vec2 p) { return textureLod(heights, (p - origin) / extent, 0.0).r; }
varying vec3 w;
void vertex() {
	vec2 p = VERTEX.xz; float h = height(p); float e = 0.2;
	VERTEX.y = h > 0.004 ? h - 0.015 : -0.05;
	NORMAL = normalize(vec3(height(p - vec2(e, 0.0)) - height(p + vec2(e, 0.0)), 2.0 * e, height(p - vec2(0.0, e)) - height(p + vec2(0.0, e))));
	w = VERTEX;
}
void fragment() {
	vec2 c = floor(w.xz * 14.0); float n = fract(sin(dot(c, vec2(12.9, 78.2))) * 43758.5);
	ALBEDO = mix(vec3(0.26, 0.08, 0.035), vec3(0.42, 0.16, 0.07), n); ROUGHNESS = 0.7;
}

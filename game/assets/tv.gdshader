shader_type spatial;
render_mode unshaded;
uniform vec3 tint = vec3(0.6, 0.75, 1.0);
uniform float noise = 0.0;
float h(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
void fragment() {
	vec2 u = UV; float t = floor(TIME * 12.0);
	float n = h(floor(u * vec2(90.0, 70.0)) + t);
	float face = smoothstep(0.17, 0.14, length((u - vec2(0.5, 0.42)) * vec2(1.0, 0.8))) + smoothstep(0.02, 0.0, abs(u.x - 0.5) - 0.24) * step(0.68, u.y);
	vec3 pic = mix(vec3(0.12, 0.2, 0.4), vec3(0.75, 0.6, 0.5), clamp(face, 0.0, 1.0)) + step(0.86, u.y) * vec3(0.5, 0.1, 0.1);
	vec3 c = mix(pic, vec3(n), noise) * (0.8 + 0.2 * sin(u.y * 240.0));
	ALBEDO = c * tint * 1.4 * smoothstep(0.72, 0.6, length((u - 0.5) * vec2(1.0, 1.0)));
}

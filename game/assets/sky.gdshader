shader_type spatial;
render_mode unshaded, cull_front, depth_draw_never, fog_disabled, shadows_disabled;
uniform vec3 top = vec3(0.02, 0.03, 0.07);
uniform vec3 hor = vec3(0.1, 0.1, 0.14);
uniform float stars = 0.0;
uniform float clouds = 0.4;
uniform vec4 moon = vec4(0.3, 0.6, -0.6, 0.0); // xyz dir, w strength
varying vec3 d;
float h(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float n(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { d = VERTEX; }
void fragment() {
	vec3 v = normalize(d); float y = max(v.y, 0.0);
	vec3 c = mix(hor, top, pow(y, 0.45));
	vec2 p = v.xz / (y + 0.25);
	float cl = n(p * 2.0 + TIME * 0.008) * 0.6 + n(p * 5.0) * 0.3 + n(p * 11.0) * 0.1;
	c = mix(c, hor * 1.25, smoothstep(0.5, 0.85, cl) * clouds * smoothstep(0.02, 0.3, y));
	vec2 s = floor(p * 60.0); c += vec3(step(0.9965, h(s))) * stars * smoothstep(0.1, 0.4, y) * h(s + 3.0);
	float m = dot(v, normalize(moon.xyz)); c += (smoothstep(0.9988, 0.9992, m) + pow(max(m, 0.0), 60.0) * 0.12) * moon.w * vec3(0.9, 0.92, 1.0);
	ALBEDO = c;
}

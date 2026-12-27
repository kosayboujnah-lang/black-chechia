shader_type spatial;
render_mode ambient_light_disabled, diffuse_lambert, specular_disabled;
// Moving things: lit by a probe sampled from the baked grid. UV2 = (layer, emission or -weight), CUSTOM0 = tint.
uniform sampler2DArray albedo_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform vec3 probe = vec3(0.3);
uniform float mouth = 0.0;
uniform float brow = 0.0;
uniform float smile = 0.0;
uniform float blink = 0.0;
uniform float glow = 0.0;
uniform float boost = 0.0; // people: brighter fill, soft key from the upper left, thin rim
uniform float sway = 0.0;
varying flat float lay;
varying float emi;
varying vec3 tnt;
varying vec3 wn;
void vertex() {
	lay = UV2.x; tnt = CUSTOM0.rgb; emi = max(UV2.y, 0.0);
	if (UV2.y < -0.5) { // face weights: -1..-2 jaw, -3..-4 brow, -5..-6 lip corners, -7..-8 eyelid
		float k = -UV2.y; float id = floor(k); float w = fract(k);
		if (id == 1.0) VERTEX += vec3(0.0, -0.022, -0.006) * w * mouth;
		else if (id == 3.0) VERTEX.y += 0.012 * w * brow;
		else if (id == 5.0) VERTEX += vec3(0.0, 0.010 * smile - 0.012 * mouth, 0.0) * w;
		else if (id == 7.0) VERTEX.y -= 0.024 * w * blink;
	}
	VERTEX.x += sin(TIME * 1.3 + VERTEX.y * 4.0) * 0.006 * sway;
	wn = (MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz;
}
void fragment() {
	vec3 a = texture(albedo_tex, vec3(UV, lay)).rgb * tnt;
	a *= a * 0.25 + 0.75;
	ALBEDO = a;
	ROUGHNESS = 0.9;
	vec3 n = normalize(wn);
	vec3 l = probe * (0.72 + 0.38 * n.y);
	if (boost > 0.0) {
		float key = clamp(dot(NORMAL, normalize(vec3(-0.45, 0.5, 0.75))), 0.0, 1.0);
		float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
		vec3 lit = max(probe, vec3(0.055, 0.052, 0.06));
		l = lit * (0.42 + 0.95 * key + 0.15 * n.y) * (1.0 + boost);
		EMISSION = a * l + lit * rim * 0.22 + a * emi * 2.0 + a * glow;
	} else EMISSION = a * l + a * emi * 2.0 + a * glow;
}

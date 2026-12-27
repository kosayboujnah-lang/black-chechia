shader_type spatial;
render_mode ambient_light_disabled, diffuse_lambert, specular_disabled;
// People. UV2.x: >=0 cloth/skin layer (triplanar from the rest pose in CUSTOM1, weights in UV), -1 painted head, -2 eyelid, -3 eyeball. UV2.y: face weight. CUSTOM0: tint
//CUSTOM (human.gd turns this line into a define for the player's own body)
uniform sampler2DArray albedo_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D skin_tex : source_color, filter_linear_mipmap, repeat_disable;
uniform vec3 probe = vec3(0.3);
uniform float mouth = 0.0;
uniform float brow = 0.0;
uniform float smile = 0.0;
uniform float blink = 0.0;
uniform float glow = 0.0;
uniform int cut = 0; // clothes pattern: 1 stripes, 2 flower, 3 jebba neckline, 4 waistcoat braid, 5 cloak braid, 6 shirt buttons, 7 dress embroidery
uniform vec3 trim = vec3(1.0);
#ifdef CUSTOM
uniform sampler2D mask_tex : filter_linear_mipmap, repeat_disable; // brow, moustache, beard, hair; skin_tex.a = strands
uniform vec3 tone = vec3(1.0);
uniform vec3 hairc = vec3(0.12, 0.08, 0.06);
uniform float hair_amt = 1.0;
uniform float stache_amt = 0.0;
uniform float beard_amt = 0.0;
uniform vec3 pal[5]; // top, trousers, skin, trim, shoes
varying flat float slot;
#endif
varying flat float lay;
varying vec3 tnt;
varying vec3 rp;
varying vec3 wn;
void vertex() {
	lay = UV2.x; tnt = CUSTOM0.rgb; rp = CUSTOM1.xyz;
#ifdef CUSTOM
	slot = UV2.y;
	if (lay < -0.5 && lay > -1.5) VERTEX += NORMAL * (CUSTOM1.x * hair_amt + CUSTOM1.y * smoothstep(0.4, 1.0, stache_amt) + CUSTOM1.z * smoothstep(0.4, 1.0, beard_amt));
#endif
	if (UV2.y < -0.5) { // -1..-2 jaw, -3..-4 brow, -5..-6 lip corners, -7..-8 upper lid
		float k = -UV2.y; float id = floor(k); float w = fract(k);
		if (id == 1.0) VERTEX += vec3(-VERTEX.x * 0.10, -0.0125, -0.0035) * w * mouth;
		else if (id == 3.0) VERTEX.y += 0.0055 * w * brow;
		else if (id == 5.0) VERTEX += vec3(sign(VERTEX.x) * 0.003 * smile, 0.0045 * smile - 0.004 * mouth, -0.001 * smile) * w;
		else if (id == 7.0) {
			vec3 c = vec3(sign(VERTEX.x) * 0.0315, 0.0125, 0.0685); vec3 v = VERTEX - c; float a = w * blink * 0.86 * clamp(1.0 - abs(v.x) / 0.0150, 0.0, 1.0); float s = sin(a); float co = cos(a);
			VERTEX = c + vec3(v.x, v.y * co - v.z * s, v.y * s + v.z * co);
		}
	}
	wn = (MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz;
}
// px = size of a pixel on the cloth, measured outside any branch
#define band(DD, WW) bnd(DD, WW, px)
float bnd(float d, float w, float f) { return 1.0 - smoothstep(w - f, w + f, abs(d)); }
float ramp(float y, float y0, float a, float y1, float b) { return mix(a, b, clamp((y - y0) / (y1 - y0), 0.0, 1.0)); }
vec3 dress(vec3 a, float px) {
	float x = abs(rp.x); float y = rp.y; float z = rp.z; bool cloth = abs(lay - 11.0) < 0.5; bool felt = abs(lay - 20.0) < 0.5; vec3 t = trim * (0.8 + 0.2 * sin(y * 900.0) * sin(rp.x * 900.0));
	if (cut == 1 && cloth && y > 0.83) { float c = x > 0.19 ? 1.37 - dot(vec2(x - 0.165, y - 1.36), vec2(0.581, -0.814)) : y; float s = fract(c / 0.062); return mix(a, trim * a.g * 2.6 + trim * 0.35, (1.0 - smoothstep(-px, px, (abs(s - 0.5) - 0.17) * 0.062))); }
	if (cut == 2 && cloth && z > 0.0) { vec2 q = vec2(rp.x, y - 1.24); float an = atan(q.y, q.x); float r = length(q); a = mix(a, trim, band(r, 0.030 + 0.012 * cos(an * 6.0))); return mix(a, vec3(0.75, 0.35, 0.15), band(r, 0.012)); }
	if (cut == 3 && cloth && z > 0.0 && y > 1.0) { float w = y > 1.06 ? ramp(y, 1.06, 0.034, 1.36, 0.048) : ramp(y, 1.0, 0.0, 1.06, 0.034); a = mix(a, t, max(band(x, w) * step(y, 1.40), band(length(vec2(x, y - 1.47)) - 0.105, 0.016))); return mix(a, a * 0.45, band(x, 0.0022) * step(1.06, y)); }
	if (cut == 4 && felt) { float w = y < 1.0 ? ramp(y, 0.86, 0.055, 1.0, 0.034) : ramp(y, 1.0, 0.034, 1.4, 0.072); float k = z > 0.0 ? band(x - w - 0.013, 0.0035) + band(x - w - 0.024, 0.0018) : 0.0; k += band(y - 0.880, 0.003); return mix(a, t, clamp(k, 0.0, 1.0)); }
	if (cut == 5 && felt && z > 0.02 && y < 1.43) { float w = y < 0.9 ? ramp(y, 0.15, 0.105, 0.9, 0.062) : (y < 1.25 ? ramp(y, 0.9, 0.062, 1.25, 0.046) : ramp(y, 1.25, 0.046, 1.4, 0.055)); return mix(a, t, clamp(band(x - w - 0.020, 0.0045) + band(x - w - 0.034, 0.002), 0.0, 1.0)); }
	if (cut == 6 && cloth && z > 0.0 && y > 0.80 && y < 1.44 && x < 0.05) { a *= 1.0 - 0.45 * band(x - 0.016, 0.0014); return mix(a, vec3(0.62, 0.58, 0.50), band(length(vec2(rp.x, (fract(y / 0.09) - 0.5) * 0.09)), 0.0058)); }
	if (cut == 7 && cloth && y < 1.35) { float k = band(y - 0.150, 0.004) + band(y - 0.185, 0.0025) + band(y - 0.167, 0.006) * step(0.0, sin(atan(rp.x, z) * 60.0)); if (y > 0.9) k = band(y - 1.03, 0.009) * step(x, 0.24); return mix(a, t, clamp(k, 0.0, 1.0) * 0.85); }
	return a;
}
void fragment() {
	vec3 a;
	if (lay > -0.5) {
		vec3 q = rp * 2.2; vec3 w = vec3(UV.x, UV.y, 1.0 - UV.x - UV.y);
		a = (texture(albedo_tex, vec3(q.zy, lay)).rgb * w.x + texture(albedo_tex, vec3(q.xz, lay)).rgb * w.y + texture(albedo_tex, vec3(q.xy, lay)).rgb * w.z) * tnt;
#ifdef CUSTOM
		a *= pal[int(slot + 0.5)];
		if (slot < 0.5 || slot > 2.5)
#endif
		a = dress(a, length(fwidth(rp)) * 0.7 + 1e-5);
	} else if (lay > -1.5) {
		vec4 t = texture(skin_tex, UV); a = t.rgb;
#ifdef CUSTOM
		vec4 m = texture(mask_tex, UV); vec3 hc = hairc * (0.35 + 1.2 * t.a); a *= tone;
		a = mix(a, hc, m.r * 0.92); a = mix(a, hc, m.a * clamp(0.42 + hair_amt * 1.4, 0.0, 1.0));
		a = mix(a, hc, m.b * beard_amt * 0.95); a = mix(a, hc, m.g * stache_amt * 0.95);
#endif
	} else {
		a = tnt;
#ifdef CUSTOM
		if (lay > -2.5) a *= tone;
#endif
	}
	a = pow(a, vec3(1.4)); // the renderer lights in display space: deepen the tones
	ALBEDO = a; ROUGHNESS = 0.9;
	vec3 n = normalize(wn); vec3 vn = normalize(NORMAL);
	vec3 L = normalize(vec3(-0.45, 0.5, 0.75));
	float d = dot(vn, L); float skin = lay < -0.5 ? 1.0 : 0.0;
	vec3 key = mix(vec3(clamp(d, 0.0, 1.0)), clamp((vec3(d) + vec3(0.32, 0.16, 0.12)) / vec3(1.32, 1.16, 1.12), 0.0, 1.0), skin); // soft red wrap on skin
	float fr = pow(1.0 - clamp(dot(vn, VIEW), 0.0, 1.0), 3.0);
	vec3 lit = max(probe, skin > 0.5 ? vec3(0.23, 0.215, 0.22) : vec3(0.075, 0.072, 0.08)); // faces stay readable in the dark
	vec3 l = lit * (vec3(0.40) + 1.0 * key + 0.16 * n.y) * 1.15;
	vec3 e = a * l + lit * fr * (skin > 0.5 ? 0.06 : 0.12) * (a + 0.15) + a * glow;
	float sp = clamp(dot(normalize(L + VIEW), vn), 0.0, 1.0);
	if (lay < -2.5) e += lit * (smoothstep(0.988, 0.994, sp) * 2.2 + pow(sp, 20.0) * 0.12);
	else if (skin > 0.5) e += lit * pow(sp, 14.0) * 0.045;
	EMISSION = e;
}

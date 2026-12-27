shader_type spatial;
render_mode ambient_light_disabled, diffuse_lambert, specular_schlick_ggx;
// Static world: vertex COLOR = baked light (rgb lamps, a sky), CUSTOM0 = tint, UV2 = (layer, emission).
uniform sampler2DArray albedo_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2DArray normal_tex : filter_linear_mipmap, repeat_enable;
uniform float lamp_gain = 1.0;
global uniform vec3 amb_color;
global uniform float normal_on;
global uniform float wet;
varying flat float lay;
varying float emi;
varying vec3 tnt;
void vertex() { lay = UV2.x; emi = UV2.y; tnt = CUSTOM0.rgb; }
void fragment() {
	vec3 a = texture(albedo_tex, vec3(UV, lay)).rgb * tnt;
	a *= a * 0.25 + 0.75;
	if (normal_on > 0.5) NORMAL_MAP = texture(normal_tex, vec3(UV, lay)).rgb;
	ALBEDO = a;
	vec3 lamps = COLOR.rgb * COLOR.rgb * 4.0;
	float up = lay > 2.5 && lay < 3.5 ? wet : 0.0;
	ROUGHNESS = mix(0.85, 0.32, up);
	SPECULAR = mix(0.15, 0.5, up);
	EMISSION = a * (lamps * lamp_gain + amb_color * COLOR.a) + a * emi * 2.0 * min(lamp_gain, 1.0);
}

// Page curl: the page is rolled around a cylinder whose fold line sweeps from the
// outer edge (right) to the spine (left). The part past the fold wraps over on top,
// showing the back of the paper. progress 0 = flat, 1 = fully turned away.
// Knobs (set from page_turner.gd / F3): radius, angle_deg, shade, shadow_width.
shader_type canvas_item;

uniform float progress : hint_range(0.0, 1.0) = 0.0;
uniform float radius = 0.12;        // curl size, in page heights
uniform float angle_deg = 14.0;     // tilt: >0 lifts the bottom-right corner first
uniform float shade = 1.0;          // 0 = no shading, 1 = full
uniform float shadow_width = 0.08;  // soft shadow on the page underneath
uniform float aspect = 0.75;        // page width / height (set by script)
uniform vec4 back_color : source_color = vec4(0.918, 0.843, 0.694, 1.0);


vec2 to_uv(vec2 q) {
	return vec2(q.x / aspect, q.y);
}

float inside(vec2 uv) {
	return step(0.0, uv.x) * step(uv.x, 1.0) * step(0.0, uv.y) * step(uv.y, 1.0);
}

// The page's front at point q (aspect space); alpha 0 when q is off the page.
#define PAGE(q) (texture(TEXTURE, to_uv(q)) * inside(to_uv(q)))

// Back of the paper, with a faint show-through of the front.
vec4 back_of(vec4 c, float light) {
	if (c.a <= 0.0) {
		return vec4(0.0);
	}
	return vec4(mix(back_color.rgb, c.rgb, 0.07) * light, 1.0);
}

void fragment() {
	vec2 P = vec2(UV.x * aspect, UV.y);
	float a = radians(angle_deg);
	vec2 d = normalize(vec2(cos(a), sin(a)));
	float s = dot(P, d);
	float c0 = 0.0;
	float c1 = dot(vec2(aspect, 0.0), d);
	float c2 = dot(vec2(0.0, 1.0), d);
	float c3 = dot(vec2(aspect, 1.0), d);
	float smin = min(min(c0, c1), min(c2, c3));
	float smax = max(max(c0, c1), max(c2, c3));
	float r = max(radius, 0.001);
	float p = mix(smax, smin - r, progress);
	vec4 col = vec4(0.0);

	if (s < p) {
		// Flat part. The wrapped-over back may lie on top of it.
		float u = 2.0 * p + PI * r - s;
		float away = (p - s) / (PI * r + 0.0001);
		vec4 top = back_of(PAGE(P + d * (u - s)), 1.0 - shade * 0.18 * exp(-away * 3.0));
		if (top.a > 0.0) {
			col = top;
		} else {
			col = PAGE(P);
			// shadow of the curl falling onto the flat page
			col.rgb *= 1.0 - shade * 0.25 * (1.0 - smoothstep(0.0, r * 1.5, p - s)) * step(0.001, progress);
		}
	} else if (s < p + r) {
		// On the cylinder: back half on top, front half underneath.
		float th = asin(clamp((s - p) / r, 0.0, 1.0));
		float edge = th / (PI * 0.5);
		vec4 top = back_of(PAGE(P + d * (p + r * (PI - th) - s)), 1.0 - shade * (0.10 + 0.40 * edge * edge));
		if (top.a > 0.0) {
			col = top;
		} else {
			vec4 fr = PAGE(P + d * (p + r * th - s));
			if (fr.a > 0.0) {
				col = vec4(fr.rgb * (1.0 - shade * 0.55 * pow(edge, 1.5)), fr.a);
			}
		}
	} else if (progress > 0.001 && progress < 0.999) {
		// Past the curl: the next page shows through; drop a soft shadow on it.
		float k = 1.0 - smoothstep(0.0, shadow_width, s - (p + r));
		col = vec4(0.0, 0.0, 0.0, shade * 0.35 * k);
	}
	COLOR = col;
}

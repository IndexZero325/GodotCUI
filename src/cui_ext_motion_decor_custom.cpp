#include "cui_ext.h"

#include <cstring>
#include <string>

namespace godot {
namespace cui_ext {

namespace {

const char *kCat = "动效、装饰与画布";

cui_color col_arg(const Array &a, int i, const char *def_str) {
	return acolor(arg(a, i, String(def_str)), cui_color{ 128, 128, 128, 255 });
}

cui_font font_opt(const Dictionary &d, cui_font def) {
	if (!cui_detail::has_key(d, "font")) return def;
	return (cui_font)cui_detail::parse_font_role(cui_detail::get_val(d, "font"), def);
}

cui_text_fx_opts make_text_fx_opts(const Dictionary &d) {
	cui_text_fx_opts o;
	std::memset(&o, 0, sizeof o);
	o.font = font_opt(d, CUI_FONT_BODY);
	EXT_F(d, &o, size);
	EXT_C(d, &o, color);
	EXT_Z(d, &o, width);
	EXT_B(d, &o, nowrap);
	EXT_F(d, &o, speed);
	EXT_F(d, &o, delay);
	EXT_B(d, &o, caret);
	return o;
}

cui_texture texture_from_variant(CuiView::Impl *im, const Variant &src, const Dictionary &opts) {
	if (src.get_type() == Variant::INT || src.get_type() == Variant::FLOAT) {
		return (cui_texture)(uintptr_t)(int64_t)src;
	}
	if (src.get_type() == Variant::NIL) return 0;
	CuiView::Impl::ImageEntry *entry = nullptr;
	if (!im->ensure_image_entry(src, opts, entry) || !entry) return 0;
	return entry->tex;
}

const char *icon_arg(CuiView::Impl *im, const Array &a, int i, const char *def_name) {
	String s = sarg(a, i, String(def_name));
	if (s.is_empty()) s = String(def_name);
	const char *p = cui_detail::icon_cstr(s, im->strings);
	return p ? p : cstr(im, a, i, def_name);
}

void build_motion_decor_custom(RegList &out) {
	out.emplace_back("draw_rect", kCat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready_canvas(im)) return Variant();
		cui_rect r = arect(arg(a, 0, Variant()), cui_rect{ 0, 0, 100, 40 });
		cui_corners rad = acorners(arg(a, 1, 0.0f), cui_corners{ 0, 0, 0, 0 });
		cui_color fill = col_arg(a, 2, "accent");
		cui_draw_rect(im->ui, r, rad, fill);
		return true;
	});

	out.emplace_back("draw_rect_border", kCat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready_canvas(im)) return Variant();
		cui_rect r = arect(arg(a, 0, Variant()), cui_rect{ 0, 0, 100, 40 });
		cui_corners rad = acorners(arg(a, 1, 0.0f), cui_corners{ 0, 0, 0, 0 });
		cui_color fill = col_arg(a, 2, "surface");
		cui_color border = col_arg(a, 3, "accent");
		float bw = farg(a, 4, 1.0f);
		cui_draw_rect_border(im->ui, r, rad, fill, border, bw);
		return true;
	});

	out.emplace_back("draw_rect_gradient", kCat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready_canvas(im)) return Variant();
		cui_rect r = arect(arg(a, 0, Variant()), cui_rect{ 0, 0, 100, 40 });
		cui_corners rad = acorners(arg(a, 1, 0.0f), cui_corners{ 0, 0, 0, 0 });
		cui_color top = col_arg(a, 2, "accent");
		cui_color bottom = col_arg(a, 3, "accent_strong");
		cui_draw_rect_gradient(im->ui, r, rad, top, bottom);
		return true;
	});

	out.emplace_back("draw_shadow", kCat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready_canvas(im)) return Variant();
		cui_rect r = arect(arg(a, 0, Variant()), cui_rect{ 0, 0, 100, 40 });
		cui_corners rad = acorners(arg(a, 1, 0.0f), cui_corners{ 0, 0, 0, 0 });
		float blur = farg(a, 2, 12.0f);
		float spread = farg(a, 3, 0.0f);
		cui_vec2 off = avec2(arg(a, 4, Variant()), cui_vec2{ 0, 4 });
		cui_color color = acolor(arg(a, 5, Variant()), cui_color{ 0, 0, 0, 64 });
		cui_draw_shadow(im->ui, r, rad, blur, spread, off, color);
		return true;
	});

	out.emplace_back("draw_circle", kCat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready_canvas(im)) return Variant();
		cui_vec2 center = avec2(arg(a, 0, Variant()), cui_vec2{ 0, 0 });
		float radius = farg(a, 1, 20.0f);
		cui_color color = col_arg(a, 2, "accent");
		cui_draw_circle(im->ui, center, radius, color);
		return true;
	});

	out.emplace_back("draw_arc", kCat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready_canvas(im)) return Variant();
		cui_vec2 center = avec2(arg(a, 0, Variant()), cui_vec2{ 0, 0 });
		float radius = farg(a, 1, 30.0f);
		float a0 = farg(a, 2, 0.0f);
		float a1 = farg(a, 3, 6.2831853f);
		float thickness = farg(a, 4, 4.0f);
		cui_color color = col_arg(a, 5, "accent");
		cui_draw_arc(im->ui, center, radius, a0, a1, thickness, color);
		return true;
	});

	out.emplace_back("draw_line", kCat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready_canvas(im)) return Variant();
		cui_vec2 p0 = avec2(arg(a, 0, Variant()), cui_vec2{ 0, 0 });
		cui_vec2 p1 = avec2(arg(a, 1, Variant()), cui_vec2{ 100, 100 });
		float thickness = farg(a, 2, 1.5f);
		cui_color color = col_arg(a, 3, "accent");
		cui_draw_line(im->ui, p0, p1, thickness, color);
		return true;
	});

	out.emplace_back("draw_polyline", kCat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready_canvas(im)) return Variant();
		int n = 0;
		const cui_vec2 *pts = arr_vec2(im, arg(a, 0, Array()), &n);
		float thickness = farg(a, 1, 2.0f);
		cui_color color = col_arg(a, 2, "accent");
		bool closed = barg(a, 3, false);
		cui_draw_polyline(im->ui, pts, n, thickness, color, closed);
		return true;
	});

	out.emplace_back("draw_polygon", kCat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready_canvas(im)) return Variant();
		int n = 0;
		const cui_vec2 *pts = arr_vec2(im, arg(a, 0, Array()), &n);
		cui_color color = col_arg(a, 1, "accent");
		cui_draw_polygon(im->ui, pts, n, color);
		return true;
	});

	out.emplace_back("draw_text", kCat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready_canvas(im)) return Variant();
		cui_font font = (cui_font)cui_detail::parse_font_role(arg(a, 0, 0), CUI_FONT_BODY);
		float size = farg(a, 1, 14.0f);
		cui_vec2 pos = avec2(arg(a, 2, Variant()), cui_vec2{ 0, 0 });
		cui_color color = col_arg(a, 3, "foreground");
		const char *text = cstr(im, a, 4, "");
		int len = iarg(a, 5, -1);
		int slen = text ? (int)std::strlen(text) : 0;
		if (len < 0 || len > slen) len = slen;
		cui_draw_text(im->ui, font, size, pos, color, text, len);
		return true;
	});

	out.emplace_back("draw_icon", kCat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready_canvas(im)) return Variant();
		const char *icon = icon_arg(im, a, 0, "star");
		cui_rect r = arect(arg(a, 1, Variant()), cui_rect{ 0, 0, 32, 32 });
		float size = farg(a, 2, 20.0f);
		cui_color color = col_arg(a, 3, "accent");
		cui_draw_icon(im->ui, icon, r, size, color);
		return true;
	});

	out.emplace_back("draw_emoji", kCat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready_canvas(im)) return Variant();
		const char *utf8 = cstr(im, a, 0, "");
		int len = iarg(a, 1, -1);
		int slen = utf8 ? (int)std::strlen(utf8) : 0;
		if (len < 0 || len > slen) len = slen;
		cui_rect r = arect(arg(a, 2, Variant()), cui_rect{ 0, 0, 32, 32 });
		cui_draw_emoji(im->ui, utf8, len, r);
		return true;
	});

	out.emplace_back("draw_image", kCat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready_canvas(im)) return Variant();
		Dictionary opts = darg(a, 5);
		cui_texture tex = texture_from_variant(im, arg(a, 0, Variant()), opts);
		if (!tex) return false;
		cui_rect r = arect(arg(a, 1, Variant()), cui_rect{ 0, 0, 120, 80 });
		cui_rect uv = arect(arg(a, 2, Variant()), cui_rect{ 0, 0, 1, 1 });
		cui_corners rad = acorners(arg(a, 3, 0.0f), cui_corners{ 0, 0, 0, 0 });
		cui_color tint = col_arg(a, 4, "#ffffff");
		cui_draw_image(im->ui, tex, r, uv, rad, tint);
		return true;
	});

	out.emplace_back("push_clip", kCat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready_canvas(im)) return Variant();
		cui_rect r = arect(arg(a, 0, Variant()), cui_rect{ 0, 0, 100, 100 });
		cui_push_clip(im->ui, r);
		push_scope(im, "clip", [](cui_ctx *u) { cui_pop_clip(u); });
		return true;
	});

	out.emplace_back("pop_clip", kCat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready_canvas(im)) return false;
		if (!pop_scope(im, "clip")) return false;
		cui_pop_clip(im->ui);
		return true;
	});

	out.emplace_back("gradient_text", kCat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		Dictionary d = darg(a, 1);
		cui_gradient_text_opts o;
		std::memset(&o, 0, sizeof o);
		o.font = font_opt(d, CUI_FONT_BODY);
		EXT_F(d, &o, size);
		EXT_C(d, &o, from);
		EXT_C(d, &o, to);
		EXT_B(d, &o, animate);
		EXT_Z(d, &o, width);
		cui_gradient_text_ex(im->ui, cstr(im, a, 0, ""), &o);
		return true;
	});

	out.emplace_back("live_cursors", kCat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		Array arr = aarg(a, 1);
		int count = arr.size();
		cui_live_user *users = arena_vec<cui_live_user>(im, count > 0 ? (size_t)count : 1);
		for (int i = 0; i < count; i++) {
			Dictionary u = arr[i].get_type() == Variant::DICTIONARY ? Dictionary(arr[i]) : Dictionary();
			std::memset(&users[i], 0, sizeof(cui_live_user));
			users[i].name = im->strings.intern(to_std(String(u.get("name", "访客"))));
			users[i].color = acolor(u.get("color", Variant()), cui_color{ 0, 0, 0, 0 });
			users[i].tone = (cui_tone)cui_detail::parse_tone(u.get("tone", 0), CUI_TONE_NEUTRAL);
			users[i].x = cui_detail::opt_float(u, "x", 0.0f);
			users[i].y = cui_detail::opt_float(u, "y", 0.0f);
			users[i].says = cstr_opt_null(im, u, "says");
			users[i].speaking = cui_detail::opt_bool(u, "speaking", false);
			users[i].away = cui_detail::opt_bool(u, "away", false);
			if (cui_detail::has_key(u, "avatar")) {
				users[i].avatar = texture_from_variant(im, u.get("avatar", Variant()), Dictionary());
			}
		}
		Dictionary d = darg(a, 2);
		cui_live_cursors_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_B(d, &o, no_glide);
		cui_node_view nv;
		cui_node_view *nvp = nullptr;
		if (d.get("view", Variant()).get_type() == Variant::DICTIONARY) {
			Dictionary vd = d.get("view", Dictionary());
			nv.x = cui_detail::opt_float(vd, "x", 0.0f);
			nv.y = cui_detail::opt_float(vd, "y", 0.0f);
			nv.zoom = cui_detail::opt_float(vd, "zoom", 1.0f);
			nvp = &nv;
		}
		o.view = nvp;
		cui_live_cursors_ex(im->ui, cstr(im, a, 0, "live_cursors"), users, count, &o);
		return true;
	});

	out.emplace_back("shimmer_text", kCat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		cui_text_fx_opts o = make_text_fx_opts(darg(a, 1));
		cui_shimmer_text_ex(im->ui, cstr(im, a, 0, ""), &o);
		return true;
	});

	out.emplace_back("typewriter", kCat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		cui_text_fx_opts o = make_text_fx_opts(darg(a, 2));
		bool done = cui_typewriter_ex(im->ui, cstr(im, a, 0, "typewriter"), cstr(im, a, 1, ""), &o);
		return done;
	});

	out.emplace_back("text_reveal", kCat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		cui_text_fx_opts o = make_text_fx_opts(darg(a, 2));
		cui_text_reveal_ex(im->ui, cstr(im, a, 0, "text_reveal"), cstr(im, a, 1, ""), &o);
		return true;
	});

	out.emplace_back("word_rotate", kCat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		int count = 0;
		const char *const *words = arr_str(im, arg(a, 1, Array()), &count);
		float interval = farg(a, 2, 2.4f);
		cui_text_fx_opts o = make_text_fx_opts(darg(a, 3));
		cui_word_rotate_ex(im->ui, cstr(im, a, 0, "word_rotate"), words, count, interval, &o);
		return true;
	});

	out.emplace_back("spotlight_begin", kCat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		Dictionary d = darg(a, 1);
		cui_spotlight_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_Z(d, &o, width);
		EXT_Z(d, &o, height);
		EXT_F(d, &o, pad);
		EXT_F(d, &o, gap);
		EXT_C(d, &o, color);
		EXT_B(d, &o, beam);
		cui_spotlight_begin(im->ui, cstr(im, a, 0, "spotlight"), &o);
		push_scope(im, "spotlight", [](cui_ctx *u) { cui_spotlight_end(u); });
		return true;
	});

	out.emplace_back("spotlight_end", kCat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return false;
		if (!pop_scope(im, "spotlight")) return false;
		cui_spotlight_end(im->ui);
		return true;
	});
}

} // namespace

CUI_EXT_REGISTER(build_motion_decor_custom)

} // namespace cui_ext
} // namespace godot

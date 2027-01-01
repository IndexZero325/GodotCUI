#include "cui_ext.h"

#include <godot_cpp/variant/color.hpp>
#include <godot_cpp/variant/packed_string_array.hpp>

#include <algorithm>
#include <cctype>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <memory>
#include <string>
#include <utility>
#include <vector>

namespace godot {
namespace cui_ext {

namespace {

constexpr size_t kComboTextCap = 64;

struct DoubleBox {
	double v;
	explicit DoubleBox(double init) : v(init) {}
};

struct ColorBox {
	cui_color v;
	explicit ColorBox(cui_color init) : v(init) {}
};

struct ComboBox {
	cui_key_combo v;
	explicit ComboBox(cui_key_combo init) : v(init) {}
};

struct SeedBox {
	uint32_t seed;
	bool locked;
	SeedBox(uint32_t s, bool l) : seed(s), locked(l) {}
};

struct PaletteBox {
	cui_color colors[16];
	bool locked[16];
	uint32_t seed;
	int count;
	PaletteBox(const Array &init_colors, const Variant &init_locked, uint32_t s) : seed(s) {
		count = std::min(16, (int)init_colors.size());
		static const cui_color defaults[6] = {
			{ 0x77, 0x47, 0xff, 255 }, { 0x05, 0x62, 0xef, 255 }, { 0x00, 0x86, 0x4b, 255 },
			{ 0xf3, 0xad, 0x20, 255 }, { 0xd2, 0x32, 0x86, 255 }, { 0x11, 0x88, 0x99, 255 },
		};
		Array locks;
		if (init_locked.get_type() == Variant::ARRAY) locks = init_locked;
		for (int i = 0; i < 16; i++) {
			colors[i] = i < init_colors.size() ? acolor(init_colors[i], defaults[i % 6]) : defaults[i % 6];
			colors[i].a = 255;
			locked[i] = i < locks.size() ? (bool)locks[i] : (init_locked.get_type() == Variant::BOOL ? (bool)init_locked : false);
		}
	}
};

struct ToggleBox {
	bool values[32];
	explicit ToggleBox(const Variant &init) {
		Array arr;
		if (init.get_type() == Variant::ARRAY) arr = init;
		bool scalar = init.get_type() == Variant::BOOL ? (bool)init : false;
		for (int i = 0; i < 32; i++) values[i] = i < arr.size() ? (bool)arr[i] : scalar;
	}
};

struct BoolArray {
	std::unique_ptr<bool[]> data;
	int count = 0;
	BoolArray(int n, const Variant &init) : data(n > 0 ? new bool[n]() : nullptr), count(std::max(0, n)) {
		Array arr;
		if (init.get_type() == Variant::ARRAY) arr = init;
		bool scalar = init.get_type() == Variant::BOOL ? (bool)init : false;
		for (int i = 0; i < count; i++) data[i] = i < arr.size() ? (bool)arr[i] : scalar;
	}
};

struct ReactionCell {
	int count;
	bool active;
};

struct ReactionBox {
	std::vector<ReactionCell> cells;
	explicit ReactionBox(const Array &init) {
		for (int i = 0; i < (int)init.size(); i++) {
			Dictionary d = init[i];
			cells.push_back(ReactionCell{ (int)(int64_t)d.get("count", 0), (bool)d.get("active", false) });
		}
	}
};

struct AvatarBox {
	cui_texture tex = 0;
};

bool finite_f(float v, float def) { return std::isfinite(v) ? v : def; }
double finite_d(double v, double def) { return std::isfinite(v) ? v : def; }

int mods_from_variant(const Variant &v, int def = 0) {
	if (v.get_type() == Variant::INT || v.get_type() == Variant::FLOAT) return (int)(int64_t)v;
	if (v.get_type() == Variant::ARRAY) {
		Array arr = v;
		int m = 0;
		for (int i = 0; i < arr.size(); i++) m |= mods_from_variant(arr[i], 0);
		return m ? m : (arr.is_empty() ? def : m);
	}
	if (v.get_type() != Variant::STRING && v.get_type() != Variant::STRING_NAME) return def;
	std::string s = to_std(String(v).to_lower());
	auto token_mod = [](const std::string &t) -> int {
		if (t == "shift") return CUI_MOD_SHIFT;
		if (t == "ctrl" || t == "control") return CUI_MOD_CTRL;
		if (t == "alt" || t == "opt" || t == "option") return CUI_MOD_ALT;
		if (t == "super" || t == "meta" || t == "win" || t == "cmd" || t == "command") return CUI_MOD_SUPER;
		return 0;
	};
	int m = 0;
	std::string tok;
	for (size_t i = 0; i <= s.size(); i++) {
		unsigned char ch = i < s.size() ? (unsigned char)s[i] : 0;
		if (std::isalnum(ch)) {
			tok.push_back((char)ch);
		} else if (!tok.empty()) {
			m |= token_mod(tok);
			tok.clear();
		}
	}
	return m;
}

cui_key key_from_string(const String &str, cui_key def) {
	std::string s = to_std(str.to_lower().strip_edges());
	if (s.size() == 1) {
		char c = s[0];
		if (c >= 'a' && c <= 'z') return (cui_key)(CUI_KEY_A + (c - 'a'));
		if (c >= '0' && c <= '9') return (cui_key)(CUI_KEY_0 + (c - '0'));
		if (c == '-') return CUI_KEY_MINUS;
		if (c == '=') return CUI_KEY_EQUAL;
		if (c == ',') return CUI_KEY_COMMA;
		if (c == '.') return CUI_KEY_PERIOD;
		if (c == '/') return CUI_KEY_SLASH;
		if (c == '[') return CUI_KEY_LEFT_BRACKET;
		if (c == ']') return CUI_KEY_RIGHT_BRACKET;
		if (c == ';') return CUI_KEY_SEMICOLON;
		if (c == '\'') return CUI_KEY_APOSTROPHE;
		if (c == '\\') return CUI_KEY_BACKSLASH;
		if (c == '`') return CUI_KEY_GRAVE;
	}
	if (s.size() >= 2 && s[0] == 'f') {
		int n = std::atoi(s.c_str() + 1);
		if (n >= 1 && n <= 12) return (cui_key)(CUI_KEY_F1 + (n - 1));
	}
	if (s == "tab") return CUI_KEY_TAB;
	if (s == "enter" || s == "return") return CUI_KEY_ENTER;
	if (s == "esc" || s == "escape") return CUI_KEY_ESCAPE;
	if (s == "backspace") return CUI_KEY_BACKSPACE;
	if (s == "delete" || s == "del") return CUI_KEY_DELETE;
	if (s == "space") return CUI_KEY_SPACE;
	if (s == "left") return CUI_KEY_LEFT;
	if (s == "right") return CUI_KEY_RIGHT;
	if (s == "up") return CUI_KEY_UP;
	if (s == "down") return CUI_KEY_DOWN;
	if (s == "home") return CUI_KEY_HOME;
	if (s == "end") return CUI_KEY_END;
	if (s == "pageup" || s == "pgup") return CUI_KEY_PAGE_UP;
	if (s == "pagedown" || s == "pgdn") return CUI_KEY_PAGE_DOWN;
	return def;
}

cui_key parse_cui_key(const Variant &v, cui_key def = CUI_KEY_NONE) {
	if (v.get_type() == Variant::INT || v.get_type() == Variant::FLOAT) {
		return map_key((int64_t)v);
	}
	if (v.get_type() == Variant::STRING || v.get_type() == Variant::STRING_NAME) {
		return key_from_string(String(v), def);
	}
	return def;
}

cui_key_combo combo_from_variant(const Variant &v, cui_key_combo def) {
	cui_key_combo out = def;
	if (v.get_type() == Variant::DICTIONARY) {
		Dictionary d = v;
		if (has_key(d, "mods")) out.mods = mods_from_variant(get_val(d, "mods"), out.mods);
		else if (has_key(d, "modifiers")) out.mods = mods_from_variant(get_val(d, "modifiers"), out.mods);
		if (has_key(d, "key")) out.key = parse_cui_key(get_val(d, "key"), out.key);
	} else if (v.get_type() == Variant::ARRAY) {
		Array arr = v;
		if (arr.size() >= 2) {
			out.mods = mods_from_variant(arr[0], out.mods);
			out.key = parse_cui_key(arr[1], out.key);
		} else if (arr.size() == 1) {
			out.key = parse_cui_key(arr[0], out.key);
		}
	}
	return out;
}

const char **icon_list(CuiView::Impl *im, const Variant &v, int count) {
	count = std::max(0, count);
	if (count <= 0) return nullptr;
	if (v.get_type() != Variant::ARRAY && v.get_type() != Variant::PACKED_STRING_ARRAY) return nullptr;
	const char **out = arena_vec<const char *>(im, (size_t)count);
	Array arr;
	PackedStringArray psa;
	bool packed = v.get_type() == Variant::PACKED_STRING_ARRAY;
	if (packed) psa = v;
	else arr = v;
	int src_size = packed ? psa.size() : arr.size();
	for (int i = 0; i < count; i++) {
		if (i < src_size) {
			String name = packed ? psa[i] : String(arr[i]);
			out[i] = icon_cstr(name, im->strings);
		} else {
			out[i] = nullptr;
		}
	}
	return out;
}

Array bool_array_result(const bool *vals, int n) {
	Array out;
	for (int i = 0; i < n; i++) out.push_back(vals[i]);
	return out;
}

Dictionary well_result(int flags, const Variant &value) {
	Dictionary d;
	d["flags"] = flags;
	d["changed"] = (flags & CUI_WELL_CHANGED) != 0;
	d["action"] = (flags & CUI_WELL_ACTION) != 0;
	if (value.get_type() != Variant::NIL) d["value"] = value;
	return d;
}

cui_status status_from_variant(const Variant &v, int def = CUI_STATUS_IDLE) {
	return (cui_status)named_enum(v, def, {
		{ "idle", CUI_STATUS_IDLE }, { "busy", CUI_STATUS_BUSY },
		{ "success", CUI_STATUS_SUCCESS }, { "error", CUI_STATUS_ERROR },
	});
}

String combo_label(cui_ctx *ui, cui_key_combo c) {
	const char *s = cui_shortcut_label(ui, c);
	return s ? String::utf8(s) : String();
}

String time_text(int h, int m) {
	char buf[16];
	std::snprintf(buf, sizeof buf, "%02d:%02d", h, m);
	return String::utf8(buf);
}

void build_forms(RegList &out) {
	const std::string cat = "表单控件";

	out.emplace_back("aspect_picker", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		std::string key = stdarg(a, 0, "aspect");
		Dictionary d = darg(a, 2);
		int *idx = istate(im, String::utf8((key + ":index").c_str()), iarg(a, 1, 0));
		cui_aspect_picker_opts o;
		std::memset(&o, 0, sizeof o);
		Variant rv = get_val(d, "ratios");
		if (rv.get_type() == Variant::ARRAY) {
			Array ra = rv;
			int n = std::min(32, (int)ra.size());
			if (n > 0) {
				cui_aspect *arr = arena_vec<cui_aspect>(im, (size_t)n);
				for (int i = 0; i < n; i++) {
					std::memset(&arr[i], 0, sizeof(cui_aspect));
					Variant e = ra[i];
					if (e.get_type() == Variant::DICTIONARY) {
						Dictionary rd = e;
						arr[i].w = (int)(int64_t)rd.get("w", 1);
						arr[i].h = (int)(int64_t)rd.get("h", 1);
						arr[i].label = cstr_opt_null(im, rd, "label");
					} else if (e.get_type() == Variant::ARRAY) {
						Array pair = e;
						if (pair.size() >= 2) { arr[i].w = (int)(int64_t)pair[0]; arr[i].h = (int)(int64_t)pair[1]; }
					}
				}
				o.ratios = arr;
				o.count = n;
			}
		}
		EXT_B(d, &o, custom);
		EXT_SN(im, d, &o, custom_label);
		EXT_I(d, &o, base);
		EXT_SN(im, d, &o, value);
		EXT_B(d, &o, plain);
		bool changed = cui_aspect_picker_ex(im->ui, cstr(im, a, 0, "Aspect"), idx, &o);
		return res_changed("index", *idx, changed);
	});

	out.emplace_back("avatar_upload", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		String id = sarg(a, 0, "avatar_upload");
		std::string key = to_std(id) + ":avatar_tex";
		bool existed = im->ext_structs.count(key) > 0;
		auto *box = ext_make<AvatarBox>(im, key, [&]() {
			auto p = std::make_shared<AvatarBox>();
			p->tex = (cui_texture)(uint64_t)(int64_t)arg(a, 2, 0);
			return p;
		});
		if (!existed) {
			std::weak_ptr<void> weak = im->ext_structs[key];
			cui_ctx *ui_ref = im->ui;
			im->ext_cleanup.push_back([weak, ui_ref]() {
				auto locked = weak.lock();
				if (!locked || !ui_ref) return;
				AvatarBox *b = static_cast<AvatarBox *>(locked.get());
				if (b->tex) {
					cui_image_destroy(ui_ref, b->tex);
					b->tex = 0;
				}
			});
		}
		float size = finite_f(farg(a, 3, 88.0f), 88.0f);
		int ret = cui_avatar_upload(im->ui, cstr(im, a, 0, "avatar_upload"), cstr(im, a, 1, ""), &box->tex, size);
		Dictionary out_d;
		out_d["result"] = ret;
		out_d["changed"] = ret == 1;
		out_d["clicked"] = ret == -1;
		out_d["image"] = (int64_t)(uint64_t)box->tex;
		return out_d;
	});

	out.emplace_back("button_group_begin", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im)) return false;
		cui_button_group_begin(im->ui);
		push_scope(im, "button_group", [](cui_ctx *u) { cui_button_group_end(u); });
		return true;
	});

	out.emplace_back("button_group_end", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im)) return false;
		if (!pop_scope(im, "button_group")) return false;
		cui_button_group_end(im->ui);
		return true;
	});

	out.emplace_back("chip", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		std::string key = stdarg(a, 0, "chip");
		bool *sel = bstate(im, String::utf8((key + ":selected").c_str()), barg(a, 1, false));
		Dictionary d = darg(a, 2);
		cui_chip_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_ICON(im, d, &o, icon);
		EXT_B(d, &o, disabled);
		bool changed = cui_chip_ex(im->ui, cstr(im, a, 0, "Chip"), sel, &o);
		Dictionary r = res_changed("value", *sel, changed);
		r["selected"] = *sel;
		return r;
	});

	out.emplace_back("color_picker", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		std::string key = stdarg(a, 0, "color_picker");
		cui_color def = acolor(arg(a, 1, Variant()), cui_color{ 0x77, 0x47, 0xff, 255 });
		auto *box = ext_make<ColorBox>(im, key + ":color", [&]() { return std::make_shared<ColorBox>(def); });
		bool changed = cui_color_picker(im->ui, cstr(im, a, 0, "color_picker"), &box->v);
		Color c = from_cui_color(box->v);
		Dictionary d;
		d["changed"] = changed;
		d["value"] = c;
		d["color"] = c;
		return d;
	});

	out.emplace_back("confirm_button", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return false;
		Dictionary d = darg(a, 1);
		cui_confirm_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_SN(im, d, &o, confirm_label);
		EXT_ICON(im, d, &o, icon);
		EXT_ENUM(d, &o, variant, parse_button_variant);
		EXT_ENUM(d, &o, size, parse_control_size);
		EXT_F(d, &o, timeout);
		return cui_confirm_button_ex(im->ui, cstr(im, a, 0, "Delete"), &o);
	});

	out.emplace_back("copy_button", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return false;
		return cui_copy_button(im->ui, cstr(im, a, 0, "copy"), cstr(im, a, 1, ""));
	});

	out.emplace_back("fader", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		std::string key = stdarg(a, 0, "fader");
		float *val = fstate(im, String::utf8((key + ":value").c_str()), finite_f(farg(a, 1, 0.0f), 0.0f));
		float minv = farg(a, 2, 0.0f), maxv = farg(a, 3, 100.0f);
		Dictionary d = darg(a, 4);
		cui_fader_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_SN(im, d, &o, label);
		EXT_SN(im, d, &o, format);
		EXT_SN(im, d, &o, unit);
		EXT_F(d, &o, length);
		EXT_B(d, &o, horizontal);
		EXT_F(d, &o, step);
		EXT_F(d, &o, reset);
		EXT_B(d, &o, hide_value);
		EXT_B(d, &o, disabled);
		if (has_key(d, "ticks")) {
			int tc = 0;
			o.ticks = arr_f32(im, get_val(d, "ticks"), &tc);
			o.tick_count = std::min(32, tc);
		}
		if (has_key(d, "meter")) {
			int mc = 0;
			o.meter = arr_f32(im, get_val(d, "meter"), &mc);
			mc = std::min(8, mc);
			o.meter_channels = has_key(d, "meter_channels") ? std::min(mc, opt_int(d, "meter_channels", mc)) : mc;
		}
		bool changed = cui_fader_ex(im->ui, cstr(im, a, 0, "fader"), val, minv, maxv, &o);
		return res_changed("value", *val, changed);
	});

	out.emplace_back("gradient_slider", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		std::string key = stdarg(a, 0, "gradient");
		float *val = fstate(im, String::utf8((key + ":value").c_str()), finite_f(farg(a, 1, 0.0f), 0.0f));
		float minv = farg(a, 2, 0.0f), maxv = farg(a, 3, 360.0f);
		Dictionary d = darg(a, 4);
		cui_gradient_slider_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_ENUM(d, &o, track, [](const Variant &v, int def) -> int {
			return named_enum(v, def, { { "hue", CUI_GRADIENT_HUE }, { "temperature", CUI_GRADIENT_TEMPERATURE }, { "opacity", CUI_GRADIENT_OPACITY } });
		});
		if (has_key(d, "stops") && get_val(d, "stops").get_type() == Variant::ARRAY) {
			Array sa = get_val(d, "stops");
			int n = (int)sa.size();
			if (n > 0) {
				cui_gradient_stop *stops = arena_vec<cui_gradient_stop>(im, (size_t)n);
				for (int i = 0; i < n; i++) {
					Variant e = sa[i];
					if (e.get_type() == Variant::DICTIONARY) {
						Dictionary sd = e;
						stops[i].pos = (float)(double)sd.get("pos", 0.0);
						stops[i].color = acolor(sd.get("color", Variant()), cui_color{ 255, 255, 255, 255 });
					} else if (e.get_type() == Variant::ARRAY) {
						Array pair = e;
						stops[i].pos = pair.size() > 0 ? (float)(double)pair[0] : 0.0f;
						stops[i].color = pair.size() > 1 ? acolor(pair[1], cui_color{ 255, 255, 255, 255 }) : cui_color{ 255, 255, 255, 255 };
					} else {
						stops[i].pos = 0.0f;
						stops[i].color = cui_color{ 255, 255, 255, 255 };
					}
				}
				o.stops = stops;
				o.stop_count = n;
			}
		}
		EXT_C(d, &o, color);
		EXT_F(d, &o, step);
		EXT_SN(im, d, &o, format);
		EXT_SN(im, d, &o, value);
		EXT_B(d, &o, swatch);
		EXT_ICON(im, d, &o, tool);
		EXT_SN(im, d, &o, tool_tooltip);
		EXT_B(d, &o, tool_on);
		EXT_B(d, &o, plain);
		EXT_B(d, &o, disabled);
		cui_color color_out = { 0, 0, 0, 255 };
		o.color_out = &color_out;
		int flags = cui_gradient_slider_ex(im->ui, cstr(im, a, 0, "Gradient"), val, minv, maxv, &o);
		Dictionary r = well_result(flags, *val);
		r["color"] = from_cui_color(color_out);
		return r;
	});

	out.emplace_back("histogram_slider", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		std::string key = stdarg(a, 0, "histogram");
		int bin_count = 0;
		const float *bins = arr_f32(im, arg(a, 1, Array()), &bin_count);
		float *lo = fstate(im, String::utf8((key + ":lo").c_str()), finite_f(farg(a, 2, 20.0f), 20.0f));
		float *hi = fstate(im, String::utf8((key + ":hi").c_str()), finite_f(farg(a, 3, 80.0f), 80.0f));
		float minv = farg(a, 4, 0.0f), maxv = farg(a, 5, 100.0f);
		Dictionary d = darg(a, 6);
		cui_histogram_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_F(d, &o, height);
		EXT_SN(im, d, &o, format);
		bool changed = cui_histogram_slider_ex(im->ui, cstr(im, a, 0, "Histogram"), bins, bin_count, lo, hi, minv, maxv, &o);
		Array vals;
		vals.push_back(*lo);
		vals.push_back(*hi);
		Dictionary r = res_changed("value", vals, changed);
		r["lo"] = *lo;
		r["hi"] = *hi;
		return r;
	});

	out.emplace_back("hold_button", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return false;
		Dictionary d = darg(a, 1);
		cui_hold_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_F(d, &o, duration);
		EXT_ICON(im, d, &o, icon);
		EXT_ENUM(d, &o, variant, parse_button_variant);
		return cui_hold_button_ex(im->ui, cstr(im, a, 0, "Hold"), &o);
	});

	out.emplace_back("inline_edit", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		String id = sarg(a, 0, "inline_edit");
		Dictionary d = darg(a, 2);
		size_t cap = (size_t)std::max(64, std::min(opt_int(d, "cap", 4096), 1048576));
		String init = has_key(d, "text") ? String(get_val(d, "text")) : sarg(a, 1, "");
		cui_inline_edit_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_ENUM(d, &o, font, parse_font_role);
		EXT_F(d, &o, size);
		EXT_SN(im, d, &o, placeholder);
		EXT_Z(d, &o, width);
		size_t actual = 0;
		char *buf = tstate(im, id, cap, init, &actual);
		int ret = cui_inline_edit_ex(im->ui, cstr(im, a, 0, "inline_edit"), buf, actual, &o);
		String text = tstate_str(im, id);
		Dictionary r = res_changed("value", text, ret != 0);
		r["text"] = text;
		r["result"] = ret;
		return r;
	});

	out.emplace_back("knob", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		std::string key = stdarg(a, 0, "knob");
		float *val = fstate(im, String::utf8((key + ":value").c_str()), finite_f(farg(a, 1, 0.0f), 0.0f));
		float minv = farg(a, 2, 0.0f), maxv = farg(a, 3, 100.0f);
		Dictionary d = darg(a, 4);
		cui_knob_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_SN(im, d, &o, label);
		EXT_SN(im, d, &o, format);
		EXT_SN(im, d, &o, unit);
		EXT_F(d, &o, size);
		EXT_F(d, &o, step);
		EXT_F(d, &o, reset);
		EXT_B(d, &o, bipolar);
		EXT_B(d, &o, log_scale);
		EXT_B(d, &o, hide_value);
		EXT_B(d, &o, disabled);
		EXT_C(d, &o, color);
		bool changed = cui_knob_ex(im->ui, cstr(im, a, 0, "knob"), val, minv, maxv, &o);
		return res_changed("value", *val, changed);
	});

	out.emplace_back("money_input", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		std::string key = stdarg(a, 0, "money");
		double init = finite_d(dblarg(a, 1, 0.0), 0.0);
		auto *box = ext_make<DoubleBox>(im, key + ":double", [&]() { return std::make_shared<DoubleBox>(init); });
		Dictionary d = darg(a, 2);
		cui_money_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_SN(im, d, &o, label);
		EXT_SN(im, d, &o, symbol);
		EXT_SN(im, d, &o, code);
		EXT_I(d, &o, decimals);
		o.decimals = std::max(0, std::min(18, o.decimals));
		EXT_Z(d, &o, width);
		EXT_SN(im, d, &o, hint);
		bool changed = cui_money_input_ex(im->ui, cstr(im, a, 0, "money"), &box->v, &o);
		return res_changed("value", box->v, changed);
	});

	out.emplace_back("multi_select", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		String id = sarg(a, 0, "multi_select");
		int count = 0;
		const char *const *items = arr_str(im, arg(a, 1, Array()), &count);
		auto *box = ext_make<BoolArray>(im, to_std(id) + ":selected", [&]() { return std::make_shared<BoolArray>(count, arg(a, 2, Array())); });
		int n = std::min(count, box->count);
		Dictionary d = darg(a, 3);
		cui_multi_select_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_SN(im, d, &o, label);
		EXT_SN(im, d, &o, placeholder);
		o.icons = icon_list(im, get_val(d, "icons"), n);
		EXT_B(d, &o, searchable);
		EXT_I(d, &o, max_chips);
		EXT_Z(d, &o, width);
		bool changed = cui_multi_select_ex(im->ui, cstr(im, a, 0, "multi_select"), items, n, box->data.get(), &o);
		Array selected = bool_array_result(box->data.get(), n);
		Array indices;
		for (int i = 0; i < n; i++) if (box->data[i]) indices.push_back(i);
		Dictionary r = res_changed("value", selected, changed);
		r["selected"] = selected;
		r["indices"] = indices;
		return r;
	});

	out.emplace_back("number", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		std::string key = stdarg(a, 0, "number");
		double init = finite_d(dblarg(a, 1, 0.0), 0.0);
		auto *box = ext_make<DoubleBox>(im, key + ":double", [&]() { return std::make_shared<DoubleBox>(init); });
		double minv = finite_d(dblarg(a, 2, 0.0), 0.0), maxv = finite_d(dblarg(a, 3, 100.0), 100.0);
		if (maxv < minv) std::swap(minv, maxv);
		Dictionary d = darg(a, 4);
		cui_number_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_SN(im, d, &o, label);
		EXT_F(d, &o, step);
		EXT_I(d, &o, decimals);
		o.decimals = std::max(0, std::min(18, o.decimals));
		EXT_B(d, &o, disabled);
		EXT_Z(d, &o, width);
		EXT_SN(im, d, &o, suffix);
		bool changed = cui_number_ex(im->ui, cstr(im, a, 0, "number"), &box->v, minv, maxv, &o);
		return res_changed("value", box->v, changed);
	});

	out.emplace_back("number_roll", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return false;
		Dictionary d = darg(a, 2);
		cui_text_fx_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_ENUM(d, &o, font, parse_font_role);
		EXT_F(d, &o, size);
		EXT_C(d, &o, color);
		EXT_Z(d, &o, width);
		EXT_B(d, &o, nowrap);
		cui_number_roll_ex(im->ui, cstr(im, a, 0, "number_roll"), cstr(im, a, 1, ""), &o);
		return true;
	});

	out.emplace_back("option_action", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		std::string key = stdarg(a, 0, "options");
		int count = 0;
		const char *const *items = arr_str(im, arg(a, 1, Array()), &count);
		int *idx = istate(im, String::utf8((key + ":index").c_str()), iarg(a, 2, 0));
		Variant iv = arg(a, 3, Variant());
		const char *icon = iv.get_type() == Variant::NIL ? nullptr : icon_cstr(String(iv), im->strings);
		Dictionary d = darg(a, 4);
		cui_option_action_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_SN(im, d, &o, tooltip);
		EXT_B(d, &o, action_on);
		EXT_B(d, &o, action_disabled);
		EXT_SN(im, d, &o, value);
		EXT_B(d, &o, plain);
		int flags = cui_option_action_ex(im->ui, cstr(im, a, 0, "Options"), items, count, idx, icon, &o);
		Dictionary r = well_result(flags, *idx);
		r["index"] = *idx;
		return r;
	});

	out.emplace_back("otp_input", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		String id = sarg(a, 0, "otp");
		int length = std::max(1, std::min(12, iarg(a, 2, 6)));
		String init = sarg(a, 1, "");
		String buf_key = id + ":otp";
		size_t actual = 0;
		char *buf = tstate(im, buf_key, 16, init, &actual);
		bool ret = cui_otp_input(im->ui, cstr(im, a, 0, "otp"), buf, length);
		String text = tstate_str(im, buf_key);
		bool complete = (int)std::strlen(buf) == length;
		Dictionary r = res_changed("value", text, ret);
		r["text"] = text;
		r["complete"] = complete;
		return r;
	});

	out.emplace_back("palette_strip", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		std::string key = stdarg(a, 0, "palette");
		Array init_colors = aarg(a, 1);
		Dictionary d = darg(a, 3);
		uint32_t seed_init = (uint32_t)(uint64_t)opt_int(d, "seed", 20270101);
		auto *box = ext_make<PaletteBox>(im, key + ":palette", [&]() {
			return std::make_shared<PaletteBox>(init_colors, arg(a, 2, Array()), seed_init);
		});
		int count = std::min(box->count, 16);
		cui_palette_strip_opts o;
		std::memset(&o, 0, sizeof o);
		o.seed = &box->seed;
		EXT_SN(im, d, &o, value);
		EXT_B(d, &o, no_shuffle);
		EXT_F(d, &o, height);
		EXT_B(d, &o, plain);
		int flags = cui_palette_strip_ex(im->ui, cstr(im, a, 0, "Palette"), box->colors, box->locked, count, &o);
		Array colors_out, locked_out;
		for (int i = 0; i < count; i++) {
			colors_out.push_back(from_cui_color(box->colors[i]));
			locked_out.push_back(box->locked[i]);
		}
		Dictionary r = well_result(flags, colors_out);
		r["colors"] = colors_out;
		r["locked"] = locked_out;
		return r;
	});

	out.emplace_back("password_strength", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return 0;
		return cui_password_strength(im->ui, cstr(im, a, 0, ""));
	});

	out.emplace_back("radio_cards", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		String id = sarg(a, 0, "radio_cards");
		Array ca = aarg(a, 1);
		int count = (int)ca.size();
		cui_choice *choices = count > 0 ? arena_vec<cui_choice>(im, (size_t)count) : nullptr;
		for (int i = 0; i < count; i++) {
			Dictionary cd = ca[i];
			std::memset(&choices[i], 0, sizeof(cui_choice));
			choices[i].title = im->strings.intern(to_std(String(cd.get("title", ""))));
			choices[i].description = cstr_opt_null(im, cd, "description");
			choices[i].icon = icon_opt(cd, "icon", im->strings);
			choices[i].badge = cstr_opt_null(im, cd, "badge");
		}
		int *idx = istate(im, id + ":index", iarg(a, 2, 0));
		Dictionary d = darg(a, 3);
		cui_radio_cards_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_I(d, &o, columns);
		bool changed = cui_radio_cards_ex(im->ui, cstr(im, a, 0, "radio_cards"), choices, count, idx, &o);
		return res_changed("index", *idx, changed);
	});

	out.emplace_back("radio", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		Dictionary d = darg(a, 3);
		std::string group = has_key(d, "group") ? to_std(String(get_val(d, "group"))) : stdarg(a, 0, "radio");
		int *val = istate(im, String::utf8((group + ":radio_value").c_str()), iarg(a, 1, 0));
		int option = iarg(a, 2, 0);
		cui_check_opts o;
		parse_check_opts(d, &o, im->strings);
		bool changed = cui_radio_ex(im->ui, cstr(im, a, 0, "Radio"), val, option, &o);
		Dictionary r = res_changed("value", *val, changed);
		r["option"] = option;
		r["selected"] = (*val == option);
		return r;
	});

	out.emplace_back("radio_group", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		String id = sarg(a, 0, "radio_group");
		int count = 0;
		const char *const *items = arr_str(im, arg(a, 1, Array()), &count);
		int *idx = istate(im, id + ":index", iarg(a, 2, 0));
		bool changed = cui_radio_group(im->ui, cstr(im, a, 0, "radio_group"), items, count, idx);
		return res_changed("index", *idx, changed);
	});

	out.emplace_back("range_slider", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		std::string key = stdarg(a, 0, "range");
		float *lo = fstate(im, String::utf8((key + ":lo").c_str()), finite_f(farg(a, 1, 20.0f), 20.0f));
		float *hi = fstate(im, String::utf8((key + ":hi").c_str()), finite_f(farg(a, 2, 80.0f), 80.0f));
		float minv = farg(a, 3, 0.0f), maxv = farg(a, 4, 100.0f);
		bool changed = cui_range_slider(im->ui, cstr(im, a, 0, "Range"), lo, hi, minv, maxv);
		Array vals;
		vals.push_back(*lo);
		vals.push_back(*hi);
		Dictionary r = res_changed("value", vals, changed);
		r["lo"] = *lo;
		r["hi"] = *hi;
		return r;
	});

	out.emplace_back("rating", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		std::string key = stdarg(a, 0, "rating");
		int *val = istate(im, String::utf8((key + ":value").c_str()), iarg(a, 1, 3));
		int maxv = iarg(a, 2, 5);
		bool changed = cui_rating(im->ui, cstr(im, a, 0, "rating"), val, maxv);
		return res_changed("value", *val, changed);
	});

	out.emplace_back("ratio_slider", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		std::string key = stdarg(a, 0, "first") + ":" + stdarg(a, 1, "second");
		float *ratio = fstate(im, String::utf8((key + ":ratio").c_str()), finite_f(farg(a, 2, 0.5f), 0.5f));
		Dictionary d = darg(a, 3);
		cui_ratio_slider_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_ENUM(d, &o, tone, parse_tone);
		EXT_F(d, &o, step);
		EXT_F(d, &o, height);
		EXT_Z(d, &o, width);
		EXT_B(d, &o, disabled);
		bool changed = cui_ratio_slider_ex(im->ui, cstr(im, a, 0, "First"), cstr(im, a, 1, "Second"), ratio, &o);
		return res_changed("value", *ratio, changed);
	});

	out.emplace_back("reactions", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		Array ia = aarg(a, 1);
		String id = sarg(a, 0, "reactions");
		auto *box = ext_make<ReactionBox>(im, to_std(id) + ":reactions", [&]() { return std::make_shared<ReactionBox>(ia); });
		int count = (int)box->cells.size();
		cui_reaction *items = count > 0 ? arena_vec<cui_reaction>(im, (size_t)count) : nullptr;
		Array out_items;
		for (int i = 0; i < count; i++) {
			Dictionary d = ia[i];
			items[i].icon = icon_opt(d, "icon", im->strings);
			items[i].count = box->cells[i].count;
			items[i].active = box->cells[i].active;
		}
		int ret = cui_reactions(im->ui, cstr(im, a, 0, "reactions"), items, count);
		for (int i = 0; i < count; i++) {
			box->cells[i].count = items[i].count;
			box->cells[i].active = items[i].active;
			Dictionary d = ia[i];
			Dictionary od;
			od["icon"] = String(d.get("icon", "heart"));
			od["count"] = items[i].count;
			od["active"] = items[i].active;
			out_items.push_back(od);
		}
		Dictionary r = res_changed("value", ret, ret >= 0);
		r["index"] = ret;
		r["items"] = out_items;
		return r;
	});

	out.emplace_back("ruler_slider", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		std::string key = stdarg(a, 0, "ruler");
		float *val = fstate(im, String::utf8((key + ":value").c_str()), finite_f(farg(a, 1, 0.0f), 0.0f));
		float minv = farg(a, 2, 0.0f), maxv = farg(a, 3, 100.0f);
		Dictionary d = darg(a, 4);
		cui_ruler_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_F(d, &o, step);
		EXT_I(d, &o, major_every);
		EXT_F(d, &o, spacing);
		EXT_SN(im, d, &o, format);
		EXT_SN(im, d, &o, unit);
		EXT_Z(d, &o, width);
		bool changed = cui_ruler_slider_ex(im->ui, cstr(im, a, 0, "Ruler"), val, minv, maxv, &o);
		return res_changed("value", *val, changed);
	});

	out.emplace_back("scrub", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		std::string key = stdarg(a, 0, "scrub");
		float *val = fstate(im, String::utf8((key + ":value").c_str()), finite_f(farg(a, 1, 0.0f), 0.0f));
		float minv = farg(a, 2, 0.0f), maxv = farg(a, 3, 100.0f);
		Dictionary d = darg(a, 4);
		cui_scrub_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_F(d, &o, step);
		EXT_SN(im, d, &o, format);
		EXT_SN(im, d, &o, suffix);
		EXT_ICON(im, d, &o, icon);
		EXT_Z(d, &o, width);
		bool changed = cui_scrub_ex(im->ui, cstr(im, a, 0, "Scrub"), val, minv, maxv, &o);
		return res_changed("value", *val, changed);
	});

	out.emplace_back("seed_field", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		std::string key = stdarg(a, 0, "seed");
		auto *box = ext_make<SeedBox>(im, key + ":seed", [&]() {
			uint32_t s = (uint32_t)(uint64_t)(int64_t)arg(a, 1, 123456789);
			return std::make_shared<SeedBox>(s, barg(a, 2, false));
		});
		Dictionary d = darg(a, 3);
		cui_seed_field_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_SN(im, d, &o, value);
		EXT_SN(im, d, &o, random_text);
		EXT_SN(im, d, &o, fixed_text);
		EXT_B(d, &o, plain);
		int flags = cui_seed_field_ex(im->ui, cstr(im, a, 0, "Seed"), &box->seed, &box->locked, &o);
		Dictionary r = well_result(flags, (int64_t)(uint64_t)box->seed);
		r["seed"] = (int64_t)(uint64_t)box->seed;
		r["locked"] = box->locked;
		return r;
	});

	out.emplace_back("segmented", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		String id = sarg(a, 0, "segmented");
		int count = 0;
		const char *const *items = arr_str(im, arg(a, 1, Array()), &count);
		int *idx = istate(im, id + ":index", iarg(a, 2, 0));
		Dictionary d = darg(a, 3);
		cui_segmented_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_ENUM(d, &o, size, parse_control_size);
		EXT_B(d, &o, full_width);
		o.icons = icon_list(im, get_val(d, "icons"), count);
		bool changed = cui_segmented_ex(im->ui, cstr(im, a, 0, "segmented"), items, count, idx, &o);
		return res_changed("index", *idx, changed);
	});

	out.emplace_back("shortcut", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready_ui(im)) return false;
		int mods = mods_from_variant(arg(a, 0, 0), 0);
		cui_key key = parse_cui_key(arg(a, 1, Variant()));
		return cui_shortcut(im->ui, mods, key);
	});

	out.emplace_back("shortcut_label", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready_ui(im)) return String();
		Variant c0 = arg(a, 0, Variant());
		cui_key_combo c = { 0, CUI_KEY_NONE };
		if (c0.get_type() == Variant::DICTIONARY || c0.get_type() == Variant::ARRAY) {
			c = combo_from_variant(c0, c);
		} else {
			c.key = parse_cui_key(c0, CUI_KEY_NONE);
			c.mods = mods_from_variant(arg(a, 1, 0), 0);
		}
		return combo_label(im->ui, c);
	});

	out.emplace_back("shortcut_recorder", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		String id = sarg(a, 0, "shortcut_recorder");
		cui_key_combo init = combo_from_variant(arg(a, 1, Dictionary()), cui_key_combo{ CUI_MOD_CTRL, CUI_KEY_S });
		auto *box = ext_make<ComboBox>(im, to_std(id) + ":combo", [&]() { return std::make_shared<ComboBox>(init); });
		Dictionary d = darg(a, 2);
		cui_shortcut_recorder_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_SN(im, d, &o, placeholder);
		EXT_Z(d, &o, width);
		bool changed = cui_shortcut_recorder_ex(im->ui, cstr(im, a, 0, "shortcut_recorder"), &box->v, &o);
		String label = combo_label(im->ui, box->v);
		Dictionary r = res_changed("value", label, changed);
		r["mods"] = box->v.mods;
		r["key"] = (int)box->v.key;
		r["label"] = label;
		return r;
	});

	out.emplace_back("speed_dial", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return -1;
		Array acts = aarg(a, 1);
		int count = std::min(16, (int)acts.size());
		cui_speed_action *actions = count > 0 ? arena_vec<cui_speed_action>(im, (size_t)count) : nullptr;
		for (int i = 0; i < count; i++) {
			Dictionary d = acts[i];
			actions[i].icon = icon_opt(d, "icon", im->strings);
			actions[i].label = cstr_opt_null(im, d, "label");
		}
		Dictionary d = darg(a, 2);
		cui_speed_dial_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_ICON(im, d, &o, icon);
		EXT_ENUM(d, &o, placement, [](const Variant &v, int def) -> int {
			return named_enum(v, def, {
				{ "bottom_start", CUI_PLACE_BOTTOM_START }, { "bottom", CUI_PLACE_BOTTOM }, { "bottom_end", CUI_PLACE_BOTTOM_END },
				{ "top_start", CUI_PLACE_TOP_START }, { "top", CUI_PLACE_TOP }, { "top_end", CUI_PLACE_TOP_END },
				{ "right_start", CUI_PLACE_RIGHT_START }, { "left_start", CUI_PLACE_LEFT_START },
				{ "right", CUI_PLACE_RIGHT }, { "left", CUI_PLACE_LEFT },
			});
		});
		EXT_SN(im, d, &o, tooltip);
		return cui_speed_dial_ex(im->ui, cstr(im, a, 0, "speed_dial"), actions, count, &o);
	});

	out.emplace_back("split_button", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return -1;
		int count = 0;
		const char *const *items = arr_str(im, arg(a, 1, Array()), &count);
		Dictionary d = darg(a, 2);
		cui_split_button_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_ENUM(d, &o, variant, parse_button_variant);
		EXT_ENUM(d, &o, size, parse_control_size);
		EXT_ICON(im, d, &o, icon);
		if (has_key(d, "item_icons")) o.item_icons = icon_list(im, get_val(d, "item_icons"), count);
		EXT_B(d, &o, disabled);
		return cui_split_button_ex(im->ui, cstr(im, a, 0, "Action"), items, count, &o);
	});

	out.emplace_back("status_button", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return false;
		cui_status st = status_from_variant(arg(a, 1, 0), CUI_STATUS_IDLE);
		Dictionary d = darg(a, 2);
		cui_status_button_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_SN(im, d, &o, busy_label);
		EXT_SN(im, d, &o, success_label);
		EXT_SN(im, d, &o, error_label);
		EXT_ICON(im, d, &o, icon);
		EXT_ENUM(d, &o, variant, parse_button_variant);
		EXT_ENUM(d, &o, size, parse_control_size);
		return cui_status_button_ex(im->ui, cstr(im, a, 0, "Save"), st, &o);
	});

	out.emplace_back("step_slider", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		std::string key = stdarg(a, 0, "steps");
		int *val = istate(im, String::utf8((key + ":value").c_str()), iarg(a, 1, 0));
		int minv = iarg(a, 2, 0), maxv = iarg(a, 3, 5);
		int lo = minv, hi = maxv;
		if (hi <= lo) hi = lo + 1;
		Dictionary d = darg(a, 4);
		cui_step_slider_opts o;
		std::memset(&o, 0, sizeof o);
		if (has_key(d, "labels") && get_val(d, "labels").get_type() != Variant::NIL) {
			int lc = 0;
			const char *const *labels = arr_str(im, get_val(d, "labels"), &lc);
			if (labels && lc >= hi - lo + 1) o.labels = labels;
		}
		EXT_SN(im, d, &o, format);
		EXT_SN(im, d, &o, value);
		EXT_ICON(im, d, &o, tool);
		EXT_SN(im, d, &o, tool_tooltip);
		EXT_B(d, &o, tool_on);
		EXT_B(d, &o, plain);
		EXT_B(d, &o, disabled);
		int flags = cui_step_slider_ex(im->ui, cstr(im, a, 0, "Steps"), val, minv, maxv, &o);
		return well_result(flags, *val);
	});

	out.emplace_back("tag_input", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		String id = sarg(a, 0, "tag_input");
		Dictionary d = darg(a, 2);
		size_t cap = (size_t)std::max(128, std::min(opt_int(d, "cap", 4096), 1048576));
		String init = has_key(d, "text") ? String(get_val(d, "text")) : sarg(a, 1, "");
		size_t actual = 0;
		char *buf = tstate(im, id, cap, init, &actual);
		cui_tag_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_SN(im, d, &o, label);
		EXT_SN(im, d, &o, placeholder);
		EXT_I(d, &o, max_tags);
		EXT_Z(d, &o, width);
		bool changed = cui_tag_input_ex(im->ui, cstr(im, a, 0, "tag_input"), buf, actual, &o);
		String text = tstate_str(im, id);
		return res_changed("text", text, changed);
	});

	out.emplace_back("time_dial", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		std::string key = stdarg(a, 0, "time_dial");
		int *h = istate(im, String::utf8((key + ":hour").c_str()), iarg(a, 1, 10));
		int *m = istate(im, String::utf8((key + ":minute").c_str()), iarg(a, 2, 30));
		float size = finite_f(farg(a, 3, 248.0f), 248.0f);
		bool changed = cui_time_dial(im->ui, cstr(im, a, 0, "time_dial"), h, m, size);
		Dictionary r = res_changed("value", time_text(*h, *m), changed);
		r["hour"] = *h;
		r["minute"] = *m;
		return r;
	});

	out.emplace_back("time_picker", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		std::string key = stdarg(a, 0, "time_picker");
		int *h = istate(im, String::utf8((key + ":hour").c_str()), iarg(a, 1, 9));
		int *m = istate(im, String::utf8((key + ":minute").c_str()), iarg(a, 2, 30));
		Dictionary d = darg(a, 3);
		cui_time_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_SN(im, d, &o, label);
		EXT_B(d, &o, twelve_hour);
		EXT_I(d, &o, minute_step);
		EXT_Z(d, &o, width);
		bool changed = cui_time_picker_ex(im->ui, cstr(im, a, 0, "time_picker"), h, m, &o);
		Dictionary r = res_changed("value", time_text(*h, *m), changed);
		r["hour"] = *h;
		r["minute"] = *m;
		return r;
	});

	out.emplace_back("toggle_group", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		String id = sarg(a, 0, "toggle_group");
		int raw_count = 0;
		const char *const *labels = arr_str(im, arg(a, 1, Array()), &raw_count);
		int count = std::min(32, raw_count);
		auto *box = ext_make<ToggleBox>(im, to_std(id) + ":values", [&]() { return std::make_shared<ToggleBox>(arg(a, 2, Array())); });
		Dictionary d = darg(a, 3);
		cui_toggle_group_opts o;
		std::memset(&o, 0, sizeof o);
		o.icons = icon_list(im, get_val(d, "icons"), count);
		EXT_B(d, &o, exclusive);
		EXT_B(d, &o, icon_only);
		EXT_ENUM(d, &o, size, parse_control_size);
		bool changed = cui_toggle_group_ex(im->ui, cstr(im, a, 0, "toggle_group"), labels, count, box->values, &o);
		Array values = bool_array_result(box->values, count);
		Dictionary r = res_changed("value", values, changed);
		r["values"] = values;
		return r;
	});

	out.emplace_back("wheel_picker", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		String id = sarg(a, 0, "wheel_picker");
		int count = 0;
		const char *const *items = arr_str(im, arg(a, 1, Array()), &count);
		int *idx = istate(im, id + ":index", iarg(a, 2, 0));
		Dictionary d = darg(a, 3);
		cui_wheel_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_I(d, &o, rows);
		EXT_Z(d, &o, width);
		EXT_B(d, &o, loop);
		EXT_B(d, &o, join_left);
		EXT_B(d, &o, join_right);
		bool changed = cui_wheel_picker_ex(im->ui, cstr(im, a, 0, "wheel_picker"), items, count, idx, &o);
		return res_changed("index", *idx, changed);
	});
}

} // namespace

CUI_EXT_REGISTER(build_forms)

} // namespace cui_ext
} // namespace godot

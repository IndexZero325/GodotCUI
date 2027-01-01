#include "cui_ext.h"

#include <godot_cpp/variant/color.hpp>
#include <godot_cpp/variant/packed_float32_array.hpp>
#include <godot_cpp/variant/packed_float64_array.hpp>
#include <godot_cpp/variant/vector2.hpp>
#include <godot_cpp/variant/vector3.hpp>
#include <godot_cpp/variant/vector4.hpp>

#include <algorithm>
#include <chrono>
#include <cstring>
#include <memory>
#include <string>
#include <vector>

namespace godot {
namespace cui_ext {

namespace {

constexpr size_t kDefaultLogLineCap = 512;
constexpr size_t kDefaultLogTextCap = 128 * 1024;

struct LogHolder {
	std::vector<cui_log_line> lines;
	std::vector<char> text;
	cui_log_buffer buf;
	bool manual_now = false;
	std::chrono::steady_clock::time_point t0 = std::chrono::steady_clock::now();
};

LogHolder *log_holder(CuiView::Impl *im, const String &id, int line_cap = (int)kDefaultLogLineCap,
		size_t text_cap = kDefaultLogTextCap, bool *created = nullptr) {
	if (!im) return nullptr;
	if (line_cap < 1) line_cap = 1;
	if (line_cap > 1048576) line_cap = 1048576;
	if (text_cap < 64) text_cap = 64;
	if (text_cap > 64 * 1024 * 1024) text_cap = 64 * 1024 * 1024;
	std::string key = "cui_log_holder:" + to_std(id);
	if (created) *created = im->ext_structs.find(key) == im->ext_structs.end();
	return ext_make<LogHolder>(im, key, [line_cap, text_cap]() {
		auto h = std::make_shared<LogHolder>();
		h->lines.assign((size_t)line_cap, cui_log_line{});
		h->text.assign(text_cap, 0);
		std::memset(&h->buf, 0, sizeof(cui_log_buffer));
		cui_log_init(&h->buf, h->lines.data(), (int)h->lines.size(), h->text.data(), h->text.size());
		return h;
	});
}

void log_update_now(LogHolder *h, const Dictionary &d) {
	if (!h) return;
	if (has_key(d, "now")) {
		Variant nv = get_val(d, "now");
		if (nv.get_type() != Variant::NIL) {
			h->buf.now = (double)nv;
			h->manual_now = true;
			return;
		}
	}
	if (!h->manual_now) {
		h->buf.now = std::chrono::duration<double>(std::chrono::steady_clock::now() - h->t0).count();
	}
}

int log_level_from(const Variant &v, int def = CUI_LOG_INFO) {
	int lv = named_enum(v, def, {
		{ "trace", CUI_LOG_TRACE }, { "debug", CUI_LOG_DEBUG }, { "info", CUI_LOG_INFO },
		{ "warn", CUI_LOG_WARN }, { "warning", CUI_LOG_WARN }, { "error", CUI_LOG_ERROR },
	});
	if (lv < 0) lv = 0;
	if (lv >= CUI_LOG_LEVEL_COUNT) lv = CUI_LOG_LEVEL_COUNT - 1;
	return lv;
}

Dictionary log_info_dict(const cui_log_buffer *b, bool created = false) {
	Dictionary d;
	if (!b) {
		d["count"] = 0;
		d["line_cap"] = 0;
		d["text_cap"] = 0;
		d["total"] = 0;
		d["now"] = 0.0;
		d["created"] = created;
		return d;
	}
	d["count"] = b->count;
	d["first"] = b->first;
	d["line_cap"] = b->line_cap;
	d["text_cap"] = (int64_t)b->text_cap;
	d["total"] = (int64_t)b->total;
	d["now"] = b->now;
	d["created"] = created;
	Array lc;
	for (int k = 0; k < CUI_LOG_LEVEL_COUNT; k++) lc.append(b->level_count[k]);
	d["level_count"] = lc;
	return d;
}

String prop_state_key(const String &def_key, const Dictionary &d, const char *suffix) {
	String base = def_key;
	if (has_key(d, "key")) {
		Variant kv = get_val(d, "key");
		if (kv.get_type() != Variant::NIL) base = String(kv);
	}
	return base + String::utf8(suffix);
}

void fill_prop_opts(CuiView::Impl *im, const Dictionary &d, cui_prop_opts *o) {
	std::memset(o, 0, sizeof(cui_prop_opts));
	EXT_F(d, o, min);
	EXT_F(d, o, max);
	EXT_F(d, o, step);
	EXT_SN(im, d, o, format);
	EXT_SN(im, d, o, suffix);
	EXT_SN(im, d, o, placeholder);
	EXT_SN(im, d, o, tooltip);
	EXT_B(d, o, disabled);
	EXT_B(d, o, checkbox);
}

std::vector<float> initial_floats(const Variant &v) {
	std::vector<float> out;
	if (v.get_type() == Variant::ARRAY) {
		Array a = v;
		for (int i = 0; i < a.size(); i++) out.push_back((float)(double)a[i]);
	} else if (v.get_type() == Variant::PACKED_FLOAT32_ARRAY) {
		PackedFloat32Array a = v;
		for (int i = 0; i < a.size(); i++) out.push_back(a[i]);
	} else if (v.get_type() == Variant::PACKED_FLOAT64_ARRAY) {
		PackedFloat64Array a = v;
		for (int i = 0; i < a.size(); i++) out.push_back((float)a[i]);
	} else if (v.get_type() == Variant::VECTOR2) {
		Vector2 p = v;
		out.push_back(p.x); out.push_back(p.y);
	} else if (v.get_type() == Variant::VECTOR3) {
		Vector3 p = v;
		out.push_back(p.x); out.push_back(p.y); out.push_back(p.z);
	} else if (v.get_type() == Variant::VECTOR4) {
		Vector4 p = v;
		out.push_back(p.x); out.push_back(p.y); out.push_back(p.z); out.push_back(p.w);
	}
	return out;
}

Variant log_append_safe(CuiView::Impl *im, const Array &a) {
	if (!im) return Variant();
	String id = sarg(a, 0, "log");
	int level = log_level_from(arg(a, 1, CUI_LOG_INFO));
	Dictionary d = darg(a, 3);
	LogHolder *h = log_holder(im, id);
	if (!h) return Variant();
	log_update_now(h, d);
	const char *txt = cstr(im, a, 2, "");
	cui_log_append(&h->buf, (cui_log_level)level, "%s", txt);
	return log_info_dict(&h->buf);
}

void build_inspector_props_log(RegList &out) {
	const std::string cat = "属性检查与日志";

	out.emplace_back("inspector_begin", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return false;
		Dictionary d = darg(a, 1);
		cui_inspector_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_Z(d, &o, width);
		EXT_F(d, &o, label_width);
		bool ret = cui_inspector_begin_ex(im->ui, cstr(im, a, 0, "inspector"), &o);
		if (ret) push_scope(im, "inspector", [](cui_ctx *u) { cui_inspector_end(u); });
		return ret;
	});

	out.emplace_back("inspector_end", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im)) return false;
		if (!pop_scope(im, "inspector")) return false;
		cui_inspector_end(im->ui);
		return true;
	});

	out.emplace_back("inspector_group", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return false;
		String title = sarg(a, 0, "Group");
		Dictionary d;
		bool init_open = true;
		if (arg(a, 1, Variant()).get_type() == Variant::DICTIONARY) {
			d = darg(a, 1);
		} else {
			Variant ov = arg(a, 1, true);
			init_open = ov.get_type() == Variant::NIL ? true : (bool)ov;
			d = darg(a, 2);
		}
		bool foldable = opt_bool(d, "foldable", true);
		bool *op = foldable ? bstate(im, prop_state_key(title, d, ":open"), init_open) : nullptr;
		return cui_inspector_group(im->ui, im->strings.intern(to_std(title)), op);
	});

	out.emplace_back("prop_bool", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		String label = sarg(a, 0, "Bool");
		Dictionary d = darg(a, 2);
		Variant bv = arg(a, 1, false);
		bool init_v = bv.get_type() != Variant::NIL && (bool)bv;
		bool *v = bstate(im, prop_state_key(label, d, ":value"), init_v);
		cui_prop_opts o;
		fill_prop_opts(im, d, &o);
		bool changed = cui_prop_bool_ex(im->ui, im->strings.intern(to_std(label)), v, &o);
		Dictionary r = res_changed("value", *v, changed);
		return r;
	});

	out.emplace_back("prop_color", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		String label = sarg(a, 0, "Color");
		Dictionary d = darg(a, 2);
		cui_color defc = { 255, 255, 255, 255 };
		cui_color init_c = acolor(arg(a, 1, Color(1.0f, 1.0f, 1.0f, 1.0f)), defc);
		cui_color *c = ext_obj<cui_color>(im, to_std(prop_state_key(label, d, ":value")), init_c);
		cui_prop_opts o;
		fill_prop_opts(im, d, &o);
		bool changed = cui_prop_color_ex(im->ui, im->strings.intern(to_std(label)), c, &o);
		Color col = from_cui_color(*c);
		Dictionary r = res_changed("value", col, changed);
		r["color"] = col;
		return r;
	});

	out.emplace_back("prop_enum", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		String label = sarg(a, 0, "Enum");
		Dictionary d;
		int init_idx = 0;
		if (arg(a, 2, Variant()).get_type() == Variant::DICTIONARY) {
			d = darg(a, 2);
		} else {
			init_idx = iarg(a, 2, 0);
			d = darg(a, 3);
		}
		int count = 0;
		const char *const *items = arr_str(im, arg(a, 1, Array()), &count);
		int *idx = istate(im, prop_state_key(label, d, ":value"), init_idx);
		cui_prop_opts o;
		fill_prop_opts(im, d, &o);
		bool changed = cui_prop_enum_ex(im->ui, im->strings.intern(to_std(label)), items, count, idx, &o);
		Dictionary r = res_changed("value", *idx, changed);
		r["index"] = *idx;
		return r;
	});

	out.emplace_back("prop_float", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		String label = sarg(a, 0, "Float");
		Dictionary d = darg(a, 2);
		Variant fv = arg(a, 1, 0.0);
		float init_v = fv.get_type() == Variant::NIL ? 0.0f : (float)(double)fv;
		float *v = fstate(im, prop_state_key(label, d, ":value"), init_v);
		cui_prop_opts o;
		fill_prop_opts(im, d, &o);
		bool changed = cui_prop_float_ex(im->ui, im->strings.intern(to_std(label)), v, &o);
		return res_changed("value", *v, changed);
	});

	out.emplace_back("prop_int", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		String label = sarg(a, 0, "Int");
		Dictionary d = darg(a, 2);
		Variant iv = arg(a, 1, 0);
		int init_v = iv.get_type() == Variant::NIL ? 0 : (int)(int64_t)iv;
		int *v = istate(im, prop_state_key(label, d, ":value"), init_v);
		cui_prop_opts o;
		fill_prop_opts(im, d, &o);
		bool changed = cui_prop_int_ex(im->ui, im->strings.intern(to_std(label)), v, &o);
		return res_changed("value", *v, changed);
	});

	out.emplace_back("prop_text", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		String label = sarg(a, 0, "Text");
		Dictionary d = darg(a, 2);
		String init_txt = has_key(d, "text") ? String(d.get("text", "")) : sarg(a, 1, "");
		size_t cap = (size_t)std::max(2, std::min(opt_int(d, "cap", 4096), 1048576));
		String skey = prop_state_key(label, d, ":text");
		size_t actual = 0;
		char *buf = tstate(im, skey, cap, init_txt, &actual);
		cui_prop_opts o;
		fill_prop_opts(im, d, &o);
		bool changed = cui_prop_text_ex(im->ui, im->strings.intern(to_std(label)), buf, actual, &o);
		String cur = tstate_str(im, skey);
		Dictionary r = res_changed("text", cur, changed);
		r["value"] = cur;
		return r;
	});

	out.emplace_back("prop_vec", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		String label = sarg(a, 0, "Vec");
		Dictionary d;
		int comp = 0;
		if (arg(a, 2, Variant()).get_type() == Variant::DICTIONARY) {
			d = darg(a, 2);
		} else {
			comp = iarg(a, 2, 0);
			d = darg(a, 3);
		}
		std::vector<float> init_vals = initial_floats(arg(a, 1, Array()));
		if (comp < 1) comp = init_vals.empty() ? 3 : (int)init_vals.size();
		if (comp < 1) comp = 1;
		if (comp > 4) comp = 4;
		String skey = prop_state_key(label, d, ":value");
		auto *vec = ext_make<std::vector<float>>(im, to_std(skey), [&init_vals, comp]() {
			auto v = std::make_shared<std::vector<float>>((size_t)comp, 0.0f);
			for (int k = 0; k < comp; k++) {
				(*v)[(size_t)k] = k < (int)init_vals.size() ? init_vals[(size_t)k] : 0.0f;
			}
			return v;
		});
		int n = vec ? (int)vec->size() : 0;
		if (n < 1 || n > 4) return Variant();
		cui_prop_opts o;
		fill_prop_opts(im, d, &o);
		bool changed = cui_prop_vec_ex(im->ui, im->strings.intern(to_std(label)), vec->data(), n, &o);
		Array arr;
		for (int k = 0; k < n; k++) arr.append((*vec)[(size_t)k]);
		Dictionary r = res_changed("value", arr, changed);
		r["values"] = arr;
		r["components"] = n;
		return r;
	});

	out.emplace_back("log_init", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!im) return Variant();
		Dictionary d = darg(a, 1);
		int line_cap = opt_int(d, "line_cap", (int)kDefaultLogLineCap);
		size_t text_cap = (size_t)opt_int(d, "text_cap", (int)kDefaultLogTextCap);
		bool created = false;
		LogHolder *h = log_holder(im, sarg(a, 0, "log"), line_cap, text_cap, &created);
		if (!h) return Variant();
		if (has_key(d, "now")) log_update_now(h, d);
		return log_info_dict(&h->buf, created);
	});

	out.emplace_back("log_append", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		return log_append_safe(im, a);
	});

	out.emplace_back("log_appendv", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		return log_append_safe(im, a);
	});

	out.emplace_back("log_append_text", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!im) return Variant();
		String id = sarg(a, 0, "log");
		int level = log_level_from(arg(a, 1, CUI_LOG_INFO));
		LogHolder *h = log_holder(im, id);
		if (!h) return Variant();
		Dictionary d = darg(a, 5);
		log_update_now(h, d);
		Variant tv = arg(a, 2, Variant());
		double t = h->buf.now;
		String text;
		int len_arg = -1;
		if (tv.get_type() == Variant::STRING || tv.get_type() == Variant::STRING_NAME) {
			text = String(tv);
			len_arg = iarg(a, 3, -1);
		} else {
			if (tv.get_type() != Variant::NIL) t = (double)tv;
			text = sarg(a, 3, "");
			len_arg = iarg(a, 4, -1);
		}
		CharString cs = text.utf8();
		int blen = (int)std::strlen(cs.get_data());
		int n = (len_arg < 0 || len_arg > blen) ? blen : len_arg;
		cui_log_append_text(&h->buf, (cui_log_level)level, t, cs.get_data(), n);
		return log_info_dict(&h->buf);
	});

	out.emplace_back("log_clear", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!im) return Variant();
		LogHolder *h = log_holder(im, sarg(a, 0, "log"));
		if (!h) return Variant();
		cui_log_clear(&h->buf);
		return log_info_dict(&h->buf);
	});

	out.emplace_back("log_get", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!im) return Variant();
		LogHolder *h = log_holder(im, sarg(a, 0, "log"));
		if (!h) return Variant();
		int idx = iarg(a, 1, 0);
		const char *txt = nullptr;
		const cui_log_line *l = cui_log_get(&h->buf, idx, &txt);
		if (!l) return Variant();
		static const char *const names[CUI_LOG_LEVEL_COUNT] = { "trace", "debug", "info", "warn", "error" };
		int lv = l->level < CUI_LOG_LEVEL_COUNT ? l->level : CUI_LOG_INFO;
		Dictionary d;
		d["index"] = idx;
		d["seq"] = (int64_t)(h->buf.total - (uint64_t)h->buf.count + (uint64_t)idx);
		d["level"] = lv;
		d["level_name"] = String::utf8(names[lv]);
		d["time"] = l->time;
		d["len"] = (int)l->len;
		d["text"] = txt ? String::utf8(txt, (int)l->len) : String();
		d["count"] = h->buf.count;
		d["total"] = (int64_t)h->buf.total;
		return d;
	});

	out.emplace_back("log_view", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		String view_id = sarg(a, 0, "log");
		String log_id = view_id;
		Dictionary d;
		if (arg(a, 1, Variant()).get_type() == Variant::DICTIONARY || arg(a, 1, Variant()).get_type() == Variant::NIL) {
			d = darg(a, 1);
		} else {
			log_id = sarg(a, 1, view_id);
			d = darg(a, 2);
		}
		LogHolder *h = log_holder(im, log_id);
		if (!h) return false;
		cui_log_view_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_Z(d, &o, width);
		EXT_F(d, &o, height);
		EXT_B(d, &o, timestamps);
		EXT_B(d, &o, no_toolbar);
		EXT_F(d, &o, size);
		cui_log_view_ex(im->ui, im->strings.intern(to_std(view_id)), &h->buf, &o);
		return true;
	});
}

} // namespace

CUI_EXT_REGISTER(build_inspector_props_log)

} // namespace cui_ext
} // namespace godot

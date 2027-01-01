#include "cui_ext.h"

#include <algorithm>
#include <cstring>
#include <memory>
#include <string>
#include <vector>

namespace godot {
namespace cui_ext {

namespace {

const cui_color NO_COLOR = { 0, 0, 0, 0 };

Dictionary as_dict(const Variant &v) {
	return v.get_type() == Variant::DICTIONARY ? Dictionary(v) : Dictionary();
}

Array as_arr(const Variant &v) {
	return v.get_type() == Variant::ARRAY ? Array(v) : Array();
}

double opt_dbl(const Dictionary &d, const char *key, double def = 0.0) {
	if (!has_key(d, key)) return def;
	Variant v = get_val(d, key);
	if (v.get_type() == Variant::NIL) return def;
	return (double)v;
}

cui_color opt_col(const Dictionary &d, const char *key, cui_color def = NO_COLOR) {
	if (!has_key(d, key)) return def;
	return acolor(get_val(d, key), def);
}

int opt_curve_mode(const Dictionary &d) {
	if (!has_key(d, "mode")) return CUI_CURVE_SMOOTH;
	return named_enum(get_val(d, "mode"), CUI_CURVE_SMOOTH, {
		{ "smooth", CUI_CURVE_SMOOTH },
		{ "free", CUI_CURVE_FREE },
		{ "linear", CUI_CURVE_LINEAR },
		{ "step", CUI_CURVE_STEP },
	});
}

cui_date adate(const Variant &v) {
	if (v.get_type() == Variant::DICTIONARY) {
		Dictionary d = v;
		if (has_key(d, "year")) return parse_cui_date(d);
		return cui_date_today();
	}
	if (v.get_type() == Variant::ARRAY) {
		Array a = v;
		if (a.size() >= 3) return cui_date{ (int)(int64_t)a[0], (int)(int64_t)a[1], (int)(int64_t)a[2] };
	}
	if (v.get_type() == Variant::STRING || v.get_type() == Variant::STRING_NAME) {
		PackedStringArray parts = String(v).split("-");
		if (parts.size() >= 3) return cui_date{ (int)parts[0].to_int(), (int)parts[1].to_int(), (int)parts[2].to_int() };
	}
	return cui_date_today();
}

template <typename T, typename Factory>
T *ext_model(CuiView::Impl *im, const std::string &key, bool reset, Factory factory) {
	if (reset) im->ext_structs.erase(key);
	return ext_make<T>(im, key, factory);
}

int axis_units_enum(const Variant &v, int def) {
	return named_enum(v, def, { { "number", CUI_AXIS_NUMBER }, { "hours", CUI_AXIS_HOURS } });
}

int gauge_style_enum(const Variant &v, int def) {
	return named_enum(v, def, { { "auto", CUI_GAUGE_AUTO }, { "arc", CUI_GAUGE_ARC }, { "segments", CUI_GAUGE_SEGMENTS }, { "ring", CUI_GAUGE_RING } });
}

int timeline_ruler_enum(const Variant &v, int def) {
	return named_enum(v, def, { { "frames", CUI_TIMELINE_FRAMES }, { "seconds", CUI_TIMELINE_SECONDS }, { "timecode", CUI_TIMELINE_TIMECODE } });
}

const float *f32_buf(CuiView::Impl *im, const Variant &v, int need, int *src_count = nullptr) {
	int n = 0;
	const float *src = arr_f32(im, v, &n);
	if (src_count) *src_count = n;
	int cap = std::max(need, n);
	if (cap <= 0) return nullptr;
	float *dst = arena_vec<float>(im, (size_t)cap);
	if (n > 0) std::memcpy(dst, src, sizeof(float) * (size_t)std::min(n, cap));
	return dst;
}

cui_viz_item *make_viz_items(CuiView::Impl *im, const Variant &v, int *out_n) {
	Array arr = as_arr(v);
	int n = arr.size();
	cui_viz_item *items = arena_vec<cui_viz_item>(im, (size_t)n);
	for (int i = 0; i < n; i++) {
		Dictionary d = as_dict(arr[i]);
		std::memset(&items[i], 0, sizeof(cui_viz_item));
		items[i].label = cstr_opt(im, d, "label", "");
		items[i].value = opt_float(d, "value", 0.0f);
		items[i].color = opt_col(d, "color");
	}
	*out_n = n;
	return items;
}

cui_series *make_series(CuiView::Impl *im, const Variant &v, int *out_n) {
	Array arr = as_arr(v);
	int n = arr.size();
	cui_series *ss = arena_vec<cui_series>(im, (size_t)n);
	for (int i = 0; i < n; i++) {
		Dictionary d = as_dict(arr[i]);
		std::memset(&ss[i], 0, sizeof(cui_series));
		ss[i].name = cstr_opt(im, d, "name", nullptr);
		int vc = 0;
		ss[i].values = arr_f32(im, has_key(d, "values") ? get_val(d, "values") : Variant(Array()), &vc);
		ss[i].count = vc;
		ss[i].color = opt_col(d, "color");
	}
	*out_n = n;
	return ss;
}

const cui_chart_annotation *make_annotations(CuiView::Impl *im, const Variant &v, int *out_n) {
	Array arr = as_arr(v);
	int n = arr.size();
	cui_chart_annotation *aa = arena_vec<cui_chart_annotation>(im, (size_t)n);
	for (int i = 0; i < n; i++) {
		Dictionary d = as_dict(arr[i]);
		std::memset(&aa[i], 0, sizeof(cui_chart_annotation));
		aa[i].kind = (cui_annotation_kind)named_enum(d.get("kind", 0), CUI_ANNOTATION_X, {
			{ "x", CUI_ANNOTATION_X }, { "y", CUI_ANNOTATION_Y }, { "point", CUI_ANNOTATION_POINT }
		});
		aa[i].x = opt_dbl(d, "x", 0.0);
		aa[i].y = opt_dbl(d, "y", 0.0);
		aa[i].label = cstr_opt(im, d, "label", nullptr);
		aa[i].detail = cstr_opt(im, d, "detail", nullptr);
		aa[i].accent = opt_bool(d, "accent", false);
		aa[i].color = opt_col(d, "color");
	}
	*out_n = n;
	return aa;
}

void fill_chart_opts(CuiView::Impl *im, const Dictionary &d, cui_chart_opts *o) {
	std::memset(o, 0, sizeof *o);
	EXT_Z(d, o, width);
	EXT_F(d, o, height);
	if (has_key(d, "labels")) {
		int lc = 0;
		o->labels = arr_str(im, get_val(d, "labels"), &lc);
		o->label_count = lc;
	}
	EXT_B(d, o, area);
	EXT_B(d, o, no_grid);
	EXT_B(d, o, no_legend);
	EXT_B(d, o, stacked);
	EXT_B(d, o, smooth);
	EXT_SN(im, d, o, format);
	EXT_F(d, o, min);
	EXT_F(d, o, max);
	if (has_key(d, "annotations")) {
		int ac = 0;
		o->annotations = make_annotations(im, get_val(d, "annotations"), &ac);
		o->annotation_count = ac;
	}
	EXT_B(d, o, dither);
	o->x_min = opt_dbl(d, "x_min", 0.0);
	o->x_max = opt_dbl(d, "x_max", 0.0);
}

cui_curve_key key_from_dict(const Dictionary &d) {
	cui_curve_key k;
	std::memset(&k, 0, sizeof k);
	k.x = opt_float(d, "x", 0.0f);
	k.y = opt_float(d, "y", 0.0f);
	k.in_dx = opt_float(d, "in_dx", 0.0f);
	k.in_dy = opt_float(d, "in_dy", 0.0f);
	k.out_dx = opt_float(d, "out_dx", 0.0f);
	k.out_dy = opt_float(d, "out_dy", 0.0f);
	k.mode = (uint8_t)opt_curve_mode(d);
	return k;
}

Dictionary key_to_dict(const cui_curve_key &k) {
	Dictionary d;
	d["x"] = k.x;
	d["y"] = k.y;
	d["in_dx"] = k.in_dx;
	d["in_dy"] = k.in_dy;
	d["out_dx"] = k.out_dx;
	d["out_dy"] = k.out_dy;
	d["mode"] = (int)k.mode;
	return d;
}

int fill_curve_keys(const Array &arr, cui_curve_key *dst, int cap) {
	int n = std::min((int)arr.size(), cap);
	for (int i = 0; i < n; i++) dst[i] = key_from_dict(as_dict(arr[i]));
	return n;
}

Array keys_to_array(const cui_curve_key *keys, int n) {
	Array out;
	for (int i = 0; i < n; i++) out.push_back(key_to_dict(keys[i]));
	return out;
}

struct CurveModel {
	std::vector<cui_curve_key> keys;
	int count = 0;
};

struct GradientModel {
	std::vector<cui_gradient_stop> stops;
	int count = 0;
};

struct HistSelModel {
	double s0 = 0.0;
	double s1 = 0.0;
};

struct TlSlot {
	std::vector<cui_curve_key> keys;
	std::unique_ptr<bool[]> sel;
	std::vector<cui_timeline_clip> clips;
	std::vector<std::string> clip_names;
	explicit TlSlot(int kc, int cc)
			: keys((size_t)kc), sel(new bool[(size_t)std::max(1, kc)]()), clips((size_t)cc), clip_names((size_t)cc) {
	}
};

struct TimelineModel {
	std::vector<std::shared_ptr<TlSlot>> slots;
	std::vector<cui_timeline_track> tracks;
	std::vector<std::string> names;
	std::vector<std::string> icons;
	cui_timeline_view view = { 0.0f, 0.0f, 0.0f };
	float time = 0.0f;
	float in = 0.0f;
	float out = 0.0f;
	int current_track = -1;
	int current_key = -1;
};

TimelineModel make_timeline_model(const Array &ta, const Dictionary &d) {
	TimelineModel m;
	int nt = ta.size();
	m.tracks.resize((size_t)nt);
	m.names.resize((size_t)nt);
	m.icons.resize((size_t)nt);
	int key_cap = std::min(65536, std::max(16, opt_int(d, "key_capacity", 64)));
	int clip_cap = std::min(65536, std::max(8, opt_int(d, "clip_capacity", 32)));
	m.time = opt_float(d, "time", 0.0f);
	m.in = opt_float(d, "in", 0.0f);
	m.out = opt_float(d, "out", 0.0f);
	if (has_key(d, "view")) {
		Dictionary vd = as_dict(get_val(d, "view"));
		m.view.start = opt_float(vd, "start", 0.0f);
		m.view.end = opt_float(vd, "end", 0.0f);
		m.view.scroll = opt_float(vd, "scroll", 0.0f);
	}
	for (int i = 0; i < nt; i++) {
		Dictionary td = as_dict(ta[i]);
		m.names[i] = to_std(String(td.get("name", "Track")));
		m.icons[i] = has_key(td, "icon") ? to_std(String(get_val(td, "icon"))) : "";
		Array ka = as_arr(td.get("keys", Array()));
		Array ca = as_arr(td.get("clips", Array()));
		int kc = (int)std::min<int64_t>(65536, std::max<int64_t>(key_cap, (int64_t)ka.size() + 16));
		int cc = (int)std::min<int64_t>(65536, std::max<int64_t>(clip_cap, (int64_t)ca.size()));
		auto slot = std::make_shared<TlSlot>(kc, cc);
		int kn = fill_curve_keys(ka, slot->keys.data(), kc);
		for (int j = 0; j < cc; j++) {
			Dictionary cd = j < ca.size() ? as_dict(ca[j]) : Dictionary();
			cui_timeline_clip &cl = slot->clips[(size_t)j];
			std::memset(&cl, 0, sizeof cl);
			cl.start = opt_float(cd, "start", 0.0f);
			cl.end = opt_float(cd, "end", cl.start + 1.0f);
			if (cl.end <= cl.start) cl.end = cl.start + 0.1f;
			cl.offset = opt_float(cd, "offset", 0.0f);
			cl.selected = opt_bool(cd, "selected", false);
			slot->clip_names[(size_t)j] = to_std(String(cd.get("name", "")));
			cl.name = slot->clip_names[(size_t)j].c_str();
		}
		m.slots.push_back(slot);

		cui_timeline_track &tr = m.tracks[(size_t)i];
		std::memset(&tr, 0, sizeof tr);
		tr.name = m.names[(size_t)i].c_str();
		tr.icon = m.icons[(size_t)i].empty() ? nullptr : m.icons[(size_t)i].c_str();
		tr.depth = opt_int(td, "depth", 0);
		tr.collapsed = opt_bool(td, "collapsed", false);
		tr.muted = opt_bool(td, "muted", false);
		tr.locked = opt_bool(td, "locked", false);
		tr.color = (uint8_t)std::max(0, std::min(6, opt_int(td, "color", 0)));
		tr.keys = slot->keys.data();
		tr.key_count = kn;
		tr.key_capacity = kc;
		tr.key_selected = slot->sel.get();
		tr.clips = slot->clips.data();
		tr.clip_count = std::min(cc, (int)ca.size());
	}
	return m;
}

void build_charts(RegList &out) {
	const std::string cat = "图表与可视化";

	out.emplace_back("line_chart", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		int n = 0;
		cui_series *ss = make_series(im, arg(a, 1, Array()), &n);
		cui_chart_opts o;
		fill_chart_opts(im, darg(a, 2), &o);
		cui_line_chart_ex(im->ui, cstr(im, a, 0, "line_chart"), ss, n, &o);
		return true;
	});

	out.emplace_back("bar_chart", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		int n = 0;
		cui_series *ss = make_series(im, arg(a, 1, Array()), &n);
		cui_chart_opts o;
		fill_chart_opts(im, darg(a, 2), &o);
		cui_bar_chart_ex(im->ui, cstr(im, a, 0, "bar_chart"), ss, n, &o);
		return true;
	});

	out.emplace_back("donut_chart", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		int count = 0;
		const float *vals = arr_f32(im, arg(a, 1, Array()), &count);
		const char *const *labels = nullptr;
		Variant lv = arg(a, 2, Variant());
		if (lv.get_type() != Variant::NIL && count > 0) {
			int lc = 0;
			const char *const *src = arr_str(im, lv, &lc);
			const char **buf = arena_vec<const char *>(im, (size_t)count);
			for (int i = 0; i < count; i++) buf[i] = (i < lc && src && src[i]) ? src[i] : "";
			labels = buf;
		}
		cui_chart_opts o;
		fill_chart_opts(im, darg(a, 3), &o);
		cui_donut_chart_ex(im->ui, cstr(im, a, 0, "donut_chart"), vals, labels, count, &o);
		return true;
	});

	out.emplace_back("sparkline", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		int n = 0;
		const float *vals = arr_f32(im, arg(a, 0, Array()), &n);
		cui_size w = asize(arg(a, 1, 120), cui_size{ CUI_SIZE_FIXED, 120.0f });
		float h = farg(a, 2, 32.0f);
		cui_color c = acolor(arg(a, 3, Variant()), NO_COLOR);
		cui_sparkline(im->ui, vals, n, w, h, c);
		return true;
	});

	out.emplace_back("radar_chart", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		int n = 0, na = 0;
		cui_series *ss = make_series(im, arg(a, 1, Array()), &n);
		const char *const *axes = arr_str(im, arg(a, 2, Array()), &na);
		Dictionary d = darg(a, 3);
		cui_radar_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_F(d, &o, size);
		EXT_F(d, &o, max);
		EXT_SN(im, d, &o, format);
		EXT_B(d, &o, no_legend);
		return cui_radar_chart_ex(im->ui, cstr(im, a, 0, "radar"), ss, n, axes, na, &o);
	});

	out.emplace_back("scatter_chart", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		Array arr = as_arr(arg(a, 1, Array()));
		int n = arr.size();
		cui_scatter_series *ss = arena_vec<cui_scatter_series>(im, (size_t)n);
		for (int i = 0; i < n; i++) {
			Dictionary d = as_dict(arr[i]);
			std::memset(&ss[i], 0, sizeof(cui_scatter_series));
			ss[i].name = cstr_opt(im, d, "name", nullptr);
			int pc = 0;
			ss[i].points = arr_vec2(im, d.get("points", Array()), &pc);
			ss[i].count = pc;
			if (has_key(d, "sizes")) {
				int sc = 0;
				const float *sz = arr_f32(im, get_val(d, "sizes"), &sc);
				ss[i].sizes = (sc >= pc) ? sz : f32_buf(im, get_val(d, "sizes"), pc);
			}
			ss[i].color = opt_col(d, "color");
		}
		Dictionary d = darg(a, 2);
		cui_scatter_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_Z(d, &o, width);
		EXT_F(d, &o, height);
		EXT_SN(im, d, &o, x_label);
		EXT_SN(im, d, &o, y_label);
		EXT_SN(im, d, &o, x_format);
		EXT_SN(im, d, &o, y_format);
		EXT_B(d, &o, no_legend);
		return cui_scatter_chart_ex(im->ui, cstr(im, a, 0, "scatter"), ss, n, &o);
	});

	out.emplace_back("candlestick", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		Array arr = as_arr(arg(a, 1, Array()));
		int n = arr.size();
		cui_candle *cs = arena_vec<cui_candle>(im, (size_t)n);
		for (int i = 0; i < n; i++) {
			Dictionary d = as_dict(arr[i]);
			cs[i].open = opt_float(d, "open", 0.0f);
			cs[i].high = opt_float(d, "high", cs[i].open);
			cs[i].low = opt_float(d, "low", cs[i].open);
			cs[i].close = opt_float(d, "close", cs[i].open);
			cs[i].volume = opt_float(d, "volume", 0.0f);
		}
		Dictionary d = darg(a, 2);
		cui_candlestick_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_Z(d, &o, width);
		EXT_F(d, &o, height);
		if (has_key(d, "labels")) {
			int lc = 0;
			const char *const *src = arr_str(im, get_val(d, "labels"), &lc);
			const char **buf = arena_vec<const char *>(im, (size_t)n);
			for (int i = 0; i < std::min(lc, n); i++) buf[i] = src[i];
			o.labels = buf;
		}
		EXT_SN(im, d, &o, format);
		if (has_key(d, "overlays")) {
			int oc = 0;
			o.overlays = make_series(im, get_val(d, "overlays"), &oc);
			o.overlay_count = std::min(4, oc);
		}
		EXT_B(d, &o, no_volume);
		EXT_B(d, &o, ohlc);
		EXT_C(d, &o, up);
		EXT_C(d, &o, down);
		return cui_candlestick_ex(im->ui, cstr(im, a, 0, "candlestick"), cs, n, &o);
	});

	out.emplace_back("dot_chart", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		Array arr = as_arr(arg(a, 1, Array()));
		int n = std::min(16, (int)arr.size());
		cui_dot_series *ss = arena_vec<cui_dot_series>(im, (size_t)n);
		int derived = 0;
		int min_vc = 0x7fffffff;
		bool any_vals = false;
		for (int i = 0; i < n; i++) {
			Dictionary d = as_dict(arr[i]);
			std::memset(&ss[i], 0, sizeof(cui_dot_series));
			ss[i].name = cstr_opt(im, d, "name", nullptr);
			int vc = 0;
			ss[i].values = arr_f32(im, d.get("values", Array()), &vc);
			ss[i].accent = opt_bool(d, "accent", false);
			derived = std::max(derived, vc);
			if (ss[i].values && vc > 0) {
				min_vc = std::min(min_vc, vc);
				any_vals = true;
			}
		}
		int req_count = arg(a, 2, Variant()).get_type() == Variant::NIL ? derived : iarg(a, 2, derived);
		int count = any_vals ? std::min(std::max(0, req_count), std::min(min_vc, 1000000)) : 0;
		Dictionary d = darg(a, 3);
		cui_dot_chart_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_Z(d, &o, width);
		EXT_F(d, &o, height);
		o.x_min = opt_dbl(d, "x_min", 0.0);
		o.x_max = opt_dbl(d, "x_max", 0.0);
		EXT_ENUM(d, &o, x_units, axis_units_enum);
		EXT_SN(im, d, &o, x_format);
		o.x_step = opt_dbl(d, "x_step", 0.0);
		EXT_F(d, &o, min);
		EXT_F(d, &o, max);
		EXT_SN(im, d, &o, format);
		EXT_SN(im, d, &o, unit);
		EXT_F(d, &o, pitch);
		EXT_B(d, &o, no_grid);
		EXT_B(d, &o, no_axis);
		EXT_B(d, &o, no_readout);
		if (has_key(d, "annotations")) {
			int ac = 0;
			o.annotations = make_annotations(im, get_val(d, "annotations"), &ac);
			o.annotation_count = ac;
		}
		cui_dot_chart_result r = cui_dot_chart_ex(im->ui, cstr(im, a, 0, "dot_chart"), ss, n, count, &o);
		Dictionary res;
		res["hovered"] = r.hovered;
		res["x"] = r.x;
		res["value"] = r.value;
		res["clicked"] = r.clicked;
		return res;
	});

	out.emplace_back("gauge", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		cui_gauge(im->ui, cstr(im, a, 0, "gauge"), farg(a, 1, 0.5f), farg(a, 2, 140.0f));
		return true;
	});

	out.emplace_back("radial_gauge", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		Dictionary d = darg(a, 4);
		cui_radial_gauge_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_SN(im, d, &o, label);
		EXT_SN(im, d, &o, format);
		EXT_SN(im, d, &o, unit);
		EXT_F(d, &o, size);
		EXT_F(d, &o, sweep);
		if (has_key(d, "bands")) {
			Array ba = as_arr(get_val(d, "bands"));
			int bn = std::min(16, (int)ba.size());
			cui_gauge_band *bs = arena_vec<cui_gauge_band>(im, (size_t)bn);
			for (int i = 0; i < bn; i++) {
				Dictionary bd = as_dict(ba[i]);
				bs[i].to = opt_float(bd, "to", 0.0f);
				bs[i].tone = (cui_tone)parse_tone(bd.get("tone", 0), CUI_TONE_NEUTRAL);
				bs[i].name = cstr_opt(im, bd, "name", nullptr);
			}
			o.bands = bs;
			o.band_count = bn;
		}
		EXT_I(d, &o, ticks);
		EXT_F(d, &o, target);
		EXT_B(d, &o, show_target);
		EXT_B(d, &o, no_needle);
		EXT_ENUM(d, &o, style, gauge_style_enum);
		EXT_SN(im, d, &o, detail);
		EXT_C(d, &o, color);
		cui_radial_gauge_ex(im->ui, cstr(im, a, 0, "radial_gauge"), farg(a, 1, 0.0f), farg(a, 2, 0.0f), farg(a, 3, 100.0f), &o);
		return true;
	});

	out.emplace_back("activity_rings", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		int n = 0;
		cui_viz_item *rings = make_viz_items(im, arg(a, 1, Array()), &n);
		Dictionary d = darg(a, 2);
		cui_rings_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_F(d, &o, size);
		EXT_F(d, &o, thickness);
		EXT_SN(im, d, &o, center);
		EXT_SN(im, d, &o, caption);
		EXT_B(d, &o, legend);
		return cui_activity_rings_ex(im->ui, cstr(im, a, 0, "rings"), rings, n, &o);
	});

	out.emplace_back("heatmap", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		int rows = std::max(0, std::min(4096, iarg(a, 2, 0)));
		int cols = std::max(0, std::min(4096, iarg(a, 3, 0)));
		const int64_t max_cells = 1 << 20;
		if ((int64_t)rows * cols > max_cells) {
			rows = (int)std::max<int64_t>(1, (int64_t)rows * max_cells / ((int64_t)rows * cols));
			cols = (int)std::max<int64_t>(0, max_cells / rows);
		}
		const float *vals = f32_buf(im, arg(a, 1, Array()), rows * cols);
		Dictionary d = darg(a, 4);
		cui_heatmap_opts o;
		std::memset(&o, 0, sizeof o);
		if (has_key(d, "row_labels")) {
			int rc = 0;
			const char *const *src = arr_str(im, get_val(d, "row_labels"), &rc);
			const char **buf = arena_vec<const char *>(im, (size_t)rows);
			for (int i = 0; i < std::min(rc, rows); i++) buf[i] = src[i];
			o.row_labels = buf;
		}
		if (has_key(d, "col_labels")) {
			int cc = 0;
			const char *const *src = arr_str(im, get_val(d, "col_labels"), &cc);
			const char **buf = arena_vec<const char *>(im, (size_t)cols);
			for (int i = 0; i < std::min(cc, cols); i++) buf[i] = src[i];
			o.col_labels = buf;
		}
		EXT_F(d, &o, cell);
		EXT_F(d, &o, min);
		EXT_F(d, &o, max);
		EXT_C(d, &o, color);
		EXT_SN(im, d, &o, format);
		EXT_Z(d, &o, width);
		return cui_heatmap_ex(im->ui, cstr(im, a, 0, "heatmap"), vals, rows, cols, &o);
	});

	out.emplace_back("calendar_heatmap", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		int n = 0;
		const float *vals = arr_f32(im, arg(a, 2, Array()), &n);
		Dictionary d = darg(a, 3);
		int days = opt_int(d, "days", n);
		days = std::max(0, std::min(days, n));
		cui_calendar_heatmap_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_F(d, &o, cell);
		EXT_C(d, &o, color);
		EXT_SN(im, d, &o, format);
		EXT_SN(im, d, &o, unit);
		return cui_calendar_heatmap_ex(im->ui, cstr(im, a, 0, "cal_heatmap"), adate(arg(a, 1, Variant())), vals, days, &o);
	});

	out.emplace_back("waffle", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		int n = 0;
		cui_viz_item *items = make_viz_items(im, arg(a, 1, Array()), &n);
		Dictionary d = darg(a, 2);
		cui_waffle_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_F(d, &o, cell);
		EXT_I(d, &o, columns);
		EXT_I(d, &o, rows);
		EXT_SN(im, d, &o, format);
		return cui_waffle_ex(im->ui, cstr(im, a, 0, "waffle"), items, n, &o);
	});

	out.emplace_back("funnel", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		int n = 0;
		cui_viz_item *stages = make_viz_items(im, arg(a, 1, Array()), &n);
		Dictionary d = darg(a, 2);
		cui_funnel_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_Z(d, &o, width);
		EXT_F(d, &o, height);
		EXT_SN(im, d, &o, format);
		EXT_C(d, &o, color);
		return cui_funnel_ex(im->ui, cstr(im, a, 0, "funnel"), stages, n, &o);
	});

	out.emplace_back("sankey", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		int nn = 0, nl = 0;
		const char *const *nodes = arr_str(im, arg(a, 1, Array()), &nn);
		Array la = as_arr(arg(a, 2, Array()));
		nl = la.size();
		cui_sankey_link *links = arena_vec<cui_sankey_link>(im, (size_t)nl);
		for (int i = 0; i < nl; i++) {
			Dictionary ld = as_dict(la[i]);
			links[i].from = opt_int(ld, "from", 0);
			links[i].to = opt_int(ld, "to", 0);
			links[i].value = opt_float(ld, "value", 0.0f);
		}
		Dictionary d = darg(a, 3);
		cui_sankey_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_Z(d, &o, width);
		EXT_F(d, &o, height);
		EXT_SN(im, d, &o, format);
		EXT_F(d, &o, node_width);
		if (has_key(d, "node_colors") && nn > 0) {
			Array ca = as_arr(get_val(d, "node_colors"));
			cui_color *cols = arena_vec<cui_color>(im, (size_t)nn);
			const cui_color def_col = { 120, 150, 240, 255 };
			int cn = std::min((int)ca.size(), nn);
			for (int i = 0; i < nn; i++) cols[i] = (i < cn) ? acolor(ca[i], def_col) : def_col;
			o.node_colors = cols;
		}
		return cui_sankey_ex(im->ui, cstr(im, a, 0, "sankey"), nodes, nn, links, nl, &o);
	});

	out.emplace_back("bar_list", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		int n = 0;
		cui_viz_item *items = make_viz_items(im, arg(a, 1, Array()), &n);
		Dictionary d = darg(a, 2);
		cui_bar_list_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_Z(d, &o, width);
		EXT_SN(im, d, &o, format);
		EXT_I(d, &o, max_rows);
		EXT_B(d, &o, keep_order);
		EXT_C(d, &o, color);
		return cui_bar_list_ex(im->ui, cstr(im, a, 0, "bar_list"), items, n, &o);
	});

	out.emplace_back("split_bar", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		int n = 0;
		cui_viz_item *items = make_viz_items(im, arg(a, 1, Array()), &n);
		Dictionary d = darg(a, 2);
		cui_split_bar_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_Z(d, &o, width);
		EXT_F(d, &o, height);
		EXT_SN(im, d, &o, format);
		EXT_B(d, &o, no_legend);
		return cui_split_bar_ex(im->ui, cstr(im, a, 0, "split_bar"), items, n, &o);
	});

	out.emplace_back("pattern_meter", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		Array pa = as_arr(arg(a, 1, Array()));
		int n = pa.size();
		cui_meter_part *parts = arena_vec<cui_meter_part>(im, (size_t)n);
		for (int i = 0; i < n; i++) {
			Dictionary pd = as_dict(pa[i]);
			std::memset(&parts[i], 0, sizeof(cui_meter_part));
			parts[i].name = cstr_opt(im, pd, "name", "");
			parts[i].value = opt_float(pd, "value", 0.0f);
			parts[i].color = opt_col(pd, "color");
			parts[i].density = opt_float(pd, "density", 0.0f);
		}
		Dictionary d = darg(a, 2);
		cui_pattern_meter_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_F(d, &o, total);
		EXT_SN(im, d, &o, label);
		EXT_SN(im, d, &o, unit);
		EXT_SN(im, d, &o, format);
		EXT_SN(im, d, &o, free_label);
		EXT_B(d, &o, grayscale);
		EXT_B(d, &o, no_legend);
		EXT_F(d, &o, height);
		EXT_Z(d, &o, width);
		return cui_pattern_meter_ex(im->ui, cstr(im, a, 0, "pattern_meter"), parts, n, &o);
	});

	out.emplace_back("flame_graph", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		String sid = sarg(a, 0, "flame");
		std::string idk = to_std(sid);
		Array sa = as_arr(arg(a, 1, Array()));
		int n = sa.size();
		cui_flame_span *spans = arena_vec<cui_flame_span>(im, (size_t)n);
		for (int i = 0; i < n; i++) {
			Dictionary sd = as_dict(sa[i]);
			std::memset(&spans[i], 0, sizeof(cui_flame_span));
			spans[i].name = cstr_opt(im, sd, "name", "");
			spans[i].start = opt_dbl(sd, "start", 0.0);
			spans[i].end = opt_dbl(sd, "end", 0.0);
			spans[i].depth = opt_int(sd, "depth", 0);
			spans[i].color_key = (uint32_t)opt_int(sd, "color_key", 0);
		}
		Dictionary d = darg(a, 2);
		cui_flame_view *view = ext_make<cui_flame_view>(im, idk + ":flame_view", [&]() {
			auto v = std::make_shared<cui_flame_view>();
			v->start = 0; v->end = 0; v->scroll = 0;
			if (has_key(d, "view")) {
				Dictionary vd = as_dict(get_val(d, "view"));
				v->start = opt_dbl(vd, "start", 0.0);
				v->end = opt_dbl(vd, "end", 0.0);
				v->scroll = (float)opt_dbl(vd, "scroll", 0.0);
			}
			return v;
		});
		int *selected = istate(im, sid + ":selected", opt_int(d, "selected", -1));
		cui_flame_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_Z(d, &o, width);
		EXT_F(d, &o, height);
		EXT_F(d, &o, row_height);
		o.min_range = opt_dbl(d, "min_range", 0.0);
		if (has_key(d, "colors")) {
			int cc = 0;
			o.colors = arr_color(im, get_val(d, "colors"), &cc);
			o.color_count = cc;
		}
		o.clock_epoch = opt_dbl(d, "clock_epoch", 0.0);
		EXT_B(d, &o, utc);
		cui_flame_result r = cui_flame_graph_ex(im->ui, im->strings.intern(to_std(sid)), spans, n, view, selected, &o);
		Dictionary res;
		res["selection_changed"] = r.selection_changed;
		res["view_changed"] = r.view_changed;
		res["hovered"] = r.hovered;
		res["zoomed"] = r.zoomed;
		res["has_hover_time"] = r.has_hover_time;
		res["hover_time"] = r.hover_time;
		res["selected"] = *selected;
		res["flame_id"] = (int64_t)(uint64_t)cui_last_id(im->ui);
		Dictionary vd;
		vd["start"] = view->start;
		vd["end"] = view->end;
		vd["scroll"] = view->scroll;
		res["view"] = vd;
		return res;
	});

	out.emplace_back("flame_sort", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!im) return Array();
		Array sa = as_arr(arg(a, 0, Array()));
		int n = sa.size();
		cui_flame_span *spans = arena_vec<cui_flame_span>(im, (size_t)n);
		for (int i = 0; i < n; i++) {
			Dictionary sd = as_dict(sa[i]);
			std::memset(&spans[i], 0, sizeof(cui_flame_span));
			spans[i].name = cstr_opt(im, sd, "name", "");
			spans[i].start = opt_dbl(sd, "start", 0.0);
			spans[i].end = opt_dbl(sd, "end", 0.0);
			spans[i].depth = opt_int(sd, "depth", 0);
			spans[i].color_key = (uint32_t)opt_int(sd, "color_key", 0);
		}
		cui_flame_sort(spans, n);
		Array out;
		for (int i = 0; i < n; i++) {
			Dictionary d;
			d["name"] = spans[i].name ? String::utf8(spans[i].name) : String();
			d["start"] = spans[i].start;
			d["end"] = spans[i].end;
			d["depth"] = spans[i].depth;
			d["color_key"] = (int64_t)spans[i].color_key;
			out.push_back(d);
		}
		return out;
	});

	out.emplace_back("flame_span_rect", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return rect_dict(cui_rect{ 0, 0, 0, 0 });
		cui_id fid = 0;
		Dictionary sd;
		if (a.size() <= 1) {
			fid = cui_last_id(im->ui);
			sd = as_dict(arg(a, 0, Dictionary()));
		} else {
			Variant fv = arg(a, 0, Variant());
			if (fv.get_type() == Variant::STRING || fv.get_type() == Variant::STRING_NAME) {
				fid = cui_make_id(im->ui, cstr(im, a, 0, ""));
			} else if (fv.get_type() == Variant::INT || fv.get_type() == Variant::FLOAT) {
				fid = (cui_id)(uint64_t)(int64_t)fv;
			} else {
				fid = cui_last_id(im->ui);
			}
			sd = as_dict(arg(a, 1, Dictionary()));
		}
		cui_flame_span span;
		std::memset(&span, 0, sizeof span);
		span.start = opt_dbl(sd, "start", 0.0);
		span.end = opt_dbl(sd, "end", 0.0);
		span.depth = opt_int(sd, "depth", 0);
		return rect_dict(cui_flame_span_rect(im->ui, fid, &span));
	});

	out.emplace_back("curve_editor", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Dictionary();
		String sid = sarg(a, 0, "curve");
		std::string mkey = to_std(sid) + ":curve_model";
		Dictionary d = darg(a, 2);
		Array ka = as_arr(arg(a, 1, Array()));
		bool sync = opt_bool(d, "sync", false);
		if (sync) im->ext_structs.erase(mkey);
		auto *m = ext_make<CurveModel>(im, mkey, [&]() {
			auto sp = std::make_shared<CurveModel>();
			int cap = std::min(65536, std::max(2, std::max(opt_int(d, "capacity", 64), (int)ka.size())));
			sp->keys.assign((size_t)cap, cui_curve_key{});
			sp->count = fill_curve_keys(ka, sp->keys.data(), cap);
			return sp;
		});
		cui_curve_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_F(d, &o, x_min);
		EXT_F(d, &o, x_max);
		EXT_F(d, &o, y_min);
		EXT_F(d, &o, y_max);
		EXT_Z(d, &o, width);
		EXT_F(d, &o, height);
		EXT_SN(im, d, &o, x_format);
		EXT_SN(im, d, &o, y_format);
		EXT_SN(im, d, &o, x_label);
		EXT_SN(im, d, &o, y_label);
		int *sel = istate(im, sid + ":selected", opt_int(d, "selected", -1));
		o.selected = sel;
		EXT_B(d, &o, snap);
		EXT_B(d, &o, show_playhead);
		EXT_F(d, &o, playhead);
		cui_curve_result r = cui_curve_editor_ex(im->ui, im->strings.intern(to_std(sid)), m->keys.data(), &m->count, (int)m->keys.size(), &o);
		Dictionary res;
		res["changed"] = r.changed;
		res["added"] = r.added;
		res["removed"] = r.removed;
		res["selected"] = r.selected;
		res["hovered"] = r.hovered;
		res["hover_x"] = r.hover_x;
		res["hover_y"] = r.hover_y;
		res["count"] = m->count;
		res["keys"] = keys_to_array(m->keys.data(), m->count);
		return res;
	});

	out.emplace_back("curve_eval", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!im) return 0.0f;
		Array ka = as_arr(arg(a, 0, Array()));
		int cap = ka.size();
		cui_curve_key *keys = arena_vec<cui_curve_key>(im, (size_t)cap);
		int n = fill_curve_keys(ka, keys, cap);
		return cui_curve_eval(keys, n, farg(a, 1, 0.0f));
	});

	out.emplace_back("gradient_editor", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Dictionary();
		String sid = sarg(a, 0, "gradient");
		std::string mkey = to_std(sid) + ":gradient_model";
		Dictionary d = darg(a, 2);
		Array sa = as_arr(arg(a, 1, Array()));
		if (opt_bool(d, "sync", false)) im->ext_structs.erase(mkey);
		auto *m = ext_make<GradientModel>(im, mkey, [&]() {
			auto sp = std::make_shared<GradientModel>();
			int cap = std::min(65536, std::max(2, std::max(opt_int(d, "capacity", 16), (int)sa.size())));
			sp->stops.assign((size_t)cap, cui_gradient_stop{});
			int n = std::min((int)sa.size(), cap);
			for (int i = 0; i < n; i++) {
				Dictionary sd = as_dict(sa[i]);
				sp->stops[(size_t)i].pos = opt_float(sd, "pos", 0.0f);
				sp->stops[(size_t)i].color = opt_col(sd, "color", NO_COLOR);
			}
			sp->count = n;
			return sp;
		});
		cui_gradient_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_Z(d, &o, width);
		EXT_F(d, &o, height);
		int *sel = istate(im, sid + ":selected", opt_int(d, "selected", 0));
		o.selected = sel;
		cui_gradient_result r = cui_gradient_editor_ex(im->ui, im->strings.intern(to_std(sid)), m->stops.data(), &m->count, (int)m->stops.size(), &o);
		Array stops;
		for (int i = 0; i < m->count; i++) {
			Dictionary sd;
			sd["pos"] = m->stops[(size_t)i].pos;
			sd["color"] = from_cui_color(m->stops[(size_t)i].color);
			stops.push_back(sd);
		}
		Dictionary res;
		res["changed"] = r.changed;
		res["added"] = r.added;
		res["removed"] = r.removed;
		res["selected"] = r.selected;
		res["count"] = m->count;
		res["stops"] = stops;
		return res;
	});

	out.emplace_back("gradient_eval", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!im) return Color(0, 0, 0, 0);
		Array sa = as_arr(arg(a, 0, Array()));
		int n = sa.size();
		cui_gradient_stop *stops = arena_vec<cui_gradient_stop>(im, (size_t)n);
		for (int i = 0; i < n; i++) {
			Dictionary sd = as_dict(sa[i]);
			stops[i].pos = opt_float(sd, "pos", 0.0f);
			stops[i].color = opt_col(sd, "color", NO_COLOR);
		}
		return from_cui_color(cui_gradient_eval(stops, n, farg(a, 1, 0.0f)));
	});

	out.emplace_back("timeline_editor", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Dictionary();
		String sid = sarg(a, 0, "timeline");
		std::string mkey = to_std(sid) + ":timeline_model";
		Dictionary d = darg(a, 2);
		Array ta = as_arr(arg(a, 1, Array()));
		bool reset = opt_bool(d, "sync", false);
		auto it = im->ext_structs.find(mkey);
		if (!reset && it != im->ext_structs.end()) {
			auto *cur = static_cast<TimelineModel *>(it->second.get());
			if ((int)cur->tracks.size() != ta.size()) reset = true;
		}
		auto *m = ext_model<TimelineModel>(im, mkey, reset, [&]() {
			return std::make_shared<TimelineModel>(make_timeline_model(ta, d));
		});
		cui_timeline_editor_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_F(d, &o, start);
		EXT_F(d, &o, end);
		EXT_F(d, &o, fps);
		EXT_ENUM(d, &o, ruler, timeline_ruler_enum);
		o.view = &m->view;
		if (has_key(d, "in") || has_key(d, "out")) {
			o.in = &m->in;
			o.out = &m->out;
		}
		o.current_track = &m->current_track;
		o.current_key = &m->current_key;
		EXT_Z(d, &o, width);
		EXT_F(d, &o, height);
		EXT_F(d, &o, row_height);
		EXT_F(d, &o, track_width);
		EXT_B(d, &o, toggles);
		EXT_B(d, &o, free_drag);
		cui_timeline_editor_result r = cui_timeline_editor_ex(im->ui, im->strings.intern(to_std(sid)), m->tracks.data(), (int)m->tracks.size(), &m->time, &o);
		Array tracks_out;
		int nt = (int)m->tracks.size();
		for (int i = 0; i < nt; i++) {
			const cui_timeline_track &tr = m->tracks[(size_t)i];
			Dictionary td;
			td["name"] = tr.name ? String::utf8(tr.name) : String();
			td["collapsed"] = tr.collapsed;
			td["muted"] = tr.muted;
			td["locked"] = tr.locked;
			td["key_count"] = tr.key_count;
			td["keys"] = keys_to_array(tr.keys, std::min(tr.key_count, tr.key_capacity));
			Array clips;
			int cn = std::max(0, tr.clip_count);
			for (int j = 0; j < cn; j++) {
				Dictionary cd;
				cd["start"] = tr.clips[j].start;
				cd["end"] = tr.clips[j].end;
				cd["offset"] = tr.clips[j].offset;
				cd["name"] = tr.clips[j].name ? String::utf8(tr.clips[j].name) : String();
				cd["selected"] = tr.clips[j].selected;
				clips.push_back(cd);
			}
			td["clip_count"] = cn;
			td["clips"] = clips;
			tracks_out.push_back(td);
		}
		Dictionary vd;
		vd["start"] = m->view.start;
		vd["end"] = m->view.end;
		vd["scroll"] = m->view.scroll;
		Dictionary res;
		res["changed"] = r.changed;
		res["time_changed"] = r.time_changed;
		res["scrubbing"] = r.scrubbing;
		res["play_toggled"] = r.play_toggled;
		res["selection_changed"] = r.selection_changed;
		res["view_changed"] = r.view_changed;
		res["keys_moved"] = r.keys_moved;
		res["added_track"] = r.added_track;
		res["added_key"] = r.added_key;
		res["removed_keys"] = r.removed_keys;
		res["removed_clips"] = r.removed_clips;
		res["clip_track"] = r.clip_track;
		res["clip"] = r.clip;
		res["toggled"] = r.toggled;
		res["current_track"] = r.current_track;
		res["current_key"] = r.current_key;
		res["hovered_track"] = r.hovered_track;
		res["hovered_key"] = r.hovered_key;
		res["time"] = m->time;
		res["in"] = m->in;
		res["out"] = m->out;
		res["view"] = vd;
		res["tracks"] = tracks_out;
		return res;
	});

	out.emplace_back("time_histogram", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Dictionary();
		String sid = sarg(a, 0, "thist");
		std::string idk = to_std(sid);
		Dictionary d = darg(a, 5);
		Array sa = as_arr(arg(a, 4, Array()));
		int ns = sa.size();
		cui_histogram_series *ss = arena_vec<cui_histogram_series>(im, (size_t)ns);
		int min_vc = 0x7fffffff;
		bool any_counts = false;
		for (int i = 0; i < ns; i++) {
			Dictionary sd = as_dict(sa[i]);
			ss[i].name = cstr_opt(im, sd, "name", nullptr);
			int vc = 0;
			ss[i].counts = arr_f32(im, sd.get("counts", Array()), &vc);
			if (ss[i].counts && vc > 0) {
				min_vc = std::min(min_vc, vc);
				any_counts = true;
			}
			ss[i].tone = (cui_tone)parse_tone(sd.get("tone", 0), CUI_TONE_NEUTRAL);
		}
		auto *sel = ext_make<HistSelModel>(im, idk + ":thist_sel", [&]() {
			auto p = std::make_shared<HistSelModel>();
			p->s0 = opt_dbl(d, "sel_start", 0.0);
			p->s1 = opt_dbl(d, "sel_end", 0.0);
			return p;
		});
		cui_time_histogram_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_Z(d, &o, width);
		EXT_F(d, &o, height);
		EXT_B(d, &o, utc);
		int buckets = any_counts ? std::min(std::max(0, iarg(a, 3, 24)), std::min(min_vc, 1000000)) : 0;
		cui_time_histogram_result r = cui_time_histogram_ex(im->ui, im->strings.intern(idk), dblarg(a, 1, 0.0), dblarg(a, 2, 60.0), buckets, ss, ns, &sel->s0, &sel->s1, &o);
		Dictionary res;
		res["selection_changed"] = r.selection_changed;
		res["hovered"] = r.hovered;
		res["sel_start"] = sel->s0;
		res["sel_end"] = sel->s1;
		return res;
	});

	out.emplace_back("uptime", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Dictionary();
		Array sa = as_arr(arg(a, 1, Array()));
		int n = sa.size();
		cui_uptime_service *ss = arena_vec<cui_uptime_service>(im, (size_t)n);
		for (int i = 0; i < n; i++) {
			Dictionary sd = as_dict(sa[i]);
			ss[i].name = cstr_opt(im, sd, "name", "");
			ss[i].days = arr_f32(im, sd.get("days", Array()), &ss[i].day_count);
		}
		Dictionary d = darg(a, 2);
		cui_uptime_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_Z(d, &o, width);
		if (has_key(d, "last_day")) o.last_day = adate(get_val(d, "last_day"));
		cui_uptime_result r = cui_uptime_ex(im->ui, cstr(im, a, 0, "uptime"), ss, n, &o);
		Dictionary res;
		res["service"] = r.service;
		res["day"] = r.day;
		return res;
	});

	out.emplace_back("coverage", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Dictionary();
		Array fa = as_arr(arg(a, 1, Array()));
		int n = fa.size();
		cui_coverage_file *fs = arena_vec<cui_coverage_file>(im, (size_t)n);
		for (int i = 0; i < n; i++) {
			Dictionary fd = as_dict(fa[i]);
			std::memset(&fs[i], 0, sizeof(cui_coverage_file));
			fs[i].path = cstr_opt(im, fd, "path", "");
			fs[i].lines = opt_int(fd, "lines", 0);
			fs[i].lines_hit = opt_int(fd, "lines_hit", 0);
			fs[i].branches = opt_int(fd, "branches", 0);
			fs[i].branches_hit = opt_int(fd, "branches_hit", 0);
			fs[i].functions = opt_int(fd, "functions", 0);
			fs[i].functions_hit = opt_int(fd, "functions_hit", 0);
		}
		Dictionary d = darg(a, 2);
		cui_coverage_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_Z(d, &o, width);
		EXT_F(d, &o, height);
		EXT_F(d, &o, low);
		EXT_F(d, &o, high);
		EXT_B(d, &o, plain);
		cui_coverage_result r = cui_coverage_ex(im->ui, cstr(im, a, 0, "coverage"), fs, n, &o);
		Dictionary res;
		res["activated"] = r.activated;
		res["lines"] = r.lines;
		return res;
	});

	out.emplace_back("waterfall", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Dictionary();
		String sid = sarg(a, 0, "waterfall");
		Array ra = as_arr(arg(a, 1, Array()));
		int n = ra.size();
		cui_net_request *rs = arena_vec<cui_net_request>(im, (size_t)n);
		for (int i = 0; i < n; i++) {
			Dictionary rd = as_dict(ra[i]);
			std::memset(&rs[i], 0, sizeof(cui_net_request));
			rs[i].name = cstr_opt(im, rd, "name", "");
			rs[i].method = cstr_opt(im, rd, "method", "GET");
			rs[i].status = opt_int(rd, "status", 200);
			rs[i].type = cstr_opt(im, rd, "type", "fetch");
			rs[i].size = opt_dbl(rd, "size", 0.0);
			rs[i].start = opt_dbl(rd, "start", 0.0);
			Array ta = as_arr(rd.get("timing", Array()));
			for (int j = 0; j < 6 && j < ta.size(); j++) rs[i].timing[j] = (float)(double)ta[j];
		}
		Dictionary d = darg(a, 2);
		cui_waterfall_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_Z(d, &o, width);
		EXT_F(d, &o, height);
		int *sel = istate(im, sid + ":selected", opt_int(d, "selected", -1));
		o.selected = sel;
		o.dom_loaded = opt_dbl(d, "dom_loaded", 0.0);
		o.loaded = opt_dbl(d, "loaded", 0.0);
		cui_waterfall_result r = cui_waterfall_ex(im->ui, im->strings.intern(to_std(sid)), rs, n, &o);
		Dictionary res;
		res["clicked"] = r.clicked;
		res["activated"] = r.activated;
		res["hovered"] = r.hovered;
		res["selected"] = *sel;
		return res;
	});

	out.emplace_back("waveform", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Dictionary();
		String sid = sarg(a, 0, "waveform");
		int n = 0;
		const float *peaks = arr_f32(im, arg(a, 1, Array()), &n);
		Dictionary d = darg(a, 2);
		float *prog = fstate(im, sid + ":progress", opt_float(d, "progress", 0.0f));
		cui_waveform_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_Z(d, &o, width);
		EXT_F(d, &o, height);
		EXT_F(d, &o, bar);
		EXT_F(d, &o, gap);
		EXT_C(d, &o, color);
		bool changed = cui_waveform_ex(im->ui, im->strings.intern(to_std(sid)), peaks, n, prog, &o);
		return res_changed("progress", *prog, changed);
	});
}
} // namespace

CUI_EXT_REGISTER(build_charts)

} // namespace cui_ext
} // namespace godot

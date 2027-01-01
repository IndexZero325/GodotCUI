#include "cui_ext.h"

#include <algorithm>
#include <cstdio>
#include <cstring>
#include <ctime>
#include <memory>
#include <string>
#include <vector>

namespace godot {
namespace cui_ext {

namespace {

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

int64_t opt_i64(const Dictionary &d, const char *key, int64_t def = 0) {
	if (!has_key(d, key)) return def;
	Variant v = get_val(d, key);
	if (v.get_type() == Variant::INT) return (int64_t)v;
	if (v.get_type() == Variant::NIL) return def;
	return (int64_t)(double)v;
}

void copy_cstr(char *dst, size_t cap, const String &s) {
	if (!dst || cap == 0) return;
	CharString cs = s.utf8();
	const char *p = cs.get_data();
	size_t n = p ? std::strlen(p) : 0;
	if (n >= cap) n = cap - 1;
	if (n > 0) std::memcpy(dst, p, n);
	dst[n] = '\0';
}

int tone_fn(const Variant &v, int def) { return parse_tone(v, def); }
int font_fn(const Variant &v, int def) { return parse_font_role(v, def); }

int severity_enum(const Variant &v, int def) {
	return named_enum(v, def, { { "error", CUI_SEVERITY_ERROR }, { "warning", CUI_SEVERITY_WARNING },
		{ "warn", CUI_SEVERITY_WARNING }, { "info", CUI_SEVERITY_INFO }, { "hint", CUI_SEVERITY_HINT } });
}

int job_status_enum(const Variant &v, int def) {
	return named_enum(v, def, { { "pending", CUI_JOB_PENDING }, { "running", CUI_JOB_RUNNING },
		{ "passed", CUI_JOB_PASSED }, { "failed", CUI_JOB_FAILED }, { "skipped", CUI_JOB_SKIPPED },
		{ "canceled", CUI_JOB_CANCELED }, { "cancelled", CUI_JOB_CANCELED } });
}

int query_type_enum(const Variant &v, int def) {
	return named_enum(v, def, { { "text", CUI_QUERY_TEXT }, { "number", CUI_QUERY_NUMBER },
		{ "choice", CUI_QUERY_CHOICE }, { "bool", CUI_QUERY_BOOL } });
}

int graph_edge_style_enum(const Variant &v, int def) {
	return named_enum(v, def, { { "solid", CUI_GRAPH_EDGE_SOLID }, { "dashed", CUI_GRAPH_EDGE_DASHED }, { "dotted", CUI_GRAPH_EDGE_DOTTED } });
}

int format_align_enum(const Variant &v, int def) {
	return named_enum(v, def, { { "left", CUI_FORMAT_ALIGN_LEFT }, { "center", CUI_FORMAT_ALIGN_CENTER },
		{ "right", CUI_FORMAT_ALIGN_RIGHT }, { "justify", CUI_FORMAT_ALIGN_JUSTIFY } });
}

int format_list_enum(const Variant &v, int def) {
	return named_enum(v, def, { { "none", CUI_FORMAT_LIST_NONE }, { "bullets", CUI_FORMAT_LIST_BULLETS },
		{ "numbers", CUI_FORMAT_LIST_NUMBERS }, { "checks", CUI_FORMAT_LIST_CHECKS } });
}

int axis_units_enum(const Variant &v, int def) {
	return named_enum(v, def, { { "number", CUI_AXIS_NUMBER }, { "hours", CUI_AXIS_HOURS } });
}

int http_method_enum(const Variant &v, int def) {
	return named_enum(v, def, { { "get", CUI_HTTP_GET }, { "post", CUI_HTTP_POST }, { "put", CUI_HTTP_PUT },
		{ "patch", CUI_HTTP_PATCH }, { "delete", CUI_HTTP_DELETE }, { "head", CUI_HTTP_HEAD }, { "options", CUI_HTTP_OPTIONS } });
}

int key_enum(const Variant &v, int def) {
	if (v.get_type() == Variant::INT || v.get_type() == Variant::FLOAT) return (int)(int64_t)v;
	String s = String(v).strip_edges().to_lower();
	if (s.begins_with("cui_key_")) s = s.substr(8);
	static const std::pair<const char *, int> named[] = {
		{ "none", CUI_KEY_NONE }, { "tab", CUI_KEY_TAB }, { "enter", CUI_KEY_ENTER }, { "return", CUI_KEY_ENTER },
		{ "escape", CUI_KEY_ESCAPE }, { "esc", CUI_KEY_ESCAPE }, { "backspace", CUI_KEY_BACKSPACE },
		{ "delete", CUI_KEY_DELETE }, { "del", CUI_KEY_DELETE }, { "space", CUI_KEY_SPACE },
		{ "left", CUI_KEY_LEFT }, { "right", CUI_KEY_RIGHT }, { "up", CUI_KEY_UP }, { "down", CUI_KEY_DOWN },
		{ "home", CUI_KEY_HOME }, { "end", CUI_KEY_END }, { "page_up", CUI_KEY_PAGE_UP }, { "pageup", CUI_KEY_PAGE_UP },
		{ "page_down", CUI_KEY_PAGE_DOWN }, { "pagedown", CUI_KEY_PAGE_DOWN },
		{ "minus", CUI_KEY_MINUS }, { "equal", CUI_KEY_EQUAL }, { "comma", CUI_KEY_COMMA },
		{ "period", CUI_KEY_PERIOD }, { "dot", CUI_KEY_PERIOD }, { "slash", CUI_KEY_SLASH },
		{ "left_bracket", CUI_KEY_LEFT_BRACKET }, { "right_bracket", CUI_KEY_RIGHT_BRACKET },
		{ "semicolon", CUI_KEY_SEMICOLON }, { "apostrophe", CUI_KEY_APOSTROPHE },
		{ "backslash", CUI_KEY_BACKSLASH }, { "grave", CUI_KEY_GRAVE },
		{ "f1", CUI_KEY_F1 }, { "f2", CUI_KEY_F2 }, { "f3", CUI_KEY_F3 }, { "f4", CUI_KEY_F4 },
		{ "f5", CUI_KEY_F5 }, { "f6", CUI_KEY_F6 }, { "f7", CUI_KEY_F7 }, { "f8", CUI_KEY_F8 },
		{ "f9", CUI_KEY_F9 }, { "f10", CUI_KEY_F10 }, { "f11", CUI_KEY_F11 }, { "f12", CUI_KEY_F12 },
	};
	std::string key = to_std(s);
	for (const auto &kv : named) if (key == kv.first) return kv.second;
	if (s.length() == 1) {
		char c = s.ascii().get_data()[0];
		if (c >= 'a' && c <= 'z') return CUI_KEY_A + (c - 'a');
		if (c >= '0' && c <= '9') return CUI_KEY_0 + (c - '0');
	}
	return def;
}

int mods_enum(const Variant &v, int def) {
	if (v.get_type() == Variant::INT || v.get_type() == Variant::FLOAT) return (int)(int64_t)v;
	int m = 0;
	auto add_one = [&](const String &part) {
		String p = part.strip_edges().to_lower();
		if (p == "shift") m |= CUI_MOD_SHIFT;
		else if (p == "ctrl" || p == "control") m |= CUI_MOD_CTRL;
		else if (p == "alt" || p == "option" || p == "opt") m |= CUI_MOD_ALT;
		else if (p == "cmd" || p == "command" || p == "super" || p == "meta") m |= CUI_MOD_SUPER;
	};
	if (v.get_type() == Variant::ARRAY) {
		Array a = v;
		for (int i = 0; i < a.size(); i++) add_one(String(a[i]));
		return m ? m : def;
	}
	String s = v;
	s = s.replace("ctrl+", "ctrl+").replace("+", " ");
	PackedStringArray parts = s.split(" ", false);
	for (int i = 0; i < parts.size(); i++) add_one(parts[i]);
	return m ? m : def;
}

int regex_flags_enum(const Variant &v, int def) {
	if (v.get_type() == Variant::INT || v.get_type() == Variant::FLOAT) return (int)(int64_t)v;
	int f = 0;
	auto add_one = [&](const String &part) {
		String p = part.strip_edges().to_lower();
		if (p == "icase" || p == "ignorecase" || p == "ignore_case" || p == "i") f |= CUI_REGEX_ICASE;
		else if (p == "multiline" || p == "m") f |= CUI_REGEX_MULTILINE;
		else if (p == "dotall" || p == "dot_all" || p == "s") f |= CUI_REGEX_DOTALL;
	};
	if (v.get_type() == Variant::ARRAY) {
		Array a = v;
		for (int i = 0; i < a.size(); i++) add_one(String(a[i]));
		return f;
	}
	String s = String(v).replace(",", " ").replace("|", " ");
	PackedStringArray parts = s.split(" ", false);
	for (int i = 0; i < parts.size(); i++) add_one(parts[i]);
	return f;
}

const char *opt_str_null(CuiView::Impl *im, const Dictionary &d, const char *key, const char *def = nullptr) {
	if (!has_key(d, key)) return def;
	Variant v = get_val(d, key);
	if (v.get_type() == Variant::NIL) return nullptr;
	return im->strings.intern(to_std(String(v)));
}

cui_query_field *make_query_fields(CuiView::Impl *im, const Variant &v, int *out_n) {
	Array arr = as_arr(v);
	int n = arr.size();
	cui_query_field *ff = arena_vec<cui_query_field>(im, (size_t)n);
	for (int i = 0; i < n; i++) {
		Dictionary fd = as_dict(arr[i]);
		std::memset(&ff[i], 0, sizeof(cui_query_field));
		ff[i].name = cstr_opt(im, fd, "name", "");
		ff[i].type = (cui_query_type)query_type_enum(fd.get("type", 0), CUI_QUERY_TEXT);
		if (has_key(fd, "choices")) {
			int cc = 0;
			ff[i].choices = arr_str(im, get_val(fd, "choices"), &cc);
			ff[i].choice_count = cc;
		}
	}
	*out_n = n;
	return ff;
}

void fill_query_node(cui_query_node *nd, const Dictionary &d) {
	std::memset(nd, 0, sizeof(cui_query_node));
	nd->depth = opt_int(d, "depth", 0);
	nd->group = opt_bool(d, "group", false);
	nd->any = opt_bool(d, "any", false);
	nd->field = std::max(0, opt_int(d, "field", 0));
	nd->op = opt_int(d, "op", 0);
	copy_cstr(nd->value, sizeof nd->value, String(d.get("value", "")));
}

void normalize_query_depths(cui_query_node *nn, int n) {
	if (!nn || n <= 0) return;
	std::vector<int> stack;
	for (int i = 0; i < n; i++) {
		int d = std::max(0, nn[i].depth);
		if (stack.empty() || d > stack.back()) {
			if ((int)stack.size() < 32) stack.push_back(d);
		} else if (d < stack.back()) {
			while (!stack.empty() && stack.back() > d) stack.pop_back();
			if (stack.empty() || stack.back() < d) {
				if ((int)stack.size() < 32) stack.push_back(d);
			}
		}
		nn[i].depth = (int)stack.size() - 1;
	}
}

Dictionary query_node_to_dict(const cui_query_node &nd) {
	Dictionary d;
	d["depth"] = nd.depth;
	d["group"] = nd.group;
	d["any"] = nd.any;
	d["field"] = nd.field;
	d["op"] = nd.op;
	d["value"] = String::utf8(nd.value);
	return d;
}

cui_query_node *make_query_nodes_arena(CuiView::Impl *im, const Variant &v, int *out_n) {
	Array arr = as_arr(v);
	int n = arr.size();
	cui_query_node *nn = arena_vec<cui_query_node>(im, (size_t)n);
	for (int i = 0; i < n; i++) fill_query_node(&nn[i], as_dict(arr[i]));
	normalize_query_depths(nn, n);
	*out_n = n;
	return nn;
}

struct EventTrackHolder {
	std::vector<double> times;
	int count = 0;
};

struct FlagsHolder {
	std::vector<cui_feature_flag> flags;
	std::vector<std::string> keys;
	std::vector<std::string> descs;
};

void init_flags_holder(FlagsHolder *h, const Array &fa) {
	int n = fa.size();
	h->flags.assign((size_t)n, cui_feature_flag{});
	h->keys.resize((size_t)n);
	h->descs.resize((size_t)n);
	for (int i = 0; i < n; i++) {
		Dictionary d = as_dict(fa[i]);
		h->keys[i] = to_std(String(d.get("key", String("flag_") + String::num_int64(i))));
		h->descs[i] = to_std(String(d.get("description", "")));
		cui_feature_flag &f = h->flags[i];
		f.key = nullptr;
		f.description = nullptr;
		Variant onv = d.get("on", false);
		Variant rov = d.get("rollout", 100);
		for (int e = 0; e < CUI_FLAG_ENVS; e++) {
			f.on[e] = false;
			f.rollout[e] = 100;
			if (onv.get_type() == Variant::ARRAY) {
				Array oa = onv;
				if (e < oa.size()) f.on[e] = (bool)oa[e];
			} else {
				f.on[e] = (bool)onv;
			}
			if (rov.get_type() == Variant::ARRAY) {
				Array ra = rov;
				if (e < ra.size()) f.rollout[e] = (int)(int64_t)ra[e];
			} else if (rov.get_type() == Variant::INT || rov.get_type() == Variant::FLOAT) {
				f.rollout[e] = (int)(int64_t)rov;
			}
		}
	}
}

struct QueryHolder {
	std::vector<cui_query_node> nodes;
	int count = 0;
};

struct TracksHolder {
	std::vector<cui_trace_track> tracks;
	std::vector<std::string> names;
};

cui_trace_span *make_trace_spans(CuiView::Impl *im, const Variant &v, int *out_n) {
	Array arr = as_arr(v);
	int n = arr.size();
	cui_trace_span *ss = arena_vec<cui_trace_span>(im, (size_t)n);
	for (int i = 0; i < n; i++) {
		Dictionary d = as_dict(arr[i]);
		std::memset(&ss[i], 0, sizeof(cui_trace_span));
		ss[i].name = cstr_opt(im, d, "name", "");
		ss[i].start = opt_dbl(d, "start", 0.0);
		ss[i].end = opt_dbl(d, "end", 0.0);
		ss[i].track = opt_int(d, "track", 0);
		ss[i].depth = opt_int(d, "depth", 0);
		ss[i].color_key = (uint32_t)opt_int(d, "color_key", 0);
	}
	*out_n = n;
	return ss;
}

Dictionary trace_span_dict(const cui_trace_span &s) {
	Dictionary d;
	d["name"] = s.name ? String::utf8(s.name) : String();
	d["start"] = s.start;
	d["end"] = s.end;
	d["track"] = s.track;
	d["depth"] = s.depth;
	d["color_key"] = (int64_t)s.color_key;
	return d;
}

void build_devtools(RegList &out) {
	const std::string cat = "开发者工具";

	out.emplace_back("api_explorer", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Dictionary();
		String sid = sarg(a, 0, "api");
		Dictionary d = darg(a, 2);
		Array eps_a = aarg(a, 1);
		int n = eps_a.size();
		cui_api_endpoint *eps = arena_vec<cui_api_endpoint>(im, (size_t)n);
		for (int i = 0; i < n; i++) {
			Dictionary ed = as_dict(eps_a[i]);
			std::memset(&eps[i], 0, sizeof(cui_api_endpoint));
			eps[i].method = cstr_opt(im, ed, "method", "GET");
			eps[i].path = cstr_opt(im, ed, "path", "/");
			eps[i].summary = opt_str_null(im, ed, "summary", "");
			eps[i].tag = opt_str_null(im, ed, "tag", nullptr);
			eps[i].deprecated = opt_bool(ed, "deprecated", false);
			Array pa = as_arr(ed.get("params", Array()));
			int pn = pa.size();
			if (pn > 0) {
				cui_api_param *pp = arena_vec<cui_api_param>(im, (size_t)pn);
				for (int j = 0; j < pn; j++) {
					Dictionary pd = as_dict(pa[j]);
					std::memset(&pp[j], 0, sizeof(cui_api_param));
					pp[j].name = cstr_opt(im, pd, "name", "");
					pp[j].in = cstr_opt(im, pd, "in", "query");
					pp[j].type = cstr_opt(im, pd, "type", "string");
					pp[j].required = opt_bool(pd, "required", false);
					pp[j].description = opt_str_null(im, pd, "description", nullptr);
				}
				eps[i].params = pp;
				eps[i].param_count = pn;
			}
		}
		cui_api_explorer_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_Z(d, &o, width);
		EXT_F(d, &o, height);
		o.selected = istate(im, sid + ":selected", opt_int(d, "selected", -1));
		cui_api_explorer_result r = cui_api_explorer_ex(im->ui, im->strings.intern(to_std(sid)), eps, n, &o);
		Dictionary res;
		res["selected"] = r.selected;
		res["try_it"] = r.try_it;
		return res;
	});

	out.emplace_back("blame", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Dictionary();
		String sid = sarg(a, 0, "blame");
		Dictionary d = darg(a, 4);
		int ln = 0;
		const char *const *lines = arr_str(im, arg(a, 1, Array()), &ln);
		int ccnt = 0;
		const int *line_commit = arr_i32(im, arg(a, 2, Array()), &ccnt);
		int *lcom = arena_vec<int>(im, (size_t)ln);
		for (int i = 0; i < ln; i++) lcom[i] = (i < ccnt) ? line_commit[i] : 0;
		Array ca = aarg(a, 3);
		int cn = ca.size();
		cui_blame_commit *commits = arena_vec<cui_blame_commit>(im, (size_t)cn);
		for (int i = 0; i < cn; i++) {
			Dictionary cd = as_dict(ca[i]);
			std::memset(&commits[i], 0, sizeof(cui_blame_commit));
			commits[i].hash = cstr_opt(im, cd, "hash", "");
			commits[i].author = cstr_opt(im, cd, "author", "");
			commits[i].summary = cstr_opt(im, cd, "summary", "");
			commits[i].time = opt_i64(cd, "time", 0);
		}
		cui_blame_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_Z(d, &o, width);
		EXT_F(d, &o, height);
		EXT_SN(im, d, &o, lang);
		o.now = opt_i64(d, "now", 0);
		EXT_I(d, &o, first_line);
		cui_blame_result r = cui_blame_ex(im->ui, im->strings.intern(to_std(sid)), lines, lcom, ln, commits, cn, &o);
		Dictionary res;
		res["clicked"] = r.clicked;
		res["hovered"] = r.hovered;
		return res;
	});

	out.emplace_back("commit_graph", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Dictionary();
		String sid = sarg(a, 0, "commits");
		Dictionary d = darg(a, 2);
		Array ca = aarg(a, 1);
		int n = ca.size();
		cui_commit *cs = arena_vec<cui_commit>(im, (size_t)n);
		for (int i = 0; i < n; i++) {
			Dictionary cd = as_dict(ca[i]);
			std::memset(&cs[i], 0, sizeof(cui_commit));
			cs[i].hash = cstr_opt(im, cd, "hash", "");
			cs[i].message = cstr_opt(im, cd, "message", "");
			cs[i].author = opt_str_null(im, cd, "author", nullptr);
			cs[i].date = opt_str_null(im, cd, "date", nullptr);
			cs[i].refs = opt_str_null(im, cd, "refs", nullptr);
			Array par = as_arr(cd.get("parent", Array()));
			cs[i].parent[0] = par.size() > 0 ? (int)(int64_t)par[0] : -1;
			cs[i].parent[1] = par.size() > 1 ? (int)(int64_t)par[1] : -1;
		}
		cui_commit_graph_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_Z(d, &o, width);
		EXT_F(d, &o, height);
		o.selected = istate(im, sid + ":selected", opt_int(d, "selected", -1));
		cui_commit_graph_result r = cui_commit_graph_ex(im->ui, im->strings.intern(to_std(sid)), cs, n, &o);
		Dictionary res;
		res["clicked"] = r.clicked;
		res["activated"] = r.activated;
		res["hovered"] = r.hovered;
		res["selected"] = *o.selected;
		return res;
	});

	out.emplace_back("cron_describe", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready_ui(im)) return String();
		const char *s = cui_cron_describe(im->ui, cstr(im, a, 0, ""));
		return s ? String::utf8(s) : String();
	});

	out.emplace_back("cron_next", cat, [](CuiView::Impl *, CuiView *, const Array &a) -> Variant {
		String cron = sarg(a, 0, "");
		int64_t after = a.size() > 1 ? (int64_t)(int64_t)arg(a, 1, 0) : (int64_t)std::time(nullptr);
		int utc_offset = iarg(a, 2, 0);
		int64_t next_ts = 0;
		bool ok = cui_cron_next(to_std(cron).c_str(), after, utc_offset, &next_ts);
		Dictionary res;
		res["ok"] = ok;
		res["next"] = (int64_t)next_ts;
		return res;
	});

	out.emplace_back("event_track", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Dictionary();
		String sid = sarg(a, 0, "ev");
		std::string key = to_std(sid) + ":event_times";
		Dictionary d = darg(a, 5);
		Array ta = aarg(a, 1);
		if (opt_bool(d, "reset", false)) im->ext_structs.erase(key);
		EventTrackHolder *h = ext_make<EventTrackHolder>(im, key, [&]() {
			auto p = std::make_shared<EventTrackHolder>();
			int cap = std::min(65536, std::max(1, iarg(a, 2, 64)));
			int init_n = std::min((int)ta.size(), cap);
			p->times.assign((size_t)cap, 0.0);
			for (int i = 0; i < init_n; i++) p->times[i] = (double)ta[i];
			p->count = init_n;
			return p;
		});
		int cap = (int)h->times.size();
		int *sel = istate(im, sid + ":selected", opt_int(d, "selected", -1));
		cui_event_track_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_Z(d, &o, width);
		o.step = opt_dbl(d, "step", 0.0);
		EXT_ENUM(d, &o, units, axis_units_enum);
		EXT_SN(im, d, &o, format);
		o.label_step = opt_dbl(d, "label_step", 0.0);
		o.selected = sel;
		EXT_B(d, &o, no_add);
		EXT_B(d, &o, no_remove);
		EXT_B(d, &o, no_axis);
		double min_v = dblarg(a, 3, 0.0), max_v = dblarg(a, 4, 100.0);
		cui_event_track_result r = cui_event_track_ex(im->ui, im->strings.intern(to_std(sid)), h->times.data(), &h->count, cap, min_v, max_v, &o);
		Array times_out;
		for (int i = 0; i < h->count && i < cap; i++) times_out.push_back(h->times[i]);
		Dictionary res;
		res["changed"] = r.changed;
		res["added"] = r.added;
		res["removed"] = r.removed;
		res["selected"] = r.selected;
		res["dragging"] = r.dragging;
		res["count"] = h->count;
		res["times"] = times_out;
		return res;
	});

	out.emplace_back("feature_flags", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Dictionary();
		String sid = sarg(a, 0, "flags");
		std::string key = to_std(sid) + ":flags_model";
		Dictionary d = darg(a, 3);
		Array fa = aarg(a, 1);
		if (opt_bool(d, "reset", false)) im->ext_structs.erase(key);
		FlagsHolder *h = ext_make<FlagsHolder>(im, key, [&]() {
			auto p = std::make_shared<FlagsHolder>();
			init_flags_holder(p.get(), fa);
			return p;
		});
		int n = fa.size();
		if ((int)h->flags.size() != n) {
			im->ext_structs.erase(key);
			h = ext_make<FlagsHolder>(im, key, [&]() {
				auto p = std::make_shared<FlagsHolder>();
				init_flags_holder(p.get(), fa);
				return p;
			});
		}
		for (int i = 0; i < n; i++) {
			h->flags[i].key = im->strings.intern(h->keys[i]);
			h->flags[i].description = im->strings.intern(h->descs[i]);
		}
		int ec = 0;
		const char *const *envs = arr_str(im, arg(a, 2, Array()), &ec);
		cui_feature_flags_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_Z(d, &o, width);
		EXT_F(d, &o, height);
		cui_feature_flags_result r = cui_feature_flags_ex(im->ui, im->strings.intern(to_std(sid)), h->flags.data(), n, envs, ec, &o);
		Array states;
		for (int i = 0; i < n; i++) {
			Dictionary fd;
			fd["key"] = h->flags[i].key;
			Array on_a, ro_a;
			for (int e = 0; e < ec && e < CUI_FLAG_ENVS; e++) {
				on_a.push_back(h->flags[i].on[e]);
				ro_a.push_back(h->flags[i].rollout[e]);
			}
			fd["on"] = on_a;
			fd["rollout"] = ro_a;
			states.push_back(fd);
		}
		Dictionary res;
		res["flag"] = r.flag;
		res["env"] = r.env;
		res["states"] = states;
		return res;
	});

	out.emplace_back("format_bar", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Dictionary();
		String sid = sarg(a, 0, "fmt");
		Dictionary d = darg(a, 1);
		std::string fkey = to_std(sid) + ":format";
		if (opt_bool(d, "reset_format", false)) im->ext_structs.erase(fkey);
		cui_text_format *f = ext_make<cui_text_format>(im, fkey, [&]() {
			auto p = std::make_shared<cui_text_format>();
			std::memset(p.get(), 0, sizeof(cui_text_format));
			Dictionary fd = as_dict(d.get("format", Dictionary()));
			p->color = (cui_tone)tone_fn(fd.get("color", CUI_TONE_NEUTRAL), CUI_TONE_NEUTRAL);
			p->bold = opt_bool(fd, "bold", opt_bool(d, "bold", false));
			p->underline = opt_bool(fd, "underline", false);
			p->link = opt_bool(fd, "link", false);
			p->style = opt_int(fd, "style", opt_int(d, "style", 0));
			p->size = opt_float(fd, "size", opt_float(d, "size", 44.0f));
			p->align = (cui_format_align)format_align_enum(fd.get("align", 0), CUI_FORMAT_ALIGN_LEFT);
			p->list = (cui_format_list)format_list_enum(fd.get("list", 0), CUI_FORMAT_LIST_NONE);
			return p;
		});
		cui_format_bar_opts o;
		std::memset(&o, 0, sizeof o);
		if (has_key(d, "styles")) {
			Array sa = as_arr(get_val(d, "styles"));
			int sn = sa.size();
			cui_text_style *st = arena_vec<cui_text_style>(im, (size_t)sn);
			for (int i = 0; i < sn; i++) {
				Dictionary sd = as_dict(sa[i]);
				std::memset(&st[i], 0, sizeof(cui_text_style));
				st[i].name = cstr_opt(im, sd, "name", "");
				st[i].size = opt_float(sd, "size", 16.0f);
				st[i].preview_size = opt_float(sd, "preview_size", 14.0f);
				st[i].font = font_fn(sd.get("font", 1), CUI_FONT_MEDIUM);
			}
			o.styles = st;
			o.style_count = sn;
		}
		if (has_key(d, "colors")) {
			Array ca = as_arr(get_val(d, "colors"));
			int cn = ca.size();
			cui_tone *tc = arena_vec<cui_tone>(im, (size_t)cn);
			for (int i = 0; i < cn; i++) tc[i] = (cui_tone)tone_fn(ca[i], CUI_TONE_NEUTRAL);
			o.colors = tc;
			o.color_count = cn;
		}
		EXT_S(im, d, &o, footer);
		EXT_S(im, d, &o, footer_keys);
		EXT_S(im, d, &o, delete_question);
		EXT_B(d, &o, no_delete);
		EXT_B(d, &o, no_more);
		int flags_ret = cui_format_bar_ex(im->ui, im->strings.intern(to_std(sid)), f, &o);
		Dictionary fmt;
		fmt["color"] = (int)f->color;
		fmt["bold"] = f->bold;
		fmt["underline"] = f->underline;
		fmt["link"] = f->link;
		fmt["style"] = f->style;
		fmt["size"] = f->size;
		fmt["align"] = (int)f->align;
		fmt["list"] = (int)f->list;
		Dictionary res;
		res["flags"] = flags_ret;
		res["changed"] = (flags_ret & CUI_FORMAT_CHANGED) != 0;
		res["link_clicked"] = (flags_ret & CUI_FORMAT_LINK) != 0;
		res["delete_confirmed"] = (flags_ret & CUI_FORMAT_DELETE) != 0;
		res["more_clicked"] = (flags_ret & CUI_FORMAT_MORE) != 0;
		res["format"] = fmt;
		return res;
	});

	out.emplace_back("graph_view", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Dictionary();
		String sid = sarg(a, 0, "graph");
		Dictionary d = darg(a, 3);
		Array na = aarg(a, 1);
		Array ea = aarg(a, 2);
		int nn = na.size(), en = ea.size();
		cui_graph_node *nodes = arena_vec<cui_graph_node>(im, (size_t)nn);
		for (int i = 0; i < nn; i++) {
			Dictionary nd = as_dict(na[i]);
			std::memset(&nodes[i], 0, sizeof(cui_graph_node));
			nodes[i].label = cstr_opt(im, nd, "label", "");
			nodes[i].detail = opt_str_null(im, nd, "detail", nullptr);
			nodes[i].tone = (cui_tone)tone_fn(nd.get("tone", 0), CUI_TONE_NEUTRAL);
		}
		cui_graph_edge *edges = arena_vec<cui_graph_edge>(im, (size_t)en);
		for (int i = 0; i < en; i++) {
			Dictionary ed = as_dict(ea[i]);
			std::memset(&edges[i], 0, sizeof(cui_graph_edge));
			edges[i].from = opt_int(ed, "from", 0);
			edges[i].to = opt_int(ed, "to", 0);
			edges[i].weight = opt_float(ed, "weight", 1.0f);
			edges[i].label = opt_str_null(im, ed, "label", nullptr);
			edges[i].style = (cui_graph_edge_style)graph_edge_style_enum(ed.get("style", 0), CUI_GRAPH_EDGE_SOLID);
			edges[i].tone = (cui_tone)tone_fn(ed.get("tone", 0), CUI_TONE_NEUTRAL);
		}
		cui_graph_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_Z(d, &o, width);
		EXT_F(d, &o, height);
		EXT_B(d, &o, top_down);
		o.selected = istate(im, sid + ":selected", opt_int(d, "selected", -1));
		EXT_B(d, &o, plain);
		cui_graph_result r = cui_graph_view_ex(im->ui, im->strings.intern(to_std(sid)), nodes, nn, edges, en, &o);
		Dictionary res;
		res["clicked"] = r.clicked;
		res["activated"] = r.activated;
		res["hovered"] = r.hovered;
		res["selected"] = *o.selected;
		return res;
	});

	out.emplace_back("keymap", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Dictionary();
		String sid = sarg(a, 0, "km");
		Dictionary d = darg(a, 2);
		Array ba = aarg(a, 1);
		int n = ba.size();
		cui_keymap_binding *bs = arena_vec<cui_keymap_binding>(im, (size_t)n);
		for (int i = 0; i < n; i++) {
			Dictionary bd = as_dict(ba[i]);
			Dictionary cd = has_key(bd, "combo") ? as_dict(get_val(bd, "combo")) : bd;
			std::memset(&bs[i], 0, sizeof(cui_keymap_binding));
			bs[i].combo.mods = mods_enum(cd.get("mods", 0), 0);
			bs[i].combo.key = (cui_key)key_enum(cd.get("key", 0), CUI_KEY_NONE);
			bs[i].action = cstr_opt(im, bd, "action", "");
			bs[i].category = opt_int(bd, "category", 0);
		}
		cui_keymap_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_Z(d, &o, width);
		if (has_key(d, "categories")) {
			o.categories = arr_str(im, get_val(d, "categories"), &o.category_count);
		}
		o.mods = istate(im, sid + ":mods", has_key(d, "mods") ? mods_enum(get_val(d, "mods"), 0) : 0);
		EXT_B(d, &o, no_function_row);
		cui_keymap_result r = cui_keymap_ex(im->ui, im->strings.intern(to_std(sid)), bs, n, &o);
		Dictionary res;
		res["clicked"] = (int)r.clicked;
		res["conflicts"] = r.conflicts;
		return res;
	});

	out.emplace_back("pipeline", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Dictionary();
		String sid = sarg(a, 0, "pipe");
		Dictionary d = darg(a, 3);
		int sc = 0;
		const char *const *stages = arr_str(im, arg(a, 1, Array()), &sc);
		Array ja = aarg(a, 2);
		int jn = ja.size();
		cui_pipeline_job *jobs = arena_vec<cui_pipeline_job>(im, (size_t)jn);
		for (int i = 0; i < jn; i++) {
			Dictionary jd = as_dict(ja[i]);
			std::memset(&jobs[i], 0, sizeof(cui_pipeline_job));
			jobs[i].name = cstr_opt(im, jd, "name", "");
			jobs[i].stage = opt_int(jd, "stage", 0);
			jobs[i].status = (cui_job_status)job_status_enum(jd.get("status", 0), CUI_JOB_PENDING);
			jobs[i].duration = opt_float(jd, "duration", -1.0f);
			jobs[i].allow_failure = opt_bool(jd, "allow_failure", false);
		}
		cui_pipeline_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_Z(d, &o, width);
		o.selected = istate(im, sid + ":selected", opt_int(d, "selected", -1));
		cui_pipeline_result r = cui_pipeline_ex(im->ui, im->strings.intern(to_std(sid)), stages, sc, jobs, jn, &o);
		Dictionary res;
		res["clicked"] = r.clicked;
		res["hovered"] = r.hovered;
		res["selected"] = *o.selected;
		return res;
	});

	out.emplace_back("problems", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Dictionary();
		String sid = sarg(a, 0, "problems");
		Dictionary d = darg(a, 2);
		Array da = aarg(a, 1);
		int n = da.size();
		cui_diagnostic *diags = arena_vec<cui_diagnostic>(im, (size_t)n);
		for (int i = 0; i < n; i++) {
			Dictionary dd = as_dict(da[i]);
			std::memset(&diags[i], 0, sizeof(cui_diagnostic));
			diags[i].severity = (cui_severity)severity_enum(dd.get("severity", 0), CUI_SEVERITY_ERROR);
			diags[i].message = cstr_opt(im, dd, "message", "");
			diags[i].file = opt_str_null(im, dd, "file", nullptr);
			diags[i].line = opt_int(dd, "line", 0);
			diags[i].column = opt_int(dd, "column", 0);
			diags[i].source = opt_str_null(im, dd, "source", nullptr);
			diags[i].code = opt_str_null(im, dd, "code", nullptr);
		}
		cui_problems_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_Z(d, &o, width);
		EXT_F(d, &o, height);
		EXT_B(d, &o, no_toolbar);
		cui_problems_result r = cui_problems_ex(im->ui, im->strings.intern(to_std(sid)), diags, n, &o);
		Dictionary res;
		res["selected"] = r.selected;
		res["activated"] = r.activated;
		res["shown"] = r.shown;
		return res;
	});

	out.emplace_back("query_builder", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Dictionary();
		String sid = sarg(a, 0, "qb");
		std::string mkey = to_std(sid) + ":query_model";
		Dictionary d = darg(a, 3);
		Array na = aarg(a, 2);
		int cap = std::max(1, opt_int(d, "capacity", std::max(64, (int)na.size() * 2)));
		cap = std::min(cap, 4096);
		if (opt_bool(d, "reset", false)) im->ext_structs.erase(mkey);
		QueryHolder *h = ext_make<QueryHolder>(im, mkey, [&]() {
			auto p = std::make_shared<QueryHolder>();
			p->nodes.assign((size_t)cap, cui_query_node{});
			int n = std::min((int)na.size(), cap);
			for (int i = 0; i < n; i++) fill_query_node(&p->nodes[i], as_dict(na[i]));
			normalize_query_depths(p->nodes.data(), n);
			p->count = n;
			return p;
		});
		int ncap = (int)h->nodes.size();
		if (h->count < 0) h->count = 0;
		if (h->count > ncap) h->count = ncap;
		normalize_query_depths(h->nodes.data(), h->count);
		int fc = 0;
		cui_query_field *fields = make_query_fields(im, arg(a, 1, Array()), &fc);
		cui_query_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_Z(d, &o, width);
		o.max_depth = std::min(32, opt_int(d, "max_depth", 3));
		EXT_B(d, &o, read_only);
		bool changed = cui_query_builder_ex(im->ui, im->strings.intern(to_std(sid)), fields, fc, h->nodes.data(), &h->count, ncap, &o);
		Array nodes_out;
		for (int i = 0; i < h->count && i < ncap; i++) nodes_out.push_back(query_node_to_dict(h->nodes[i]));
		Dictionary res;
		res["changed"] = changed;
		res["count"] = h->count;
		res["nodes"] = nodes_out;
		return res;
	});

	out.emplace_back("query_match", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!im) return false;
		int fc = 0, nc = 0;
		cui_query_field *fields = make_query_fields(im, arg(a, 0, Array()), &fc);
		cui_query_node *nodes = make_query_nodes_arena(im, arg(a, 1, Array()), &nc);
		int vc = 0;
		const char *const *src_values = arr_str(im, arg(a, 2, Array()), &vc);
		const char **values = nullptr;
		if (fc > 0) {
			const char *empty = im->strings.intern(std::string(""));
			values = arena_vec<const char *>(im, (size_t)fc);
			for (int i = 0; i < fc; i++) values[i] = (i < vc && src_values && src_values[i]) ? src_values[i] : empty;
		}
		return cui_query_match(fields, fc, nodes, nc, values);
	});

	out.emplace_back("query_op_name", cat, [](CuiView::Impl *, CuiView *, const Array &a) -> Variant {
		cui_query_type t = (cui_query_type)query_type_enum(arg(a, 0, 0), CUI_QUERY_TEXT);
		const char *s = cui_query_op_name(t, iarg(a, 1, 0));
		return s ? Variant(String::utf8(s)) : Variant();
	});

	out.emplace_back("query_text", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!im) return String();
		int fc = 0, nc = 0;
		cui_query_field *fields = make_query_fields(im, arg(a, 0, Array()), &fc);
		cui_query_node *nodes = make_query_nodes_arena(im, arg(a, 1, Array()), &nc);
		size_t cap = 2048;
		if (arg(a, 2, Variant()).get_type() == Variant::DICTIONARY) cap = (size_t)std::min(1048576, std::max(8, opt_int(darg(a, 2), "cap", 2048)));
		else if (a.size() > 2) cap = (size_t)std::min(1048576, std::max(8, iarg(a, 2, 2048)));
		std::vector<char> buf(cap, 0);
		cui_query_text(fields, fc, nodes, nc, buf.data(), cap);
		return String::utf8(buf.data());
	});

	out.emplace_back("regex_search", cat, [](CuiView::Impl *, CuiView *, const Array &a) -> Variant {
		String pat = sarg(a, 0, "");
		CharString pat_cs = pat.utf8();
		int flags = regex_flags_enum(arg(a, 1, 0), 0);
		String text = sarg(a, 2, "");
		CharString text_cs = text.utf8();
		const char *ts = text_cs.get_data() ? text_cs.get_data() : "";
		int slen = ts ? (int)std::strlen(ts) : 0;
		int tlen = a.size() > 3 ? iarg(a, 3, -1) : -1;
		if (tlen < 0 || tlen > slen) tlen = slen;
		int from = std::max(0, std::min(iarg(a, 4, 0), slen));
		cui_regex_match m;
		std::memset(&m, 0, sizeof m);
		const char *err = nullptr;
		int rc = cui_regex_search(pat_cs.get_data(), flags, ts, tlen, from, &m, &err);
		Array gs, ge, gn;
		for (int g = 0; g < CUI_REGEX_GROUPS; g++) {
			gs.push_back(m.group_start[g]);
			ge.push_back(m.group_end[g]);
			gn.push_back(String::utf8(m.group_name[g]));
		}
		Dictionary res;
		res["result"] = rc;
		res["found"] = rc == 1;
		res["start"] = m.start;
		res["end"] = m.end;
		res["groups"] = m.groups;
		res["group_starts"] = gs;
		res["group_ends"] = ge;
		res["group_names"] = gn;
		res["error"] = err ? String::utf8(err) : String();
		return res;
	});

	out.emplace_back("regex_tester", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Dictionary();
		String sid = sarg(a, 0, "rx");
		Dictionary d = darg(a, 3);
		size_t pcap = (size_t)std::min(1048576, std::max(16, opt_int(d, "pattern_cap", 1024)));
		size_t tcap = (size_t)std::min(1048576, std::max(16, opt_int(d, "text_cap", 16384)));
		size_t pactual = 0, tactual = 0;
		char *pat = tstate(im, sid + ":pattern", pcap, sarg(a, 1, "error|warn"), &pactual);
		char *txt = tstate(im, sid + ":text", tcap, sarg(a, 2, "info: ok\nerror: failed to connect\nwarn: retrying\nfatal error: timeout"), &tactual);
		int *flags = istate(im, sid + ":flags", has_key(d, "flags") ? regex_flags_enum(get_val(d, "flags"), 0) : 0);
		cui_regex_tester_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_Z(d, &o, width);
		EXT_F(d, &o, height);
		o.flags = flags;
		cui_regex_tester_result r = cui_regex_tester_ex(im->ui, im->strings.intern(to_std(sid)), pat, pactual, txt, tactual, &o);
		Dictionary res;
		res["valid"] = r.valid;
		res["matches"] = r.matches;
		res["error"] = r.error ? String::utf8(r.error) : String();
		res["pattern"] = tstate_str(im, sid + ":pattern");
		res["text"] = tstate_str(im, sid + ":text");
		res["flags"] = *flags;
		return res;
	});

	out.emplace_back("request_bar", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Dictionary();
		String sid = sarg(a, 0, "req");
		Dictionary d = darg(a, 3);
		int m_init = a.size() > 1 ? http_method_enum(arg(a, 1, 0), 0) : opt_int(d, "method", 0);
		int *method = istate(im, sid + ":method", m_init);
		size_t cap = (size_t)std::min(1048576, std::max(16, opt_int(d, "cap", 2048)));
		String uinit = a.size() > 2 ? sarg(a, 2, "") : String(d.get("url", "https://api.example.com/v1/items"));
		size_t actual = 0;
		char *url = tstate(im, sid + ":url", cap, uinit, &actual);
		cui_request_bar_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_Z(d, &o, width);
		EXT_B(d, &o, loading);
		EXT_SN(im, d, &o, placeholder);
		cui_request_bar_result r = cui_request_bar_ex(im->ui, im->strings.intern(to_std(sid)), method, url, actual, &o);
		Dictionary res;
		res["send"] = r.send;
		res["cancel"] = r.cancel;
		res["changed"] = r.changed;
		res["method"] = *method;
		res["url"] = tstate_str(im, sid + ":url");
		return res;
	});

	out.emplace_back("response_actions", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Dictionary();
		String sid = sarg(a, 0, "resp");
		Dictionary d = darg(a, 1);
		cui_response_actions_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_SN(im, d, &o, copy_text);
		o.vote = istate(im, sid + ":vote", opt_int(d, "vote", 0));
		EXT_B(d, &o, no_regenerate);
		EXT_B(d, &o, no_share);
		int flags_ret = cui_response_actions_ex(im->ui, im->strings.intern(to_std(sid)), &o);
		Dictionary res;
		res["flags"] = flags_ret;
		res["copy"] = (flags_ret & CUI_RESPONSE_COPY) != 0;
		res["regenerate"] = (flags_ret & CUI_RESPONSE_REGENERATE) != 0;
		res["up"] = (flags_ret & CUI_RESPONSE_UP) != 0;
		res["down"] = (flags_ret & CUI_RESPONSE_DOWN) != 0;
		res["share"] = (flags_ret & CUI_RESPONSE_SHARE) != 0;
		res["vote"] = *o.vote;
		return res;
	});

	out.emplace_back("response_status", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return false;
		cui_response_status(im->ui, iarg(a, 0, 200), dblarg(a, 1, 0.12), dblarg(a, 2, 2048.0));
		return true;
	});

	out.emplace_back("schedule_picker", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Dictionary();
		String sid = sarg(a, 0, "sched");
		Dictionary d = darg(a, 2);
		size_t cap = (size_t)std::min(1048576, std::max(16, opt_int(d, "cap", 256)));
		String init_cron = a.size() > 1 ? sarg(a, 1, "0 9 * * MON-FRI") : String(d.get("cron", "0 9 * * MON-FRI"));
		size_t actual = 0;
		char *cron = tstate(im, sid + ":cron", cap, init_cron, &actual);
		cui_schedule_opts o;
		std::memset(&o, 0, sizeof o);
		o.next_count = 3;
		EXT_Z(d, &o, width);
		o.now = opt_i64(d, "now", 0);
		EXT_B(d, &o, utc);
		EXT_I(d, &o, next_count);
		cui_schedule_result r = cui_schedule_picker_ex(im->ui, im->strings.intern(to_std(sid)), cron, actual, &o);
		Dictionary res;
		res["changed"] = r.changed;
		res["valid"] = r.valid;
		res["next"] = (int64_t)r.next;
		res["cron"] = tstate_str(im, sid + ":cron");
		return res;
	});

	out.emplace_back("stack_trace", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Dictionary();
		String sid = sarg(a, 0, "stk");
		Dictionary d = darg(a, 2);
		Array fa = aarg(a, 1);
		int n = fa.size();
		cui_stack_frame *frames = arena_vec<cui_stack_frame>(im, (size_t)n);
		for (int i = 0; i < n; i++) {
			Dictionary fd = as_dict(fa[i]);
			std::memset(&frames[i], 0, sizeof(cui_stack_frame));
			frames[i].function = opt_str_null(im, fd, "function", nullptr);
			frames[i].file = opt_str_null(im, fd, "file", nullptr);
			frames[i].line = opt_int(fd, "line", 0);
			frames[i].column = opt_int(fd, "column", 0);
			frames[i].external = opt_bool(fd, "external", false);
			if (has_key(fd, "source")) {
				int sc = 0;
				const char *const *src = arr_str(im, get_val(fd, "source"), &sc);
				frames[i].source = src;
				frames[i].source_count = sc;
			}
			frames[i].source_first = opt_int(fd, "source_first", 0);
		}
		cui_stack_trace_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_Z(d, &o, width);
		EXT_SN(im, d, &o, title);
		EXT_SN(im, d, &o, message);
		EXT_SN(im, d, &o, lang);
		cui_stack_trace_result r = cui_stack_trace_ex(im->ui, im->strings.intern(to_std(sid)), frames, n, &o);
		Dictionary res;
		res["clicked"] = r.clicked;
		return res;
	});

	out.emplace_back("test_explorer", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Dictionary();
		String sid = sarg(a, 0, "tests");
		Dictionary d = darg(a, 2);
		Array ta = aarg(a, 1);
		int n = ta.size();
		cui_test_item *items = arena_vec<cui_test_item>(im, (size_t)n);
		for (int i = 0; i < n; i++) {
			Dictionary td = as_dict(ta[i]);
			std::memset(&items[i], 0, sizeof(cui_test_item));
			items[i].name = cstr_opt(im, td, "name", "");
			items[i].depth = opt_int(td, "depth", 0);
			items[i].status = (cui_job_status)job_status_enum(td.get("status", 0), CUI_JOB_PENDING);
			items[i].duration = opt_float(td, "duration", -1.0f);
			items[i].message = opt_str_null(im, td, "message", nullptr);
		}
		cui_test_explorer_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_Z(d, &o, width);
		EXT_F(d, &o, height);
		cui_test_explorer_result r = cui_test_explorer_ex(im->ui, im->strings.intern(to_std(sid)), items, n, &o);
		Dictionary res;
		res["selected"] = r.selected;
		res["activated"] = r.activated;
		res["run"] = r.run;
		res["run_all"] = r.run_all;
		res["passed"] = r.passed;
		res["failed"] = r.failed;
		res["skipped"] = r.skipped;
		res["total"] = r.total;
		return res;
	});

	out.emplace_back("trace_sort", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!im) return Array();
		int n = 0;
		cui_trace_span *spans = make_trace_spans(im, arg(a, 0, Array()), &n);
		cui_trace_sort(spans, n);
		Array out_arr;
		for (int i = 0; i < n; i++) out_arr.push_back(trace_span_dict(spans[i]));
		return out_arr;
	});

	out.emplace_back("trace_span_rect", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready_ui(im)) return rect_dict(cui_rect{ 0, 0, 0, 0 });
		cui_id tid = 0;
		Dictionary sd;
		if (a.size() <= 1) {
			tid = cui_last_id(im->ui);
			sd = as_dict(arg(a, 0, Dictionary()));
		} else {
			Variant tv = arg(a, 0, Variant());
			if (tv.get_type() == Variant::STRING || tv.get_type() == Variant::STRING_NAME) {
				tid = cui_make_id(im->ui, cstr(im, a, 0, ""));
			} else if (tv.get_type() == Variant::INT || tv.get_type() == Variant::FLOAT) {
				tid = (cui_id)(uint64_t)(int64_t)tv;
			} else {
				tid = cui_last_id(im->ui);
			}
			sd = as_dict(arg(a, 1, Dictionary()));
		}
		cui_trace_span span;
		std::memset(&span, 0, sizeof span);
		span.start = opt_dbl(sd, "start", 0.0);
		span.end = opt_dbl(sd, "end", 0.0);
		span.track = opt_int(sd, "track", 0);
		span.depth = opt_int(sd, "depth", 0);
		return rect_dict(cui_trace_span_rect(im->ui, tid, &span));
	});

	out.emplace_back("trace_view", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Dictionary();
		String sid = sarg(a, 0, "trace");
		Dictionary d = darg(a, 3);
		std::string tkey = to_std(sid) + ":tracks_model";
		Array tra = aarg(a, 1);
		if (opt_bool(d, "reset_tracks", false)) im->ext_structs.erase(tkey);
		TracksHolder *th = ext_make<TracksHolder>(im, tkey, [&]() {
			auto p = std::make_shared<TracksHolder>();
			int tn = tra.size();
			p->tracks.assign((size_t)tn, cui_trace_track{});
			p->names.resize((size_t)tn);
			for (int i = 0; i < tn; i++) {
				Dictionary td = as_dict(tra[i]);
				p->names[i] = to_std(String(td.get("name", String("Lane ") + String::num_int64(i))));
				p->tracks[i].name = nullptr;
				p->tracks[i].collapsed = opt_bool(td, "collapsed", false);
			}
			return p;
		});
		if ((int)th->tracks.size() != tra.size()) {
			im->ext_structs.erase(tkey);
			th = ext_make<TracksHolder>(im, tkey, [&]() {
				auto p = std::make_shared<TracksHolder>();
				int tn = tra.size();
				p->tracks.assign((size_t)tn, cui_trace_track{});
				p->names.resize((size_t)tn);
				for (int i = 0; i < tn; i++) {
					Dictionary td = as_dict(tra[i]);
					p->names[i] = to_std(String(td.get("name", String("Lane ") + String::num_int64(i))));
					p->tracks[i].name = nullptr;
					p->tracks[i].collapsed = opt_bool(td, "collapsed", false);
				}
				return p;
			});
		}
		int tc = (int)th->tracks.size();
		for (int i = 0; i < tc; i++) th->tracks[i].name = im->strings.intern(th->names[i]);

		int sc = 0;
		cui_trace_span *spans = make_trace_spans(im, arg(a, 2, Array()), &sc);
		if (tc > 0) {
			for (int i = 0; i < sc; i++) {
				if (spans[i].track < 0) spans[i].track = 0;
				else if (spans[i].track >= tc) spans[i].track = tc - 1;
			}
		} else {
			sc = 0;
		}
		if (opt_bool(d, "sort_spans", false)) cui_trace_sort(spans, sc);

		std::string vkey = to_std(sid) + ":trace_view";
		if (opt_bool(d, "reset_view", false)) im->ext_structs.erase(vkey);
		cui_trace_view *view = ext_make<cui_trace_view>(im, vkey, [&]() {
			auto v = std::make_shared<cui_trace_view>();
			std::memset(v.get(), 0, sizeof(cui_trace_view));
			Dictionary vd = as_dict(d.get("view", Dictionary()));
			v->start = opt_dbl(vd, "start", 0.0);
			v->end = opt_dbl(vd, "end", 0.0);
			v->scroll = (float)opt_dbl(vd, "scroll", 0.0);
			v->mark_start = opt_dbl(vd, "mark_start", 0.0);
			v->mark_end = opt_dbl(vd, "mark_end", 0.0);
			return v;
		});
		int *sel = istate(im, sid + ":selected", opt_int(d, "selected", -1));

		cui_trace_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_Z(d, &o, width);
		EXT_F(d, &o, height);
		EXT_F(d, &o, row_height);
		if (has_key(d, "markers")) {
			Array ma = as_arr(get_val(d, "markers"));
			int mn = ma.size();
			cui_trace_marker *mm = arena_vec<cui_trace_marker>(im, (size_t)mn);
			for (int i = 0; i < mn; i++) {
				Dictionary md = as_dict(ma[i]);
				mm[i].name = cstr_opt(im, md, "name", "");
				mm[i].time = opt_dbl(md, "time", 0.0);
				mm[i].tone = (cui_tone)tone_fn(md.get("tone", 0), CUI_TONE_NEUTRAL);
			}
			o.markers = mm;
			o.marker_count = mn;
		}
		if (has_key(d, "links")) {
			Array la = as_arr(get_val(d, "links"));
			int ln = la.size();
			cui_trace_link *ll = arena_vec<cui_trace_link>(im, (size_t)ln);
			for (int i = 0; i < ln; i++) {
				Dictionary ld = as_dict(la[i]);
				ll[i].from = opt_int(ld, "from", 0);
				ll[i].to = opt_int(ld, "to", 0);
				ll[i].tone = (cui_tone)tone_fn(ld.get("tone", 0), CUI_TONE_NEUTRAL);
				ll[i].width = opt_float(ld, "width", 1.25f);
				ll[i].dashed = opt_bool(ld, "dashed", false);
			}
			o.links = ll;
			o.link_count = ln;
		}
		if (has_key(d, "colors")) o.colors = arr_color(im, get_val(d, "colors"), &o.color_count);
		o.clock_epoch = opt_dbl(d, "clock_epoch", 0.0);
		EXT_B(d, &o, utc);
		EXT_F(d, &o, gutter_width);

		cui_trace_result r = cui_trace_view_ex(im->ui, im->strings.intern(to_std(sid)), th->tracks.data(), tc, spans, sc, view, sel, &o);
		Dictionary vd;
		vd["start"] = view->start;
		vd["end"] = view->end;
		vd["scroll"] = view->scroll;
		vd["mark_start"] = view->mark_start;
		vd["mark_end"] = view->mark_end;
		Dictionary res;
		res["selection_changed"] = r.selection_changed;
		res["view_changed"] = r.view_changed;
		res["hovered"] = r.hovered;
		res["hovered_link"] = r.hovered_link;
		res["hovered_track"] = r.hovered_track;
		res["has_hover_time"] = r.has_hover_time;
		res["hover_time"] = r.hover_time;
		res["selected"] = *sel;
		res["trace_id"] = (int64_t)(uint64_t)cui_last_id(im->ui);
		res["view"] = vd;
		return res;
	});

	out.emplace_back("url_params", cat, [](CuiView::Impl *, CuiView *, const Array &a) -> Variant {
		size_t cap = 64;
		if (a.size() > 1) {
			Variant cv = a[1];
			cap = cv.get_type() == Variant::DICTIONARY ? (size_t)std::max(1, opt_int(as_dict(cv), "cap", 64)) : (size_t)std::max(1, (int)(int64_t)cv);
		}
		if (cap > 4096) cap = 4096;
		std::vector<cui_kv_pair> pairs(cap);
		std::memset(pairs.data(), 0, sizeof(cui_kv_pair) * cap);
		CharString ucs = sarg(a, 0, "").utf8();
		int n = cui_url_params(ucs.get_data(), pairs.data(), (int)cap);
		Array arr;
		for (int i = 0; i < n && i < (int)cap; i++) {
			Dictionary d;
			d["key"] = String::utf8(pairs[i].key);
			d["value"] = String::utf8(pairs[i].value);
			d["enabled"] = pairs[i].enabled;
			d["secret"] = pairs[i].secret;
			arr.push_back(d);
		}
		Dictionary res;
		res["count"] = n;
		res["pairs"] = arr;
		return res;
	});

	out.emplace_back("url_set_params", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!im) return Dictionary();
		size_t cap = 2048;
		if (a.size() > 2) {
			Variant cv = a[2];
			cap = cv.get_type() == Variant::DICTIONARY ? (size_t)std::max(64, opt_int(as_dict(cv), "cap", 2048)) : (size_t)std::max(64, (int)(int64_t)cv);
		}
		if (cap > 4 * 1024 * 1024) cap = 4 * 1024 * 1024;
		std::vector<char> buf(cap, 0);
		CharString uin = sarg(a, 0, "").utf8();
		const char *up = uin.get_data() ? uin.get_data() : "";
		std::snprintf(buf.data(), cap, "%s", up);
		Array pa = aarg(a, 1);
		int n = pa.size();
		cui_kv_pair *kv = arena_vec<cui_kv_pair>(im, (size_t)n);
		std::memset(kv, 0, sizeof(cui_kv_pair) * (size_t)n);
		for (int i = 0; i < n; i++) {
			Dictionary pd = as_dict(pa[i]);
			std::snprintf(kv[i].key, sizeof kv[i].key, "%s", to_std(String(pd.get("key", ""))).c_str());
			std::snprintf(kv[i].value, sizeof kv[i].value, "%s", to_std(String(pd.get("value", ""))).c_str());
			kv[i].enabled = opt_bool(pd, "enabled", true);
			kv[i].secret = opt_bool(pd, "secret", false);
		}
		bool ok = cui_url_set_params(buf.data(), cap, kv, n);
		Dictionary res;
		res["ok"] = ok;
		res["url"] = String::utf8(buf.data());
		return res;
	});
}
} // namespace

CUI_EXT_REGISTER(build_devtools)

} // namespace cui_ext
} // namespace godot

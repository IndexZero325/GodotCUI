#include "cui_ext.h"

#include <cmath>
#include <cstring>

namespace godot {
namespace cui_ext {

namespace {

const char *resolve_icon(CuiView::Impl *im, const Variant &v) {
	if (!im || v.get_type() == Variant::NIL) return nullptr;
	String s = String(v);
	if (s.is_empty()) return nullptr;
	struct ExtraIcon { const char *name; const char *glyph; };
	static const ExtraIcon extra[] = {
		{ "bold", CUI_ICON_BOLD }, { "italic", CUI_ICON_ITALIC }, { "underline", CUI_ICON_UNDERLINE },
		{ "save", CUI_ICON_SAVE }, { "undo", CUI_ICON_UNDO_2 }, { "undo_2", CUI_ICON_UNDO_2 },
		{ "redo", CUI_ICON_REDO_2 }, { "redo_2", CUI_ICON_REDO_2 }, { "code", CUI_ICON_CODE },
		{ "terminal", CUI_ICON_TERMINAL }, { "scissors", CUI_ICON_SCISSORS }, { "play", CUI_ICON_PLAY },
		{ "pause", CUI_ICON_PAUSE }, { "file_text", CUI_ICON_FILE_TEXT },
	};
	for (const auto &e : extra) {
		if (s == String::utf8(e.name)) return e.glyph;
	}
	return icon_cstr(s, im->strings);
}

const char *arg_icon(CuiView::Impl *im, const Array &a, int idx) {
	Variant v = arg(a, idx, Variant());
	return resolve_icon(im, v);
}

String opt_string(const Dictionary &d, const char *key, const String &def = String()) {
	if (!has_key(d, key)) return def;
	Variant v = get_val(d, key);
	return v.get_type() == Variant::NIL ? def : String(v);
}

Variant to_array(const Variant &v) {
	if (v.get_type() == Variant::ARRAY) return v;
	Array out;
	if (v.get_type() == Variant::PACKED_STRING_ARRAY) {
		PackedStringArray ps = v;
		for (int i = 0; i < ps.size(); i++) out.push_back(ps[i]);
	}
	return out;
}

const char *const *icon_cstr_array(CuiView::Impl *im, const Variant &v, int min_count, int *out_src_count = nullptr) {
	Array arr = to_array(v);
	int src_n = arr.size();
	if (out_src_count) *out_src_count = src_n;
	if (src_n <= 0 && min_count <= 0) return nullptr;
	int n = min_count > src_n ? min_count : src_n;
	const char **dst = arena_vec<const char *>(im, (size_t)n);
	for (int i = 0; i < n; i++) dst[i] = (i < src_n) ? resolve_icon(im, arr[i]) : nullptr;
	return dst;
}

const char *const *str_cstr_array_padded(CuiView::Impl *im, const Variant &v, int min_count) {
	Array arr = to_array(v);
	int src_n = arr.size();
	if (src_n <= 0) return nullptr;
	int n = min_count > src_n ? min_count : src_n;
	const char **dst = arena_vec<const char *>(im, (size_t)n);
	for (int i = 0; i < n; i++) dst[i] = (i < src_n) ? im->strings.intern(to_std(String(arr[i]))) : "";
	return dst;
}

cui_tone read_tone(const Dictionary &d, const char *key, cui_tone def = CUI_TONE_NEUTRAL) {
	if (!has_key(d, key)) return def;
	return (cui_tone)parse_tone(get_val(d, key), (int)def);
}

void fill_tool_opts(CuiView::Impl *im, const Dictionary &d, cui_tool_opts &o, const String &toggle_fallback, bool allow_toggle) {
	std::memset(&o, 0, sizeof o);
	o.label = cstr_opt_null(im, d, "label");
	o.tooltip = cstr_opt_null(im, d, "tooltip");
	o.shortcut = cstr_opt_null(im, d, "shortcut");
	EXT_B(d, &o, disabled);
	o.tone = read_tone(d, "tone", CUI_TONE_NEUTRAL);
	EXT_B(d, &o, flyout);
	if (allow_toggle && has_key(d, "toggle")) {
		String tk = d.get("toggle_id", Variant());
		if (tk.is_empty()) tk = toggle_fallback;
		if (tk.is_empty()) tk = "default";
		String skey = tk.begins_with("toolbar_toggle:") ? tk : String("toolbar_toggle:") + tk;
		o.toggle = bstate(im, skey, opt_bool(d, "toggle", false));
	}
}

void fill_status_item_opts(CuiView::Impl *im, const Dictionary &d, cui_status_item_opts &o) {
	std::memset(&o, 0, sizeof o);
	o.icon = has_key(d, "icon") ? resolve_icon(im, get_val(d, "icon")) : nullptr;
	o.tone = read_tone(d, "tone", CUI_TONE_NEUTRAL);
	o.tooltip = cstr_opt_null(im, d, "tooltip");
	EXT_B(d, &o, disabled);
}

void build_nav_chrome(RegList &out) {
	const std::string cat = "导航与工具栏";

	out.emplace_back("accordion_begin", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		String key = sarg(a, 2, "");
		if (key.is_empty()) key = sarg(a, 0, "accordion");
		bool *op = bstate(im, String("accordion:") + key, barg(a, 1, false));
		bool before = *op;
		bool ret = cui_accordion_begin(im->ui, cstr(im, a, 0, "折叠面板"), op);
		if (ret) push_scope(im, "accordion", [](cui_ctx *u) { cui_accordion_end(u); });
		else push_scope(im, "accordion_closed", [](cui_ctx *) {});
		Dictionary r;
		r["open"] = *op;
		r["changed"] = (*op != before);
		r["body_open"] = ret;
		return r;
	});

	out.emplace_back("accordion_end", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im) || im->ext_scopes.empty()) return false;
		std::string top = im->ext_scopes.back().first;
		if (top == "accordion") {
			im->ext_scopes.pop_back();
			cui_accordion_end(im->ui);
			return true;
		}
		if (top == "accordion_closed") {
			im->ext_scopes.pop_back();
			return true;
		}
		return false;
	});

	out.emplace_back("card_begin", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		Dictionary d = darg(a, 0);
		cui_card_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_SN(im, d, &o, id);
		EXT_Z(d, &o, width);
		EXT_Z(d, &o, height);
		EXT_F(d, &o, min_width);
		EXT_F(d, &o, max_width);
		EXT_F(d, &o, pad);
		EXT_F(d, &o, pad_x);
		EXT_F(d, &o, pad_y);
		EXT_F(d, &o, gap);
		if (has_key(d, "dir")) o.dir = (cui_dir)parse_dir(get_val(d, "dir"), CUI_COLUMN);
		if (has_key(d, "align")) o.align = (cui_align)parse_align(get_val(d, "align"), CUI_ALIGN_DEFAULT);
		EXT_B(d, &o, wrap);
		EXT_B(d, &o, hoverable);
		EXT_B(d, &o, muted);
		EXT_B(d, &o, selected);
		bool clicked = cui_card_begin(im->ui, &o);
		push_scope(im, "card", [](cui_ctx *u) { cui_card_end(u); });
		return clicked;
	});

	out.emplace_back("card_end", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im)) return false;
		if (pop_scope(im, "card")) {
			cui_card_end(im->ui);
			return true;
		}
		return false;
	});

	out.emplace_back("split_begin", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		String id = sarg(a, 0, "split");
		String skey = String("split:") + id + ":ratio";
		float *rp = fstate(im, skey, farg(a, 1, 0.5f));
		Dictionary d = darg(a, 2);
		cui_split_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_B(d, &o, vertical);
		EXT_F(d, &o, min_first);
		EXT_F(d, &o, min_second);
		EXT_Z(d, &o, width);
		EXT_Z(d, &o, height);
		float before = *rp;
		cui_split_begin(im->ui, im->strings.intern(to_std(id)), rp, &o);
		push_scope(im, "split", [](cui_ctx *u) { cui_split_end(u); });
		return res_changed("ratio", (double)*rp, std::fabs(*rp - before) > 1e-6f);
	});

	out.emplace_back("split_next", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im)) return false;
		cui_split_next(im->ui);
		return true;
	});

	out.emplace_back("split_end", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im)) return false;
		if (pop_scope(im, "split")) {
			cui_split_end(im->ui);
			return true;
		}
		return false;
	});

	out.emplace_back("tabs", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		String id = sarg(a, 0, "tabs");
		String skey = String("tabs:") + id + ":index";
		int *idx = istate(im, skey, iarg(a, 2, 0));
		int count = 0;
		const char *const *items = arr_str(im, arg(a, 1, Array()), &count);
		Dictionary d = darg(a, 3);
		cui_tabs_opts o;
		std::memset(&o, 0, sizeof o);
		if (has_key(d, "variant")) o.variant = (cui_tabs_variant)named_enum(get_val(d, "variant"), (int)o.variant, {{"underline", CUI_TABS_UNDERLINE}, {"pill", CUI_TABS_PILL}});
		o.icons = icon_cstr_array(im, d.get("icons", Array()), count);
		EXT_B(d, &o, full_width);
		o.badges = str_cstr_array_padded(im, d.get("badges", Array()), count);
		if (has_key(d, "size")) o.size = (cui_control_size)parse_control_size(get_val(d, "size"), CUI_SIZE_MD);
		bool ret = cui_tabs_ex(im->ui, im->strings.intern(to_std(id)), items, count, idx, &o);
		return res_changed("index", *idx, ret);
	});

	out.emplace_back("doc_tabs", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		String id = sarg(a, 0, "doc_tabs");
		String skey = String("doc_tabs:") + id + ":selected";
		int *sel = istate(im, skey, iarg(a, 2, 0));
		Array arr = aarg(a, 1);
		int n = arr.size();
		cui_doc_tab *tabs = n > 0 ? arena_vec<cui_doc_tab>(im, (size_t)n) : nullptr;
		for (int i = 0; i < n; i++) {
			Variant tv = arr[i];
			std::memset(&tabs[i], 0, sizeof(cui_doc_tab));
			if (tv.get_type() == Variant::DICTIONARY) {
				Dictionary td = tv;
				String title = String(td.get("title", ""));
				tabs[i].title = im->strings.intern(to_std(title));
				tabs[i].icon = resolve_icon(im, td.get("icon", Variant()));
				Variant tt = td.get("tooltip", Variant());
				tabs[i].tooltip = tt.get_type() == Variant::NIL ? nullptr : im->strings.intern(to_std(String(tt)));
				tabs[i].dirty = (bool)td.get("dirty", false);
			} else {
				tabs[i].title = im->strings.intern(to_std(String(tv)));
			}
		}
		Dictionary d = darg(a, 3);
		cui_doc_tabs_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_B(d, &o, shortcuts);
		EXT_B(d, &o, no_close);
		EXT_B(d, &o, no_reorder);
		cui_doc_tabs_result r = cui_doc_tabs_ex(im->ui, im->strings.intern(to_std(id)), tabs, n, sel, &o);
		if (n > 0) {
			if (*sel < 0) *sel = 0;
			if (*sel >= n) *sel = n - 1;
		} else {
			*sel = 0;
		}
		Dictionary out;
		out["changed"] = r.changed;
		out["selected"] = *sel;
		out["close"] = r.close;
		out["move_from"] = r.move_from;
		out["move_to"] = r.move_to;
		return out;
	});

	out.emplace_back("tab_bar", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		String id = sarg(a, 0, "tab_bar");
		String skey = String("tab_bar:") + id + ":selected";
		int *sel = istate(im, skey, iarg(a, 2, 0));
		Array arr = aarg(a, 1);
		int n = arr.size();
		cui_tab_bar_item *items = n > 0 ? arena_vec<cui_tab_bar_item>(im, (size_t)n) : nullptr;
		for (int i = 0; i < n; i++) {
			Variant iv = arr[i];
			std::memset(&items[i], 0, sizeof(cui_tab_bar_item));
			if (iv.get_type() == Variant::DICTIONARY) {
				Dictionary td = iv;
				items[i].icon = has_key(td, "icon") ? resolve_icon(im, get_val(td, "icon")) : nullptr;
				Variant lv = td.get("label", Variant());
				items[i].label = lv.get_type() == Variant::NIL ? nullptr : im->strings.intern(to_std(String(lv)));
				items[i].badge = (int)(int64_t)td.get("badge", 0);
			} else {
				items[i].label = im->strings.intern(to_std(String(iv)));
			}
		}
		Dictionary d = darg(a, 3);
		cui_tab_bar_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_Z(d, &o, width);
		EXT_B(d, &o, labels_on_selected_only);
		bool changed = cui_tab_bar_ex(im->ui, im->strings.intern(to_std(id)), items, n, sel, &o);
		if (n > 0) {
			if (*sel < 0) *sel = 0;
			if (*sel >= n) *sel = n - 1;
		} else {
			*sel = 0;
		}
		return res_changed("selected", *sel, changed);
	});

	out.emplace_back("nav_item", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		Dictionary d = darg(a, 1);
		cui_nav_opts o;
		std::memset(&o, 0, sizeof o);
		if (has_key(d, "icon")) o.icon = resolve_icon(im, get_val(d, "icon"));
		EXT_SN(im, d, &o, badge);
		EXT_B(d, &o, selected);
		EXT_SN(im, d, &o, group);
		return cui_nav_item_ex(im->ui, cstr(im, a, 0, "导航项"), &o);
	});

	out.emplace_back("nav_section", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		cui_nav_section(im->ui, cstr(im, a, 0, "分组"));
		return true;
	});

	out.emplace_back("breadcrumb", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return -1;
		int count = 0;
		const char *const *items = arr_str(im, arg(a, 0, Array()), &count);
		return cui_breadcrumb(im->ui, items, count);
	});

	out.emplace_back("pagination", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		String id = sarg(a, 0, "page");
		String skey = String("pagination:") + id + ":page";
		int *page = istate(im, skey, iarg(a, 1, 0));
		int page_count = iarg(a, 2, 1);
		if (page_count < 1) page_count = 1;
		bool ret = cui_pagination(im->ui, im->strings.intern(to_std(id)), page, page_count);
		return res_changed("page", *page, ret);
	});

	out.emplace_back("stepper", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		int count = 0;
		const char *const *steps = arr_str(im, arg(a, 0, Array()), &count);
		cui_stepper(im->ui, steps, count, iarg(a, 1, 0));
		return true;
	});

	out.emplace_back("toolbar_begin", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		String id = sarg(a, 0, "toolbar");
		Dictionary d = darg(a, 1);
		cui_toolbar_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_B(d, &o, no_border);
		if (has_key(d, "style")) o.style = (cui_toolbar_style)named_enum(get_val(d, "style"), (int)o.style, {{"plain", CUI_TOOLBAR_PLAIN}, {"grouped", CUI_TOOLBAR_GROUPED}, {"floating", CUI_TOOLBAR_FLOATING}});
		cui_toolbar_begin(im->ui, im->strings.intern(to_std(id)), &o);
		push_scope(im, "toolbar", [](cui_ctx *u) { cui_toolbar_end(u); });
		return true;
	});

	out.emplace_back("toolbar_end", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im)) return false;
		if (pop_scope(im, "toolbar")) {
			cui_toolbar_end(im->ui);
			return true;
		}
		return false;
	});

	out.emplace_back("toolbar_button", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return false;
		Dictionary d = darg(a, 1);
		cui_tool_opts o;
		String fallback = opt_string(d, "label", "");
		if (fallback.is_empty()) fallback = opt_string(d, "tooltip", "");
		fill_tool_opts(im, d, o, fallback, true);
		return cui_toolbar_button_ex(im->ui, arg_icon(im, a, 0), &o);
	});

	out.emplace_back("toolbar_separator", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im)) return false;
		cui_toolbar_separator(im->ui);
		return true;
	});

	out.emplace_back("toolbar_spacer", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im)) return false;
		cui_toolbar_spacer(im->ui);
		return true;
	});

	out.emplace_back("toolbar_group_begin", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im)) return false;
		cui_toolbar_group_begin(im->ui);
		push_scope(im, "toolbar_group", [](cui_ctx *u) { cui_toolbar_group_end(u); });
		return true;
	});

	out.emplace_back("toolbar_group_end", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im)) return false;
		if (pop_scope(im, "toolbar_group")) {
			cui_toolbar_group_end(im->ui);
			return true;
		}
		return false;
	});

	out.emplace_back("toolbar_radio", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		String id = sarg(a, 0, "radio");
		String skey = String("toolbar_radio:") + id + ":index";
		int *idx = istate(im, skey, iarg(a, 2, 0));
		int count = 0;
		const char *const *icons = icon_cstr_array(im, arg(a, 1, Array()), 0, &count);
		Dictionary d = darg(a, 3);
		cui_toolbar_radio_opts o;
		std::memset(&o, 0, sizeof o);
		o.labels = str_cstr_array_padded(im, d.get("labels", Array()), count);
		bool ret = cui_toolbar_radio_ex(im->ui, im->strings.intern(to_std(id)), icons, count, idx, &o);
		return res_changed("index", *idx, ret);
	});

	out.emplace_back("toolbar_primary", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return false;
		Dictionary d = darg(a, 1);
		cui_tool_opts o;
		String fallback = opt_string(d, "label", "");
		fill_tool_opts(im, d, o, fallback, false);
		return cui_toolbar_primary_ex(im->ui, arg_icon(im, a, 0), &o);
	});

	out.emplace_back("toolbar_cycle", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		String id = sarg(a, 0, "cycle");
		String skey = String("toolbar_cycle:") + id + ":index";
		int *idx = istate(im, skey, iarg(a, 2, 0));
		int count = 0;
		const char *const *items = arr_str(im, arg(a, 1, Array()), &count);
		Dictionary d = darg(a, 3);
		cui_tool_opts o;
		fill_tool_opts(im, d, o, "", false);
		bool ret = cui_toolbar_cycle_ex(im->ui, im->strings.intern(to_std(id)), items, count, idx, &o);
		return res_changed("index", *idx, ret);
	});

	out.emplace_back("flyout_mark", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im)) return false;
		cui_flyout_mark(im->ui);
		return true;
	});

	out.emplace_back("status_bar_begin", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		String id = sarg(a, 0, "status_bar");
		Dictionary d = darg(a, 1);
		cui_status_bar_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_B(d, &o, no_border);
		cui_status_bar_begin(im->ui, im->strings.intern(to_std(id)), &o);
		push_scope(im, "status_bar", [](cui_ctx *u) { cui_status_bar_end(u); });
		return true;
	});

	out.emplace_back("status_bar_end", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im)) return false;
		if (pop_scope(im, "status_bar")) {
			cui_status_bar_end(im->ui);
			return true;
		}
		return false;
	});

	out.emplace_back("status_bar_spacer", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im)) return false;
		cui_status_bar_spacer(im->ui);
		return true;
	});

	out.emplace_back("status_bar_text", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		Dictionary d = darg(a, 1);
		cui_status_item_opts o;
		fill_status_item_opts(im, d, o);
		cui_status_bar_text_ex(im->ui, cstr(im, a, 0, ""), &o);
		return true;
	});

	out.emplace_back("status_bar_item", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return false;
		Dictionary d = darg(a, 1);
		cui_status_item_opts o;
		fill_status_item_opts(im, d, o);
		return cui_status_bar_item_ex(im->ui, cstr(im, a, 0, ""), &o);
	});

	out.emplace_back("status_bar_progress", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		Dictionary d = darg(a, 1);
		cui_status_progress_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_SN(im, d, &o, label);
		EXT_B(d, &o, indeterminate);
		EXT_F(d, &o, width);
		cui_status_bar_progress_ex(im->ui, farg(a, 0, 0.0f), &o);
		return true;
	});

	out.emplace_back("kbd", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		cui_kbd(im->ui, cstr(im, a, 0, "Ctrl K"));
		return true;
	});

	out.emplace_back("scroll_to", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return false;
		cui_scroll_to(im->ui, cstr(im, a, 0, "scroll"), farg(a, 1, 0.0f));
		return true;
	});

	out.emplace_back("scroll_reveal", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return false;
		Variant rv = arg(a, 1, Variant());
		cui_id row = 0;
		if (rv.get_type() == Variant::INT || rv.get_type() == Variant::FLOAT) {
			row = (cui_id)(uint32_t)(int64_t)rv;
		} else if (rv.get_type() == Variant::STRING || rv.get_type() == Variant::STRING_NAME) {
			String rs = rv;
			row = (rs.is_empty() || rs == "last") ? cui_last_id(im->ui) : cui_make_id(im->ui, im->strings.intern(to_std(rs)));
		} else {
			row = cui_last_id(im->ui);
		}
		cui_scroll_reveal(im->ui, cstr(im, a, 0, "scroll"), row);
		return true;
	});
}

} // namespace

CUI_EXT_REGISTER(build_nav_chrome)
} // namespace cui_ext
} // namespace godot

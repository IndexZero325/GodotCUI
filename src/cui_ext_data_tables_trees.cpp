#include "cui_ext.h"

#include <cstdint>
#include <cstdio>
#include <cstring>
#include <memory>
#include <string>
#include <vector>

namespace godot {
namespace cui_ext {

namespace {

int text_align_enum(const Variant &v, int def) {
	return named_enum(v, def, {{"start", CUI_TEXT_START}, {"center", CUI_TEXT_CENTER}, {"right", CUI_TEXT_RIGHT}, {"left", CUI_TEXT_LEFT}, {"end", CUI_TEXT_END}});
}

int control_size_enum(const Variant &v, int def) {
	return named_enum(v, def, {{"md", CUI_SIZE_MD}, {"sm", CUI_SIZE_SM}, {"lg", CUI_SIZE_LG}, {"medium", CUI_SIZE_MD}, {"small", CUI_SIZE_SM}, {"large", CUI_SIZE_LG}});
}

const char *opt_icon_val(CuiView::Impl *im, const Dictionary &d, const char *key) {
	if (!has_key(d, key)) return nullptr;
	Variant v = get_val(d, key);
	if (v.get_type() == Variant::NIL) return nullptr;
	String s = v;
	if (s.is_empty()) return nullptr;
	return icon_cstr(s, im->strings);
}

const char *icon_pos(CuiView::Impl *im, const Array &a, int i) {
	Variant v = arg(a, i, Variant());
	if (v.get_type() == Variant::NIL) return nullptr;
	String s = v;
	if (s.is_empty()) return nullptr;
	return icon_cstr(s, im->strings);
}

struct TableTrack {
	cui_table_sort *sort = nullptr;
};

struct BoolArrayHolder {
	bool *data = nullptr;
	int count = 0;
	BoolArrayHolder() = default;
	explicit BoolArrayHolder(int n) { reset(n, Array()); }
	BoolArrayHolder(const Array &init, int n) { reset(n, init); }
	BoolArrayHolder(const BoolArrayHolder &) = delete;
	BoolArrayHolder &operator=(const BoolArrayHolder &) = delete;
	~BoolArrayHolder() { delete[] data; }

	void reset(int n, const Array &init) {
		delete[] data;
		count = n > 0 ? n : 1;
		data = new bool[count]();
		for (int i = 0; i < count; i++) data[i] = i < init.size() ? (bool)init[i] : false;
	}
};

cui_table_sort *get_sort(CuiView::Impl *im, const String &id, const Variant &sv) {
	std::string key = to_std(id) + ":sort";
	auto it = im->ext_structs.find(key);
	if (it != im->ext_structs.end()) return static_cast<cui_table_sort *>(it->second.get());
	cui_table_sort init;
	init.column = -1;
	init.descending = false;
	init.clearable = false;
	if (sv.get_type() == Variant::DICTIONARY) {
		Dictionary sd = sv;
		init.column = cui_detail::opt_int(sd, "column", -1);
		init.descending = cui_detail::opt_bool(sd, "descending", false);
		init.clearable = cui_detail::opt_bool(sd, "clearable", false);
	}
	return ext_obj<cui_table_sort>(im, key, init);
}

Dictionary sort_to_dict(cui_table_sort *s) {
	Dictionary d;
	if (s) {
		d["column"] = s->column;
		d["descending"] = s->descending;
		d["clearable"] = s->clearable;
	} else {
		d["column"] = -1;
		d["descending"] = false;
		d["clearable"] = false;
	}
	return d;
}

BoolArrayHolder *get_bool_array(CuiView::Impl *im, const String &key, int count, const Array &init) {
	std::string k = to_std(key);
	auto it = im->ext_structs.find(k);
	BoolArrayHolder *h = nullptr;
	if (it == im->ext_structs.end()) {
		auto sp = std::make_shared<BoolArrayHolder>(init, count);
		h = sp.get();
		im->ext_structs.emplace(k, sp);
		return h;
	}
	h = static_cast<BoolArrayHolder *>(it->second.get());
	if (h->count != (count > 0 ? count : 1)) h->reset(count, init);
	return h;
}

Array bools_to_array(const BoolArrayHolder *h) {
	Array out;
	if (h && h->data) {
		for (int i = 0; i < h->count; i++) out.push_back(h->data[i]);
	}
	return out;
}

struct GridLastInfo {
	BoolArrayHolder *sel = nullptr;
	cui_table_sort *sort = nullptr;
	int *cursor = nullptr;
	int *anchor = nullptr;
};

void fill_table_columns(CuiView::Impl *im, const Array &arr, cui_table_column *out, int n) {
	for (int i = 0; i < n; i++) {
		Dictionary cd = arr[i].get_type() == Variant::DICTIONARY ? Dictionary(arr[i]) : Dictionary();
		std::memset(&out[i], 0, sizeof(cui_table_column));
		out[i].title = im->strings.intern(to_std(String(cd.get("title", ""))));
		Variant wv = cd.get("width", Variant());
		out[i].width = wv.get_type() == Variant::NIL ? (cui_size{CUI_SIZE_FIT, 0.0f}) : asize(wv, cui_size{CUI_SIZE_FIT, 0.0f});
		out[i].align = static_cast<cui_text_align>(text_align_enum(cd.get("align", Variant()), CUI_TEXT_START));
		out[i].sortable = cui_detail::opt_bool(cd, "sortable", false);
		out[i].descending_first = cui_detail::opt_bool(cd, "descending_first", false);
	}
}

void fill_grid_columns(CuiView::Impl *im, const Array &arr, cui_grid_column *out, int n) {
	for (int i = 0; i < n; i++) {
		Dictionary cd = arr[i].get_type() == Variant::DICTIONARY ? Dictionary(arr[i]) : Dictionary();
		std::memset(&out[i], 0, sizeof(cui_grid_column));
		out[i].title = im->strings.intern(to_std(String(cd.get("title", ""))));
		out[i].width = cui_detail::opt_float(cd, "width", 150.0f);
		out[i].align = static_cast<cui_text_align>(text_align_enum(cd.get("align", Variant()), CUI_TEXT_START));
		out[i].sortable = cui_detail::opt_bool(cd, "sortable", false);
		out[i].fixed = cui_detail::opt_bool(cd, "fixed", false);
		out[i].priority = cui_detail::opt_int(cd, "priority", 0);
		out[i].descending_first = cui_detail::opt_bool(cd, "descending_first", false);
	}
}

uint32_t node_flags_from_dict(const Dictionary &nd) {
	uint32_t f = static_cast<uint32_t>(cui_detail::opt_int(nd, "flags", 0));
	if (has_key(nd, "open")) {
		if (cui_detail::opt_bool(nd, "open", false)) f |= CUI_TREE_OPEN; else f &= ~(uint32_t)CUI_TREE_OPEN;
	}
	if (has_key(nd, "selected")) {
		if (cui_detail::opt_bool(nd, "selected", false)) f |= CUI_TREE_SELECTED; else f &= ~(uint32_t)CUI_TREE_SELECTED;
	}
	if (has_key(nd, "has_children")) {
		if (cui_detail::opt_bool(nd, "has_children", false)) f |= CUI_TREE_HAS_CHILDREN; else f &= ~(uint32_t)CUI_TREE_HAS_CHILDREN;
	}
	if (has_key(nd, "loading")) {
		if (cui_detail::opt_bool(nd, "loading", false)) f |= CUI_TREE_LOADING; else f &= ~(uint32_t)CUI_TREE_LOADING;
	}
	return f;
}

void nodes_from_array(const Array &arr, std::vector<cui_tree_node> &out) {
	out.resize(arr.size());
	for (int i = 0; i < arr.size(); i++) {
		Dictionary nd = arr[i].get_type() == Variant::DICTIONARY ? Dictionary(arr[i]) : Dictionary();
		out[i].parent = cui_detail::opt_int(nd, "parent", -1);
		out[i].first_child = cui_detail::opt_int(nd, "first_child", -1);
		out[i].next_sibling = cui_detail::opt_int(nd, "next_sibling", -1);
		out[i].flags = node_flags_from_dict(nd);
	}
}

Array nodes_to_array(const cui_tree_node *nodes, int count) {
	Array out;
	for (int i = 0; i < count; i++) {
		Dictionary d;
		d["parent"] = nodes[i].parent;
		d["first_child"] = nodes[i].first_child;
		d["next_sibling"] = nodes[i].next_sibling;
		d["flags"] = static_cast<int64_t>(nodes[i].flags);
		d["open"] = (nodes[i].flags & CUI_TREE_OPEN) != 0;
		d["selected"] = (nodes[i].flags & CUI_TREE_SELECTED) != 0;
		out.push_back(d);
	}
	return out;
}

struct TreeNodesHolder {
	std::vector<cui_tree_node> nodes;
	int root = 0;
};

std::string tt_nodes_key(const String &id) {
	return to_std(id) + ":tt_nodes";
}

TreeNodesHolder *find_tt_holder(CuiView::Impl *im, const String &id) {
	auto it = im->ext_structs.find(tt_nodes_key(id));
	if (it == im->ext_structs.end()) return nullptr;
	return static_cast<TreeNodesHolder *>(it->second.get());
}

struct TTTrack {
	TreeNodesHolder *holder = nullptr;
	cui_table_sort *sort = nullptr;
	int *cursor = nullptr;
};

int parse_drop_where(const Variant &v, int def) {
	return named_enum(v, def, {{"before", CUI_TREE_DROP_BEFORE}, {"inside", CUI_TREE_DROP_INSIDE}, {"after", CUI_TREE_DROP_AFTER}});
}

struct TreeSortCtx {
	const double *nums = nullptr;
	int nnums = 0;
	const std::string *strs = nullptr;
	int nstrs = 0;
	const cui_tree_node *nodes = nullptr;
	int mode = 0; // 0 index, 1 numeric key, 2 string key, 3 flags
	bool desc = false;
};

int tree_cmp_cb(void *user, int a, int b) {
	TreeSortCtx *c = static_cast<TreeSortCtx *>(user);
	if (!c || a < 0 || b < 0) return 0;
	int r = 0;
	if (c->mode == 1 && c->nums && a < c->nnums && b < c->nnums) {
		r = c->nums[a] < c->nums[b] ? -1 : (c->nums[a] > c->nums[b] ? 1 : 0);
	} else if (c->mode == 2 && c->strs && a < c->nstrs && b < c->nstrs) {
		r = c->strs[a] < c->strs[b] ? -1 : (c->strs[a] > c->strs[b] ? 1 : 0);
	} else if (c->mode == 3 && c->nodes) {
		r = c->nodes[a].flags < c->nodes[b].flags ? -1 : (c->nodes[a].flags > c->nodes[b].flags ? 1 : 0);
	} else {
		r = a < b ? -1 : (a > b ? 1 : 0);
	}
	return c->desc ? -r : r;
}

Dictionary default_tree_events() {
	Dictionary d;
	d["activated"] = -1;
	d["expanded"] = -1;
	d["collapsed"] = -1;
	d["load_count"] = 0;
	d["load"] = Array();
	d["selection_changed"] = false;
	d["sort_changed"] = false;
	d["drop_count"] = 0;
	d["dropped"] = Array();
	d["drop_target"] = -1;
	d["drop_where"] = -1;
	return d;
}

} // namespace

void build_data_tables_trees(RegList &out) {
	const std::string cat = "数据列表与表格";

	// ---- Table ----
	out.emplace_back("table_begin", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return false;
		Array cols = aarg(a, 1);
		int n = cols.size();
		cui_table_column *cc = arena_vec<cui_table_column>(im, (size_t)(n > 0 ? n : 1));
		fill_table_columns(im, cols, cc, n);
		Dictionary d = darg(a, 2);
		cui_table_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_Z(d, &o, height);
		EXT_B(d, &o, striped);
		EXT_B(d, &o, compact);
		EXT_B(d, &o, selectable);
		EXT_B(d, &o, plain);
		if (has_key(d, "sort") && !(get_val(d, "sort").get_type() == Variant::BOOL && !(bool)get_val(d, "sort"))) {
			o.sort = get_sort(im, sarg(a, 0, "table"), get_val(d, "sort"));
		}
		bool r = cui_table_begin_ex(im->ui, cstr(im, a, 0, "table"), cc, n, &o);
		TableTrack tt;
		tt.sort = o.sort;
		*ext_obj<TableTrack>(im, "__dtt_table_track", tt) = tt;
		push_scope(im, "table", [](cui_ctx *u) { cui_table_end(u); });
		return r;
	});

	out.emplace_back("table_end", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im) || !pop_scope(im, "table")) return Dictionary();
		cui_table_end(im->ui);
		auto it = im->ext_structs.find("__dtt_table_track");
		cui_table_sort *s = it != im->ext_structs.end() ? static_cast<TableTrack *>(it->second.get())->sort : nullptr;
		return sort_to_dict(s);
	});

	out.emplace_back("table_row", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return false;
		return cui_table_row(im->ui, barg(a, 0, false));
	});

	out.emplace_back("table_cell", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im)) return Variant();
		cui_table_cell(im->ui);
		return Variant();
	});

	out.emplace_back("table_cell_text", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		cui_table_cell_text(im->ui, cstr(im, a, 0, ""));
		return Variant();
	});

	out.emplace_back("table_cell_textf", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		// Safe wrapper: avoids uncontrolled variadic arguments; formats by prebuilt text in GDScript.
		cui_table_cell_textf(im->ui, "%s", cstr(im, a, 0, ""));
		return Variant();
	});

	out.emplace_back("table_group_row", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Dictionary();
		Dictionary d = darg(a, 1);
		String key = String(d.get("id", ""));
		String bkey = key.is_empty() ? String("table_group:default") : String("table_group:") + key;
		bool *op = bstate(im, bkey, barg(a, 0, true));
		if (has_key(d, "set_open")) *op = cui_detail::opt_bool(d, "set_open", *op);
		cui_table_group_row_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_B(d, &o, disabled);
		bool changed = cui_table_group_row_ex(im->ui, op, &o);
		Dictionary res;
		res["changed"] = changed;
		res["open"] = *op;
		return res;
	});

	out.emplace_back("table_reveal_row", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		cui_table_reveal_row(im->ui, iarg(a, 0, 0));
		return Variant();
	});

	// ---- Data grid ----
	out.emplace_back("data_grid_begin", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Dictionary();
		String id = sarg(a, 0, "data_grid");
		Array cols = aarg(a, 1);
		int ncols = cols.size();
		int nrows = iarg(a, 2, 0);
		Dictionary d = darg(a, 3);
		cui_grid_column *cc = arena_vec<cui_grid_column>(im, (size_t)(ncols > 0 ? ncols : 1));
		fill_grid_columns(im, cols, cc, ncols);
		cui_grid_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_Z(d, &o, width);
		EXT_Z(d, &o, height);
		EXT_F(d, &o, row_height);
		EXT_B(d, &o, striped);
		EXT_B(d, &o, hide_checkboxes);
		o.selected = nullptr;
		Variant selv = get_val(d, "selected");
		if (has_key(d, "selected") && !(selv.get_type() == Variant::BOOL && !(bool)selv)) {
			Array init_sel = selv.get_type() == Variant::ARRAY ? Array(selv) : Array();
			o.selected = get_bool_array(im, id + ":dg_selected", nrows, init_sel)->data;
		}
		if (has_key(d, "sort") && !(get_val(d, "sort").get_type() == Variant::BOOL && !(bool)get_val(d, "sort"))) {
			o.sort = get_sort(im, id, get_val(d, "sort"));
		}
		int *curp = istate(im, id + ":cursor", cui_detail::opt_int(d, "cursor", -1));
		int *anchp = istate(im, id + ":anchor", cui_detail::opt_int(d, "anchor", -1));
		if (has_key(d, "set_cursor")) *curp = cui_detail::opt_int(d, "set_cursor", -1);
		if (has_key(d, "set_anchor")) *anchp = cui_detail::opt_int(d, "set_anchor", -1);
		o.cursor = curp;
		o.anchor = anchp;

		int first = 0, last = 0;
		bool ok = cui_data_grid_begin_ex(im->ui, cstr(im, a, 0, "data_grid"), cc, ncols, nrows, &first, &last, &o);
		GridLastInfo info;
		info.sel = o.selected ? get_bool_array(im, id + ":dg_selected", nrows, Array()) : nullptr;
		info.sort = o.sort;
		info.cursor = curp;
		info.anchor = anchp;
		*ext_obj<GridLastInfo>(im, "__dtt_grid_last", info) = info;
		push_scope(im, "data_grid", [](cui_ctx *u) { cui_data_grid_end(u); });
		Dictionary res;
		res["open"] = ok;
		res["first"] = first;
		res["last"] = last;
		res["cursor"] = *curp;
		res["anchor"] = *anchp;
		return res;
	});

	out.emplace_back("data_grid_row", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return false;
		return cui_data_grid_row(im->ui, iarg(a, 0, 0));
	});

	out.emplace_back("data_grid_cell", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im)) return Variant();
		cui_data_grid_cell(im->ui);
		return Variant();
	});

	out.emplace_back("data_grid_cell_text", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		cui_data_grid_cell_text(im->ui, cstr(im, a, 0, ""));
		return Variant();
	});

	out.emplace_back("data_grid_cell_edit", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Dictionary();
		String buf_id = sarg(a, 0, "dg_cell_buf");
		Dictionary d = darg(a, 1);
		int req_cap = cui_detail::opt_int(d, "cap", 1024);
		if (req_cap < 64) req_cap = 64;
		if (req_cap > 1048576) req_cap = 1048576;
		size_t actual = 0;
		char *buf = tstate(im, buf_id, (size_t)req_cap, String(d.get("text", String())), &actual);
		bool committed = cui_data_grid_cell_edit(im->ui, buf, actual);
		Dictionary r;
		r["committed"] = committed;
		r["changed"] = committed;
		r["text"] = tstate_str(im, buf_id);
		return r;
	});

	out.emplace_back("data_grid_edit", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Dictionary();
		String buf_id = sarg(a, 0, "dg_edit_buf");
		Dictionary d = darg(a, 1);
		int req_cap = cui_detail::opt_int(d, "cap", 1024);
		if (req_cap < 64) req_cap = 64;
		if (req_cap > 1048576) req_cap = 1048576;
		size_t actual = 0;
		char *buf = tstate(im, buf_id, (size_t)req_cap, String(d.get("text", String())), &actual);
		bool committed = cui_data_grid_edit(im->ui, buf, actual);
		Dictionary r;
		r["committed"] = committed;
		r["changed"] = committed;
		r["text"] = tstate_str(im, buf_id);
		return r;
	});

	out.emplace_back("data_grid_end", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im) || !pop_scope(im, "data_grid")) return Dictionary();
		cui_data_grid_end(im->ui);
		Dictionary res;
		auto it = im->ext_structs.find("__dtt_grid_last");
		if (it != im->ext_structs.end()) {
			GridLastInfo *info = static_cast<GridLastInfo *>(it->second.get());
			res["selected"] = info->sel ? Variant(bools_to_array(info->sel)) : Variant();
			res["cursor"] = info->cursor ? *info->cursor : -1;
			res["anchor"] = info->anchor ? *info->anchor : -1;
			res["sort"] = sort_to_dict(info->sort);
		}
		return res;
	});

	// ---- Virtual list & list item ----
	out.emplace_back("virtual_list_begin", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Dictionary();
		int first = 0, last = 0;
		cui_size h = asize(arg(a, 3, 260.0f), cui_size{CUI_SIZE_FIXED, 260.0f});
		cui_virtual_list_begin(im->ui, cstr(im, a, 0, "vlist"), iarg(a, 1, 0), farg(a, 2, 36.0f), h, &first, &last);
		push_scope(im, "virtual_list", [](cui_ctx *u) { cui_virtual_list_end(u); });
		Dictionary r;
		r["first"] = first;
		r["last"] = last;
		return r;
	});

	out.emplace_back("virtual_list_end", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im)) return Variant();
		if (pop_scope(im, "virtual_list")) cui_virtual_list_end(im->ui);
		return Variant();
	});

	out.emplace_back("list_item", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return false;
		Dictionary d = darg(a, 1);
		cui_list_item_opts o;
		std::memset(&o, 0, sizeof o);
		o.icon = opt_icon_val(im, d, "icon");
		EXT_SN(im, d, &o, subtitle);
		EXT_SN(im, d, &o, trailing);
		EXT_B(d, &o, selected);
		EXT_SN(im, d, &o, avatar);
		return cui_list_item_ex(im->ui, cstr(im, a, 0, ""), &o);
	});

	// ---- Tree view ----
	out.emplace_back("tree_begin", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return false;
		String label = sarg(a, 0, "node");
		Dictionary d = darg(a, 2);
		String skey = d.has("state_key") ? String(d.get("state_key", String())) : String("tree_open:") + label;
		bool *op = bstate(im, skey, barg(a, 1, true));
		if (has_key(d, "set_open")) *op = cui_detail::opt_bool(d, "set_open", *op);
		cui_tree_opts o;
		std::memset(&o, 0, sizeof o);
		o.icon = opt_icon_val(im, d, "icon");
		EXT_B(d, &o, leaf);
		EXT_B(d, &o, selected);
		bool r = cui_tree_begin(im->ui, cstr(im, a, 0, "node"), op, &o);
		if (r) push_scope(im, "tree", [](cui_ctx *u) { cui_tree_end(u); });
		return r;
	});

	out.emplace_back("tree_end", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im)) return Variant();
		if (pop_scope(im, "tree")) cui_tree_end(im->ui);
		return Variant();
	});

	out.emplace_back("tree_clicked", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im)) return false;
		return cui_tree_clicked(im->ui);
	});

	out.emplace_back("tree_cell", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Dictionary();
		String label = sarg(a, 0, "node");
		Dictionary d = darg(a, 5);
		String skey = d.has("state_key") ? String(d.get("state_key", String())) : String("tree_cell:") + label;
		bool *op = bstate(im, skey, barg(a, 3, true));
		if (has_key(d, "set_open")) *op = cui_detail::opt_bool(d, "set_open", *op);
		bool toggled = cui_tree_cell(im->ui, cstr(im, a, 0, ""), iarg(a, 1, 0), barg(a, 2, true), op, icon_pos(im, a, 4));
		Dictionary r;
		r["changed"] = toggled;
		r["open"] = *op;
		return r;
	});

	// ---- Tree table ----
	out.emplace_back("tree_table_begin", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Dictionary();
		String id = sarg(a, 0, "tree_table");
		Array cols = aarg(a, 1);
		int ncols = cols.size();
		cui_grid_column *cc = arena_vec<cui_grid_column>(im, (size_t)(ncols > 0 ? ncols : 1));
		fill_grid_columns(im, cols, cc, ncols);

		Array nodes_arr = aarg(a, 2);
		Dictionary d = darg(a, 3);
		std::string key = tt_nodes_key(id);
		auto it = im->ext_structs.find(key);
		bool existed = it != im->ext_structs.end();
		auto sp = std::make_shared<TreeNodesHolder>();
		TreeNodesHolder *h = nullptr;
		if (!existed) {
			h = sp.get();
			im->ext_structs.emplace(key, sp);
		} else {
			h = static_cast<TreeNodesHolder *>(it->second.get());
		}
		if (!existed || (int)h->nodes.size() != nodes_arr.size() || cui_detail::opt_bool(d, "reset_nodes", false)) {
			nodes_from_array(nodes_arr, h->nodes);
			h->root = cui_detail::opt_int(d, "root", 0);
		}
		if (has_key(d, "set_root")) h->root = cui_detail::opt_int(d, "set_root", h->root);

		cui_tree_table_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_Z(d, &o, width);
		EXT_Z(d, &o, height);
		EXT_F(d, &o, row_height);
		o.root = h->root;
		if (has_key(d, "sort") && !(get_val(d, "sort").get_type() == Variant::BOOL && !(bool)get_val(d, "sort"))) {
			o.sort = get_sort(im, id + ":tt", get_val(d, "sort"));
		}
		int *curp = istate(im, id + ":tt_cursor", cui_detail::opt_int(d, "cursor", -1));
		if (has_key(d, "set_cursor")) *curp = cui_detail::opt_int(d, "set_cursor", -1);
		o.cursor = curp;
		EXT_B(d, &o, guides);
		EXT_B(d, &o, draggable);

		cui_tree_table_begin_ex(im->ui, cstr(im, a, 0, "tree_table"), cc, ncols,
				h->nodes.empty() ? nullptr : h->nodes.data(), (int)h->nodes.size(), &o);
		TTTrack tt;
		tt.holder = h;
		tt.sort = o.sort;
		tt.cursor = curp;
		*ext_obj<TTTrack>(im, "__dtt_tt_track", tt) = tt;
		push_scope(im, "tree_table", [](cui_ctx *u) { (void)cui_tree_table_end(u); });
		Dictionary res;
		res["count"] = (int)h->nodes.size();
		res["root"] = h->root;
		return res;
	});

	out.emplace_back("tree_table_row", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im)) return -1;
		return cui_tree_table_row(im->ui);
	});

	out.emplace_back("tree_table_name", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		cui_tree_table_name(im->ui, cstr(im, a, 0, ""), icon_pos(im, a, 1));
		return Variant();
	});

	out.emplace_back("tree_table_depth", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im)) return 0;
		return cui_tree_table_depth(im->ui);
	});

	out.emplace_back("tree_table_end", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im) || !pop_scope(im, "tree_table")) return default_tree_events();
		cui_tree_table_events ev = cui_tree_table_end(im->ui);
		Dictionary d = default_tree_events();
		d["activated"] = ev.activated;
		d["expanded"] = ev.expanded;
		d["collapsed"] = ev.collapsed;
		d["load_count"] = ev.load_count;
		Array loads;
		for (int i = 0; i < ev.load_count && ev.load; i++) loads.push_back(ev.load[i]);
		d["load"] = loads;
		d["selection_changed"] = ev.selection_changed;
		d["sort_changed"] = ev.sort_changed;
		d["drop_count"] = ev.drop_count;
		Array drops;
		for (int i = 0; i < ev.drop_count && ev.dropped; i++) drops.push_back(ev.dropped[i]);
		d["dropped"] = drops;
		d["drop_target"] = ev.drop_target;
		d["drop_where"] = ev.drop_where;
		auto it = im->ext_structs.find("__dtt_tt_track");
		if (it != im->ext_structs.end()) {
			TTTrack *tt = static_cast<TTTrack *>(it->second.get());
			if (tt->holder) d["root"] = tt->holder->root;
			if (tt->cursor) d["cursor"] = *tt->cursor;
			d["sort"] = sort_to_dict(tt->sort);
		}
		return d;
	});

	out.emplace_back("tree_table_menu_begin", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return false;
		String id = sarg(a, 0, "tree_table");
		int *np = istate(im, id + ":menu_node", -1);
		*np = -1;
		bool r = cui_tree_table_menu_begin(im->ui, cstr(im, a, 0, "tree_table"), np);
		if (r) push_scope(im, "tree_table_menu", [](cui_ctx *u) { cui_tree_table_menu_end(u); });
		return r;
	});

	out.emplace_back("tree_table_menu_end", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im)) return Variant();
		if (pop_scope(im, "tree_table_menu")) cui_tree_table_menu_end(im->ui);
		return Variant();
	});

	out.emplace_back("tree_move", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		Dictionary res;
		Variant a0 = arg(a, 0, Array());
		Variant mv_arg = arg(a, 2, Array());
		int mcount = 0;
		const int *mv = arr_i32(im, mv_arg, &mcount);
		int target = iarg(a, 3, -1);
		int where = parse_drop_where(arg(a, 4, Variant()), CUI_TREE_DROP_INSIDE);
		if (a0.get_type() == Variant::STRING || a0.get_type() == Variant::STRING_NAME) {
			String id = a0;
			TreeNodesHolder *h = find_tt_holder(im, id);
			if (!h || h->nodes.empty()) {
				res["root"] = h ? h->root : -1;
				res["nodes"] = Array();
				return res;
			}
			int root = iarg(a, 1, h->root);
			int nr = cui_tree_move(h->nodes.data(), (int)h->nodes.size(), root, mv, mcount, target, where);
			h->root = nr;
			res["root"] = nr;
			res["nodes"] = nodes_to_array(h->nodes.data(), (int)h->nodes.size());
			return res;
		}
		Array arr = a0.get_type() == Variant::ARRAY ? Array(a0) : Array();
		std::vector<cui_tree_node> nodes;
		nodes_from_array(arr, nodes);
		int root = iarg(a, 1, 0);
		int nr = cui_tree_move(nodes.empty() ? nullptr : nodes.data(), (int)nodes.size(), root, mv, mcount, target, where);
		res["root"] = nr;
		res["nodes"] = nodes_to_array(nodes.empty() ? nullptr : nodes.data(), (int)nodes.size());
		return res;
	});

	out.emplace_back("tree_sort", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		Dictionary res;
		Variant a0 = arg(a, 0, Array());
		Variant key_spec = arg(a, 2, String("index"));
		bool desc = barg(a, 3, false);

		TreeSortCtx ctx;
		std::vector<double> nums;
		std::vector<std::string> strs;
		if (key_spec.get_type() == Variant::ARRAY) {
			Array ka = key_spec;
			bool numeric = true;
			for (int i = 0; i < ka.size(); i++) {
				Variant kv = ka[i];
				if (kv.get_type() != Variant::INT && kv.get_type() != Variant::FLOAT) numeric = false;
			}
			if (numeric) {
				ctx.mode = 1;
				for (int i = 0; i < ka.size(); i++) nums.push_back((double)ka[i]);
				ctx.nums = nums.empty() ? nullptr : nums.data();
				ctx.nnums = (int)nums.size();
			} else {
				ctx.mode = 2;
				for (int i = 0; i < ka.size(); i++) strs.push_back(to_std(String(ka[i])));
				ctx.strs = strs.empty() ? nullptr : strs.data();
				ctx.nstrs = (int)strs.size();
			}
		} else if (key_spec.get_type() == Variant::STRING || key_spec.get_type() == Variant::STRING_NAME) {
			String ks = key_spec;
			ctx.mode = ks == String("flags") ? 3 : 0;
		}
		ctx.desc = desc;

		int root = iarg(a, 1, 0);
		int nr = root;
		if (a0.get_type() == Variant::STRING || a0.get_type() == Variant::STRING_NAME) {
			TreeNodesHolder *h = find_tt_holder(im, String(a0));
			if (!h || h->nodes.empty()) {
				res["root"] = h ? h->root : -1;
				res["nodes"] = Array();
				return res;
			}
			root = iarg(a, 1, h->root);
			ctx.nodes = h->nodes.data();
			nr = cui_tree_sort(h->nodes.data(), (int)h->nodes.size(), root, &tree_cmp_cb, &ctx);
			h->root = nr;
			res["root"] = nr;
			res["nodes"] = nodes_to_array(h->nodes.data(), (int)h->nodes.size());
			return res;
		}
		Array arr = a0.get_type() == Variant::ARRAY ? Array(a0) : Array();
		std::vector<cui_tree_node> nodes;
		nodes_from_array(arr, nodes);
		ctx.nodes = nodes.empty() ? nullptr : nodes.data();
		nr = cui_tree_sort(nodes.empty() ? nullptr : nodes.data(), (int)nodes.size(), root, &tree_cmp_cb, &ctx);
		res["root"] = nr;
		res["nodes"] = nodes_to_array(nodes.empty() ? nullptr : nodes.data(), (int)nodes.size());
		return res;
	});

	// ---- Kanban ----
	out.emplace_back("kanban_begin", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		cui_kanban_begin(im->ui, cstr(im, a, 0, "kanban"));
		push_scope(im, "kanban", [](cui_ctx *u) { cui_kanban_move m; cui_kanban_end(u, &m); });
		return true;
	});

	out.emplace_back("kanban_column_begin", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return false;
		bool in_kanban = false;
		for (const auto &s : im->ext_scopes) {
			if (s.first == "kanban") { in_kanban = true; break; }
		}
		if (!in_kanban) return false;
		Dictionary d = darg(a, 2);
		cui_kanban_column_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_C(d, &o, dot);
		EXT_I(d, &o, limit);
		EXT_F(d, &o, width);
		bool add = cui_kanban_column_begin_ex(im->ui, cstr(im, a, 0, "列"), iarg(a, 1, 0), &o);
		push_scope(im, "kanban_column", [](cui_ctx *u) { cui_kanban_column_end(u); });
		return add;
	});

	out.emplace_back("kanban_column_end", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im)) return Variant();
		if (pop_scope(im, "kanban_column")) cui_kanban_column_end(im->ui);
		return Variant();
	});

	out.emplace_back("kanban_card_begin", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return false;
		bool clicked = cui_kanban_card_begin(im->ui, iarg(a, 0, 0));
		push_scope(im, "kanban_card", [](cui_ctx *u) { cui_kanban_card_end(u); });
		return clicked;
	});

	out.emplace_back("kanban_card_end", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im)) return Variant();
		if (pop_scope(im, "kanban_card")) cui_kanban_card_end(im->ui);
		return Variant();
	});

	out.emplace_back("kanban_end", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		Dictionary r;
		r["dropped"] = false;
		r["card"] = -1;
		r["from_column"] = -1;
		r["to_column"] = -1;
		r["to_index"] = -1;
		if (!ready(im) || !pop_scope(im, "kanban")) return r;
		cui_kanban_move m = {-1, -1, -1, -1};
		bool dropped = cui_kanban_end(im->ui, &m);
		r["dropped"] = dropped;
		r["card"] = m.card;
		r["from_column"] = m.from_column;
		r["to_column"] = m.to_column;
		r["to_index"] = m.to_index;
		return r;
	});

	// ---- Reorder ----
	out.emplace_back("reorder_begin", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Array();
		String id = sarg(a, 0, "reorder");
		Array order_arr = aarg(a, 1);
		std::string key = to_std(id) + ":order";
		auto it = im->ext_structs.find(key);
		std::vector<int> *vec = nullptr;
		if (it == im->ext_structs.end()) {
			auto sp = std::make_shared<std::vector<int>>();
			vec = sp.get();
			im->ext_structs.emplace(key, sp);
			vec->resize(order_arr.size());
			for (int i = 0; i < (int)vec->size(); i++) (*vec)[i] = (int)(int64_t)order_arr[i];
		} else {
			vec = static_cast<std::vector<int> *>(it->second.get());
			if ((int)vec->size() != order_arr.size()) {
				vec->resize(order_arr.size());
				for (int i = 0; i < (int)vec->size(); i++) (*vec)[i] = i < order_arr.size() ? (int)(int64_t)order_arr[i] : i;
			}
		}
		cui_reorder_begin(im->ui, cstr(im, a, 0, "reorder"), vec->empty() ? nullptr : vec->data(), (int)vec->size());
		push_scope(im, "reorder", [](cui_ctx *u) { (void)cui_reorder_end(u); });
		Array out_arr;
		for (int v : *vec) out_arr.push_back(v);
		return out_arr;
	});

	out.emplace_back("reorder_item_begin", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		cui_reorder_item_begin(im->ui, iarg(a, 0, 0));
		push_scope(im, "reorder_item", [](cui_ctx *u) { cui_reorder_item_end(u); });
		return Variant();
	});

	out.emplace_back("reorder_item_end", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im)) return Variant();
		if (pop_scope(im, "reorder_item")) cui_reorder_item_end(im->ui);
		return Variant();
	});

	out.emplace_back("reorder_end", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im) || !pop_scope(im, "reorder")) return false;
		return cui_reorder_end(im->ui);
	});

	// ---- Carousel ----
	out.emplace_back("carousel_begin", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return false;
		String id = sarg(a, 0, "carousel");
		int *ip = istate(im, id + ":index", iarg(a, 2, 0));
		Dictionary d = darg(a, 3);
		if (has_key(d, "set_index")) *ip = cui_detail::opt_int(d, "set_index", 0);
		cui_carousel_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_F(d, &o, height);
		EXT_F(d, &o, auto_advance);
		EXT_F(d, &o, gap);
		EXT_B(d, &o, no_arrows);
		EXT_B(d, &o, no_dots);
		EXT_B(d, &o, loop);
		bool r = cui_carousel_begin(im->ui, cstr(im, a, 0, "carousel"), iarg(a, 1, 0), ip, &o);
		push_scope(im, "carousel", [](cui_ctx *u) { cui_carousel_end(u); });
		return r;
	});

	out.emplace_back("carousel_slide_begin", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im)) return Variant();
		cui_carousel_slide_begin(im->ui);
		push_scope(im, "carousel_slide", [](cui_ctx *u) { cui_carousel_slide_end(u); });
		return Variant();
	});

	out.emplace_back("carousel_slide_end", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im)) return Variant();
		if (pop_scope(im, "carousel_slide")) cui_carousel_slide_end(im->ui);
		return Variant();
	});

	out.emplace_back("carousel_end", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im)) return Variant();
		if (pop_scope(im, "carousel")) cui_carousel_end(im->ui);
		return Variant();
	});

	// ---- Card stack ----
	out.emplace_back("card_stack_begin", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		Dictionary d = darg(a, 2);
		cui_card_stack_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_Z(d, &o, width);
		EXT_F(d, &o, height);
		EXT_I(d, &o, visible);
		cui_card_stack_begin(im->ui, cstr(im, a, 0, "card_stack"), iarg(a, 1, 0), &o);
		push_scope(im, "card_stack", [](cui_ctx *u) { (void)cui_card_stack_end(u); });
		return true;
	});

	out.emplace_back("card_stack_item_begin", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		cui_card_stack_item_begin(im->ui, iarg(a, 0, 0));
		push_scope(im, "card_stack_item", [](cui_ctx *u) { cui_card_stack_item_end(u); });
		return Variant();
	});

	out.emplace_back("card_stack_item_end", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im)) return Variant();
		if (pop_scope(im, "card_stack_item")) cui_card_stack_item_end(im->ui);
		return Variant();
	});

	out.emplace_back("card_stack_end", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im) || !pop_scope(im, "card_stack")) return 0;
		return cui_card_stack_end(im->ui);
	});

	// ---- Filter bar ----
	out.emplace_back("filter_bar", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Dictionary();
		String id = sarg(a, 0, "filter_bar");
		Array fields = aarg(a, 1);
		int nfields = fields.size();
		if (nfields > 32) nfields = 32;
		Array sel_init = aarg(a, 2);
		String search_init = sarg(a, 3, "");

		cui_filter_field *ff = arena_vec<cui_filter_field>(im, (size_t)(nfields > 0 ? nfields : 1));
		for (int i = 0; i < nfields; i++) {
			Dictionary fd = fields[i].get_type() == Variant::DICTIONARY ? Dictionary(fields[i]) : Dictionary();
			std::memset(&ff[i], 0, sizeof(cui_filter_field));
			ff[i].name = im->strings.intern(to_std(String(fd.get("name", ""))));
			ff[i].icon = icon_opt(fd, "icon", im->strings);
			int ocount = 0;
			ff[i].options = arr_str(im, fd.get("options", Array()), &ocount);
			if (ocount > 32) ocount = 32;
			ff[i].option_count = ocount;
		}

		struct SelVec { std::vector<uint32_t> v; };
		std::string skey = to_std(id) + ":filter_sel";
		SelVec *sv = nullptr;
		auto it = im->ext_structs.find(skey);
		if (it == im->ext_structs.end()) {
			auto sp = std::make_shared<SelVec>();
			sv = sp.get();
			im->ext_structs.emplace(skey, sp);
			sv->v.resize((size_t)(nfields > 0 ? nfields : 1), 0u);
			for (int i = 0; i < nfields && i < sel_init.size(); i++) sv->v[i] = (uint32_t)(int64_t)sel_init[i];
		} else {
			sv = static_cast<SelVec *>(it->second.get());
			if ((int)sv->v.size() != (nfields > 0 ? nfields : 1)) {
				sv->v.assign((size_t)(nfields > 0 ? nfields : 1), 0u);
				for (int i = 0; i < nfields && i < sel_init.size(); i++) sv->v[i] = (uint32_t)(int64_t)sel_init[i];
			}
		}

		size_t actual = 0;
		char *sbuf = tstate(im, id + ":filter_search", 1024, search_init, &actual);
		bool changed = cui_filter_bar(im->ui, cstr(im, a, 0, "filter_bar"), ff, nfields, sv->v.data(), sbuf, actual);
		Array sel_arr;
		for (int i = 0; i < nfields; i++) sel_arr.push_back((int64_t)sv->v[i]);
		Dictionary r;
		r["changed"] = changed;
		r["selected"] = sel_arr;
		r["search"] = tstate_str(im, id + ":filter_search");
		return r;
	});

	// ---- Path bar ----
	out.emplace_back("path_bar", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Dictionary();
		int count = 0;
		const char *const *segs = arr_str(im, arg(a, 1, Array()), &count);
		Dictionary d = darg(a, 2);
		cui_path_bar_opts o;
		std::memset(&o, 0, sizeof o);
		o.icon = opt_icon_val(im, d, "icon");
		EXT_SN(im, d, &o, text);
		EXT_SN(im, d, &o, placeholder);
		EXT_ENUM(d, &o, size, control_size_enum);
		EXT_Z(d, &o, width);
		EXT_B(d, &o, menus);
		EXT_B(d, &o, no_edit);
		cui_path_bar_result r = cui_path_bar_ex(im->ui, cstr(im, a, 0, "path_bar"), segs, count, &o);
		Dictionary res;
		res["clicked"] = r.clicked;
		res["submitted"] = r.submitted ? Variant(String::utf8(r.submitted)) : Variant();
		res["editing"] = r.editing;
		return res;
	});

	out.emplace_back("path_bar_menu_begin", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return false;
		String id = sarg(a, 0, "path_bar");
		int *segp = istate(im, id + ":menu_segment", -1);
		*segp = -1;
		bool r = cui_path_bar_menu_begin(im->ui, cstr(im, a, 0, "path_bar"), segp);
		if (r) push_scope(im, "path_bar_menu", [](cui_ctx *u) { cui_path_bar_menu_end(u); });
		return r;
	});

	out.emplace_back("path_bar_menu_end", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im)) return Variant();
		if (pop_scope(im, "path_bar_menu")) cui_path_bar_menu_end(im->ui);
		return Variant();
	});

	// ---- File browser, picker, fs_list ----
	out.emplace_back("file_browser", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Dictionary();
		String id = sarg(a, 0, "file_browser");
		Dictionary d = darg(a, 2);
		int req_cap = cui_detail::opt_int(d, "path_cap", 1024);
		if (req_cap < 64) req_cap = 64;
		if (req_cap > 1048576) req_cap = 1048576;
		String pkey = id + ":path";
		String init_path = sarg(a, 1, ".");
		if (has_key(d, "path")) init_path = String(d.get("path", String(".")));
		size_t actual = 0;
		char *buf = tstate(im, pkey, (size_t)req_cap, init_path, &actual);
		if (has_key(d, "set_path")) {
			String sp = String(d.get("set_path", String(".")));
			CharString cs = sp.utf8();
			std::snprintf(buf, actual, "%s", cs.get_data());
		}
		cui_file_browser_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_Z(d, &o, width);
		EXT_Z(d, &o, height);
		EXT_SN(im, d, &o, filter);
		EXT_B(d, &o, folders_only);
		EXT_B(d, &o, hidden);
		EXT_B(d, &o, no_places);
		if (has_key(d, "places")) {
			int pc = 0;
			o.places = arr_str(im, get_val(d, "places"), &pc);
			o.place_count = pc;
		}
		EXT_I(d, &o, max_entries);
		cui_file_browser_result r = cui_file_browser_ex(im->ui, cstr(im, a, 0, "file_browser"), buf, actual, &o);
		Dictionary res;
		res["path"] = tstate_str(im, pkey);
		res["picked"] = r.picked ? Variant(String::utf8(r.picked)) : Variant();
		res["selected"] = r.selected ? Variant(String::utf8(r.selected)) : Variant();
		res["navigated"] = r.navigated;
		res["error"] = r.error;
		return res;
	});

	out.emplace_back("file_picker", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Dictionary();
		String id = sarg(a, 0, "file_picker");
		Dictionary d = darg(a, 3);
		String okey = id + ":picker_open";
		bool *op = bstate(im, okey, barg(a, 1, false));
		if (has_key(d, "set_open")) *op = cui_detail::opt_bool(d, "set_open", *op);
		int req_cap = cui_detail::opt_int(d, "out_cap", 1024);
		if (req_cap < 64) req_cap = 64;
		if (req_cap > 1048576) req_cap = 1048576;
		size_t actual = 0;
		char *outbuf = tstate(im, id + ":picker_out", (size_t)req_cap, sarg(a, 2, ""), &actual);
		cui_file_picker_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_SN(im, d, &o, title);
		EXT_B(d, &o, save);
		EXT_B(d, &o, folders);
		EXT_SN(im, d, &o, start);
		EXT_SN(im, d, &o, name);
		EXT_SN(im, d, &o, filter);
		EXT_SN(im, d, &o, filter_label);
		bool confirmed = cui_file_picker_ex(im->ui, cstr(im, a, 0, "file_picker"), op, outbuf, actual, &o);
		Dictionary r;
		r["confirmed"] = confirmed;
		r["changed"] = confirmed;
		r["open"] = *op;
		r["path"] = tstate_str(im, id + ":picker_out");
		return r;
	});

	out.emplace_back("fs_list", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		(void)im;
		int cap = iarg(a, 1, 512);
		if (cap < 1) cap = 1;
		if (cap > 65536) cap = 65536;
		size_t ncap = (size_t)iarg(a, 3, 65536);
		if (ncap < 8192) ncap = 8192;
		if (ncap > 16 * 1024 * 1024) ncap = 16 * 1024 * 1024;
		std::vector<cui_file_entry> ents((size_t)cap);
		std::memset(ents.data(), 0, sizeof(cui_file_entry) * ents.size());
		std::vector<char> names(ncap, 0);
		String path = sarg(a, 0, ".");
		CharString cpath = path.utf8();
		int n = cui_fs_list(nullptr, cpath.get_data(), ents.data(), cap, names.data(), names.size(), barg(a, 2, false));
		Array entries;
		if (n > 0) {
			for (int i = 0; i < n; i++) {
				Dictionary e;
				e["name"] = ents[i].name ? String::utf8(ents[i].name) : String();
				e["dir"] = ents[i].dir;
				e["size"] = (int64_t)ents[i].size;
				e["modified"] = (int64_t)ents[i].modified;
				entries.push_back(e);
			}
		}
		Dictionary res;
		res["count"] = n;
		res["entries"] = entries;
		return res;
	});

	// ---- Treemap ----
	out.emplace_back("treemap", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Dictionary();
		String id = sarg(a, 0, "treemap");
		Array arr = aarg(a, 1);
		int n = arr.size();
		cui_viz_item *items = arena_vec<cui_viz_item>(im, (size_t)(n > 0 ? n : 1));
		for (int i = 0; i < n; i++) {
			Dictionary cd = arr[i].get_type() == Variant::DICTIONARY ? Dictionary(arr[i]) : Dictionary();
			std::memset(&items[i], 0, sizeof(cui_viz_item));
			items[i].label = im->strings.intern(to_std(String(cd.get("label", ""))));
			items[i].value = cui_detail::opt_float(cd, "value", 1.0f);
			items[i].color = acolor(cd.get("color", Variant()), cui_color{0, 0, 0, 0});
		}
		Dictionary d = darg(a, 2);
		cui_treemap_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_Z(d, &o, width);
		EXT_F(d, &o, height);
		EXT_SN(im, d, &o, format);
		int *selp = nullptr;
		if (cui_detail::opt_bool(d, "selectable", false) || has_key(d, "selected")) {
			selp = istate(im, id + ":tm_selected", cui_detail::opt_int(d, "selected", -1));
			if (has_key(d, "set_selected")) *selp = cui_detail::opt_int(d, "set_selected", -1);
			o.selected = selp;
		}
		int clicked = cui_treemap_ex(im->ui, cstr(im, a, 0, "treemap"), items, n, &o);
		Dictionary r;
		r["clicked"] = clicked;
		r["selected"] = selp ? *selp : -1;
		return r;
	});
}

CUI_EXT_REGISTER(build_data_tables_trees)

} // namespace cui_ext
} // namespace godot

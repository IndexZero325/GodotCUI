#include "cui_ext.h"

#include <cstring>
#include <memory>
#include <string>
#include <vector>

namespace godot {
namespace cui_ext {

namespace {

const char *resolve_icon_nb(CuiView::Impl *im, const Variant &v) {
	if (!im || v.get_type() == Variant::NIL) return nullptr;
	String s = String(v);
	if (s.is_empty()) return nullptr;
	struct ExtraIcon { const char *name; const char *glyph; };
	static const ExtraIcon extra[] = {
		{ "save", CUI_ICON_SAVE }, { "undo", CUI_ICON_UNDO_2 }, { "redo", CUI_ICON_REDO_2 },
		{ "code", CUI_ICON_CODE }, { "terminal", CUI_ICON_TERMINAL }, { "play", CUI_ICON_PLAY },
		{ "pause", CUI_ICON_PAUSE }, { "file_text", CUI_ICON_FILE_TEXT },
	};
	for (const auto &e : extra) {
		if (s == String::utf8(e.name)) return e.glyph;
	}
	return icon_cstr(s, im->strings);
}

const char *pos_icon_nb(CuiView::Impl *im, const Array &a, int idx) {
	return resolve_icon_nb(im, arg(a, idx, Variant()));
}

cui_tone tone_opt_nb(const Dictionary &d, const char *key, cui_tone def = CUI_TONE_NEUTRAL) {
	if (!::godot::cui_detail::has_key(d, key)) return def;
	return (cui_tone)::godot::cui_detail::parse_tone(::godot::cui_detail::get_val(d, key), (int)def);
}

cui_node_view init_view_nb(const Variant &vv, const Dictionary &opts, float def_zoom) {
	cui_node_view v = { 0.0f, 0.0f, def_zoom > 0.0f ? def_zoom : 1.0f };
	if (opts.has("zoom")) v.zoom = opt_float(opts, "zoom", v.zoom);
	if (vv.get_type() == Variant::DICTIONARY) {
		Dictionary vd = vv;
		if (vd.has("x")) v.x = opt_float(vd, "x", v.x);
		if (vd.has("y")) v.y = opt_float(vd, "y", v.y);
		if (vd.has("zoom") && !opts.has("zoom")) v.zoom = opt_float(vd, "zoom", v.zoom);
	} else if (vv.get_type() == Variant::ARRAY) {
		Array va = vv;
		if (va.size() > 0) v.x = (float)(double)va[0];
		if (va.size() > 1) v.y = (float)(double)va[1];
		if (va.size() > 2 && !opts.has("zoom")) v.zoom = (float)(double)va[2];
	}
	if (v.zoom <= 0.0f) v.zoom = 1.0f;
	return v;
}

Dictionary view_dict_nb(cui_node_view *v) {
	Dictionary d;
	d["x"] = v ? v->x : 0.0f;
	d["y"] = v ? v->y : 0.0f;
	d["zoom"] = v ? v->zoom : 1.0f;
	return d;
}

cui_node_view *get_view_nb(CuiView::Impl *im, const std::string &vid, const Variant &vv, const Dictionary &opts, float def_zoom) {
	cui_node_view init = init_view_nb(vv, opts, def_zoom);
	return ext_make<cui_node_view>(im, "nbd_view:" + vid, [init]() -> std::shared_ptr<cui_node_view> {
		auto p = std::make_shared<cui_node_view>();
		*p = init;
		return p;
	});
}

std::string str_opt_nb(const Dictionary &opts, const char *key, const std::string &def) {
	if (!opts.has(key)) return def;
	Variant v = get_val(opts, key);
	if (v.get_type() == Variant::NIL) return def;
	String s = String(v);
	return s.is_empty() ? def : to_std(s);
}

int board_path_enum(const Variant &v, int def) {
	return named_enum(v, def, {{"curve", CUI_BOARD_CURVE}, {"straight", CUI_BOARD_STRAIGHT}, {"elbow", CUI_BOARD_ELBOW}});
}

int board_dash_enum(const Variant &v, int def) {
	return named_enum(v, def, {{"solid", CUI_BOARD_SOLID}, {"dashed", CUI_BOARD_DASHED}, {"dotted", CUI_BOARD_DOTTED}});
}

int board_cap_enum(const Variant &v, int def) {
	return named_enum(v, def, {{"none", CUI_BOARD_CAP_NONE}, {"arrow", CUI_BOARD_CAP_ARROW}, {"dot", CUI_BOARD_CAP_DOT}});
}

void fill_board_item_opts_nb(CuiView::Impl *im, const Dictionary &d, cui_board_item_opts &o) {
	std::memset(&o, 0, sizeof o);
	EXT_C(d, &o, fill);
	o.tone = tone_opt_nb(d, "tone", CUI_TONE_NEUTRAL);
	EXT_C(d, &o, border);
	EXT_F(d, &o, border_width);
	EXT_F(d, &o, radius);
	EXT_F(d, &o, pad);
	EXT_F(d, &o, min_width);
	EXT_F(d, &o, min_height);
	EXT_B(d, &o, fixed_size);
	EXT_B(d, &o, locked);
}

void build_nodes_board_dock(RegList &out) {
	const char *cat = "节点与停靠面板";

	out.emplace_back("node_editor_begin", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		Dictionary r;
		r["open"] = false;
		if (!ready(im)) {
			r["view"] = view_dict_nb(nullptr);
			return r;
		}
		String id = sarg(a, 0, "node_editor");
		Dictionary opts = darg(a, 2);
		std::string id_s = to_std(id);
		cui_node_view *v = get_view_nb(im, id_s, arg(a, 1, Dictionary()), opts, 1.0f);
		cui_node_editor_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_Z(opts, &o, width);
		EXT_Z(opts, &o, height);
		EXT_F(opts, &o, min_zoom);
		EXT_F(opts, &o, max_zoom);
		EXT_B(opts, &o, no_grid);
		EXT_B(opts, &o, minimap);
		EXT_B(opts, &o, plain);
		bool open = cui_node_editor_begin_ex(im->ui, cstr(im, a, 0, "node_editor"), v, &o);
		if (open) {
			push_scope(im, "node_editor", [](cui_ctx *u) { cui_node_editor_end(u); });
			*ext_obj<std::string>(im, "nbd_cur_editor_id", "") = id_s;
			*ext_obj<std::string>(im, "nbd_last_canvas_id", "") = id_s;
		}
		r["open"] = open;
		r["view"] = view_dict_nb(v);
		return r;
	});

	out.emplace_back("node_editor_end", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im)) return false;
		if (pop_scope(im, "node_editor")) {
			cui_node_editor_end(im->ui);
			return true;
		}
		return false;
	});

	out.emplace_back("node_begin", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		Dictionary r;
		r["selected"] = false;
		r["x"] = farg(a, 1, 0.0f);
		r["y"] = farg(a, 2, 0.0f);
		if (!ready(im)) return r;
		int node_id = iarg(a, 0, 0);
		String ed = String::utf8(ext_obj<std::string>(im, "nbd_cur_editor_id", "")->c_str());
		String pkey = String("nbd_node_pos:") + ed + ":" + String::num_int64(node_id);
		float *px = fstate(im, pkey + ":x", farg(a, 1, 0.0f));
		float *py = fstate(im, pkey + ":y", farg(a, 2, 0.0f));
		Dictionary opts = darg(a, 4);
		cui_node_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_F(opts, &o, width);
		if (::godot::cui_detail::has_key(opts, "icon")) o.icon = resolve_icon_nb(im, get_val(opts, "icon"));
		bool selected = cui_node_begin_ex(im->ui, node_id, px, py, cstr(im, a, 3, "节点"), &o);
		push_scope(im, "node", [](cui_ctx *u) { cui_node_end(u); });
		r["selected"] = selected;
		r["x"] = *px;
		r["y"] = *py;
		return r;
	});

	out.emplace_back("node_end", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im)) return false;
		if (pop_scope(im, "node")) {
			cui_node_end(im->ui);
			return true;
		}
		return false;
	});

	out.emplace_back("node_input", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return false;
		cui_pin_opts o;
		std::memset(&o, 0, sizeof o);
		Dictionary d = darg(a, 2);
		EXT_I(d, &o, type);
		return cui_node_input_ex(im->ui, iarg(a, 0, 0), cstr(im, a, 1, ""), &o);
	});

	out.emplace_back("node_output", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return false;
		cui_pin_opts o;
		std::memset(&o, 0, sizeof o);
		Dictionary d = darg(a, 2);
		EXT_I(d, &o, type);
		return cui_node_output_ex(im->ui, iarg(a, 0, 0), cstr(im, a, 1, ""), &o);
	});

	out.emplace_back("node_content_begin", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im)) return false;
		cui_node_content_begin(im->ui);
		push_scope(im, "node_content", [](cui_ctx *u) { cui_node_content_end(u); });
		return true;
	});

	out.emplace_back("node_content_end", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im)) return false;
		if (pop_scope(im, "node_content")) {
			cui_node_content_end(im->ui);
			return true;
		}
		return false;
	});

	out.emplace_back("node_link", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return false;
		return cui_node_link(im->ui, iarg(a, 0, 0), iarg(a, 1, 0), iarg(a, 2, 0));
	});

	out.emplace_back("node_link_created", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		Dictionary r;
		r["found"] = false;
		r["from"] = 0;
		r["to"] = 0;
		if (!ready(im)) return r;
		int from_pin = 0, to_pin = 0;
		bool found = cui_node_link_created(im->ui, &from_pin, &to_pin);
		r["found"] = found;
		r["from"] = from_pin;
		r["to"] = to_pin;
		return r;
	});

	out.emplace_back("node_link_removed", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		Dictionary r;
		r["found"] = false;
		r["id"] = -1;
		r["link_id"] = -1;
		if (!ready(im)) return r;
		int link_id = -1;
		bool found = cui_node_link_removed(im->ui, &link_id);
		r["found"] = found;
		r["id"] = link_id;
		r["link_id"] = link_id;
		return r;
	});

	out.emplace_back("node_deleted", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		Dictionary r;
		r["found"] = false;
		r["id"] = -1;
		r["node_id"] = -1;
		if (!ready(im)) return r;
		int node_id = -1;
		bool found = cui_node_deleted(im->ui, &node_id);
		r["found"] = found;
		r["id"] = node_id;
		r["node_id"] = node_id;
		return r;
	});

	out.emplace_back("board_begin", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		Dictionary r;
		r["open"] = false;
		if (!ready(im)) {
			r["view"] = view_dict_nb(nullptr);
			return r;
		}
		String id = sarg(a, 0, "board");
		std::string id_s = to_std(id);
		Dictionary opts = darg(a, 2);
		cui_node_view *v = get_view_nb(im, id_s, arg(a, 1, Dictionary()), opts, 1.0f);
		cui_board_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_Z(opts, &o, width);
		EXT_Z(opts, &o, height);
		EXT_F(opts, &o, min_zoom);
		EXT_F(opts, &o, max_zoom);
		EXT_F(opts, &o, snap);
		EXT_B(opts, &o, no_grid);
		EXT_B(opts, &o, minimap);
		EXT_B(opts, &o, drag_selects);
		EXT_B(opts, &o, read_only);
		EXT_B(opts, &o, no_connect);
		bool open = cui_board_begin_ex(im->ui, cstr(im, a, 0, "board"), v, &o);
		if (open) {
			push_scope(im, "board", [](cui_ctx *u) { cui_board_end(u); });
			*ext_obj<std::string>(im, "nbd_cur_board_id", "") = id_s;
			*ext_obj<std::string>(im, "nbd_last_canvas_id", "") = id_s;
		}
		r["open"] = open;
		r["view"] = view_dict_nb(v);
		return r;
	});

	out.emplace_back("board_end", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im)) return false;
		if (pop_scope(im, "board")) {
			cui_board_end(im->ui);
			return true;
		}
		return false;
	});

	out.emplace_back("board_item_begin", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		Dictionary r;
		cui_rect init_rect = arect(arg(a, 1, Dictionary()), (cui_rect){ 0, 0, 0, 0 });
		r["in_view"] = false;
		r["rect"] = rect_dict(init_rect);
		if (!ready(im)) return r;
		int item_id = iarg(a, 0, 0);
		String bid = String::utf8(ext_obj<std::string>(im, "nbd_cur_board_id", "")->c_str());
		std::string rkey = "nbd_board_rect:" + to_std(bid) + ":" + std::to_string(item_id);
		cui_rect *rp = ext_make<cui_rect>(im, rkey, [init_rect]() -> std::shared_ptr<cui_rect> {
			auto p = std::make_shared<cui_rect>();
			*p = init_rect;
			return p;
		});
		Dictionary d = darg(a, 2);
		cui_board_item_opts o;
		fill_board_item_opts_nb(im, d, o);
		bool in_view = cui_board_item_begin_ex(im->ui, item_id, rp, &o);
		if (in_view) {
			push_scope(im, "board_item", [](cui_ctx *u) { cui_board_item_end(u); });
		}
		r["in_view"] = in_view;
		r["rect"] = rect_dict(*rp);
		return r;
	});

	out.emplace_back("board_item_end", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im)) return false;
		if (pop_scope(im, "board_item")) {
			cui_board_item_end(im->ui);
			return true;
		}
		return false;
	});

	out.emplace_back("board_selected", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return false;
		return cui_board_selected(im->ui, iarg(a, 0, 0));
	});

	out.emplace_back("board_link", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		Dictionary r;
		r["selected"] = false;
		r["label"] = "";
		if (!ready(im)) return r;
		int link_id = iarg(a, 0, 0);
		Dictionary d = darg(a, 3);
		cui_board_link_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_ENUM(d, &o, path, board_path_enum);
		EXT_ENUM(d, &o, dash, board_dash_enum);
		EXT_ENUM(d, &o, start_cap, board_cap_enum);
		EXT_ENUM(d, &o, end_cap, board_cap_enum);
		EXT_SN(im, d, &o, label);
		EXT_F(d, &o, width);
		EXT_C(d, &o, color);
		o.tone = tone_opt_nb(d, "tone", CUI_TONE_NEUTRAL);

		String lkey;
		if (d.has("label_edit") && Variant(d.get("label_edit", Variant())).get_type() != Variant::NIL) {
			String bid = String::utf8(ext_obj<std::string>(im, "nbd_cur_board_id", "")->c_str());
			lkey = String("nbd_lbl:") + bid + ":" + String::num_int64(link_id);
			int cap = opt_int(d, "label_cap", 256);
			if (cap < 16) cap = 16;
			if (cap > 65536) cap = 65536;
			int *cap_p = istate(im, lkey + ":cap", cap);
			size_t alloc_cap = (size_t)(*cap_p);
			String init_lbl = String(d.get("label_edit", ""));
			char *buf = tstate(im, lkey, alloc_cap, init_lbl);
			o.label_edit = buf;
			o.label_cap = alloc_cap;
			o.label = nullptr;
		}
		bool selected = cui_board_link_ex(im->ui, link_id, iarg(a, 1, 0), iarg(a, 2, 0), &o);
		r["selected"] = selected;
		if (!lkey.is_empty()) {
			r["label"] = tstate_str(im, lkey);
		} else if (o.label) {
			r["label"] = String::utf8(o.label);
		}
		return r;
	});

	out.emplace_back("board_item_deleted", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		Dictionary r;
		r["found"] = false;
		r["id"] = -1;
		r["item_id"] = -1;
		if (!ready(im)) return r;
		int item_id = -1;
		bool found = cui_board_item_deleted(im->ui, &item_id);
		r["found"] = found;
		r["id"] = item_id;
		r["item_id"] = item_id;
		return r;
	});

	out.emplace_back("board_link_removed", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		Dictionary r;
		r["found"] = false;
		r["id"] = -1;
		r["link_id"] = -1;
		if (!ready(im)) return r;
		int link_id = -1;
		bool found = cui_board_link_removed(im->ui, &link_id);
		r["found"] = found;
		r["id"] = link_id;
		r["link_id"] = link_id;
		return r;
	});

	out.emplace_back("board_label_changed", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		Dictionary r;
		r["found"] = false;
		r["id"] = -1;
		r["link_id"] = -1;
		r["label"] = "";
		if (!ready(im)) return r;
		int link_id = -1;
		bool found = cui_board_label_changed(im->ui, &link_id);
		r["found"] = found;
		r["id"] = link_id;
		r["link_id"] = link_id;
		if (found) {
			String bid = String::utf8(ext_obj<std::string>(im, "nbd_cur_board_id", "")->c_str());
			String lkey = String("nbd_lbl:") + bid + ":" + String::num_int64(link_id);
			r["label"] = tstate_str(im, lkey);
		}
		return r;
	});

	out.emplace_back("board_link_created", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		Dictionary r;
		r["found"] = false;
		r["from"] = -1;
		r["to"] = -1;
		if (!ready(im)) return r;
		int from_item = -1, to_item = -1;
		bool found = cui_board_link_created(im->ui, &from_item, &to_item);
		r["found"] = found;
		r["from"] = from_item;
		r["to"] = to_item;
		return r;
	});

	out.emplace_back("board_link_dropped", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		Dictionary r;
		r["found"] = false;
		r["from"] = -1;
		r["from_item"] = -1;
		r["x"] = 0.0f;
		r["y"] = 0.0f;
		if (!ready(im)) return r;
		int from_item = -1;
		float x = 0.0f, y = 0.0f;
		bool found = cui_board_link_dropped(im->ui, &from_item, &x, &y);
		r["found"] = found;
		r["from"] = from_item;
		r["from_item"] = from_item;
		r["x"] = x;
		r["y"] = y;
		return r;
	});

	out.emplace_back("board_activated", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		Dictionary r;
		r["found"] = false;
		r["item_id"] = -1;
		r["id"] = -1;
		r["x"] = 0.0f;
		r["y"] = 0.0f;
		if (!ready(im)) return r;
		int item_id = -1;
		float x = 0.0f, y = 0.0f;
		bool found = cui_board_activated(im->ui, &item_id, &x, &y);
		r["found"] = found;
		r["item_id"] = item_id;
		r["id"] = item_id;
		r["x"] = x;
		r["y"] = y;
		return r;
	});

	out.emplace_back("board_menu_begin", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		Dictionary r;
		r["open"] = false;
		r["item"] = -1;
		r["link"] = -1;
		r["x"] = 0.0f;
		r["y"] = 0.0f;
		if (!ready(im)) return r;
		cui_board_target target = { -1, -1, 0.0f, 0.0f };
		bool open = cui_board_menu_begin(im->ui, cstr(im, a, 0, "board"), &target);
		if (open) push_scope(im, "board_menu", [](cui_ctx *u) { cui_board_menu_end(u); });
		r["open"] = open;
		r["item"] = target.item;
		r["link"] = target.link;
		r["x"] = target.x;
		r["y"] = target.y;
		return r;
	});

	out.emplace_back("board_menu_end", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im)) return false;
		if (pop_scope(im, "board_menu")) {
			cui_board_menu_end(im->ui);
			return true;
		}
		return false;
	});

	out.emplace_back("canvas_controls", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		Dictionary r;
		r["flags"] = 0;
		r["zoomed"] = false;
		r["fit"] = false;
		r["toggled"] = false;
		r["toggles"] = Array();
		r["view"] = view_dict_nb(nullptr);
		if (!ready(im)) return r;
		String id = sarg(a, 0, "zoom_controls");
		Dictionary opts = darg(a, 2);
		std::string vid = str_opt_nb(opts, "view_id", "");
		if (vid.empty()) {
			Variant vv = arg(a, 1, Dictionary());
			if (vv.get_type() == Variant::DICTIONARY) {
				Dictionary vd = vv;
				if (vd.has("id")) vid = to_std(String(vd.get("id", "")));
			}
		}
		if (vid.empty()) {
			String last_id = String::utf8(ext_obj<std::string>(im, "nbd_last_canvas_id", "")->c_str());
			vid = !last_id.is_empty() ? to_std(last_id) : to_std(id);
		}
		cui_node_view *v = get_view_nb(im, vid, arg(a, 1, Dictionary()), opts, 1.0f);

		cui_canvas_controls_opts o;
		std::memset(&o, 0, sizeof o);
		int nsteps = 0;
		const float *steps = nullptr;
		if (opts.has("steps")) {
			Variant sv = get_val(opts, "steps");
			steps = arr_f32(im, sv, &nsteps);
			if (nsteps <= 0) steps = nullptr;
		}
		o.steps = steps;
		o.step_count = nsteps > 0 ? nsteps : 0;
		if (::godot::cui_detail::has_key(opts, "content")) {
			o.content = arect(get_val(opts, "content"), o.content);
		}
		EXT_B(opts, &o, no_fit);
		EXT_B(opts, &o, start_side);

		Array toggles_arr;
		if (opts.has("toggles")) {
			Variant tv = get_val(opts, "toggles");
			if (tv.get_type() == Variant::ARRAY) toggles_arr = tv;
		}
		int nt = toggles_arr.size();
		cui_canvas_toggle *ct = nt > 0 ? arena_vec<cui_canvas_toggle>(im, (size_t)nt) : nullptr;
		String base_id = String("nbd_tgl:") + id + ":";
		for (int i = 0; i < nt; i++) {
			std::memset(&ct[i], 0, sizeof(ct[i]));
			Variant ev = toggles_arr[i];
			if (ev.get_type() == Variant::DICTIONARY) {
				Dictionary td = ev;
				ct[i].icon = resolve_icon_nb(im, td.get("icon", String("grid")));
				String lbl = String(td.get("label", ""));
				ct[i].label = lbl.is_empty() ? nullptr : im->strings.intern(to_std(lbl));
				String tk = String(td.get("key", lbl.is_empty() ? String::num_int64(i) : lbl));
				ct[i].on = bstate(im, base_id + tk, (bool)td.get("on", false));
			}
		}
		o.toggles = ct;
		o.toggle_count = nt;

		int flags = cui_canvas_controls_ex(im->ui, cstr(im, a, 0, "zoom_controls"), v, &o);
		Array on_states;
		for (int i = 0; i < nt; i++) on_states.push_back(ct[i].on ? *ct[i].on : false);
		r["flags"] = flags;
		r["zoomed"] = (flags & CUI_CANVAS_ZOOMED) != 0;
		r["fit"] = (flags & CUI_CANVAS_FIT) != 0;
		r["toggled"] = (flags & CUI_CANVAS_TOGGLED) != 0;
		r["toggles"] = on_states;
		r["view"] = view_dict_nb(v);
		return r;
	});

	out.emplace_back("dock_begin", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return false;
		Dictionary d = darg(a, 1);
		cui_dock_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_F(d, &o, size);
		EXT_F(d, &o, magnify);
		cui_dock_begin(im->ui, cstr(im, a, 0, "dock"), &o);
		push_scope(im, "dock", [](cui_ctx *u) { cui_dock_end(u); });
		return true;
	});

	out.emplace_back("dock_end", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im)) return false;
		if (pop_scope(im, "dock")) {
			cui_dock_end(im->ui);
			return true;
		}
		return false;
	});

	out.emplace_back("dock_item", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return false;
		Dictionary d = darg(a, 2);
		cui_dock_item_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_C(d, &o, color);
		EXT_B(d, &o, running);
		EXT_I(d, &o, badge);
		return cui_dock_item_ex(im->ui, pos_icon_nb(im, a, 0), cstr(im, a, 1, ""), &o);
	});

	out.emplace_back("dock_separator", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im)) return false;
		cui_dock_separator(im->ui);
		return true;
	});

	out.emplace_back("dockspace_begin", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return false;
		Dictionary d = darg(a, 1);
		cui_dockspace_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_SN(im, d, &o, layout);
		EXT_Z(d, &o, width);
		EXT_Z(d, &o, height);
		EXT_F(d, &o, min_panel_width);
		EXT_F(d, &o, min_panel_height);
		EXT_B(d, &o, shortcuts);
		cui_dockspace_begin_ex(im->ui, cstr(im, a, 0, "dockspace"), &o);
		push_scope(im, "dockspace", [](cui_ctx *u) { cui_dockspace_end(u); });
		return true;
	});

	out.emplace_back("dockspace_end", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im)) return false;
		if (pop_scope(im, "dockspace")) {
			cui_dockspace_end(im->ui);
			return true;
		}
		return false;
	});

	out.emplace_back("dock_panel_begin", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		Dictionary r;
		r["build"] = false;
		r["open"] = barg(a, 1, true);
		if (!ready(im)) return r;
		String title = sarg(a, 0, "面板");
		Dictionary d = darg(a, 2);
		bool closable = ::godot::cui_detail::has_key(d, "closable") ? opt_bool(d, "closable", true) : true;
		bool *op = nullptr;
		if (closable) {
			String okey = String("dock_open:") + String::utf8(str_opt_nb(d, "open_key", to_std(title)).c_str());
			op = bstate(im, okey, barg(a, 1, true));
			if (d.has("set_open")) *op = opt_bool(d, "set_open", *op);
		}
		cui_dock_panel_opts o;
		std::memset(&o, 0, sizeof o);
		if (::godot::cui_detail::has_key(d, "icon")) o.icon = resolve_icon_nb(im, get_val(d, "icon"));
		EXT_B(d, &o, dirty);
		bool build = cui_dock_panel_begin_ex(im->ui, im->strings.intern(to_std(title)), op, &o);
		if (build) push_scope(im, "dock_panel", [](cui_ctx *u) { cui_dock_panel_end(u); });
		r["build"] = build;
		r["open"] = op ? *op : true;
		return r;
	});

	out.emplace_back("dock_panel_end", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im)) return false;
		if (pop_scope(im, "dock_panel")) {
			cui_dock_panel_end(im->ui);
			return true;
		}
		return false;
	});

	out.emplace_back("dock_save", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		Dictionary r;
		r["ok"] = false;
		r["text"] = "";
		r["length"] = 0;
		if (!ready_ui(im)) return r;
		const char *id = cstr(im, a, 0, "dockspace");
		std::vector<char> buf(65536, 0);
		size_t n = cui_dock_save(im->ui, id, buf.data(), buf.size());
		if (n >= buf.size() && n < 16 * 1024 * 1024) {
			std::vector<char> big(n + 1, 0);
			size_t n2 = cui_dock_save(im->ui, id, big.data(), big.size());
			if (n2 < big.size()) {
				r["ok"] = n2 > 0;
				r["text"] = n2 > 0 ? String::utf8(big.data(), (int)n2) : String();
				r["length"] = (int64_t)n2;
				return r;
			}
		}
		size_t used = n;
		if (used >= buf.size()) used = buf.size() - 1;
		r["ok"] = n > 0;
		r["text"] = n > 0 ? String::utf8(buf.data(), (int)used) : String();
		r["length"] = (int64_t)n;
		return r;
	});

	out.emplace_back("dock_load", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready_ui(im)) return false;
		const char *text = im->strings.intern(stdarg(a, 1, ""));
		return cui_dock_load(im->ui, cstr(im, a, 0, "dockspace"), text);
	});
}
} // namespace

CUI_EXT_REGISTER(build_nodes_board_dock)
} // namespace cui_ext
} // namespace godot

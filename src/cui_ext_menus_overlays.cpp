#include "cui_ext.h"

#include <cstring>

namespace godot {
namespace cui_ext {

namespace {

int placement_of(const Variant &v, int def) {
	return named_enum(v, def, {
		{ "bottom_start", CUI_PLACE_BOTTOM_START },
		{ "bottom", CUI_PLACE_BOTTOM },
		{ "bottom_end", CUI_PLACE_BOTTOM_END },
		{ "top_start", CUI_PLACE_TOP_START },
		{ "top", CUI_PLACE_TOP },
		{ "top_end", CUI_PLACE_TOP_END },
		{ "right_start", CUI_PLACE_RIGHT_START },
		{ "left_start", CUI_PLACE_LEFT_START },
		{ "right", CUI_PLACE_RIGHT },
		{ "left", CUI_PLACE_LEFT },
	});
}

int side_of(const Variant &v, int def) {
	return named_enum(v, def, {
		{ "right", CUI_SIDE_RIGHT },
		{ "left", CUI_SIDE_LEFT },
		{ "bottom", CUI_SIDE_BOTTOM },
		{ "top", CUI_SIDE_TOP },
	});
}

const char *opt_str_null(CuiView::Impl *im, const Dictionary &d, const char *key, bool empty_as_null) {
	if (!cui_detail::has_key(d, key)) return nullptr;
	Variant v = cui_detail::get_val(d, key);
	if (v.get_type() == Variant::NIL) return nullptr;
	String s = v;
	if (empty_as_null && s.is_empty()) return nullptr;
	return im->strings.intern(cui_detail::to_std(s));
}

String state_key_from(const Dictionary &d, const String &def_key) {
	if (cui_detail::has_key(d, "key")) {
		Variant kv = cui_detail::get_val(d, "key");
		if (kv.get_type() != Variant::NIL && !String(kv).is_empty()) return String(kv);
	}
	return def_key;
}

void build_menus_overlays(RegList &out) {
	const std::string cat = "菜单与弹层";

	out.emplace_back("alert", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return false;
		cui_alert_opts o;
		std::memset(&o, 0, sizeof o);
		Dictionary d = darg(a, 1);
		EXT_SN(im, d, &o, description);
		if (cui_detail::has_key(d, "tone")) o.tone = (cui_tone)cui_detail::parse_tone(cui_detail::get_val(d, "tone"), CUI_TONE_NEUTRAL);
		EXT_ICON(im, d, &o, icon);
		EXT_B(d, &o, dismissible);
		return cui_alert_ex(im->ui, cstr(im, a, 0, "提示"), &o);
	});

	out.emplace_back("command_palette", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		Array items = aarg(a, 1);
		int n = items.size();
		cui_command *cmds = arena_vec<cui_command>(im, (size_t)(n > 0 ? n : 1));
		if (n > 0) std::memset(cmds, 0, sizeof(cui_command) * (size_t)n);
		for (int i = 0; i < n; i++) {
			Variant it = items[i];
			if (it.get_type() == Variant::DICTIONARY) {
				Dictionary cd = it;
				cmds[i].title = im->strings.intern(cui_detail::to_std(String(cd.get("title", ""))));
				cmds[i].icon = icon_opt(cd, "icon", im->strings);
				cmds[i].group = opt_str_null(im, cd, "group", true);
				cmds[i].shortcut = opt_str_null(im, cd, "shortcut", true);
			} else {
				cmds[i].title = im->strings.intern(cui_detail::to_std(String(it)));
			}
		}
		Dictionary d = darg(a, 2);
		String skey = state_key_from(d, "command_palette_open");
		bool *op = bstate(im, skey, barg(a, 0, false));
		if (cui_detail::has_key(d, "set_open")) *op = (bool)cui_detail::get_val(d, "set_open");
		int chosen = cui_command_palette(im->ui, op, cmds, n);
		Dictionary res;
		res["index"] = chosen;
		res["changed"] = chosen >= 0;
		res["open"] = *op;
		res["query"] = String::utf8(cui_command_palette_query(im->ui));
		res["chosen_title"] = (chosen >= 0 && chosen < n && cmds[chosen].title) ? String::utf8(cmds[chosen].title) : String();
		res["state_key"] = skey;
		return res;
	});

	out.emplace_back("command_palette_query", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready_ui(im)) return String();
		const char *q = cui_command_palette_query(im->ui);
		return q ? String::utf8(q) : String();
	});

	out.emplace_back("confirm_popover", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return false;
		cui_confirm_popover_opts o;
		std::memset(&o, 0, sizeof o);
		Dictionary d = darg(a, 1);
		EXT_SN(im, d, &o, title);
		EXT_SN(im, d, &o, description);
		EXT_SN(im, d, &o, confirm_label);
		EXT_SN(im, d, &o, cancel_label);
		EXT_B(d, &o, danger);
		if (cui_detail::has_key(d, "placement")) o.placement = (cui_placement)placement_of(cui_detail::get_val(d, "placement"), (int)o.placement);
		return cui_confirm_popover_ex(im->ui, cstr(im, a, 0, "confirm"), &o);
	});

	out.emplace_back("context_menu_begin", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return false;
		bool open = cui_context_menu_begin(im->ui, cstr(im, a, 0, "ctx"));
		if (open) push_scope(im, "context_menu", [](cui_ctx *u) { cui_context_menu_end(u); });
		return open;
	});

	out.emplace_back("context_menu_end", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im)) return false;
		if (pop_scope(im, "context_menu")) {
			cui_context_menu_end(im->ui);
			return true;
		}
		return false;
	});

	out.emplace_back("dialog_begin", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return false;
		String title = sarg(a, 0, "对话框");
		Dictionary d = darg(a, 2);
		String skey = state_key_from(d, "dialog_open:" + title);
		bool *op = bstate(im, skey, barg(a, 1, false));
		if (cui_detail::has_key(d, "set_open")) *op = (bool)cui_detail::get_val(d, "set_open");
		cui_dialog_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_SN(im, d, &o, description);
		EXT_F(d, &o, width);
		EXT_B(d, &o, no_close_button);
		EXT_B(d, &o, persistent);
		EXT_B(d, &o, draggable);
		EXT_B(d, &o, resizable);
		bool open_body = cui_dialog_begin(im->ui, cstr(im, a, 0, "对话框"), op, &o);
		if (open_body) push_scope(im, "dialog", [](cui_ctx *u) { cui_dialog_end(u); });
		return open_body;
	});

	out.emplace_back("dialog_end", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im)) return false;
		if (pop_scope(im, "dialog")) {
			cui_dialog_end(im->ui);
			return true;
		}
		return false;
	});

	out.emplace_back("dialog_footer_begin", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im)) return false;
		cui_dialog_footer_begin(im->ui);
		push_scope(im, "dialog_footer", [](cui_ctx *u) { cui_dialog_footer_end(u); });
		return true;
	});

	out.emplace_back("dialog_footer_end", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im)) return false;
		if (pop_scope(im, "dialog_footer")) {
			cui_dialog_footer_end(im->ui);
			return true;
		}
		return false;
	});

	out.emplace_back("hover_card_begin", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return false;
		cui_hover_card_opts o;
		std::memset(&o, 0, sizeof o);
		Dictionary d = darg(a, 1);
		if (cui_detail::has_key(d, "placement")) o.placement = (cui_placement)placement_of(cui_detail::get_val(d, "placement"), (int)o.placement);
		EXT_F(d, &o, width);
		EXT_F(d, &o, delay);
		bool open = cui_hover_card_begin(im->ui, cstr(im, a, 0, "hc"), &o);
		if (open) push_scope(im, "hover_card", [](cui_ctx *u) { cui_hover_card_end(u); });
		return open;
	});

	out.emplace_back("hover_card_end", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im)) return false;
		if (pop_scope(im, "hover_card")) {
			cui_hover_card_end(im->ui);
			return true;
		}
		return false;
	});

	out.emplace_back("menu_bar_begin", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return false;
		cui_menu_bar_opts o;
		std::memset(&o, 0, sizeof o);
		Dictionary d = darg(a, 1);
		EXT_B(d, &o, no_border);
		cui_menu_bar_begin(im->ui, cstr(im, a, 0, "menubar"), &o);
		push_scope(im, "menu_bar", [](cui_ctx *u) { cui_menu_bar_end(u); });
		return true;
	});

	out.emplace_back("menu_bar_end", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im)) return false;
		if (pop_scope(im, "menu_bar")) {
			cui_menu_bar_end(im->ui);
			return true;
		}
		return false;
	});

	out.emplace_back("menu_bar_menu_begin", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return false;
		cui_menu_bar_menu_opts o;
		std::memset(&o, 0, sizeof o);
		Dictionary d = darg(a, 1);
		if (cui_detail::has_key(d, "mnemonic")) {
			Variant mv = cui_detail::get_val(d, "mnemonic");
			if (mv.get_type() == Variant::INT || mv.get_type() == Variant::FLOAT) {
				o.mnemonic = (char)(int64_t)mv;
			} else {
				CharString cs = String(mv).utf8();
				o.mnemonic = (cs.get_data() && cs.get_data()[0]) ? cs.get_data()[0] : 0;
			}
		}
		EXT_F(d, &o, width);
		EXT_B(d, &o, disabled);
		bool open = cui_menu_bar_menu_begin(im->ui, cstr(im, a, 0, "菜单"), &o);
		if (open) push_scope(im, "menu_bar_menu", [](cui_ctx *u) { cui_menu_bar_menu_end(u); });
		return open;
	});

	out.emplace_back("menu_bar_menu_end", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im)) return false;
		if (pop_scope(im, "menu_bar_menu")) {
			cui_menu_bar_menu_end(im->ui);
			return true;
		}
		return false;
	});

	out.emplace_back("menu_begin", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return false;
		cui_menu_opts o;
		std::memset(&o, 0, sizeof o);
		Dictionary d = darg(a, 1);
		EXT_ICON(im, d, &o, icon);
		if (cui_detail::has_key(d, "variant")) o.variant = (cui_button_variant)cui_detail::parse_button_variant(cui_detail::get_val(d, "variant"), CUI_BUTTON_DEFAULT);
		if (cui_detail::has_key(d, "placement")) o.placement = (cui_placement)placement_of(cui_detail::get_val(d, "placement"), (int)o.placement);
		EXT_F(d, &o, width);
		EXT_B(d, &o, icon_only);
		bool open = cui_menu_begin(im->ui, cstr(im, a, 0, "菜单"), &o);
		if (open) push_scope(im, "menu", [](cui_ctx *u) { cui_menu_end(u); });
		return open;
	});

	out.emplace_back("menu_end", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im)) return false;
		if (pop_scope(im, "menu")) {
			cui_menu_end(im->ui);
			return true;
		}
		return false;
	});

	out.emplace_back("menu_item", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return false;
		cui_menu_item_opts o;
		std::memset(&o, 0, sizeof o);
		Dictionary d = darg(a, 1);
		EXT_ICON(im, d, &o, icon);
		EXT_SN(im, d, &o, shortcut);
		EXT_B(d, &o, danger);
		EXT_B(d, &o, disabled);
		EXT_B(d, &o, checked);
		if (cui_detail::has_key(d, "font")) o.font = cui_detail::parse_font_role(cui_detail::get_val(d, "font"), CUI_FONT_BODY);
		EXT_F(d, &o, text_size);
		return cui_menu_item_ex(im->ui, cstr(im, a, 0, "项目"), &o);
	});

	out.emplace_back("menu_label", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		cui_menu_label(im->ui, cstr(im, a, 0, ""));
		return Variant();
	});

	out.emplace_back("menu_separator", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im)) return Variant();
		cui_menu_separator(im->ui);
		return Variant();
	});

	out.emplace_back("popover_begin", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return false;
		cui_popover_opts o;
		std::memset(&o, 0, sizeof o);
		Dictionary d = darg(a, 1);
		if (cui_detail::has_key(d, "placement")) o.placement = (cui_placement)placement_of(cui_detail::get_val(d, "placement"), (int)o.placement);
		EXT_F(d, &o, width);
		EXT_F(d, &o, pad);
		EXT_F(d, &o, gap);
		bool open = cui_popover_begin(im->ui, cstr(im, a, 0, "pop"), &o);
		if (open) push_scope(im, "popover", [](cui_ctx *u) { cui_popover_end(u); });
		return open;
	});

	out.emplace_back("popover_close", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready_ui(im)) return Variant();
		cui_popover_close(im->ui, cstr(im, a, 0, "pop"));
		return Variant();
	});

	out.emplace_back("popover_end", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im)) return false;
		if (pop_scope(im, "popover")) {
			cui_popover_end(im->ui);
			return true;
		}
		return false;
	});

	out.emplace_back("popover_is_open", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready_ui(im)) return false;
		return cui_popover_is_open(im->ui, cstr(im, a, 0, "pop"));
	});

	out.emplace_back("popover_open", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready_ui(im)) return Variant();
		cui_popover_open(im->ui, cstr(im, a, 0, "pop"));
		return Variant();
	});

	out.emplace_back("popover_toggle", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready_ui(im)) return Variant();
		cui_popover_toggle(im->ui, cstr(im, a, 0, "pop"));
		return Variant();
	});

	out.emplace_back("sheet_begin", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return false;
		String title = sarg(a, 0, "抽屉");
		Dictionary d = darg(a, 2);
		String skey = state_key_from(d, "sheet_open:" + title);
		bool *op = bstate(im, skey, barg(a, 1, false));
		if (cui_detail::has_key(d, "set_open")) *op = (bool)cui_detail::get_val(d, "set_open");
		cui_sheet_opts o;
		std::memset(&o, 0, sizeof o);
		if (cui_detail::has_key(d, "side")) o.side = (cui_side)side_of(cui_detail::get_val(d, "side"), (int)o.side);
		EXT_F(d, &o, size);
		EXT_SN(im, d, &o, description);
		bool open_body = cui_sheet_begin(im->ui, cstr(im, a, 0, "抽屉"), op, &o);
		if (open_body) push_scope(im, "sheet", [](cui_ctx *u) { cui_sheet_end(u); });
		return open_body;
	});

	out.emplace_back("sheet_end", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im)) return false;
		if (pop_scope(im, "sheet")) {
			cui_sheet_end(im->ui);
			return true;
		}
		return false;
	});

	out.emplace_back("toast_action_clicked", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready_ui(im)) return false;
		return cui_toast_action_clicked(im->ui, iarg(a, 0, 0));
	});

	out.emplace_back("toast_dismiss", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready_ui(im)) return Variant();
		cui_toast_dismiss(im->ui, iarg(a, 0, 0));
		return Variant();
	});

	out.emplace_back("toast", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready_ui(im)) return -1;
		cui_toast_opts o;
		std::memset(&o, 0, sizeof o);
		Dictionary d = darg(a, 1);
		EXT_SN(im, d, &o, description);
		if (cui_detail::has_key(d, "tone")) o.tone = (cui_tone)cui_detail::parse_tone(cui_detail::get_val(d, "tone"), CUI_TONE_NEUTRAL);
		EXT_F(d, &o, duration);
		EXT_SN(im, d, &o, action);
		EXT_B(d, &o, show_timer);
		return cui_toast_ex(im->ui, cstr(im, a, 0, "通知"), &o);
	});

	out.emplace_back("tooltip", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		cui_tooltip(im->ui, cstr(im, a, 0, ""));
		return Variant();
	});

	out.emplace_back("tour", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return 0;
		String id = sarg(a, 0, "tour");
		Array steps_in = aarg(a, 1);
		int n = steps_in.size();
		Dictionary d = darg(a, 3);
		String skey = state_key_from(d, "tour:" + id + ":step");
		int *step = istate(im, skey, iarg(a, 2, -1));
		if (cui_detail::has_key(d, "set_step")) *step = cui_detail::opt_int(d, "set_step", *step);
		cui_tour_step *steps = arena_vec<cui_tour_step>(im, (size_t)(n > 0 ? n : 1));
		if (n > 0) std::memset(steps, 0, sizeof(cui_tour_step) * (size_t)n);
		for (int i = 0; i < n; i++) {
			Dictionary sd = steps_in[i].get_type() == Variant::DICTIONARY ? Dictionary(steps_in[i]) : Dictionary();
			steps[i].target = 0;
			if (cui_detail::has_key(sd, "target_last") && (bool)cui_detail::get_val(sd, "target_last")) {
				steps[i].target = cui_last_id(im->ui);
			} else if (cui_detail::has_key(sd, "target")) {
				Variant tv = cui_detail::get_val(sd, "target");
				if (tv.get_type() == Variant::STRING || tv.get_type() == Variant::STRING_NAME) {
					const char *ts = im->strings.intern(cui_detail::to_std(String(tv)));
					steps[i].target = cui_make_id(im->ui, ts);
				} else if (tv.get_type() == Variant::INT || tv.get_type() == Variant::FLOAT) {
					steps[i].target = (cui_id)(uint32_t)(int64_t)tv;
				}
			}
			steps[i].title = opt_str_null(im, sd, "title", true);
			steps[i].body = opt_str_null(im, sd, "body", true);
			if (cui_detail::has_key(sd, "placement")) steps[i].placement = (cui_placement)placement_of(cui_detail::get_val(sd, "placement"), CUI_PLACE_BOTTOM_START);
		}
		cui_tour_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_F(d, &o, width);
		EXT_F(d, &o, padding);
		EXT_B(d, &o, block_target);
		EXT_SN(im, d, &o, next_label);
		EXT_SN(im, d, &o, back_label);
		EXT_SN(im, d, &o, done_label);
		EXT_SN(im, d, &o, count_format);
		return cui_tour_ex(im->ui, cstr(im, a, 0, "tour"), steps, n, step, &o);
	});

	out.emplace_back("veil_begin", cat, [](CuiView::Impl *im, CuiView *, const Array &a) -> Variant {
		if (!ready(im)) return Variant();
		String id = sarg(a, 0, "veil");
		Dictionary d = darg(a, 2);
		String skey = state_key_from(d, "veil:" + id + ":revealed");
		bool *rev = bstate(im, skey, barg(a, 1, false));
		if (cui_detail::has_key(d, "set_revealed")) *rev = (bool)cui_detail::get_val(d, "set_revealed");
		cui_veil_opts o;
		std::memset(&o, 0, sizeof o);
		EXT_SN(im, d, &o, label);
		EXT_SN(im, d, &o, hint);
		EXT_B(d, &o, toggle);
		EXT_F(d, &o, radius);
		EXT_C(d, &o, color);
		EXT_Z(d, &o, width);
		bool changed = cui_veil_begin_ex(im->ui, cstr(im, a, 0, "veil"), rev, &o);
		push_scope(im, "veil", [](cui_ctx *u) { cui_veil_end(u); });
		Dictionary res;
		res["changed"] = changed;
		res["revealed"] = *rev;
		res["state_key"] = skey;
		return res;
	});

	out.emplace_back("veil_end", cat, [](CuiView::Impl *im, CuiView *, const Array &) -> Variant {
		if (!ready(im)) return false;
		if (pop_scope(im, "veil")) {
			cui_veil_end(im->ui);
			return true;
		}
		return false;
	});
}

} // namespace
CUI_EXT_REGISTER(build_menus_overlays)

} // namespace cui_ext
} // namespace godot

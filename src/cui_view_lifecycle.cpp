#include "cui_view_impl.h"

namespace godot {

namespace {

struct BorderlessWindowRef {
	bool saved_borderless = false;
	int refs = 0;
};
std::unordered_map<uint64_t, BorderlessWindowRef> g_borderless_refs;

}

void CuiView::Impl::apply_date_strings() {
		if (!ui) return;
		String loc = date_locale;
		if (loc.is_empty()) {
			TranslationServer *ts = TranslationServer::get_singleton();
			if (ts) loc = ts->get_locale();
			if (loc.is_empty() && OS::get_singleton()) loc = OS::get_singleton()->get_locale();
		}
		String lower = loc.to_lower();
		loc_chars.clear();
		std::memset(&loc_strings, 0, sizeof loc_strings);
		if (lower.begins_with("zh")) {
			const char *months[12] = { "1月", "2月", "3月", "4月", "5月", "6月", "7月", "8月", "9月", "10月", "11月", "12月" };
			const char *weekdays[7] = { "周一", "周二", "周三", "周四", "周五", "周六", "周日" };
			const char *wmin[7] = { "一", "二", "三", "四", "五", "六", "日" };
			for (int i = 0; i < 12; i++) loc_chars.emplace_back(String::utf8(months[i]).utf8());
			for (int i = 0; i < 7; i++) loc_chars.emplace_back(String::utf8(weekdays[i]).utf8());
			for (int i = 0; i < 7; i++) loc_chars.emplace_back(String::utf8(wmin[i]).utf8());
			loc_chars.emplace_back(String::utf8("今天").utf8());
			for (int i = 0; i < 12; i++) {
				loc_strings.month[i] = loc_chars[(size_t)i].get_data();
				loc_strings.month_short[i] = loc_chars[(size_t)i].get_data();
			}
			for (int i = 0; i < 7; i++) {
				loc_strings.weekday[i] = loc_chars[(size_t)(12 + i)].get_data();
				loc_strings.weekday_short[i] = loc_chars[(size_t)(12 + i)].get_data();
				loc_strings.weekday_min[i] = loc_chars[(size_t)(19 + i)].get_data();
			}
			loc_strings.today = loc_chars[26].get_data();
			loc_strings.day_first = true;
			loc_strings.ymd = true;
			cui_set_strings(ui, &loc_strings);
		} else {
			cui_set_strings(ui, nullptr);
		}
		dirty = true;
	}

bool CuiView::Impl::apply_reduced_motion() {
		bool target = reduced_motion;
		if (auto_reduced_motion) {
			DisplayServer *ds = DisplayServer::get_singleton();
			target = (ds && ds->accessibility_should_reduce_animation() != 0);
		}
		bool changed = (!reduced_motion_synced || target != applied_reduced_motion);
		if (ui && changed) cui_set_reduced_motion(ui, target);
		if (changed) {
			applied_reduced_motion = target;
			reduced_motion_synced = true;
			dirty = true;
		}
		return changed;
	}

void CuiView::Impl::request_restart(CuiView *v) {
		if (!ui) return;
		if (building) {
			restart_pending = true;
			dirty = true;
			return;
		}
		cui_id f = v->has_focus() ? cui_focused_id(ui) : 0;
		stop(v, false);
		if (f != 0) restart_focus_id = f;
		else if (!v->has_focus()) restart_focus_id = 0;
		start(v);
	}

void CuiView::Impl::apply_theme() {
		if (!ui) return;
		cui_theme *t = cui_theme_get(ui);
		if (t) t->font_scale = font_scale > 0.0f ? font_scale : 1.0f;
	}

bool CuiView::Impl::start(CuiView *v) {
		if (ui) return true;
		sw = cui_sw_create();
		if (!sw) {
			restart_focus_id = 0;
			return false;
		}
		if (software_threads > 0) cui_sw_set_threads(sw, software_threads);
		cui_ctx_desc desc;
		std::memset(&desc, 0, sizeof desc);
		desc.renderer = cui_sw_iface(sw);
		desc.theme = dark_mode ? CUI_THEME_DARK : CUI_THEME_LIGHT;
		desc.accent = (cui_accent)clampi(accent, 0, CUI_ACCENT_COUNT - 1);
		desc.load_system_cjk = false;
		ui = cui_create(&desc);
		if (!ui) {
			cui_sw_destroy(sw);
			sw = nullptr;
			restart_focus_id = 0;
			return false;
		}
		generation++;
		building = false;
		restart_pending = false;
		view_ptr = v;
		last_cursor_shape = -1;
		load_fonts();
		apply_theme();
		apply_date_strings();
		reduced_motion_synced = false;
		apply_reduced_motion();
		window_ref = v ? v->get_window() : nullptr;
		if (accessibility_enabled) cui_semantics_enable(ui, true);
		apply_platform_iface();
		if (custom_title_bar) sync_title_bar_window(v);
		if (use_godot_fonts && ensure_text_server().is_valid()) {
			cui_glyph_provider gp;
			gp.user = this;
			gp.advance = &Impl::cb_godot_advance;
			gp.bitmap = &Impl::cb_godot_bitmap;
			cui_set_glyph_provider(ui, &gp);
		}
		cui_sw_set_incremental(sw, true);
		window_focused = v->get_window() ? v->get_window()->has_focus() : true;
		cui_input_focus(ui, window_focused);
		std::memset(touch_down, 0, sizeof touch_down);
		if (restart_focus_id != 0) {
			if (v->has_focus()) cui_focus_id(ui, restart_focus_id);
			else restart_focus_id = 0;
		}
		dirty = true;
		first_frame = true;
		return true;
	}

void CuiView::Impl::stop(CuiView *v, bool clear_restart_focus) {
		view_ptr = nullptr;
		last_cursor_shape = -1;
		if (clear_restart_focus) restart_focus_id = 0;
		if (ui) cui_input_file_hover(ui, false, 0, 0);
		trackpad_state = 0;
		drop_pos_override_valid = false;
		window_ref = nullptr;
		generation++;
		building = false;
		restart_pending = false;
		if (ime_active) deactivate_ime(v);
		clear_subviewport_slots(true);
		open_blocks.clear();
		ext_scopes.clear();
		arena_blocks.clear();
		canvas_cbs.clear();
		in_canvas_paint = false;
		strings.clear();
		free_all_accessibility_elements();
		if (ui) {
			for (auto &fn : ext_cleanup) {
				if (fn) fn();
			}
			cui_set_strings(ui, nullptr);
			if (accessibility_enabled) cui_semantics_enable(ui, false);
			for (auto &kv : image_cache) {
				if (kv.second.tex != 0) {
					cui_image_destroy(ui, kv.second.tex);
					kv.second.tex = 0;
				}
			}
			cui_destroy(ui);
			ui = nullptr;
		}
		ext_cleanup.clear();
		ext_structs.clear();
		godot_font_map.clear();
		glyph_scratch.clear();
		free_emoji_resources();
		text_server = Ref<TextServer>();
		if (sw) {
			cui_sw_destroy(sw);
			sw = nullptr;
		}
		texture = Ref<ImageTexture>();
		image = Ref<Image>();
		pixels = PackedByteArray();
		px_w = px_h = 0;
		view_w = view_h = 0.0f;
		dirty = true;
		first_frame = true;
	}

void CuiView::Impl::apply_platform_iface() {
		if (!ui) return;
		cui_platform_iface pi;
		std::memset(&pi, 0, sizeof pi);
		pi.user = this;
		pi.set_clipboard = cb_set_clipboard;
		pi.get_clipboard = cb_get_clipboard;
		pi.set_cursor = cb_set_cursor;
		pi.set_text_input_rect = cb_set_text_input_rect;
		pi.window_frame = custom_title_bar ? cb_window_frame : nullptr;
		pi.window_button = custom_title_bar ? cb_window_button : nullptr;
		pi.draw_emoji = (load_emoji && ensure_emoji_font()) ? &cb_draw_emoji : nullptr;
		cui_set_platform(ui, &pi);
	}

void CuiView::Impl::restore_title_bar_window() {
		if (!title_bar_win_modified) return;
		uint64_t old_wid = title_bar_win_id;
		title_bar_win_modified = false;
		title_bar_win_id = 0;
		auto it = g_borderless_refs.find(old_wid);
		if (it == g_borderless_refs.end()) return;
		if (it->second.refs > 1) {
			it->second.refs -= 1;
			return;
		}
		bool saved = it->second.saved_borderless;
		g_borderless_refs.erase(it);
		Window *win = Object::cast_to<Window>(ObjectDB::get_instance(old_wid));
		if (win) win->set_flag(Window::FLAG_BORDERLESS, saved);
	}

void CuiView::Impl::sync_title_bar_window(CuiView *v) {
		if (custom_title_bar) {
			Window *w = v ? v->get_window() : nullptr;
			if (w) {
				uint64_t wid = (uint64_t)w->get_instance_id();
				if (title_bar_win_modified) {
					if (title_bar_win_id == wid) {
						w->set_flag(Window::FLAG_BORDERLESS, true);
						apply_platform_iface();
						dirty = true;
						return;
					}
					restore_title_bar_window();
				}
				auto it = g_borderless_refs.find(wid);
				if (it == g_borderless_refs.end()) {
					g_borderless_refs[wid] = { w->get_flag(Window::FLAG_BORDERLESS), 1 };
				} else {
					it->second.refs += 1;
				}
				w->set_flag(Window::FLAG_BORDERLESS, true);
				title_bar_win_id = wid;
				title_bar_win_modified = true;
			}
		} else {
			restore_title_bar_window();
		}
		apply_platform_iface();
		dirty = true;
	}

bool CuiView::Impl::cb_window_frame(void *user, cui_window_frame *frame) {
		Impl *self = (Impl *)user;
		if (!self || !frame) return false;
		Window *win = self->window_ref;
		frame->maximized = win && win->get_mode() == Window::MODE_MAXIMIZED;
		frame->resizable = win ? !win->get_flag(Window::FLAG_RESIZE_DISABLED) : true;
		frame->system_buttons = false;
		frame->system_buttons_rect = cui_rect{ 0, 0, 0, 0 };
		return win != nullptr;
	}

void CuiView::Impl::cb_window_button(void *user, cui_window_button button) {
		Impl *self = (Impl *)user;
		if (!self || !self->window_ref) return;
		Window *win = self->window_ref;
		DisplayServer *ds = DisplayServer::get_singleton();
		int wid = (int)win->get_window_id();
		switch (button) {
			case CUI_WINDOW_BUTTON_MINIMIZE:
				if (ds) ds->call_deferred("window_set_mode", (int)DisplayServer::WINDOW_MODE_MINIMIZED, wid);
				break;
			case CUI_WINDOW_BUTTON_MAXIMIZE:
				if (ds) ds->call_deferred("window_set_mode", (int)DisplayServer::WINDOW_MODE_MAXIMIZED, wid);
				break;
			case CUI_WINDOW_BUTTON_RESTORE:
				if (ds) ds->call_deferred("window_set_mode", (int)DisplayServer::WINDOW_MODE_WINDOWED, wid);
				break;
			case CUI_WINDOW_BUTTON_CLOSE:
				win->call_deferred("propagate_notification", Node::NOTIFICATION_WM_CLOSE_REQUEST);
				break;
		}
	}

void CuiView::Impl::cb_set_clipboard(void *user, const char *utf8) {
		Impl *self = (Impl *)user;
		DisplayServer *ds = DisplayServer::get_singleton();
		if (ds && utf8) ds->clipboard_set(String::utf8(utf8));
		(void)self;
	}

const char *CuiView::Impl::cb_get_clipboard(void *user) {
		Impl *self = (Impl *)user;
		DisplayServer *ds = DisplayServer::get_singleton();
		self->clipboard_buf.clear();
		if (ds) {
			String s = ds->clipboard_get();
			self->clipboard_buf = to_std(s);
		}
		return self->clipboard_buf.c_str();
	}

void CuiView::Impl::cb_set_cursor(void *user, cui_cursor cursor) {
		Impl *self = (Impl *)user;
		if (!self || !self->mouse_inside) return;
		DisplayServer *ds = DisplayServer::get_singleton();
		if (!ds) return;
		DisplayServer::CursorShape shape = DisplayServer::CURSOR_ARROW;
		switch (cursor) {
			case CUI_CURSOR_HAND: shape = DisplayServer::CURSOR_POINTING_HAND; break;
			case CUI_CURSOR_TEXT: shape = DisplayServer::CURSOR_IBEAM; break;
			case CUI_CURSOR_RESIZE_EW: shape = DisplayServer::CURSOR_HSIZE; break;
			case CUI_CURSOR_RESIZE_NS: shape = DisplayServer::CURSOR_VSIZE; break;
			case CUI_CURSOR_MOVE: shape = DisplayServer::CURSOR_MOVE; break;
			case CUI_CURSOR_NOT_ALLOWED: shape = DisplayServer::CURSOR_FORBIDDEN; break;
			default: shape = DisplayServer::CURSOR_ARROW; break;
		}
		if (self->last_cursor_shape == (int)shape) return;
		self->last_cursor_shape = (int)shape;
		if (self->view_ptr) self->view_ptr->set_default_cursor_shape((Control::CursorShape)(int)shape);
		ds->cursor_set_shape(shape);
	}

void CuiView::Impl::cb_set_text_input_rect(void *user, cui_rect caret) {
		Impl *self = (Impl *)user;
		self->ime_caret = caret;
		self->ime_caret_valid = true;
	}

} // namespace godot

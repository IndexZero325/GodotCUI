#include "cui_view_impl.h"

#include <deque>
#include <map>
#include <vector>

namespace godot {

namespace {

int g_cui_end_frame_depth = 0;

struct DeferredCuiTeardown {
	cui_ctx *ui = nullptr;
	cui_sw_renderer *sw = nullptr;
	bool semantics_on = false;
	std::vector<cui_texture> texs;
	std::vector<std::function<void()>> cleanup;
	std::unordered_map<std::string, std::shared_ptr<void>> ext_structs_keep;
	std::vector<std::shared_ptr<void>> arena_blocks_keep;
	std::deque<std::string> strings_pool_keep;
	std::vector<uint8_t> cjk_font_keep;
	std::vector<uint8_t> cjk_bold_keep;
};

std::vector<DeferredCuiTeardown> g_deferred_cui;
std::vector<std::map<std::string, CuiView::Impl::SubViewportSlot>> g_deferred_sv_maps;

} // namespace

int cui_end_frame_depth() {
	return g_cui_end_frame_depth;
}

void cui_end_frame_depth_enter() {
	++g_cui_end_frame_depth;
}

void cui_end_frame_depth_exit() {
	if (g_cui_end_frame_depth > 0) --g_cui_end_frame_depth;
}

void defer_subviewport_slot_map(std::map<std::string, CuiView::Impl::SubViewportSlot> &slots) {
	std::map<std::string, CuiView::Impl::SubViewportSlot> tmp;
	tmp.swap(slots);
	g_deferred_sv_maps.push_back(std::move(tmp));
}

void flush_deferred_cui_teardowns() {
	std::vector<DeferredCuiTeardown> batch;
	batch.swap(g_deferred_cui);
	for (auto &dt : batch) {
		if (dt.ui) {
			for (auto &fn : dt.cleanup) {
				if (fn) fn();
			}
			dt.cleanup.clear();
			cui_set_strings(dt.ui, nullptr);
			if (dt.semantics_on) cui_semantics_enable(dt.ui, false);
			for (cui_texture t : dt.texs) {
				if (t != 0) cui_image_destroy(dt.ui, t);
			}
			dt.texs.clear();
			cui_destroy(dt.ui);
			dt.ui = nullptr;
		}
		if (dt.sw) {
			cui_sw_destroy(dt.sw);
			dt.sw = nullptr;
		}
		dt.ext_structs_keep.clear();
		dt.arena_blocks_keep.clear();
		dt.strings_pool_keep.clear();
	}
	batch.clear();
	g_deferred_sv_maps.clear();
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
		if (building || in_canvas_paint || g_cui_end_frame_depth > 0) {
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
		if (accessibility_enabled) cui_semantics_enable(ui, true);
		apply_platform_iface();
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
		generation++;
		building = false;
		restart_pending = false;
		if (ime_active) deactivate_ime(v);
		clear_subviewport_slots(true);
		open_blocks.clear();
		ext_scopes.clear();
		const bool in_end_frame = (g_cui_end_frame_depth > 0);
		if (!in_end_frame) {
			arena_blocks.clear();
			strings.clear();
		}
		canvas_cbs.clear();
		in_canvas_paint = false;
		free_all_accessibility_elements();
		if (in_end_frame) {
			DeferredCuiTeardown dt;
			dt.ui = ui;
			dt.sw = sw;
			sw = nullptr;
			dt.semantics_on = accessibility_enabled;
			dt.cleanup.swap(ext_cleanup);
			dt.ext_structs_keep.swap(ext_structs);
			dt.arena_blocks_keep.swap(arena_blocks);
			dt.strings_pool_keep.swap(strings.pool);
			dt.cjk_font_keep.swap(cjk_font_bytes);
			dt.cjk_bold_keep.swap(cjk_bold_font_bytes);
			if (ui) {
				for (auto &kv : image_cache) {
					if (kv.second.tex != 0) {
						dt.texs.push_back(kv.second.tex);
						kv.second.tex = 0;
					}
				}
				cui_set_glyph_provider(ui, nullptr);
				cui_set_platform(ui, nullptr);
				cui_set_strings(ui, nullptr); // null falls back to CUI static English strings
				ui = nullptr;
			}
			g_deferred_cui.push_back(std::move(dt));
		} else if (ui) {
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
		pi.draw_emoji = (load_emoji && ensure_emoji_font()) ? &cb_draw_emoji : nullptr;
		cui_set_platform(ui, &pi);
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

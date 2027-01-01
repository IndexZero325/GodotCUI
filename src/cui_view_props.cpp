#include "cui_view_impl.h"

namespace godot {

void CuiView::set_frame_callback(const Callable &callback) {
	if (!impl_) return;
	impl_->frame_callback = callback;
	impl_->dirty = true;
}

Callable CuiView::get_frame_callback() const {
	return impl_ ? impl_->frame_callback : Callable();
}

void CuiView::set_dark_mode(bool dark) {
	if (!impl_ || impl_->dark_mode == dark) return;
	impl_->dark_mode = dark;
	if (impl_->ui) {
		cui_set_theme(impl_->ui, dark ? CUI_THEME_DARK : CUI_THEME_LIGHT);
		impl_->dirty = true;
	}
}

bool CuiView::is_dark_mode() const {
	return impl_ && impl_->dark_mode;
}

void CuiView::set_accent(int accent) {
	int a = clampi(accent, 0, CUI_ACCENT_COUNT - 1);
	if (!impl_ || impl_->accent == a) return;
	impl_->accent = a;
	if (impl_->ui) {
		cui_set_accent(impl_->ui, (cui_accent)a);
		impl_->dirty = true;
	}
}

int CuiView::get_accent() const {
	return impl_ ? impl_->accent : 0;
}

void CuiView::set_load_system_cjk(bool enabled) {
	if (!impl_ || impl_->load_system_cjk == enabled) return;
	impl_->load_system_cjk = enabled;
	impl_->request_restart(this);
}

bool CuiView::is_load_system_cjk() const {
	return impl_ && impl_->load_system_cjk;
}

void CuiView::set_load_emoji(bool enabled) {
	if (!impl_ || impl_->load_emoji == enabled) return;
	impl_->load_emoji = enabled;
	impl_->request_restart(this);
}

bool CuiView::is_load_emoji() const {
	return impl_ && impl_->load_emoji;
}

void CuiView::set_date_locale(const String &locale) {
	if (!impl_ || impl_->date_locale == locale) return;
	impl_->date_locale = locale;
	impl_->apply_date_strings();
	impl_->dirty = true;
}

String CuiView::get_date_locale() const {
	return impl_ ? impl_->date_locale : String();
}

void CuiView::set_reduced_motion(bool reduced) {
	if (!impl_ || impl_->reduced_motion == reduced) return;
	impl_->reduced_motion = reduced;
	impl_->apply_reduced_motion();
	impl_->dirty = true;
}

bool CuiView::is_reduced_motion() const {
	return impl_ && impl_->reduced_motion;
}

void CuiView::set_auto_reduced_motion(bool enabled) {
	if (!impl_ || impl_->auto_reduced_motion == enabled) return;
	impl_->auto_reduced_motion = enabled;
	impl_->apply_reduced_motion();
	impl_->dirty = true;
}

bool CuiView::is_auto_reduced_motion() const {
	return impl_ && impl_->auto_reduced_motion;
}

void CuiView::set_custom_title_bar(bool enabled) {
	if (!impl_ || impl_->custom_title_bar == enabled) return;
	impl_->custom_title_bar = enabled;
	impl_->sync_title_bar_window(this);
}

bool CuiView::is_custom_title_bar() const {
	return impl_ && impl_->custom_title_bar;
}

void CuiView::set_accessibility_enabled(bool enabled) {
	if (!impl_ || impl_->accessibility_enabled == enabled) return;
	impl_->accessibility_enabled = enabled;
	if (enabled) {
		if (impl_->ui) cui_semantics_enable(impl_->ui, true);
		impl_->dirty = true;
		queue_accessibility_update();
	} else {
		impl_->free_all_accessibility_elements();
		if (impl_->ui) cui_semantics_enable(impl_->ui, false);
		impl_->dirty = true;
	}
}

bool CuiView::is_accessibility_enabled() const {
	return impl_ && impl_->accessibility_enabled;
}

void CuiView::set_use_godot_fonts(bool enabled) {
	if (!impl_ || impl_->use_godot_fonts == enabled) return;
	impl_->use_godot_fonts = enabled;
	impl_->request_restart(this);
}

bool CuiView::is_use_godot_fonts() const {
	return impl_ && impl_->use_godot_fonts;
}

void CuiView::set_cjk_font_path(const String &path) {
	if (!impl_ || impl_->cjk_font_path == path) return;
	impl_->cjk_font_path = path;
	impl_->preedit_font = Ref<Font>();
	impl_->preedit_font_tried = false;
	impl_->request_restart(this);
}

String CuiView::get_cjk_font_path() const {
	return impl_ ? impl_->cjk_font_path : String();
}

void CuiView::set_cjk_bold_font_path(const String &path) {
	if (!impl_ || impl_->cjk_bold_font_path == path) return;
	impl_->cjk_bold_font_path = path;
	impl_->request_restart(this);
}

String CuiView::get_cjk_bold_font_path() const {
	return impl_ ? impl_->cjk_bold_font_path : String();
}

void CuiView::set_font_scale(float scale) {
	if (!impl_ || !std::isfinite(scale)) return;
	float s = clampf(scale, 0.5f, 3.0f);
	if (impl_->font_scale == s) return;
	impl_->font_scale = s;
	if (impl_->ui) {
		impl_->apply_theme();
		impl_->dirty = true;
	}
}

float CuiView::get_font_scale() const {
	return impl_ ? impl_->font_scale : 1.0f;
}

void CuiView::set_ime_enabled(bool enabled) {
	if (!impl_ || impl_->ime_enabled == enabled) return;
	impl_->ime_enabled = enabled;
	if (!enabled) impl_->deactivate_ime(this);
	impl_->dirty = true;
}

bool CuiView::is_ime_enabled() const {
	return impl_ && impl_->ime_enabled;
}

void CuiView::set_ime_preedit(const String &text, int cursor, int selection_length) {
	if (!impl_) return;
	int len = text.length();
	int c = clampi(cursor, 0, len);
	int sel = clampi(selection_length, 0, len - c);
	impl_->set_preedit(this, text, Vector2i(c, sel));
}

void CuiView::clear_ime_preedit() {
	if (!impl_) return;
	impl_->set_preedit(this, String(), Vector2i(0, 0));
}

void CuiView::clear_state(const String &id) {
	if (!impl_) return;
	std::string key = to_std(id);
	impl_->bool_state.erase(key);
	impl_->float_state.erase(key);
	impl_->int_state.erase(key);
	impl_->text_state.erase(key);
	impl_->last_text.erase(key);
	impl_->image_views.erase(key);
	impl_->emoji_pickers.erase(key);
	impl_->date_state.erase(key);
	auto tit = impl_->terminals.find(key);
	if (tit != impl_->terminals.end() && tit->second) cui_terminal_clear(&tit->second->buf);
	impl_->canvas_cbs.erase(key);
	if (!key.empty() && !impl_->building) {
		for (auto it = impl_->ext_structs.begin(); it != impl_->ext_structs.end();) {
			if (it->first == key || (it->first.size() > key.size() && it->first.compare(0, key.size(), key) == 0 && it->first.compare(key.size(), 1, ":") == 0)) it = impl_->ext_structs.erase(it);
			else ++it;
		}
	}
	impl_->dirty = true;
}

void CuiView::reset_states() {
	if (!impl_) return;
	impl_->bool_state.clear();
	impl_->float_state.clear();
	impl_->int_state.clear();
	impl_->text_state.clear();
	impl_->last_text.clear();
	impl_->image_views.clear();
	impl_->emoji_pickers.clear();
	impl_->date_state.clear();
	for (auto &kv : impl_->terminals) {
		if (kv.second) cui_terminal_clear(&kv.second->buf);
	}
	impl_->canvas_cbs.clear();
	if (!impl_->building) impl_->ext_structs.clear();
	impl_->dirty = true;
}

void CuiView::set_software_threads(int threads) {
	if (!impl_) return;
	int t = clampi(threads, 0, 32);
	if (impl_->software_threads == t) return;
	impl_->software_threads = t;
	if (impl_->sw) {
		int n = t > 0 ? t : clampi(OS::get_singleton()->get_processor_count(), 1, 8);
		cui_sw_set_threads(impl_->sw, n);
		impl_->dirty = true;
	}
}

int CuiView::get_software_threads() const {
	return impl_ ? impl_->software_threads : 0;
}

void CuiView::request_frame() {
	if (impl_) impl_->dirty = true;
}

void CuiView::set_tick_callback(const Callable &callback) {
	if (!impl_) return;
	impl_->tick_callback = callback;
}

Callable CuiView::get_tick_callback() const {
	return impl_ ? impl_->tick_callback : Callable();
}

Dictionary CuiView::get_stats() const {
	Dictionary d;
	if (!impl_) return d;
	d["width_px"] = impl_->px_w;
	d["height_px"] = impl_->px_h;
	d["scale"] = impl_->scale;
	d["draw_calls"] = impl_->stat_draw_calls;
	d["vertices"] = impl_->stat_vertices;
	d["indices"] = impl_->stat_indices;
	d["render_ms"] = impl_->stat_render_ms;
	d["upload_ms"] = impl_->stat_upload_ms;
	d["frames"] = (int64_t)impl_->stat_frames;
	d["font_info"] = to_godot(impl_->font_info);
	d["ime_active"] = impl_->ime_active;
	d["ime_text"] = impl_->ime_text;
	d["ime_caret_valid"] = impl_->ime_caret_valid;
	d["texture_valid"] = impl_->texture.is_valid();
	d["touches"] = impl_->ui ? cui_touch_count(impl_->ui) : 0;
	d["godot_fonts"] = impl_ && impl_->ui && impl_->use_godot_fonts;
	int64_t handles = 0;
	for (const auto &kv : impl_->image_cache) {
		if (kv.second.tex != 0) handles++;
	}
	d["image_cache_size"] = (int64_t)impl_->image_cache.size();
	d["image_handles"] = handles;
	d["reduced_motion"] = impl_->applied_reduced_motion;
	return d;
}

String CuiView::get_font_info() const {
	return impl_ ? to_godot(impl_->font_info) : String();
}

Rect2 CuiView::get_last_rect() const {
	if (!impl_ || !impl_->ui) return Rect2();
	cui_rect r = cui_last_rect(impl_->ui);
	return Rect2(r.x, r.y, r.w, r.h);
}

} // namespace godot
